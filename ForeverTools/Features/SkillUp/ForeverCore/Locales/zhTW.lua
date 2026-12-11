-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
-- Translated by moshoutegong; lines ending -- mt are machine translated. Corrections welcome: https://github.com/cjber/forever-core/issues/new?template=translation.yml
local _, ns = ...
if GetLocale() ~= "zhTW" then
	return
end
local L = ns.L

L["%s (%s)"] = "%s（%s）"
L["%s and %s"] = "%s 和 %s"
L["%s, %s and %s"] = "%s、%s 和 %s"
L["%s, %s, %s and %d more"] = "%s、%s、%s 以及另外 %d 位"
L["+%d more"] = "還有 %d 個"
L[", "] = "、"
L["%d contributions"] = "%d 項貢獻"
L["%s (last %d):"] = "%s（最近 %d 筆）："
L["%s: no lines yet."] = "%s：目前沒有記錄。"
L["All addons"] = "所有附加元件"
L["Bug"] = "錯誤回報"
L["Bug: "] = "錯誤回報："
L["Close"] = "關閉"
L["Copy issue link"] = "複製回報連結"
L["Copy report"] = "複製報告"
L["Debug log is already on and pinned for this character."] = "此角色的偵錯記錄已經開啟並釘選。"
L["Debug log is off and unpinned."] = "偵錯記錄已關閉並取消釘選。"
L["Debug log is off for this session; it is still pinned."] =
	"本次工作階段已關閉偵錯記錄，但仍保持釘選。"
L["Debug log is off."] = "偵錯記錄已關閉。"
L["Debug log is on and pinned for this character."] = "此角色的偵錯記錄已開啟並釘選。"
L["Debug log is on for this session."] = "本次工作階段已開啟偵錯記錄。"
L["Feature request"] = "功能建議"
L["Feature request: "] = "功能建議："
L["ForeverCore"] = "ForeverCore"
L["Forever addons"] = "Forever 附加元件"
L["Hide this section"] = "隱藏此區塊"
L["Inspired by"] = "靈感來自"
L["Lock the tracker"] = "鎖定追蹤器"
L["No addon has attached its log yet."] = "還沒有附加元件附加記錄。"
L["No one is listed yet."] = "還沒有列出任何人。"
L["On"] = "開啟"
L["Players"] = "玩家"
L["Report a bug or request a feature"] = "回報錯誤或提出功能建議"
L["Thanks"] = "感謝"
L["Thanks to %s"] = "感謝 %s"
L["The link is selected. Press Ctrl+C (Cmd+C on a Mac), then paste into a browser; GitHub opens a filled-in issue."] =
	"連結已選取。按 Ctrl+C（Mac 上為 Cmd+C）複製，然後貼到瀏覽器中；GitHub 會開啟一個已填寫的問題。"
L["The players who helped each Forever addon."] = "幫助過每個 Forever 附加元件的玩家。"
L["The text is selected. Press Ctrl+C (Cmd+C on a Mac) to copy it, then paste it into your bug report."] =
	"文字已選取。按 Ctrl+C（Mac 上為 Cmd+C）複製，然後貼到你的錯誤回報中。"
L["Title"] = "標題"
L["Tracker background"] = "追蹤器背景"
L["Tracker position"] = "追蹤器位置"
L["Under the quest tracker"] = "任務追蹤器下方"
L["Left of the quest tracker"] = "任務追蹤器左側"
L["Always stay under the quest tracker"] = "始終保持在任務追蹤器下方" -- mt
L["Attach to quest tracker"] = "附著到任務追蹤器" -- mt
L["The shared Forever tracker sits under the quest tracker when this is on, and left of it when it is off. Every Forever addon shows this same setting."] =
	"開啟時，共用的 Forever 追蹤器位於任務追蹤器下方；關閉時位於其左側。所有 Forever 附加元件都顯示同一設定。" -- mt
L["Tracker"] = "追蹤器"
L["Click to %s"] = "點擊 %s"
L["Right-click for options"] = "右鍵查看選項"
L["Unavailable in combat"] = "戰鬥中無法使用"
L["Usage: /forever debug, /forever debug on, /forever debug off, /forever debug pin, /forever debug show"] =
	"用法：/forever debug、/forever debug on、/forever debug off、/forever debug pin、/forever debug show"
L["What happened, or what you would like"] = "請描述遇到的問題或希望新增的功能"

L["1 ms"] = "1 毫秒"
L["5 ms"] = "5 毫秒"
L["10 ms"] = "10 毫秒"
L["50 ms"] = "50 毫秒"
L["100 ms"] = "100 毫秒"
L["Addon"] = "附加元件"
L["Application"] = "用戶端"
L["Last"] = "最近一次"
L["Memory KB"] = "記憶體（KB）"
L["Memory: not available on this client."] = "目前的用戶端無法讀取記憶體用量。"
L["Peak"] = "峰值"
L["Recent"] = "近期"
L["Session"] = "工作階段"
L["Performance (read when this window opened):"] = "效能（開啟此視窗時讀取）："
L["Performance: not available on this client."] = "目前的用戶端無法讀取效能資料。"
L["Performance: the client's add-on profiler is off."] = "效能：用戶端的附加元件效能分析器已關閉。"
L["%d more rows not shown."] = "另有 %d 行未顯示。"
L["Debug capture is on: /forever debug off stops it."] = "除錯記錄已開啟：/forever debug off 可將其關閉。"
L["Debug capture is on. Attach the files in the client's Logs folder to your report. Turn it off with /forever debug off."] =
	"除錯擷取已開啟。請將用戶端 Logs 資料夾中的檔案附在報告中。使用 /forever debug off 關閉。"
