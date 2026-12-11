-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
 ---@type string, SkillUpNamespace
local _, ns = ...

if ns.broken then
	return
end
local L = ns.L
local PageParts = ns.PageParts

-- How far right of centre the route/reagents split sits.
local ROUTE_SHARE = 50
-- The Craft button keeps one label and one width, so a step's recipe and count never resize it.
local CRAFT_WIDTH = 100
local CRAFT_COUNT_WIDTH = 62
local TRAIN_ICON = "Interface\\Icons\\INV_Misc_Book_11"
local SKIPPED_ICON = "Interface\\Icons\\INV_Misc_Note_01"
-- Train and buy steps read gold, as the mockup shows them. A craft keeps its own difficulty colour and the next
-- one is marked by the row's highlight instead, so a gold name never reads as a yellow recipe (#574).
local GOLD = CreateColor(1, 0.82, 0)
-- A source a reagent's row can name with the client's own minimap art: there is no auction gavel.
local SOURCE_ICON = { auction = "auctioneer", vendor = "reagents" }

---@type SkillUpPage
local page
local selected -- skill line shown on the page
local pending = false
local LayoutHeader

---@param recipeID integer
---@return string
local function RecipeName(recipeID)
	return C_Spell.GetSpellName(recipeID) or string.format(L["recipe %d"], recipeID)
end

---@param itemID integer
---@return string
local function ItemName(itemID)
	local name = C_Item.GetItemNameByID(itemID)
	if not name then
		ns.RequestItemData(itemID)
		name = string.format(L["item %d"], itemID)
	end
	return name
end

---@param copper number?
---@return string
local function Money(copper)
	if copper == nil then
		return L["price unknown"]
	end
	return ns.FormatNet(ns.Model.RoundMoney(math.abs(copper)), copper < 0)
end

---@param recipeID integer
---@return SkillUpReagent?
local function Output(recipeID)
	local recipe = ns.RecipeData[recipeID]
	return recipe and recipe.output or nil
end

---@param recipeID integer
---@return fileID?
local function RecipeIcon(recipeID)
	local output = Output(recipeID)
	return output and C_Item.GetItemIconByID(output.itemID) or C_Spell.GetSpellTexture(recipeID)
end

---@param itemID integer
---@return ColorMixin?
local function QualityColor(itemID)
	local quality = C_Item.GetItemQualityByID(itemID)
	if not quality then
		return nil
	end
	local red, green, blue = C_Item.GetItemQualityColor(quality)
	return CreateColor(red, green, blue)
end

---@param tooltip GameTooltip
---@param left string
---@param right string
---@param rightColor ColorMixin?
local function AddLine(tooltip, left, right, rightColor)
	GameTooltip_AddColoredDoubleLine(tooltip, left, right, NORMAL_FONT_COLOR, rightColor or HIGHLIGHT_FONT_COLOR)
end

-- Not red when short: the route gets there before this step.
---@param tooltip GameTooltip
---@param profession SkillUpProfession
---@param reqSkill number?
local function RequiresLine(tooltip, profession, reqSkill)
	AddLine(tooltip, L["Requires"], reqSkill and string.format("%s (%d)", profession.name, reqSkill) or UNKNOWN)
end

-- The crafted item's own tooltip when there is one, else the recipe's name. Under the item's tooltip the
-- title is added only when it says more than the item's name already does.
---@param tooltip GameTooltip
---@param recipeID integer
---@param title string
local function RecipeTitle(tooltip, recipeID, title)
	local output = Output(recipeID)
	if output then
		tooltip:SetItemByID(output.itemID)
		GameTooltip_AddBlankLineToTooltip(tooltip)
		if title ~= C_Item.GetItemNameByID(output.itemID) then
			GameTooltip_AddNormalLine(tooltip, title)
		end
	else
		GameTooltip_SetTitle(tooltip, title)
	end
end

local BAND_LABELS = { orange = L["orange"], yellow = L["yellow"], green = L["green"], grey = L["grey"] }

-- "orange yellow green    120  132  145": each band's name and where it starts, in its colour.
---@param tooltip GameTooltip
---@param profession SkillUpProfession
---@param recipeID integer
local function AddBands(tooltip, profession, recipeID)
	local parts, names = {}, {}
	for index, band in ipairs(ns.RecipeBands(profession, recipeID)) do
		parts[index] = ns.COLORS[band.color]:WrapTextInColorCode(tostring(band.from))
		names[index] = ns.COLORS[band.color]:WrapTextInColorCode(BAND_LABELS[band.color])
	end
	if #parts > 0 then
		AddLine(tooltip, table.concat(names, " "), table.concat(parts, "  "))
	end
end

-- A recipe's own reagents with what the bags hold, one line each.
---@param tooltip GameTooltip
---@param recipeID integer
---@param crafts number
local function AddReagentLines(tooltip, recipeID, crafts)
	for _, reagent in ipairs(ns.Reagents(recipeID) or {}) do
		local name = C_Item.GetItemNameByID(reagent.itemID) or string.format(L["item %d"], reagent.itemID)
		local have = ns.Have(reagent.itemID)
		local need = reagent.quantity * crafts
		local color = have >= need and ns.COLORS.green or HIGHLIGHT_FONT_COLOR
		GameTooltip_AddColoredDoubleLine(
			tooltip,
			name,
			string.format("%d/%d", math.min(have, need), need),
			HIGHLIGHT_FONT_COLOR,
			color
		)
	end
end

-- The tools a recipe needs and the station it is made at, from the client. A tool the bags do not
-- hold is red, the same as the craft button's reason.
---@param tooltip GameTooltip
---@param recipeID integer
local function AddToolLines(tooltip, recipeID)
	for _, requirement in ipairs(ns.RecipeRequirements and ns.RecipeRequirements(recipeID) or {}) do
		local isTool = Enum.RecipeRequirementType ~= nil and requirement.type == Enum.RecipeRequirementType.Totem
		local color = requirement.met == false and ns.COLORS.red or HIGHLIGHT_FONT_COLOR
		AddLine(tooltip, isTool and L["Tool"] or L["Made at"], requirement.name, color)
	end
end

-- "Not this recipe", the way Adventure Guide Forever's "Not this quest" leaves a quest out: a right-click on any
-- step or suggestion that names a recipe leaves it out of every route on this character.
---@param recipeID integer
---@return fun(owner: Region, root: ForeverMenuDescription)
local function RecipeMenu(recipeID)
	return function(_, root)
		root:CreateTitle(RecipeName(recipeID))
		if not ns.IsLearned(recipeID) and not ns.GamepadUI() and selected == ns.OpenSkillLine() then
			root:CreateButton(L["Preview recipe"], function()
				ns.ShowRecipe(recipeID)
			end)
		end
		root:CreateButton(L["Not this recipe"], function()
			ns.SetSkipped(recipeID, true)
		end)
		local pinned = ns.PinPreference(recipeID) > 0
		root:CreateButton(pinned and L["Unpin recipe"] or L["Pin for skill-ups"], function()
			ns.SetPinned(recipeID, not pinned)
		end)
	end
end

---@param tooltip GameTooltip
local function AddSkipHint(tooltip)
	GameTooltip_AddInstructionLine(tooltip, L["Right-click to pin or skip this recipe."])
end

---@param tooltip GameTooltip
---@param profession SkillUpProfession
---@param craft SkillUpPlanCraft
local function CraftTooltip(tooltip, profession, craft)
	local recipeID = craft.recipeID
	RecipeTitle(tooltip, recipeID, RecipeName(recipeID))
	AddLine(tooltip, L["Crafts"], string.format(L["%d, from %d to %d"], craft.crafts, craft.from, craft.to))
	if (craft.skillUps or 1) > 1 then
		AddLine(tooltip, L["Skill points a craft"], tostring(craft.skillUps))
	end
	AddBands(tooltip, profession, recipeID)
	AddToolLines(tooltip, recipeID)
	GameTooltip_AddBlankLineToTooltip(tooltip)
	AddReagentLines(tooltip, recipeID, craft.crafts)
	AddLine(tooltip, L["Cost"], Money(ns.StepCost(recipeID, craft.crafts, craft)))
	if profession.skillLine == ns.OpenSkillLine() then
		local info = C_TradeSkillUI.GetRecipeInfo(recipeID)
		if (info and info.learned) or not ns.GamepadUI() then
			GameTooltip_AddInstructionLine(tooltip, L["Click to open the recipe."])
		end
	end
	AddSkipHint(tooltip)
end

