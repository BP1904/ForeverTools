-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
---@type string, ForeverTrackerNamespace
local _, ns = ...

---@class ForeverTrackerFontString : FontString
---@field baseLineHeight? number AutoScalingFontStringMixin caches the unscaled line height here
---@field ScaleTextToFit? fun(self: ForeverTrackerFontString)

---@class ForeverTrackerHeaderFrame : Frame
---@field Text? ForeverTrackerFontString

---@class ForeverTrackerLineFrame : Frame
---@field Text? FontString
---@field Dash? FontString

---@class ForeverTrackerBlockFrame : Frame
---@field HeaderText? FontString
---@field usedLines? table<any, ForeverTrackerLineFrame>

---@class ForeverTrackerModule : Frame
---@field uiOrder? number
---@field parentContainer? Frame
---@field Header? ForeverTrackerHeaderFrame
---@field usedBlocks? table<string, table<any, ForeverTrackerBlockFrame>> Blizzard's module model keeps its blocks here
---@field headerMenu? boolean
---@field trackerBuiltWidth? number the width the section's blocks were last built at
---@field SetTrackerContentsWidth fun(self: ForeverTrackerModule): number the contents width at the column's
---@field IsDirty? fun(self: ForeverTrackerModule): boolean whether the section's own data changed since its last build
---@field show? ForeverTrackerShowSetting the section's own show switch, when it has one
---@field GetContextMenuParent fun(self: ForeverTrackerModule): Frame
---@field SetContainer fun(self: ForeverTrackerModule, container: Frame)
---@field IsTruncated fun(self: ForeverTrackerModule): boolean
---@field trackerMenu? fun(target: ForeverTrackerTarget, menu: ForeverTrackerMenuBuilder) the declarative menu contract
---@field trackerClick? fun(target: ForeverTrackerTarget, button: string) the declarative click contract
---@field trackerClickHint? fun(target: ForeverTrackerTarget): string? the localized click action
---@field trackerClickHint? fun(target: ForeverTrackerTarget): string? the localized action name shown in the block
-- tooltip
---@field OnBlockHeaderClick? fun(self: ForeverTrackerModule, block: any, button: string)

---@class ForeverTrackerSettings
---@field stayUnder? boolean keep the column under the tracker instead of moving left when space is short

---@class ForeverTrackerHostAPI
---@field GetStayUnder fun(): boolean
---@field SetStayUnder fun(value: boolean)

-- The client's own objective tracker. Its presence says Blizzard_ObjectiveTracker loaded, which defines the section
-- template every Forever section is built from, and the column sits under its last line or pins left of it. The column
-- reads its position, visibility, collapse and drag state, and the bottom of its NineSlice or header.
---@class ForeverNativeTrackerFrame : Frame
---@field NineSlice Frame?
---@field Header Frame?
---@field isDragging boolean?

-- Keep our sections and their frame pools entirely outside the native module collection and its Edit Mode path.
if not ObjectiveTrackerFrame then
	return
end

-- A consumer's old tracker settings, offered once by the first module that attaches with a `legacySettings` table.
-- Saved variables are not there while the files load, so the copy waits for ForeverCore's ADDON_LOADED.
local pendingLegacy

-- The runtime store when Core.lua publishes one; an older consumer's spec can still supply ForeverToolsSkillUpCoreDB directly.
---@return table?
local function Database()
	if type(ns.Store) == "function" then
		return ns.Store()
	end
	return ForeverToolsSkillUpCoreDB
end

-- Copy the first legacy table offered into the runtime store's trackerHost, once. Each field is taken only when it
-- has the shape the host reads; the rest keep the fresh defaults. Later offers are ignored. True when it copied.
---@return boolean
local function CopyLegacy()
	local db = Database()
	if type(db) ~= "table" or pendingLegacy == nil then
		return false
	end
	local legacy = pendingLegacy
	pendingLegacy = nil
	local settings = ns.TrackerHostSettings()
	if settings.migrated == true then
		return false
	end
	for field, kind in pairs({
		locked = "boolean",
		scale = "number",
		backdropOpacity = "number",
	}) do
		if type(legacy[field]) == kind then
			settings[field] = legacy[field]
		end
	end
	-- The legacy table predates placement: only a detached one (attached false) holds a spot the player dragged to,
	-- and an attached one (true or missing) drops it, the same as Settings migrates the store's own table. A place
	-- the store already has is kept, and setting one marks the store migrated, so the store's own flag is not read.
	if legacy.attached == false and type(legacy.x) == "number" and type(legacy.y) == "number" then
		settings.x, settings.y = legacy.x, legacy.y
	end
	settings.placement = settings.placement or "under"
	settings.migrated = true
	return true
end
ns.MigrateTrackerSettings = CopyLegacy

---@param module ForeverTrackerModule
local function OfferLegacy(module)
	if pendingLegacy == nil and type(module.legacySettings) == "table" then
		pendingLegacy = module.legacySettings
		return true
	end
	return false
end

