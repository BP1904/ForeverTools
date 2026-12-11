local addonName, FT = ...
local ns = FT.scrollingLoot

ns.NotificationRow = {}

local NotificationRow = ns.NotificationRow
local rowIdCounter = 0
local OUTLINE_OFFSETS = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }

local ROUNDED_BACKDROP = {
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true,
    tileSize = 16,
    edgeSize = 12,
    insets = { left = 4, right = 4, top = 4, bottom = 4 },
}

local function UpdateOutline(frame, region, outlines, radius, width)
    local layers = outlines[region]
    local text = radius > 0 and region:IsShown() and region:GetText()
    if not text or text == "" or text:find("|[TA]") then
        if layers then
            for _, layer in ipairs(layers) do
                layer:Hide()
            end
        end
        return
    end

    -- Preserve the colored foreground and avoid duplicating inline coin icons.
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h(.-)|h", "%1")
    local path, size, flags = region:GetFont()
    if not layers then
        layers = {}
        outlines[region] = layers
        for index = 1, #OUTLINE_OFFSETS do
            local layer = frame:CreateFontString(nil, "ARTWORK")
            layer:SetJustifyH("LEFT")
            layer:SetWordWrap(false)
            if type(layer.SetMaxLines) == "function" then
                layer:SetMaxLines(1)
            end
            layer:SetTextColor(0, 0, 0, 1)
            layers[index] = layer
        end
    end

    for index, layer in ipairs(layers) do
        local offset = OUTLINE_OFFSETS[index]
        layer:SetFont(path, size, flags or "")
        layer:ClearAllPoints()
        layer:SetPoint("LEFT", region, "LEFT", offset[1] * radius, offset[2] * radius)
        if width then
            layer:SetWidth(width)
        end
        layer:SetText(text)
        layer:Show()
    end
end