---@param tooltip GameTooltip
---@param subcraft SkillUpSubCraft
local function SubCraftTooltip(tooltip, subcraft)
	local recipeID = subcraft.recipeID
	RecipeTitle(tooltip, recipeID, string.format(L["Craft %s"], RecipeName(recipeID)))
	AddLine(tooltip, L["Crafts"], tostring(subcraft.crafts))
	AddToolLines(tooltip, recipeID)
	GameTooltip_AddBlankLineToTooltip(tooltip)
	AddReagentLines(tooltip, recipeID, subcraft.crafts)
	AddSkipHint(tooltip)
end

---@param tooltip GameTooltip
---@param profession SkillUpProfession
---@param step SkillUpPlanTraining
local function TrainTooltip(tooltip, profession, step)
	if step.scroll then
		tooltip:SetItemByID(step.scroll)
		GameTooltip_AddBlankLineToTooltip(tooltip)
		GameTooltip_AddNormalLine(tooltip, string.format(L["Buy %s"], ItemName(step.scroll)))
	else
		RecipeTitle(tooltip, step.recipeID, string.format(L["Train %s"], RecipeName(step.recipeID)))
		GameTooltip_AddHighlightLine(tooltip, string.format(L["Taught by %s trainers."], profession.name))
	end
	local priceLabel = step.source == "auction" and L["Auction house"] or step.scroll and L["Price"] or L["Fee"]
	AddLine(tooltip, priceLabel, Money(step.fee))
	RequiresLine(tooltip, profession, step.reqSkill)
	AddLine(tooltip, L["First used at"], tostring(step.usedAt))
	AddBands(tooltip, profession, step.recipeID)
	-- An auction house pattern has no NPC to point at.
	if step.scroll and step.source ~= "auction" then
		ns.AddNearest(tooltip, L["Nearest vendor"], ns.NearestScrollVendor(step.recipeID, true))
	elseif not step.scroll then
		ns.AddRecipeTrainer(tooltip, profession, step.recipeID)
	end
	AddSkipHint(tooltip)
end

---@param tooltip GameTooltip
---@param profession SkillUpProfession
---@param rank SkillUpRank
local function RankTooltip(tooltip, profession, rank)
	GameTooltip_SetTitle(tooltip, string.format("%s %s", rank.name, profession.name))
	GameTooltip_AddHighlightLine(tooltip, string.format(L["Raises your skill cap to %d."], rank.cap))
	if rank.book then
		GameTooltip_AddNormalLine(tooltip, L["No trainer teaches this rank: a book does."])
	elseif rank.quest then
		GameTooltip_AddNormalLine(tooltip, L["No trainer teaches this rank: a quest does."])
		AddLine(tooltip, L["Quest"], ns.RankQuestName(rank))
	end
	local held = ns.RankHeld(rank)
	if held then
		GameTooltip_AddNormalLine(tooltip, L["You have this book: read it."])
	elseif not rank.quest then
		AddLine(tooltip, rank.book and L["Price"] or L["Fee"], Money(rank.fee))
	end
	RequiresLine(tooltip, profession, rank.reqSkill)
	if rank.level > 0 then
		local color = UnitLevel("player") < rank.level and RED_FONT_COLOR or HIGHLIGHT_FONT_COLOR
		AddLine(tooltip, L["Requires"], string.format(L["level %d"], rank.level), color)
	end
	if not held then
		local npcID, label = ns.NearestForRank(profession, rank, true)
		ns.AddNearest(tooltip, label, npcID)
	end
end

-- A waypoint to the nearest trainer teaching a recipe.
---@param profession SkillUpProfession
---@param recipeID integer
---@return fun()
local function TrainerClick(profession, recipeID)
	return function()
		local npcID = ns.NearestRecipeTrainer(profession, recipeID, true)
		if npcID then
			ns.SetWaypoint(npcID)
		end
	end
end

-- A waypoint to the nearest vendor selling a recipe's scroll.
---@param recipeID integer
---@return fun()
local function ScrollClick(recipeID)
	return function()
		local npcID = ns.NearestScrollVendor(recipeID, true)
		if npcID then
			ns.SetWaypoint(npcID)
		end
	end
end

-- Where a recipe is got: an auction house pattern has no NPC to go to.
---@param profession SkillUpProfession
---@param training SkillUpPlanTraining
---@return fun()?
local function TrainingClick(profession, training)
	if training.source == "auction" then
		return nil
	end
	return training.scroll and ScrollClick(training.recipeID) or TrainerClick(profession, training.recipeID)
end

-- A waypoint to where a rank is got: its book's vendor, its quest's giver, or a trainer.
---@param profession SkillUpProfession
---@param rank SkillUpRank
---@return fun()
local function RankClick(profession, rank)
	return function()
		local npcID = ns.NearestForRank(profession, rank, true)
		if npcID then
			ns.SetWaypoint(npcID)
		end
	end
end

---@param recipeID integer
---@return fun()
local function RecipeClick(recipeID)
	return function()
		if IsModifiedClick("CHATLINK") then
			ChatFrameUtil.InsertLink(C_Spell.GetSpellLink(recipeID))
		else
			ns.ShowRecipe(recipeID)
		end
	end
end

-- "Show again: <recipe>" for each recipe of this profession the character skipped, on the route page's
-- Skipped row and the tracker's header menu.
---@param description ForeverMenuDescription
---@param skillLine integer
function ns.AddSkippedMenu(description, skillLine)
	description:SetScrollMode(PageParts.MENU_EXTENT)
	for _, recipe in ipairs(ns.SkippedRecipes(skillLine)) do
		description:CreateButton(string.format(L["Show again: %s"], recipe.name), function()
			ns.SetSkipped(recipe.recipeID, false)
		end)
	end
end

---@param description ForeverMenuDescription
---@param skillLine integer
function ns.AddPinnedMenu(description, skillLine)
	description:SetScrollMode(PageParts.MENU_EXTENT)
	for _, recipe in ipairs(ns.PinnedRecipes(skillLine)) do
		description:CreateButton(string.format(L["Unpin: %s"], recipe.name), function()
			ns.SetPinned(recipe.recipeID, false)
		end)
	end
end

---@param plan SkillUpPlan
---@param recipeID integer
---@return string? status nil when the route uses the pin: its "Pinned:" title already says so
local function PinStatus(plan, recipeID)
	for _, craft in ipairs(plan.crafts) do
		if craft.recipeID == recipeID then
			return nil
		end
	end
	local profession = plan.profession
	local thresholds = ns.Model.Get(recipeID)
	if not thresholds then
		return L["Skill range unknown."]
	end
	if profession.skill >= thresholds[4] then
		return L["Already grey: no skill-ups."]
	end
	if ns.LearnSkill(profession, recipeID) > profession.skill then
		return string.format(L["Requires skill %d."], ns.LearnSkill(profession, recipeID) - profession.modifier)
	end
	if not ns.IsLearned(recipeID) then
		return L["Learn this recipe first."]
	end
	if ns.NetCost(recipeID) == nil then
		return L["Reagents not priced yet."]
	end
	return L["Outside this route or a newer pin takes priority."]
end

---@param list SkillUpList
---@param plan SkillUpPlan
local function RenderPinned(list, plan)
	for _, recipe in ipairs(ns.PinnedRecipes(plan.profession.skillLine)) do
		list:Add({
			icon = RecipeIcon(recipe.recipeID),
			text = string.format(L["Pinned: %s"], recipe.name),
			detail = PinStatus(plan, recipe.recipeID),
			color = NORMAL_FONT_COLOR,
			tooltip = function(tooltip)
				RecipeTitle(tooltip, recipe.recipeID, recipe.name)
				GameTooltip_AddHighlightLine(tooltip, PinStatus(plan, recipe.recipeID) or L["Pinned for skill-ups."])
				GameTooltip_AddInstructionLine(tooltip, L["The newest pin takes priority where skill ranges overlap."])
				AddSkipHint(tooltip)
			end,
			click = RecipeClick(recipe.recipeID),
			menu = RecipeMenu(recipe.recipeID),
		})
	end
end

