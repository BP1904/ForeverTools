-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
 ---@type string, SkillUpNamespace
local _, ns = ...

if ns.broken then
	return
end
local L = ns.L

-- Native item buttons read the shared tooltip's state. Use a different frame for tooltips SkillUp opens.
---@type GameTooltip?
local ownedTooltip

---@param tooltip GameTooltip
local function ClearOwnedTooltip(tooltip)
	tooltip:ClearLines()
	tooltip:ClearHandlerInfo()
	tooltip:ClearPadding()
end

---@param owner Frame
---@param anchor TooltipAnchor
---@return GameTooltip
function ns.OwnTooltip(owner, anchor)
	if not ownedTooltip then
		local tooltipName = "SkillUpForeverTooltip"
		ownedTooltip = CreateFrame("GameTooltip", tooltipName, UIParent, "GameTooltipTemplate") --[[@as GameTooltip]]
		-- The stock OnHide also dispatches a global tooltip event and hides the shared battle-pet tooltip.
		ownedTooltip:SetScript("OnHide", ClearOwnedTooltip)
		ownedTooltip:SetScript("OnUpdate", GameTooltip_OnUpdate)
	end
	ownedTooltip:ClearHandlerInfo()
	ownedTooltip:SetOwner(owner, anchor)
	return ownedTooltip
end

---@param owner Frame
function ns.HideOwnedTooltip(owner)
	if ownedTooltip and ownedTooltip:IsOwned(owner) then
		ownedTooltip:Hide()
	end
end

-- The stock panel-tab scripts hide the shared tooltip even when the tab has no tooltip of its own.
---@param tab Button
function ns.WireTabTooltip(tab)
	tab:SetScript("OnEnter", function(self)
		local label = self:GetFontString()
		if label and label:IsTruncated() then
			local tooltip = ns.OwnTooltip(self, "ANCHOR_RIGHT")
			tooltip:SetText(label:GetText())
			tooltip:Show()
		end
	end)
	tab:SetScript("OnLeave", ns.HideOwnedTooltip)
	tab:SetScript("OnHide", ns.HideOwnedTooltip)
end

local BAR_WIDTH = 250
local MIN_LABEL_GAP = 18
-- ProfessionsRankBarTemplate's art is 451 by 29, with a fill 439 by 18 inside it. The band fill is 10 high
-- native, so the art is scaled by 10/18 to about 250.6 wide and the bands run across the fill's 439 * 10/18.
local BAR_SCALE = 10 / 18
local BAR_HEIGHT = 18 * BAR_SCALE
local BAR_FILL_WIDTH = 439 * BAR_SCALE
-- The client's cooldown manager fill, 124 by 10 native: it stays 10 high and only its width varies, so the
-- bands do too. Tinted per difficulty band.
local BAND_ATLAS = "UI-HUD-CoolDownManager-Bar"
-- Forever's rested-XP pip, taller than it is wide.
local MARKER_ATLAS = "ui-hud-experiencebar-frame-pip-camelot"
local MARKER_HEIGHT = BAR_HEIGHT * 1.3
-- The bar frame's height, its gap below the line above, and the blank lines that make room for both:
-- GameTooltipText is 12 high with 2 between lines, as GameTooltip_InsertFrame counts them.
local BAR_FRAME_HEIGHT = BAR_HEIGHT + 30
local BAR_PADDING = 4
local BAR_LINES = math.ceil(math.floor(BAR_FRAME_HEIGHT + BAR_PADDING + 0.5) / (12 + 2))

-- The profession window's header skill bar (ProfessionsRankBarTemplate art), scaled down to tooltip size at its
-- own aspect. The tooltip and the crafting page's details pane each ask ns.LayoutSkillBar for one of these.
---@return SkillUpBar
function ns.CreateSkillBar()
	local frame = CreateFrame("Frame", nil, UIParent) --[[@as SkillUpBar]]
	frame:SetSize(BAR_WIDTH, BAR_FRAME_HEIGHT)

	local track = CreateFrame("Frame", nil, frame)
	track:SetPoint("TOPLEFT")
	track:SetSize(BAR_WIDTH, BAR_HEIGHT)
	frame.track = track

	local bg = track:CreateTexture(nil, "BACKGROUND")
	ns.Art.Fit(bg, "Professions-skillbar-bg", 451 * BAR_SCALE, 29 * BAR_SCALE)
	bg:SetPoint("TOPLEFT", -5 * BAR_SCALE, 3 * BAR_SCALE)
	local border = track:CreateTexture(nil, "OVERLAY")
	ns.Art.Fit(border, "Professions-skillbar-frame", 451 * BAR_SCALE, 29 * BAR_SCALE)
	border:SetPoint("TOPLEFT", -5 * BAR_SCALE, 3 * BAR_SCALE)

	frame.segments = {}
	for i, color in ipairs({ "orange", "yellow", "green", "grey" }) do
		local seg = track:CreateTexture(nil, "ARTWORK", nil, 1)
		seg:SetAtlas(BAND_ATLAS) -- art-ok: a bar fill, at its native 10 high; only its width follows the band
		seg:SetVertexColor(ns.COLORS[color]:GetRGB())
		seg:SetHeight(BAR_HEIGHT)
		frame.segments[i] = seg
	end

	frame.labels = {}
	for i = 1, 4 do
		frame.labels[i] = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	end

	frame.marker = track:CreateTexture(nil, "OVERLAY", nil, 7)
	ns.Art.Fit(frame.marker, MARKER_ATLAS, MARKER_HEIGHT, MARKER_HEIGHT)

	frame.you = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	frame:Hide()
	return frame
end

