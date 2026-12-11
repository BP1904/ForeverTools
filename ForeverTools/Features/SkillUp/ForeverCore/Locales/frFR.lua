-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
-- Machine translated (2026-10-22); corrections welcome: https://github.com/cjber/forever-core/issues/new?template=translation.yml
local _, ns = ...
if GetLocale() ~= "frFR" then
	return
end
local L = ns.L

L["%s (%s)"] = "%s (%s)"
L["%s and %s"] = "%s et %s"
L["%s, %s and %s"] = "%s, %s et %s"
L["%s, %s, %s and %d more"] = "%s, %s, %s et %d de plus"
L["+%d more"] = "+%d de plus"
L["%d contributions"] = "%d contributions" -- mt
L[", "] = ", "
L["%s (last %d):"] = "%s (dernières %d) :"
L["%s: no lines yet."] = "%s : aucune ligne pour l'instant."
L["All addons"] = "Tous les addons"
L["Bug"] = "Bug"
L["Bug: "] = "Bug : "
L["Close"] = "Fermer"
L["Copy issue link"] = "Copier le lien de l’issue"
L["Copy report"] = "Copier le rapport"
L["Debug log is already on and pinned for this character."] =
	"Le journal de débogage est déjà activé et épinglé pour ce personnage."
L["Debug log is off and unpinned."] = "Le journal de débogage est désactivé et désépinglé."
L["Debug log is off for this session; it is still pinned."] =
	"Le journal de débogage est désactivé pour cette session ; il reste épinglé."
L["Debug log is off."] = "Le journal de débogage est désactivé."
L["Debug log is on and pinned for this character."] =
	"Le journal de débogage est activé et épinglé pour ce personnage."
L["Debug log is on for this session."] = "Le journal de débogage est activé pour cette session."
L["Feature request"] = "Demande de fonctionnalité"
L["Feature request: "] = "Demande de fonctionnalité : "
L["ForeverCore"] = "ForeverCore"
L["Forever addons"] = "Addons Forever"
L["Hide this section"] = "Hide this section"
L["Inspired by"] = "Inspiré par"
L["Lock the tracker"] = "Verrouiller le suivi"
L["No addon has attached its log yet."] = "Aucun addon n'a encore joint son journal."
L["No one is listed yet."] = "Personne n'est encore listé."
L["On"] = "Activé"
L["Players"] = "Joueurs"
L["Report a bug or request a feature"] = "Signaler un bug ou demander une fonctionnalité"
L["Thanks"] = "Merci"
L["Thanks to %s"] = "Merci à %s"
L["The link is selected. Press Ctrl+C (Cmd+C on a Mac), then paste into a browser; GitHub opens a filled-in issue."] =
	"Le lien est sélectionné. Appuyez sur Ctrl+C (Cmd+C sur Mac), puis collez-le dans un navigateur ; GitHub ouvre un ticket déjà rempli."
L["The players who helped each Forever addon."] = "Les joueurs qui ont aidé chaque module Forever."
L["The text is selected. Press Ctrl+C (Cmd+C on a Mac) to copy it, then paste it into your bug report."] =
	"Le texte est sélectionné. Appuyez sur Ctrl+C (Cmd+C sur Mac) pour le copier, puis collez-le dans votre rapport de bug."
L["Title"] = "Titre"
L["Tracker background"] = "Fond du suivi"
L["Tracker position"] = "Position du suivi"
L["Under the quest tracker"] = "Sous le suivi des quêtes"
L["Left of the quest tracker"] = "À gauche du suivi des quêtes"
L["Always stay under the quest tracker"] = "Toujours rester sous le suivi des quêtes" -- mt
L["Attach to quest tracker"] = "Attacher au suivi des quêtes" -- mt
L["The shared Forever tracker sits under the quest tracker when this is on, and left of it when it is off. Every Forever addon shows this same setting."] =
	"Le suivi Forever partagé se place sous le suivi des quêtes quand cette option est active, et à sa gauche quand elle est désactivée. Chaque addon Forever affiche ce même réglage." -- mt
L["Tracker"] = "Suivi"
L["Click to %s"] = "Cliquez pour %s"
L["Right-click for options"] = "Cliquez droit pour les options"
L["Unavailable in combat"] = "Indisponible en combat"
L["Usage: /forever debug, /forever debug on, /forever debug off, /forever debug pin, /forever debug show"] =
	"Utilisation : /forever debug, /forever debug on, /forever debug off, /forever debug pin, /forever debug show"
L["What happened, or what you would like"] = "Ce qui s’est passé, ou ce que vous souhaitez"

L["1 ms"] = "1 ms"
L["5 ms"] = "5 ms"
L["10 ms"] = "10 ms"
L["50 ms"] = "50 ms"
L["100 ms"] = "100 ms"
L["Addon"] = "Addon"
L["Application"] = "Application"
L["Last"] = "Dernière"
L["Memory KB"] = "Mémoire Ko"
L["Memory: not available on this client."] = "Mémoire : non disponible sur ce client."
L["Peak"] = "Pic"
L["Recent"] = "Récent"
L["Session"] = "Session"
L["Performance (read when this window opened):"] = "Performances (lues à l'ouverture de cette fenêtre) :"
L["Performance: not available on this client."] = "Performances : non disponibles sur ce client."
L["Performance: the client's add-on profiler is off."] =
	"Performances : le profilage des extensions du client est désactivé."