-- One row under the route for what it leaves out by choice, so a skip is never silent: click or right-click
-- it to bring a recipe back.
---@param list SkillUpList
---@param profession SkillUpProfession
local function RenderSkipped(list, profession)
	local skipped = ns.SkippedRecipes(profession.skillLine)
	if #skipped == 0 then
		return
	end
	local title = string.format(L["Skipped (%d)"], #skipped)
	local function Menu(_, root)
		root:CreateTitle(title)
		ns.AddSkippedMenu(root, profession.skillLine)
	end
	list:Add({
		icon = SKIPPED_ICON,
		text = title,
		color = GRAY_FONT_COLOR,
		tooltip = function(tooltip)
			GameTooltip_SetTitle(tooltip, title)
			for _, recipe in ipairs(skipped) do
				GameTooltip_AddHighlightLine(tooltip, recipe.name)
			end
			GameTooltip_AddInstructionLine(tooltip, L["Click to show a recipe again."])
		end,
		click = function(row)
			ns.HideOwnedTooltip(row)
			ForeverCore.ContextMenu(row, Menu)
		end,
		menu = Menu,
	})
end

local SUGGESTIONS_SHOWN = 8

---@param tooltip GameTooltip
---@param profession SkillUpProfession
---@param suggestion SkillUpSuggestion
local function SuggestionTooltip(tooltip, profession, suggestion)
	local recipeID = suggestion.recipeID
	RecipeTitle(tooltip, recipeID, RecipeName(recipeID))
	RequiresLine(tooltip, profession, ns.ScrollSkill(recipeID, suggestion.source))
	AddBands(tooltip, profession, recipeID)
	local price = ns.ScrollPrice(suggestion.source)
	if price then
		AddLine(tooltip, L["Scroll"], Money(price))
	end
	GameTooltip_AddBlankLineToTooltip(tooltip)
	local npcID = ns.SuggestionNPC(suggestion, true)
	ns.AddSourceLines(tooltip, suggestion.source, npcID)
	if npcID then
		GameTooltip_AddInstructionLine(
			tooltip,
			string.format(L["Click for a waypoint to %s."], ns.NPCLocation(npcID).name)
		)
	end
	GameTooltip_AddInstructionLine(tooltip, L["Shift-click to link the scroll."])
	AddSkipHint(tooltip)
end

---@param suggestion SkillUpSuggestion
---@return fun()
local function SuggestionClick(suggestion)
	return function()
		if IsModifiedClick("CHATLINK") then
			local _, link = C_Item.GetItemInfo(suggestion.source.item)
			if link then
				ChatFrameUtil.InsertLink(link)
			end
		else
			local npcID = ns.SuggestionNPC(suggestion, true)
			if npcID then
				ns.SetWaypoint(npcID)
			end
		end
	end
end

-- Where the known recipes run out: the scrolls that would carry the route on.
---@param list SkillUpList
---@param plan SkillUpPlan
local function RenderSuggestions(list, plan)
	local profession = plan.profession
	local suggestions = ns.RecipeSuggestions(profession, plan.reached)
	local hint = ns.Catalogue.Hint()
	if hint then
		list:Message(hint)
	end
	if #suggestions == 0 then
		return
	end
	list:Message(L["Recipes from vendors, quests and drops that would carry it on:"], NORMAL_FONT_COLOR)
	for i = 1, math.min(#suggestions, SUGGESTIONS_SHOWN) do
		local suggestion = suggestions[i]
		local price = ns.ScrollPrice(suggestion.source)
		list:Add({
			icon = C_Item.GetItemIconByID(suggestion.source.item),
			text = RecipeName(suggestion.recipeID),
			detail = string.format(
				L["%s, %s, to %d"],
				suggestion.kindText,
				price and Money(price) or "?",
				suggestion.reach
			),
			color = ns.COLORS[suggestion.color],
			tooltip = function(tooltip)
				SuggestionTooltip(tooltip, profession, suggestion)
			end,
			click = SuggestionClick(suggestion),
			menu = RecipeMenu(suggestion.recipeID),
		})
	end
end

---@param list SkillUpList
---@param plan SkillUpPlan
local function RenderRoute(list, plan)
	local profession = plan.profession
	local blocked = ns.RouteBlocked(plan)
	if blocked and profession.capped and #plan.ranks == 0 then
		list:Message(blocked)
		RenderPinned(list, plan)
		return
	end
	local currentCraft = plan.crafts[1]
	local band
	for _, step in ipairs(plan.steps) do
		local rank, training, craft, subcraft = step.rank, step.training, step.craft, step.subcraft
		local stepBand = step.band
		if stepBand and stepBand ~= band then
			band = stepBand
			list:Band(stepBand.name, stepBand.from, stepBand.cap, profession.base)
		end
		if subcraft then
			local itemName = C_Item.GetItemNameByID(subcraft.itemID) or string.format(L["item %d"], subcraft.itemID)
			list:Add({
				icon = RecipeIcon(subcraft.recipeID),
				text = string.format(L["Craft %d× %s"], subcraft.crafts, RecipeName(subcraft.recipeID)),
				-- "Craft 24× Light Leather" already says it makes 24: the detail is only for a recipe that
				-- yields another count.
				detail = subcraft.made ~= subcraft.crafts and string.format(L["makes %d %s"], subcraft.made, itemName)
					or nil,
				color = NORMAL_FONT_COLOR,
				tooltip = function(tooltip)
					SubCraftTooltip(tooltip, subcraft)
				end,
				click = RecipeClick(subcraft.recipeID),
				menu = RecipeMenu(subcraft.recipeID),
			})
		elseif rank then
			local held = ns.RankHeld(rank)
			list:Line({
				icon = TRAIN_ICON,
				text = ns.RankText(rank),
				detail = held and L["You have it"] or rank.quest and L["Quest"] or Money(rank.fee),
				color = GOLD,
				tooltip = function(tooltip)
					RankTooltip(tooltip, profession, rank)
				end,
				-- A book you have has nowhere to send you.
				click = not held and RankClick(profession, rank) or nil,
			})
		elseif training then
			local scroll = training.scroll
			list:Line({
				icon = scroll and C_Item.GetItemIconByID(scroll) or TRAIN_ICON,
				text = scroll and string.format(L["Buy %s"], ItemName(scroll))
					or string.format(L["Train %s"], RecipeName(training.recipeID)),
				detail = Money(training.fee),
				color = GOLD,
				tooltip = function(tooltip)
					TrainTooltip(tooltip, profession, training)
				end,
				click = TrainingClick(profession, training),
				menu = RecipeMenu(training.recipeID),
			})
		elseif craft then
			local money = Money(ns.StepCost(craft.recipeID, craft.crafts, craft))
			local current = craft == currentCraft
			local detail = craft.station
					and string.format(L["Skill %d to %d, %s, at %s"], craft.from, craft.to, money, craft.station)
				or string.format(L["Skill %d to %d, %s"], craft.from, craft.to, money)
			if craft.held then
				detail = string.format(L["%s, uses materials you have"], detail)
			end
			list:Add({
				icon = RecipeIcon(craft.recipeID),
				text = string.format(L["Craft %d× %s"], craft.crafts, RecipeName(craft.recipeID)),
				detail = detail,
				color = ns.COLORS[craft.color],
				current = current,
				tooltip = function(tooltip)
					CraftTooltip(tooltip, profession, craft)
				end,
				click = RecipeClick(craft.recipeID),
				menu = RecipeMenu(craft.recipeID),
			})
		end
	end
	if blocked and plan.unpriced > 0 then
		list:Message(blocked)
	elseif plan.stopReason == "no_recipe" then
		local known = plan.unpriced > 0 and L["Nothing priced you know skills up past %d."]
			or L["Nothing you know skills up past %d."]
		list:Message(string.format(known, plan.reached), RED_FONT_COLOR)
		RenderSuggestions(list, plan)
	end
	if #plan.crafts > 0 and plan.unpriced > 0 then
		list:Message(
			string.format(
				L["Route incomplete: %d recipes left out because their costs or sale values are unknown."],
				plan.unpriced
			)
		)
	end
	local notice = ns.RouteNotice(plan)
	if notice then
		list:Message(
			string.format(
				L["This route is mostly %s: %d recipes are left out until their costs or sale values are known."],
				ItemName(notice.itemID),
				notice.recipes
			),
			ns.COLORS.orange
		)
	end
	if #plan.steps == 0 and not blocked and plan.stopReason ~= "no_recipe" then
		-- Nothing to craft and nothing to train: an uncapped profession with no priced craft still says so in
		-- the list, rather than drawing an empty route (#190).
		list:Message(string.format(L["No step yet: learn or train a %s recipe that skills up."], profession.name))
	end
	if #plan.crafts > 0 then
		list:Message(ns.RouteSparesNote(), ns.COLORS.unknown)
	end
	RenderPinned(list, plan)
	RenderSkipped(list, profession)
end

local SOURCE_TEXT = { gather = L["gather"], vendor = L["vendor"], auction = L["AH"], unknown = L["no price"] }
local LIMITED_VENDOR = L["vendor, limited stock"]

---@param tooltip GameTooltip
---@param item SkillUpNeededItem
local function ReagentTooltip(tooltip, item)
	tooltip:SetItemByID(item.itemID)
	GameTooltip_AddBlankLineToTooltip(tooltip)
	local have = ns.RouteDemand.Held(item)
	AddLine(tooltip, L["Have (bags and bank)"], have and tostring(have) or "?")
	AddLine(tooltip, L["Route needs"], tostring(item.need))
	for _, alt in ipairs(ns.AltCounts(item.itemID)) do
		AddLine(tooltip, string.format(L["On %s"], alt.name), tostring(alt.count), GRAY_FONT_COLOR)
	end
	local price = item.allocatedPrice or ns.Price(item.itemID)
	if not price or price.unknown then
		GameTooltip_AddDisabledLine(tooltip, ns.UnpricedHint())
		return
	end
	if price.source == "gather" then
		AddLine(tooltip, L["Source"], ns.PriceSourceText(price))
		-- Valued at what it would sell for: the cost of crafting with it instead, never a price to buy at.
		if price.worth then
			AddLine(tooltip, L["Each"], Money(price.copper))
		end
		return
	end
	AddLine(tooltip, L["Each"], string.format("%s |cff808080(%s)|r", Money(price.copper), ns.PriceSourceText(price)))
	if have < item.need then
		AddLine(tooltip, L["To buy"], Money(price.copper * (item.need - have)))
	end
	if item.source == "vendor" then
		-- The vendor a click leads to, and that vendor's own limit.
		local vendor = ns.RouteDemand.Vendors(item, true)[1]
		local limit = vendor and ns.IsLimitedStock(item.itemID, vendor)
		if limit then
			GameTooltip_AddNormalLine(tooltip, string.format(L["Sells %d at a time"], limit))
		end
		ns.AddNearest(tooltip, L["Nearest vendor"], vendor)
	end
end

---@param list SkillUpList
---@param items integer[]
local function RenderUnpriced(list, items)
	for _, itemID in ipairs(items) do
		local name = C_Item.GetItemNameByID(itemID)
		if not name then
			-- ITEM_DATA_LOAD_RESULT redraws once the name arrives.
			ns.RequestItemData(itemID)
			name = string.format(L["item %d"], itemID)
		end
		list:Add({
			icon = C_Item.GetItemIconByID(itemID) or 134400,
			iconColor = QualityColor(itemID),
			text = name,
			detail = SOURCE_TEXT.unknown,
			tooltip = function(tooltip)
				tooltip:SetItemByID(itemID)
			end,
		})
	end
end

---@param list SkillUpList
---@param reagents SkillUpNeededItem[]
local function RenderReagents(list, reagents)
	if #reagents == 0 then
		list:Message(L["Nothing to buy for this route."])
		return
	end
	for _, item in ipairs(reagents) do
		local name = C_Item.GetItemNameByID(item.itemID)
		if not name then
			-- ITEM_DATA_LOAD_RESULT redraws once the name arrives.
			ns.RequestItemData(item.itemID)
			name = string.format(L["item %d"], item.itemID)
		end
		local have = ns.RouteDemand.Held(item)
		local sourceText = item.limited and LIMITED_VENDOR or SOURCE_TEXT[item.source]
		list:Add({
			icon = C_Item.GetItemIconByID(item.itemID) or 134400,
			iconColor = QualityColor(item.itemID),
			text = name,
			-- The bar under the name already shows the bags against the route's need, so the line names only
			-- where the reagent comes from.
			detail = sourceText,
			detailColor = have ~= nil and have >= item.need and ns.COLORS.green or HIGHLIGHT_FONT_COLOR,
			bar = have and { have = math.min(have, item.need), need = item.need } or nil,
			barColor = have ~= nil and have >= item.need and ns.COLORS.green or ns.COLORS.yellow,
			sourceIcon = SOURCE_ICON[item.source],
			tooltip = function(tooltip)
				ReagentTooltip(tooltip, item)
			end,
			click = function()
				local _, link = C_Item.GetItemInfo(item.itemID)
				if link and IsModifiedClick() then
					HandleModifiedItemClick(link)
					return
				end
				local vendor = ns.RouteDemand.Vendors(item, true)[1]
				if vendor then
					ns.SetWaypoint(vendor)
				end
			end,
		})
	end
end

-- An Auctionator price older than a day is flagged: auction prices move that fast.
local STALE_AFTER = 24 * 3600

-- The Route page and its manual search use the same freshness rule.
---@param price SkillUpPrice
---@return boolean
function ns.StaleAuctionPrice(price)
	if price.source ~= "auctionator" then
		return false
	end
	local age = ns.PriceAge(price)
	return age == nil or age > STALE_AFTER
end

-- Identify the auction source and flag prices that need a fresh scan.
---@param reagents SkillUpNeededItem[]
---@return string
---@return ColorMixin
local function AuctionPriceStatus(reagents)
	local found, stale, tsm, forevertools
	for _, item in ipairs(reagents) do
		local price = item.allocatedPrice or ns.Price(item.itemID)
		tsm = tsm or (price and price.source == "tsm")
		if price and (price.source == "auctionator" or price.source == "forevertools") then
            forevertools = forevertools or price.source == "forevertools"
			found = true
			stale = stale or ns.StaleAuctionPrice(price)
		end
	end
	if not found then
		return tsm and L["Latest TradeSkillMaster prices."] or "", GRAY_FONT_COLOR
	end
	local text = forevertools and (GetLocale() == "deDE" and (stale and "ForeverTools: Preise alt oder undatiert; bitte neu scannen." or "ForeverTools-Scanpreise.") or (stale and "ForeverTools: prices old or undated; rescan." or "ForeverTools scan prices."))
        or stale and L["Latest Auctionator prices: rescan to update old prices."]
		or L["Latest Auctionator prices."]
	return text, stale and ns.COLORS.orange or GRAY_FONT_COLOR
end

-- Whether an auction price behind this route is missing or old enough to be wrong.
---@param reagents SkillUpNeededItem[]
---@return boolean
local function NeedsAuctionScan(reagents)
	for _, item in ipairs(reagents) do
		local price = item.allocatedPrice or ns.Price(item.itemID)
		if not price or ns.StaleAuctionPrice(price) then
			return true
		end
	end
	return false
end

-- Auctionator can refresh its own prices when the auction house opens. With that option off, say
-- where to turn it on; silent when the option cannot be read.
---@param reagents SkillUpNeededItem[]
---@return string?
local function AutoscanNote(reagents)
    if ns.AuctionProvider() == "forevertools" then return nil end
	if not NeedsAuctionScan(reagents) or ns.AuctionatorAutoscan() ~= false then
		return nil
	end
	return L["Auctionator's scan when the auction house opens is off: turn it on in Auctionator, Basic Options."]
end

-- The route's vendor reagents it still needs, whose vendor can be named.
---@param reagents SkillUpNeededItem[]
---@return SkillUpNeededItem[]
local function VendorItems(reagents)
	local items = {}
	for _, item in ipairs(reagents) do
		local have = ns.RouteDemand.Held(item)
		if item.source == "vendor" and have and have < item.need then
			items[#items + 1] = item
		end
	end
	return items
end

-- The nearest vendor selling any of the route's missing vendor reagents, by the travel integration.
---@param items SkillUpNeededItem[]
---@return integer?
local function NearestRouteVendor(items)
	local npcIDs = {}
	for _, item in ipairs(items) do
		for _, npcID in ipairs(ns.RouteDemand.Vendors(item, true)) do
			npcIDs[#npcIDs + 1] = npcID
		end
	end
	return ns.NearestNPC(npcIDs, true)
end

-- Whether pricing instead of getting it yourself could change this route: at least one reagent is one this
-- character can gather, fish or loot from creatures, so in gather mode it costs nothing.
---@param reagents SkillUpNeededItem[]
---@return boolean
local function CollectChanges(reagents)
	for _, item in ipairs(reagents) do
		if ns.CanGather(item.itemID) then
			return true
		end
	end
	return false
end

-- Every widget the redraw touches is a child of the Professions window, so the client protects its enabled,
-- checked and visible state in combat (#597). Each waits beside the Craft button, latest value winning, and
-- one PLAYER_REGEN_ENABLED applies what the last redraw asked for.
---@class SkillUpPendingRoute
---@field craft? SkillUpCraft
---@field craftShown? boolean
---@field targetShown? boolean
---@field trackEnabled? boolean
---@field trackChecked? boolean
---@field collectEnabled? boolean
---@field collectChecked? boolean
---@field vendorShown? boolean

---@type SkillUpPendingRoute?
local pendingRoute

---@param key "targetShown"|"trackEnabled"|"trackChecked"|"collectEnabled"|"collectChecked"|"vendorShown"
---@param value boolean
local function SetProtected(key, value)
	if InCombatLockdown() then
		pendingRoute = pendingRoute or {}
		pendingRoute[key] = value
		return
	end
	if key == "targetShown" then
		page.Target:SetShown(value)
	elseif key == "trackEnabled" then
		page.Track:SetEnabled(value)
	elseif key == "trackChecked" then
		page.Track:SetChecked(value)
	elseif key == "collectEnabled" then
		page.Collect:Enable()
	elseif key == "collectChecked" then
		page.Collect:SetChecked(value)
	else
		page.Vendor:SetShown(value)
	end
end

-- The switch always stays clickable: a box drawn checked while it is disabled is a switch you cannot turn
-- off (#162, #190). When it changes nothing for this route the label is greyed and the tooltip says so.
---@param changes boolean
local function SetCollectEnabled(changes)
	page.collectChanges = changes
	SetProtected("collectEnabled", true)
	page.CollectLabel:SetTextColor((changes and NORMAL_FONT_COLOR or GRAY_FONT_COLOR):GetRGB())
end

-- "Need 7 more Light Hide" when the step is short of a reagent, else the plan's own reason.
---@param craft SkillUpCraft
---@return string?
local function CraftReason(craft)
	if not craft.missing then
		return craft.reason
	end
	local name = C_Item.GetItemNameByID(craft.missing.itemID) or string.format(L["item %d"], craft.missing.itemID)
	return string.format(L["Need %d more %s"], craft.missing.count, name)
end

-- The step last drawn, so the client's own recipe-selection events can redraw the same step.
---@type SkillUpCraft?
local currentCraft

-- The recipe the crafting page shows, or nil when it shows none. Reading it is taint free; selecting one
-- in Blizzard's list from addon code wrote the selection and schematic the craft path reads (#350).
---@return TradeSkillRecipeInfo?
local function ShownRecipe()
	local craftingPage = ProfessionsFrame and ProfessionsFrame.CraftingPage
	---@cast craftingPage SkillUpCraftingPage
	local form = craftingPage and craftingPage.SchematicForm
	if form and form.GetRecipeInfo then
		return form:GetRecipeInfo()
	end
end

-- The first recipe of a rank chain. Blizzard's list shows that one and its schematic shows the highest learned
-- rank, so the chain, not one rank's ID, decides whether the page shows the route's recipe.
---@param recipeInfo TradeSkillRecipeInfo?
---@return integer?
local function FirstRecipeID(recipeInfo)
	local seen = {}
	while recipeInfo and recipeInfo.previousRecipeID and not seen[recipeInfo.recipeID] do
		seen[recipeInfo.recipeID] = true
		recipeInfo = C_TradeSkillUI.GetRecipeInfo(recipeInfo.previousRecipeID)
	end
	return recipeInfo and recipeInfo.recipeID
end

-- Whether the crafting page shows the route's recipe, rank chains included. The player selects it: a click on
-- the recipe's name finds it in the client's list (ns.ShowRecipe), and nothing here selects for them.
---@param recipeID integer
---@return boolean
local function ShowsRecipe(recipeID)
	local info = C_TradeSkillUI.GetRecipeInfo(recipeID)
	local shown = ShownRecipe()
	return info ~= nil and info.learned and shown ~= nil and FirstRecipeID(shown) == FirstRecipeID(info)
end

-- Deferred refreshes must resolve the current Plan owner, never replay an
-- action record captured before combat, a bag event or a configuration change.
local function FreshCraft()
	local profession = selected and ns.RouteProfessions()[selected]
	if not profession then
		return { text = L["Craft next"], reason = L["Nothing to craft on this route."] }
	end
	local plan, planning = ns.TrackedPlan(profession)
	if plan and not planning then
		return ns.NextCraft(plan)
	end
end

---@param craft SkillUpCraft
local function ApplyCraft(craft)
	local button = page.Craft
	local recipeID, count = craft.recipeID, craft.count
	button.recipeID, button.count = recipeID, count

	local craftingPage = ProfessionsFrame and ProfessionsFrame.CraftingPage
	---@cast craftingPage SkillUpCraftingPage
	local create = craftingPage and craftingPage.CreateButton
	local createAll = craftingPage and craftingPage.CreateAllButton
	local craftable = recipeID and ns.Readable(C_TradeSkillUI.GetCraftableCount(recipeID)) or 0
	craftable = craftable or 0
	-- Create All is the button the client disables when a recipe cannot be made in batches.
	local canCreateAll = createAll and createAll:IsEnabled() and craftable > 0
	local all = canCreateAll and count and count >= craftable
	local onRecipe = recipeID and count and count > 0 and ShowsRecipe(recipeID)
	local ready = onRecipe and create and create:IsEnabled()

	-- A secure type="click" presses the Professions window's own Create button, as Blizzard's own gamepad code
	-- does (Blizzard_ProfessionsFrame.lua, Create/CreateAll, lines 979-985), and the client runs the protected
	-- craft as its own code: calling CraftRecipe from here would taint the craft path a potion or a conversion
	-- reads (#313, #327, #350). Plain click makes one, unless the route's count fits in the bags, when it is
	-- Create All; Shift-click is always Create All. Clearing every attribute keeps a disabled button from
	-- pressing the recipe that was armed before it.
	if ready then
		button:SetAttribute("type", "click")
		button:SetAttribute("clickbutton", all and createAll or create)
		button:SetAttribute("shift-type1", "click")
		button:SetAttribute("shift-clickbutton1", canCreateAll and createAll or nil)
		button:SetEnabled(true)
		button.clickCount = all and craftable or 1
		button.shiftCount = not all and canCreateAll and craftable or nil
	else
		button:SetAttribute("type", nil)
		button:SetAttribute("clickbutton", nil)
		button:SetAttribute("shift-type1", nil)
		button:SetAttribute("shift-clickbutton1", nil)
		button:SetEnabled(false)
		button.clickCount, button.shiftCount = nil, nil
	end

	local reason = CraftReason(craft)
	if not reason and recipeID and count and count > 0 and not ready then
		reason = onRecipe and L["The game's Craft button is not ready for this recipe."]
			or string.format(L["Select %s in the recipe list first."], RecipeName(recipeID))
	end
	-- The button keeps one plain label and one width; the recipe and its count are named beside it and in
	-- the tooltip, never in the button text.
	button.title = recipeID and string.format(L["Craft %d× %s"], craft.planned or count or 0, RecipeName(recipeID))
		or craft.text
	button.planned, button.to = craft.planned, craft.to
	button.reason = reason
	button:SetText(L["Craft"])
	local planned = craft.planned
	local countText = planned and tostring(planned) or ""
	if ready and count and planned and count < planned then
		countText = string.format(L["%d of %d"], count, planned)
	end
	page.CraftCount:SetText(countText)
end

---@param craft SkillUpCraft
local function SetCraft(craft)
	currentCraft = craft
	if InCombatLockdown() then
		-- The button is secure: its attributes, enabled state, size and visibility are protected in combat.
		-- Keep only the latest wanted craft; PLAYER_REGEN_ENABLED applies it once combat ends.
		pendingRoute = pendingRoute or {}
		pendingRoute.craft = craft
		return
	end
	-- Only the craft's own queued state is superseded: the other buttons' deferred values still apply.
	if pendingRoute then
		pendingRoute.craft, pendingRoute.craftShown = nil, nil
	end
	ApplyCraft(craft)
end

-- The crafting page's selection or its own Create button changed: re-read them for the step on the route.
-- The route page owns the button while it shows; a change on the native page is not ours to answer.
local function RefreshCraft()
	if currentCraft and page:IsShown() then
		local craft = FreshCraft()
		if craft then
			SetCraft(craft)
		end
	end
end

---@param shown boolean
local function ShowCraft(shown)
	if InCombatLockdown() then
		pendingRoute = pendingRoute or {}
		pendingRoute.craftShown = shown
		return
	end
	page.Craft:SetShown(shown)
	page.CraftCount:SetShown(shown)
end

-- One queued update, latest redraw winning, applied as soon as combat lockdown ends.
local function ApplyPendingRoute()
	local queued = pendingRoute
	if not queued or InCombatLockdown() then
		return
	end
	pendingRoute = nil
	if queued.targetShown ~= nil then
		page.Target:SetShown(queued.targetShown)
	end
	if queued.trackEnabled ~= nil then
		page.Track:SetEnabled(queued.trackEnabled)
	end
	if queued.trackChecked ~= nil then
		page.Track:SetChecked(queued.trackChecked)
	end
	if queued.collectEnabled ~= nil then
		page.Collect:Enable()
	end
	if queued.collectChecked ~= nil then
		page.Collect:SetChecked(queued.collectChecked)
	end
	if queued.vendorShown ~= nil then
		page.Vendor:SetShown(queued.vendorShown)
	end
	if queued.craftShown ~= nil then
		page.Craft:SetShown(queued.craftShown)
		page.CraftCount:SetShown(queued.craftShown)
	end
	if queued.craft then
		local craft = FreshCraft()
		if craft then
			SetCraft(craft)
		end
	end
end

-- What the whole route asks for in money, in the header where the player looks before crafting: what the
-- reagents and fees still cost, what the crafts sell back, and whether a price is still missing (#567).
---@param plan SkillUpPlan
local function RenderMoney(plan)
	local money = ns.PlanMoney(plan)
	-- One whole phrase either way: a translation can put its own words around the two sums.
	local incomplete = money.unknown > 0 or plan.unpriced > 0
	local phrase = incomplete and L["Needs %s, sells back %s (incomplete)"] or L["Needs %s, sells back %s"]
	local text = string.format(phrase, Money(money.buy + money.fees), Money(money.sells))
	page.MoneyText:SetText(text)
	page.Money.money, page.Money.unpriced = money, plan.unpriced
end

local function Render()
	local profession = selected and ns.RouteProfessions()[selected]
	page.Profession:GenerateMenu()
	page.Skill:SetShown(profession ~= nil)
	SetProtected("targetShown", profession ~= nil)
	SetProtected("trackEnabled", profession ~= nil)
	SetProtected("collectChecked", ns.CollectMode() == "auction")
	page.RouteList:Begin()
	page.ReagentList:Begin()
	if not profession then
		currentCraft = nil
		ShowCraft(false)
		SetCollectEnabled(false)
		SetProtected("vendorShown", false)
		page.vendorItems = {}
		page.MoneyText:SetText("")
		page.Money.money, page.Money.unpriced = nil, nil
		page.RouteList:Message(L["Learn a crafting profession to plan a route."])
		page.RouteList:Finish()
		page.ReagentList:Finish()
		return
	end
	ProfessionsFrame:SetPortraitToAsset(profession.icon)
	page.Skill:SetFormattedText(L["Skill  %d/%d     Target"], profession.base, profession.max)
	LayoutHeader()
	SetProtected("trackChecked", ns.IsTracked(selected))
	local plan, planning = ns.TrackedPlan(profession)
	if not plan then
		currentCraft = nil
		ShowCraft(false)
		SetCollectEnabled(false)
		SetProtected("vendorShown", false)
		page.vendorItems = {}
		page.MoneyText:SetText("")
		page.Money.money, page.Money.unpriced = nil, nil
		page.RouteList:Message(planning and "…" or UNKNOWN)
		page.RouteList:Finish()
		page.ReagentList:Finish()
		return
	end
	ShowCraft(not planning)
	RenderMoney(plan)
	if not page.Target:HasFocus() then
		page.Target:SetText(tostring(plan.target))
	end
	local reagents = ns.RouteReagents(plan)
	SetCollectEnabled(CollectChanges(reagents))
	RenderRoute(page.RouteList, plan)
	local priceStatus, priceColor = AuctionPriceStatus(reagents)
	if priceStatus ~= "" then
		page.ReagentList:Message(priceStatus, priceColor)
	end
	local scan = AutoscanNote(reagents)
	if scan then
		page.ReagentList:Message(scan, ns.COLORS.orange)
	end
	RenderReagents(page.ReagentList, reagents)
	if plan.unpriced > 0 then
		-- The route is incomplete; the reagents it left out are named, not silently dropped.
		RenderUnpriced(page.ReagentList, ns.UnpricedReagents(plan))
	end
	local listName = ns.KeptAuctionList(selected, profession.name)
	if listName then
		page.ReagentList:Message(string.format(L["Kept in the Auctionator list '%s'."], listName))
	end
	local vendorItems = VendorItems(reagents)
	page.vendorItems = vendorItems
	SetProtected("vendorShown", #vendorItems > 0)
	local craft = ns.NextCraft(plan)
	local missingReason = craft.missing and CraftReason(craft)
	if missingReason then
		page.RouteList:Message(missingReason, RED_FONT_COLOR)
	end
	page.RouteList:Finish()
	page.ReagentList:Finish()
	if not planning then
		SetCraft(craft)
	end
end

-- Coalesces bursts of list/skill/price/bag updates into one plan.
local function RefreshRoute()
	if pending or not page:IsShown() then
		return
	end
	pending = true
	C_Timer.After(0.2, function()
		pending = false
		if page:IsShown() then
			Render()
		end
	end)
end

---@param editBox EditBox
local function CommitTarget(editBox)
	local value = tonumber(editBox:GetText())
	if selected and value then
		if not ns.TargetChanged(selected, value) then
			return
		end
		ns.db.routeTargets[selected] = value
		ns.Changed("target")
	else
		RefreshRoute()
	end
end

---@param name string
---@return Frame
local function CreateInset(name)
	local inset = CreateFrame("Frame", nil, page, "InsetFrameTemplate") --[[@as Frame]]
	local title = inset:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	title:SetPoint("BOTTOMLEFT", inset, "TOPLEFT", 4, 4)
	title:SetText(name)
	return inset
end

local function CreateHeader()
	local dropdown, skill = PageParts.CreateHeader(page, function(root)
		root:SetScrollMode(PageParts.MENU_EXTENT)
		local professions = {}
		for _, profession in pairs(ns.RouteProfessions()) do
			professions[#professions + 1] = profession
		end
		table.sort(professions, function(a, b)
			return a.name < b.name
		end)
		for _, profession in ipairs(professions) do
			local skillLine = profession.skillLine
			root:CreateRadio(profession.name, function()
				return skillLine == selected
			end, function()
				selected = skillLine
				page.RouteList.scrollBox:ScrollToBegin()
				page.ReagentList.scrollBox:ScrollToBegin()
				Render()
			end)
		end
	end)
	page.Profession = dropdown
	page.Skill = skill

	local target = CreateFrame("EditBox", nil, page, "InputBoxTemplate") --[[@as EditBox]]
	target:SetSize(40, 20)
	target:SetPoint("LEFT", skill, "RIGHT", 10, 0)
	target:SetNumeric(true)
	target:SetMaxLetters(3)
	target:SetAutoFocus(false)
	target:SetScript("OnEnterPressed", target.ClearFocus)
	target:SetScript("OnEditFocusLost", CommitTarget)
	target:SetScript("OnEscapePressed", function(editBox)
		editBox:SetText("")
		editBox:ClearFocus()
	end)
	page.Target = target

	-- The route's whole money, under the skill and target it starts from, so it is in the header where
	-- the player looks before crafting. A tooltip splits the reagents, the fees and the sale.
	local money = CreateFrame("Frame", nil, page) --[[@as SkillUpRouteMoney]]
	money:SetSize(360, 14)
	money:SetPoint("TOPLEFT", skill, "BOTTOMLEFT", 0, -8)
	local moneyText = money:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	moneyText:SetPoint("LEFT")
	money:SetScript("OnEnter", function(self)
		local tooltip = ns.OwnTooltip(self, "ANCHOR_TOP")
		GameTooltip_SetTitle(tooltip, L["Cost"])
		if self.money then
			AddLine(tooltip, L["Reagents"], Money(self.money.buy))
			AddLine(tooltip, L["Fees"], Money(self.money.fees))
			if self.money.sells > 0 then
				AddLine(tooltip, L["Sales"], Money(self.money.sells))
			end
			if self.money.unknown > 0 then
				GameTooltip_AddNormalLine(tooltip, string.format(L["%d reagents have no price"], self.money.unknown))
			end
			if (self.unpriced or 0) > 0 then
				GameTooltip_AddNormalLine(
					tooltip,
					string.format(
						L["Route incomplete: %d recipes left out because their costs or sale values are unknown."],
						self.unpriced
					)
				)
			end
		end
		tooltip:Show()
	end)
	money:SetScript("OnLeave", ns.HideOwnedTooltip)
	page.Money = money
	page.MoneyText = moneyText
end

-- Keep the rank line between the profession menu and the buy switch. The available width changes with the host
-- window and with the translated switch label, so the target edit box never overlaps either neighbour.
LayoutHeader = function()
	local left = 76 + 180 + 16
	local target = 10 + 40 + 16
	local collect = page.Collect:GetWidth() + 4 + page.CollectLabel:GetStringWidth()
	local available = math.max(1, page:GetWidth() - left - target - collect - 8)
	page.Skill:SetWidth(math.max(1, math.min(page.Skill:GetStringWidth(), available)))
	page.Skill:SetJustifyH("LEFT")
	page.Skill:SetWordWrap(false)
end

local function CreateButtons()
	local track = CreateFrame("CheckButton", nil, page, "UICheckButtonTemplate") --[[@as CheckButton]]
	track:SetSize(26, 26)
	track:SetScript("OnClick", function(self)
		local tracked = self:GetChecked()
		ns.SetTrackedByPlayer(selected, tracked)
		Render()
		if tracked and not ns.TrackerAttached() then
			ns.Print(L["tracked, but the objective tracker section isn't attached; please report it."])
		end
	end)
	page.Track = track
	local trackLabel = page:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	trackLabel:SetText(L["Track"])
	page.TrackLabel = trackLabel

	-- CraftRecipe is protected: called from this addon, it taints the client's craft path and a controller's
	-- own craft afterwards is blocked (#313). The button is secure and presses the Professions window's own
	-- Create button as the client's code, with that button set as an attribute in ApplyCraft.
	local craft = CreateFrame("Button", nil, page, "SharedButtonSmallTemplate,SecureActionButtonTemplate")
	---@cast craft SkillUpCraftButton
	-- Forever's ActionButtonUseKeyDown is 1 by default, and a secure button with no useOnKeyDown follows it:
	-- the action runs on the down event (SecureTemplates.lua, SecureActionButton_ShouldUseOnKeyDown and
	-- SecureActionButton_OnClick, lines 792-822). Register both, or a key-bound press never reaches the button.
	craft:RegisterForClicks("AnyUp", "AnyDown")
	craft:HookScript("OnClick", function()
		-- The craft's bag and skill events redraw it; ask for one too, so a craft is never missed.
		RefreshRoute()
	end)
	craft:SetMotionScriptsWhileDisabled(true)
	craft:SetScript("OnEnter", function(self)
		local tooltip = ns.OwnTooltip(self, "ANCHOR_TOP")
		if self.reason then
			GameTooltip_SetTitle(tooltip, self.reason)
		elseif self.planned then
			GameTooltip_SetTitle(tooltip, self.title)
			if self.count < self.planned then
				GameTooltip_AddNormalLine(
					tooltip,
					string.format(L["Your bags allow %d of the route's %d."], self.count, self.planned)
				)
			end
			GameTooltip_AddNormalLine(
				tooltip,
				string.format(
					L["The route asks for %d to reach %d in 9 runs of 10; a worse run needs more."],
					self.planned,
					self.to
				)
			)
			GameTooltip_AddInstructionLine(tooltip, string.format(L["Click to craft %d."], self.clickCount or 1))
			if self.shiftCount then
				GameTooltip_AddInstructionLine(tooltip, string.format(L["Shift-click crafts all %d."], self.shiftCount))
			end
		end
		tooltip:Show()
	end)
	craft:SetScript("OnLeave", ns.HideOwnedTooltip)
	craft:SetSize(CRAFT_WIDTH, 22)
	page.Craft = craft

	-- The step's count sits in the client's own spinner count box beside the button, read only: the route's
	-- planned count drives the craft, so there is nothing to type and the arrows have nothing to do (#564).
	local count = CreateFrame("EditBox", nil, page, "NumericInputSpinnerTemplate") --[[@as SkillUpCraftCount]]
	count:SetSize(CRAFT_COUNT_WIDTH, 20)
	count:SetNumeric(true)
	count:SetMaxLetters(9)
	count:SetAutoFocus(false)
	count:SetEnabled(false)
	count:SetJustifyH("CENTER")
	count:SetTextColor(1, 1, 1)
	count.IncrementButton:Hide()
	count.DecrementButton:Hide()
	count.MouseWheelCatcher:EnableMouse(false)
	page.CraftCount = count

	-- Where a reagent this character could gather or buy comes from: its own professions' gathering, or a
	-- vendor and the auction house. Sits with the route it changes, not in the settings panel.
	local collect = CreateFrame("CheckButton", nil, page, "UICheckButtonTemplate") --[[@as CheckButton]]
	collect:SetScript("OnClick", function()
		ns.SetCollectMode(ns.CollectMode() == "gather" and "auction" or "gather")
		Render()
	end)
	collect:SetScript("OnEnter", function(self)
		local tooltip = ns.OwnTooltip(self, "ANCHOR_TOP")
		GameTooltip_SetTitle(tooltip, L["Buy reagents at the auction house"])
		if page.collectChanges ~= false then
			-- luacheck: push no max line length
			GameTooltip_AddNormalLine(
				tooltip,
				(ns.db.valueGathered or ns.db.auctionOnly)
						and L["On (the default), a reagent you could gather, fish or loot from creatures is bought at a vendor or the auction house. Off, getting it yourself costs what it would sell for."]
					or L["On (the default), a reagent you could gather, fish or loot from creatures is bought at a vendor or the auction house. Off, getting it yourself costs nothing."]
			)
			-- luacheck: pop
		else
			GameTooltip_AddDisabledLine(
				tooltip,
				L["Nothing on this route can be gathered, fished or looted by you, so the switch changes nothing for it."]
			)
		end
		tooltip:Show()
	end)
	collect:SetScript("OnLeave", ns.HideOwnedTooltip)
	local label = collect:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	label:SetPoint("LEFT", collect, "RIGHT", 4, 0)
	label:SetText(L["Buy reagents"])
	page.Collect = collect
	page.CollectLabel = label

	-- One click to the nearest vendor selling any vendor reagent the route still needs.
	local vendor = CreateFrame("Button", nil, page, "SharedButtonSmallTemplate") --[[@as Button]]
	vendor:SetSize(120, 22)
	vendor:SetText(L["Nearest vendor"])
	vendor:SetWidth(math.max(120, vendor:GetTextWidth() + 32))
	vendor:SetScript("OnClick", function()
		local npcID = NearestRouteVendor(page.vendorItems)
		if npcID then
			ns.SetWaypoint(npcID)
		end
	end)
	vendor:SetScript("OnEnter", function(self)
		local tooltip = ns.OwnTooltip(self, "ANCHOR_TOP")
		GameTooltip_SetTitle(tooltip, L["Vendor reagents"])
		ns.AddNearest(tooltip, L["Nearest vendor"], NearestRouteVendor(page.vendorItems))
		tooltip:Show()
	end)
	vendor:SetScript("OnLeave", ns.HideOwnedTooltip)
	page.Vendor = vendor
	local shoppingList = CreateFrame("Button", nil, page, "SharedButtonSmallTemplate") --[[@as Button]]
	-- This button has no tooltip. Its inherited leave script still hides GameTooltip.
	shoppingList:SetScript("OnLeave", nil)
	shoppingList:SetSize(110, 22)
	shoppingList:SetText(L["Shopping list"])
	shoppingList:SetScript("OnClick", function()
		ns.OpenShoppingList(selected)
	end)
	page.ShoppingList = shoppingList

	-- Today's prices, recipes and bags are no reason to swap the recipes the player has shopped for: the route
	-- is planned again only when they ask here, by another target or the buy switch, or when it can no longer
	-- be walked (#621).
	local replan = CreateFrame("Button", nil, page, "SharedButtonSmallTemplate") --[[@as Button]]
	replan:SetSize(80, 22)
	replan:SetText(L["Replan"])
	replan:SetScript("OnClick", function()
		ns.Changed("replan")
	end)
	replan:SetScript("OnEnter", function(self)
		local tooltip = ns.OwnTooltip(self, "ANCHOR_TOP")
		GameTooltip_SetTitle(tooltip, L["Replan"])
		GameTooltip_AddNormalLine(tooltip, L["Plan this route again from today's prices and recipes."])
		tooltip:Show()
	end)
	replan:SetScript("OnLeave", ns.HideOwnedTooltip)
	page.Replan = replan
end

-- Occupies the crafting page's place, as the overview page does.
local function CreatePage()
	local parent = ns.Pages.Parent()
	page = CreateFrame("Frame", nil, parent) --[[@as SkillUpPage]]
	page:SetAllPoints(ProfessionsFrame)
	page:SetFrameLevel(math.max(ProfessionsFrame.CraftingPage:GetFrameLevel(), parent:GetFrameLevel() + 1))
	page:Hide()
	CreateHeader()
	CreateButtons()
	LayoutHeader()
	page:HookScript("OnSizeChanged", LayoutHeader)

	local route = CreateInset(L["Route"])
	route:SetPoint("TOPLEFT", 16, -88)
	-- The route gets the wider half: its names are longer and its rows carry more facts.
	route:SetPoint("BOTTOMRIGHT", page, "BOTTOM", ROUTE_SHARE - 6, 44)
	page.RouteList = ns.CreateList(route)

	local reagents = CreateInset(L["Reagents  (have / need)"])
	reagents:SetPoint("TOPLEFT", page, "TOP", ROUTE_SHARE + 6, -88)
	reagents:SetPoint("BOTTOMRIGHT", -16, 44)
	page.ReagentList = ns.CreateList(reagents)

	-- The switch sits in the header row, right of the target it changes, clear of the Route heading.
	page.Collect:SetPoint("LEFT", page.Target, "RIGHT", 16, 0)
	-- One bottom row: Track at the route's bottom left with its label on the right, as the game's own
	-- checkboxes and the Buy reagents switch read, and the actions right-aligned from the reagents' edge.
	-- The footer sits below the inset seam with the checkbox centred on the action row, rather than hanging from the
	-- inset corner and rising into its border.
	page.Track:SetPoint("CENTER", route, "BOTTOMLEFT", 13, -21)
	page.TrackLabel:SetPoint("LEFT", page.Track, "RIGHT", 4, 0)
	page.Craft:SetPoint("RIGHT", reagents, "BOTTOMRIGHT", 0, -21)
	page.CraftCount:SetPoint("RIGHT", page.Craft, "LEFT", -4, 0)
	page.Vendor:SetPoint("RIGHT", page.CraftCount, "LEFT", -8, 0)
	page.ShoppingList:SetPoint("RIGHT", page.Vendor, "LEFT", -8, 0)
	-- Replan sits after Track, where the row starts: the actions end at the reagents' edge.
	page.Replan:SetPoint("LEFT", page.TrackLabel, "RIGHT", 20, 0)
	-- The portrait follows the profession shown here, and is given back on the way out.
	local portrait
	page:SetScript("OnShow", function()
		portrait = ProfessionsFrame:GetPortrait():GetTexture()
		Render()
	end)
	page:SetScript("OnHide", function()
		if portrait then
			ProfessionsFrame:SetPortraitToAsset(portrait)
		end
	end)
end

-- The profession on show in the crafting page, when it is one of this character's;
-- nil until Blizzard_Professions loads, which the tracker menu can precede.
---@return integer?
function ns.OpenSkillLine()
	if not Professions then
		return nil
	end
	local info = Professions.GetProfessionInfo()
	local name = info and (info.parentProfessionName or info.professionName)
	local skillLine = info and name and ns.ProfessionSkillLine(name, info.parentProfessionID or info.professionID)
	return skillLine and ns.PlayerProfessions()[skillLine] and skillLine
end

-- Open the window's own profession, or the route's last one, when the page shows.
local function Prepare()
	local professions = ns.RouteProfessions()
	local open = ns.OpenSkillLine()
	selected = professions[open] and open or professions[selected] and selected or next(professions)
end

-- Back to the crafting page, as its tab would, with the recipe found for the player to select. This is every
-- SkillUp way to a recipe: Route, Gear, the shopping list and the tracker menu.
--
-- Selecting is left to the player's click on the client's own row, because nothing else selects cleanly here.
-- C_TradeSkillUI.OpenRecipe closes an open Professions window on this client: it raises TRADE_SKILL_CLOSE and
-- answers with the recipe's child skill line, which the window never reopens for (#840). Selecting from addon
-- code (the list's SelectRecipe, the page's Init or SelectRecipe) writes the selection and schematic the craft
-- path reads, so a potion or a conversion is refused until /reload (#350, #376). The client's own search box
-- only sets the client's name filter, and the client rebuilds its list from its own event.
---@param recipeID integer
---@param anyProfession? boolean Open it even when the route page shows another profession.
function ns.ShowRecipe(recipeID, anyProfession)
	local info = C_TradeSkillUI.GetRecipeInfo(recipeID)
	if not (anyProfession or selected == ns.OpenSkillLine()) then
		return
	end
	-- A closed window, or one on another profession, has no row of this recipe to find. The player opens the
	-- profession themselves (the client refuses OpenTradeSkill from addon code, forever-core#538), and
	-- OpenRecipes says so, as SkillUp's other ways into a closed window do.
	local recipe = ns.RecipeData[recipeID]
	local skillLine = recipe and recipe.skillLine
	if not (ProfessionsFrame and ProfessionsFrame:IsShown()) or (skillLine and skillLine ~= ns.OpenSkillLine()) then
		if skillLine then
			SkillUpForever.API.OpenRecipes(skillLine)
		end
		return
	end
	if not (info and info.learned) then
		local name = info and info.name or (recipe and C_Spell.GetSpellName(recipeID))
		if name and not ns.GamepadUI() then
			ForeverCore.ProfessionTabs.ShowNative()
			ns.ShowUnlearnedRecipePreview(ProfessionsFrame.CraftingPage --[[@as SkillUpCraftingPage]], recipeID, name)
		end
		return
	end

	-- Hand the window back first: while SkillUp's side tab is selected the client's crafting page is only alpha
	-- hidden, so showing it raises no OnShow and its own hand-back never runs. The recipe would then be selected
	-- behind SkillUp's page, where the player cannot see it (#683).
	ForeverCore.ProfessionTabs.ShowNative()
	-- ShowNative gives the client its own crafting page back; showing the page from here would run its OnShow
	-- as addon code (#350).
	local shown = ShownRecipe()
	if shown and FirstRecipeID(shown) == FirstRecipeID(info) then
		-- No row is clicked and the client raises no selection change, so nothing else closes a preview over it.
		ns.CloseRecipePreview()
		return
	end
	local craftingPage = ProfessionsFrame.CraftingPage --[[@as SkillUpCraftingPage]]
	craftingPage.RecipeList.SearchBox:SetText(info.name)
end

-- The route can show any of the player's professions inside an open Professions window.
-- Opening a closed window still belongs to the player's spellbook control.
---@param skillLine integer?
---@return boolean
function ns.OpenRoute(skillLine)
	if not skillLine or InCombatLockdown() or not ns.RouteProfessions()[skillLine] then
		return false
	end
	if not ProfessionsFrame or not ProfessionsFrame:IsShown() then
		return SkillUpForever.API.OpenRecipes(skillLine)
	end
	ns.Pages.Select("route")
	selected = skillLine
	Render()
	return true
end

function ns.AttachRoute()
	CreatePage()
	ns.Pages.Register({
		id = "route",
		title = L["Route"],
		setting = function()
			return ns.db.showProfessionTabs and ns.db.showRouteTab
		end,
		page = page,
		prepare = Prepare,
	})
	ns.WhenStale("route", RefreshRoute)
	ns.WhenEvent("PLAYER_REGEN_ENABLED", ApplyPendingRoute)
	-- The crafting page's own selection and Create button decide whether this button is armed. These are the
	-- client's own callbacks after it has written them, never a write of ours into its frames (#350).
	EventRegistry:RegisterCallback("Professions.RecipeSelected", RefreshCraft, ns)
	EventRegistry:RegisterCallback("Professions.CraftingDisplayRefresh", RefreshCraft, ns)
	EventRegistry:RegisterCallback("Professions.TransactionUpdated", RefreshCraft, ns)
	-- Run after Blizzard handles the same event; never replace or hook its frame methods. The window's
	-- events arrive in bursts (a profession opening, a recipe learned), and one deferred pass covers them.
	local afterBlizzardPending = false
	local function AfterBlizzard()
		if afterBlizzardPending then
			return
		end
		afterBlizzardPending = true
		C_Timer.After(0, function()
			afterBlizzardPending = false
			ns.Pages.Sync()
			-- The window's own profession starts tracking on its own when its route has steps.
			if ProfessionsFrame:IsShown() then
				ns.AutoTrack(ns.OpenSkillLine())
			end
		end)
	end
	for _, event in ipairs({ "SKILL_LINES_CHANGED", "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_SHOW" }) do
		ns.WhenEvent(event, AfterBlizzard)
	end
end


end
FT.embedded.SkillUpForever:Add("SkillUpForever", Component, "UI/Route.lua")