-- Lays the four colour bands out over [orange, grey + tail]; the tail keeps the
-- grey band visible and gives the marker somewhere to sit once a recipe is grey.
---@param bar SkillUpBar a frame ns.CreateSkillBar made
---@param t number[]
---@param skill number
---@return SkillUpBar
function ns.LayoutSkillBar(bar, t, skill)
	local height = BAR_HEIGHT
	local lo = t[1]
	local hi = t[4] + math.max(3, math.floor((t[4] - t[1]) * 0.12 + 0.5))
	local function X(value)
		return (math.min(math.max(value, lo), hi) - lo) / (hi - lo) * BAR_FILL_WIDTH
	end

	local edges = { t[1], t[2], t[3], t[4], hi }
	for i, seg in ipairs(bar.segments) do
		local left, right = X(edges[i]), X(edges[i + 1])
		seg:SetShown(right > left)
		seg:SetPoint("TOPLEFT", bar.track, "TOPLEFT", left, 0)
		seg:SetWidth(math.max(right - left, 0.1))
	end

	local lastX = -math.huge
	for i, label in ipairs(bar.labels) do
		local x = X(t[i])
		label:SetText(tostring(t[i]))
		label:ClearAllPoints()
		label:SetPoint("TOP", bar, "TOPLEFT", x, -height - 4)
		label:SetShown(x - lastX >= MIN_LABEL_GAP)
		if label:IsShown() then
			lastX = x
		end
	end
	bar.labels[1]:ClearAllPoints()
	bar.labels[1]:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, -height - 4)

	local mx = X(skill)
	bar.marker:SetPoint("CENTER", bar, "TOPLEFT", mx, -height / 2)
	bar.you:SetText(string.format(L["You: %d"], skill))
	bar.you:ClearAllPoints()
	bar.you:SetPoint("TOP", bar, "TOPLEFT", math.min(math.max(mx, 24), BAR_WIDTH - 24), -height - 16)
	return bar
end

-- The one bar a tooltip has, made the first time it needs it and kept afterwards.
---@type SkillUpBar?
local bar
-- The tooltip the bar was last put into. Item tooltips hook their clearing too, so only this one's clear may hide
-- the bar: another tooltip cleared after the recipe tooltip was drawn (a bag item refreshed or scanned after a
-- craft) hid the bar and left its blank lines behind.
---@type GameTooltip?
local barTooltip

-- The tooltips whose clearing has been hooked, so the bar hides and the lines kept for a tooltip are dropped.
---@type table<GameTooltip, true>
local hooked = {}

-- What each tooltip last drew, so the client asking for the same item on the same tooltip again is only a
-- lookup. The client clears a tooltip before it sets it again, and that clear drops this.
---@class SkillUpTooltipDrawn
---@field itemID integer
---@field mode string
---@field shifted boolean
---@field lines SkillUpTooltipLine[]
---@field craftPrice string?
---@field index table<integer, { entry: SkillUpTracked, item: SkillUpNeededItem }[]>
---@field bags integer

---@type table<GameTooltip, SkillUpTooltipDrawn>
local drawn = {}

-- Moved on every bag change: a route line reads the bags' count when it is drawn, so a count can only move
-- with one of these.
local bags = 0

-- Cleared for anything else, the tooltip no longer has the lines kept for it, nor the bar's blank lines if the bar
-- is in it.
---@param tooltip GameTooltip
local function Cleared(tooltip)
	if not ns.Usable(tooltip) then
		return
	end
	drawn[tooltip] = nil
	if bar and tooltip == barTooltip then
		bar:Hide()
		barTooltip = nil
	end
end

---@param tooltip GameTooltip
local function HookCleared(tooltip)
	if hooked[tooltip] then
		return
	end
	hooked[tooltip] = true
	if type(tooltip.HookScript) == "function" then
		tooltip:HookScript("OnTooltipCleared", Cleared)
	end
end