L["%d more rows not shown."] = "%d lignes de plus non affichées."
L["Debug capture is on: /forever debug off stops it."] =
	"La capture de débogage est active : /forever debug off l'arrête."
L["Debug capture is on. Attach the files in the client's Logs folder to your report. Turn it off with /forever debug off."] =
	"La capture de débogage est activée. Joignez à votre rapport les fichiers du dossier Logs du client. Désactivez-la avec /forever debug off."
L["Debug capture is on. The client's logs are in its Logs folder; turn it off with /forever debug off."] =
	"La capture de débogage est activée. Les journaux du client sont dans son dossier Logs ; désactivez-la avec /forever debug off."
L["Debug capture is off and the client's settings are back; the debug log is off and unpinned."] =
	"La capture de débogage est désactivée et les réglages du client sont rétablis ; le journal de débogage est désactivé et détaché."
L["Debug capture could not start because ForeverCore has not finished loading."] =
	"La capture de débogage n'a pas pu démarrer car ForeverCore n'a pas fini de charger."
L["%s: the installed ForeverCore is another addon (%s). Remove it and install ForeverCore from CurseForge."] =
	"%s : le ForeverCore installé est un autre addon (%s). Supprimez-le et installez ForeverCore depuis CurseForge." -- mt
L["%s needs ForeverCore. Install it from CurseForge, or choose Reinstall on ForeverCore in the CurseForge app."] =
	"%s a besoin de ForeverCore. Installez-le depuis CurseForge ou choisissez Réinstaller sur ForeverCore dans l'application CurseForge." -- mt
L["%s: ForeverCore is turned off. Enable it in the AddOns list to fix this."] =
	"%s : ForeverCore est désactivé. Activez-le dans la liste des addons pour corriger cela." -- mt
L["Quests"] = "Quêtes"

L["ForeverCore startup report"] = "Rapport de démarrage ForeverCore" -- mt
L["Core: %s; API %s"] = "Core : %s ; API %s" -- mt
L["Runtime: %s copy %s"] = "Exécution : %s, copie %s" -- mt
L["Runtime error: %s"] = "Erreur d’exécution : %s" -- mt
L["Standalone runtime"] = "Exécution autonome" -- mt
L["Core copies:"] = "Copies de Core :" -- mt
L["Rejected"] = "Rejetée" -- mt
L["Sealed"] = "Complète" -- mt
L["Unsealed"] = "Incomplète" -- mt
L["%s: build %s, %s"] = "%s : version %s, %s" -- mt
L['No installed Forever addon named "%s".'] = 'Aucun addon Forever installé nommé "%s".' -- mt
L["No installed Forever addons found."] = "Aucun addon Forever installé trouvé." -- mt
L["Enable ForeverCore or a Forever addon in AddOns if /fcore is unavailable, then /reload and read Lua errors."] =
	"Si /fcore n’est pas une commande, ouvrez AddOns, activez ForeverCore ou un addon Forever et lisez la première erreur Lua après /reload." -- mt
L["Installed Forever addons:"] = "Addons Forever installés :" -- mt
L["Registered"] = "Enregistré" -- mt
L["Loaded but not registered"] = "Chargé mais non enregistré" -- mt
L["Not loaded"] = "Non chargé" -- mt
L["Load: %s; enabled: %s; core pin: %s"] = "Chargé : %s ; activé : %s ; version de Core : %s" -- mt
L["Requires: %s; optional: %s"] = "Requis : %s ; facultatif : %s" -- mt
L["Loadable: %s; reason: %s"] = "Chargement possible : %s ; raison : %s" -- mt
L["First error: %s"] = "Première erreur : %s" -- mt
L["No error captured. Use /console scriptErrors 1, then /reload and read the first error naming %s."] =
	"Aucune erreur capturée. Activez les erreurs Lua avec /console scriptErrors 1, utilisez /reload et lisez la première erreur mentionnant %s." -- mt
L["Callback error: %s"] = "Erreur de callback : %s" -- mt
L["Login error: %s"] = "Erreur de connexion : %s" -- mt
L["Warning: %s"] = "Avertissement : %s" -- mt
L["Copy %s: %s"] = "Copie %s : %s" -- mt

L["Drag to move the tabs."] = "Faites glisser pour déplacer les onglets."
L["Reset tab position"] = "Réinitialiser la position des onglets"

L["ForeverCore no longer has its own quest list. It never hides or moves the game's or Questie's quest tracker. Each addon's %s setting only places the Forever column."] =
	"ForeverCore ne possède plus sa propre liste de quêtes. Il ne masque et ne déplace jamais le suivi des quêtes du jeu ou de Questie. Le réglage « %s » de chaque addon place uniquement la colonne Forever."
L["Usage: /fcore report, /fcore debug, /fcore tracker"] = "Utilisation : /fcore report, /fcore debug, /fcore tracker"

L["Performance: work ForeverCore ran for each addon:"] =
	"Performances : travail exécuté par ForeverCore pour chaque extension :"
L["%s: startup %s ms in %s calls; tracker %s ms total, %s ms peak in %s updates"] =
	"%s : démarrage %s ms en %s appels ; suivi %s ms au total, pic %s ms en %s mises à jour"



end
FT.embedded.SkillUpForever:Add("ForeverCore", Component, "Locales/frFR.lua")