L["Debug capture is on. The client's logs are in its Logs folder; turn it off with /forever debug off."] =
	"除錯擷取已開啟。用戶端記錄位於其 Logs 資料夾中；使用 /forever debug off 關閉。"
L["Debug capture is off and the client's settings are back; the debug log is off and unpinned."] =
	"除錯擷取已關閉，用戶端設定已還原；除錯記錄已關閉並取消固定。"
L["Debug capture could not start because ForeverCore has not finished loading."] =
	"無法啟動除錯擷取，因為 ForeverCore 尚未完成載入。"
L["%s: the installed ForeverCore is another addon (%s). Remove it and install ForeverCore from CurseForge."] =
	"%s：已安裝的 ForeverCore 是另一個附加元件（%s）。請移除它，並從 CurseForge 安裝 ForeverCore。"
L["%s needs ForeverCore. Install it from CurseForge, or choose Reinstall on ForeverCore in the CurseForge app."] =
	"%s 需要 ForeverCore。請從 CurseForge 安裝它，或在 CurseForge 應用程式中選擇 ForeverCore 的「重新安裝」。"
L["%s: ForeverCore is turned off. Enable it in the AddOns list to fix this."] =
	"%s：ForeverCore 已關閉。請在附加元件清單中啟用它。"
L["Quests"] = "任務"

L["ForeverCore startup report"] = "ForeverCore 啟動報告"
L["Core: %s; API %s"] = "核心版本：%s，API：%s"
L["Runtime: %s copy %s"] = "執行階段：%s（副本 %s）"
L["Runtime error: %s"] = "執行階段錯誤：%s"
L["Standalone runtime"] = "獨立執行階段"
L["Core copies:"] = "核心副本清單："
L["Rejected"] = "已拒絕"
L["Sealed"] = "已完整載入"
L["Unsealed"] = "載入不完整"
L["%s: build %s, %s"] = "%s：組建 %s，%s"
L['No installed Forever addon named "%s".'] = "沒有名為「%s」的已安裝 Forever 附加元件。"
L["No installed Forever addons found."] = "找不到已安裝的 Forever 附加元件。"
L["Enable ForeverCore or a Forever addon in AddOns if /fcore is unavailable, then /reload and read Lua errors."] =
	"若 /fcore 不是指令，請開啟 AddOns，啟用 ForeverCore 或任一 Forever 附加元件，然後在 /reload 後查看第一個 Lua 錯誤。"
L["Installed Forever addons:"] = "已安裝的 Forever 附加元件："
L["Registered"] = "已註冊"
L["Loaded but not registered"] = "已載入但未註冊"
L["Not loaded"] = "未載入"
L["Load: %s; enabled: %s; core pin: %s"] = "已載入：%s；已啟用：%s；Core 版本：%s"
L["Requires: %s; optional: %s"] = "必要：%s；選用：%s"
L["Loadable: %s; reason: %s"] = "可載入：%s；原因：%s"
L["First error: %s"] = "第一個錯誤：%s"
L["No error captured. Use /console scriptErrors 1, then /reload and read the first error naming %s."] =
	"未記錄錯誤。請用 /console scriptErrors 1 啟用 Lua 錯誤，再執行 /reload，查看第一個提及 %s 的錯誤。"
L["Callback error: %s"] = "回呼錯誤：%s"
L["Login error: %s"] = "登入錯誤：%s"
L["Warning: %s"] = "警告：%s" -- mt
L["Copy %s: %s"] = "副本 %s：%s"

L["Drag to move the tabs."] = "拖曳以移動分頁。" -- mt
L["Reset tab position"] = "重設分頁位置" -- mt

L["ForeverCore no longer has its own quest list. It never hides or moves the game's or Questie's quest tracker. Each addon's %s setting only places the Forever column."] =
	"ForeverCore 已不再提供自己的任務列表。它從不隱藏或移動遊戲內建或 Questie 的任務追蹤器。各插件的「%s」設定只會調整 Forever 欄的位置。"
L["Usage: /fcore report, /fcore debug, /fcore tracker"] = "用法：/fcore report, /fcore debug, /fcore tracker"

L["Performance: work ForeverCore ran for each addon:"] = "效能：ForeverCore 為每個插件執行的工作："
L["%s: startup %s ms in %s calls; tracker %s ms total, %s ms peak in %s updates"] =
	"%s：啟動 %s 毫秒，共 %s 次呼叫；追蹤器總計 %s 毫秒，峰值 %s 毫秒，共 %s 次更新"



end
FT.embedded.SkillUpForever:Add("ForeverCore", Component, "Locales/zhTW.lua")
