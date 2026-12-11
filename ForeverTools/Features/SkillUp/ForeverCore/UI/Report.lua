-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
---@class ForeverReportNamespace
---@field root? string
---@field L table<string, string>
---@field Art table
---@field CutText fun(text: string, limit: integer): string
---@field Readable fun(value: any): any the value, or nil when the client holds it secret (Core/SafeCall.lua)
---@field ReportTitle? string
---@field ReportLines? fun(): string[]
---@field SafeCallFor? fun(name: string): ForeverSafeCallContext
---@field LogFor? fun(name: string): ForeverDebugLogContext
---@field DebugCaptureNotice? fun(): string?
---@field PerformanceLines? fun(fresh?: boolean): string[]
local ns = select(2, ...)

-- `/report` shows one block of text, already selected, for the player to copy into a bug report. The text opens with
-- what every Forever addon reports (versions, build, locale, character, place), then the addon's own lines, the errors
-- its SafeCall caught, and the other addons loaded, cut to fit one message. One copy of this file loads, in
-- ForeverCore; ns.ReportFor(addonName, spec) binds it to one addon's icon, version, issue page and report lines.

local L, Art = ns.L, ns.Art
-- One Discord or forum message; a GitHub issue field takes it whole.
local LIMIT = 2000
-- The addon's own lines and the caught errors each stop here, leaving room for the header and the addon list. The log
-- section follows the errors; it adds the newest 50 lines only while they fit. The performance table has its own cap.
local LINES_LIMIT, ERRORS_LIMIT, LOG_SHOWN, PERFORMANCE_LIMIT = 1000, 600, 50, 1100
local WIDTH, HEIGHT = 460, 380
-- The issue composer: the width every offset is measured from, the base height that leaves room for two hint lines,
-- and the details field's visible height. A locale whose hint wraps past those two lines grows the window instead of
-- covering the buttons.
local ISSUE_WIDTH, ISSUE_HEIGHT, ISSUE_HINT_LINES, DETAILS_HEIGHT = 520, 500, 2, 96

---@class ForeverReportSpec
---@field title? string|fun(): string the report window's title
---@field lines? fun(): string[]|string[] the addon's own report lines
---@field safe? ForeverSafeCallContext
---@field log? ForeverDebugLogContext

---@class ForeverReportModule
---@field Text fun(lines: string[]): string the whole report around the addon's `lines`, at most 2000 characters
---@field Show fun(text: string) show `text` in the report window, selected for copying
---@field Percent fun(value?: number): string a map coordinate as the map shows it
---@field Encode fun(value: string): string percent-encode a URL component
---@field Repo fun(): string the owner/repo from X-Website, or an empty string
---@field Issue fun(kind: string, title: string, details: string, lines: string[]): string the new-issue URL
---@field Body fun(kind: string, title: string, details: string, lines: string[]): string the markdown issue body
---@field Compose fun(kind?: string) show the bug or feature request composer
---@field Command fun(command: string, argument?: string): boolean handle shared slash commands

-- PortraitFrameTemplate's own members this file uses (Mainline/SharedUIPanelTemplates.xml).
---@class ForeverReportWindow : Frame
---@field SetTitle fun(self: ForeverReportWindow, title: string)
---@field GetPortrait fun(self: ForeverReportWindow): Texture

-- A map coordinate (0-1) as the map shows it, to one decimal; "-" when there is none.
---@param value? number
---@return string
local function Percent(value)
	return value and ("%.1f"):format(value * 100) or "-"
end

-- Encode a value for a GitHub issue URL. The client is asked to open the link in a browser.
---@param value string
---@return string
local function Encode(value)
	return (value:gsub("([^%w%-_%.~])", function(character)
		return ("%%%02X"):format(character:byte())
	end))
end

---@param edit EditBox
local function Select(edit)
	edit:SetFocus()
	edit:HighlightText()
end

