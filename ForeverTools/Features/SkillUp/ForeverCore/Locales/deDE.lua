-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
-- Machine translated (2026-10-22); corrections welcome: https://github.com/cjber/forever-core/issues/new?template=translation.yml
local _, ns = ...
if GetLocale() ~= "deDE" then
	return
end
local L = ns.L

L["%s (%s)"] = "%s (%s)"
L["%s and %s"] = "%s und %s"
L["%s, %s and %s"] = "%s, %s und %s"
L["%s, %s, %s and %d more"] = "%s, %s, %s und %d weitere"
L["+%d more"] = "+%d weitere"
L["%d contributions"] = "%d Beiträge" -- mt
L[", "] = ", "
L["%s (last %d):"] = "%s (letzte %d):"
L["%s: no lines yet."] = "%s: noch keine Zeilen."
L["All addons"] = "Alle Addons"
L["Bug"] = "Fehler"
L["Bug: "] = "Fehler: "
L["Close"] = "Schließen"
L["Copy issue link"] = "Issue-Link kopieren"
L["Copy report"] = "Bericht kopieren"
L["Debug log is already on and pinned for this character."] =
	"Das Debug-Protokoll ist bereits an und für diesen Charakter dauerhaft aktiviert."
L["Debug log is off and unpinned."] = "Das Debug-Protokoll ist aus und nicht mehr dauerhaft aktiviert."
L["Debug log is off for this session; it is still pinned."] =
	"Das Debug-Protokoll ist für diese Sitzung aus; es bleibt dauerhaft aktiviert."
L["Debug log is off."] = "Das Debug-Protokoll ist aus."
L["Debug log is on and pinned for this character."] =
	"Das Debug-Protokoll ist an und für diesen Charakter dauerhaft aktiviert."
L["Debug log is on for this session."] = "Das Debug-Protokoll ist für diese Sitzung an."
L["Feature request"] = "Funktionswunsch"
L["Feature request: "] = "Funktionswunsch: "
L["ForeverCore"] = "ForeverCore"
L["Forever addons"] = "Forever-Addons"
L["Hide this section"] = "Hide this section"
L["Inspired by"] = "Inspiriert von"
L["Lock the tracker"] = "Verfolgung sperren"
L["No addon has attached its log yet."] = "Noch kein Addon hat sein Protokoll angehängt."
L["No one is listed yet."] = "Noch ist niemand aufgeführt."
L["On"] = "An"
L["Players"] = "Spieler"
L["Report a bug or request a feature"] = "Einen Fehler melden oder eine Funktion wünschen"
L["Thanks"] = "Danke"
L["Thanks to %s"] = "Danke an %s"
L["The link is selected. Press Ctrl+C (Cmd+C on a Mac), then paste into a browser; GitHub opens a filled-in issue."] =
	"Der Link ist markiert. Drückt Strg+C (Cmd+C auf dem Mac) und fügt ihn dann in einen Browser ein; GitHub öffnet ein ausgefülltes Issue."
L["The players who helped each Forever addon."] = "Die Spieler, die jedem Forever-Addon geholfen haben."
L["The text is selected. Press Ctrl+C (Cmd+C on a Mac) to copy it, then paste it into your bug report."] =
	"Der Text ist markiert. Drückt Strg+C (Cmd+C auf dem Mac) zum Kopieren und fügt ihn dann in Euren Fehlerbericht ein."
L["Title"] = "Titel"
L["Tracker background"] = "Hintergrund der Verfolgung"
L["Tracker position"] = "Position der Verfolgung"
L["Under the quest tracker"] = "Unter der Questverfolgung"
L["Left of the quest tracker"] = "Links der Questverfolgung"
L["Always stay under the quest tracker"] = "Immer unter der Questverfolgung bleiben" -- mt
L["Attach to quest tracker"] = "An Questverfolgung anheften" -- mt
L["The shared Forever tracker sits under the quest tracker when this is on, and left of it when it is off. Every Forever addon shows this same setting."] =
	"Die gemeinsame Forever-Verfolgung steht unter der Questverfolgung, wenn dies an ist, und links davon, wenn es aus ist. Jedes Forever-Addon zeigt dieselbe Einstellung." -- mt
L["Tracker"] = "Verfolgung"
L["Click to %s"] = "Klicken, um %s"
L["Right-click for options"] = "Rechtsklick für Optionen"
L["Unavailable in combat"] = "Im Kampf nicht verfügbar"
L["Usage: /forever debug, /forever debug on, /forever debug off, /forever debug pin, /forever debug show"] =
	"Verwendung: /forever debug, /forever debug on, /forever debug off, /forever debug pin, /forever debug show"
L["What happened, or what you would like"] = "Was passiert ist oder was Ihr Euch wünscht"

L["1 ms"] = "1 ms"
L["5 ms"] = "5 ms"
L["10 ms"] = "10 ms"
L["50 ms"] = "50 ms"
L["100 ms"] = "100 ms"
L["Addon"] = "Addon"
L["Application"] = "Anwendung"
L["Last"] = "Letzte"
L["Memory KB"] = "Speicher KB"
L["Memory: not available on this client."] = "Speicher: auf diesem Client nicht verfügbar."
L["Peak"] = "Spitze"
L["Recent"] = "Aktuell"
L["Session"] = "Sitzung"
L["Performance (read when this window opened):"] = "Leistung (gelesen beim Öffnen dieses Fensters):"
L["Performance: not available on this client."] = "Leistung: auf diesem Client nicht verfügbar."
L["Performance: the client's add-on profiler is off."] = "Leistung: der Addon-Profiler des Clients ist aus."
L["%d more rows not shown."] = "%d weitere Zeilen nicht angezeigt."
L["Debug capture is on: /forever debug off stops it."] = "Debug-Aufzeichnung ist an: /forever debug off beendet sie."
L["Debug capture is on. Attach the files in the client's Logs folder to your report. Turn it off with /forever debug off."] =
	"Die Debug-Aufzeichnung ist an. Hängt die Dateien aus dem Logs-Ordner des Clients an Euren Bericht an. Schaltet sie mit /forever debug off aus."