-- Puts the bar into the tooltip below line `after`. Blizzard's GameTooltip_InsertFrame measures the tooltip to
-- do this, and from our recipe-list handler those measurements are secret, so its arithmetic errored and the
-- error was blamed on SkillUp (#161). Here nothing reads the tooltip: the blank lines are our own, counted from
-- constants, and the bar hangs from the first of them, a line whose number we know.
---@param tooltip GameTooltip
---@param after integer the lines the tooltip has so far
---@param t number[]
---@param skill number
local function AddBar(tooltip, after, t, skill)
	bar = bar or ns.CreateSkillBar()
	local frame = ns.LayoutSkillBar(bar, t, skill)
	for _ = 1, BAR_LINES do
		GameTooltip_AddBlankLineToTooltip(tooltip)
	end
	frame:SetParent(tooltip)
	frame:ClearAllPoints()
	frame:SetPoint("TOPLEFT", _G[tooltip:GetName() .. "TextLeft" .. (after + 1)], "TOPLEFT", 0, -BAR_PADDING)
	tooltip:SetMinimumWidth(BAR_WIDTH)
	frame:Show()
	barTooltip = tooltip
	HookCleared(tooltip)
end

---@param copper number
---@return string
local function Money(copper)
	return C_CurrencyInfo.GetCoinTextureString(math.floor(copper + 0.5))
end

-- A profit reads as a green "+"; a cost is just the coins.
---@param copper number
---@param profit boolean
---@return string
function ns.FormatNet(copper, profit)
	return (profit and "|cff40ff40+|r" or "") .. Money(copper)
end

-- A recipe's own money, on its row and tooltip: a profit leads with a green "+", a cost with a red "-"
-- (RED_FONT_COLOR's ff2020).
---@param copper number
---@param profit boolean
---@return string
function ns.FormatSigned(copper, profit)
	return (profit and "|cff40ff40+|r" or "|cffff2020-|r") .. Money(copper)
end

local DAY = 86400

-- Seconds since an auction price was seen. Auctionator reports whole days, and
-- nothing past three weeks.
---@param price SkillUpPrice
---@return number?
function ns.PriceAge(price)
	if price.ageUnavailable then
		return nil
	end
	if price.days ~= nil then
		return price.days * DAY
	end
	return price.source == "auctionator" and 22 * DAY or nil
end

---@param price SkillUpPrice
---@return string
function ns.PriceAgeText(price)
	if price.ageUnavailable or (price.days == nil and price.source ~= "auctionator") then
		return L["unknown age"]
	elseif price.days == nil then
		return L["over 3 weeks ago"]
	elseif price.days == 0 then
		return L["today"]
	end
	return string.format(L["%dd ago"], price.days)
end

-- What to do about a reagent with no price. The
-- chosen addon's advice comes first; an installed fallback still gets its own advice when the chosen one is absent.
---@return string
function ns.UnpricedHint()
	local provider = ns.AuctionProvider()
	if provider == "forevertools" then
        return GetLocale() == "deDE" and "Im ForeverTools-Auktionshaus einen Preisscan ausführen." or "Run a price scan in the ForeverTools auction window."
    elseif provider == "auctionator" then
		return L["Scan the auction house with Auctionator, or visit a vendor, to price reagents."]
	elseif provider == "tsm" then
		return L["Update TradeSkillMaster's AuctionDB with the TSM desktop app, or visit a vendor, to price reagents."]
	elseif provider == "ahdb" then
		return L["Scan the auction house with AHDB, or visit a vendor, to price reagents."]
	elseif provider == "naowh" then
		return L["Update Naowh Forever's auction data, or visit a vendor, to price reagents."]
	elseif provider == "foreverledger" then
		return L["Run a full scan in Forever Ledger, or visit a vendor, to price reagents."]
	end
	-- luacheck: push no max line length
	return L["Visit a vendor to price reagents. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."]
	-- luacheck: pop
end

---@param price SkillUpPrice
---@return string
function ns.PriceSourceText(price)
	if price.sale then
		if price.loot then
			return string.format(L["you loot it from creatures, would sell for %s"], Money(price.sale))
		end
		return string.format(L["you gather it (%s), would sell for %s"], price.profession, Money(price.sale))
	end
	if price.loot and price.worth == "auction" then
		return L["you loot it from creatures, valued at its AH price"]
	elseif price.loot and price.worth == "vendor" then
		return L["you loot it from creatures, valued at its vendor sell price"]
	elseif price.loot then
		return L["you loot it from creatures"]
	elseif price.worth == "auction" then
		return string.format(L["you gather it (%s), valued at its AH price"], price.profession)
	elseif price.worth == "vendor" then
		return string.format(L["you gather it (%s), valued at its vendor sell price"], price.profession)
	elseif price.source == "gather" then
		return string.format(L["you gather it (%s)"], price.profession)
	elseif price.source == "vendor" then
		return L["vendor"]
	elseif price.source == "forevertools" then
        return "ForeverTools, " .. ns.PriceAgeText(price)
    elseif price.source == "auctionator" then
		return string.format(L["Auctionator, %s"], ns.PriceAgeText(price))
	elseif price.source == "ahdb" then
		return string.format(L["AHDB, %s"], ns.PriceAgeText(price))
	elseif price.source == "naowh" then
		return string.format(L["Naowh Forever, %s"], ns.PriceAgeText(price))
	elseif price.source == "foreverledger" then
		return string.format(L["Forever Ledger, %s"], ns.PriceAgeText(price))
	elseif price.source == "tsm" then
		return L["TradeSkillMaster"]
	elseif price.source == "auction" then
		if price.unknown then
			return L["price unknown"]
		end
		return L["Auction house"] .. ", " .. ns.PriceAgeText(price)
	end
	error("unknown price source: " .. tostring(price.source))
end

-- An unpriced reagent can still have a recipe this player can learn.
---@param itemID integer
---@return string?
local function ReagentLearnSource(itemID)
	local professions
	for _, recipeID in ipairs(ns.MakersOf(itemID)) do
		professions = professions or ns.PlayerProfessions()
		local profession = professions[ns.RecipeData[recipeID].skillLine]
		if profession and not ns.IsLearned(recipeID) and not ns.SpecialisationLocked(recipeID) then
			local source = ns.LearnSource(profession, recipeID)
			if source then
				return ns.LearnSourceText(source)
			end
		end
	end
end

-- One line per reagent with its price and source, then the craft and per-skill-up totals.
---@param tooltip GameTooltip
---@param recipeID integer
---@param d SkillUpDescription
local function AddCost(tooltip, recipeID, d)
	local reagents = ns.Reagents(recipeID)
	if not reagents or #reagents == 0 then
		return
	end
	GameTooltip_AddBlankLineToTooltip(tooltip)
	local stock = ns.RecipeUsesStock(recipeID) and {} or nil
	local shares = stock and ns.StockShares(reagents, stock)
	for index, reagent in ipairs(reagents) do
		local name = C_Item.GetItemNameByID(reagent.itemID) or string.format(L["item %d"], reagent.itemID)
		local left = reagent.quantity > 1 and string.format("%s x%d", name, reagent.quantity) or name
		local caps = shares and shares[index]
		local reagentStock = stock and ns.StockFor(stock, caps)
		local each, maker, price = ns.PriceRecipeReagent(reagent, reagentStock)
		if stock and reagentStock then
			ns.SpendStock(stock, reagentStock, caps)
		end
		if each then
			local source = maker and L["crafted"] or (price and ns.PriceSourceText(price) or L["crafted"])
			tooltip:AddDoubleLine(
				left,
				string.format("%s |cff808080(%s)|r", Money(each * reagent.quantity), source),
				1,
				1,
				1,
				1,
				1,
				1
			)
		else
			local source = ReagentLearnSource(reagent.itemID)
			local detail = source and string.format(L["%s (%s)"], L["no price"], source) or L["no price"]
			tooltip:AddDoubleLine(left, detail, 1, 1, 1, 0.5, 0.5, 0.5)
		end
	end
	if not d.cost then
		GameTooltip_AddDisabledLine(tooltip, ns.UnpricedHint())
		return
	end
	tooltip:AddDoubleLine(L["Reagents"], Money(d.cost), 1, 0.82, 0, 1, 1, 1)
	-- Vendor and auction are always shown side by side, so a small vendor loss can be compared with a possible
	-- auction profit. The profit follows the row's own per-craft or per-skill-up choice. Disenchant is absent under
	-- the explicit #464 hold until authoritative Forever yield data exists.
	local comparedSale = false
	---@param label string
	---@param value SkillUpValue
	local function AddSaleValue(label, value)
		comparedSale = true
		local net = d.cost - value.copper
		local per = ns.db.rowCost == "skillup" and d.chance and ns.Model.CostPerSkillUp(net, d.chance)
		local detail
		if per then
			detail = string.format(L["%s profit per skill-up"], ns.FormatSigned(math.abs(per), per < 0))
		else
			detail = string.format(L["%s profit per craft"], ns.FormatSigned(math.abs(net), net < 0))
		end
		tooltip:AddDoubleLine(label, string.format(L["%s (%s)"], Money(value.copper), detail), 1, 0.82, 0, 1, 1, 1)
	end
	if ns.db.craftValue ~= "none" then
		local values = ns.CraftSaleValues(recipeID)
		if values.vendor then
			AddSaleValue(L["Vendor sell price"], values.vendor)
		end
		if values.auction then
			AddSaleValue(L["Auction price"], values.auction)
		end
		if d.value and d.value.volume ~= nil then
			tooltip:AddDoubleLine(
				L["TSM regional sales per day"],
				string.format("%.2f", d.value.volume),
				1,
				0.82,
				0,
				1,
				1,
				1
			)
			GameTooltip_AddDisabledLine(tooltip, L["Average sold per auction house in your region, reported by TSM."])
		end
		-- The regional sale average is neither a vendor nor a listing, so it keeps its own line and its own name.
		local net, perSkillUp = d.net, d.perSkillUp
		if d.value and d.value.source == "sale" and net then
			comparedSale = true
			local sells = d.value.quantity ~= 1 and string.format(L["Sells for x%g"], d.value.quantity)
				or L["Sells for"]
			tooltip:AddDoubleLine(
				sells,
				string.format("%s |cff808080(%s)|r", Money(d.value.copper), L["Region sale average"]),
				1,
				0.82,
				0,
				1,
				1,
				1
			)

			tooltip:AddDoubleLine(
				net < 0 and L["Profit per craft"] or L["Net per craft"],
				ns.FormatSigned(math.abs(net), net < 0),
				1,
				0.82,
				0,
				1,
				1,
				1
			)
			if perSkillUp then
				local label = perSkillUp < 0 and L["Profit per skill-up"] or L["Per skill-up"]
				tooltip:AddDoubleLine(label, ns.FormatSigned(math.abs(perSkillUp), perSkillUp < 0), 1, 0.82, 0, 1, 1, 1)
			end
		end
	end
	-- Resale can be unknown while the reagents and chance are known. Keep their crafting-cost estimate without
	-- claiming a net cost or treating an unknown sale as zero.
	local perSkillUp = not comparedSale and ns.Model.CostPerSkillUp(d.cost, d.chance)
	if perSkillUp then
		tooltip:AddDoubleLine(L["Per skill-up"], ns.FormatSigned(perSkillUp, false), 1, 0.82, 0, 1, 1, 1)
	end
end

-- What a buff recipe's tooltip says about the buff and its reagents: the buff in the game's own words, then the
-- nearest zone each reagent drops in, with Questie (#357).
---@param recipeID integer
---@return { text: string, color: ColorMixin }[]
local function BuffLines(recipeID)
	local lines = {}
	if ns.BuffLevel(recipeID) == nil then
		return lines
	end
	local recipe = ns.RecipeData[recipeID]
	local output = recipe and recipe.output
	local buff = output and output.itemID and ns.BuffText(output.itemID)
	if buff then
		lines[#lines + 1] = { text = buff, color = GREEN_FONT_COLOR }
	end
	for _, reagent in ipairs(ns.Reagents(recipeID) or {}) do
		local zone = ns.DropZone(reagent.itemID)
		if zone then
			local name = C_Item.GetItemNameByID(reagent.itemID) or string.format(L["item %d"], reagent.itemID)
			lines[#lines + 1] = { text = string.format(L["%s drops in %s"], name, zone), color = GRAY_FONT_COLOR }
		end
	end
	return lines
end

---@param _ SkillUpNamespace
---@param row SkillUpRecipeRow
---@param data SkillUpRecipeNodeData
function ns.ShowRecipeTooltip(_, row, data)
	local info = data.recipeInfo
	if not ns.db.showTooltip or not info then
		return
	end
	local recipeInfo = Professions.GetHighestLearnedRecipe(info) or info
	local ctx = ns.SkillContext()
	local d = ns.Describe(recipeInfo, ctx)

	local learn = recipeInfo.learned == false and ctx and ns.LearnSource(ctx, recipeInfo.recipeID) or nil
	local where = ns.db.recipeTooltip
	local anchor = where == "cursor" and "ANCHOR_CURSOR" or where == "row" and "ANCHOR_RIGHT" or "ANCHOR_NONE"
	-- Blizzard can display a truncated name for this row before sending RecipeListOnEnter.
	---@type Region?
	local nativeOwner = where == "row" and GameTooltip:GetOwner() or nil
	local belowLabel = nativeOwner and nativeOwner == row.Label
	local tooltip = ns.OwnTooltip(row, belowLabel and "ANCHOR_NONE" or anchor)
	if belowLabel then
		tooltip:SetPoint("TOPLEFT", GameTooltip, "BOTTOMLEFT", 0, -4)
	elseif anchor == "ANCHOR_NONE" then
		-- Beside the window, past the side tabs on its right edge and level with the first: by the row, the
		-- tooltip covered the reagents (#163).
		tooltip:SetPoint("TOPLEFT", ProfessionsFrame.ProfessionsOverviewTab or ProfessionsFrame, "TOPRIGHT", 4, 0)
	end
	GameTooltip_SetTitle(tooltip, recipeInfo.name)
	local t = d.thresholds
	if t and ctx then
		local reqColor = ctx.skill < t[1] and RED_FONT_COLOR or HIGHLIGHT_FONT_COLOR
		GameTooltip_AddColoredLine(tooltip, string.format(L["Skill range starts at %d"], t[1]), reqColor)
		-- The title and the line above: SetOwner cleared the tooltip.
		AddBar(tooltip, 2, t, ctx.skill)
		if d.chance then
			GameTooltip_AddColoredLine(
				tooltip,
				string.format(L["Skill-up chance: %d%%"], math.floor(d.chance * 100 + 0.5)),
				ns.COLORS[d.color]
			)
		end
	else
		GameTooltip_AddDisabledLine(tooltip, L["No skill data for this recipe yet."])
	end
	if learn then
		GameTooltip_AddDisabledLine(tooltip, string.format(L["Not learned · %s"], ns.LearnSourceText(learn)))
		if learn.kind == "trainer" and ctx then
			local training = ns.TrainingFor(ctx, recipeInfo.recipeID)
			local fee = training and training[1]
			if fee ~= nil then
				tooltip:AddDoubleLine(L["Trainer"], Money(fee), 1, 1, 1, 1, 1, 1)
			end
		elseif learn.kind == "scroll" and learn.itemID then
			local price = ns.Price(learn.itemID)
			-- An unknown record is a placeholder the planner keeps for ranking, not a price: with Buy reagents on
			-- it carries copper 0. Printing it would tell a player the pattern is free.
			if price and not price.unknown then
				tooltip:AddDoubleLine(
					L["Recipe item"],
					string.format("%s |cff808080(%s)|r", Money(price.copper), ns.PriceSourceText(price)),
					1,
					1,
					1,
					1,
					1,
					1
				)
			end
		end
	end
	for _, buff in ipairs(BuffLines(recipeInfo.recipeID)) do
		GameTooltip_AddColoredLine(tooltip, buff.text, buff.color)
	end
	AddCost(tooltip, recipeInfo.recipeID, d)
	tooltip:Show()
end

local MAX_USES = 5
local BAND_LABELS = { orange = L["orange"], yellow = L["yellow"], green = L["green"] }
-- The threshold each band ends at.
local BAND_END = { orange = 2, yellow = 3, green = 4 }

-- One line to draw later: what it is and everything it needs, so a cached answer costs only the drawing.
---@class SkillUpTooltipLine
---@field kind "blank"|"double"|"disabled"|"normal"|"route"|"shiftHint"
---@field text? string
---@field right? string
---@field r? number
---@field g? number
---@field b? number
---@field itemID? integer
---@field count? integer

---@return SkillUpTooltipLine
local function BlankLine()
	return { kind = "blank" }
end

---@param text string
---@return SkillUpTooltipLine
local function NormalLine(text)
	return { kind = "normal", text = text }
end

---@param text string
---@return SkillUpTooltipLine
local function DisabledLine(text)
	return { kind = "disabled", text = text }
end

---@param left string
---@param right string
---@param color ColorMixin
---@return SkillUpTooltipLine
local function DoubleLine(left, right, color)
	local r, g, b = color:GetRGB()
	return { kind = "double", text = left, right = right, r = r, g = g, b = b }
end

---@param itemID integer
---@return SkillUpTooltipLine
local function RouteLine(itemID)
	return { kind = "route", itemID = itemID }
end

---@param count integer
---@return SkillUpTooltipLine
local function ShiftHintLine(count)
	return { kind = "shiftHint", count = count }
end

-- Recipe patterns are identified by the bundled RecipeScrolls table, never by parsing arbitrary item text. It is
-- keyed by recipe, so it is turned around by pattern once rather than walked on every hover (#1094).
---@type table<integer, integer[]>?
local recipesByPattern

---@param itemID integer
---@return integer[]?
local function RecipesTaughtBy(itemID)
	if not recipesByPattern then
		recipesByPattern = {}
		for recipeID, scroll in pairs(ns.RecipeScrolls) do
			local pattern = scroll[1]
			local recipeIDs = recipesByPattern[pattern]
			if not recipeIDs then
				recipeIDs = {}
				recipesByPattern[pattern] = recipeIDs
			end
			recipeIDs[#recipeIDs + 1] = recipeID
		end
		for _, recipeIDs in pairs(recipesByPattern) do
			table.sort(recipeIDs)
		end
	end
	return recipesByPattern[itemID]
end

---@param itemID integer
---@return SkillUpTooltipLine[]
local function PatternProfitLines(itemID)
	if ns.db.craftValue == "none" or not ns.RecipeScrolls then
		return {}
	end
	local recipeIDs = RecipesTaughtBy(itemID)
	if not recipeIDs then
		return {}
	end
	local lines = {}
	for _, recipeID in ipairs(recipeIDs) do
		local recipe = ns.RecipeData[recipeID]
		local info
		if recipe then
			info = {}
			for key, value in pairs(recipe) do
				info[key] = value
			end
			info.recipeID = recipeID
		end
		local d = info and ns.Describe(info, ns.SkillContext())
		local values = d and d.cost and ns.CraftSaleValues(recipeID)
		for _, sale in
			ipairs(values and { { "Vendor sell price", values.vendor }, { "Auction price", values.auction } } or {})
		do
			local label, value = sale[1], sale[2]
			if value then
				local net = d.cost - value.copper
				lines[#lines + 1] = DoubleLine(
					L[label],
					string.format(
						"%s (%s %s)",
						Money(value.copper),
						L[net < 0 and "Profit per craft" or "Net per craft"],
						ns.FormatSigned(math.abs(net), net < 0)
					),
					ns.COLORS.green
				)
			end
		end
	end
	return lines
end

-- Route lines are drawn from the tracked routes and the bags as they are now: declared before Draw, built
-- below from the route index.
local DrawRouteNeeds

---@param tooltip GameTooltip
---@param lines SkillUpTooltipLine[]
local function Draw(tooltip, lines)
	local anyDrawn = false
	for _, line in ipairs(lines) do
		if line.kind == "route" then
			local itemID = line.itemID
			if itemID then
				anyDrawn = DrawRouteNeeds(tooltip, itemID) or anyDrawn
			end
		elseif line.kind == "shiftHint" then
			local count = line.count
			if anyDrawn and count then
				GameTooltip_AddDisabledLine(tooltip, string.format(L["Shift: used in %d of your recipes"], count))
			end
		elseif line.kind == "blank" then
			GameTooltip_AddBlankLineToTooltip(tooltip)
			anyDrawn = true
		elseif line.kind == "double" then
			tooltip:AddDoubleLine(line.text, line.right, 1, 1, 1, line.r, line.g, line.b)
			anyDrawn = true
		elseif line.kind == "disabled" then
			GameTooltip_AddDisabledLine(tooltip, line.text)
			anyDrawn = true
		elseif line.kind == "normal" then
			GameTooltip_AddNormalLine(tooltip, line.text)
			anyDrawn = true
		else
			error("unknown tooltip line: " .. tostring(line.kind))
		end
	end
end

-- "yellow until 115": the band the recipe is in now and where it ends.
---@param t number[]
---@param skill number
---@return string
---@return ColorMixin
local function Band(t, skill)
	local band = ns.Model.Color(t, skill)
	if band == "red" then
		return string.format(L["Skill range starts at %d"], t[1]), ns.COLORS.red
	elseif band == "grey" then
		return L["grey"], ns.COLORS.grey
	end
	return string.format(L["%s until %d"], BAND_LABELS[band], t[BAND_END[band]]), ns.COLORS[band]
end

-- Recipes of your professions that still skill up and use this item: learned
-- ones first, then by the skill they need.
---@param itemID integer
---@return SkillUpUse[]
local function Uses(itemID)
	local professions = ns.PlayerProfessions()
	local uses = {}
	for _, recipeID in ipairs(ns.UsedIn(itemID)) do
		local profession = professions[ns.RecipeData[recipeID].skillLine]
		local t = profession and ns.RangeThresholds(profession, recipeID)
		if t and profession.skill < t[4] then
			uses[#uses + 1] = { recipeID = recipeID, t = t, skill = profession.skill, learned = ns.IsLearned(recipeID) }
		end
	end
	table.sort(uses, function(a, b)
		if a.learned ~= b.learned then
			return a.learned
		end
		if a.t[1] ~= b.t[1] then
			return a.t[1] < b.t[1]
		end
		return a.recipeID < b.recipeID
	end)
	return uses
end

-- The tracked routes' items, by item: built once after a change, so a hover across many items matches its
-- own instead of rebuilding every tracked route's material list each time.
---@type table<integer, { entry: SkillUpTracked, item: SkillUpNeededItem }[]>?
local routeNeeds
---@type SkillUpTracked[]?
local routeNeedsSource
---@return table<integer, { entry: SkillUpTracked, item: SkillUpNeededItem }[]>
local function RouteNeedsIndex()
	local index = routeNeeds
	if index then
		return index
	end
	routeNeedsSource = ns.TrackedNeeds()
	index = {}
	for _, entry in ipairs(routeNeedsSource) do
		for _, item in ipairs(entry.items) do
			local rows = index[item.itemID]
			if not rows then
				rows = {}
				index[item.itemID] = rows
			end
			rows[#rows + 1] = { entry = entry, item = item }
		end
	end
	routeNeeds = index
	return index
end

-- The route lines an item draws, by the route index and bag count they were worked out from, so a tooltip
-- the client cleared re-adds them without reading the bags or formatting them again.
---@class SkillUpRouteText
---@field index table<integer, { entry: SkillUpTracked, item: SkillUpNeededItem }[]>
---@field bags integer
---@field lines { text: string, good: boolean }[]
---@type table<integer, SkillUpRouteText>
local routeTexts = {}

---@param itemID integer
---@return { text: string, good: boolean }[]
local function RouteTexts(itemID)
	local index = RouteNeedsIndex()
	local cached = routeTexts[itemID]
	if cached and cached.index == index and cached.bags == bags then
		return cached.lines
	end
	local lines = {}
	local rows = index[itemID]
	if rows then
		local indexInRows = 1
		while indexInRows <= #rows do
			local entry = rows[indexInRows].entry
			---@type number?
			local have = 0
			local need = 0
			repeat
				local item = rows[indexInRows].item
				local held = ns.RouteDemand.Held(item)
				have = have and held and have + held
				need = need + item.need
				indexInRows = indexInRows + 1
			until not rows[indexInRows] or rows[indexInRows].entry ~= entry
			if have then
				lines[#lines + 1] = {
					text = string.format(
						L["Route: %d/%d · %s to %d"],
						math.min(have, need),
						need,
						entry.plan.profession.name,
						entry.plan.target
					),
					good = have >= need,
				}
			end
		end
	end
	routeTexts[itemID] = { index = index, bags = bags, lines = lines }
	return lines
end

-- "Route: 28/567 · Leatherworking to 150" for each tracked route that needs the item, with the count the
-- bags hold now. The item's cached lines hold only the marker for these, so looting does not rebuild them.
---@param tooltip GameTooltip
---@param itemID integer
---@return boolean drawn
DrawRouteNeeds = function(tooltip, itemID)
	local lines = RouteTexts(itemID)
	if #lines == 0 then
		return false
	end
	GameTooltip_AddBlankLineToTooltip(tooltip)
	for _, line in ipairs(lines) do
		GameTooltip_AddColoredLine(tooltip, line.text, line.good and ns.COLORS.green or NORMAL_FONT_COLOR)
	end
	return true
end

-- Which profession and skill make a buff consumable, from the maker with the lowest skill range start, ties to the
-- lower recipe ID (#357).
---@param itemID integer
---@return SkillUpTooltipLine[]
local function MadeByLines(itemID)
	local lines = {}
	if not ns.BuffItems[itemID] then
		return lines
	end
	local best, bestSkill, first
	local professions = ns.PlayerProfessions()
	for _, recipeID in ipairs(ns.MakersOf(itemID)) do
		local recipe = ns.RecipeData[recipeID]
		local name = recipe and C_TradeSkillUI.GetTradeSkillDisplayName(recipe.skillLine)
		if name then
			first = first or { name = name }
			local profession = professions[recipe.skillLine] or { skillLine = recipe.skillLine, modifier = 0 }
			local t = ns.RangeThresholds(profession, recipeID)
			local skill = t and t[1]
			if skill and (not best or skill < bestSkill) then
				best, bestSkill = { name = name }, skill
			end
		end
	end
	local maker = best or first
	if not maker then
		return lines
	end
	lines[1] = BlankLine()
	lines[2] = NormalLine(
		best and string.format(L["Made by %s %d"], maker.name, bestSkill) or string.format(L["Made by %s"], maker.name)
	)
	return lines
end

---@param uses SkillUpUse[]
---@return SkillUpTooltipLine[]
local function UsedInLines(uses)
	local lines = { BlankLine(), NormalLine(L["Used in"]) }
	for i, use in ipairs(uses) do
		if i > MAX_USES then
			lines[#lines + 1] = DisabledLine(string.format(L["+%d more"], #uses - MAX_USES))
			break
		end
		local band, color = Band(use.t, use.skill)
		local name = C_Spell.GetSpellName(use.recipeID) or string.format(L["recipe %d"], use.recipeID)
		-- The game's own profession name, so a line says which of your professions the recipe belongs to (#670).
		local recipe = ns.RecipeData[use.recipeID]
		local profession = recipe and C_TradeSkillUI.GetTradeSkillDisplayName(recipe.skillLine)
		if profession then
			name = string.format(L["%s: %s"], profession, name)
		end
		lines[#lines + 1] = DoubleLine(use.learned and name or string.format(L["%s (unlearned)"], name), band, color)
	end
	return lines
end

-- What an item's tooltip says, by item and by what changes it (the mode and Shift), so the client setting the
-- same tooltip again only draws it. Anything that can move a line drops the lot (Core/Changes.lua).
---@type table<integer, table<string, SkillUpTooltipLine[]>>
local itemLines = {}
---@type table<integer, string|false>
local craftPrices = {}
-- A gathering line, by the skill line it is for and the skill it asks; nil is an unknown requirement.
---@type table<string, SkillUpTooltipLine[]>
local gatherLines = {}

local function ClearTooltipLines()
	itemLines, craftPrices, gatherLines = {}, {}, {}
	drawn = {}
end
ns.WhenStale("tooltipCache", ClearTooltipLines)

-- The routes that need an item are indexed once per route change. A bag change only drops the index when the
-- tools the routes lack actually moved, so looting unrelated loot does not rebuild it.
local function DropRouteNeeds()
	routeNeeds, routeNeedsSource = nil, nil
	routeTexts = {}
end
ns.WhenStale("tooltipRoute", DropRouteNeeds)

local function ValidateRouteNeeds()
	bags = bags + 1
	routeTexts = {}
	if routeNeeds and ns.TrackedNeeds() ~= routeNeedsSource then
		DropRouteNeeds()
	end
end
ns.WhenStale("tooltipRouteTools", ValidateRouteNeeds)

---@param itemID integer
---@return string?
local function CraftedItemPrice(itemID)
	local cached = craftPrices[itemID]
	if cached ~= nil then
		return cached or nil
	end
	local makers = ns.MakersOf(itemID)
	if #makers == 0 then
		craftPrices[itemID] = false
		return nil
	end
	local cheapest
	for _, recipeID in ipairs(makers) do
		local output = ns.RecipeOutput(recipeID)
		if output and output.itemID == itemID then
			local cost = ns.CraftCost(recipeID)
			if cost then
				local each = cost / output.quantity
				cheapest = cheapest and math.min(cheapest, each) or each
			end
		end
	end
	local sale = ns.AuctionatorSalePrice(itemID)
	local line = string.format(
		L["Crafting cost: %s / Auctionator sale: %s"],
		cheapest and Money(cheapest) or "?",
		sale and Money(sale) or "?"
	)
	craftPrices[itemID] = line
	return line
end

---@param itemID integer
---@param mode string
---@param shifted boolean
---@return SkillUpTooltipLine[]
local function ItemLines(itemID, mode, shifted)
	local variants = itemLines[itemID]
	if not variants then
		variants = {}
		itemLines[itemID] = variants
	end
	local key = mode .. (shifted and ":shift" or "")
	local lines = variants[key]
	if lines then
		return lines
	end
	-- Off shows only what a pattern's recipe makes against its sale, cached like the other modes so the client
	-- setting the same tooltip again describes nothing (#1094).
	if mode == "off" then
		lines = PatternProfitLines(itemID)
		variants[key] = lines
		return lines
	end
	local uses = Uses(itemID)
	lines = {}
	for _, line in ipairs(MadeByLines(itemID)) do
		lines[#lines + 1] = line
	end
	for _, line in ipairs(PatternProfitLines(itemID)) do
		lines[#lines + 1] = line
	end
	-- Drawn from the route index and the bags when the tooltip is set, never baked into this item's cache.
	if ns.db.showTooltipRoute then
		lines[#lines + 1] = RouteLine(itemID)
	end
	if mode == "route" then
		if shifted and #uses > 0 then
			for _, line in ipairs(UsedInLines(uses)) do
				lines[#lines + 1] = line
			end
		elseif not shifted and #uses > 0 then
			lines[#lines + 1] = ShiftHintLine(#uses)
		end
	elseif #uses > 0 then
		for _, line in ipairs(UsedInLines(uses)) do
			lines[#lines + 1] = line
		end
	end
	variants[key] = lines
	return lines
end

---@param tooltip GameTooltip
---@param data TooltipData
local function AddUses(tooltip, data)
	if not ns.Usable(tooltip) then
		return
	end
	local itemID = data and data.id
	-- Checked before anything tests the id: even its truth test errors while it is secret.
	if issecretvalue and issecretvalue(itemID) then
		return
	end
	local mode = ns.db.reagentTooltip
	if not itemID then
		return
	end
	if mode ~= "off" and mode ~= "route" and mode ~= "full" then
		error("unknown reagent tooltip mode: " .. tostring(mode))
	end
	local shifted = mode == "route" and IsShiftKeyDown()
	local lines = ItemLines(itemID, mode, shifted)
	local craftPrice = ns.db.craftedItemTooltip and CraftedItemPrice(itemID) or nil
	local index = RouteNeedsIndex()
	local last = drawn[tooltip]
	if
		last
		and last.itemID == itemID
		and last.mode == mode
		and last.shifted == shifted
		and last.lines == lines
		and last.craftPrice == craftPrice
		and last.index == index
		and last.bags == bags
	then
		return
	end
	HookCleared(tooltip)
	Draw(tooltip, lines)
	if craftPrice and not (last and last.itemID == itemID and last.craftPrice == craftPrice) then
		GameTooltip_AddNormalLine(tooltip, craftPrice)
	end
	drawn[tooltip] = {
		itemID = itemID,
		mode = mode,
		shifted = shifted,
		lines = lines,
		craftPrice = craftPrice,
		index = index,
		bags = bags,
	}
end

-- Shift changes what an item tooltip shows, but only the client may redraw its own tooltip: a RefreshData from
-- here wrote the tooltip's refresh state as ours and the game then refused to use a bag's item (#708). Our lines
-- are added below the client's and cannot be taken back in place, so they follow the next tooltip the client
-- itself sets, which reads IsShiftKeyDown then.

-- Gathering (#122): the skill a herb or ore node asks, found by the name on its tooltip, and a gatherable
-- corpse's. Both are coloured from your live skill with Classic's gathering bands (Model.GatherThresholds).

-- "Mining 175" and how it colours at your skill, for a gathering profession you have; "?" for an unknown
-- requirement. Nothing for a profession you don't have. The line is kept by the skill it asks, so a repeated
-- tooltip set does not read your professions again.
---@param skillLine integer
---@param required number?
---@return SkillUpTooltipLine[]
local function GatherLines(skillLine, required)
	local key = string.format("%d:%s", skillLine, required and tostring(required) or "?")
	local lines = gatherLines[key]
	if lines then
		return lines
	end
	local profession = ns.PlayerProfessions()[skillLine]
	if not profession then
		lines = {}
	elseif not required then
		lines = { DoubleLine(profession.name, "?", ns.COLORS.unknown) }
	else
		local band, color = Band(ns.Model.GatherThresholds(required), profession.skill)
		lines = { DoubleLine(string.format(L["%s %d"], profession.name, required), band, color) }
	end
	gatherLines[key] = lines
	return lines
end

---@param tooltip GameTooltip
---@param skillLine integer
---@param required number?
local function AddGatherLine(tooltip, skillLine, required)
	Draw(tooltip, GatherLines(skillLine, required))
end

-- The first line of a tooltip's data, when it can be read.
---@param data TooltipData?
---@return string?
local function FirstLine(data)
	local lines = data and data.lines
	local first = lines and lines[1]
	return first and ns.Readable(first.leftText)
end

-- A herb or ore node, by the gameobject entry in its tooltip's GUID.
---@param tooltip GameTooltip
---@param data TooltipData
local function AddNodeSkill(tooltip, data)
	if not ns.Usable(tooltip) or not ns.db.gatherTooltip then
		return
	end
	-- The object's GUID carries its gameobject entry in every client language (#826).
	-- A tooltip without an entry uses the bundled names for the client's locale.
	local guid = data and ns.Readable(data.guid)
	local entry = type(guid) == "string" and tonumber(guid:match("^GameObject%-%d+%-%d+%-%d+%-%d+%-(%d+)"))
	local node = entry and ns.NodeEntrySkills[entry]
	if not entry then
		local names = ns.NodeSkills[GetLocale()]
		local name = FirstLine(data)
		node = names and name and names[name]
	end
	if node then
		AddGatherLine(tooltip, node[1], node[2])
	end
end

-- The line the client adds to a corpse something can be gathered from, in its own words in every language,
-- and the gathering skill each one is for: Skinning, Herbalism, Mining.
---@type table<string, integer>?
local corpseLines

---@return table<string, integer>
local function CorpseLines()
	if not corpseLines then
		corpseLines = {}
		for text, skillLine in pairs({
			[UNIT_SKINNABLE_LEATHER or false] = 393,
			[UNIT_SKINNABLE_HERB or false] = 182,
			[UNIT_SKINNABLE_ROCK or false] = 186,
		}) do
			if text then
				corpseLines[text] = skillLine
			end
		end
	end
	return corpseLines
end

---@param tooltip GameTooltip
---@param data TooltipData
local function AddCorpseSkill(tooltip, data)
	if not ns.Usable(tooltip) or not ns.db.gatherTooltip then
		return
	end
	local skillLine
	local lines = CorpseLines()
	for _, line in ipairs(data and data.lines or {}) do
		local text = ns.Readable(line.leftText)
		skillLine = text and lines[text]
		if skillLine then
			break
		end
	end
	if not skillLine then
		return
	end
	-- Read before any test: a secret unit token errors even on its truth test.
	local unit = ns.Readable((select(2, tooltip:GetUnit())))
	local level = unit and ns.Readable(UnitLevel(unit))
	AddGatherLine(tooltip, skillLine, ns.Model.CorpseSkill(level))
end

function ns.AttachItemTooltips()
	TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, AddUses)
	TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Object, AddNodeSkill)
	TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, AddCorpseSkill)
end


end
FT.embedded.SkillUpForever:Add("SkillUpForever", Component, "UI/Tooltip.lua")
