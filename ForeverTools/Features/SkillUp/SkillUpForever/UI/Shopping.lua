-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
 ---@type string, SkillUpNamespace
local _, ns = ...

if ns.broken then
	return
end
local L = ns.L

local CALLER = "SkillUp Forever"
-- Missing reagents shown per profession before "...".
local MAX_OBJECTIVES = 6

---@type SkillUpTrackerModule?
local module

---@return boolean
function ns.HasAuctionator()
	local api = Auctionator and Auctionator.API and Auctionator.API.v1
	return api and api.CreateShoppingList and api.ConvertToSearchString and true or false
end

-- The last count the client let us read per item, for when it hands over a secret one.
local lastCounts = {}

-- Bags and bank: the client knows bank counts once the bank has been opened. A secret count would turn every
-- sum, comparison and cache it reaches secret until a reload, so it reads as the last count seen instead.
---@param itemID integer
---@return number
function ns.Have(itemID)
	ns.NoteItemCount(itemID)
	local count = ns.Readable(C_Item.GetItemCount(itemID, true))
	if count then
		lastCounts[itemID] = count
		return count
	end
	return lastCounts[itemID] or 0
end

-- Whether a Syndicator inventory record is this character: prefer Syndicator's own key (which includes
-- Forever surnames and normalized realm), falling back to UnitName's first and surname parts.
---@param character SkillUpInventoryCharacter
---@param current string?
---@param me string?
---@param realm string
---@return boolean
local function IsCurrentCharacter(character, current, me, realm)
	local name = character.character or ""
	local charRealm = character.realmNormalized or ""
	if current then
		return name .. "-" .. charRealm == current or (charRealm == "" and name == current)
	end
	return name == me and charRealm == realm
end

