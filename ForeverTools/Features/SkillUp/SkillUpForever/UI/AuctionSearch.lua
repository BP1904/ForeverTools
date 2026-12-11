-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
 ---@type string, SkillUpNamespace
local _, ns = ...

if ns.broken then
	return
end
local L = ns.L

-- At the auction house, the Professions window's selected recipe gets a bar: how many to craft, and a search for
-- what its reagents still lack for that many (#142). It only searches; buying stays the player's.

local CALLER = "SkillUp Forever"
-- How many of a recipe to search reagents for. Wait only if there is a route to plan.
---@param recipeID integer
---@return integer?
function ns.PlannedCrafts(recipeID)
	local recipe = ns.RecipeData[recipeID]
	local profession = recipe and ns.RouteProfessions()[recipe.skillLine]
	if not profession then
		return 1
	end
	local plan = ns.TrackedPlan(profession)
	if not plan then
		return nil
	end
	local total = 0
	for _, craft in ipairs(plan.crafts) do
		if craft.recipeID == recipeID then
			total = total + craft.crafts
		end
		-- A recipe the route makes reagents with counts its sub-crafts too.
		for _, sub in ipairs(craft.subcrafts or {}) do
			if sub.recipeID == recipeID then
				total = total + sub.crafts
			end
		end
	end
	return total > 0 and math.ceil(total) or 1
end

-- Each basic reagent `count` crafts need that the bags and bank (once it has been opened) lack, in recipe order:
-- the auction house's and the unpriced ones. A vendor's reagent, or one you gather, is not searched for there.
-- The second result counts the short reagents that come from elsewhere (a vendor, or your gathering).
---@param recipeID integer
---@param count integer
---@return SkillUpShoppingItem[]
---@return integer
function ns.ReagentShortfall(recipeID, count)
	local short, elsewhere = {}, 0
	for _, reagent in ipairs(ns.Reagents(recipeID) or {}) do
		local missing = reagent.quantity * count - ns.Have(reagent.itemID)
		local source = ns.PriceSource(reagent.itemID)
		local stock, overflow = ns.LimitedReagentPrice(reagent.itemID)
		local fromVendor = 0
		if missing > 0 and stock and overflow then
			fromVendor = math.min(missing, stock)
			missing = missing - fromVendor
			source = overflow.source
		end
		-- With Buy reagents on, a material you gather is priced as gathered only while nothing prices it: search it.
		local buying = source == "gather" and ns.CollectMode() == "auction"
		if missing > 0 and (source == nil or ns.Model.ShoppingSource(source) == "auction" or buying) then
			short[#short + 1] = { itemID = reagent.itemID, count = missing }
			missing = 0
		end
		if missing > 0 or fromVendor > 0 then
			elsewhere = elsewhere + 1
		end
	end
	return short, elsewhere
end

-- Without Auctionator, which reagent the next click puts in the game's search box, per recipe, count and what is
-- still short, so buying one starts the round again rather than skipping the next.
local nextIndex, nextKey = 1, nil

---@param recipeID integer
---@param count integer
---@param short SkillUpShoppingItem[]
---@return 'game'|'loading'|'unfilled'
---@return SkillUpShoppingItem
local function SearchGame(recipeID, count, short)
	local parts = { tostring(recipeID), tostring(count) } ---@type string[]
	for _, item in ipairs(short) do
		parts[#parts + 1] = item.itemID .. ":" .. item.count
	end
	local key = table.concat(parts, ",")
	if key ~= nextKey or nextIndex > #short then
		nextKey, nextIndex = key, 1
	end
	local item = short[nextIndex]
	local name = C_Item.GetItemNameByID(item.itemID)
	if not name then
		ns.RequestItemData(item.itemID)
		return "loading", item
	end
	-- The auction house's own public setter, which Blizzard's item clicks use: it fills the search box and
	-- starts nothing, so the player's own Search click runs the query. It declines off the Buy tabs.
	local house = AuctionHouseFrame
	if not (house and house:IsShown()) then
		return "unfilled", item
	end
	local filled = house:SetSearchText(name) -- taint-ok: verified safe contract, a setter that queries nothing
	if not filled then
		return "unfilled", item
	end
	nextIndex = nextIndex + 1
	return "game", item
end

---@return SkillUpAuctionatorAPI?
local function SearchAPI()
	local api = ns.HasAuctionator() and Auctionator.API.v1
	if
		api
		and api.GetShoppingListItems
		and (api.MultiSearchAdvanced or api.MultiSearchExact)
		and _G.AUCTIONATOR_L_TEMPORARY_LOWER_CASE
	then
		return api
	end
end

---@param api SkillUpAuctionatorAPI
---@param short SkillUpShoppingItem[]
---@param listName string?
---@param routePrices boolean?
---@return boolean
local function SubmitSearch(api, short, listName, routePrices)
	local searches, names, advanced, exact = {}, {}, {}, {}
	for index, item in ipairs(short) do
		local name = assert(C_Item.GetItemNameByID(item.itemID))
		local request = { searchString = name, isExact = true, quantity = item.count }
		names[index], advanced[index] = name, request
		if listName or api.MultiSearchAdvanced then
			searches[index] = api.ConvertToSearchString(CALLER, request)
		end
		if not api.MultiSearchAdvanced then
			-- MultiSearchExact stores each name wrapped in quotes, without a quantity.
			exact[index] = '"' .. name .. '"'
		end
	end
	return ns.SearchAuctionator(api.MultiSearchAdvanced and searches or exact, function(caller)
		if listName then
			ns.WriteOwnedAuctionList(listName, searches)
		end
		if api.MultiSearchAdvanced then
			api.MultiSearchAdvanced(caller, advanced)
		elseif api.MultiSearchExact then
			api.MultiSearchExact(caller, names)
		end
	end, routePrices)
end

-- Search the shortfall in Auctionator or fill the game's search box one reagent at a time.
-- "pending" means the Auctionator request is waiting for item names.
---@param recipeID integer
---@param count integer
---@return 'auctionator'|'pending'|'game'|'loading'|'unfilled'|'elsewhere'|'none'
---@return SkillUpShoppingItem?
function ns.SearchReagents(recipeID, count)
	local short, elsewhere = ns.ReagentShortfall(recipeID, count)
	if #short == 0 then
		return elsewhere > 0 and "elsewhere" or "none"
	end
	local api = SearchAPI()
	if not api then
		return SearchGame(recipeID, count, short)
	end
	if not (AuctionHouseFrame and AuctionHouseFrame:IsShown()) then
		return "unfilled", short[1]
	end

	---@type 'auctionator'|'pending'|'game'|'loading'|'unfilled'
	local how = "pending"
	---@type SkillUpShoppingItem?
	local reagent
	ns.WithItemNames(short, function()
		if not (AuctionHouseFrame and AuctionHouseFrame:IsShown()) then
			how, reagent = "unfilled", short[1]
			return
		end
		local ok, submitted = ns.core.SafeCall("auction house reagent search", function()
			local listName = ns.db.auctionShoppingLists ~= false and ns.AuctionListName("crafting") or nil
			return SubmitSearch(api, short, listName)
		end)
		if ok and submitted then
			how = "auctionator"
		else
			how, reagent = SearchGame(recipeID, count, short)
		end
	end)
	return how, reagent
end

-- A closed auction house starts the next visit's round from the first reagent.
local function ForgetRound()
	nextKey, nextIndex = nil, 1
end

---@class SkillUpAuctionBar : Frame
---@field Label FontString
---@field Count EditBox
---@field Crafts FontString
---@field Search Button
---@field PriceRoute Button

---@type SkillUpAuctionBar?
local bar
---@type SkillUpSchematicForm?
local form
---@type integer?
local recipeID

-- A count the player types takes priority over the route's own, for this recipe and auction visit.
local seeded = false

-- The recipe the crafting page's schematic shows now. Another addon can change it by its own path, without the
-- client's selection event, so every read goes through the schematic rather than a value cached from one event.
---@return integer?
local function ShownRecipeID()
	local info = form and form.GetRecipeInfo and form:GetRecipeInfo()
	return info and info.recipeID
end

-- Take a new recipe: its count starts unseeded, so it is filled from that recipe's route step.
---@param id integer?
local function SyncRecipe(id)
	if id ~= recipeID then
		recipeID, seeded = id, false
		if bar then
			bar.Count:SetText("")
		end
	end
end

-- Fill the count from the ready route once per recipe and auction visit. A count the player types takes priority.
local function SeedCount()
	if not (bar and recipeID and not seeded) then
		return
	end
	local crafts = ns.PlannedCrafts(recipeID)
	if crafts then
		bar.Count:SetText(tostring(crafts))
		seeded = true
	end
end

---@return SkillUpAuctionatorAPI?
local function RoutePriceAPI()
	local api = SearchAPI()
	if api and api.RegisterForDBUpdate then
		return api
	end
end

-- Auctionator clears the frame flags before it finishes filing the scan in its database.
local activeScans = {}

---@param events SkillUpAuctionatorScanEvents?
local function WatchAuctionatorScan(events)
	local bus = Auctionator and Auctionator.EventBus
	if not (bus and events) then
		return
	end
	bus:Register({
		ReceiveEvent = function(_, event)
			activeScans[events.ScanStart] = event == events.ScanStart or nil
		end,
	}, { events.ScanStart, events.ScanComplete, events.ScanFailed })
end

if Auctionator then
	WatchAuctionatorScan(Auctionator.FullScan and Auctionator.FullScan.Events)
	WatchAuctionatorScan(Auctionator.IncrementalScan and Auctionator.IncrementalScan.Events)
end

local function AuctionatorBusy()
	-- AuctionatorAutoscan reads the automatic list search preference. The frames own the live state.
	local full = _G.AuctionatorFullScanFrame
	local incremental = _G.AuctionatorIncrementalScanFrame
	local shopping = _G.AuctionatorShoppingFrame
	return next(activeScans) ~= nil
		or (full and full.inProgress)
		or (incremental and incremental.doingFullScan)
		or (shopping and shopping.searchRunning)
end

---@param plan SkillUpPlan
---@return SkillUpShoppingItem[]
local function RoutePriceReagents(plan)
	local counts = {}
	for _, item in ipairs(ns.RouteReagents(plan, true)) do
		local price = item.allocatedPrice or ns.Price(item.itemID)
		if not price or price.unknown or ns.StaleAuctionPrice(price) then
			counts[item.itemID] = (counts[item.itemID] or 0) + item.need
		end
	end
	-- A recipe left out for its missing price has no planned quantities. Use its one-craft quantity.
	local unpriced = {}
	for _, itemID in ipairs(ns.UnpricedReagents(plan)) do
		unpriced[itemID] = true
	end
	for _, id in ipairs(plan.unpricedRecipes) do
		for _, reagent in ipairs(ns.Reagents(id) or {}) do
			local itemID = reagent.itemID
			if unpriced[itemID] then
				counts[itemID] = math.max(counts[itemID] or 0, reagent.quantity)
			end
		end
	end
	local short = {}
	for itemID, count in pairs(counts) do
		if count > 0 then
			short[#short + 1] = { itemID = itemID, count = count }
		end
	end
	table.sort(short, function(a, b)
		return a.itemID < b.itemID
	end)
	return short
end

local function OnPriceRoute()
	local api = RoutePriceAPI()
	if not (api and AuctionHouseFrame and AuctionHouseFrame:IsShown()) then
		return
	end
	if AuctionatorBusy() then
		ns.Print(L["Wait for Auctionator to finish searching."])
		return
	end
	SyncRecipe(ShownRecipeID())
	local recipe = recipeID and ns.RecipeData[recipeID]
	local profession = recipe and ns.RouteProfessions()[recipe.skillLine]
	local short = profession and RoutePriceReagents(ns.PlanRoute(profession)) or {}
	if #short == 0 then
		ns.Print(L["No missing or old reagent prices."])
		return
	end
	local loaded = true
	for _, item in ipairs(short) do
		if not C_Item.GetItemNameByID(item.itemID) then
			ns.RequestItemData(item.itemID)
			loaded = false
		end
	end
	if not loaded then
		ns.Print(L["the reagent names are still loading; search again in a moment."])
		return
	end
	local ok, submitted = ns.core.SafeCall("auction house route prices", function()
		ns.ExpectRoutePrices(short, profession and profession.skillLine)
		return SubmitSearch(api, short, nil, true)
	end)
	if not (ok and submitted) then
		ns.ExpectRoutePrices({})
		ns.Print(L["Auctionator could not start the route search."])
	end
end

local function ShowPriceRouteTooltip(button)
	local tooltip = ns.OwnTooltip(button, "ANCHOR_TOP")
	GameTooltip_SetTitle(tooltip, L["Price route"])
	GameTooltip_AddNormalLine(
		tooltip,
		L["Search for missing or old reagent prices using a temporary Auctionator shopping list."]
	)
	if not RoutePriceAPI() then
		GameTooltip_AddNormalLine(tooltip, L["Price route requires Auctionator."])
	elseif AuctionatorBusy() then
		GameTooltip_AddNormalLine(tooltip, L["Wait for Auctionator to finish searching."])
	end
	tooltip:Show()
end

-- The count typed into the bar, at least one.
---@return integer
local function Count()
	local count = bar and tonumber(bar.Count:GetText())
	return count and count >= 1 and math.floor(count) or 1
end

local function ShowSearchTooltip(button)
	SyncRecipe(ShownRecipeID())
	if not recipeID then
		return
	end
	SeedCount()
	local tooltip = ns.OwnTooltip(button, "ANCHOR_TOP")
	GameTooltip_SetTitle(tooltip, L["Reagents still needed"])
	local short, elsewhere = ns.ReagentShortfall(recipeID, Count())
	for _, item in ipairs(short) do
		local name = C_Item.GetItemNameByID(item.itemID) or string.format(L["item %d"], item.itemID)
		tooltip:AddDoubleLine(name, tostring(item.count), 1, 1, 1, 1, 1, 1)
	end
	if elsewhere > 0 then
		GameTooltip_AddNormalLine(tooltip, L["The rest comes from a vendor or your gathering."])
	end
	if #short == 0 and elsewhere == 0 then
		GameTooltip_AddNormalLine(tooltip, L["Your bags and bank have enough."])
	elseif #short > 0 then
		local recipe = ns.RecipeData[recipeID]
		local profession = recipe and ns.RouteProfessions()[recipe.skillLine]
		-- The route's list when SkillUp keeps one, else the crafting list it previously created.
		local listName = profession and ns.KeptAuctionList(recipe.skillLine, profession.name)
			or ns.OwnedAuctionListName("crafting")
		local note = ns.AuctionListNote(listName and { listName } or nil)
		if note then
			GameTooltip_AddNormalLine(tooltip, note)
		end
	end
	tooltip:Show()
end

-- Fill the count from the ready route once per recipe and auction visit. A count the player types takes priority.
local function Redraw()
	if not bar then
		return
	end
	local atAuction = AuctionHouseFrame and AuctionHouseFrame:IsShown()
	local reagents = recipeID and ns.Reagents(recipeID)
	local shown = ns.db.auctionSearch and atAuction and reagents ~= nil and #reagents > 0 or false
	if shown then
		SeedCount()
	elseif seeded then
		bar.Count:SetText("")
		seeded = false
	end
	bar:SetShown(shown and not ns.IsRecipePreviewShown())
end

local function Refresh()
	SyncRecipe(ShownRecipeID())
	Redraw()
end

---@param info TradeSkillRecipeInfo?
local function OnRecipeSelected(_, info)
	-- The event's own recipe updates the row at once: the crafting page may hear the same event after us, so the
	-- schematic can still show the previous recipe here. Later reads ask the schematic again.
	SyncRecipe(info and info.recipeID or ShownRecipeID())
	Redraw()
end

local function OnSearch()
	SyncRecipe(ShownRecipeID())
	if not recipeID then
		return
	end
	SeedCount()
	local how, item = ns.SearchReagents(recipeID, Count())
	if how == "none" then
		ns.Print(L["your bags and bank already hold the reagents for that many."])
	elseif how == "elsewhere" then
		ns.Print(L["nothing to search for here: what's missing comes from a vendor or your gathering."])
	elseif how == "loading" then
		ns.Print(L["the reagent names are still loading; search again in a moment."])
	elseif how == "game" and item then
		local name = C_Item.GetItemNameByID(item.itemID) or string.format(L["item %d"], item.itemID)
		ns.Print(string.format(L["searching for %s: you need %d more."], name, item.count))
	elseif how == "unfilled" then
		ns.Print(L["open the auction house's Buy tab, then search again."])
	end
end

function ns.AttachAuctionSearch()
	if bar then
		return
	end
	local page = ProfessionsFrame and ProfessionsFrame.CraftingPage
	---@cast page SkillUpCraftingPage
	form = page and page.SchematicForm
	if not page or not form then
		return
	end
	bar = CreateFrame("Frame", nil, page) --[[@as SkillUpAuctionBar]]
	bar:SetHeight(26)
	bar:SetFrameStrata(page:GetFrameStrata())
	bar:SetFrameLevel(math.max(page:GetFrameLevel(), form:GetFrameLevel()) + 1)
	bar:SetClipsChildren(true)
	-- Use the schematic's full width above the Track Recipe footer. On the native window, Create All
	-- starts at the schematic's left edge, leaving no room for a row beside it.
	bar:SetPoint("BOTTOMLEFT", form, "BOTTOMLEFT", 4, 38)
	bar:SetPoint("BOTTOMRIGHT", form, "BOTTOMRIGHT", -4, 38)
	bar.Label = bar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	bar.Label:SetPoint("LEFT", bar, "LEFT", 0, 0)
	bar.Label:SetText(L["Reagents for"])
	bar.Label:SetJustifyH("LEFT")
	bar.Label:SetWordWrap(false)
	bar.Count = CreateFrame("EditBox", nil, bar, "InputBoxTemplate") --[[@as EditBox]]
	bar.Count:SetSize(36, 20)
	bar.Count:SetAutoFocus(false)
	bar.Count:SetNumeric(true)
	bar.Count:SetMaxLetters(4)
	bar.Count:SetScript("OnTextChanged", function(_, userInput)
		if userInput then
			seeded = true
		end
	end)
	bar.Count:SetScript("OnEnterPressed", function(self)
		self:ClearFocus()
		OnSearch()
	end)
	bar.Count:SetScript("OnEscapePressed", function(self)
		self:ClearFocus()
	end)
	bar.Crafts = bar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	bar.Crafts:SetText(L["crafts"])
	bar.Crafts:SetWordWrap(false)
	bar.Search = CreateFrame("Button", nil, bar, "SharedButtonSmallTemplate") --[[@as Button]]
	bar.Search:SetText(L["Search"])
	bar.Search:SetSize(bar.Search:GetTextWidth() + 32, 22)
	bar.Search:SetScript("OnClick", OnSearch)
	bar.PriceRoute = CreateFrame("Button", nil, bar, "SharedButtonSmallTemplate") --[[@as Button]]
	bar.PriceRoute:SetText(L["Price route"])
	bar.PriceRoute:SetSize(bar.PriceRoute:GetTextWidth() + 32, 22)
	bar.PriceRoute:SetPoint("RIGHT", bar, "RIGHT")
	bar.Search:SetPoint("RIGHT", bar.PriceRoute, "LEFT", -4, 0)
	bar.PriceRoute:SetEnabled(RoutePriceAPI() ~= nil)
	bar.PriceRoute:SetMotionScriptsWhileDisabled(true)
	bar.PriceRoute:SetScript("OnClick", OnPriceRoute)
	bar.PriceRoute:SetScript("OnEnter", ShowPriceRouteTooltip)
	bar.PriceRoute:SetScript("OnLeave", ns.HideOwnedTooltip)
	-- Work left from the fixed-width buttons. Only text gives up space when the schematic gets narrower.
	local controls = bar.Count:GetWidth() + bar.Search:GetWidth() + bar.PriceRoute:GetWidth() + 4
	local craftsWidth = bar.Crafts:GetStringWidth()
	bar.Crafts:SetPoint("RIGHT", bar.Search, "LEFT", -10, 0)
	bar.Count:SetPoint("RIGHT", bar.Crafts, "LEFT", -4, 0)
	---@param row SkillUpAuctionBar
	---@param width number
	local function Layout(row, width)
		local textWidth = math.max(0, width - controls - 14)
		local crafts = math.min(craftsWidth, textWidth)
		row.Crafts:SetWidth(math.max(1, crafts))
		row.Crafts:SetShown(crafts >= 1)
		local label = textWidth - crafts - 10
		row.Label:SetWidth(math.max(1, label))
		row.Label:SetShown(label >= 1)
	end
	bar:SetScript("OnSizeChanged", Layout)
	Layout(bar, bar:GetWidth())
	bar.Search:SetScript("OnEnter", ShowSearchTooltip)
	bar.Search:SetScript("OnLeave", ns.HideOwnedTooltip)
	bar:Hide()
	EventRegistry:RegisterCallback("ProfessionsRecipeListMixin.Event.OnRecipeSelected", OnRecipeSelected, bar)
	local info = form.GetRecipeInfo and form:GetRecipeInfo()
	OnRecipeSelected(nil, info)
	ns.WhenStale("auctionSearch", Refresh)
end

for _, event in ipairs({ "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED" }) do
	ns.WhenEvent(event, function()
		if event == "AUCTION_HOUSE_CLOSED" then
			ForgetRound()
		end
		-- Blizzard shows or hides its frame on the same event; read it a frame later.
		C_Timer.After(0, Refresh)
	end)
end


end
FT.embedded.SkillUpForever:Add("SkillUpForever", Component, "UI/AuctionSearch.lua")