function NotificationRow.Create(parent)
    rowIdCounter = rowIdCounter + 1
    local frame = CreateFrame("Button", "ForeverToolsScrollingLootRow" .. rowIdCounter, parent, "BackdropTemplate")
    frame:SetSize(200, 28)
    frame:SetFrameStrata("HIGH")
    -- Mouse interaction is opt-in so notifications do not block camera or
    -- character clicks during normal play.
    frame:EnableMouse(false)
    frame:RegisterForClicks("AnyUp")
    local outlines = {}

    -- Background texture
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(frame)
    bg:SetColorTexture(0, 0, 0, 0.35)
    bg:Hide()
    frame.bg = bg

    function frame:ApplyBackground(config)
        local opacity = config.backgroundOpacity or 0.35

        self.bg:ClearAllPoints()
        self.bg:SetAllPoints(self)

        if not config.showBackground then
            self.bg:Hide()
            self:SetBackdrop(nil)
            return
        end

        if config.backgroundRounded then
            self.bg:Hide()
            self:SetBackdrop(ROUNDED_BACKDROP)
            self:SetBackdropColor(0.0, 0.0, 0.0, opacity)
            self:SetBackdropBorderColor(1.0, 1.0, 1.0, opacity)
            return
        end

        self:SetBackdrop(nil)
        self.bg:SetColorTexture(0.0, 0.0, 0.0, opacity)
        self.bg:Show()
    end

    -- Icon texture
    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(24, 24)
    icon:SetPoint("LEFT", frame, "LEFT", 4, 0)
    frame.icon = icon

    -- Main text (Item Name, Money String, or Honor String)
    local mainText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    mainText:SetPoint("LEFT", icon, "RIGHT", 6, 0)
    mainText:SetJustifyH("LEFT")
    mainText:SetWordWrap(false)
    if type(mainText.SetMaxLines) == "function" then
        mainText:SetMaxLines(1)
    end
    frame.mainText = mainText

    -- Quantity text
    local quantityText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    quantityText:SetPoint("LEFT", mainText, "RIGHT", 6, 0)
    quantityText:SetTextColor(0.8, 0.8, 0.8, 1.0)
    frame.quantityText = quantityText

    -- Total owned in carried bags and bank
    local ownedText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    ownedText:SetPoint("LEFT", quantityText, "RIGHT", 10, 0)
    ownedText:SetTextColor(0.7, 0.7, 0.7, 1.0)
    frame.ownedText = ownedText

    -- Vendor value text
    local vendorText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    vendorText:SetPoint("LEFT", ownedText, "RIGHT", 10, 0)
    vendorText:SetTextColor(0.7, 0.7, 0.7, 1.0)
    frame.vendorText = vendorText

    -- Tooltip events
    frame:SetScript("OnEnter", function(self)
        if self.itemLink and GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(self.itemLink)
            GameTooltip:Show()
        end
    end)

    frame:SetScript("OnLeave", function(self)
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)

    -- Click event (standard item link chat insertion if shift-clicked)
    frame:SetScript("OnClick", function(self, button)
        if self.itemLink and IsModifiedClick("CHATLINK") then
            HandleModifiedItemClick(self.itemLink)
        end
    end)

    function frame:SetRecord(record, config)
        self.record = record
        self.itemLink = record.itemLink

        local iconSize = config.iconSize or 24
        local fontSize = config.fontSize or 14
        local maxWidth = config.maxWidth or 480

        self:SetHeight(iconSize + 4)
        self:EnableMouse(config.mouseInteraction and record.kind == "item")

        -- Icon
        if config.showIcons and record.texture then
            self.icon:SetTexture(record.texture)
            self.icon:SetSize(iconSize, iconSize)
            self.icon:Show()
            self.mainText:ClearAllPoints()
            self.mainText:SetPoint("LEFT", self.icon, "RIGHT", 6, 0)
        else
            self.icon:Hide()
            self.mainText:ClearAllPoints()
            self.mainText:SetPoint("LEFT", self, "LEFT", 6, 0)
        end

        -- Apply the effect to each font string, including rows reused from the pool.
        local fontPath, fontFlags, defaultPath = ns.Media.GetFontPath(config.fontName or "")
        local effect = ns.TextEffects[config.textEffect] or ns.TextEffects.DEFAULT
        local strength = config.textEffectStrength or ns.Defaults.textEffectStrength
        local outlineRadius = effect.outlinePadding and (strength - 1) * 0.5 + effect.outlinePadding or 0
        local shadowOffset = effect.shadow and strength + 1 or 0
        -- Native shadow also strengthens outlined coin text without redrawing its icons.
        local mainShadow = record.kind == "money" and record.coinIconsText and effect.outlinePadding
            and outlineRadius or shadowOffset
        fontFlags = effect.flags or fontFlags or ""
        local function ApplyFont(region, size, inheritedFont, offset)
            if not region:SetFont(fontPath, size, fontFlags) then
                region:SetFont(defaultPath, size, fontFlags)
            end
            if effect.flags == nil then
                region:SetShadowColor(inheritedFont:GetShadowColor())
                region:SetShadowOffset(inheritedFont:GetShadowOffset())
            else
                region:SetShadowColor(0, 0, 0, offset > 0 and 1 or 0)
                region:SetShadowOffset(offset, -offset)
            end
        end
        ApplyFont(self.mainText, fontSize, GameFontHighlight, mainShadow)
        ApplyFont(self.quantityText, fontSize, GameFontNormal, shadowOffset)
        -- Scale secondary text proportionally; no arbitrary fixed floor.
        ApplyFont(self.ownedText, math.max(6, fontSize - 2), GameFontNormalSmall, shadowOffset)
        ApplyFont(self.vendorText, math.max(6, fontSize - 2), GameFontNormalSmall, shadowOffset)

        self:ApplyBackground(config)

        if record.kind == "item" then
            local r, g, b = ns.ApiCompat.GetItemQualityColor(record.quality)
            self.mainText:SetText(record.name or record.itemLink or "Unknown Item")
            self.mainText:SetTextColor(r, g, b, 1.0)

            if config.showQuantity and record.quantity and record.quantity > 1 then
                self.quantityText:SetText("x" .. record.quantity)
                self.quantityText:Show()
            else
                self.quantityText:Hide()
                self.quantityText:SetText("")
            end

            local countParts = {}
            if config.showOwnedCount and type(record.bagCount) == "number" and record.bagCount > 0 then
                local bagsFormat = ns.L.BAGS_COUNT_FORMAT or "Bags: %d"
                table.insert(countParts, string.format(bagsFormat, record.bagCount))
            end
            if config.showOwnedCount and type(record.bankCount) == "number" and record.bankCount > 0 then
                local bankFormat = ns.L.BANK_COUNT_FORMAT or "Bank: %d"
                table.insert(countParts, string.format(bankFormat, record.bankCount))
            end

            if #countParts > 0 then
                self.ownedText:SetText(table.concat(countParts, " / "))
                self.ownedText:Show()
            else
                self.ownedText:Hide()
                self.ownedText:SetText("")
            end

            if config.showVendorValue and record.sellPrice and record.sellPrice > 0 then
                self.vendorText:SetText(ns.ApiCompat.FormatMoney(record.sellPrice))
                self.vendorText:Show()
            else
                self.vendorText:Hide()
                self.vendorText:SetText("")
            end

        elseif record.kind == "money" then
            self.mainText:SetText(record.coinIconsText or record.formattedText or "Money")
            self.mainText:SetTextColor(1.0, 1.0, 1.0, 1.0)
            self.quantityText:Hide()
            self.ownedText:Hide()
            self.vendorText:Hide()

        end

        -- Bound long localized names without changing the stored item link used
        -- by tooltips and modified clicks.
        self.mainText:SetWidth(maxWidth)
        local mainWidth = self.mainText:GetStringWidth() or 0
        local quantWidth = self.quantityText:IsShown() and (self.quantityText:GetStringWidth() or 0) or 0
        local ownedWidth = self.ownedText:IsShown() and (self.ownedText:GetStringWidth() or 0) or 0
        local vendorWidth = self.vendorText:IsShown() and (self.vendorText:GetStringWidth() or 0) or 0
        local iconWidth = self.icon:IsShown() and iconSize or 0

        local fixedWidth = iconWidth
        if iconWidth > 0 then fixedWidth = fixedWidth + 6 end
        if quantWidth > 0 then fixedWidth = fixedWidth + 6 + quantWidth end
        if ownedWidth > 0 then fixedWidth = fixedWidth + 10 + ownedWidth end
        if vendorWidth > 0 then fixedWidth = fixedWidth + 10 + vendorWidth end

        local availableMainWidth = math.max(40, maxWidth - fixedWidth - 12)
        mainWidth = math.min(mainWidth, availableMainWidth)
        self.mainText:SetWidth(mainWidth)
        self:SetWidth(math.max(80, fixedWidth + mainWidth + 12))
        UpdateOutline(self, self.mainText, outlines, outlineRadius, mainWidth)
        UpdateOutline(self, self.quantityText, outlines, outlineRadius)
        UpdateOutline(self, self.ownedText, outlines, outlineRadius)
        UpdateOutline(self, self.vendorText, outlines, outlineRadius)

        -- Visibility, alpha, and position are animation state owned by
        -- NotificationManager. Content refreshes must not flash a fading row
        -- back to full opacity or expose a pooled row before it is positioned.
    end

    function frame:Reset()
        self.record = nil
        self.itemLink = nil
        self:Hide()
        self:EnableMouse(false)
        self:ClearAllPoints()
        self:SetAlpha(1.0)
    end

    return frame
end
