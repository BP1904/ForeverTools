-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
 ---@type string, SkillUpNamespace
local _, ns = ...

if ns.broken then
	return
end
local L = ns.L
---@type SkillUpRecipeList
local recipeList

---@type fun(row: SkillUpRecipeRow, data?: SkillUpRecipeNodeData)
local bindPreview

---@param recipeID integer
---@return integer
local function CraftableCount(recipeID)
	return ns.Readable(C_TradeSkillUI.GetCraftableCount(recipeID)) or 0
end

-- The native count starts where the label ends. Fit both before offering the remaining space to our text: the
-- full text, else the short one, else none, so the recipe name is never cut for it.
---@param row SkillUpRecipeRow
---@param text FontString
---@param full string?
---@param short string?
---@param color ColorMixin?
local function FitLabel(row, text, full, short, color)
	local locked = row.LockedIcon:IsShown()
	---@type Region
	local anchor = row
	local inset, right = 4, row:GetRight()
	if locked then
		anchor, inset, right = row.LockedIcon, 2, row.LockedIcon:GetLeft()
	end
	local left = row.Label:GetLeft()
	if not (left and right) then
		text:Hide()
		return
	end
	local count = row.Count:IsShown() and row.Count:GetStringWidth() or 0
	local available = right - inset - left - count
	local nameWidth = math.max(1, math.min(row.Label:GetUnboundedStringWidth(), available))
	if row.Label:GetWidth() ~= nameWidth then
		row.Label:SetWidth(nameWidth)
	end
	local remaining = available - nameWidth - 4
	if not full or remaining <= 0 then
		text:Hide()
		return
	end
	text:SetText(full)
	-- Measure the natural text every time, including when the row is recycled (#979).
	local width = text:GetUnboundedStringWidth()
	if width > remaining and short then
		text:SetText(short)
		width = text:GetUnboundedStringWidth()
	end
	if width > remaining then
		text:Hide()
		return
	end
	text:ClearAllPoints()
	text:SetPoint("RIGHT", anchor, locked and "LEFT" or "RIGHT", -inset, 0)
	text:SetTextColor((color or HIGHLIGHT_FONT_COLOR):GetRGB())
	text:Show()
end

-- Our row text, keyed by the client's row rather than stored on it: a field an addon writes into a Blizzard
-- frame is a taint risk on that frame's own click path (#350), and the recipe row is the frame the player
-- clicks. A weak key lets a released row be collected.
---@type table<SkillUpRecipeRow, FontString>
local rowTexts = setmetatable({}, { __mode = "k" })
local tooltipWired = setmetatable({}, { __mode = "k" })

---@param row SkillUpRecipeRow
---@param elementData SkillUpTreeNode
local function DecorateRow(row, elementData)
	local data = elementData and elementData:GetData()
	bindPreview(row, data)
	if not data then
		return
	end
	local info = data.recipeInfo
	if not info then
		return
	end
	if not tooltipWired[row] then
		row:HookScript("OnLeave", ns.HideOwnedTooltip)
		row:HookScript("OnHide", ns.HideOwnedTooltip)
		tooltipWired[row] = true
	end

	local recipeInfo = Professions.GetHighestLearnedRecipe(info) or info
	local entry = recipeInfo.skillUpUnlearned

	-- The client's own count says how many the bags can make; give it the parentheses the list reads better
	-- with, and keep it whether or not our row text is on.
	local count = not entry and CraftableCount(recipeInfo.recipeID) or 0
	if count > 0 then
		row.Count:SetFormattedText(" (%d) ", count)
		row.Count:Show()
	else
		row.Count:Hide()
	end

	local text = rowTexts[row]
	if not text then
		text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight_NoShadow")
		text:SetJustifyH("RIGHT")
		rowTexts[row] = text
	end
	-- A recipe SkillUp added sits under the Unlearned divider, which already says it is not learned: its text is
	-- where and at what skill it is learned, grey like the names Blizzard greys.
	if entry then
		FitLabel(row, text, ns.LearnSourceText(entry), nil, GRAY_FONT_COLOR)
		-- Keep Blizzard's selection script off for these partial records. The addon-owned preview button handles
		-- clicks; the row can still raise its tooltip when the button is hidden.
		row:EnableMouse(false)
		row:SetMouseMotionEnabled(true)
		return
	end
	row:EnableMouse(true)
	if not ns.db.showRowText then
		text:Hide()
		return
	end
	local d = ns.Describe(recipeInfo, ns.SkillContext())
	FitLabel(row, text, ns.FormatRow(d), d.chance and ns.FormatRow(d, true) or nil, ns.RowColor(d))
end

-- Redraws the rows on screen from what they hold. A settings, price or profession change used to rebuild
-- the list through the crafting page's Init, which wrote Blizzard's recipe selection and schematic from
-- addon code: the craft path reads that state, so a potion or conversion could be refused until /reload
-- (#350). Nothing here changes the client's selection.
local function Redecorate()
	if not (recipeList and recipeList.ScrollBox and recipeList.ScrollBox.ForEachFrame) then
		return
	end
	recipeList.ScrollBox:ForEachFrame(function(row, elementData)
		if elementData and elementData.GetData then
			DecorateRow(row, elementData)
		end
	end)
end

---@type table<string, SkillUpSortKey>
local SORT_KEYS = {
	skill = function(recipeInfo, ctx)
		local t = ns.RangeThresholds(ctx, recipeInfo.recipeID)
		return t and t[1] or math.huge
	end,
	-- Trainers teach recipes in the order of the skill they need, so the highest range start is the one
	-- learned most recently (#486). The start is where a recipe can first be learned, not the client's
	-- placeholder first threshold (#519).
	newest = function(recipeInfo, ctx)
		local t = ns.RangeThresholds(ctx, recipeInfo.recipeID)
		return t and -t[1] or math.huge
	end,
	chance = function(recipeInfo, ctx)
		local chance = ns.Describe(recipeInfo, ctx).chance
		return chance and -chance or math.huge
	end,
	profit = function(recipeInfo)
		return ns.NetCost(recipeInfo.recipeID) or math.huge
	end,
	cost = function(recipeInfo, ctx)
		return ns.Describe(recipeInfo, ctx).perSkillUp or math.huge
	end,
}

-- One failure is said once, not on every redraw.
local warned = false
-- A sorted list goes into the client's own recipe list, so a click there is the client's own row click: it
-- selects through Blizzard's code from the player's hardware event, in one click. Nothing else selects cleanly on
-- this client: C_TradeSkillUI.OpenRecipe closes an open Professions window, and selecting from addon code taints
-- the craft path (#350, #840). Default puts the client's provider back in place, never through Init.
local replacing = false
---@type SkillUpTreeProvider?
local nativeProvider
---@type table<SkillUpTreeProvider, true>
local builtProviders = setmetatable({}, { __mode = "k" })
---@type table<integer, true>
local pendingLevels = {}

---@param node SkillUpTreeNode
---@param learned SkillUpRecipeNodeData[]
---@param unlearned SkillUpRecipeNodeData[]
---@param seen table<integer, boolean>
local function CollectRecipes(node, learned, unlearned, seen)
	for _, child in ipairs(node:GetNodes()) do
		local data = child:GetData()
		local info = data.recipeInfo
		if not info then
			CollectRecipes(child, learned, unlearned, seen)
		elseif not info.favoritesInstance and not seen[info.recipeID] then
			seen[info.recipeID] = true
			-- The client's own node data goes into the sorted provider: a table of ours would be the addon's,
			-- and the selection keeps it for the craft path to read (#350).
			local list = info.learned and learned or unlearned
			list[#list + 1] = data
		end
	end
end

-- The client's recipe search is a case-insensitive name filter, which it applies to its own rows before
-- handing us a provider. A bundled recipe the client does not list never reaches that filter, so it has to
-- pass the same test here or every search would leave it in the list.
---@param name string
---@param search string?
---@return boolean
local function MatchesSearch(name, search)
	if not search or search == "" then
		return true
	end
	return strfind(strlower(name), strlower(search), 1, true) ~= nil
end

-- Read the output, not the scroll that teaches the recipe. An active level range needs a known output level:
-- an uncached item cannot match yet, and ITEM_DATA_LOAD_RESULT refilters the list when the client has it.
---@param recipeID integer
---@param minimum number
---@param maximum number
---@return boolean
local function MatchesItemLevel(recipeID, minimum, maximum)
	if minimum == 0 and maximum == 0 then
		return true
	end
	local recipe = ns.RecipeData[recipeID]
	local output = recipe and recipe.output
	local level
	if output then
		local _, _, _, itemLevel = C_Item.GetItemInfo(output.itemID)
		level = itemLevel
		if not level then
			pendingLevels[output.itemID] = true
			ns.RequestItemData(output.itemID)
		end
	end
	return level ~= nil and level >= minimum and level <= maximum
end

---@param entry SkillUpUnlearnedRecipe
---@param ctx SkillUpContext
---@return boolean
local function CanGainSkill(entry, ctx)
	if ctx.capped then
		return false
	end
	local thresholds = ns.RangeThresholds(ctx, entry.recipeID, entry.thresholds)
	local chance = ns.Model.Chance(thresholds, ctx.skill)
	return chance ~= nil and chance > 0
end

-- The row data for one recipe the bundle knows this character has not learned.
---@param entry SkillUpUnlearnedRecipe
---@return TradeSkillRecipeInfo
local function UnlearnedInfo(entry)
	-- A row draws only these fields; the client's full recipe record needs data this recipe has never loaded.
	---@diagnostic disable-next-line: missing-fields
	return {
		recipeID = entry.recipeID,
		name = entry.name,
		learned = false,
		canSkillUp = false,
		skillUpUnlearned = entry,
	} --[[@as TradeSkillRecipeInfo]]
end

-- The bundled recipes missing from the client's list that pass the client's own filters, in the order
-- ns.UnlearnedRecipes sorted them. A recipe the client does not list has no node data of its own, so its row gets
-- our wrapper around it.
---@param seen table<integer, boolean>
---@param ctx SkillUpContext
---@return SkillUpRecipeNodeData[]
local function UnlearnedMissing(seen, ctx)
	local missing = {}
	-- The client's name filter, not the box: a level search such as "10-20" is an item level range to it.
	local search = C_TradeSkillUI.GetRecipeItemNameFilter()
	local getOnlySkillUps = C_TradeSkillUI.GetOnlyShowSkillUpRecipes
	local onlySkillUps = getOnlySkillUps and ns.Readable(getOnlySkillUps())
	local minimum, maximum = 0, 0
	if C_TradeSkillUI.GetRecipeItemLevelFilter then
		local low, high = C_TradeSkillUI.GetRecipeItemLevelFilter()
		minimum, maximum = low or 0, high or 0
	end
	for _, entry in ipairs(ns.UnlearnedRecipes(ctx)) do
		if
			not seen[entry.recipeID]
			and MatchesSearch(entry.name, search)
			and (not onlySkillUps or CanGainSkill(entry, ctx))
			and MatchesItemLevel(entry.recipeID, minimum, maximum)
		then
			seen[entry.recipeID] = true
			missing[#missing + 1] = { recipeInfo = UnlearnedInfo(entry) }
		end
	end
	return missing
end

---@param list SkillUpRecipeNodeData[]
---@param key SkillUpSortKey
---@param ctx SkillUpContext?
local function SortRecipes(list, key, ctx)
	local keys = {}
	for _, data in ipairs(list) do
		keys[data] = key(data.recipeInfo, ctx)
	end
	table.sort(list, function(a, b)
		if keys[a] ~= keys[b] then
			return keys[a] < keys[b]
		end
		local order = strcmputf8i(a.recipeInfo.name, b.recipeInfo.name)
		return order < 0 or (order == 0 and a.recipeInfo.recipeID < b.recipeInfo.recipeID)
	end)
end

-- The flat list: learned recipes in the chosen order, then the unlearned ones under Blizzard's divider, which
-- draws the "Unlearned" label itself.
---@param learned SkillUpRecipeNodeData[]
---@param unlearned SkillUpRecipeNodeData[]
---@return SkillUpTreeProvider
local function Flat(learned, unlearned)
	local sorted = CreateTreeDataProvider()
	for _, data in ipairs(learned) do
		sorted:Insert(data)
	end
	if #unlearned > 0 then
		sorted:Insert({ isDivider = true, dividerHeight = #learned > 0 and 70 or 30 })
		for _, data in ipairs(unlearned) do
			sorted:Insert(data)
		end
	end
	return sorted
end

-- The buff filter's default order: highest required level first, then the name SortRecipes breaks ties on.
---@param recipeInfo TradeSkillRecipeInfo
---@return number
local function BuffLevelKey(recipeInfo)
	return -(ns.BuffLevel(recipeInfo.recipeID) or 0)
end

-- Whether the buff filter narrows the open list. Only a profession with buff recipes is narrowed: one with none
-- keeps its full list (#1118).
---@return boolean
local function BuffFilter()
	if not ns.db.buffsOnly then
		return false
	end
	local base = C_TradeSkillUI.GetBaseProfessionInfo()
	return base ~= nil
		and ns.BuffProfessionLines()[ns.ProfessionSkillLine(base.professionName, base.professionID)] == true
end

-- Whether this part of the client's tree holds a recipe the list should keep. A favourites entry is a
-- recipe too, so its category stays even when every entry in it is one.
---@param node SkillUpTreeNode
---@return boolean
local function HasRecipe(node)
	for _, child in ipairs(node:GetNodes()) do
		local info = child:GetData().recipeInfo
		if info and info.learned then
			return true
		elseif not info and HasRecipe(child) then
			return true
		end
	end
	return false
end

-- The client's learned categories, copied as they are, with the unlearned recipes after them. A copy
-- loses Blizzard's sort comparator, so the order inserted here is the order drawn. A favourite is
-- copied into its favourites category and into its own category, as the native list draws it.
---@param source SkillUpTreeProvider
---@param extra SkillUpRecipeNodeData[]
---@return SkillUpTreeProvider
local function BuildCategories(source, extra)
	local copied = CreateTreeDataProvider()
	local count = 0
	---@param node SkillUpTreeNode
	---@param target SkillUpTreeProvider|SkillUpTreeNode
	local function Clone(node, target)
		local children, lastLearned = node:GetNodes(), 0
		for index, child in ipairs(children) do
			local info = child:GetData().recipeInfo
			if (info and info.learned) or (not info and HasRecipe(child)) then
				lastLearned = index
			end
		end
		for index, child in ipairs(children) do
			local data = child:GetData()
			if data.recipeInfo and data.recipeInfo.learned then
				count = count + 1
				-- The client's own node data, as in the sorted list: a table of ours would be the addon's and
				-- the selection keeps it for the craft path to read (#350).
				target:Insert(data)
			elseif data.categoryInfo then
				if HasRecipe(child) then
					local category = target:Insert({ categoryInfo = data.categoryInfo })
					if child.IsCollapsed and child:IsCollapsed() and category.SetCollapsed then
						category:SetCollapsed(true)
					end
					Clone(child, category)
				end
			elseif data.isDivider and index < lastLearned then
				target:Insert({ isDivider = true, dividerHeight = data.dividerHeight })
			elseif data.topPadding or data.bottomPadding then
				target:Insert({ topPadding = data.topPadding, bottomPadding = data.bottomPadding })
			end
		end
	end
	Clone(source:GetRootNode(), copied)
	if #extra > 0 then
		copied:Insert({ isDivider = true, dividerHeight = count > 0 and 70 or 30 })
		for _, data in ipairs(extra) do
			copied:Insert(data)
		end
	end
	return copied
end

-- The list SkillUp draws for the client's provider, or nil when the client's own list is already it.
---@param source SkillUpTreeProvider
---@param ctx SkillUpContext?
---@return SkillUpTreeProvider?
local function BuildProvider(source, ctx)
	pendingLevels = {}
	local buffs = BuffFilter()
	local key = SORT_KEYS[ns.db.sortMode]
	local unlearnedKey = SORT_KEYS[ns.db.unlearnedSortMode] or SORT_KEYS.skill
	local learned, unlearned, seen = {}, {}, {}
	CollectRecipes(source:GetRootNode(), learned, unlearned, seen)
	-- What the client lists unlearned stays, and the bundle's only with the setting on.
	if ns.db.showUnlearned and ctx then
		for _, data in ipairs(UnlearnedMissing(seen, ctx)) do
			unlearned[#unlearned + 1] = data
		end
	end
	if buffs then
		local level = UnitLevel("player") or 0
		for _, list in ipairs({ learned, unlearned }) do
			for index = #list, 1, -1 do
				if not ns.UsableBuff(list[index].recipeInfo.recipeID, level) then
					table.remove(list, index)
				end
			end
		end
		key = key or BuffLevelKey
	end
	SortRecipes(unlearned, unlearnedKey, ctx)
	if key then
		SortRecipes(learned, key, ctx)
		return Flat(learned, unlearned)
	end
	-- Default order keeps the client's learned categories, with every unlearned recipe after them in its own order.
	if #unlearned == 0 then
		return nil
	end
	return BuildCategories(source, unlearned)
end

-- What a row is: its recipe (and whether it is the favourites copy), its category, or its spacer. The builders make
-- new tables for categories, dividers and unlearned recipes on every build, so rows compare by this, not by table.
---@param data table
---@return string
local function RowKey(data)
	local info = data.recipeInfo
	if info then
		return "r" .. tostring(info.recipeID) .. (info.favoritesInstance and "f" or "") .. (info.learned and "" or "u")
	end
	if data.categoryInfo then
		return "c" .. tostring(data.categoryInfo.categoryID)
	end
	return ("s%s:%s:%s"):format(tostring(data.dividerHeight), tostring(data.topPadding), tostring(data.bottomPadding))
end

-- Whether two providers hold the same rows in the same order, depth first. A redraw that builds the list already
-- shown keeps the shown provider: replacing it clears the client's row selection, and only the client's own Init
-- selects again. Row text is drawn from the client's live data on each redraw, not from these nodes.
---@param a SkillUpTreeProvider
---@param b SkillUpTreeProvider
---@return boolean
local function SameRows(a, b)
	local left, right = {}, {}
	local function walk(node, out)
		for _, child in ipairs(node:GetNodes()) do
			out[#out + 1] = RowKey(child:GetData())
			walk(child, out)
		end
	end
	walk(a:GetRootNode(), left)
	walk(b:GetRootNode(), right)
	if #left ~= #right then
		return false
	end
	for index = 1, #left do
		if left[index] ~= right[index] then
			return false
		end
	end
	return true
end

-- Whether SkillUp may write the client's list now. A linked or guild window lists someone else's recipes. With the
-- gamepad interface on, the client's Create button was refused as tainted after the list was replaced (#313), and
-- replacing the provider refreshes the gamepad footer from addon execution, whose bindings then reach the global
-- binding stack when Professions closes (#967): the gamepad keeps the client's own order.
-- Sorting always runs otherwise, as in 1.15.8, with one known limitation: the client then selects a recipe while
-- walking SkillUp's rows, ItemButtonUtil's ItemContextChanged registry slot is left written as SkillUp's, and the
-- bank's free first tab purchase reads it (#1083, #1107). The README says to /reload and open the bank again;
-- recipe_preview_input_scenario proves the block.
---@return boolean
local function MayReorder()
	return not (C_TradeSkillUI.IsTradeSkillLinked() or C_TradeSkillUI.IsTradeSkillGuild() or ns.GamepadUI())
end

---@param err unknown
local function ReportBuildFailure(err)
	if ns.db.sortMode ~= "blizzard" then
		ns.SetOption("sortMode", "blizzard")
		ns.Print(string.format(L["sorting failed and has been turned off: %s"], tostring(err)))
	elseif not warned then
		warned = true
		ns.Print(string.format(L["listing unlearned recipes failed: %s"], tostring(err)))
	end
end

---@param scrollBox SkillUpRecipeScrollBox
local function ApplyList(scrollBox)
	if replacing then
		return
	end
	local source = scrollBox:GetDataProvider()
	if not (source and source.GetRootNode) then
		return
	end
	-- A provider the client built replaces the one we kept; ours replacing itself does not.
	if not builtProviders[source] then
		nativeProvider = source
	end
	-- While the list may not be written, nothing is built: the client's own list stays, or, when ours is up (the
	-- gamepad interface came on with the window open), the client's provider goes back once, as 1.15.8 did.
	local ok, built = true, nil
	if MayReorder() then
		-- Rebuild from the client's own provider, so a redraw never sorts or copies our own rows.
		local base = builtProviders[source] and nativeProvider or source
		ok, built = pcall(BuildProvider, base, ns.SkillContext())
	end
	if not ok then
		ReportBuildFailure(built)
		return
	end
	if not built then
		if builtProviders[source] and nativeProvider then
			replacing = true
			scrollBox:SetDataProvider(nativeProvider, ScrollBoxConstants.RetainScrollPosition)
			replacing = false
		end
		return
	end
	---@cast built SkillUpTreeProvider
	if builtProviders[source] and SameRows(source, built) then
		return
	end
	builtProviders[built] = true
	replacing = true
	scrollBox:SetDataProvider(built, ScrollBoxConstants.RetainScrollPosition)
	replacing = false
end

-- The list options at the bottom of Blizzard's own Filter menu, each written through its setting so the options
-- panel shows the same values. The same menu serves other recipe lists, so only the crafting page's dropdown gets it.
---@param owner Region
---@param rootDescription RootMenuDescriptionProxy
local function AddFilterMenu(owner, rootDescription)
	-- Blizzard's Filter menu is opened by the client's own gamepad footer, not by this addon. Entries added there are
	-- written by addon code, so the client would build that menu under our taint; the gamepad frame manager then takes
	-- the menu into its focus in the same call and writes its state as ours, and the next secure reader has its
	-- protected SetPreferredGamepadInteractTarget refused and blamed on this addon (#454). With the gamepad interface on
	-- the section adds nothing, and the settings stay in the addon's settings page.
	if not recipeList or owner ~= recipeList.FilterDropdown or ns.GamepadUI() then
		return
	end
	rootDescription:CreateDivider()
	for _, toggle in ipairs({
		{ "showUnlearned", L["List unlearned recipes"] },
		{ "buffsOnly", L["Only buffs for your level"] },
	}) do
		local key = toggle[1]
		rootDescription:CreateCheckbox(toggle[2], function()
			return ns.db[key] == true
		end, function()
			ns.SetOption(key, not ns.db[key])
			return MenuResponse.Refresh
		end)
	end
	rootDescription:CreateTitle(L["Sort recipes"])
	for _, option in ipairs(ns.SORT_OPTIONS) do -- menu-scroll-ok: SORT_OPTIONS is six fixed sort modes
		rootDescription:CreateRadio(option[2], function(mode)
			return ns.db.sortMode == mode
		end, function(mode)
			ns.SetOption("sortMode", mode)
			return MenuResponse.Refresh
		end, option[1])
	end
	local unlearned = rootDescription:CreateButton(L["Unlearned recipe order"])
	for _, option in ipairs(ns.UNLEARNED_SORT_OPTIONS) do -- menu-scroll-ok: two fixed orders
		unlearned:CreateRadio(option[2], function(mode)
			return ns.db.unlearnedSortMode == mode
		end, function(mode)
			ns.SetOption("unlearnedSortMode", mode)
			return MenuResponse.Refresh
		end, option[1])
	end
end

-- Adds the options to the client's Filter menu once, before Blizzard_Professions builds it. The section stays
-- registered whatever the input interface: registering it after the client built the menu refreshes that dropdown
-- from SkillUp's call, which writes the dropdown's callback state as ours.
function ns.InitRecipeList()
	Menu.ModifyMenu("MENU_PROFESSIONS_FILTER", AddFilterMenu)
end

function ns.AttachRecipeList()
	local craftingPage = ProfessionsFrame.CraftingPage --[[@as SkillUpCraftingPage]]
	recipeList = craftingPage.RecipeList
	bindPreview = ns.AttachRecipePreview(craftingPage)
	-- No iterateExisting: it calls back as (frame, data), not (owner, frame, data),
	-- and the list is still empty when Blizzard_Professions finishes loading.
	ScrollUtil.AddInitializedFrameCallback(recipeList.ScrollBox, function(_, row, elementData)
		DecorateRow(row, elementData)
	end, ns)
	recipeList.ScrollBox:RegisterCallback("OnDataProviderReassigned", function()
		ApplyList(recipeList.ScrollBox)
	end, ns)
	EventRegistry:RegisterCallback("Professions.RecipeListOnEnter", ns.ShowRecipeTooltip, ns)
	ns.WhenEvent("ITEM_DATA_LOAD_RESULT", function(itemID)
		if pendingLevels[itemID] then
			pendingLevels[itemID] = nil
			return "recipeFilter"
		end
	end)
	ns.WhenEvent("INPUT_DEVICE_INTERFACE_TRANSITION" --[[@as WowEvent]], function()
		if recipeList:IsVisible() then
			ApplyList(recipeList.ScrollBox)
		end
	end)
	-- A row setting, a price or a profession changed: redraw the rows and re-sort in place. Never rebuild
	-- the page through Blizzard's Init, which would write its recipe selection and schematic as ours (#350).
	ns.WhenStale("recipeList", function()
		if recipeList:IsVisible() and ProfessionsFrame.professionInfo then
			ApplyList(recipeList.ScrollBox)
			Redecorate()
		end
	end)
	ns.AttachRoute()
	ns.AttachGear()
	if ns.AttachBuffs then
		ns.AttachBuffs()
	end
	ns.AttachAuctionSearch()
	ns.AttachDetailsBar()
end


end
FT.embedded.SkillUpForever:Add("SkillUpForever", Component, "UI/RecipeList.lua")