-- What your other characters on this realm and faction hold (bags, bank, mail),
-- most first, when Syndicator is installed: they can mail it over.
---@param itemID integer
---@return {name: string, count: number}[]
function ns.AltCounts(itemID)
	local api = Syndicator and Syndicator.API
	if not (api and api.GetInventoryInfoByItemID and api.IsReady and api.IsReady()) then
		return {}
	end
	local info = api.GetInventoryInfoByItemID(itemID, true, true)
	local getCurrent = api.GetCurrentCharacter
	local current = type(getCurrent) == "function" and getCurrent() or nil
	if type(current) ~= "string" or current == "" then
		current = nil
	end
	local me, realm
	if not current then
		local first, last = UnitName("player")
		me = first
		if type(first) == "string" and type(last) == "string" and last ~= "" then
			local sep = rawget(_G, "CHARACTERNAME_SURNAME_SEPARATOR")
			me = first .. (type(sep) == "string" and sep or " ") .. last
		end
		realm = GetNormalizedRealmName() or ""
	end
	local alts = {}
	for _, character in ipairs(info and info.characters or {}) do
		local count = character.bags + character.bank + character.mail
		if count > 0 and not IsCurrentCharacter(character, current, me, realm or "") then
			alts[#alts + 1] = { name = character.character, count = count }
		end
	end
	table.sort(alts, function(a, b)
		return a.count > b.count
	end)
	return alts
end

-- Auctionator searches by name, and names of unseen items arrive asynchronously.
---@param items SkillUpShoppingItem[]
---@param callback fun()
local function WithNames(items, callback)
	local container = ContinuableContainer:Create()
	for _, item in ipairs(items) do
		container:AddContinuable(Item:CreateFromItemID(item.itemID))
	end
	container:ContinueOnLoad(callback)
end
ns.WithItemNames = WithNames

-- Auctionator replaces same-named lists account-wide, so each character owns its own namespace.
---@param profession string
---@return string?
function ns.AuctionListName(profession)
	local character = ns.CharacterKey()
	return character and ("SkillUp: " .. character .. ": " .. profession) or nil
end

-- What the Shopping list says under Auction house, and the auction bar's Search tooltip says in one line (#554).
-- `names` are the Auctionator lists SkillUp keeps for them, in the window's order. With Auctionator buying and no
-- list kept there is no list to point at, so the note is nil and the caller shows none (#860).
---@param names string[]?
---@return string?
function ns.AuctionListNote(names)
	if not ns.HasAuctionator() then
		return L["Without Auctionator, a recipe's Search button fills the game's own auction box one reagent at a time."]
	end
	if ns.db.auctionShoppingLists == false then
		return nil
	end
	if ns.CollectMode() ~= "auction" then
		return L["Turning Buy reagents on writes an Auctionator list with every auction reagent still missing."]
	end
	if not names or #names == 0 then
		return nil
	end
	return string.format(
		L["Auctionator list: %s. Open the auction house, Shopping tab, pick it and Search; buy each row with a click."],
		table.concat(names, ", ")
	)
end

-- Auctionator's own "scan when the auction house opens" option, read through its config table. nil
-- when it cannot be read: it is not part of Auctionator's public API.
---@return boolean?
function ns.AuctionatorAutoscan()
	local ok, value = pcall(function()
		local config = Auctionator and Auctionator.Config
		if not (config and config.Options) then
			return nil
		end
		return config.Get(config.Options.AUTO_LIST_SEARCH)
	end)
	if ok and type(value) == "boolean" then
		return value
	end
	return nil
end

-- The auction house reagents a route still needs: what no vendor sells and this character buys. Written only
-- with Buy reagents on, where a material you gather shows as gathered only while nothing prices it.
---@param items SkillUpNeededItem[]
---@return SkillUpShoppingItem[]
local function MissingFromAuction(items)
	local missing = {}
	for _, item in ipairs(items) do
		local have = ns.RouteDemand.Held(item)
		local count = have and item.need - have
		if
			(item.source == "auction" or item.source == "unknown" or item.source == "gather")
			and count
			and count > 0
		then
			missing[#missing + 1] = { itemID = item.itemID, count = count }
		end
	end
	return missing
end

-- The searches a list holds for what the route still needs, in the route's order.
---@param missing SkillUpShoppingItem[]
---@return string[]
local function AuctionSearches(missing)
	local api = Auctionator.API.v1
	local searches = {}
	for index, item in ipairs(missing) do
		searches[index] = api.ConvertToSearchString(CALLER, {
			-- WithNames fires only after every item record is cached.
			searchString = assert(C_Item.GetItemNameByID(item.itemID)),
			isExact = true,
			quantity = item.count,
		})
	end
	return searches
end

-- Auctionator exposes a missing name through ComposeError. Treat any other read
-- failure as unknown so it cannot authorize replacing a list.
---@param name string
---@return string[]? items
---@return boolean known
local function ReadAuctionList(name)
	local ok, held = pcall(assert(Auctionator.API.v1.GetShoppingListItems), CALLER, name)
	if ok and type(held) == "table" then
		return held, true
	end
	local missing = "List does not exist: " .. name
	return nil, not ok and type(held) == "string" and held:sub(-#missing) == missing
end

-- Whether a list already holds exactly these searches, in any order: sorting it by hand changes no search.
---@param held string[]
---@param searches string[]
---@return boolean
local function SameSearches(held, searches)
	if #held ~= #searches then
		return false
	end
	---@type table<string, integer>
	local counts = {}
	for _, search in ipairs(held) do
		counts[search] = (counts[search] or 0) + 1
	end
	for _, search in ipairs(searches) do
		local count = counts[search]
		if not count then
			return false
		end
		counts[search] = count - 1
	end
	return true
end

-- MultiSearch replaces a list whose name Auctionator derives from the caller ID.
---@param searches string[]
---@param search fun(caller: string)
---@param routePrices boolean?
---@return boolean
function ns.SearchAuctionator(searches, search, routePrices)
	local suffix = " (" .. assert(_G.AUCTIONATOR_L_TEMPORARY_LOWER_CASE) .. ")"
	local preferred = routePrices and CALLER .. " Route Prices" or CALLER
	local key = routePrices and "auctionTemporaryRoutePrices" or "auctionTemporarySearch"
	local record = ns.db[key]
	local caller = record and record.caller or preferred
	local held, known = ReadAuctionList(caller .. suffix)
	local index = 2
	while known and held and not (record and caller == record.caller and SameSearches(held, record.searches)) do
		caller = preferred .. " " .. index
		held, known = ReadAuctionList(caller .. suffix)
		index = index + 1
	end
	if not known then
		return false
	end
	search(caller)
	ns.db[key] = { caller = caller, searches = searches }
	return true
end

-- The need this session has already left each list matching, so a bag change that moves nothing does not read
-- Auctionator's lists again.
---@type table<string, string>
local auctionLists = {}

---@param missing SkillUpShoppingItem[]
---@return string
local function AuctionSignature(missing)
	local parts = {}
	for index, item in ipairs(missing) do
		parts[index] = item.itemID .. "x" .. item.count
	end
	return table.concat(parts, ",")
end

-- A record is written only after SkillUp creates a list. Older demand signatures could be
-- saved for somebody else's list and cannot establish ownership.
---@param name string
---@return SkillUpOwnedAuctionList?
local function OwnedAuctionList(name)
	local saved = ns.db.auctionListSignatures
	local record = type(saved) == "table" and saved[name]
	return type(record) == "table" and record or nil
end

-- Auctionator identifies lists by name. If that name now holds different searches,
-- leave the list alone, including any changes the player made to it.
---@param record SkillUpOwnedAuctionList
---@param held string[]?
---@return boolean
local function IsOwnedList(record, held)
	return held ~= nil and SameSearches(held, record.searches)
end

---@param base string
---@param searches string[]
---@param signature? string
function ns.WriteOwnedAuctionList(base, searches, signature)
	local api = Auctionator.API.v1
	if not api.GetShoppingListItems then
		return
	end
	local record = OwnedAuctionList(base)
	local name = record and record.name or base
	local held, known = ReadAuctionList(name)
	if not known then
		return
	end
	local owned = record and IsOwnedList(record, held)
	if #searches == 0 and not owned then
		return
	end
	if not held and record and record.signature == signature and signature ~= nil then
		-- A list the player deleted stays deleted until the route's need changes (#714).
		return
	end
	if held and not owned then
		local suffix = 2
		repeat
			name = base .. " (" .. suffix .. ")"
			held, known = ReadAuctionList(name)
			suffix = suffix + 1
		until not held
		if not known then
			return
		end
	end
	if not held or not SameSearches(held, searches) then
		api.CreateShoppingList(CALLER, name, searches)
	end
	if type(ns.db.auctionListSignatures) ~= "table" then
		ns.db.auctionListSignatures = {}
	end
	ns.db.auctionListSignatures[base] = { name = name, searches = searches, signature = signature }
end

local function RemoveAuctionLists()
	local prefix = ns.AuctionListName("")
	local api = Auctionator and Auctionator.API and Auctionator.API.v1
	local saved = ns.db.auctionListSignatures
	if not (prefix and type(saved) == "table" and api and api.GetShoppingListItems and api.DeleteShoppingList) then
		return
	end
	for base in pairs(saved) do
		local record = OwnedAuctionList(base)
		if record and base:sub(1, #prefix) == prefix then
			local held, known = ReadAuctionList(record.name)
			if known and (not IsOwnedList(record, held) or pcall(api.DeleteShoppingList, CALLER, record.name)) then
				saved[base] = nil
			end
		end
	end
end

-- Whether SkillUp keeps Auctionator lists at all: Auctionator loaded, Buy reagents on (gather mode buys nothing)
-- and persistent shopping lists enabled.
---@return boolean
local function KeepsAuctionLists()
	return ns.HasAuctionator() and ns.CollectMode() == "auction" and ns.db.auctionShoppingLists ~= false
end

-- Names the actual list SkillUp keeps, which can differ from the preferred name.
---@param profession string
---@return string?
function ns.OwnedAuctionListName(profession)
	if
		not (ns.HasAuctionator() and Auctionator.API.v1.GetShoppingListItems and ns.db.auctionShoppingLists ~= false)
	then
		return nil
	end
	local base = ns.AuctionListName(profession)
	local record = base and OwnedAuctionList(base)
	if record and IsOwnedList(record, (ReadAuctionList(record.name))) then
		return record.name
	end
end

---@param skillLine integer?
---@param profession string
---@return string?
function ns.KeptAuctionList(skillLine, profession)
	if ns.CollectMode() == "auction" and ns.IsTracked(skillLine) then
		return ns.OwnedAuctionListName(profession)
	end
end

-- Keep every tracked route's Auctionator list up to date with what it still buys.
function ns.SyncAuctionShoppingLists()
	if not KeepsAuctionLists() or not Auctionator.API.v1.GetShoppingListItems then
		auctionLists = {}
		if ns.db.auctionShoppingLists == false then
			RemoveAuctionLists()
		end
		return
	end
	local tracked, _, waiting = ns.TrackedNeeds()
	if waiting then
		return
	end
	local active = {}
	for _, entry in ipairs(tracked) do
		local name = ns.AuctionListName(entry.plan.profession.name)
		if name then
			active[name] = true
			local missing = MissingFromAuction(entry.items)
			local signature = AuctionSignature(missing)
			if auctionLists[name] ~= signature then
				local pending = auctionLists
				pending[name] = signature
				if #missing == 0 then
					ns.WriteOwnedAuctionList(name, {}, signature)
				else
					WithNames(missing, function()
						if pending == auctionLists and pending[name] == signature then
							ns.WriteOwnedAuctionList(name, AuctionSearches(missing), signature)
						end
					end)
				end
			end
		end
	end
	for name in pairs(auctionLists) do
		if not active[name] then
			auctionLists[name] = nil
		end
	end
end

---@param skillLine integer?
---@return boolean
function ns.IsTracked(skillLine)
	return ns.db.trackedProfessions[skillLine] == true
end

-- Starts tracking the profession the player just opened, its own window or a trainer that teaches it,
-- when its route still has steps, so the tracker and the where-to-train hints arrive without a hunt.
-- A saved true (tracked) or false (stopped by hand) is a decision already made and is left alone.
---@param skillLine integer?
---@return boolean started
function ns.AutoTrack(skillLine)
	if not skillLine or ns.db.trackedProfessions[skillLine] ~= nil then
		return false
	end
	local profession = ns.RouteProfessions()[skillLine]
	if not profession or #ns.PlanRoute(profession).steps == 0 then
		return false
	end
	ns.db.trackedProfessions[skillLine] = true
	ns.Changed("tracking")
	return true
end

-- The tracked routes' material lists. A plan change, a price or a merchant's stock drops them: RouteReagents
-- reads those without asking for a new plan, so the plan alone is not the whole key. Item data drops nothing
-- here: it arrives for any item, from any addon, and the one item-data input this list reads is a vendor sell
-- price (Integrations/Prices.lua's SellPrice), which reports `prices` when it arrives. A bag change is the
-- one input whose effect the key can tell apart: it reads each plan and the tools the bags still lack, so a
-- tool picked up rebuilds the list while a bag of unrelated loot leaves it alone. The tracker, the merchant
-- tab and the tooltip index share one build.
---@class SkillUpTrackedMaterials
---@field entry SkillUpTracked
---@field revision integer
---@field tools string
---@field epoch integer
---@field limited boolean

---@type table<SkillUpPlan, SkillUpTrackedMaterials>
local trackedMaterials = {}
---@type SkillUpTracked[]
local trackedNeeds = {}
local materialsEpoch = 0
local hasLimitedReagents = false

ns.WhenStale("trackedNeeds", function()
	materialsEpoch = materialsEpoch + 1
end)

ns.WhenStaleObserver("bags", function()
	if hasLimitedReagents then
		materialsEpoch = materialsEpoch + 1
	end
end)

-- The plan of every tracked profession of this character with the reagents it
-- still needs, so it follows skill, target and prices.
---@return SkillUpTracked[]
---@return boolean pending
---@return boolean waitingForFirstPlan
function ns.TrackedNeeds()
	local professions = ns.RouteProfessions()
	local tracked = {}
	for skillLine, profession in pairs(professions) do
		if ns.IsTracked(skillLine) then
			tracked[#tracked + 1] = profession
		end
	end
	table.sort(tracked, function(a, b)
		return a.name < b.name
	end)
	local pending, waiting, changed = false, false, false
	local ready, materials = {}, {}
	hasLimitedReagents = false
	for _, profession in ipairs(tracked) do
		local plan, refreshing = ns.TrackedPlan(profession)
		pending = pending or refreshing
		if plan then
			local cached = trackedMaterials[plan]
			local revision = plan.revision or 0
			local tools = table.concat(ns.MissingToolItems(plan), ",")
			-- Keep the committed materials during a refresh. Re-expanding stale routes here would
			-- price their subcrafts on the UI's frame before the planner gets its first slice.
			if
				not cached
				or cached.revision ~= revision
				or cached.tools ~= tools
				or (cached.epoch ~= materialsEpoch and not refreshing)
			then
				local items = ns.RouteReagents(plan)
				local limited = false
				for _, item in ipairs(items) do
					if item.allocatedPrice then
						limited = true
						break
					end
				end
				cached = {
					entry = { plan = plan, items = items },
					revision = revision,
					tools = tools,
					epoch = materialsEpoch,
					limited = limited,
				}
			end
			materials[plan] = cached
			ready[#ready + 1] = cached.entry
			changed = changed or trackedNeeds[#ready] ~= cached.entry
			hasLimitedReagents = hasLimitedReagents or cached.limited
		else
			waiting = waiting or refreshing
		end
	end
	if changed or #ready ~= #trackedNeeds then
		trackedNeeds, trackedMaterials = ready, materials
	end
	return trackedNeeds, pending, waiting
end

-- What the open merchant sells for gold of the tracked reagents still missing.
-- Two professions sharing a reagent need both amounts.
---@return {index: integer, count: integer, cost: number}[]?
local function MerchantPurchases()
	local tracked, _, waiting = ns.TrackedNeeds()
	if waiting and #tracked == 0 then
		return nil
	end
	local missing = ns.RouteDemand.Shortfalls(tracked)
	local purchases = {}
	for index = 1, GetMerchantNumItems() do
		local itemID = GetMerchantItemID(index)
		local info = C_MerchantFrame.GetItemInfo(index)
		local count = itemID and missing[itemID]
		if
			count
			and count > 0
			and info
			and info.price
			and info.price > 0
			and info.stackCount
			and info.stackCount > 0
			and not info.hasExtendedCost
		then
			local stack = info.stackCount
			count = math.ceil(count / stack) * stack
			if info.numAvailable and info.numAvailable >= 0 then
				count = math.min(count, info.numAvailable * stack)
			end
			if count > 0 then
				purchases[#purchases + 1] = { index = index, count = count, cost = info.price * count / stack }
			end
		end
	end
	return purchases
end

-- The Reagents page lists what to buy. Purchases go through the native Merchant tab because
-- BuyMerchantItem is protected and addon calls can block the player's own purchases (#327).
-- Stock content is hidden by alpha so Blizzard keeps control of what is shown.

---@class SkillUpMerchantItemButton : Button
---@field icon Texture # The intrinsic ItemButton's icon; the older ItemButtonTemplate calls it Icon.
---@field Count FontString
---@field SplitStack fun()?
---@field merchantIndex integer?

---@class SkillUpMerchantItemFrame : Frame
---@field Name FontString
---@field ItemButton SkillUpMerchantItemButton

---@class SkillUpMerchantCell
---@field frame SkillUpMerchantItemFrame
---@field button SkillUpMerchantItemButton
---@field icon Texture
---@field name FontString
---@field price FontString

---@class SkillUpMerchantPage : Frame
---@field Items SkillUpMerchantCell[]

-- Two columns of five merchant cells, at the stock item frame's own size and gaps.
-- The template the merchant window's own tabs inherit in the client's Mainline MerchantFrame.xml. The Vanilla
-- CharacterFrameTabButtonTemplate is not loaded by the Forever client, so CreateFrame would fail on every open.
local TAB_TEMPLATE = "PanelTabButtonTemplate"
local CELLS_PER_PAGE = 10
local CELL_WIDTH, CELL_HEIGHT = 153, 44
local ROW_GAP = 8
local CELL_INSET, CELL_TOP = 4, -9
-- The stock window's page row, which the page covers. The buyback cell stays: it sits in the bottom bar with the
-- repair buttons, outside the page, where a cell hidden by alpha alone would still buy back on a click.
local STOCK_CONTENT = { "MerchantPageText", "MerchantPrevPageButton", "MerchantNextPageButton" }

---@type SkillUpMerchantPage?
local merchantPage
---@type Button?
local merchantTab
---@type Button?
local merchantCover
---@type Frame?
local coveredTab
local merchantSelected = false
---@type {index: integer, count: integer, cost: number}[]
local merchantPurchases = {}
local merchantPageIndex, merchantPageCount = 1, 1

---@type fun(selected: boolean)
local SelectMerchantTab

-- The cover over the stock tab that was selected before this one. It is our own copy in the unselected art, so
-- Merchant and Buyback never look selected beside Reagents, and a click on it returns to that tab.
local function HideCover()
	if coveredTab then
		coveredTab:SetAlpha(1)
		coveredTab = nil
	end
	if merchantCover then
		merchantCover:Hide()
	end
end

---@param tabID integer
local function ShowCover(tabID)
	local native = _G["MerchantFrameTab" .. tabID] --[[@as Button?]]
	if not (native and native:IsShown()) then
		HideCover()
		return
	end
	if not merchantCover then
		local cover = CreateFrame("Button", "SkillUpForeverMerchantTabCover", MerchantFrame, TAB_TEMPLATE)
		merchantCover = cover --[[@as Button]]
		ns.WireTabTooltip(merchantCover)
		merchantCover:Hide()
		merchantCover:SetScript("OnClick", function()
			SelectMerchantTab(false)
		end)
	end
	if coveredTab and coveredTab ~= native then
		coveredTab:SetAlpha(1)
	end
	merchantCover:SetText(native:GetText() or "")
	PanelTemplates_DeselectTab(merchantCover)
	merchantCover:Show()
	if merchantCover.SetFrameLevel then
		merchantCover:SetFrameLevel(native:GetFrameLevel() + 1)
	end
	merchantCover:ClearAllPoints()
	merchantCover:SetPoint("TOPLEFT", native, "TOPLEFT")
	merchantCover:SetSize(native:GetWidth(), native:GetHeight())
	native:SetAlpha(0)
	coveredTab = native
end

-- The stock content frames stay where Blizzard put them; alpha keeps which ones Blizzard shows and leaves the
-- window's height, page and scroll alone when the player goes back.
---@param hidden boolean
local function HideStockContent(hidden)
	local alpha = hidden and 0 or 1
	-- The merchant names its slots in order, including extra slots created by wider layouts.
	local index = 1
	local item = rawget(_G, "MerchantItem" .. index)
	while item do
		item:SetAlpha(alpha)
		index = index + 1
		item = rawget(_G, "MerchantItem" .. index)
	end
	for _, name in ipairs(STOCK_CONTENT) do
		local frame = _G[name]
		if frame then
			frame:SetAlpha(alpha)
		end
	end
end

---@param selected boolean
SelectMerchantTab = function(selected)
	if selected and (not ns.db.merchantButton or #merchantPurchases == 0 or not merchantTab) then
		selected = false
	end
	if selected == merchantSelected then
		return
	end
	merchantSelected = selected
	if selected then
		---@cast merchantTab Button
		---@cast merchantPage SkillUpMerchantPage
		PanelTemplates_SelectTab(merchantTab)
		HideStockContent(true)
		merchantPage:Show()
		ShowCover(MerchantFrame.selectedTab or 1)
	else
		if merchantPage then
			merchantPage:Hide()
		end
		HideCover()
		HideStockContent(false)
		if merchantTab then
			PanelTemplates_DeselectTab(merchantTab)
		end
	end
end

---@param index integer
---@return SkillUpMerchantCell
local function CreateMerchantCell(index)
	-- The merchant's own item cell: its slot, label art, name and item button. Its click buys, which the addon
	-- never does, so the scripts the template brought are replaced by a tooltip only.
	-- Named, as the template names its regions and item button after the cell ("$parentName").
	local name = "SkillUpForeverMerchantItem" .. index
	local frame = CreateFrame("Frame", name, merchantPage, "MerchantItemTemplate") --[[@as SkillUpMerchantItemFrame]]
	frame:SetSize(CELL_WIDTH, CELL_HEIGHT)
	local button = frame.ItemButton --[[@as SkillUpMerchantItemButton]]
	-- The template's own money frame and alternate currency frame are not used: the cost of the whole stack is
	-- one coin string under the name.
	for _, child in ipairs({ frame:GetChildren() }) do
		if child ~= button and child ~= frame.Name then
			child:Hide()
		end
	end
	button:SetScript("OnClick", nil)
	button:SetScript("OnDragStart", nil)
	button.SplitStack = nil
	button:SetScript("OnEnter", function(self)
		if not self.merchantIndex then
			return
		end
		local tooltip = ns.OwnTooltip(self, "ANCHOR_RIGHT")
		tooltip:SetMerchantItem(self.merchantIndex)
		tooltip:Show()
	end)
	button:SetScript("OnLeave", ns.HideOwnedTooltip)
	-- The template's ItemButton is the client's intrinsic ItemButton, whose icon region is `icon` (lowercase, named
	-- $parentIconTexture), where the older ItemButtonTemplate called it `Icon`. The client's own reader finds either,
	-- so the cell keeps the region itself instead of a key the template may not have (#447).
	local icon = GetItemButtonIconTexture(button) --[[@as Texture]]
	local price = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	price:SetPoint("TOPLEFT", frame.Name, "BOTTOMLEFT", 0, 0)
	return { frame = frame, button = button, icon = icon, name = frame.Name, price = price }
end

local RenderMerchantPage

local function EnsureMerchantFrames()
	if merchantTab then
		return
	end
	-- Selecting either stock tab leaves our page; the stock click runs first, so its content is already back.
	for index = 1, 2 do
		local stock = _G["MerchantFrameTab" .. index]
		if stock then
			stock:HookScript("OnClick", function()
				SelectMerchantTab(false)
			end)
		end
	end
	local tab = CreateFrame("Button", "SkillUpForeverMerchantTab", MerchantFrame, TAB_TEMPLATE)
	merchantTab = tab --[[@as Button]]
	ns.WireTabTooltip(merchantTab)
	merchantTab:SetID(3)
	merchantTab:SetText(L["Reagents"])
	merchantTab:SetPoint("LEFT", _G["MerchantFrameTab2"], "RIGHT", -16, 0)
	merchantTab:SetScript("OnClick", function()
		SelectMerchantTab(true)
	end)
	PanelTemplates_DeselectTab(merchantTab)

	merchantPage = CreateFrame("Frame", "SkillUpForeverMerchantPage", MerchantFrame) --[[@as SkillUpMerchantPage]]
	merchantPage:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 7, -60)
	merchantPage:SetPoint("BOTTOMRIGHT", MerchantFrame, "BOTTOMRIGHT", -7, 52)
	merchantPage:SetFrameLevel(MerchantFrame:GetFrameLevel() + 10)
	merchantPage:EnableMouse(true)
	merchantPage:EnableMouseWheel(true)
	merchantPage:SetScript("OnMouseWheel", function(_, delta)
		if merchantPageCount <= 1 then
			return
		end
		local page = math.max(1, math.min(merchantPageCount, merchantPageIndex + (delta > 0 and -1 or 1)))
		if page ~= merchantPageIndex then
			merchantPageIndex = page
			RenderMerchantPage()
		end
	end)
	merchantPage:Hide()
	merchantPage.Items = {}
	for index = 1, CELLS_PER_PAGE do
		local cell = CreateMerchantCell(index)
		local left = index % 2 == 1
		local edge = left and "TOPLEFT" or "TOPRIGHT"
		local row = math.floor((index - 1) / 2)
		cell.frame:SetPoint(
			edge,
			merchantPage,
			edge,
			left and CELL_INSET or -CELL_INSET,
			CELL_TOP - row * (CELL_HEIGHT + ROW_GAP)
		)
		merchantPage.Items[index] = cell
	end

	local hint = merchantPage:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	hint:SetPoint("BOTTOMLEFT", merchantPage, "BOTTOMLEFT", CELL_INSET, 33)
	hint:SetPoint("BOTTOMRIGHT", merchantPage, "BOTTOMRIGHT", -CELL_INSET, 33)
	hint:SetJustifyH("CENTER")
	hint:SetText(L["Buy these items on the Merchant tab."])
end

-- The page shows what the merchant sells that the routes still need, with the price for each quantity.
-- More than ten kinds page with the wheel so every one is reachable.
RenderMerchantPage = function()
	merchantPageCount = math.max(1, math.ceil(#merchantPurchases / CELLS_PER_PAGE))
	if merchantPageIndex > merchantPageCount then
		merchantPageIndex = merchantPageCount
	end
	---@cast merchantPage SkillUpMerchantPage
	local first = (merchantPageIndex - 1) * CELLS_PER_PAGE
	for index, cell in ipairs(merchantPage.Items) do
		local purchase = merchantPurchases[first + index]
		if purchase then
			local itemID = GetMerchantItemID(purchase.index)
			local info = C_MerchantFrame.GetItemInfo(purchase.index)
			cell.name:SetText((info and info.name) or C_Item.GetItemNameByID(itemID) or UNKNOWN)
			cell.price:SetText(C_CurrencyInfo.GetCoinTextureString(purchase.cost))
			cell.button.merchantIndex = purchase.index
			local icon = (info and info.texture) or C_Item.GetItemIconByID(itemID)
			if icon then
				cell.icon:SetTexture(icon) -- art-ok: an item icon keeps its own square shape
			else
				cell.icon:SetTexture(nil) -- art-ok: clears another item's icon, so no shape is drawn
			end
			cell.button.Count:SetText(purchase.count > 1 and tostring(purchase.count) or "")
			cell.frame:Show()
		else
			cell.button.merchantIndex = nil
			cell.button.Count:SetText("")
			cell.frame:Hide()
		end
	end
end

local function RefreshMerchant()
	local shown = MerchantFrame ~= nil and MerchantFrame:IsShown()
	local purchases = {}
	if ns.db.merchantButton and shown then
		local available = MerchantPurchases()
		if not available then
			merchantPurchases = {}
			if merchantSelected then
				RenderMerchantPage()
			end
			return
		end
		purchases = available
	end
	merchantPurchases = purchases
	if #purchases == 0 then
		SelectMerchantTab(false)
		if merchantTab then
			merchantTab:Hide()
		end
		if merchantPage then
			merchantPage:Hide()
		end
		return
	end
	EnsureMerchantFrames()
	RenderMerchantPage()
	---@cast merchantTab Button
	merchantTab:Show()
	if merchantSelected then
		---@cast merchantPage SkillUpMerchantPage
		merchantPage:Show()
		HideStockContent(true)
		ShowCover(MerchantFrame.selectedTab or 1)
	end
end

---@return boolean
function ns.TrackerAttached()
	return module ~= nil and ForeverCore.TrackerHost.IsAttached(module)
end

-- A burst of bag, skill or recipe events marks the tracker dirty many times in one frame; the host already
-- lays it out once, and the merchant tab is rebuilt once too, after the burst, so each event is not a
-- replan of every tracked route. A closed merchant takes the immediate path, since there is nothing to draw.
local merchantPending = false
-- Price route writes only its own temporary list while its search runs; the kept lists catch up once the house closes.
local keptListsDeferred = false
local function RefreshTracker()
	keptListsDeferred = keptListsDeferred or ns.DeferKeptAuctionLists()
	if not keptListsDeferred then
		ns.SyncAuctionShoppingLists()
	end
	-- The switch turned off lays the section out too: its empty layout is what hides it.
	if module then
		module:MarkDirty()
	end
	if not (ns.db.merchantButton and MerchantFrame ~= nil and MerchantFrame:IsShown()) then
		RefreshMerchant()
		return
	end
	if merchantPending then
		return
	end
	merchantPending = true
	C_Timer.After(0, function()
		merchantPending = false
		RefreshMerchant()
	end)
end

-- The saved choice itself, without the client's click sound: the public API sets it quietly.
---@param skillLine integer
---@param tracked boolean
function ns.SetTracked(skillLine, tracked)
	-- false is kept, not dropped: it is the player saying stop, which AutoTrack honours.
	ns.db.trackedProfessions[skillLine] = tracked
	ns.Changed("tracking")
end

-- An explicit Track click reveals the section, even when the player previously hid it.
---@param skillLine integer
---@param tracked boolean
function ns.SetTrackedByPlayer(skillLine, tracked)
	if tracked and not ns.db.showTracker then
		ns.SetOption("showTracker", true)
	end
	ns.SetTracked(skillLine, tracked)
	PlaySound(tracked and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
end

-- Gathering Guide Forever's hand-off API (version 1), when that addon is loaded.
---@return GatheringGuideForeverAPI?
local function GatheringGuide()
	local guide = GatheringGuideForever
	local api = type(guide) == "table" and guide.API
	if type(api) == "table" and api.version == 1 and type(api.Farm) == "function" then
		return api
	end
	return nil
end

-- The gathered reagents a route still lacks, by item name, for Gathering Guide's farm list. Its API takes English
-- names, so only an English client can name them; nil when there is nothing to hand over.
---@param items SkillUpNeededItem[]
---@return table<string, integer>?
local function GatherShortfall(items)
	local locale = GetLocale()
	if locale ~= "enUS" and locale ~= "enGB" then
		return nil
	end
	---@type table<string, integer>
	local farm = {}
	local any = false
	for _, item in ipairs(items) do
		if item.source == "gather" then
			local short = math.ceil(item.need - (ns.RouteDemand.Held(item) or 0))
			local name = ns.Readable(C_Item.GetItemNameByID(item.itemID))
			if short > 0 and type(name) == "string" then
				farm[name] = (farm[name] or 0) + short
				any = true
			end
		end
	end
	return any and farm or nil
end

---@class SkillUpModuleMixin : SkillUpTrackerModule
local ModuleMixin = { headerText = L["Profession reagents"] }

---@param target ForeverTrackerTarget
---@param menu ForeverTrackerMenuBuilder
local function TrackerMenu(target, menu)
	local block = target.block --[[@as SkillUpTrackerBlock?]]
	if not block then
		menu:Title(L["Profession reagents"])
		menu:Open(L["Open"], function()
			return ns.OpenRoute(ns.OpenSkillLine() or next(ns.RouteProfessions()))
		end)
		return
	end
	menu:Title(block.profession)
	-- Only while this profession is open: the client crafts from the open one.
	local craft = ns.NextCraft(block.plan)
	local recipeID = craft.recipeID
	if recipeID then
		---@cast recipeID integer
		-- A menu callback runs as addon code, so calling the protected craft API here taints the client's
		-- craft path (#313). Open the recipe instead: its own Craft button then crafts securely.
		menu:Action(craft.text, function()
			local profession = ns.RouteProfessions()[block.id]
			local fresh = profession and ns.NextCraft(ns.PlanRoute(profession))
			if fresh and fresh.recipeID then
				ns.ShowRecipe(fresh.recipeID, true)
			end
		end)
	end
	-- The layout picked by straight line; a click ranks by travel time.
	local first = block.steps[1]
	local npc = first and first.nearest()
	if npc then
		local label = first.book and string.format(L["Waypoint to a vendor: %s"], first.book)
			or first.quest and string.format(L["Waypoint to the quest giver: %s"], first.quest)
			or L["Waypoint to a trainer"]
		menu:Action(label, function()
			ns.SetWaypoint((first.nearest(true)) or npc)
		end)
	end
	for _, item in ipairs(block.vendorMissing) do
		menu:Action(string.format(L["Waypoint to a vendor: %s"], item.name), function()
			ns.SetWaypoint(item.selected and item.vendor or ns.NearestVendor(item.itemID, true) or item.vendor)
		end)
	end
	local guide = GatheringGuide()
	local farm = guide and GatherShortfall(block.items)
	if guide and farm then
		menu:Action(L["Farm gathered materials in Gathering Guide"], function()
			guide.Farm(farm)
		end)
	end
	-- Recipes left out with Not this recipe on the route page, each with Show again.
	local pinned = #ns.PinnedRecipes(block.id)
	if pinned > 0 then
		ns.AddPinnedMenu(menu:Submenu(string.format(L["Pinned (%d)"], pinned)), block.id)
	end
	local skipped = #ns.SkippedRecipes(block.id)
	if skipped > 0 then
		ns.AddSkippedMenu(menu:Submenu(string.format(L["Skipped (%d)"], skipped)), block.id)
	end
	menu:Open(L["Open"], function()
		return ns.OpenRoute(block.id)
	end)
	menu:End(L["Stop tracking"], function()
		ns.SetTrackedByPlayer(block.id, false)
	end)
end

-- ForeverCore's shared line template: an objective line that takes the mouse, in a template of its own so the
-- tracker's pooling never mixes these lines with Blizzard's or another section's. Each embedded ForeverCore declares
-- it under its own name, so it is read from the running copy, never written out (cjber/forever-core#964).
---@return string
local function LineTemplate()
	return ForeverCore.TrackerLine.template
end

-- A left click on the line sets a waypoint to the NPC `nearest` picks, by travel
-- time, and hovering names it. `steps` lists the training steps, so the tooltip can name the rest under
-- *Also train* (#557). Picked when used, never while the tracker redraws.
---@param line Frame
---@param title string
---@param label string
---@param nearest fun(): integer?
---@param steps? SkillUpTrackerStep[] the training steps, the rest listed on the tooltip
local function Waypointed(line, title, label, nearest, steps)
	ForeverCore.TrackerLine.SetInteractive(line, {
		onClick = function()
			local npcID = nearest()
			if npcID then
				ns.SetWaypoint(npcID)
			end
		end,
		tooltip = function(self)
			local tooltip = ns.OwnTooltip(self, "ANCHOR_LEFT")
			GameTooltip_SetTitle(tooltip, title)
			ns.AddNearest(tooltip, label, nearest())
			if steps and #steps > 1 then
				GameTooltip_AddBlankLineToTooltip(tooltip)
				GameTooltip_AddNormalLine(tooltip, L["Also train"])
				for index = 2, #steps do
					GameTooltip_AddNormalLine(tooltip, steps[index].text)
				end
			end
			tooltip:Show()
		end,
	})
	line:SetScript("OnLeave", ns.HideOwnedTooltip)
end

-- The item names the tracker draws. One that has not loaded is asked for and remembered, so item data that names
-- it redraws the section once; item data for anything else, which every tooltip hover raises, leaves it alone (#526).
---@type table<integer, true>
local waitingNames = {}
---@param itemID integer
---@return string?
local function TrackerName(itemID)
	local name = C_Item.GetItemNameByID(itemID)
	if not name then
		waitingNames[itemID] = true
		ns.RequestItemData(itemID)
	end
	return name
end

-- Only a name the section is waiting for changes what it shows; the rest of a hover's item data is no reason to
-- lay the tracker out again.
ns.WhenEvent("ITEM_DATA_LOAD_RESULT", function()
	local arrived = false
	for itemID in pairs(waitingNames) do
		if C_Item.GetItemNameByID(itemID) then
			waitingNames[itemID] = nil
			arrived = true
		end
	end
	return arrived and "trackerNames" or nil
end)

-- The ranks and recipes to train, in the order the route page lists them, each with where to go for it:
-- a trainer, or the vendor of a rank's book.
---@param plan SkillUpPlan
---@return SkillUpTrackerStep[]
local function TrainingSteps(plan)
	local steps = {}
	local profession = plan.profession
	for _, step in ipairs(plan.steps) do
		local rank, training = step.rank, step.training
		if rank then
			if rank.book then
				TrackerName(rank.book)
			end
			steps[#steps + 1] = {
				text = ns.RankText(rank),
				book = rank.book and ns.RankBookName(rank),
				quest = rank.quest and ns.RankQuestName(rank),
				nearest = function(byTravel)
					return ns.NearestForRank(profession, rank, byTravel)
				end,
			}
		elseif training then
			local name = C_Spell.GetSpellName(training.recipeID) or string.format(L["recipe %d"], training.recipeID)
			if training.scroll then
				local scroll = training.scroll
				---@cast scroll integer
				local scrollName = TrackerName(scroll)
				if not scrollName then
					scrollName = string.format(L["item %d"], scroll)
				end
				steps[#steps + 1] = {
					text = string.format(L["Buy %s at %d"], scrollName, training.usedAt),
					-- An auction house pattern has no NPC to go to.
					nearest = function(byTravel)
						if training.source == "auction" then
							return nil, L["Auction house"]
						end
						return ns.NearestScrollVendor(training.recipeID, byTravel), L["Nearest vendor"]
					end,
				}
			else
				steps[#steps + 1] = {
					text = string.format(L["Train %s at %d"], name, training.usedAt),
					nearest = function(byTravel)
						return (ns.NearestRecipeTrainer(profession, training.recipeID, byTravel)), L["Nearest trainer"]
					end,
				}
			end
		end
	end
	return steps
end

-- Compact, quest style, under "Tailoring to 125": the next thing to train, then
-- only the reagents still missing, as "12/20 Linen Cloth". The page has the rest.
---@param self SkillUpTrackerModule
---@param entry SkillUpTracked
---@return boolean
local function LayoutEntry(self, entry)
	local plan = entry.plan
	local info = plan.profession
	local block = self:GetBlock(info.skillLine)
	block.profession, block.items = info.name, entry.items
	block.vendorMissing, block.plan = {}, plan
	block:SetHeader(string.format(L["%s to %d"], info.name, plan.target))
	local steps = TrainingSteps(plan)
	block.steps = steps
	if #steps > 0 then
		local more = #steps > 1
				and string.format(" |cff808080(%s)|r", string.format(L["+%d more to train"], #steps - 1))
			or ""
		local first = steps[1]
		local npc, label = first.nearest()
		local line = block:AddObjective("Train", first.text .. more, npc and LineTemplate() or nil)
		if npc then
			Waypointed(line, first.text, label, function()
				return (first.nearest(true))
			end, steps)
		end
	end
	local shown = 0
	for _, item in ipairs(entry.items) do
		local have = ns.RouteDemand.Held(item)
		if have == nil or have < item.need then
			if shown == MAX_OBJECTIVES then
				block:AddObjective("Extra", "...", nil, nil, OBJECTIVE_DASH_STYLE_HIDE)
				break
			end
			shown = shown + 1
			local name = TrackerName(item.itemID)
			if not name then
				name = string.format(L["item %d"], item.itemID)
			end
			local gather = item.source == "gather" and string.format(" |cff808080(%s)|r", L["gather"]) or ""
			local vendor = ns.RouteDemand.Vendors(item)[1]
			local text = string.format("%s/%d %s%s", have == nil and "?" or tostring(have), item.need, name, gather)
			local objective = item.allocatedPrice
					and (item.source .. item.itemID .. ":" .. (item.allocatedPrice.vendor or 0))
				or item.itemID
			local line = block:AddObjective(objective, text, vendor and LineTemplate() or nil)
			if vendor then
				Waypointed(line, name, L["Nearest vendor"], function()
					return ns.RouteDemand.Vendors(item, true)[1]
				end)
				block.vendorMissing[#block.vendorMissing + 1] = {
					name = name,
					itemID = item.itemID,
					vendor = vendor,
					selected = item.allocatedPrice ~= nil and item.allocatedPrice.vendor ~= nil,
				}
			end
		end
	end
	local blocked = ns.RouteBlocked(plan)
	if blocked then
		block:AddObjective("Blocked", blocked)
	elseif shown == 0 then
		block:AddObjective("Ready", L["Reagents in hand"], nil, nil, nil, OBJECTIVE_TRACKER_COLOR.Complete)
	end
	return self:LayoutBlock(block)
end

function ModuleMixin:LayoutContents()
	-- What this layout draws is what the section can now be waiting for; names from an earlier layout are gone.
	for itemID in pairs(waitingNames) do
		waitingNames[itemID] = nil
	end
	if not ns.db.showTracker then
		return
	end
	-- A route that cannot be drawn raises through the shared host, which records the failure in SkillUp's journal
	-- and still lays out the sections below this one.
	for _, entry in ipairs(ns.TrackedNeeds()) do
		if not LayoutEntry(self, entry) then
			return
		end
	end
end

local function CreateModule()
	-- ForeverCore builds and attaches the section after saved variables load, so no tracker frame, no shared host
	-- and no old table is this file's problem: core records the first two and offers the third once. The column's
	-- scale, Lock and position were SkillUp's before ForeverCore kept them, so the player keeps the layout they
	-- chose.
	local created = ForeverCore.TrackerSection.Create("SkillUpForeverObjectiveTracker", ModuleMixin, {
		header = ModuleMixin.headerText,
		show = {
			get = function()
				return ns.db.showTracker
			end,
			set = function(shown)
				ns.SetOption("showTracker", shown)
			end,
			where = L["Show tracked professions"],
		},
		contract = { menu = TrackerMenu },
		legacy = function()
			return ns.db
		end,
		legacyKey = "trackerHost",
		safeCall = ns.core.SafeCall,
		onUnattached = function()
			ns.Print(L["couldn't add tracked reagents to the objective tracker; please report it."])
		end,
	})
	if not created then
		return
	end
	---@cast created SkillUpTrackerModule
	module = created
	-- A fresh session writes each tracked route's Auctionator list once.
	ns.AfterEvents(function()
		C_Timer.After(0, ns.SyncAuctionShoppingLists)
	end, "PLAYER_ENTERING_WORLD", "VARIABLES_LOADED")
end

function ns.InitShopping()
	CreateModule()
	ns.WhenStale("tracker", RefreshTracker)
	ns.WhenEvent("AUCTION_HOUSE_CLOSED", function()
		if keptListsDeferred then
			keptListsDeferred = false
			ns.SyncAuctionShoppingLists()
		end
	end)
end


end
FT.embedded.SkillUpForever:Add("SkillUpForever", Component, "UI/Shopping.lua")