-- One addon's report: its own frames, its own window title, icon, version, issue page and report lines.
---@param name string
---@param spec? ForeverReportSpec
---@return ForeverReportModule
local function NewReport(name, spec)
	spec = spec or {}
	local Report = {}
	local ICON = ((name == "ForeverCore" and ns.root) or ("Interface\\AddOns\\" .. name)) .. "\\media\\Icon"
	local safe = spec.safe or ns.SafeCallFor(name)
	local log = spec.log or ns.LogFor(name)

	---@type ForeverReportWindow?
	local window
	---@type EditBox
	local editBox
	---@type string
	local shown = ""

	Report.Percent = Percent
	Report.Encode = Encode

	-- The title the addon gave, or the namespace field an older addon still sets.
	---@return string?
	local function Title()
		local title = spec.title
		if type(title) == "function" then
			title = title()
		end
		return title or ns.ReportTitle
	end

	-- The addon's own lines, from the spec's callback or the namespace field an older addon still sets.
	---@return string[]
	local function ExtraLines()
		local source = spec.lines or ns.ReportLines
		if type(source) == "function" then
			return source()
		end
		return type(source) == "table" and source or {}
	end

	-- The lines every Forever addon starts with.
	---@return string[]
	local function Header()
		local version = C_AddOns.GetAddOnMetadata(name, "Version") or "-"
		local gameVersion, build, _, interface = GetBuildInfo()
		local lines = {
			("%s %s | WoW %s (%s) %s | %s"):format(name, version, gameVersion, build, tostring(interface), GetLocale()),
		}
		local notice = ns.DebugCaptureNotice
		if type(notice) == "function" then
			local capture = notice()
			if type(capture) == "string" and capture ~= "" then
				lines[#lines + 1] = capture
			end
		end
		local _, class = UnitClass("player")
		local _, race = UnitRace("player")
		lines[#lines + 1] = ("Character: level %d %s %s, %s"):format(
			UnitLevel("player") or 0,
			race or "-",
			class or "-",
			UnitFactionGroup("player") or "-"
		)
		local map = C_Map.GetBestMapForUnit("player")
		local point = map and C_Map.GetPlayerMapPosition(map, "player")
		local x, y
		if point then
			x, y = point:GetXY()
		end
		local info = map and C_Map.GetMapInfo(map)
		lines[#lines + 1] = ("Place: map %s (%s) %s, %s"):format(
			tostring(map or "-"),
			info and info.name or "-",
			Percent(x),
			Percent(y)
		)
		return lines
	end

	-- BugGrabber exposes its error database when installed; keep just current-session messages and stack frames.
	---@class ReportExternalError
	---@field message string
	---@field count integer
	---@field stack string?
	---@field rawMessage? string
	-- Its `GetDB` API is also what BugSack displays. The built-in ScriptErrors frame has no readable history API.
	---@return ReportExternalError[]?
	local function BugGrabberErrors()
		local grabber = _G["BugGrabber"]
		if type(grabber) ~= "table" or type(grabber.GetDB) ~= "function" then
			return nil
		end
		local ok, lines = pcall(function()
			local database = grabber:GetDB()
			if type(database) ~= "table" then
				return {}
			end
			local session = type(grabber.GetSessionId) == "function" and grabber:GetSessionId() or nil
			---@type ReportExternalError[]
			local result = {}
			for index = #database, 1, -1 do
				local entry = database[index]
				if
					type(entry) == "table"
					and type(entry.message) == "string"
					and (session == nil or session == -1 or entry.session == session)
				then
					local message = ns.Readable(entry.message)
					local stack = ns.Readable(entry.stack)
					local firstLine = type(stack) == "string" and stack:match("[^\n]+") or nil
					result[#result + 1] = {
						message = ns.CutText(message or "?", 140),
						rawMessage = message,
						count = type(entry.counter) == "number" and entry.counter or 1,
						stack = firstLine and ns.CutText(firstLine, 100),
					}
					if #result == 2 then
						break
					end
				end
			end
			return result
		end)
		return ok and lines or nil
	end

	-- The errors the addon's SafeCall caught this session, newest first, and earlier sessions kept in the journal
	-- under their own heading. Earlier sessions come first, so a long current session cannot push them out of the
	-- message limit; recent runtime errors from BugGrabber are added when present.
	---@return string[]
	local function Errors()
		local caught = safe:CaughtErrors()
		local bugGrabber = BugGrabberErrors()
		local lines = {}
		if bugGrabber and bugGrabber[1] then
			local caughtMessages = {}
			for _, entry in ipairs(caught) do
				caughtMessages[entry.rawMessage or entry.message] = true
			end
			local added = false
			for _, entry in ipairs(bugGrabber) do
				if not caughtMessages[entry.rawMessage] then
					if not added then
						lines[#lines + 1] = "Recent Lua errors (BugGrabber):"
						added = true
					end
					lines[#lines + 1] = ("- x%d %s"):format(entry.count, entry.message)
					if entry.stack then
						lines[#lines + 1] = "    " .. entry.stack
					end
				end
			end
		end
		local current, earlier = {}, {}
		for _, entry in ipairs(caught) do
			if entry.fromSession == false then
				earlier[#earlier + 1] = entry
			else
				current[#current + 1] = entry
			end
		end
		if earlier[1] then
			lines[#lines + 1] = ("Earlier sessions (%d):"):format(#earlier)
			for index = #earlier, 1, -1 do
				local entry = earlier[index]
				lines[#lines + 1] = ("- %s x%d %s"):format(entry.kind or "error", entry.count, entry.message)
				for line in entry.stack:gmatch("[^\n]+") do
					lines[#lines + 1] = "    " .. line
				end
			end
		end
		if current[1] then
			lines[#lines + 1] = ("Errors (%d):"):format(#current)
			for index = #current, 1, -1 do
				local entry = current[index]
				lines[#lines + 1] = ("- [%s] x%d %s"):format(entry.label, entry.count, entry.message)
				for line in entry.stack:gmatch("[^\n]+") do
					lines[#lines + 1] = "    " .. line
				end
			end
		end
		if #lines == 0 then
			return {
				bugGrabber == nil and "Errors: none caught; BugGrabber is not loaded"
					or "Errors: none caught this session",
			}
		end
		return lines
	end

	-- The newest structured log lines, beneath the error journal, in time order. The block is built from the newest
	-- line backwards and whole lines are added only while they fit in `room`, so a long journal never crowds out the
	-- lines closest to the error.
	---@param room integer
	---@return string
	local function Logs(room)
		local ok, kept = pcall(log.LogLines, log, LOG_SHOWN)
		if not ok or type(kept) ~= "table" then
			return "Log: could not be read"
		end
		if not kept[1] then
			return "Log: none this session"
		end
		local chosen, total = {}, 0
		for index = #kept, 1, -1 do
			local line = tostring(kept[index])
			local count = #chosen + 1
			-- The heading, the lines and one newline after each, which is what the joined section counts.
			local size = #(("Log (last %d):"):format(count)) + total + #line + count
			if size > room then
				break
			end
			chosen[count] = line
			total = total + #line
		end
		if not chosen[1] then
			return "Log: no room in this report"
		end
		local ordered = {}
		for index = #chosen, 1, -1 do
			ordered[#ordered + 1] = chosen[index]
		end
		return ("Log (last %d):\n"):format(#ordered) .. table.concat(ordered, "\n")
	end

	-- The other loaded addons with their versions, as many as fit in `room` characters.
	---@param room integer
	---@return string
	local function Addons(room)
		local names = {}
		for index = 1, C_AddOns.GetNumAddOns() do
			local addon = C_AddOns.GetAddOnInfo(index)
			if addon and addon ~= name and C_AddOns.IsAddOnLoaded(index) then
				local version = C_AddOns.GetAddOnMetadata(addon, "Version")
				names[#names + 1] = version and version ~= "" and (addon .. " " .. version) or addon
			end
		end
		table.sort(names)
		local text = ("Other addons (%d): "):format(#names)
		if not names[1] then
			return text .. "none"
		end
		for index, addon in ipairs(names) do
			local more = index < #names and (" and %d more"):format(#names - index) or ""
			local piece = (index > 1 and ", " or "") .. addon
			if #text + #piece + #more > room and index > 1 then
				return text .. (" and %d more"):format(#names - index + 1)
			end
			text = text .. piece
		end
		return text
	end

	-- The whole report: the header, the addon's `lines` (at most LINES_LIMIT characters), the caught errors (at most
	-- ERRORS_LIMIT), the performance table read when the window opened, the newest log lines that fit, then the other
	-- addons in what room is left. Each section has its own cap, so long addon lines never push the errors out.
	---@param lines string[]
	---@return string
	function Report.Text(lines)
		local header = table.concat(Header(), "\n")
		local own = ns.CutText(table.concat(lines, "\n"), LINES_LIMIT)
		local errors = ns.CutText(table.concat(Errors(), "\n"), ERRORS_LIMIT)
		local performance = ""
		if type(ns.PerformanceLines) == "function" then
			local ok, read = pcall(ns.PerformanceLines)
			if ok and type(read) == "table" and read[1] then
				-- Whole rows only: a row cut short reads as a different number. The rows that do not fit are counted.
				local kept, size = {}, 0
				local more = L["%d more rows not shown."]
				for index, line in ipairs(read) do
					-- A row that is not the last leaves room for the count line: the phrase, its newline, and up to
					-- three digits where "%d" stands.
					local reserve = index < #read and #more + 2 or 0
					if size + #line + 1 + reserve > PERFORMANCE_LIMIT then
						kept[#kept + 1] = more:format(#read - index + 1)
						break
					end
					kept[#kept + 1] = line
					size = size + #line + 1
				end
				performance = table.concat(kept, "\n")
			end
		end
		-- Four separators between the five sections and one before the addon list.
		local room = math.max(LIMIT - (#header + #own + #errors + #performance + 5), 0)
		local logged = Logs(room)
		local text = table.concat({ header, own, errors, performance, logged }, "\n")
		text = text .. "\n" .. Addons(math.max(LIMIT - #text - 1, 0))
		return ns.CutText(text, LIMIT)
	end

	---@return ForeverReportWindow
	local function Window()
		if window then
			return window
		end
		local frameName = name .. "Report"
		local frame = CreateFrame("Frame", frameName, UIParent, "PortraitFrameTemplate") --[[@as ForeverReportWindow]]
		-- Escape closes it like any panel, with or without the edit box's focus (an addon-owned frame).
		table.insert(UISpecialFrames, frameName)
		frame:SetSize(WIDTH, HEIGHT)
		frame:SetPoint("CENTER")
		frame:SetFrameStrata("DIALOG")
		frame:SetToplevel(true)
		frame:SetClampedToScreen(true)
		frame:SetMovable(true)
		frame:EnableMouse(true)
		frame:RegisterForDrag("LeftButton")
		frame:SetScript("OnDragStart", function(self)
			self:StartMoving()
		end)
		frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
		frame:SetTitle(Title() or "")
		Art.Icon(frame:GetPortrait(), ICON, 62)

		local hint = frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		hint:SetPoint("TOPLEFT", 70, -32)
		hint:SetPoint("RIGHT", -16, 0)
		hint:SetJustifyH("LEFT")
		hint:SetText(
			L["The text is selected. Press Ctrl+C (Cmd+C on a Mac) to copy it, then paste it into your bug report."]
		)

		local inset = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
		inset:SetPoint("TOPLEFT", 10, -64)
		inset:SetPoint("BOTTOMRIGHT", -10, 10)

		local scroll = CreateFrame("ScrollFrame", nil, inset, "ScrollFrameTemplate")
		scroll:SetPoint("TOPLEFT", 8, -8)
		scroll:SetPoint("BOTTOMRIGHT", -28, 8)

		local edit = CreateFrame("EditBox", nil, scroll)
		edit:SetMultiLine(true)
		edit:SetAutoFocus(false)
		edit:SetFontObject("ChatFontNormal")
		edit:SetWidth(WIDTH - 66)
		edit:SetMaxLetters(0)
		-- Read-only: typing puts the report back, still selected, so a stray key never changes what is copied.
		edit:SetScript("OnTextChanged", function(self, userInput)
			if userInput then
				self:SetText(shown)
				Select(self)
			end
		end)
		edit:SetScript("OnEditFocusGained", function(self)
			self:HighlightText()
		end)
		edit:SetScript("OnEscapePressed", function()
			frame:Hide()
		end)
		scroll:SetScrollChild(edit)
		editBox, window = edit, frame
		return frame
	end

	-- The performance table is read when a report window opens, never while the player plays: the report command and
	-- the issue composer each take one fresh sample, and everything they build afterwards reuses it.
	local function SamplePerformance()
		if type(ns.PerformanceLines) == "function" then
			pcall(ns.PerformanceLines, true)
		end
	end

	-- Show `text` in the window, all of it selected for Ctrl+C.
	---@param text string
	function Report.Show(text)
		local frame = Window()
		shown = text
		editBox:SetText(text)
		frame:Show()
		Select(editBox)
	end

	-- Read the repo from addon metadata so this report file can move between Forever addons.
	---@return string
	function Report.Repo()
		local website = C_AddOns.GetAddOnMetadata(name, "X-Website") or ""
		return (website:gsub("^https://github.com/", ""):gsub("/+$", ""))
	end

	-- The issue body contains the player's words first, then the existing system report.
	---@param kind string
	---@param title string
	---@param details string
	---@param lines string[]
	---@return string
	function Report.Body(kind, title, details, lines)
		local _ = kind .. title -- The signature keeps the composed fields explicit at call sites.
		local detailText = ns.CutText(details, 1000)
		if detailText == "" then
			detailText = "-"
		end
		local system = ns.CutText(Report.Text(lines), 1200)
		return "### What happened, or what you would like\n\n"
			.. detailText
			.. "\n\n### System information\n\n"
			.. system
	end

	-- Build the ready-made new-issue URL, keeping player details ahead of system information.
	---@param kind string
	---@param title string
	---@param details string
	---@param lines string[]
	---@return string
	function Report.Issue(kind, title, details, lines)
		local repo = Report.Repo()
		if repo == "" then
			return ""
		end
		local label = kind == "feature" and "enhancement" or "bug"
		local safeTitle = ns.CutText(title, 300)
		local detailText = ns.CutText(details, 1000)
		local body = Report.Body(kind, safeTitle, detailText, lines)
		local url = ("https://github.com/%s/issues/new?template=report.md&title=%s&body=%s&labels=%s"):format(
			repo,
			Encode(safeTitle),
			Encode(body),
			label
		)
		if #url > 7000 then
			body = "### What happened, or what you would like\n\n" .. detailText
			if detailText == "" then
				body = "### What happened, or what you would like\n\n-"
			end
			body = body .. "\n\nSystem information: copy it from Copy report."
			url = ("https://github.com/%s/issues/new?template=report.md&title=%s&body=%s&labels=%s"):format(
				repo,
				Encode(safeTitle),
				Encode(body),
				label
			)
			if #url > 7000 then
				safeTitle = ns.CutText(safeTitle, 120)
				detailText = ns.CutText(detailText, 350)
				body = "### What happened, or what you would like\n\n"
					.. (detailText ~= "" and detailText or "-")
					.. "\n\nSystem information: copy it from Copy report."
				url = ("https://github.com/%s/issues/new?template=report.md&title=%s&body=%s&labels=%s"):format(
					repo,
					Encode(safeTitle),
					Encode(body),
					label
				)
			end
		end
		return url
	end

	-- Keep the composer usable if the addon's own report lines fail in the state being reported.
	---@return string[]
	local function IssueLines()
		local ok, lines = safe:SafeCall("report lines", ExtraLines)
		return ok and lines or { "Report lines failed: " .. tostring(lines) }
	end

	---@class ForeverIssueWindow : ForeverReportWindow
	---@field titleBox EditBox
	---@field detailsBox EditBox
	---@field outputBox EditBox
	---@field hint FontString
	---@field kind string
	---@field bugButton Button
	---@field featureButton Button
	---@field copyLinkButton Button
	---@field copyReportButton Button

	---@type ForeverIssueWindow?
	local issueWindow
	---@type EditBox
	local issueTitle, issueDetails, issueOutput
	---@type string
	local issueShown = ""
	---@type string
	local issueKind = "bug"

	---@param parent Frame
	---@param text string
	---@param point string
	---@param relative Frame|string
	---@param relativePoint string
	---@param x number
	---@param y number
	---@return FontString
	local function Label(parent, text, point, relative, relativePoint, x, y)
		local label = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		label:SetPoint(point, relative, relativePoint, x, y)
		label:SetJustifyH("LEFT")
		label:SetText(text)
		return label
	end

	---@param edit EditBox
	---@param text string
	local function SetSelected(edit, text)
		issueShown = text
		edit:SetText(text)
		Select(edit)
	end

	---@param kind string
	---@param lines string[]
	local function RefreshIssue(kind, lines)
		issueKind = kind
		if issueWindow then
			issueWindow.kind = kind
			issueWindow.bugButton:SetButtonState(kind == "feature" and "NORMAL" or "PUSHED", true)
			issueWindow.featureButton:SetButtonState(kind == "feature" and "PUSHED" or "NORMAL", true)
		end
		local title = issueTitle:GetText() or ""
		issueShown = Report.Issue(kind, title, issueDetails:GetText() or "", lines)
		issueOutput:SetText(issueShown)
	end

	---@param kind string
	local function SetIssueKind(kind)
		local prefix = kind == "feature" and L["Feature request: "] or L["Bug: "]
		local current = issueTitle:GetText() or ""
		local oldPrefix = issueKind == "feature" and L["Feature request: "] or L["Bug: "]
		local plain = current:sub(1, #oldPrefix) == oldPrefix and current:sub(#oldPrefix + 1) or current
		issueTitle:SetText(prefix .. plain)
		RefreshIssue(kind, IssueLines())
	end

	---@return ForeverIssueWindow
	local function IssueWindow()
		if issueWindow then
			return issueWindow
		end
		local frameName = name .. "Issue"
		local frame = CreateFrame("Frame", frameName, UIParent, "PortraitFrameTemplate") --[[@as ForeverIssueWindow]]
		table.insert(UISpecialFrames, frameName)
		frame:SetSize(ISSUE_WIDTH, ISSUE_HEIGHT)
		frame:SetPoint("CENTER")
		frame:SetFrameStrata("DIALOG")
		frame:SetToplevel(true)
		frame:SetClampedToScreen(true)
		frame:SetMovable(true)
		frame:EnableMouse(true)
		frame:RegisterForDrag("LeftButton")
		frame:SetScript("OnDragStart", function(self)
			self:StartMoving()
		end)
		frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
		frame:SetTitle(L["Report a bug or request a feature"])
		Art.Icon(frame:GetPortrait(), ICON, 62)

		local hint = frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
		hint:SetPoint("TOPLEFT", 70, -30)
		hint:SetWidth(ISSUE_WIDTH - 70 - 16)
		hint:SetJustifyH("LEFT")
		-- The hint wraps at the frame's width, so its line count depends on the locale. Everything below it is
		-- anchored to its measured bottom, and the window takes any height beyond the two base lines, so the
		-- buttons never cover the text and the report keeps its room.
		local function SetHint(text)
			hint:SetText(text)
			local extra = math.max(0, hint:GetStringHeight() - ISSUE_HINT_LINES * hint:GetLineHeight())
			frame:SetHeight(ISSUE_HEIGHT + extra)
		end
		SetHint(
			L["The link is selected. Press Ctrl+C (Cmd+C on a Mac), then paste into a browser; GitHub opens a filled-in issue."]
		)

		local bug = CreateFrame("Button", nil, frame, "SharedButtonSmallTemplate") --[[@as Button]]
		bug:SetSize(110, 24)
		-- The frame's 18-unit left margin is 52 units left of the hint, which starts beside the portrait.
		bug:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", -52, -8)
		bug:SetText(L["Bug"])
		local feature = CreateFrame("Button", nil, frame, "SharedButtonSmallTemplate") --[[@as Button]]
		feature:SetSize(150, 24)
		feature:SetPoint("LEFT", bug, "RIGHT", 8, 0)
		feature:SetText(L["Feature request"])
		local titleLabel = Label(frame, L["Title"], "TOPLEFT", bug, "BOTTOMLEFT", 0, -12)
		local title = CreateFrame("EditBox", nil, frame, "InputBoxTemplate") --[[@as EditBox]]
		title:SetAutoFocus(false)
		title:SetSize(478, 24)
		title:SetPoint("TOPLEFT", titleLabel, "BOTTOMLEFT", 2, -8)
		title:SetMaxLetters(300)
		title:SetText(L["Bug: "])
		local detailsLabel =
			Label(frame, L["What happened, or what you would like"], "TOPLEFT", title, "BOTTOMLEFT", -2, -12)
		-- The details field is a scrolling multiline edit box in an inset, as the client's own multiline boxes are:
		-- 1000 characters never fit the visible height, so the rest scrolls into view rather than being clipped.
		local detailsInset = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
		detailsInset:SetPoint("TOPLEFT", detailsLabel, "BOTTOMLEFT", 0, -8)
		detailsInset:SetPoint("RIGHT", frame, "RIGHT", -18, 0)
		detailsInset:SetHeight(DETAILS_HEIGHT)
		local detailsScroll = CreateFrame("ScrollFrame", nil, detailsInset, "ScrollFrameTemplate")
		detailsScroll:SetPoint("TOPLEFT", 8, -8)
		detailsScroll:SetPoint("BOTTOMRIGHT", -28, 8)
		local details = CreateFrame("EditBox", nil, detailsScroll) --[[@as EditBox]]
		details:SetMultiLine(true)
		details:SetAutoFocus(false)
		details:SetFontObject("ChatFontNormal")
		details:SetWidth(ISSUE_WIDTH - 72)
		details:SetMaxLetters(1000)
		-- The edit box takes its height from the text. Clicks below the text still focus it.
		detailsScroll:EnableMouse(true)
		detailsScroll:SetScript("OnMouseDown", function()
			details:SetFocus()
		end)
		-- Keep the caret in view as the text grows past the inset, as the client's own multiline edit boxes do.
		local caretTop, caretHeight = 0, 0
		local function ScrollCaretIntoView()
			local view = detailsScroll:GetHeight()
			local range = detailsScroll:GetVerticalScrollRange()
			if view <= 0 then
				return
			end
			local scroll = detailsScroll:GetVerticalScroll()
			if caretTop < scroll then
				detailsScroll:SetVerticalScroll(math.max(0, caretTop))
			elseif caretTop + caretHeight > scroll + view then
				detailsScroll:SetVerticalScroll(math.min(range, caretTop + caretHeight - view))
			end
		end
		details:SetScript("OnCursorChanged", function(_, _, y, _, height)
			caretTop, caretHeight = -y, height or 0
			ScrollCaretIntoView()
		end)
		detailsScroll:SetScrollChild(details)

		local copyLink = CreateFrame("Button", nil, frame, "SharedButtonSmallTemplate") --[[@as Button]]
		copyLink:SetSize(150, 24)
		copyLink:SetPoint("TOPLEFT", detailsInset, "BOTTOMLEFT", 0, -10)
		copyLink:SetText(L["Copy issue link"])
		local copyReport = CreateFrame("Button", nil, frame, "SharedButtonSmallTemplate") --[[@as Button]]
		copyReport:SetSize(140, 24)
		copyReport:SetPoint("LEFT", copyLink, "RIGHT", 8, 0)
		copyReport:SetText(L["Copy report"])
		local inset = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
		inset:SetPoint("TOPLEFT", copyLink, "BOTTOMLEFT", -8, -10)
		inset:SetPoint("BOTTOMRIGHT", -10, 10)
		local scroll = CreateFrame("ScrollFrame", nil, inset, "ScrollFrameTemplate")
		scroll:SetPoint("TOPLEFT", 8, -8)
		scroll:SetPoint("BOTTOMRIGHT", -28, 8)
		local output = CreateFrame("EditBox", nil, scroll)
		output:SetMultiLine(true)
		output:SetAutoFocus(false)
		output:SetFontObject("ChatFontNormal")
		output:SetWidth(ISSUE_WIDTH - 66)
		output:SetMaxLetters(0)
		output:SetScript("OnTextChanged", function(self, userInput)
			if userInput then
				self:SetText(issueShown)
				Select(self)
			end
		end)
		output:SetScript("OnEditFocusGained", function(self)
			self:HighlightText()
		end)
		output:SetScript("OnEscapePressed", function()
			frame:Hide()
		end)
		bug:SetScript("OnClick", function()
			SetIssueKind("bug")
		end)
		feature:SetScript("OnClick", function()
			SetIssueKind("feature")
		end)
		copyLink:SetScript("OnClick", function()
			SetHint(
				L["The link is selected. Press Ctrl+C (Cmd+C on a Mac), then paste into a browser; GitHub opens a filled-in issue."]
			)
			RefreshIssue(issueKind, IssueLines())
			Select(output)
		end)
		copyReport:SetScript("OnClick", function()
			SetHint(
				L["The text is selected. Press Ctrl+C (Cmd+C on a Mac) to copy it, then paste it into your bug report."]
			)
			SetSelected(output, Report.Body(issueKind, title:GetText() or "", details:GetText() or "", IssueLines()))
		end)
		title:SetScript("OnTextChanged", function()
			RefreshIssue(issueKind, IssueLines())
		end)
		details:SetScript("OnTextChanged", function()
			-- A wrapped line that appears on this keystroke changes the scroll range after the caret moved.
			ScrollCaretIntoView()
			RefreshIssue(issueKind, IssueLines())
		end)
		scroll:SetScrollChild(output)
		frame.titleBox, frame.detailsBox, frame.outputBox, frame.hint, frame.kind = title, details, output, hint, "bug"
		frame.bugButton, frame.featureButton = bug, feature
		frame.copyLinkButton, frame.copyReportButton = copyLink, copyReport
		issueTitle, issueDetails, issueOutput, issueWindow = title, details, output, frame
		return frame
	end

	-- Show the issue composer, retaining title and details when its frame is reused.
	---@param kind? string
	function Report.Compose(kind)
		local frame = IssueWindow()
		kind = kind or "bug"
		SamplePerformance()
		if kind ~= issueKind then
			SetIssueKind(kind)
		else
			RefreshIssue(kind, IssueLines())
		end
		frame:Show()
		Select(issueOutput)
	end

	-- Handle the shared report and issue commands before an addon's own slash commands.
	---@param command string
	---@param argument? string
	---@return boolean handled
	function Report.Command(command, argument)
		if command == "report" then
			local ok, lines = safe:SafeCall("report lines", ExtraLines)
			SamplePerformance()
			Report.Show(Report.Text(ok and lines or { "Report lines failed: " .. tostring(lines) }))
			return true
		end
		if command == "issue" or command == "bug" or command == "feature" then
			Report.Compose((command == "feature" or argument == "feature") and "feature" or "bug")
			return true
		end
		return false
	end

	return Report --[[@as ForeverReportModule]]
end

-- One context per addon name, so a second report for the same addon is the same window.
---@type table<string, ForeverReportModule>
local reporters = {}
---@param name string
---@param spec? ForeverReportSpec
---@return ForeverReportModule
function ns.ReportFor(name, spec)
	name = tostring(name or "?")
	local report = reporters[name]
	if not report then
		report = NewReport(name, spec)
		reporters[name] = report
	end
	return report
end

-- Core's own report context; an addon gets its own through ForeverCore.Register.
ns.Report = ns.ReportFor(select(1, ...) or "ForeverCore")



end
FT.embedded.SkillUpForever:Add("ForeverCore", Component, "UI/Report.lua")