-- Runs `callback` once the world is entered and saved variables are loaded. Defined before the foreign-column branch
-- below, since core's tracker sections wait on it with either column. A copy the loader boots after one of those
-- events has fired (Loader.Seen) waits only for the rest: EventUtil.ContinueAfterAllEvents never completes for an
-- event that came before it was registered. The one wait starts as this file runs, so a section created after login
-- (in an unwrapped load no loader saw the events) joins it instead of waiting on an event already past.
local worldReady, worldWaiting = false, {}
do
	local loader = rawget(_G, "ForeverCoreLoader")
	local seen = type(loader) == "table" and type(loader.Seen) == "function" and loader.Seen or nil
	local pending = {}
	for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "VARIABLES_LOADED" }) do
		if not (seen and seen(event)) then
			pending[#pending + 1] = event
		end
	end
	local function Ready()
		worldReady = true
		local waiting = worldWaiting
		worldWaiting = {}
		-- One failing section must not strand the rest; without the client's handler (offline specs) errors raise.
		local getHandler = rawget(_G, "geterrorhandler")
		for _, callback in ipairs(waiting) do
			if getHandler then
				xpcall(callback, getHandler())
			else
				callback()
			end
		end
	end
	if #pending == 0 then
		worldReady = true
	else
		EventUtil.ContinueAfterAllEvents(Ready, unpack(pending))
	end
end
---@param callback fun()
function ns.AfterWorldEvents(callback)
	if worldReady then
		callback()
	else
		worldWaiting[#worldWaiting + 1] = callback
	end
end

-- A store build that still vendors UI/TrackerHost.lua can load before ForeverCore (Adventure Guide, Commissions and
-- Field Guide load before it alphabetically). That copy registers the one companion column in ForeverTrackerHost and
-- reuses whatever is already there, so adopt the existing column instead of drawing a second one over it: every call
-- the old API has is forwarded, and the backdrop calls it predates answer without drawing anything.
local existing = ForeverTrackerHost
if type(existing) == "table" then
	local api = {}
	for _, name in ipairs({
		"Attach",
		"Debug",
		"GetPlacement",
		"GetScale",
		"GetSettings",
		"GetStayUnder",
		"IsAttached",
		"IsAttachedToQuestTracker",
		"IsLocked",
		"OnAttachmentChanged",
		"SavePosition",
		"SetAttached",
		"SetLocked",
		"SetPlacement",
		"SetScale",
		"SetSectionMaxHeight",
		"SetStayUnder",
	}) do
		local method = existing[name]
		if type(method) == "function" then
			api[name] = method
		end
	end
	if type(api.GetBackdropOpacity) ~= "function" then
		function api.GetBackdropOpacity()
			return 0
		end
	end
	if type(api.SetBackdropOpacity) ~= "function" then
		function api.SetBackdropOpacity(_) end
	end
	if type(api.GetStayUnder) ~= "function" then
		function api.GetStayUnder()
			return false
		end
	end
	if type(api.SetStayUnder) ~= "function" then
		function api.SetStayUnder(_) end
	end
	-- The consumer drops its own tracker table once it attaches, so keep the first one offered for the runtime store,
	-- the same as core's own host does: the settings are not lost while the older column is the one drawing.
	local attach = api.Attach
	function api.Attach(module, show)
		if OfferLegacy(module) then
			CopyLegacy()
		end
		return attach(module, show)
	end
	---@cast api ForeverTrackerHostAPI
	ns.TrackerHost = api
	-- Core's own tracker files must not run against a column core did not build.
	ns.TrackerHostForeign = true
	return
end

-- The column frame, its pools and its events are made at Start (end of file): defining the runtime touches nothing.
---@class ForeverTrackerColumn: Frame
---@field MarkDirty fun(self: ForeverTrackerColumn)
---@field IsCollapsed fun(self: ForeverTrackerColumn): boolean
---@field ForceExpand fun(self: ForeverTrackerColumn)
---@type ForeverTrackerColumn
local host
---@class ForeverTrackerHostAPI
local api = {}
local MIN_SCALE, MAX_SCALE = 0.5, 2
local fallbackSettings = { attached = false, scale = 1, backdropOpacity = 0, stayUnder = false }
local ready = false
local function Coordinate(value)
	value = ns.Readable(value)
	if type(value) == "number" and value == value and math.abs(value) ~= math.huge then
		return value
	end
end
-- The saved backdrop opacity is a fraction, so the value the slider writes and the value the texture reads are the
-- same number. It is not a separate on/off switch: 0 is off, and every value above it is the texture's opacity.
local function Opacity(value)
	if type(value) ~= "number" or value ~= value then
		return 0
	end
	return math.max(0, math.min(1, value))
end
-- The column sits at its placement until the player drags it, and saved x and y mean a dragged position. Settings with
-- no placement predate it: an old attached placement (`attached` true or missing) drops its saved spot once, so it
-- follows its place, and a free position the player dragged (attached false with x and y) is kept. The player's Lock
-- choice stays either way. `attached` then mirrors whether the column follows the quest tracker under it, which is
-- what an addon's "Attach to quest tracker" checkbox reads.
---@return ForeverTrackerSettings
local function Settings()
	local settings = ns.TrackerHostSettings and ns.TrackerHostSettings() or fallbackSettings
	if settings.placement == nil and settings.attached ~= false then
		settings.x, settings.y = nil, nil
	end
	settings.locked = settings.locked == true
	settings.stayUnder = settings.stayUnder == true
	local scale = settings.scale
	if type(scale) ~= "number" or scale ~= scale then
		settings.scale = 1
	else
		settings.scale = math.max(MIN_SCALE, math.min(MAX_SCALE, scale))
	end
	settings.backdropOpacity = Opacity(settings.backdropOpacity)
	settings.x, settings.y = Coordinate(settings.x), Coordinate(settings.y)
	if settings.placement ~= "left" then
		settings.placement = "under"
	end
	settings.attached = settings.placement == "under" and not (settings.x and settings.y)
	return settings
end
-- The column's width in its own units: the 260 of the client's ObjectiveTrackerContainer header template, so a Forever
-- section reads at the width its template was drawn for.
local WIDTH = 260
-- The column is a child of UIParent, so its scale is only the player's own tracker scale.
local function MatchScale()
	-- Saved variables, and with them the user's scale, are not ready while the files load.
	host:SetScale(ready and Settings().scale or 1)
end
-- A header drag moves the column, and the Lock switch stops it; both live in UI/TrackerLock.lua, which the TOC loads
-- before this one.
local Drag
-- The optional backdrop spans the whole private column, so every Forever section sits on it at once. It is one
-- texture on the host rather than chrome each addon draws, and it uses the game's own tooltip background art, tinted
-- the way the tooltip tints it. Off is simply opacity 0; drawing it only changes a texture, never a frame, so the
-- slider is safe to move in combat.
local BACKDROP_ATLAS = "Tooltip-NineSlice-Center"
local BACKDROP_INSET = 6
local backdrop

local function BackdropTint()
	local color = rawget(_G, "TOOLTIP_DEFAULT_BACKGROUND_COLOR")
	if color then
		local getter = color.GetRGB
		if type(getter) == "function" then
			local r, g, b = getter(color)
			if type(r) == "number" and type(g) == "number" and type(b) == "number" then
				return r, g, b
			end
		end
		if type(color.r) == "number" and type(color.g) == "number" and type(color.b) == "number" then
			return color.r, color.g, color.b
		end
	end
	-- The tooltip's saved default when the client's colour object is not available (tests, and a stripped client).
	return 0.09, 0.09, 0.19
end

local function ApplyBackdrop(settings)
	local opacity = settings.backdropOpacity or 0
	backdrop:SetShown(opacity > 0)
	if opacity > 0 then
		local r, g, b = BackdropTint()
		backdrop:SetVertexColor(r, g, b, opacity)
	end
end
local function IsLocked()
	return Settings().locked
end
local modules, queued = {}, false
local pendingAttachments = {}
local pools

-- Edit Mode sizes the shared tracker fonts, and a tracker replacement can shrink them and their stock sources to 1 px
-- (EllesmereUI does, and strips their shadow), so every section's text turned unreadable at once (#1099). The text
-- core builds keeps its own fallback fonts at the game's minimum sizes, in the game font's locale-aware face with a
-- shadow, and follows the shared font again once that is readable. The game's own tracker is never touched.
local LINE_FONT, LINE_FALLBACK, LINE_MINIMUM = "ObjectiveTrackerLineFont", "ForeverCoreTrackerLineFont", 12
local HEADER_FONT, HEADER_FALLBACK, HEADER_MINIMUM = "ObjectiveTrackerHeaderFont", "ForeverCoreTrackerHeaderFont", 14

---@type table<FontString, boolean>
local usingFallback = setmetatable({}, { __mode = "k" })

-- Font heights are whole pixels but come back as 32-bit floats (the stock 14 pt header reads 13.999999046326 once Edit
-- Mode scales it), so a height is compared rounded: a strict comparison called a readable font too small (#1134).
---@param size any
---@param minimum number
---@return boolean readable false when size is not a number
local function IsReadable(size, minimum)
	return type(size) == "number" and math.floor(size + 0.5) >= minimum
end

-- Whether AutoScalingFontStringMixin holds a cached baseLineHeight smaller than the current font's measured line
-- height (for example 1 px cached before switching to the 14 px fallback, #1182). Returns false when GetLineHeight()
-- cannot measure a positive height yet (hidden or pre-layout) or already matches baseLineHeight (a readable font whose
-- line height naturally rounds slightly below minimum), so SettleFonts never triggers a per-frame layout loop.
---@param text ForeverTrackerFontString
---@param minimum number
---@return boolean stale
local function HasStaleTextScale(text, minimum)
	if type(text.baseLineHeight) ~= "number" or IsReadable(text.baseLineHeight, minimum) then
		return false
	end
	if type(text.GetLineHeight) ~= "function" then
		return true
	end
	local lineHeight = text:GetLineHeight()
	if type(lineHeight) ~= "number" or lineHeight <= 0 then
		return false
	end
	return math.floor(lineHeight + 0.5) > text.baseLineHeight
end

-- Clear the line height AutoScalingFontStringMixin cached, and recompute it at the font the text carries now. Text
-- without the mixin has no cache, and either method can be absent, so every step is optional. If GetLineHeight() is
-- present and returns nil or 0 (before layout or while hidden), leave baseLineHeight nil so the next SetText caches
-- the real height rather than 0 or throwing on nil.
---@param text ForeverTrackerFontString
local function ResetTextScale(text)
	if text.baseLineHeight ~= nil then
		text.baseLineHeight = nil
	end
	if type(text.SetTextScale) == "function" then
		text:SetTextScale(1)
	end
	if type(text.ScaleTextToFit) == "function" then
		if type(text.GetLineHeight) ~= "function" then
			text:ScaleTextToFit()
		else
			local lineHeight = text:GetLineHeight()
			if type(lineHeight) == "number" and lineHeight > 0 then
				text:ScaleTextToFit()
			end
		end
	end
end

---@param text FontString?
---@param shared string the font object the game gives this text
---@param fallback string core's fallback font name
---@param minimum number
---@return boolean changed whether the text's size may have moved
local function ReadableFont(text, shared, fallback, minimum)
	if not text or not text.GetFont then
		return false
	end
	local scaling = text --[[@as ForeverTrackerFontString]]
	-- AutoScalingFontStringMixin caches the line height on its first ScaleTextToFit and scales every later string
	-- against it. A switch under that cache would leave a height taken at the unreadable size, so it is cleared at
	-- every switch and repaired if one outlived the font (#1182).
	local stale = HasStaleTextScale(scaling, minimum)
	if usingFallback[text] then
		local face = rawget(_G, shared) --[[@as Font?]]
		if not (face and IsReadable(select(2, face:GetFont()), minimum)) then
			if not stale then
				return false
			end
			ResetTextScale(scaling)
			return true
		end
		text:SetFontObject(shared)
		usingFallback[text] = nil
		ResetTextScale(scaling)
		return true
	end
	local size = select(2, text:GetFont())
	if type(size) ~= "number" or IsReadable(size, minimum) then
		if not stale then
			return false
		end
		ResetTextScale(scaling)
		return true
	end
	if not rawget(_G, fallback) then
		local file, _, flags = GameFontNormal:GetFont()
		local font = CreateFont(fallback)
		font:SetFont(file, minimum, flags)
		font:SetShadowColor(0, 0, 0, 1)
		font:SetShadowOffset(1, -1)
	end
	text:SetFontObject(fallback)
	-- The fallback carries no alignment: the shared object gives text its left and top edge.
	text:SetJustifyH("LEFT")
	text:SetJustifyV("TOP")
	usingFallback[text] = true
	ResetTextScale(scaling)
	return true
end

---@param block ForeverTrackerBlockFrame
---@return boolean changed
local function ReadableBlockFonts(block)
	local changed = ReadableFont(block.HeaderText, LINE_FONT, LINE_FALLBACK, LINE_MINIMUM)
	for _, line in pairs(block.usedLines or {}) do
		changed = ReadableFont(line.Text, LINE_FONT, LINE_FALLBACK, LINE_MINIMUM) or changed
		changed = ReadableFont(line.Dash, LINE_FONT, LINE_FALLBACK, LINE_MINIMUM) or changed
	end
	return changed
end

-- Settles every font of a section's header and kept blocks, and marks the section dirty when one moved, so it builds
-- again at the new size.
---@param module ForeverTrackerModule
---@return boolean changed
local function SettleFonts(module)
	local changed = ReadableFont(module.Header and module.Header.Text, HEADER_FONT, HEADER_FALLBACK, HEADER_MINIMUM)
	for _, blocks in pairs(module.usedBlocks or {}) do
		for _, block in pairs(blocks) do
			changed = ReadableBlockFonts(block) or changed
		end
	end
	if changed and type(module.MarkDirty) == "function" then
		module:MarkDirty()
	end
	return changed
end

local function Acquire(parent, template)
	local info = C_XMLUtil.GetTemplateInfo(template)
	local pool = pools:GetOrCreatePool(info and info.type or "Frame", parent, template)
	---@class ForeverTrackerPooledFrame : Frame
	---@field HeaderText? FontString
	---@field GetLine? function
	---@field FreeLine? function
	---@field OnAnimFinished? function
	local frame, isNew = pool:Acquire(template)
	frame.template = template
	return frame, isNew
end

local function GetLine(block, key, template)
	template = template or block.parentModule.lineTemplate
	local line = block:GetExistingLine(key)
	if line and line.template ~= template then
		block:FreeLine(line)
		line = nil
	end
	if not line then
		line = Acquire(block, template)
		line:SetParent(block)
		line:Show()
	end
	block.usedLines[key] = line
	line.objectiveKey, line.parentBlock, line.used = key, block, true
	ReadableFont(line.Text, LINE_FONT, LINE_FALLBACK, LINE_MINIMUM)
	ReadableFont(line.Dash, LINE_FONT, LINE_FALLBACK, LINE_MINIMUM)
	return line
end

local function FreeLine(block, line)
	block.usedLines[line.objectiveKey] = nil
	pools:Release(line)
	line:Hide()
	if line.OnFree then
		line:OnFree(block)
	end
end

local function FreeResources(resources, onFree)
	for key, frame in pairs(resources or {}) do
		if not frame.used then
			resources[key] = nil
			if onFree and frame.OnFree then
				frame:OnFree()
			end
			pools:Release(frame)
		end
	end
end

-- Our blocks have no native reward toasts; their animations stay in the private cache.
local function OnAnimFinished(block)
	if block.activeAnim ~= block.AddAnim then
		block.parentModule:RemoveBlockFromCache(block)
		block.parentModule:MarkDirty()
		block:SetAlpha(0)
	end
	block.activeAnim = nil
	if block.pendingAnim then
		local anim = block.pendingAnim
		block.pendingAnim = nil
		block:TryPlayAnim(anim)
	end
end

-- Every section but the one that fills the rest of the column caps at this many UI units. A section that asks for the
-- room the others leave scrolls in it, while Legacy's zone and SkillUp's reagents stay in view.
local SECTION_MAX_HEIGHT = 200
-- The bar's track plus the item frame's overhang and its spacing. Every section keeps it whether or not it scrolls,
-- so its text width never depends on how tall its blocks turn out: a list that starts or stops scrolling keeps its
-- wrapping and needs no second build at another width (#795).
local SCROLL_GUTTER = 18
local SCROLL_BAR_GAP = 10 -- the space between the blocks and the bar
local SCROLL_HEADER_GAP = 4 -- the bar starts this far under the header's rule

-- A section taller than its cap scrolls under its header instead of being cut off. Only core's own frames move: the
-- ScrollFrame takes the module's ContentsFrame as its scroll child, blocks keep their anchors to it, and the module's
-- header stays outside the viewport. Every section uses the same wrapper, so a consumer never writes a scrollbar.
-- The blocks contain the quest item buttons, which are secure in the client, and those buttons are protected with
-- every ancestor up to the column. The column therefore lays nothing out in combat: MarkDirty holds the pass until
-- PLAYER_REGEN_ENABLED, so no SetPoint, SetHeight, SetParent, Show or Hide can touch a button or its ancestors.
local Module = {}
function Module:SetContainer(container)
	self.parentContainer = container
	self:SetParent(container)
	-- A section needs a place before its first build: the client wraps and measures each line at the width its anchors
	-- resolve to, and a clean section keeps that build. The layout pass moves it to its slot.
	self:ClearAllPoints()
	self:SetPoint("TOPLEFT", container, "TOPLEFT", 0, 0)
	if self.trackerScrollable then
		self:CreateTrackerScroll()
	end
end
function Module:AcquireFrame(template)
	local frame, isNew = Acquire(self, template)
	frame:SetParent(self.ContentsFrame)
	ReadableFont(frame.HeaderText, LINE_FONT, LINE_FALLBACK, LINE_MINIMUM)
	if frame.GetLine then
		frame.GetLine, frame.FreeLine = GetLine, FreeLine
		if frame.OnAnimFinished then
			frame.OnAnimFinished = OnAnimFinished
		end
	end
	return frame, isNew
end
function Module:FreeBlock(block)
	self:RemoveBlockFromCache(block, true)
	block:Free()
	self.usedBlocks[block.template][block.id] = nil
	pools:Release(block)
	self:OnFreeBlock(block)
end
function Module:FreeUnusedTimerBars()
	FreeResources(self.usedTimerBars)
end
function Module:FreeUnusedProgressBars()
	FreeResources(self.usedProgressBars, true)
end
function Module:FreeUnusedRightEdgeFrames()
	FreeResources(self.usedRightEdgeFrames)
end
function Module.GetContextMenuParent(_)
	return host
end

-- Every block's offset from the top of the scroll child, in the same order the module laid them out. The arithmetic
-- mirrors ObjectiveTrackerModuleMixin's anchors: the first block hangs fromHeaderOffsetY under the header, and every
-- later block hangs fromBlockOffsetY under the one before it.
---@return { block: any, start: number }[]
function Module:BlockStarts()
	local starts = {}
	local offset = -(tonumber(self.fromHeaderOffsetY) or -10)
	local block = self.firstBlock
	while block do
		starts[#starts + 1] = { block = block, start = offset }
		offset = offset + (block.height or block:GetHeight() or 0) - (tonumber(self.fromBlockOffsetY) or -10)
		block = block.nextBlock
	end
	return starts
end

-- The block whose top is at or above the view: the block the player is reading, which the next layout keeps in place.
---@param starts { block: any, start: number }[]
---@return number
function Module:TopBlockIndex(starts)
	local offset = self.scrollOffset or 0
	local index = 1
	for position, entry in ipairs(starts) do
		if entry.start <= offset + 0.5 then
			index = position
		else
			break
		end
	end
	return index
end

-- Remember the quest at the top, and how far into it the view is, before a layout rebuilds the list, so a quest
-- finishing or a distance changing cannot jump the view. The index is the fallback for a quest that left the list.
function Module:CaptureScrollAnchor()
	if not self.trackerScrollable then
		return
	end
	if type(self.IsCollapsed) == "function" and self:IsCollapsed() then
		return
	end
	local starts = self:BlockStarts()
	if #starts == 0 then
		return
	end
	local index = self:TopBlockIndex(starts)
	local entry = starts[index]
	self.scrollAnchorID = entry and entry.block.id
	self.scrollAnchorIndex = entry and index
	self.scrollAnchorDepth = (self.scrollOffset or 0) - (index > 1 and entry.start or 0)
end

-- The offset that shows the remembered quest where it was. The first block keeps the module's own gap under the header,
-- so it starts at zero; a later block starts at its own top edge. A quest that left gives its place to the block there.
---@param starts { block: any, start: number }[]
---@return number
function Module:ApplyScrollAnchor(starts)
	local index, depth
	if self.scrollAnchorID ~= nil then
		for position, entry in ipairs(starts) do
			if entry.block.id == self.scrollAnchorID then
				index, depth = position, self.scrollAnchorDepth
				break
			end
		end
	end
	index = index or self.scrollAnchorIndex or 1
	if #starts == 0 then
		return 0
	end
	index = math.max(1, math.min(#starts, index))
	return (index > 1 and starts[index].start or 0) + (depth or 0)
end

-- The contents hang from the header at the scroll offset, not from the viewport: a viewport with no room has a height
-- of 0, which the client treats as no height at all, so it has no rect, and nothing anchored to it would either.
function Module:PlaceTrackerContents()
	self.ContentsFrame:SetPoint("TOPLEFT", self.Header, "BOTTOMLEFT", 0, self.scrollOffset or 0)
end

---@param offset number
function Module:SetScrollOffset(offset)
	if InCombatLockdown() then
		return
	end
	local range = self.scrollRange or 0
	offset = math.max(0, math.min(range, tonumber(offset) or 0))
	self.scrollOffset = offset
	if self.scrollFrame then
		self:PlaceTrackerContents()
	end
	if self.scrollBar then
		self.updatingScrollBar = true
		self.scrollBar:SetScrollPercentage(range > 0 and offset / range or 0, true)
		self.updatingScrollBar = false
	end
	self:CaptureScrollAnchor()
	if self.OnScrollChanged then
		self:OnScrollChanged()
	end
end

---@param delta number
function Module:OnTrackerWheel(delta)
	if InCombatLockdown() or not self.trackerOverflow then
		return
	end
	local starts = self:BlockStarts()
	if #starts == 0 then
		return
	end
	local offset = self.scrollOffset or 0
	local viewport = self.trackerViewport or 0
	if viewport <= 0 then
		return
	end
	-- Keep a line of overlap on a full page, and half the view when less than two lines fit.
	local page = viewport - math.min(16, viewport / 2)
	local target = delta > 0 and 0 or (self.scrollRange or 0)
	for index, entry in ipairs(starts) do
		local start = index == 1 and 0 or entry.start
		if delta > 0 then
			if start < offset then
				target = start
			else
				break
			end
		elseif start > offset then
			target = start
			break
		end
	end
	if delta > 0 then
		target = math.max(target, offset - page)
	else
		target = math.min(target, offset + page)
	end
	self:SetScrollOffset(target)
end

---@param percentage number
function Module:OnScrollBarPercentage(percentage)
	if InCombatLockdown() or self.updatingScrollBar then
		return
	end
	local range = self.scrollRange or 0
	self:SetScrollOffset((tonumber(percentage) or 0) * range)
end

-- A frozen view keeps every secure item button beside its quest. The client has no disabled minimal scrollbar art, so
-- the bar stays visible at half alpha and the wheel does nothing until combat ends.
---@param frozen boolean
function Module:SetScrollFrozen(frozen)
	self.scrollFrozen = frozen
	if not self.scrollBar then
		return
	end
	self.scrollBar:SetScrollAllowed(not frozen)
	self.scrollBar:SetAlpha(frozen and 0.5 or 1)
	if self.scrollFrame then
		self.scrollFrame:EnableMouseWheel(not frozen)
	end
	self:EnableMouseWheel(not frozen)
end

-- Builds the viewport once, on the first attach, out of core's own frames: a frame that clips its children, holding the
-- module's own ContentsFrame, so every block and every pooled line keeps its parent and its anchors. It is not a
-- ScrollFrame: the client places a scroll child only when its ScrollFrame next draws, so a section built in the frame
-- it attached would wrap and measure its lines with no width, each counting as one row (#795). Plain anchors resolve
-- at once, and scrolling moves the contents' anchor.
function Module:CreateTrackerScroll()
	if self.scrollFrame or not self.ContentsFrame or not self.Header then
		return
	end
	local scroll = CreateFrame("Frame", nil, self)
	scroll:SetClipsChildren(true)
	scroll:SetPoint("TOPLEFT", self.Header, "BOTTOMLEFT", 0, 0)
	scroll:SetPoint("TOPRIGHT", self.Header, "BOTTOMRIGHT", 0, 0)
	scroll:SetHeight(0)
	scroll:EnableMouseWheel(true)
	scroll:SetScript("OnMouseWheel", function(_, delta)
		self:OnTrackerWheel(delta)
	end)
	local contents = self.ContentsFrame
	contents:SetParent(scroll)
	contents:ClearAllPoints()
	-- The blocks take the column's width less the gutter from the start, so the first build measures its text there.
	contents:SetHeight(0)
	self.scrollFrame = scroll
	self:PlaceTrackerContents()
	self:SetTrackerContentsWidth()

	-- The client's minimal scrollbar is an EventFrame on ScrollBarMixin, not a Slider. Its percentage drives the
	-- viewport; the wheel above moves one block.
	local bar = CreateFrame("EventFrame", nil, self, "MinimalScrollBar")
	bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", SCROLL_BAR_GAP, -SCROLL_HEADER_GAP)
	bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", SCROLL_BAR_GAP, 0)
	bar:RegisterCallback("OnScroll", function(_, percentage)
		self:OnScrollBarPercentage(percentage)
	end, self)
	bar:SetVisibleExtentPercentage(0)
	bar:Hide()
	self.scrollBar = bar

	self:EnableMouseWheel(true)
	self:SetScript("OnMouseWheel", function(_, delta)
		self:OnTrackerWheel(delta)
	end)
	self:SetScrollFrozen(InCombatLockdown())
end

-- The blocks' width: the section's, less the gutter the bar sits in.
function Module:SetTrackerContentsWidth()
	local width = math.max(0, (self:GetWidth() or 0) - SCROLL_GUTTER)
	if self.scrollFrame and self.scrollContentsWidth ~= width then
		self.scrollContentsWidth = width
		self.ContentsFrame:SetWidth(width)
	end
	return width
end

-- A native quest POI sits left of its block, and an item hotkey may extend right. A ScrollFrame clips both
-- axes, even when it is only used to scroll vertically. Read our visible descendants' actual horizontal edges,
-- expand just the viewport, and counter-offset its child so text keeps its original width and screen position.
local function HorizontalOverflow(contents, width)
	if not contents.GetChildren then
		return 0, 0
	end
	local origin = contents:GetLeft()
	if not origin then
		return 0, 0
	end
	local scale = contents:GetEffectiveScale()
	local left, right = origin, origin + width
	local function Include(region)
		if not region:IsShown() then
			return
		end
		local first, last = region:GetLeft(), region:GetRight()
		if first and last then
			local ratio = region:GetEffectiveScale() / scale
			left, right = math.min(left, first * ratio), math.max(right, last * ratio)
		end
		if region.GetRegions then
			for _, child in ipairs({ region:GetRegions() }) do
				Include(child)
			end
		end
		if region.GetChildren then
			for _, child in ipairs({ region:GetChildren() }) do
				Include(child)
			end
		end
	end
	for _, child in ipairs({ contents:GetChildren() }) do
		Include(child)
	end
	return origin - left, right - origin - width
end

-- Mouse-wheel input is delivered to the deepest mouse-enabled descendant, not bubbled to its scroll frame. Keep the
-- existing descendant handlers, but hook every pooled content frame so scrolling works over text, icons and buttons.
local trackerWheelModules = setmetatable({}, { __mode = "k" })
local function BindTrackerWheel(frame, handler, seen)
	if not frame then
		return
	end
	local fresh = not seen[frame]
	seen[frame] = true
	if frame ~= handler.owner then
		trackerWheelModules[frame] = handler.module
	end
	if fresh and frame ~= handler.owner and frame.EnableMouseWheel and frame.HookScript then
		frame:EnableMouseWheel(true)
		frame:HookScript("OnMouseWheel", handler.callback)
	end
	if frame.GetChildren then
		for _, child in ipairs({ frame:GetChildren() }) do
			BindTrackerWheel(child, handler, seen)
		end
	end
end

-- Resolve Blizzard's vertical anchors in block units, independent of scroll and slide offsets.
local function RegionEnd(block, region, ends)
	if region == block.HeaderText then
		return region:GetHeight()
	end
	if ends[region] then
		return ends[region]
	end
	local point, anchor, relativePoint, _, y = region:GetPoint(1)
	if not point or not point:find("TOP", 1, true) then
		return nil
	end
	---@type number?
	local anchorEnd = 0
	if anchor and anchor ~= block then
		anchorEnd = RegionEnd(block, anchor, ends)
		if not anchorEnd then
			return nil
		end
		if relativePoint and relativePoint:find("TOP", 1, true) then
			anchorEnd = anchorEnd - anchor:GetHeight()
		end
	end
	local bottom = anchorEnd - (y or 0) + region:GetHeight()
	ends[region] = bottom
	return bottom
end

-- Under screen pressure, keep the first objective and its title visible.
local function UsableHeight(module)
	local minimum = module:GetMinimumHeight()
	if minimum == 0 then
		return 0
	end
	local block = module.firstBlock
	local ends = {}
	local first = math.huge
	for _, line in pairs(block.usedLines or {}) do
		first = math.min(first, RegionEnd(block, line, ends) or math.huge)
	end
	return math.min(minimum, (module.headerHeight or 0) - (tonumber(module.fromHeaderOffsetY) or -10) + first)
end

local function WholeRowViewport(module, limit)
	local viewport = 0
	for _, entry in ipairs(module:BlockStarts()) do
		local block, start = entry.block, entry.start
		if start >= limit then
			break
		end
		local bottom = start + (block.height or block:GetHeight() or 0)
		if bottom <= limit then
			viewport = bottom
		else
			local ends = {}
			for _, line in pairs(block.usedLines or {}) do
				local rowEnd = RegionEnd(block, line, ends)
				if rowEnd and start + rowEnd <= limit then
					viewport = math.max(viewport, start + rowEnd)
				end
			end
			break
		end
	end
	return viewport
end

-- Size the viewport within the section's cap and hold the view on the quest at the top.
function Module:LayoutTrackerScroll()
	if not self.scrollFrame or InCombatLockdown() then
		return
	end
	local header = self.headerHeight or 0
	local body = math.max(0, (self.contentsHeight or 0) - header)
	local cap = self.trackerCap or body
	local viewport = math.min(body, math.max(0, cap - header))
	if viewport > 0 and viewport < body then
		viewport = WholeRowViewport(self, viewport)
	end
	local usable = UsableHeight(self)
	if header + viewport < usable then
		viewport = 0
	end
	self.scrollFrame:SetShown(viewport > 0)
	local range = viewport > 0 and math.max(0, body - viewport) or 0
	-- A scrolled section ends one line gap above the viewport's bottom edge, so the last line's descenders and shadow
	-- draw inside the clip. The gap is Blizzard's own `lineSpacing`, the room it leaves between lines.
	if range > 0 then
		range = range + (self.lineSpacing or 0)
	end
	self.trackerBody, self.trackerViewport, self.scrollRange = body, viewport, range
	self.trackerOverflow = range > 0

	local width = self:SetTrackerContentsWidth()
	local contents = self.ContentsFrame
	local seen = self.trackerWheelFrames or {}
	self.trackerWheelFrames = seen
	local handler = self.trackerWheelHandler
	if not handler then
		handler = {
			owner = contents,
			module = self,
			callback = function(frame, delta)
				if trackerWheelModules[frame] == self then
					self:OnTrackerWheel(delta)
				end
			end,
		}
		self.trackerWheelHandler = handler
	end
	BindTrackerWheel(contents, handler, seen)
	contents:SetHeight(body)
	self.scrollFrame:SetHeight(viewport)
	-- Only a section with something to scroll clips: the native tracker never clips a section that shows whole, and
	-- a clip edge at the contents' bottom cuts the last line's descenders.
	self.scrollFrame:SetClipsChildren(range > 0)
	local clipLeft, clipRight = HorizontalOverflow(contents, width)
	self.scrollFrame:SetPoint("TOPLEFT", self.Header, "BOTTOMLEFT", -clipLeft, 0)
	self.scrollFrame:SetPoint("TOPRIGHT", self.Header, "BOTTOMRIGHT", -SCROLL_GUTTER + clipRight, 0)
	self:PlaceTrackerContents()
	-- The bar belongs in the section's gutter, independent of the viewport's clipping expansion.
	self.scrollBar:SetPoint("TOPLEFT", self.Header, "BOTTOMRIGHT", -SCROLL_GUTTER + SCROLL_BAR_GAP, -SCROLL_HEADER_GAP)
	self.scrollBar:SetPoint("BOTTOMLEFT", self.Header, "BOTTOMRIGHT", -SCROLL_GUTTER + SCROLL_BAR_GAP, -viewport)

	-- The bar's thumb is its visible fraction of the whole scrolled extent, tail room included; the scroll percentage
	-- below positions it.
	self.scrollBar:SetVisibleExtentPercentage(viewport > 0 and viewport / (viewport + range) or 0)
	if range > 0 then
		self.scrollBar:Show()
		self.scrollBar:SetAlpha(self.scrollFrozen and 0.5 or 1)
	else
		self.scrollBar:Hide()
	end

	-- A collapsed or empty section keeps the view it had, so reopening it or giving the list back returns to the
	-- same quest. A section merely shorter than its cap has nothing left to scroll, so it starts at the top through
	-- the same setter as every other move, which also resets the scroll child and redraws the item buttons.
	local collapsed = type(self.IsCollapsed) == "function" and self:IsCollapsed()
	if range > 0 then
		local offset = math.min(self:ApplyScrollAnchor(self:BlockStarts()), range)
		self:SetScrollOffset(offset)
	elseif not collapsed and body > 0 and viewport > 0 then
		self.scrollAnchorID = nil
		self.scrollAnchorIndex = nil
		self:SetScrollOffset(0)
	end

	local modifiers = 0
	for _, value in pairs(self.heightModifiers or {}) do
		modifiers = modifiers + value
	end
	self:SetHeight(header + viewport + (self.bottomSpacing or 0) + modifiers)
end

-- The module's own UpdateHeight still runs, so Blizzard's height modifiers and bottom spacing stay in one place.
function Module:UpdateHeight()
	if type(self.baseUpdateHeight) == "function" then
		self.baseUpdateHeight(self)
	end
	if self.trackerScrollable then
		self:LayoutTrackerScroll()
	end
end

-- Prefer the measured height of the first complete block.
function Module:GetMinimumHeight()
	if not self.trackerScrollable or type(self.IsCollapsed) == "function" and self:IsCollapsed() then
		return 0
	end
	local block = self.firstBlock
	if not block then
		return 0
	end
	local header = self.headerHeight or 0
	local offset = tonumber(self.fromHeaderOffsetY) or -10
	return header + math.max(0, (block.height or block:GetHeight() or 0) - offset)
end

-- A scrollable section lays every block out, even the ones past the cap: they live in the scroll child, not in the
-- room the column gave the section. The viewport, not CanFitBlock, decides what the player sees.
function Module:CanFitBlock(block)
	if self.trackerScrollable then
		return true
	end
	if type(self.baseCanFitBlock) == "function" then
		return self.baseCanFitBlock(self, block)
	end
	return true
end

function Module:GetContentsHeight()
	if self.trackerScrollable and self.trackerViewport ~= nil then
		if type(self.IsDisplayable) == "function" and not self:IsDisplayable() then
			return 0
		end
		return (self.headerHeight or 0) + self.trackerViewport
	end
	if type(self.baseGetContentsHeight) == "function" then
		return self.baseGetContentsHeight(self)
	end
	return 0
end

function Module:IsTruncated()
	if self.trackerScrollable and self.trackerOverflow ~= nil and self.trackerOverflow then
		return true
	end
	if type(self.baseIsTruncated) == "function" then
		return self.baseIsTruncated(self)
	end
	return false
end

-- A section from Blizzard's template rebuilds its blocks only when its own data marked it dirty or the column's width
-- changed under it, as the client's own container does. A new cap only resizes its viewport: a scrollable section lays
-- every block out whatever its cap. So a host pass for another section's change, combat ending or a new cap leaves
-- every other section's blocks and header alone (#795). A section with no room keeps its blocks and stays dirty until
-- it has some, since Blizzard's Update with no room would free them. A frame without IsDirty cannot say what changed,
-- so it rebuilds on every pass.
---@param self ForeverTrackerModule
function Module:Update(availableHeight, dirtyUpdate)
	self.trackerCap = availableHeight
	if type(self.baseUpdate) ~= "function" then
		return
	end
	-- Blocks kept from an earlier pass are measured as they are, so their fonts settle before the build, and a change
	-- builds them again.
	SettleFonts(self)
	if not self.trackerScrollable then
		return self.baseUpdate(self, availableHeight, dirtyUpdate)
	end
	local width = self:SetTrackerContentsWidth()
	if type(self.IsDirty) == "function" then
		local stale = self:IsDirty() or self.trackerBuiltWidth ~= width
		if not stale or availableHeight <= 0 then
			self:UpdateHeight()
			return self:GetContentsHeight(), self:IsTruncated()
		end
		-- A section that cannot update now (combat) keeps its blocks, and its last build width with them. Text wraps at the
		-- width its block resolves to on screen, so a build while the column has no rect yet (the game's tracker not
		-- placed at login) measured unwrapped text: it records no width, and the first pass with a rect builds again.
		if self:CanUpdate() then
			self.trackerBuiltWidth = self.ContentsFrame:GetLeft() and width or nil
		end
	end
	-- Blizzard wraps and measures each line at the width its block resolves to, and a frame of height 0 resolves to
	-- none: the client reads 0 as no height. The contents start at 0 and keep the last body's height, 0 for a section
	-- that has shown nothing yet, so they take the cap while the blocks are built; LayoutTrackerScroll sets the body.
	if availableHeight > 0 then
		self.ContentsFrame:SetHeight(availableHeight)
	end
	return self.baseUpdate(self, availableHeight, dirtyUpdate)
end

function Module:BeginLayout()
	self:CaptureScrollAnchor()
	if type(self.baseBeginLayout) == "function" then
		self.baseBeginLayout(self)
	end
end

-- The space under each section that draws.
local GAP = 10

-- A section's own callback runs in that addon's SafeCall, so its failure lands in its journal; core's is the fallback.
local function RunSafe(safe, label, fn, ...)
	if safe then
		return safe(label, fn, ...)
	end
	if ns.SafeCall then
		return ns.SafeCall(label, fn, ...)
	end
	return pcall(fn, ...)
end

local function ReportRefusal(reason)
	ns.ReportRefusal(reason)
end

-- The addon a section belongs to is the folder core's Register bound to its SafeCall. A section attached with its own
-- function has no known owner, so it runs untimed rather than being billed to core.
---@param module ForeverTrackerModule
---@return string?
local function SectionOwner(module)
	local owner = ns.SafeCallOwner
	return type(owner) == "function" and owner(module.safeCall) or nil
end

-- A section's Update runs through the one accumulator, so the report can say how long each addon's own tracker work
-- took instead of leaving it on core's frame in the client profiler.
---@param module ForeverTrackerModule
---@param available number
local function TimedUpdate(module, available)
	local addon = SectionOwner(module)
	if addon ~= nil and type(ns.Timed) == "function" then
		return ns.Timed(addon, "tracker", module.Update, module, available)
	end
	return module.Update(module, available)
end

-- The cap a section gets from the column. A scrollable section never takes more than 200 units, except the one that
-- asks for the rest of the column, which is measured after the others have laid themselves out.
---@param module ForeverTrackerModule
---@param available number
---@return number
local function SectionCap(module, available)
	if not module.trackerScrollable then
		return available
	end
	local maximum = module.trackerMaxHeight
	if type(maximum) ~= "number" then
		maximum = SECTION_MAX_HEIGHT
	end
	local minimum = type(module.GetMinimumHeight) == "function" and module:GetMinimumHeight() or 0
	return math.min(available, math.max(minimum, maximum))
end

-- Lays every section out from the host's top, each in the room the ones above it left, less the gap under it, so the
-- column never runs past `available`. Returns whether any section drew. One section's layout error is recorded in its
-- own journal and leaves the sections below it to lay out, instead of breaking the whole column.
--
-- A section with `trackerMaxHeight == "remaining"` gets what the capped sections above and below it leave, so that
-- long section is the one that scrolls. It is laid out after the others so their real heights are known first.
local function LayoutPass(width, available)
	local restIndex
	for index, module in ipairs(modules) do
		if module.trackerScrollable and module.trackerMaxHeight == "remaining" then
			restIndex = restIndex or index
		end
	end
	local heights, total = {}, 0
	local minimums, headers = {}, {}
	local preferred, usable = 0, 0
	for index, module in ipairs(modules) do
		local minimum = type(module.GetMinimumHeight) == "function" and module:GetMinimumHeight() or 0
		minimums[index] = minimum
		headers[index] = minimum > 0 and (module.headerHeight or 0) or 0
		if minimum > 0 then
			preferred = preferred + minimum + GAP
			usable = usable + UsableHeight(module) + GAP
		end
	end
	if preferred > available then
		for index, module in ipairs(modules) do
			if minimums[index] > 0 then
				minimums[index] = usable <= available and UsableHeight(module) or headers[index]
			end
		end
	end
	local floorsMoved = false
	local function LayOut(index, cap)
		local module = modules[index]
		local laterMinimum = 0
		for later = index + 1, #modules do
			laterMinimum = laterMinimum + (minimums[later] or 0) + ((minimums[later] or 0) > 0 and GAP or 0)
		end
		local room = math.max(0, available - total - GAP)
		if laterMinimum > 0 then
			cap = math.min(cap, math.max(0, room - laterMinimum))
		end
		module:SetWidth(width)
		-- The native header template starts at 260 units; it does not stretch with its module. The viewport
		-- follows that header, so give both the same width before measuring any scroll contents.
		if module.Header then
			module.Header:SetWidth(width)
		end
		local previousMinimum = type(module.GetMinimumHeight) == "function" and module:GetMinimumHeight() or 0
		local previousUsable = module.trackerScrollable and UsableHeight(module) or 0
		local ok = RunSafe(module.safeCall, "tracker section update", TimedUpdate, module, cap)
		local minimum = 0
		if ok and type(module.GetMinimumHeight) == "function" then
			minimum = module:GetMinimumHeight()
		end
		if
			ok
			and module.trackerScrollable
			and (minimum ~= previousMinimum or UsableHeight(module) ~= previousUsable)
		then
			floorsMoved = true
		end
		if cap > 0 and minimum > cap then
			-- The cap is the room left after sections above this one. Never borrow from their accounting or make the
			-- column taller than the room it was given. A later layout reserves this measured floor before earlier caps.
			module.trackerCap = cap
			module:UpdateHeight()
		end
		local used = ok and module:GetContentsHeight() or 0
		if module.trackerScrollable and cap < (module.headerHeight or 0) then
			used = 0
		end
		-- A section that lays out no content is hidden whatever its template: a hand-built section keeps its pooled
		-- blocks and lines shown when it empties, and that stale content would paint over the section below it (#879).
		module:SetShown(used > 0)
		heights[index] = used
		if used > 0 then
			total = total + used + GAP
		end
	end
	for index, module in ipairs(modules) do
		if index ~= restIndex then
			LayOut(index, SectionCap(module, math.max(0, available - total - GAP)))
		end
	end
	if restIndex then
		LayOut(restIndex, math.max(0, available - total - GAP))
	end
	local hasSections = total > 0
	local height = 0
	for index, module in ipairs(modules) do
		module:ClearAllPoints()
		module:SetPoint("TOPLEFT", host, "TOPLEFT", 0, -height)
		local used = heights[index]
		if used > 0 then
			height = height + used + GAP
		end
	end
	host:SetHeight(math.max(1, height))
	return hasSections, floorsMoved
end

-- Every cap is measured from the floors the sections' last builds left. A section that rebuilds in a pass can move its
-- own floor, so the caps the sections above it got are stale, and the pass runs again in this frame, before anything
-- is drawn. A repeat rebuilds no section: each one the first pass built is clean at this width, and a cap alone only
-- resizes a viewport. It can build a dirty section the first pass gave no room, which can move one more floor, so a
-- third pass settles that; a column still unsettled after it lays out again in the next frame.
local MAX_PASSES = 3
local function LayoutModules(width, available)
	ns.TrackerOrder.Sort(modules)
	local hasSections, floorsMoved
	for _ = 1, MAX_PASSES do
		hasSections, floorsMoved = LayoutPass(width, available)
		if not floorsMoved then
			return hasSections
		end
	end
	host:MarkDirty()
	return hasSections
end
-- Questie's quest tracker, when it is the one on screen. Questie hides the game's tracker and draws its own list in
-- Questie_BaseFrame, built a few seconds after login at the game's tracker's place and sized to its lines (#866). No
-- client API names a replacement tracker, so the column knows this one by its frame's name; the column reads only
-- where it is, as it does the game's tracker.
---@return Frame?
local function QuestieList()
	local list = rawget(_G, "Questie_BaseFrame")
	if type(list) == "table" and list.IsShown and ns.Readable(list:IsShown()) then
		return list
	end
	return nil
end
-- Custom quest trackers that replace Blizzard's ObjectiveTrackerFrame on screen while keeping the native tracker alive
-- behind them:
--   - EllesmereUI (`EUI_CustomQuestTracker`, #332): keeps the game's tracker shown at alpha 0 and click-through, and
--     builds EUI_CustomQuestTracker only while its Custom Quest Tracker option is on.
--   - FlareUI (`FlareUI_ObjectiveTracker`): parks the game's tracker at scale 0.001 and alpha 0 without hiding it,
--     and draws its own list in FlareUI_ObjectiveTracker.
-- No client API names a replacement tracker, so the column knows each one by its frame's name, as it does Questie's.
-- Reads only: nothing here writes to or hooks another addon's frame.
--
-- Where that list is, in the host's units, remembered while the addon's own rules hide it: arenas, raids, an empty log
-- or a button-minimized tracker take the frame off screen while Blizzard's parked tracker behind it stays shown.
-- Falling back to a parked tracker would put the column under quests the player cannot see. When a frame is gone (or
-- for FlareUI, hidden while Blizzard's tracker is back at normal scale), the column reads the game's tracker again.
--
-- Mouseover mode is not covered: a tracker that keeps the frame shown at alpha 0 still answers IsShown() == true. Left
-- as it is here rather than guessed at with an alpha test, which would also catch a frame fading in.
--
-- Both addons render on their own timers, so a quest arriving, a filter changing and the list folding all resize or
-- hide the frame after QUEST_LOG_UPDATE has already returned: there is no client event for any of it. This column
-- never listens to another addon's frame, so it samples the rect itself, from a frame of its own, and lays out only
-- when the sample differs -- the same shape as reading a tracker nobody hands events for.
local SAMPLE_INTERVAL = 0.25
-- FlareUI parks ObjectiveTrackerFrame at scale 0.001 instead of hiding it; a native tracker above this scale is live.
local PARKED_TRACKER_SCALE = 0.05
---@class CustomTrackerSpec
---@field kind "ellesmere"|"flareui"
---@field global string
---@field yieldToVisibleBlizzard? boolean
---@type CustomTrackerSpec[]
local CUSTOM_TRACKERS = {
	{ kind = "ellesmere", global = "EUI_CustomQuestTracker" },
	{ kind = "flareui", global = "FlareUI_ObjectiveTracker", yieldToVisibleBlizzard = true },
}
---@type number?
local customSince
---@type number?
local customRectScale
---@type number?
local customRectHostScale
---@type ("ellesmere"|"flareui")?
local customKind
-- The last sample: left, top, right, bottom, scale, shown, kind and blizzardVisible, or nil before the first one.
---@type (number|boolean|string|nil)[]?
local customLast
---@type table?
local customRect
---@type Frame?
local customWatcher

---@return boolean
local function BlizzardTrackerVisible()
	if not ns.Readable(ObjectiveTrackerFrame:IsShown()) then
		return false
	end
	local scale = Coordinate(ObjectiveTrackerFrame:GetEffectiveScale())
	return scale ~= nil and scale >= PARKED_TRACKER_SCALE
end

-- What custom list is present, when one exists at all: another addon's frame, read by name. Prefers a shown list when
-- more than one exists, otherwise the first known frame in priority order.
---@return Frame? list, CustomTrackerSpec? spec
local function CustomFrame()
	local hidden, hiddenSpec
	for _, spec in ipairs(CUSTOM_TRACKERS) do
		local list = rawget(_G, spec.global)
		if type(list) == "table" and type(list.GetLeft) == "function" and type(list.IsShown) == "function" then
			if ns.Readable(list:IsShown()) then
				return list, spec
			end
			if not hidden then
				hidden, hiddenSpec = list, spec
			end
		end
	end
	return hidden, hiddenSpec
end

-- Its rect in the host's units, and the scale pair it was taken at. The rect is divided by the host's scale, so both
-- the list's scale and the host's are part of what it means: a change to either makes the cached numbers wrong, and it
-- is dropped rather than converted. A list hidden before then says nothing about the room, and the game's tracker is
-- read again, which is what the column did before custom trackers were a list source.
---@param list Frame
---@param spec CustomTrackerSpec
---@return number? left, number? top, number? right, number? bottom
local function CustomRect(list, spec)
	local scale = Coordinate(list:GetEffectiveScale())
	local hostScale = host:GetEffectiveScale()
	if customKind ~= spec.kind then
		customRect, customRectScale, customRectHostScale = nil, nil, nil
		customKind = spec.kind
	end
	if not ns.Readable(list:IsShown()) then
		if
			(spec.yieldToVisibleBlizzard and BlizzardTrackerVisible())
			or not customRect
			or scale ~= customRectScale
			or hostScale ~= customRectHostScale
		then
			customRect, customRectScale, customRectHostScale = nil, nil, nil
			return nil
		end
		return customRect[1], customRect[2], customRect[3], customRect[4]
	end
	local left, top = Coordinate(list:GetLeft()), Coordinate(list:GetTop())
	local right, bottom = Coordinate(list:GetRight()), Coordinate(list:GetBottom())
	if not (left and top and bottom and scale) then
		return nil
	end
	local toHost = scale / hostScale
	customRect = { left * toHost, top * toHost, right and right * toHost, bottom * toHost }
	customRectScale, customRectHostScale = scale, hostScale
	return customRect[1], customRect[2], customRect[3], customRect[4]
end

-- One sample: the reads the placement itself uses, compared with the last one, so a layout runs only when the list the
-- column follows has actually moved, resized, shown, hidden, been rescaled or yielded to Blizzard's tracker.
local function SampleCustom()
	local list, spec = CustomFrame()
	if not list or not spec then
		if customWatcher then
			customWatcher:SetScript("OnUpdate", nil)
			customWatcher = nil
		end
		customLast = nil
		return
	end
	local left, top = Coordinate(list:GetLeft()), Coordinate(list:GetTop())
	local right, bottom = Coordinate(list:GetRight()), Coordinate(list:GetBottom())
	local scale, shown = Coordinate(list:GetEffectiveScale()), ns.Readable(list:IsShown())
	local blizzVisible = spec.yieldToVisibleBlizzard and BlizzardTrackerVisible() or false
	local last = customLast
	if
		last
		and last[1] == left
		and last[2] == top
		and last[3] == right
		and last[4] == bottom
		and last[5] == scale
		and last[6] == shown
		and last[7] == spec.kind
		and last[8] == blizzVisible
	then
		return
	end
	customLast = { left, top, right, bottom, scale, shown, spec.kind, blizzVisible }
	host:MarkDirty()
end

local function WatchCustom()
	if customWatcher or not CustomFrame() then
		return
	end
	customSince = 0
	customWatcher = CreateFrame("Frame")
	customWatcher:SetScript("OnUpdate", function(_, elapsed)
		customSince = customSince + (elapsed or 0)
		if customSince < SAMPLE_INTERVAL then
			return
		end
		customSince = 0
		SampleCustom()
	end)
end

-- Samples run only while the column is actually following a list. A column the player dragged holds a free position
-- (settings.x and settings.y), and one that fell back to the left pin is not following the list's line either, so
-- nothing can move it: geometry reads four times a second for the rest of the session is pure cost, and the column has
-- a report of stutter in busy windows against it (#1019). FollowTracker restarts the sampler from the layout that puts
-- the column back under the list.
local function StopWatchCustom()
	if not customWatcher then
		return
	end
	customWatcher:SetScript("OnUpdate", nil)
	customWatcher = nil
	customSince, customLast = 0, nil
end

-- Active custom tracker list while it is placed. With no custom tracker active, every caller below falls straight
-- through to Questie or the game's tracker as it always did.
---@return Frame? list, number? left, number? top, number? right, number? bottom, ("ellesmere"|"flareui")? kind
local function CustomList()
	local list, spec = CustomFrame()
	if not list or not spec then
		customRect, customRectScale, customRectHostScale, customKind, customLast = nil, nil, nil, nil, nil
		StopWatchCustom()
		return nil
	end
	local left, top, right, bottom = CustomRect(list, spec)
	if not left then
		return nil
	end
	return list, left, top, right, bottom, spec.kind
end

-- What the quest tracker on screen shows, which decides its last visible line: "ellesmere", "flareui" or "questie" for
-- a list another addon draws in the game tracker's place, or for the game's tracker "hidden" with nothing to list,
-- "collapsed" to its header, or "list". Custom trackers are read before Questie (#332). Reads only.
---@return "ellesmere"|"flareui"|"questie"|"hidden"|"collapsed"|"list"
local function TrackerShows()
	-- The list itself, not just its frame: a custom tracker this session never saw placed cannot say where its last
	-- line is, so the game's tracker is still the one the column goes by.
	local _, _, _, _, _, custom = CustomList()
	if custom then
		return custom
	end
	if QuestieList() then
		return "questie"
	end
	if not ns.Readable(ObjectiveTrackerFrame:IsShown()) then
		return "hidden"
	end
	if ObjectiveTrackerFrame:IsCollapsed() then
		return "collapsed"
	end
	return "list"
end
-- Where the game's tracker's top left corner is, in its own units, as the column places itself by it: the frame's own
-- rect while the tracker shows. A hidden tracker (nothing tracked) is not laid out by its container any more, so its
-- rect drifts or goes away with whatever else the screen does; the column holds the corner the tracker had when it
-- last showed, which is where an empty tracker would sit, and reads the frame only for a tracker it never saw show.
-- Reads only.
local shownCorner
---@return number? left, number? top, number? scale, number? right
local function TrackerRect()
	local left, top = Coordinate(ObjectiveTrackerFrame:GetLeft()), Coordinate(ObjectiveTrackerFrame:GetTop())
	local right = Coordinate(ObjectiveTrackerFrame:GetRight())
	local scale = Coordinate(ObjectiveTrackerFrame:GetEffectiveScale())
	if ns.Readable(ObjectiveTrackerFrame:IsShown()) then
		if left and top and scale then
			shownCorner = { left, top, scale, right }
		end
	elseif shownCorner then
		return shownCorner[1], shownCorner[2], shownCorner[3], shownCorner[4]
	end
	return left, top, scale, right
end
-- Where the column goes under the game's quest tracker: its top left corner on the tracker's last visible line. That is
-- the bottom of the tracker's NineSlice, which Blizzard anchors under its last shown section; the bottom of its header
-- while the player has it collapsed, since its sections hide then but the NineSlice keeps their old anchor; or the
-- tracker's top while it is hidden with nothing to show. Returns that x and y in the host's own units, nil before the
-- client has placed the tracker. These are reads only; nothing here writes to the tracker or hooks it.
---@param shows "ellesmere"|"flareui"|"questie"|"hidden"|"collapsed"|"list"
---@return number? x, number? top, number? right
local function TrackerEdge(shows)
	if shows == "ellesmere" or shows == "flareui" then
		-- The custom frame's height is the filtered content's height, capped and then scrolled, so its bottom edge is
		-- where the list the player reads ends in either Grow Direction: a frame growing up keeps that edge still.
		local _, left, _, right, bottom = CustomList()
		if not (left and bottom) then
			return nil
		end
		return left, bottom, right
	end
	local hostScale = host:GetEffectiveScale()
	local list = shows == "questie" and QuestieList()
	if list then
		local listLeft, listBottom = Coordinate(list:GetLeft()), Coordinate(list:GetBottom())
		local listScale = Coordinate(list:GetEffectiveScale())
		if not (listLeft and listBottom and listScale) then
			return nil
		end
		local right = Coordinate(list:GetRight())
		return listLeft * listScale / hostScale,
			listBottom * listScale / hostScale,
			right and right * listScale / hostScale
	end
	local left, top, trackerScale, right = TrackerRect()
	local edge = shows == "list" and ObjectiveTrackerFrame.NineSlice
		or shows == "collapsed" and ObjectiveTrackerFrame.Header
		or nil
	local bottom, scale
	if edge then
		bottom, scale = Coordinate(edge:GetBottom()), Coordinate(edge:GetEffectiveScale())
	else
		bottom, scale = top, trackerScale
	end
	if not (left and bottom and trackerScale and scale) then
		return nil
	end
	return left * trackerScale / hostScale, bottom * scale / hostScale, right and right * trackerScale / hostScale
end
local AddPlacementMenu
-- Action bar obstacles, keyed by frame name. End caps are children of MainActionBar.EndCaps and can sit outside
-- the main bar's rectangle. Their visibility depends on the whole parent chain.
local ACTION_BARS = {
	MainActionBar = false,
	MultiBarBottomLeft = false,
	MultiBarBottomRight = false,
	MultiBar5 = false,
	MultiBar6 = false,
	MultiBar7 = false,
	MultiBarRight = false,
	MultiBarLeft = false,
	LeftEndCap = true,
	RightEndCap = true,
}
-- How far down and how far right the column may reach from `top` without covering an action bar, both in the host's own
-- units: `floor` is the top of the highest bar under the column's width, so the column stops above the bars the way
-- TrackerEdge stops it at the tracker's line, and `right` is the left edge of the nearest bar beside the column's
-- height, so a right-hand bar is never grown over. No bar in the way leaves `floor` at 0 and `right` at the screen's
-- width, which is the room the column had before it read them. Bars are read through their own scale, as the tracker
-- is, and nothing here anchors to one or hooks one: the column holds protected quest item buttons, so an anchor to a
-- bar would bring the bar into the column's protected chain.
---@param left number the column's left edge
---@param width number
---@param top number the column's top edge
---@param height number
---@return number floor, number right
local function BarRoom(left, width, top, height)
	local hostScale = host:GetEffectiveScale()
	local floor, right = 0, UIParent:GetWidth() / (hostScale / UIParent:GetEffectiveScale())
	-- A column the client has not placed yet has no rect to measure against, and takes no room from itself.
	if type(left) ~= "number" or type(width) ~= "number" or type(top) ~= "number" or type(height) ~= "number" then
		return floor, right
	end
	local low = top - height
	local mainBar = rawget(_G, "MainActionBar")
	local endCaps = mainBar and mainBar.EndCaps
	for name, isEndCap in pairs(ACTION_BARS) do
		local bar, visible
		if isEndCap then
			bar = endCaps and endCaps[name]
			visible = type(bar) == "table" and bar.IsVisible and bar:IsVisible()
		else
			bar = rawget(_G, name)
			visible = type(bar) == "table" and bar.IsShown and bar:IsShown()
		end
		if visible then
			local barLeft, barTop = bar:GetLeft(), bar:GetTop()
			local barWidth, barHeight = bar:GetWidth(), bar:GetHeight()
			if barLeft and barTop and barWidth and barHeight and barWidth > 0 and barHeight > 0 then
				local scale = bar:GetEffectiveScale() / hostScale
				local barLeftHost, barTopHost = barLeft * scale, barTop * scale
				local barRightHost, barBottomHost = barLeftHost + barWidth * scale, barTopHost - barHeight * scale
				-- A bar wider than it is tall lies across the screen and takes room from below; a taller one stands at a
				-- side and takes room from beside. Orientation is the whole test, so a bar the player parked anywhere,
				-- at the top, the bottom or either side, is judged by the shape it has rather than by where the default
				-- layout would have put it.
				if barWidth >= barHeight then
					if barTopHost < top and barRightHost > left and barLeftHost < left + width then
						floor = math.max(floor, barTopHost)
					end
				elseif barBottomHost < top and barTopHost > low and barRightHost > left then
					right = math.min(right, barLeftHost)
				end
			end
		end
	end
	return floor, right
end
-- The whole cluster includes the zone name bar. Compare its edges in the column's units.
local function MinimapTop(left, width, top)
	local cluster = rawget(_G, "MinimapCluster")
	if type(cluster) ~= "table" or type(cluster.IsShown) ~= "function" or not cluster:IsShown() then
		return top
	end
	local mapLeft, mapRight, bottom =
		Coordinate(cluster:GetLeft()), Coordinate(cluster:GetRight()), Coordinate(cluster:GetBottom())
	if mapLeft and mapRight and bottom then
		local scale = cluster:GetEffectiveScale() / host:GetEffectiveScale()
		if left < mapRight * scale and left + width > mapLeft * scale then
			return math.min(top, bottom * scale)
		end
	end
	return top
end

local function UnderX(x, width, right)
	return math.max(0, math.min(x, right - width))
end

---@param shows "ellesmere"|"flareui"|"questie"|"hidden"|"collapsed"|"list"
---@param width number
---@param height number
---@return number? x, number? top, number? floor
local function UnderPosition(shows, width, height)
	local edge, line = TrackerEdge(shows)
	if not (edge and line) then
		return nil
	end
	local floor, right = BarRoom(edge, width, line, height)
	local x = UnderX(edge, width, right)
	local top = MinimapTop(x, width, line)
	if top < line or x ~= edge then
		floor = BarRoom(x, width, top, height)
	end
	return x, top, floor
end

-- Whether the column now sits under the quest tracker rather than beside it.
local under = false
-- A fallback used less room than the tracker top normally offers.
local limitedPlacement = false
-- The vertical room the last layout pass gave the column's sections.
local lastAvailable
local function SetColumnPoint(point, relativePoint, x, y)
	local current, relative, anchor, offsetX, offsetY = host:GetPoint()
	if current ~= point or relative ~= UIParent or anchor ~= relativePoint or offsetX ~= x or offsetY ~= y then
		host:ClearAllPoints()
		host:SetPoint(point, UIParent, relativePoint, x, y)
	end
end

---@param tracker Frame
---@return number? left, number? top, number? right
local function TrackerCorner(tracker)
	local left, top, scale, right
	if tracker == ObjectiveTrackerFrame then
		left, top, scale, right = TrackerRect()
	else
		left, top, scale =
			Coordinate(tracker:GetLeft()), Coordinate(tracker:GetTop()), Coordinate(tracker:GetEffectiveScale())
		right = Coordinate(tracker:GetRight())
	end
	if not scale then
		return nil
	end
	scale = scale / host:GetEffectiveScale()
	return left and left * scale, top and top * scale, right and right * scale
end

-- The corner the column pins itself by when it sits beside the list: the visible list when another addon draws one,
-- otherwise the game's tracker.
---@return number? left, number? top, number? right
local function ForeignCorner()
	local _, left, top, right = CustomList()
	if left then
		return left, top, right
	end
	return TrackerCorner(QuestieList() or ObjectiveTrackerFrame)
end

local function PinLeft()
	local left, top = ForeignCorner()
	if left and top then
		local width = host:GetWidth() or 0
		SetColumnPoint("TOPRIGHT", "BOTTOMLEFT", left, MinimapTop(left - width, width, top))
		under = false
	end
end
local function SideRoom(x, width, top, height)
	if not x or x < 0 then
		return nil
	end
	local capped = MinimapTop(x, width, top)
	local floor, limit = BarRoom(x, width, capped, height)
	if x + width <= limit then
		return capped, floor
	end
end

-- Automatic placement prefers the left side and tries the right if the left is blocked.
-- Use the same rectangle to measure the layout and to place the column.
local function SidePosition(width, height, left, top, right)
	if not (left and top) then
		return nil
	end
	local capped, floor = SideRoom(left - width, width, top, height)
	if capped then
		return "TOPRIGHT", left, capped, floor
	end
	capped, floor = SideRoom(right, width, top, height)
	if capped then
		return "TOPLEFT", right, capped, floor
	end
end

-- Puts a column placed under the quest tracker on the tracker's last line when the whole column, as its last layout
-- measured it, fits between that line and the screen's bottom, and beside the tracker when it does not. A column
-- that cannot move sideways or has stayUnder on lays out its sections in the room below.
-- The column holds protected quest item buttons, so it is placed at coordinates rather than anchored to the tracker:
-- an anchor would bring the tracker's own frames into the column's protected chain, which the engine moves in combat.
-- Combat runs none of this, and PLAYER_REGEN_ENABLED's layout puts the column where the tracker's line has gone.
-- A locked column holds the place it has, as a dragged one does, until the player picks a place again, except that it
-- never runs off the screen.
local placeAgain = false
-- Whether this session has placed the column by the tracker's line at least once.
local followed = false
-- Whether the column's rect and Questie's list overlap, which a player dragging the list onto a column that holds its
-- place brings about. The column never covers the list it sits beside.
---@param list Frame?
---@return boolean
local function CoversList(list)
	if not list then
		return false
	end
	local scale = Coordinate(list:GetEffectiveScale())
	local listLeft, listRight = Coordinate(list:GetLeft()), Coordinate(list:GetRight())
	local listTop, listBottom = Coordinate(list:GetTop()), Coordinate(list:GetBottom())
	local left, right = Coordinate(host:GetLeft()), Coordinate(host:GetRight())
	local top, bottom = Coordinate(host:GetTop()), Coordinate(host:GetBottom())
	if not (scale and listLeft and listRight and listTop and listBottom and left and right and top and bottom) then
		return false
	end
	scale = scale / host:GetEffectiveScale()
	listLeft, listRight, listTop, listBottom = listLeft * scale, listRight * scale, listTop * scale, listBottom * scale
	return left < listRight and listLeft < right and bottom < listTop and listBottom < top
end
-- A locked column keeps its position until a growing list or the minimap takes that space.
--
-- One exception, for EllesmereUI's and FlareUI's lists: their custom trackers resize in place on their own timers, so
-- folding a quest or a zone moves the last line the column is under with nothing else on screen changing. A locked
-- column that refused to rise would hang below where the folded list ends, and the player would have to unlock and
-- re-place it. The game's tracker and Questie keep the one-way rule below -- never up -- so a list that shrinks under
-- them cannot drag the column around.
--
-- Only the rise is handled here. Unfolding pushes the line back down past the held top, and the column takes Under's
-- no-room fallback to the side instead of following it down; a locked column has no way back from the pin, which is a
-- separate fault in the generic fallback and not something this branch changes.
local function LockedUnderPosition(shows, width, height)
	local x = host:GetLeft() or 0
	local heldTop = host:GetTop() or 0
	if CoversList(CustomList() or QuestieList()) then
		local underX, underTop, underFloor = UnderPosition(shows, width, height)
		if underX and underTop and underFloor then
			return underX, underTop, underFloor
		end
	end
	local _, line = TrackerEdge(shows)
	local following = (shows == "ellesmere" or shows == "flareui") and line
	local top = MinimapTop(x, width, following or (line and math.min(heldTop, line)) or heldTop)
	local floor = BarRoom(x, width, top, height)
	return x, top, floor
end

local function AvailableHeight(top, floor)
	return math.max(24, top - (floor or 0))
end

-- With no section to show, the column hides until the next layout finds content.
local function FitSections(width, available)
	host:Show()
	lastAvailable = available
	host:SetShown(LayoutModules(width, available))
end

local function PinSide(width, height)
	local left, top, right = ForeignCorner()
	local anchor, x, sideTop, floor = SidePosition(width, height, left, top, right)
	if not (anchor and x and sideTop and floor) then
		return false
	end
	if height > sideTop - floor then
		limitedPlacement = true
		FitSections(width, AvailableHeight(sideTop, floor))
	end
	SetColumnPoint(anchor, "BOTTOMLEFT", x, sideTop)
	under = false
	return true
end

local function PlaceUnder(x, top, floor, resize)
	if resize then
		local available = AvailableHeight(top, floor)
		if available ~= lastAvailable then
			FitSections(host:GetWidth(), available)
		end
	end
	SetColumnPoint("TOPLEFT", "BOTTOMLEFT", x, top)
	under = true
	followed = true
end

---@param settings ForeverTrackerSettings
---@param allowLayout? boolean
local function FollowTracker(settings, allowLayout)
	-- A column the player dragged holds a free position and follows nothing, so the sampler stops until a layout puts
	-- it back under or beside a list. This is the only place it starts: every pass that follows a list comes through
	-- here, including the one PLAYER_REGEN_ENABLED and the settle burst run.
	if settings.x and settings.y then
		StopWatchCustom()
		return
	end
	if Drag.Dragging() or InCombatLockdown() then
		return
	end
	WatchCustom()
	if settings.placement == "left" then
		PinLeft()
		return
	end
	-- Lock holds the place the column has, except for Under's no-room fallback: a locked column under the tracker that no
	-- longer fits under the list's last line, or would run past the screen's bottom from where it is, moves to the side
	-- if possible, as an unlocked one would. With stayUnder on, it stays under the tracker and lays out in the room left.
	if limitedPlacement and allowLayout then
		host:MarkDirty()
		return
	end
	local shows = TrackerShows()
	local width = host:GetWidth() or 0
	local height = host:GetHeight() or 0
	if settings.locked and followed and not placeAgain then
		if not under then
			if PinSide(width, height) then
				return
			end
		elseif settings.stayUnder or limitedPlacement then
			local x, top, floor = LockedUnderPosition(shows, width, height)
			PlaceUnder(x, top, floor, allowLayout)
			return
		else
			local _, line = TrackerEdge(shows)
			local x = host:GetLeft() or 0
			local heldTop = host:GetTop() or 0
			-- EllesmereUI and FlareUI resize their lists in place on their own timers, so a fold and an unfold both
			-- move the last line the column is under. Here it follows that line both ways. The rise is what a locked
			-- column needs on a fold, or it hangs below where the folded list ends; the fall matters just as much,
			-- because taking the side fallback on the way down strands the column beside the list with no way home.
			-- The game's tracker and Questie keep the one-way rule: a list shrinking under them never drags the column
			-- up.
			local follows = shows == "ellesmere" or shows == "flareui"
			local top = MinimapTop(x, width, follows and (line or heldTop) or heldTop)
			local floor = BarRoom(x, width, top, height)
			local covered = CoversList(CustomList() or QuestieList())
			-- Following the line down lands the column where the taller list now is. It belongs under that line, not
			-- beside it, and it fits there, so this is not Under's no-room fallback.
			if covered and follows and height <= top - floor then
				SetColumnPoint("TOPLEFT", "BOTTOMLEFT", x, top)
				return
			end
			if height > (line or math.huge) - floor or height > top - floor or covered then
				if PinSide(width, height) then
					return
				end
			else
				if top ~= heldTop then
					SetColumnPoint("TOPLEFT", "BOTTOMLEFT", x, top)
				end
				return
			end
		end
	end
	local x, top, floor = UnderPosition(shows, width, height)
	-- A tracker the client has not placed yet says nothing about room: the column waits at the pin until it has a line,
	-- and once placed keeps its place.
	if not (x and top and floor) then
		if not followed then
			PinLeft()
		end
		return
	end
	placeAgain = false
	if not settings.stayUnder and height > top - floor then
		if PinSide(width, height) then
			return
		end
		limitedPlacement = true
		PlaceUnder(x, top, floor, true)
		return
	end
	PlaceUnder(x, top, floor, settings.stayUnder and allowLayout)
end
-- Layout measures the room from the tracker's top, capped by the minimap when they overlap, or from the tracker's last
-- line when stayUnder is on or neither side fits. FollowTracker places the measured column beneath or beside the list.
-- Both placements use screen coordinates so the column has no anchor to the tracker.
---@param settings ForeverTrackerSettings
---@return number width, number top, number? floor
local function Anchor(settings)
	limitedPlacement = false
	local scale = host:GetEffectiveScale() / UIParent:GetEffectiveScale()
	local screenWidth, screenHeight = UIParent:GetWidth() / scale, UIParent:GetHeight() / scale
	local width = math.min(WIDTH, screenWidth)
	host:SetWidth(width)
	-- Keep the column in place while our own header is being dragged. Blizzard's Edit Mode drag is followed above.
	if Drag.Dragging() then
		return width, host:GetTop() or screenHeight
	end
	if settings.x and settings.y then
		host:ClearAllPoints()
		local x = math.max(0, math.min(settings.x / scale, math.max(0, screenWidth - width)))
		local y = math.min(0, math.max(settings.y / scale, 24 - screenHeight))
		host:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x, y)
		under = false
		return width, screenHeight + y
	end
	if settings.placement == "under" then
		local height = host:GetHeight() or screenHeight
		local shows = TrackerShows()
		local left, top, right = ForeignCorner()
		local x, underTop, underFloor = UnderPosition(shows, width, height)
		local holding = settings.locked and followed and under and not placeAgain
		if underTop and (settings.stayUnder or not SidePosition(width, height, left, top, right)) then
			limitedPlacement = not settings.stayUnder
			if holding then
				local _, heldTop, heldFloor = LockedUnderPosition(shows, width, height)
				return width, heldTop, heldFloor
			end
			return width, underTop, underFloor
		end
		if top then
			x = holding and host:GetLeft() or x or left or 0
			local capped = MinimapTop(x, width, top)
			local floor = BarRoom(x, width, capped, height)
			return width, capped, floor
		end
	end
	PinLeft()
	local pinnedLeft = host:GetLeft() or 0
	local pinnedTop = MinimapTop(pinnedLeft, width, host:GetTop() or screenHeight)
	local pinnedFloor = BarRoom(pinnedLeft, width, pinnedTop, host:GetHeight() or screenHeight)
	return width, pinnedTop, pinnedFloor
end

local function Place(settings)
	host:Show()
	local width, top, floor = Anchor(settings)
	FitSections(width, AvailableHeight(top, floor))
	FollowTracker(settings)
end

local function Layout()
	queued = false
	-- A queued pass that found combat holds the whole column exactly as it was. The client marks every item button
	-- protected, and their ancestors up to the host are protected with them, so no layout may move or show anything.
	-- PLAYER_REGEN_ENABLED marks the host dirty again for the pass this one could not run.
	if InCombatLockdown() then
		return
	end
	local settings = Settings()
	ApplyBackdrop(settings)
	MatchScale()
	Place(settings)
end

-- The column's own methods, given to the frame when Start makes it.
---@class ForeverTrackerColumnMethods
local column = {}
function column.MarkDirty(_)
	-- Combat queues nothing: the column holds its last layout until PLAYER_REGEN_ENABLED runs the deferred pass.
	-- The protected quest item buttons, and every ancestor that moves with them, stay where the player last saw them.
	if ready and not queued and not InCombatLockdown() then
		queued = true
		C_Timer.After(0, Layout)
	end
end
-- The column has no collapse of its own; each section folds itself.
function column.IsCollapsed(_)
	return false
end
function column:ForceExpand()
	self:MarkDirty()
end

function api.GetSettings()
	return Settings()
end
---@return number
function api.GetScale()
	return Settings().scale or 1
end
-- Only the host scales, so a change applies at the next layout, in combat too.
---@param value number
function api.SetScale(value)
	if type(value) ~= "number" or value ~= value then
		return
	end
	local settings = Settings()
	local scale = math.max(MIN_SCALE, math.min(MAX_SCALE, value))
	if settings.scale == scale then
		return
	end
	settings.scale = scale
	host:MarkDirty()
end
-- The tracker background, from 0 (off) to 1 (opaque as the tooltip draws it). A change only recolours the texture, so
-- it applies at once in combat as well.
---@return number
function api.GetBackdropOpacity()
	return Settings().backdropOpacity
end
---@param value number
function api.SetBackdropOpacity(value)
	if type(value) ~= "number" or value ~= value then
		return
	end
	local settings = Settings()
	local opacity = Opacity(value)
	if settings.backdropOpacity == opacity then
		return
	end
	settings.backdropOpacity = opacity
	ApplyBackdrop(settings)
end
---@return boolean
function api.IsLocked()
	return IsLocked()
end
---@param value boolean
function api.SetLocked(value)
	Settings().locked = not not value
end
-- Addons' attach checkboxes, told when the column starts or stops following the tracker so they show its state.
---@type (fun(attached: boolean))[]
local attachmentCallbacks = {}
-- Called with the state before a change, and calls back only when it changed, so a callback that writes the same
-- value back through SetAttached ends there instead of recursing.
---@param before boolean
local function NotifyAttachment(before)
	local attached = Settings().attached
	if attached == before then
		return
	end
	for _, callback in ipairs(attachmentCallbacks) do
		RunSafe(nil, "OnAttachmentChanged", callback, attached)
	end
end
-- "under" (the default) or "left" of the game's quest tracker. A dragged column keeps its saved choice, which applies
-- again once the player picks a place.
---@return "under"|"left"
function api.GetPlacement()
	return Settings().placement
end
-- Picking a place releases a dragged position, so the column goes there. It only writes the setting, so it is safe in
-- combat; the move waits for the next layout, which combat defers.
---@param value "under"|"left"
function api.SetPlacement(value)
	if value ~= "under" and value ~= "left" then
		return
	end
	local settings = Settings()
	local before = settings.attached
	settings.placement = value
	settings.x, settings.y = nil, nil
	placeAgain = true
	host:MarkDirty()
	NotifyAttachment(before)
end
-- When true and placement is "under", the column stays under the quest tracker instead of falling back to the left pin
-- when space is short, and its sections lay out in the room left below the tracker's last line.
---@return boolean
function api.GetStayUnder()
	return Settings().stayUnder == true
end
---@param value boolean
function api.SetStayUnder(value)
	local settings = Settings()
	local enabled = not not value
	if settings.stayUnder == enabled then
		return
	end
	settings.stayUnder = enabled
	placeAgain = true
	host:MarkDirty()
end
-- Whether the column follows a place, rather than a position the player dragged it to.
---@return boolean
local function Placed()
	local settings = Settings()
	return not (settings.x and settings.y)
end
-- The "Attach to quest tracker" checkbox addons still ship: attached is the Under placement with no dragged position,
-- and turning it off picks Left.
function api.IsAttachedToQuestTracker()
	return Settings().attached
end
---@param value boolean
function api.SetAttached(value)
	api.SetPlacement(value and "under" or "left")
end
---@param callback fun(attached: boolean)
function api.OnAttachmentChanged(callback)
	if type(callback) == "function" then
		attachmentCallbacks[#attachmentCallbacks + 1] = callback
	end
end
-- A drag saves a free position, which releases the pin.
function api.SavePosition(x, y)
	if type(x) ~= "number" or type(y) ~= "number" then
		return
	end
	local settings = Settings()
	local before = settings.attached
	settings.x, settings.y = x, y
	host:MarkDirty()
	NotifyAttachment(before)
end

-- The Tracker position choice, the same in every section's menu. Neither radio is ticked while the column sits where it
-- was dragged; picking one moves it there.
---@param menu table
AddPlacementMenu = function(menu)
	local L = ns.L
	local position = menu:CreateButton(L["Tracker position"])
	for _, choice in ipairs({ { "under", L["Under the quest tracker"] }, { "left", L["Left of the quest tracker"] } }) do
		position:CreateRadio(choice[2], function()
			return Placed() and api.GetPlacement() == choice[1]
		end, function()
			api.SetPlacement(choice[1])
		end)
	end
	position:CreateDivider()
	position:CreateCheckbox(L["Always stay under the quest tracker"], api.GetStayUnder, function()
		api.SetStayUnder(not api.GetStayUnder())
	end)
end

-- Declarative menu slots keep every section and block shaped alike. The wrapper deliberately exposes only the small
-- contract, so a consumer cannot put an action after Tracker or accidentally omit the end action.
local function NewTrackerMenu(root, module, target)
	---@class ForeverTrackerMenuSlots
	---@field title? string
	---@field primary? ForeverMenuDescription
	---@field actions ForeverMenuDescription[]
	---@field open? ForeverMenuDescription
	---@field ending? ForeverMenuDescription
	local slots = { actions = {} }
	local menu = {}
	local function Entry(text, fn, opts)
		local entry = ns.NewMenuDescription("button", text)
		if type(fn) ~= "function" then
			return entry
		end
		entry.onClick = function()
			local ok, accepted, reason = RunSafe(module.safeCall, "tracker menu action", fn)
			if ok and accepted == false and not (opts and opts.reported) then
				ReportRefusal(reason or text)
			end
			return accepted, reason
		end
		if opts and opts.combat then
			entry:SetEnabled(not InCombatLockdown())
			entry.onClick = function()
				if InCombatLockdown() then
					local reason = ns.L["Unavailable in combat"]
					ReportRefusal(reason)
					return false, reason
				end
				local ok, accepted, reason = RunSafe(module.safeCall, "tracker menu action", fn)
				if ok and accepted == false and not (opts and opts.reported) then
					ReportRefusal(reason or text)
				end
				return accepted, reason
			end
			entry:SetTooltip(function(tooltip)
				tooltip:SetText(text, 1, 1, 1)
				if InCombatLockdown() then
					tooltip:AddLine(ns.L["Unavailable in combat"], nil, nil, nil, true)
				end
			end)
		end
		return entry
	end
	function menu.Title(_, text)
		slots.title = slots.title or text
	end
	function menu.Primary(_, text, fn)
		slots.primary = slots.primary or Entry(text, fn)
		return slots.primary
	end
	function menu.Action(_, text, fn, opts)
		local entry = Entry(text, fn, opts)
		slots.actions[#slots.actions + 1] = entry
		return entry
	end
	function menu:Submenu(text)
		return self:Action(text)
	end
	function menu.Open(_, text, fn, where)
		if type(fn) == "string" then
			local addon = fn
			slots.open = slots.open
				or Entry(text, function()
					return ns.Open(addon, where)
				end, { combat = true, reported = true })
			return slots.open
		end
		slots.open = slots.open or Entry(text, fn, { combat = true })
		return slots.open
	end
	function menu.End(_, text, fn)
		if type(fn) == "function" then
			slots.ending = slots.ending or Entry(text, fn)
		end
		return slots.ending
	end
	local finished = false
	local function Finish()
		if finished then
			return
		end
		finished = true
		local block = target.block
		root:CreateTitle(
			slots.title
				or (block and block.HeaderText and block.HeaderText:GetText())
				or (module.Header and module.Header.Text and module.Header.Text:GetText())
				or ns.L["Tracker"]
		)
		local function Append(entry)
			if entry then
				root.entries[#root.entries + 1] = entry
			end
		end
		Append(slots.primary)
		for _, entry in ipairs(slots.actions) do
			Append(entry)
		end
		Append(slots.open)
		Append(slots.ending)
		root:CreateDivider()
		-- Lock sits on the menu itself, not in the Tracker submenu, so a locked column is unlocked from any right-click.
		if api.IsLocked and api.SetLocked then
			root:CreateCheckbox(ns.L["Lock the tracker"], api.IsLocked, function()
				api.SetLocked(not api.IsLocked())
			end)
		end
		local tracker = root:CreateButton(ns.L["Tracker"] or "Tracker")
		AddPlacementMenu(tracker)
		local background = tracker:CreateButton(ns.L["Tracker background"])
		background:CreateRadio(rawget(_G, "OFF") or "Off", function()
			return api.GetBackdropOpacity() == 0
		end, function()
			api.SetBackdropOpacity(0)
		end)
		for _, percent in ipairs({ 25, 50, 75, 100 }) do
			local value = percent / 100
			background:CreateRadio(percent .. "%", function()
				return api.GetBackdropOpacity() == value
			end, function()
				api.SetBackdropOpacity(value)
			end)
		end
		local show = module.show
		if type(show) == "table" and type(show.get) == "function" and type(show.set) == "function" then
			local entry = tracker:CreateButton(ns.L["Hide this section"], function()
				if show.get() then
					show.set(false)
				end
			end)
			-- A section's show contract may say where its switch lives; the declarative menu keeps that hint, as the
			-- legacy menu already did, so the player is told where to turn the section back on.
			if type(show.where) == "string" then
				entry:SetTooltip(function(tooltip)
					tooltip:SetText(ns.L["Hide this section"], 1, 1, 1)
					tooltip:AddLine(show.where, nil, nil, nil, true)
				end)
			end
		end
	end
	return menu, Finish
end

-- A consumer can forward a block title click to its tracker menu contract here.
function api.HandleBlockHeaderClick(module, block, button)
	if type(module) ~= "table" or type(module.trackerMenu) ~= "function" then
		return false
	end
	local target = { kind = "block", id = block and block.id, block = block, module = module }
	if button == "LeftButton" and type(module.trackerClick) == "function" then
		local ok, accepted, reason =
			RunSafe(module.safeCall, "tracker block click", module.trackerClick, target, button)
		if ok and accepted == false then
			ReportRefusal(reason)
		end
		return true
	end
	if button == "RightButton" then
		ns.ContextMenu(module:GetContextMenuParent(), function(_, root)
			local builder, finish = NewTrackerMenu(root, module, target)
			RunSafe(module.safeCall, "tracker block menu", module.trackerMenu, target, builder)
			finish()
		end, block)
		return true
	end
	return false
end

-- Open the declarative section menu or show the column controls for a section without one.
---@param module ForeverTrackerModule
local function AddHeaderMenu(module)
	local header = module.Header
	if not header or module.headerMenu then
		return
	end
	module.headerMenu = true
	local L = ns.L
	local lock = L["Lock the tracker"]
	local background = L["Tracker background"]
	local hide = L["Hide this section"]
	header:EnableMouse(true)
	Drag.Attach(header)
	header:HookScript("OnMouseUp", function(_, button)
		local target = { kind = "section", module = module }
		if button ~= "RightButton" then
			-- Letting go of a drag is not a click.
			if Drag.Dragged() then
				return
			end
			if type(module.trackerClick) == "function" then
				local ok, accepted, reason =
					RunSafe(module.safeCall, "tracker section click", module.trackerClick, target, button)
				if ok and accepted == false then
					ReportRefusal(reason)
				end
			elseif type(module.OnHeaderClick) == "function" then
				RunSafe(module.safeCall, "tracker section header", module.OnHeaderClick, module, button)
			end
			return
		end
		ns.ContextMenu(module:GetContextMenuParent(), function(_, root)
			if module.trackerMenu then
				local builder, finish = NewTrackerMenu(root, module, target)
				RunSafe(module.safeCall, "tracker section menu", module.trackerMenu, target, builder)
				finish()
				return
			end
			if api.IsLocked and api.SetLocked then
				root:CreateCheckbox(lock, api.IsLocked, function()
					api.SetLocked(not api.IsLocked())
				end)
			end
			AddPlacementMenu(root)
			-- Every section's menu offers the same background choices, so no addon has to wire a settings row of its
			-- own. The values are the saved fractions the host draws, and picking one only recolours the texture.
			local backgroundMenu = root:CreateButton(background)
			backgroundMenu:CreateRadio(rawget(_G, "OFF") or "Off", function()
				return api.GetBackdropOpacity() == 0
			end, function()
				api.SetBackdropOpacity(0)
			end)
			for _, percent in ipairs({ 25, 50, 75, 100 }) do
				local value = percent / 100
				backgroundMenu:CreateRadio(percent .. "%", function()
					return api.GetBackdropOpacity() == value
				end, function()
					api.SetBackdropOpacity(value)
				end)
			end
			-- A section with its own show switch offers hiding itself here, and the entry's tooltip names where the
			-- switch lives. Only the addon's own setting is written, so this is safe in combat like the switches above.
			local show = module.show
			if
				type(show) == "table"
				and type(show.get) == "function"
				and type(show.set) == "function"
				and type(show.where) == "string"
			then
				local showSafe = show.safeCall or module.safeCall
				local entry = root:CreateButton(hide, function()
					local ok, visible = RunSafe(showSafe, "tracker section show", show.get)
					if ok and visible then
						RunSafe(showSafe, "tracker section show", show.set, false)
					end
				end)
				entry:SetTooltip(function(tooltip)
					tooltip:SetText(hide, 1, 1, 1)
					tooltip:AddLine(show.where, nil, nil, nil, true)
				end)
			end
		end, module)
	end)
end

-- The store exists from here on, before any section attaches, so the column takes its saved scale and place now. The
-- first layout pass only lays the sections out, and a reload never moves the column (#795).
local function Migrate()
	CopyLegacy()
	-- The host's own repair settles a bad scale, opacity or coordinate the way every other read does.
	local settings = Settings()
	if not InCombatLockdown() then
		host:SetScale(settings.scale)
		Anchor(settings)
	end
	host:MarkDirty()
end

-- Core.lua's Start (converted copies) or its one ADDON_LOADED handler (transitional unwrapped standalone) calls this
-- after the runtime store exists, so a first install completes the copy.
ns.MigrateTrackerSettings = Migrate

---@param module ForeverTrackerModule
---@param show? ForeverTrackerShowSetting the section's own show switch, when it has one
function api.Attach(module, show, contract)
	---@cast module ForeverTrackerModule
	if InCombatLockdown() then
		pendingAttachments[module] = { show = show, contract = contract }
		return
	end
	if show ~= nil then
		module.show = show
	end
	if type(contract) == "table" then
		module.trackerMenu = contract.menu
		module.trackerClick = contract.click
		module.trackerClickHint = contract.clickHint
	end
	if OfferLegacy(module) then
		Migrate()
	end
	if module.parentContainer == host then
		return
	end
	-- A module from Blizzard's own template has the header and contents model the scroll wrapper needs. A test double
	-- or an addon's hand-built frame keeps its own Update and GetContentsHeight.
	module.trackerScrollable = type(module.headerHeight) == "number" and module.ContentsFrame ~= nil
	module.baseUpdate = module.Update
	module.baseUpdateHeight = module.UpdateHeight
	module.baseGetContentsHeight = module.GetContentsHeight
	module.baseIsTruncated = module.IsTruncated
	module.baseCanFitBlock = module.CanFitBlock
	module.baseBeginLayout = module.BeginLayout
	Mixin(module, Module)
	modules[#modules + 1] = module
	module:SetContainer(host)
	AddHeaderMenu(module)
	host:MarkDirty()
end
-- Only the registered section's cap changes here. Geometry stays in the host's queued layout, including combat.
---@param module ForeverTrackerModule
---@param value? number nil restores the default 200-unit cap
---@return boolean accepted
function api.SetSectionMaxHeight(module, value)
	if not api.IsAttached(module) then
		return false
	end
	if value ~= nil and (Coordinate(value) == nil or value < 0) then
		return false
	end
	module.trackerMaxHeight = value
	host:MarkDirty()
	return true
end
function api.IsAttached(module)
	---@cast module ForeverTrackerModule?
	return module ~= nil and module.parentContainer == host
end
-- From the pinned Blizzard_ObjectiveTracker event registrations.
-- Each event can cause a Blizzard tracker module to mark its layout dirty.
-- Cooldown, quest blob, death count and proving grounds score updates only change existing controls.
local TRACKER_LAYOUT_EVENTS = {
	["ACHIEVEMENT_EARNED"] = true,
	["ACTIVE_DELVE_DATA_UPDATE"] = true,
	["BAG_UPDATE_DELAYED"] = true,
	["CHALLENGE_MODE_START"] = true,
	["CONTENT_TRACKING_UPDATE"] = true,
	["CRITERIA_COMPLETE"] = true,
	["CURRENCY_DISPLAY_UPDATE"] = true,
	["HOUSE_DECOR_ADDED_TO_CHEST"] = true,
	["INITIATIVE_TASKS_TRACKED_LIST_CHANGED"] = true,
	["INITIATIVE_TASKS_TRACKED_UPDATED"] = true,
	["NEIGHBORHOOD_INITIATIVE_UPDATED"] = true,
	["PERKS_ACTIVITIES_TRACKED_LIST_CHANGED"] = true,
	["PERKS_ACTIVITIES_TRACKED_UPDATED"] = true,
	["PERKS_ACTIVITY_COMPLETED"] = true,
	["QUEST_ACCEPTED"] = true,
	["QUEST_AUTOCOMPLETE"] = true,
	["QUEST_LOG_UPDATE"] = true,
	["QUEST_POI_UPDATE"] = true,
	["QUEST_REMOVED"] = true,
	["QUEST_TURNED_IN"] = true,
	["QUEST_WATCH_LIST_CHANGED"] = true,
	["SCENARIO_BONUS_VISIBILITY_UPDATE"] = true,
	["SCENARIO_COMPLETED"] = true,
	["SCENARIO_CRITERIA_SHOW_STATE_UPDATE"] = true,
	["SCENARIO_CRITERIA_UPDATE"] = true,
	["SCENARIO_SPELL_UPDATE"] = true,
	["SCENARIO_UPDATE"] = true,
	["SUPER_TRACKING_CHANGED"] = true,
	["SUPER_TRACKING_PATH_UPDATED"] = true,
	["TRACKABLE_INFO_UPDATE"] = true,
	["TRACKED_ACHIEVEMENT_LIST_CHANGED"] = true,
	["TRACKED_ACHIEVEMENT_UPDATE"] = true,
	["TRACKED_RECIPE_UPDATE"] = true,
	["TRACKING_TARGET_INFO_UPDATE"] = true,
	["TRANSMOG_COLLECTION_SOURCE_ADDED"] = true,
	["UNIT_AURA"] = true,
	["WORLD_STATE_TIMER_START"] = true,
	["WORLD_STATE_TIMER_STOP"] = true,
	["ZONE_CHANGED"] = true,
	["ZONE_CHANGED_NEW_AREA"] = true,
}
-- Combat ending attaches the sections combat held back. Combat starting freezes every section's scrollbar, so
-- each secure item button stays beside its quest.
local function Listen()
	-- A separate frame can settle even when the column is hidden. It has no script between events.
	local settle = CreateFrame("Frame")
	local watching, needsLayout, needsPlacement = false, false, false
	local elapsed, frames, quiet = 0, 0, 0
	local lastShows, lastLeft, lastLine, lastRight
	local function StopSettling()
		settle:SetScript("OnUpdate", nil)
		watching, needsLayout, needsPlacement = false, false, false
	end
	local function Sample(_, delta)
		if InCombatLockdown() then
			StopSettling()
			return
		end
		elapsed, frames = elapsed + delta, frames + 1
		local shows = TrackerShows()
		local left, line, right = TrackerEdge(shows)
		if shows ~= lastShows or left ~= lastLeft or line ~= lastLine or right ~= lastRight then
			lastShows, lastLeft, lastLine, lastRight = shows, left, line, right
			needsPlacement, quiet = true, 0
		else
			quiet = quiet + 1
		end

		-- A tracker replacement can shrink the shared fonts after the first layout: that needs a layout whatever the
		-- placement does, since a manually placed column never lays out for a placement alone.
		for _, module in ipairs(modules) do
			if SettleFonts(module) then
				needsLayout, needsPlacement = true, true
			end
		end
		if needsPlacement and (frames >= 2 or elapsed >= 1) and not ObjectiveTrackerFrame.isDragging then
			if not queued then
				if needsLayout then
					Layout()
				else
					FollowTracker(Settings(), true)
				end
			end
			needsLayout, needsPlacement = false, false
		end
		-- Questie may start rebuilding half a second after the event. Cap each burst at one second
		-- so ongoing layout changes cannot keep the frame script running indefinitely.
		if elapsed >= 1 or (quiet >= 3 and (shows ~= "questie" or elapsed >= 0.6)) then
			StopSettling()
		end
	end

	-- A Blizzard Edit Mode nudge moves the tracker without a layout event, so while Edit Mode is open one frame follows
	-- the edge when it changes. A drag holds the column where it is, and the frame follows once the drag ends. It stops
	-- when Edit Mode exits and in combat, so no OnUpdate outlives Edit Mode.
	local watch = CreateFrame("Frame")
	local dragWatching, dragHeld, watchShows, watchLeft, watchLine, watchRight
	local function WatchMove()
		if InCombatLockdown() then
			dragWatching = false
			watch:SetScript("OnUpdate", nil)
			return
		end
		local dragging = ObjectiveTrackerFrame.isDragging
		local shows = TrackerShows()
		local left, line, right = TrackerEdge(shows)
		if
			not dragging
			and (dragHeld or shows ~= watchShows or left ~= watchLeft or line ~= watchLine or right ~= watchRight)
		then
			if not queued then
				FollowTracker(Settings(), true)
			end
		end
		dragHeld, watchShows, watchLeft, watchLine, watchRight = dragging, shows, left, line, right
	end
	local function StartWatching()
		if dragWatching or InCombatLockdown() then
			return
		end
		dragWatching = true
		dragHeld, watchShows, watchLeft, watchLine, watchRight = false, nil, nil, nil, nil
		watch:SetScript("OnUpdate", WatchMove)
	end
	local function StopWatching()
		dragWatching = false
		watch:SetScript("OnUpdate", nil)
	end

	local function Recheck(layout)
		if not ready or InCombatLockdown() then
			return
		end
		needsLayout, needsPlacement = needsLayout or layout, true
		quiet = 0
		if not watching then
			watching, elapsed, frames = true, 0, 0
			settle:SetScript("OnUpdate", Sample)
		end
	end
	EventRegistry:RegisterCallback("EditMode.Enter", StartWatching, host)
	EventRegistry:RegisterCallback("EditMode.Exit", function()
		StopWatching()
		Recheck(true)
	end, host)

	-- Questie, EllesmereUI and FlareUI can build their lists asynchronously after login: Questie a few seconds in,
	-- EllesmereUI and FlareUI on PLAYER_LOGIN. Stop sampling once the list has geometry or the discovery window ends.
	-- Subsequent movement and visibility changes are handled by events and the custom-tracker sampler.
	local discovering, remaining = false, 0
	local function DiscoverQuestie()
		remaining = 8
		if discovering then
			return
		end
		discovering = true
		local function Discover()
			local list = CustomList() or QuestieList()
			if list and Coordinate(list:GetLeft()) and Coordinate(list:GetTop()) and Coordinate(list:GetBottom()) then
				discovering = false
				if not queued then
					Recheck(true)
				end
			elseif remaining > 0 then
				remaining = remaining - 1
				C_Timer.After(1, Discover)
			else
				discovering = false
			end
		end
		Discover()
	end

	host:RegisterEvent("PLAYER_REGEN_ENABLED")
	host:RegisterEvent("PLAYER_REGEN_DISABLED")
	host:RegisterEvent("DISPLAY_SIZE_CHANGED")
	host:RegisterEvent("UI_SCALE_CHANGED")
	host:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED")
	host:RegisterEvent("PLAYER_ENTERING_WORLD")
	host:RegisterEvent("GLOBAL_MOUSE_UP")
	for event in pairs(TRACKER_LAYOUT_EVENTS) do
		if event == "UNIT_AURA" then
			host:RegisterUnitEvent(event, "player")
		else
			host:RegisterEvent(event)
		end
	end
	host:RegisterEvent("ADDON_LOADED")
	host:SetScript("OnEvent", function(_, event, addon)
		if event == "ADDON_LOADED" then
			if (addon == "Questie" or addon == "EllesmereUIQuestTracker" or addon == "FlareUI") and ready then
				DiscoverQuestie()
			end
			return
		end
		if event == "PLAYER_ENTERING_WORLD" and ready then
			DiscoverQuestie()
		end
		if event == "PLAYER_REGEN_ENABLED" then
			for module, attachment in pairs(pendingAttachments) do
				pendingAttachments[module] = nil
				api.Attach(module, attachment.show, attachment.contract)
			end
		end
		if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
			local frozen = event == "PLAYER_REGEN_DISABLED"
			for _, module in ipairs(modules) do
				if module.SetScrollFrozen then
					module:SetScrollFrozen(frozen)
				end
			end
		end
		if event == "PLAYER_REGEN_ENABLED" then
			host:MarkDirty()
		elseif event == "PLAYER_REGEN_DISABLED" then
			StopSettling()
			StopWatching()
		else
			Recheck(event ~= "GLOBAL_MOUSE_UP" and not TRACKER_LAYOUT_EVENTS[event])
		end
	end)
	return DiscoverQuestie
end
-- A developer diagnostic for the tracker stack (/agf tracker). The combat overlap is otherwise invisible headlessly: it
-- prints both frames' anchors, heights and who each is anchored to.
---@return string
function api.Debug()
	-- Raw literals on purpose: this host is shared with the companion addons, whose ns.L has no AGF keys, and
	-- lint_copy only rejects literals passed straight to Print/SetText (this returns a string instead).
	local function point(frame)
		local p = { frame:GetPoint() }
		local relative = p[2] == host and "host" or tostring(p[2])
		return ("%s rel %s %s %.1f,%.1f"):format(
			tostring(p[1]),
			relative,
			tostring(p[3]),
			tonumber(p[4]) or 0,
			tonumber(p[5]) or 0
		)
	end
	local function geometry(frame)
		return ("%.1f,%.1f-%.1f,%.1f s%.2f"):format(
			frame:GetLeft() or -1,
			frame:GetTop() or -1,
			frame:GetRight() or -1,
			frame:GetBottom() or -1,
			frame:GetEffectiveScale()
		)
	end
	return ("list=%s combat=%s shown=%s under=%s hostH=%.1f host[%s] g[%s] uiS%.2f"):format(
		tostring(TrackerShows()),
		tostring(InCombatLockdown()),
		tostring(host:IsShown()),
		tostring(under),
		host:GetHeight() or -1,
		point(host),
		geometry(host),
		UIParent:GetEffectiveScale()
	)
end

ns.TrackerHost = api

ns.AtStart(function()
	host = CreateFrame("Frame", "ForeverTrackerCompanion", UIParent) --[[@as ForeverTrackerColumn]]
	for key, method in pairs(column) do
		host[key] = method
	end
	-- The column starts at its pin, so it never shows anywhere else before the store's anchor (#795).
	MatchScale()
	host:SetWidth(WIDTH)
	host:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", 0, 0)
	PinLeft()
	host:SetHeight(1)
	host:SetMovable(true)
	host:SetClampedToScreen(true)
	Drag = ns.TrackerLock.Drag(host, api)
	backdrop = host:CreateTexture(nil, "BACKGROUND")
	-- art-ok: the tooltip's own centre fill, a tiling texture stretched to the column by design
	backdrop:SetAtlas(BACKDROP_ATLAS)
	backdrop:SetPoint("TOPLEFT", host, "TOPLEFT", -BACKDROP_INSET, BACKDROP_INSET)
	backdrop:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", BACKDROP_INSET, -BACKDROP_INSET)
	backdrop:Hide()
	pools = CreateFramePoolCollection()
	local discoverQuestie = Listen()
	ns.AfterWorldEvents(function()
		ready = true
		host:MarkDirty()
		discoverQuestie()
	end)
	ForeverTrackerHost = api -- taint-ok: addon-owned companion tracker registry
end)



end
FT.embedded.SkillUpForever:Add("ForeverCore", Component, "UI/TrackerHost.lua")