L["Debug capture is on. The client's logs are in its Logs folder; turn it off with /forever debug off."] =
	"Die Debug-Aufzeichnung ist an. Die Protokolle des Clients liegen in seinem Logs-Ordner; schaltet sie mit /forever debug off aus."
L["Debug capture is off and the client's settings are back; the debug log is off and unpinned."] =
	"Die Debug-Aufzeichnung ist aus und die Einstellungen des Clients sind wiederhergestellt; das Debug-Protokoll ist aus und nicht mehr dauerhaft aktiviert."
L["Debug capture could not start because ForeverCore has not finished loading."] =
	"Die Debug-Aufzeichnung konnte nicht starten, weil ForeverCore noch nicht fertig geladen ist."
L["%s: the installed ForeverCore is another addon (%s). Remove it and install ForeverCore from CurseForge."] =
	"%s: Das installierte ForeverCore ist ein anderes Addon (%s). Entferne es und installiere ForeverCore von CurseForge." -- mt
L["%s needs ForeverCore. Install it from CurseForge, or choose Reinstall on ForeverCore in the CurseForge app."] =
	"%s braucht ForeverCore. Installiere es von CurseForge oder wähle in der CurseForge-App bei ForeverCore „Neu installieren“." -- mt
L["%s: ForeverCore is turned off. Enable it in the AddOns list to fix this."] =
	"%s: ForeverCore ist installiert, aber ausgeschaltet. Aktiviere es in der Addon-Liste, um das zu beheben." -- mt
L["Quests"] = "Quests"

L["ForeverCore startup report"] = "ForeverCore-Startbericht" -- mt
L["Core: %s; API %s"] = "Core: %s; API %s" -- mt
L["Runtime: %s copy %s"] = "Laufzeit: %s, Kopie %s" -- mt
L["Runtime error: %s"] = "Laufzeitfehler: %s" -- mt
L["Standalone runtime"] = "Eigenständige Laufzeit" -- mt
L["Core copies:"] = "Core-Kopien:" -- mt
L["Rejected"] = "Abgelehnt" -- mt
L["Sealed"] = "Vollständig" -- mt
L["Unsealed"] = "Unvollständig" -- mt
L["%s: build %s, %s"] = "%s: Build %s, %s" -- mt
L['No installed Forever addon named "%s".'] = 'Kein installiertes Forever-Addon namens "%s".' -- mt
L["No installed Forever addons found."] = "Keine installierten Forever-Addons gefunden." -- mt
L["Enable ForeverCore or a Forever addon in AddOns if /fcore is unavailable, then /reload and read Lua errors."] =
	"Wenn /fcore kein Befehl ist, öffnet AddOns, aktiviert ForeverCore oder ein Forever-Addon und lest den ersten Lua-Fehler nach /reload." -- mt
L["Installed Forever addons:"] = "Installierte Forever-Addons:" -- mt
L["Registered"] = "Registriert" -- mt
L["Loaded but not registered"] = "Geladen, aber nicht registriert" -- mt
L["Not loaded"] = "Nicht geladen" -- mt
L["Load: %s; enabled: %s; core pin: %s"] = "Geladen: %s; aktiviert: %s; Core-Version: %s" -- mt
L["Requires: %s; optional: %s"] = "Benötigt: %s; optional: %s" -- mt
L["Loadable: %s; reason: %s"] = "Ladbar: %s; Grund: %s" -- mt
L["First error: %s"] = "Erster Fehler: %s" -- mt
L["No error captured. Use /console scriptErrors 1, then /reload and read the first error naming %s."] =
	"Kein Fehler erfasst. Aktiviert Lua-Fehler mit /console scriptErrors 1, führt /reload aus und lest den ersten Fehler, der %s nennt." -- mt
L["Callback error: %s"] = "Callback-Fehler: %s" -- mt
L["Login error: %s"] = "Anmeldefehler: %s" -- mt
L["Warning: %s"] = "Warnung: %s" -- mt
L["Copy %s: %s"] = "Kopie %s: %s" -- mt

L["Drag to move the tabs."] = "Ziehen, um die Reiter zu verschieben."
L["Reset tab position"] = "Reiterposition zurücksetzen"

L["ForeverCore no longer has its own quest list. It never hides or moves the game's or Questie's quest tracker. Each addon's %s setting only places the Forever column."] =
	"ForeverCore hat keine eigene Questliste mehr. Es blendet die Questverfolgung des Spiels oder von Questie nie aus und verschiebt sie auch nicht. Die Einstellung „%s“ jedes Addons positioniert nur die Forever-Spalte."
L["Usage: /fcore report, /fcore debug, /fcore tracker"] = "Verwendung: /fcore report, /fcore debug, /fcore tracker"

L["Performance: work ForeverCore ran for each addon:"] =
	"Leistung: Arbeit, die ForeverCore für jedes Addon ausgeführt hat:"
L["%s: startup %s ms in %s calls; tracker %s ms total, %s ms peak in %s updates"] =
	"%s: Start %s ms in %s Aufrufen; Tracker %s ms gesamt, Spitze %s ms in %s Aktualisierungen"



end
FT.embedded.SkillUpForever:Add("ForeverCore", Component, "Locales/deDE.lua")
