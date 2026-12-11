-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
 -- Machine translated (2026-10-16); corrections welcome: https://github.com/cjber/skillup-forever/issues/new?template=translation.yml
local _, ns = ...
if GetLocale() ~= "deDE" then
	return
end
local L = ns.L
L["SkillUp's page stays visible under a Professions skin."] = "SkillUps Seite bleibt unter einem Berufe-Skin sichtbar." -- mt
L["Show money beside each recipe. Turning this off keeps prices in the recipe tooltip."] =
	"Zeigt Gold neben jedem Rezept. Ausgeschaltet bleiben die Preise im Rezept-Tooltip." -- mt
L["Show prices on recipe rows"] = "Preise in Rezeptzeilen zeigen" -- mt
L["Show recipe tooltip on hover"] = "Rezept-Tooltip beim Überfahren zeigen" -- mt
L["Show the SkillUp tooltip beside the Professions window when hovering a recipe. Turn it off to keep the reagents clear."] =
	"Zeigt den SkillUp-Tooltip neben dem Berufefenster beim Überfahren eines Rezepts. Ausschalten hält die Reagenzien frei." -- mt

L["%d of %d"] = "%d von %d"
L["%d reagents have no price"] = "%d Reagenzien haben keinen Preis"
L["%d to %d"] = "%d bis %d"
L["%d, from %d to %d"] = "%d, von %d bis %d"
L["%dd ago"] = "vor %d T."
L["%s %d"] = "%s %d"
L["%s (%d): bundled %d, classic-db %d"] = "%s (%d): mitgeliefert %d, classic-db %d"
L["%s (%d): bundled %s, the trainer wants %d"] = "%s (%d): mitgeliefert %s, der Lehrer verlangt %d"
L["%s (unlearned)"] = "%s (nicht erlernt)"
L["%s is at %s."] = "%s ist bei %s."
L["%s is in %s."] = "%s ist in %s."
L["%s trainer"] = "Lehrer für %s"
L["%s until %d"] = "%s bis %d"
L["%s, %d"] = "%s, %d"
L["%s, %s, to %d"] = "%s, %s, bis %d"
L["%s, source unknown"] = "%s, Quelle unbekannt"
L["%s: %d moved, %d confirmed at a trainer, %d wrong."] = "%s: %d verschoben, %d beim Lehrer bestätigt, %d falsch."
L["+%d more"] = "+%d weitere"
L["/skillup skipped lists the recipes you skipped, with their IDs."] =
	"/skillup skipped listet die übersprungenen Rezepte mit ihren IDs auf."
L["/skillup unskip <recipe ID> shows one again, /skillup unskip all every one."] =
	"/skillup unskip <recipe ID> zeigt eines wieder an, /skillup unskip all alle."
L["A Reagents tab on a merchant's window that lists the reagents your tracked routes still need from that merchant and their total cost. Buy them from the merchant's own window."] =
	"Ein Reiter „Reagenzien“ am Händlerfenster, der die Reagenzien auflistet, die Eure verfolgten Routen bei diesem Händler noch brauchen, samt Gesamtkosten. Kauft sie im Fenster des Händlers selbst."
L["A material your professions gather costs what selling it would bring instead of nothing: its auction price after the 5% cut, or its vendor sell price if that is more. Used for the route and the costs on recipe rows. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"Ein Material, das Eure Berufe sammeln, kostet, was sein Verkauf einbrächte, statt nichts: sein Auktionspreis nach 5 % Gebühr oder sein Verkaufspreis beim Händler, falls höher. Gilt für die Route und die Kosten in den Rezeptzeilen. Auktionspreise brauchen Auctionator/TradeSkillMaster / AHDB / Naowh Forever / Forever Ledger."
L["Keeps the shared Forever tracker where you put it. The grip at its top no longer drags it."] =
	"Hält die gemeinsame Forever-Verfolgung dort, wo Ihr sie hingelegt habt. Der Griff oben zieht sie nicht mehr."
L["Lock the tracker"] = "Verfolgung sperren"

L["Sales"] = "Verkauf"
L["Scales the shared Forever tracker. 100% matches the game's own tracker."] =
	"Skaliert die gemeinsame Forever-Verfolgung. 100 % entspricht der Verfolgung des Spiels."
L["Show thresholds bar on the recipe"] = "Fertigkeitsbalken beim Rezept anzeigen" -- mt
L["The orange, yellow, green and grey thresholds and where your skill sits, under the recipe in the Professions window. Turn it off if it covers the reagents."] =
	"Die orangen, gelben, grünen und grauen Schwellen und wo Eure Fertigkeit liegt, unter dem Rezept im Berufsfenster. Ausschalten, wenn er die Reagenzien verdeckt." -- mt
L["AH"] = "AH"
L["Add the start of each recipe's difficulty range. This is separate from the skill needed to learn it."] =
	"Zeigt den Beginn des Schwierigkeitsbereichs jedes Rezepts. Das ist nicht die Fertigkeit, die zum Erlernen nötig ist."
L["Addon"] = "Addon"
L["Also for this slot"] = "Auch für diesen Platz"
L["Annotate trainer recipes"] = "Lehrerrezepte ergänzen"
L["Another craft makes this recipe, not yours."] = "Ein anderer Beruf stellt dies her, nicht Eurer."
L["Another crafter"] = "Anderer Hersteller"
L["At the %d cap: no trainer teaches the next rank."] = "Am Maximum von %d: Kein Lehrer lehrt den nächsten Rang."
L["At the cursor"] = "Am Mauszeiger"
L["AtlasLoot is installed but not running: enable it in the AddOns list, or update it if out of date."] =
	"AtlasLoot ist installiert, läuft aber nicht: Aktiviert es in der Addon-Liste oder aktualisiert es, falls veraltet."
L["Auction house"] = "Auktionshaus"
L["Auction price if higher"] = "Auktionspreis, falls höher"
L["Auctionator hasn't seen these reagents yet: scan the auction house with it to price them."] =
	"Auctionator kennt diese Reagenzien noch nicht: Durchsucht damit das Auktionshaus, um sie zu bepreisen."
L["Auctionator's scan when the auction house opens is off: turn it on in Auctionator, Basic Options."] =
	"Auctionators Scan beim Öffnen des Auktionshauses ist aus: Schaltet ihn in Auctionator unter „Basic Options“ ein."
L["Auctionator, %s"] = "Auctionator, %s"
L["Back"] = "Rücken"
L["Beside the Professions window"] = "Neben dem Berufsfenster"
L["Buy %d %s"] = "%d %s kaufen"
L["Buy %s"] = "%s kaufen" -- mt
L["Buy %s at %d"] = "%s bei %d kaufen" -- mt
L["Buy and read %s at %d"] = "%s kaufen und bei %d lesen"
L["Buy and read %s at %d (level %d)"] = "%s kaufen und bei %d lesen (Stufe %d)"
L["Buy reagents"] = "Reagenzien kaufen"
L["Buy reagents at the auction house"] = "Reagenzien im Auktionshaus kaufen"
L["Buy these items on the Merchant tab."] = "Kauft diese Gegenstände im Reiter „Händler“." -- mt
L["Can learn it"] = "Erlernbar"
L["Cheapest skill-up"] = "Günstigster Fertigkeitspunkt"
L["Chest"] = "Brust"
L["Click for a waypoint to %s."] = "Klickt für einen Wegpunkt zu %s."
L["Click for a waypoint."] = "Klickt für einen Wegpunkt."
L["Click to craft %d."] = "Klickt, um %d herzustellen."
L["Click to open the recipe."] = "Klickt, um das Rezept zu öffnen."
L["Click to show a recipe again."] = "Klickt, um ein Rezept wieder anzuzeigen."
L["Close"] = "Schließen"
L["Compare the lowest known crafting cost per item with its Auctionator price after the 5% cut."] =
	"Vergleicht die niedrigsten bekannten Herstellungskosten pro Stück mit dem Auctionator-Preis nach Abzug von 5 % Auktionsgebühr." -- mt
L["Complete %s at %d"] = "%s bei %d abschließen"
L["Complete %s at %d (level %d)"] = "%s bei %d abschließen (Stufe %d)"
L["Complete %s first: you're at your cap."] = "Schließt zuerst %s ab: Ihr seid am Maximum."
L["Cost"] = "Kosten"
L["Count what crafts sell for"] = "Verkaufswert der Herstellungen anrechnen"
L["Craft %d %s"] = "%d %s herstellen"
L["Craft %d of %d× %s"] = "%d von %d× %s herstellen"
L["Craft %d× %s"] = "%d× %s herstellen"
L["Craft %s"] = "%s herstellen"
L["Craft"] = "Herstellen"
L["Craft next"] = "Als Nächstes herstellen"
L["Only show gear from my professions"] = "Nur Ausrüstung aus meinen Berufen anzeigen"
L["Crafted gear"] = "Hergestellte Ausrüstung"
L["Crafting cost: %s / Auctionator sale: %s"] = "Herstellungskosten: %s / Verkauf laut Auctionator: %s" -- mt
L["Crafts"] = "Herstellungen"
L["Don't count it"] = "Nicht anrechnen"
L["Dropped by"] = "Erbeutet von"
L["Each"] = "Je"
L["Every recipe that uses it"] = "Jedes Rezept, das es nutzt"
L["Fee"] = "Gebühr"
L["Fees"] = "Gebühren"
L["Feet"] = "Füße"
L["Finger"] = "Finger"
L["First used at"] = "Zuerst gebraucht bei"
L["Gather %d %s"] = "%d %s sammeln"
L["Gathering skill on nodes"] = "Sammelfertigkeit an Vorkommen"
L["Hands"] = "Hände"
L["Have (bags and bank)"] = "Vorhanden (Taschen und Bank)"
L["Head"] = "Kopf"
L["Herb and ore node tooltips show the skill they need and its colour at yours. Skinnable corpses show ? until the skinning rule is confirmed on Forever."] =
	"Tooltips von Kräutern und Erzvorkommen zeigen die nötige Fertigkeit und ihre Farbe bei Eurer. Kürschnerbare Leichen zeigen ?, bis die Kürschnerregel auf Forever bestätigt ist."
L["Install AtlasLoot to see the recipes vendors, quests and drops would add."] =
	"Installiert AtlasLoot, um die Rezepte von Händlern, Quests und Beute zu sehen."
L["Install QuestieDB and AtlasLoot to see where recipes, vendors and trainers are."] =
	"Installiert QuestieDB und AtlasLoot, um zu sehen, wo Rezepte, Händler und Lehrer sind."
L["Install QuestieDB to see vendors, quests and trainers, with waypoints to them."] =
	"Installiert QuestieDB, um Händler, Quests und Lehrer mit Wegpunkten zu sehen."
L["Its trainer should teach these at your skill now:"] =
	"Der Lehrer sollte Euch bei Eurer Fertigkeit jetzt Folgendes lehren:"
L["Kept in the Auctionator list '%s'."] = "In der Auctionator-Liste „%s“ gespeichert."
L["Latest Auctionator prices."] = "Neueste Auctionator-Preise."
L["Latest Auctionator prices: rescan to update old prices."] =
	"Neueste Auctionator-Preise: Scannt erneut, um alte Preise zu erneuern."
L["Learn a crafting profession to plan a route."] = "Erlernt einen Herstellungsberuf, um eine Route zu planen."
L["Legs"] = "Beine"
L["Level %d"] = "Stufe %d"
L["Level %d %s"] = "Stufe %d %s"
L["Made at"] = "Hergestellt an"
L["Main hand"] = "Waffenhand"
L["Missing reagents for this step."] = "Für diesen Schritt fehlen Reagenzien."
L["Money on recipe rows"] = "Geld in Rezeptzeilen"
L["Nearest trainer"] = "Nächster Lehrer"
L["Nearest vendor"] = "Nächster Händler"
L["Neck"] = "Hals"
L["Need %d more %s"] = "Noch %d %s nötig"
L["Need a %s in your bags."] = "Ihr braucht %s in Euren Taschen."
L["Needs %s %d"] = "Benötigt %s %d"
L["Needs %s, sells back %s"] = "Braucht %s, bringt %s zurück"
L["Needs %s, sells back %s (incomplete)"] = "Braucht %s, bringt %s zurück (unvollständig)"
L["Net per craft"] = "Netto pro Herstellung"
L["Newest recipes first"] = "Neueste Rezepte zuerst"
L["Next to the recipe"] = "Neben dem Rezept"
L["No crafted gear for your level and class yet."] = "Noch keine hergestellte Ausrüstung für Eure Stufe und Klasse."
L["No crafted gear you can make yet. Tick the box above to see gear you cannot make."] =
	"Noch keine Ausrüstung, die Ihr herstellen könnt. Setzt oben das Häkchen, um Ausrüstung zu sehen, die Ihr nicht herstellen könnt."
L["No skill data for this recipe yet."] = "Noch keine Fertigkeitsdaten für dieses Rezept."
L["No trainer teaches this rank: a book does."] = "Kein Lehrer lehrt diesen Rang: ein Buch."
L["Preview recipe"] = "Rezeptvorschau" -- mt
L["No trainer teaches this rank: a quest does."] = "Kein Lehrer lehrt diesen Rang: eine Quest."
L["Not this recipe"] = "Nicht dieses Rezept"
L["Nothing priced you know skills up past %d."] = "Nichts Bepreistes, das Ihr kennt, bringt Fertigkeit über %d."
L["Nothing to buy for this route."] = "Für diese Route ist nichts zu kaufen."
L["Nothing to craft on this route."] = "Auf dieser Route ist nichts herzustellen."
L["Nothing you know skills up past %d."] = "Nichts, das Ihr kennt, bringt Fertigkeit über %d."
L["Off hand"] = "Schildhand"
L["On %s"] = "Bei %s"
L["One line in chat the first time a new version loads."] =
	"Eine Chatzeile, wenn eine neue Version zum ersten Mal lädt."
L["Open"] = "Öffnen"
L["Open %s to craft from here."] = "Öffnet %s, um von hier aus herzustellen."
L["Open recipe"] = "Rezept öffnen"
L["Per craft"] = "Pro Herstellung"
L["Per skill-up"] = "Pro Fertigkeitspunkt"
L["Per skill-up is the cost of one skill point. Per craft is what one craft costs or earns, shown on recipes that no longer give skill too."] =
	"Pro Fertigkeitspunkt sind die Kosten für einen Punkt. Pro Herstellung ist, was eine Herstellung kostet oder einbringt, auch bei Rezepten, die keine Fertigkeit mehr geben."
L["Price"] = "Preis"
L["Prices"] = "Preise"
L["Profession reagents"] = "Berufsreagenzien"
L["Profit per craft"] = "Gewinn pro Herstellung"
L["Profit per skill-up"] = "Gewinn pro Fertigkeitspunkt"
L["Quest"] = "Quest"
L["Quest giver"] = "Questgeber"
L["Raises your skill cap to %d."] = "Hebt Euer Fertigkeitsmaximum auf %d."
L["Ranged"] = "Distanz"
L["Read %s at %d"] = "%s bei %d lesen"
L["Read %s at %d (level %d)"] = "%s bei %d lesen (Stufe %d)"
L["Read %s first: you're at your cap."] = "Lest zuerst %s: Ihr seid am Maximum."
L["Reagent tooltips"] = "Reagenz-Tooltips"
L["Reagents"] = "Reagenzien"
L["Reagents  (have / need)"] = "Reagenzien  (vorhanden / nötig)"
L["Reagents for"] = "Reagenzien für"
L["Reagents in hand"] = "Reagenzien vorhanden"
L["Reagents still needed"] = "Noch nötige Reagenzien"
L["Recipe rows"] = "Rezeptzeilen"
L["Recipe tooltip position"] = "Position des Rezept-Tooltips"
L["Recipes from vendors, quests and drops that would carry it on:"] =
	"Rezepte von Händlern, Quests und Beute, mit denen es weitergeht:"
L["Required skill, skill-up chance and cost on profession trainer recipes, and which one is best to train next for your route."] =
	"Benötigte Fertigkeit, Chance auf Fertigkeitspunkt und Kosten bei Rezepten von Berufslehrern, und welches Ihr für Eure Route als Nächstes lernen solltet."
L["Requires"] = "Benötigt"
L["Replan"] = "Neu planen"
L["Resizes the Shopping list and its copy window, and changes the size of reagent text on SkillUp profession pages."] =
	"Ändert die Größe der Einkaufsliste und ihres Kopierfensters sowie die Schriftgröße der Reagenzien auf den SkillUp-Berufsseiten." -- mt
L["Route"] = "Route"
L["Route and trainer"] = "Route und Lehrer"
L["Route incomplete: %d recipes left out because their costs or sale values are unknown."] =
	"Route unvollständig: %d Rezepte fehlen, weil ihre Kosten oder Verkaufswerte unbekannt sind."
L["Route needs"] = "Route braucht"
L["Route: %d/%d · %s to %d"] = "Route: %d/%d · %s bis %d"
L["Scan the auction house with Auctionator, or visit a vendor, to price reagents."] =
	"Durchsucht das Auktionshaus mit Auctionator oder besucht einen Händler, um Reagenzien zu bepreisen."
L["Scroll"] = "Rezept"
L["Search"] = "Suchen"
L["Sells for"] = "Verkaufswert"
L["Sells for x%g"] = "Verkaufswert x%g"
L["Set waypoint"] = "Wegpunkt setzen"
L["Shift-click to link the scroll."] = "Umschalt-Klick, um das Rezept zu verlinken."
L["Shift: used in %d of your recipes"] = "Umschalt: in %d Eurer Rezepte verwendet"
L["Shoulder"] = "Schulter"
L["Show again: %s"] = "Wieder angezeigt: %s"
L["Show gear I cannot make yet"] = "Auch nicht herstellbare Ausrüstung zeigen"
L["Show prices on crafted item tooltips"] = "Preise in Tooltips hergestellter Gegenstände anzeigen" -- mt
L["Show profession routes in the objective tracker. Hiding them keeps your tracked professions and targets."] =
	"Berufsrouten in der Questzielverfolgung zeigen. Ausblenden behält Eure verfolgten Berufe und Ziele."
L["Show skill on recipe rows"] = "Fertigkeit in Rezeptzeilen zeigen"
L["Show skill range start on rows"] = "Bereichsbeginn in Zeilen zeigen"
L["Show the merchant Reagents tab"] = "Reiter „Reagenzien“ beim Händler anzeigen"
L["Show the crafted gear tab"] = "Reiter „Hergestellte Ausrüstung“ zeigen"
L["Show the levelling route tab"] = "Reiter „Leveling-Route“ zeigen"
L["Show tracked professions"] = "Verfolgte Berufe zeigen"
L["Skill  %d/%d     Target"] = "Fertigkeit  %d/%d     Ziel"
L["Skill points a craft"] = "Fertigkeitspunkte pro Herstellung"
L["Skill range start"] = "Bereichsbeginn"
L["Skill range starts at %d"] = "Bereich beginnt bei %d"
L["Skill-up chance"] = "Chance auf Fertigkeitspunkt"
L["Skill-up chance and cost per skill-up at the right of each recipe."] =
	"Chance auf Fertigkeitspunkt und Kosten pro Punkt rechts neben jedem Rezept."
L["Skill-up chance: %d%%"] = "Chance auf Fertigkeitspunkt: %d%%"
L["SkillUp report"] = "SkillUp-Bericht"
L["Skipped (%d)"] = "Übersprungen (%d)"
L["Skipped (%d):"] = "Übersprungen (%d):"
L["Sold by"] = "Verkauft von"
L["Sort recipes"] = "Rezepte sortieren"
L["Source"] = "Quelle"
L["Source unknown"] = "Quelle unbekannt"
L["Stop tracking"] = "Nicht mehr verfolgen"
L["Subtract what the crafted item sells for from its cost. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger, are after the 5% cut, and may not sell."] =
	"Zieht den Verkaufswert des hergestellten Gegenstands von seinen Kosten ab. Auktionspreise brauchen Auctionator/TradeSkillMaster / AHDB / Naowh Forever / Forever Ledger, gelten nach 5 % Gebühr und verkaufen sich vielleicht nicht."
L["Taught by %s trainers."] = "Gelehrt von Lehrern für %s."
L["The place this recipe is taught isn't known yet."] = "Wo dieses Rezept gelehrt wird, ist noch unbekannt."
L["The rest comes from a vendor or your gathering."] = "Der Rest kommt von einem Händler oder aus Eurem Sammeln."
L["The route asks for %d to reach %d in 9 runs of 10; a worse run needs more."] =
	"Die Route rechnet mit %d, um in 9 von 10 Fällen %d zu erreichen; mit weniger Glück braucht Ihr mehr."
L["The source of this recipe isn't known."] = "Die Quelle dieses Rezepts ist unbekannt."
L["To buy"] = "Zu kaufen"
L["Tool"] = "Werkzeug"
L["Tooltips and sorting"] = "Tooltips und Sortierung"
L["Track"] = "Verfolgen"
L["Tracker scale"] = "Größe der Verfolgung"
L["Train %s"] = "%s lernen"
L["Train %s at %d"] = "%s bei %d lernen"
L["Train %s at %d (level %d)"] = "%s bei %d lernen (Stufe %d)"
L["Train %s first."] = "Lernt zuerst %s."
L["Train %s first: you're at your cap."] = "Lernt zuerst %s: Ihr seid am Maximum."
L["Trinket"] = "Schmuck"
L["Update QuestieDB to see vendors, quests and trainers, with waypoints to them."] =
	"Aktualisiert QuestieDB, um Händler, Quests und Lehrer mit Wegpunkten zu sehen."
L["Used in"] = "Verwendet in"
L["Value gathered materials at what they'd sell for"] = "Gesammelte Materialien zum Verkaufswert rechnen"
L["Vendor"] = "Händler"
L["Vendor reagents"] = "Händlerreagenzien"
L["Vendor sell price"] = "Verkaufspreis beim Händler"
L["Visit a vendor to price reagents. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"Besucht einen Händler, um Reagenzien zu bepreisen. Auktionspreise brauchen Auctionator/TradeSkillMaster / AHDB / Naowh Forever / Forever Ledger."
L["Waist"] = "Taille"
L["Waypoint to a trainer"] = "Wegpunkt zu einem Lehrer"
L["Waypoint to a vendor: %s"] = "Wegpunkt zu einem Händler: %s"
L["Waypoint to the quest giver: %s"] = "Wegpunkt zum Questgeber: %s"
L["What's new after an update"] = "Neuerungen nach einem Update"
L["Where the tooltip goes when you hover a recipe. Beside the window, it stays clear of the reagents."] =
	"Wo der Tooltip erscheint, wenn Ihr mit der Maus über ein Rezept fahrt. Neben dem Fenster verdeckt er die Reagenzien nicht."
L["Window scale"] = "Fensterskalierung" -- mt
L["World drop"] = "Weltbeute"
L["Wrist"] = "Handgelenke"
L["You have it"] = "Ihr habt es"
L["You have this book: read it."] = "Ihr habt dieses Buch: Lest es."
L["You know it"] = "Bekannt"
L["You: %d"] = "Ihr: %d"
L["Your bags allow %d of the route's %d."] = "Eure Taschen reichen für %d der %d der Route."
L["Your bags and bank have enough."] = "Eure Taschen und Bank haben genug."
L["can't identify the profession %s (%s); please report it."] = "Beruf %s (%s) nicht erkannt; bitte meldet das."
L["couldn't add tracked reagents to the objective tracker; please report it."] =
	"Verfolgte Reagenzien konnten nicht zur Questzielverfolgung hinzugefügt werden; bitte meldet das."
L["crafts"] = "Herstellungen"
L["drop"] = "Beute"
L["every skipped recipe is back in the route."] = "Alle übersprungenen Rezepte sind wieder in der Route."
L["files are missing: restart the game (not /reload) after updating."] =
	"Dateien fehlen: Startet das Spiel nach dem Update neu (nicht /reload)."
L["for %s"] = "für %s"
L["gather"] = "sammeln"
L["green"] = "grün"
L["grey"] = "grau"
L["item %d"] = "Gegenstand %d"
L["level %d"] = "Stufe %d"
L["makes %d %s"] = "stellt %d %s her"
L["no price"] = "kein Preis"
L["no skipped recipes: right-click a step on the route page and choose Not this recipe."] =
	"Keine übersprungenen Rezepte: Rechtsklickt einen Schritt auf der Routenseite und wählt „Nicht dieses Rezept“."
L["no trainer requirements to check."] = "Keine Lehreranforderungen zu prüfen."
L["none"] = "keine"
L["nothing to search for here: what's missing comes from a vendor or your gathering."] =
	"Hier gibt es nichts zu suchen: Was fehlt, kommt von einem Händler oder aus Eurem Sammeln."
L["open a profession first."] = "Öffnet zuerst einen Beruf."
L["open the auction house's Buy tab, then search again."] =
	"Öffnet den Reiter „Kaufen“ im Auktionshaus und sucht dann erneut."
L["orange"] = "orange"
L["over 3 weeks ago"] = "vor über 3 Wochen"
L["profession %d"] = "Beruf %d"
L["quest"] = "Quest"
L["recipe %d"] = "Rezept %d"
L["route set to %s, %s."] = "Route zu %s gesetzt, %s."
L["searching for %s: you need %d more."] = "Suche nach %s: Ihr braucht noch %d."
L["sorting failed and has been turned off: %s"] = "Sortierung fehlgeschlagen und ausgeschaltet: %s"
L["the %s book"] = "das Buch %s"
L["the %s quest"] = "die Quest %s"
L["the reagent names are still loading; search again in a moment."] =
	"Die Reagenznamen laden noch; sucht gleich noch einmal."
L["today"] = "heute"
L["tracked, but the objective tracker section isn't attached; please report it."] =
	"Verfolgt, aber der Abschnitt in der Questzielverfolgung ist nicht angeheftet; bitte meldet das."
L["unknown age"] = "Alter unbekannt"
L["unknown location"] = "unbekannter Ort"
L["updated to %s. %s"] = "auf %s aktualisiert. %s"
L["vendor"] = "Händler"
L["waypoint set to %s, %s."] = "Wegpunkt zu %s gesetzt, %s."
L["world drop"] = "Weltbeute"
L["yellow"] = "gelb"
L["you gather it (%s)"] = "Ihr sammelt es (%s)"
L["you gather it (%s), valued at its AH price"] = "Ihr sammelt es (%s), zum AH-Preis bewertet"
L["you gather it (%s), valued at its vendor sell price"] = "Ihr sammelt es (%s), zum Händlerverkaufspreis bewertet"
L["your bags and bank already hold the reagents for that many."] =
	"Eure Taschen und Bank haben die Reagenzien dafür schon."
L["No step yet: learn or train a %s recipe that skills up."] =
	"Noch kein Schritt: lernt oder erlernt ein %s-Rezept, das Fertigkeit bringt."
L["%s (%s to %d)"] = "%s (%s bis %d)" -- mt
L["Buying for %s"] = "Einkauf für %s" -- mt
L["  %d items have no price yet"] = "  %d Gegenstände haben noch keinen Preis"
L["%d x %s - %s each"] = "%d x %s - je %s"
L["%d x %s - price unknown"] = "%d x %s - Preis unbekannt"
L["%s to %d"] = "%s bis %d"
L[" · "] = " · "
L[", "] = ", "
L[", price seen %d days ago"] = ", Preis vor %d Tagen gesehen"
L["/skillup export - show the trainer requirements this character has seen, to paste into a report"] =
	"/skillup export - zeigt die Lehreranforderungen, die dieser Charakter gesehen hat, zum Einfügen in einen Bericht"
L["/skillup issue - report a bug or request a feature with a ready-made GitHub issue link"] =
	"/skillup issue - meldet einen Fehler oder wünscht eine Funktion, mit fertigem GitHub-Issue-Link"
L["/skillup report - show a report to copy into a bug report"] =
	"/skillup report - zeigt einen Bericht zum Kopieren in einen Fehlerbericht"
L[": "] = ": "
L["A buy trip needs Shortest Path Forever."] = "Eine Einkaufsreise braucht Shortest Path Forever."
L["Copy list"] = "Liste kopieren"
L["Copy shopping list"] = "Einkaufsliste kopieren"
L["Gather"] = "Sammeln"
L["Need %d, have %d, missing %d  %s  %s each  %s"] = "Braucht %d, habt %d, fehlen %d  %s  je %s  %s"
L["No tracked profession"] = "Kein Beruf verfolgt"
L["No vendor or trainer on the shopping list has a known location."] =
	"Kein Händler oder Lehrer auf der Einkaufsliste hat einen bekannten Standort."
L["Nothing is missing from the shopping list."] = "Auf der Einkaufsliste fehlt nichts."
L["Nothing to buy"] = "Nichts zu kaufen"
L["Plan buy trip"] = "Einkaufsreise planen"
L["Plan this route again from today's prices and recipes."] =
	"Diese Route mit den heutigen Preisen und Rezepten neu planen."
L["Shopping list"] = "Einkaufsliste"
L["Shortest Path Forever cannot plan the full trip; setting a waypoint to the first stop."] =
	"Shortest Path Forever kann die ganze Reise nicht planen; Wegpunkt zum ersten Halt wird gesetzt."
L["Shortest Path Forever is needed to plan the full trip; setting a waypoint to the first stop."] =
	"Für die Planung der ganzen Reise wird Shortest Path Forever benötigt; Wegpunkt zum ersten Halt wird gesetzt."
L["SkillUp Forever shopping list"] = "SkillUp Forever Einkaufsliste"
L["The text is selected. Press Ctrl+C (Cmd+C on a Mac) to copy it."] =
	"Der Text ist markiert. Drückt Strg+C (Cmd+C auf dem Mac), um ihn zu kopieren."
L["Total for priced items: "] = "Gesamt für bepreiste Gegenstände: "
L["Unknown"] = "Unbekannt"
L["no trainer requirement seen yet: open a profession trainer, then try again."] =
	"noch keine Lehreranforderung gesehen: Öffnet einen Berufslehrer und versucht es dann erneut."
L["on %s"] = "bei %s"
L["price unknown"] = "Preis unbekannt"
L["Unpin recipe"] = "Rezept lösen" -- mt
L["Pin for skill-ups"] = "Für Fertigkeitspunkte anheften" -- mt
L["Right-click to pin or skip this recipe."] = "Rechtsklick zum Anheften oder Überspringen dieses Rezepts." -- mt
L["Unpin: %s"] = "Lösen: %s" -- mt
L["Pinned for skill-ups."] = "Für Fertigkeitspunkte angeheftet." -- mt
L["Skill range unknown."] = "Fertigkeitsbereich unbekannt." -- mt
L["Already grey: no skill-ups."] = "Bereits grau: keine Fertigkeitspunkte." -- mt
L["Requires skill %d."] = "Benötigt Fertigkeit %d." -- mt
L["Learn this recipe first."] = "Lernt zuerst dieses Rezept." -- mt
L["Reagents not priced yet."] = "Reagenzpreise noch unbekannt." -- mt
L["Outside this route or a newer pin takes priority."] =
	"Außerhalb dieser Route oder ein neueres angeheftetes Rezept hat Vorrang." -- mt
L["Pinned: %s"] = "Angeheftet: %s" -- mt
L["The newest pin takes priority where skill ranges overlap."] =
	"Bei überlappenden Fertigkeitsbereichen hat das zuletzt angeheftete Rezept Vorrang." -- mt
L["Pinned (%d)"] = "Angeheftet (%d)" -- mt
L["crafted"] = "hergestellt" -- mt
L["List unlearned recipes"] = "Nicht erlernte Rezepte auflisten"
L["Adds the recipes of the open profession you have not learned under an Unlearned divider, greyed and marked with a trainer or recipe item and the skill it asks. Click a row to preview the recipe."] =
	"Fügt die Rezepte des geöffneten Berufs, die du noch nicht erlernt hast, unter einem Trenner „Nicht erlernt“ hinzu, ausgegraut und mit Lehrer oder Rezept und der verlangten Fertigkeit markiert. Klicke auf einen Eintrag, um das Rezept in der Vorschau zu sehen."
L["Not learned · %s"] = "Nicht erlernt · %s"
L["Trainer"] = "Lehrer"
L["Recipe item"] = "Rezept"
L["listing unlearned recipes failed: %s"] = "Auflisten nicht erlernter Rezepte fehlgeschlagen: %s"
L["Nothing on this route can be gathered, fished or looted by you, so the switch changes nothing for it."] =
	"Auf dieser Route könnt Ihr nichts sammeln, fischen oder von Kreaturen erbeuten, der Schalter ändert hier also nichts." -- mt
L["Loot %d %s from creatures"] = "%d %s von Kreaturen erbeuten" -- mt
L["you loot it from creatures"] = "Ihr erbeutet es von Kreaturen" -- mt
L["you loot it from creatures, valued at its AH price"] = "Ihr erbeutet es von Kreaturen, zum Auktionspreis bewertet" -- mt
L["you loot it from creatures, valued at its vendor sell price"] =
	"Ihr erbeutet es von Kreaturen, zum Händlerverkaufspreis bewertet" -- mt
L["Shift-click crafts all %d."] = "Umschalt-Klick stellt alle %d her." -- mt
L["The game's Craft button is not ready for this recipe."] =
	"Die Herstellen-Schaltfläche des Spiels ist für dieses Rezept nicht bereit." -- mt
L["vendor, limited stock"] = "Händler, begrenzter Vorrat" -- mt
L["Sells %d at a time"] = "Verkauft %d auf einmal" -- mt
L["This route is mostly %s: %d recipes are left out until their costs or sale values are known."] =
	"Diese Route besteht hauptsächlich aus %s: %d Rezepte fehlen, bis ihre Kosten oder Verkaufswerte bekannt sind."
L["Price self-supplied reagents at auction values"] = "Price self-supplied reagents at auction values" -- mt
L["A reagent you gather, loot or already own costs what selling it would bring - its auction price after the 5% cut, or its vendor sell price if that is more - instead of counting as free. With no market price it stays unpriced rather than free. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"A reagent you gather, loot or already own costs what selling it would bring - its auction price after the 5% cut, or its vendor sell price if that is more - instead of counting as free. With no market price it stays unpriced rather than free. Auction prices need Auctionator/TradeSkillMaster / AHDB / Naowh Forever / Forever Ledger." -- mt

-- Shared debug log (ForeverCore's Core/Log.lua).
L["Only buffs for your level"] = "Nur Buffs für Eure Stufe"
L["Lists only the recipes whose product is a buff you can use at your level: elixirs, flasks, Well Fed food, protection potions, stones, oils and armour kits. Highest required level first. Learned recipes come first, then unlearned ones when those are listed."] =
	"Listet nur Rezepte, deren Ergebnis ein Buff ist, den Ihr auf Eurer Stufe nutzen könnt: Elixiere, Fläschchen, Sättigungsessen, Schutztränke, Schleifsteine, Öle und Rüstungssets. Höchste benötigte Stufe zuerst. Erlernte Rezepte zuerst, dann nicht erlernte, wenn diese aufgelistet werden."
L["%s: %s"] = "%s: %s" -- mt
L["%s drops in %s"] = "%s: Beute in %s" -- mt
L["Made by %s %d"] = "Hergestellt von %s %d" -- mt
L["Made by %s"] = "Hergestellt von %s" -- mt
L["%s at %d"] = "%s bei %d" -- mt
L["A tab at the bottom of the Professions window listing the buff consumables this profession makes, by the skill they unlock at and what each one is for. It opens from the SkillUp side tab, beside the route and crafted gear tabs."] =
	"Ein Reiter unten im Berufefenster, der die Stärkungsmittel dieses Berufs nach der Fertigkeit auflistet, ab der sie verfügbar sind, und wofür jedes gut ist. Er öffnet sich über den SkillUp-Seitenreiter, neben dem Routen- und dem Ausrüstungsreiter." -- mt
L["A tab at the bottom of the Professions window listing the newest crafted item this character can equip in each slot. It opens from the SkillUp side tab, beside the route and buffs tabs."] =
	"Ein Reiter unten im Berufefenster, der für jeden Platz den neuesten hergestellten Gegenstand zeigt, den dieser Charakter anlegen kann. Er öffnet sich über den SkillUp-Seitenreiter, neben dem Routen- und dem Stärkungsreiter." -- mt
L["A tab at the bottom of the Professions window with a route to your target skill and its reagents. It opens from the SkillUp side tab, beside the crafted gear and buffs tabs. Tracked professions stay in the objective tracker either way."] =
	"Ein Reiter unten im Berufefenster mit einer Route zu Eurer Zielfertigkeit und ihren Reagenzien. Er öffnet sich über den SkillUp-Seitenreiter, neben dem Ausrüstungs- und dem Stärkungsreiter. Verfolgte Berufe bleiben so oder so in der Questzielverfolgung." -- mt
L["Above your level"] = "Über Eurer Stufe" -- mt
L["Buffs"] = "Stärkungen" -- mt
L["Known"] = "Bekannt" -- mt
L["Later"] = "Später" -- mt
L["Learn now"] = "Jetzt lernen" -- mt
L["No buff items for your level yet."] = "Noch keine Stärkungsgegenstände für Eure Stufe." -- mt
L["Only for level %d"] = "Nur für Stufe %d" -- mt
L["Show the buffs tab"] = "Stärkungsreiter anzeigen" -- mt
L["SkillUp"] = "SkillUp" -- mt
L["This profession makes no buff items."] = "Dieser Beruf stellt keine Stärkungsgegenstände her." -- mt
L["spell %d"] = "Zauber %d" -- mt
L["Buffs by %s skill"] = "Stärkungen durch %s" -- mt
L["Skill  %d/%d"] = "Fertigkeit  %d/%d" -- mt
L["Other crafters"] = "Andere Handwerker" -- mt
L["No profession here makes buff items."] = "Kein Beruf stellt hier Stärkungsgegenstände her." -- mt
L["Latest TradeSkillMaster prices."] = "Neueste TradeSkillMaster-Preise." -- mt
L["TradeSkillMaster"] = "TradeSkillMaster" -- mt
L["TradeSkillMaster has no price for these reagents: update its AuctionDB with the TSM desktop app."] =
	"TradeSkillMaster hat keinen Preis für diese Reagenzien: Aktualisiert seine AuctionDB mit der TSM-Desktop-App." -- mt
L["Update TradeSkillMaster's AuctionDB with the TSM desktop app, or visit a vendor, to price reagents."] =
	"Aktualisiert TradeSkillMasters AuctionDB mit der TSM-Desktop-App oder besucht einen Händler, um Reagenzien zu bepreisen." -- mt
L["Waiting for Questie to finish loading."] = "Warte, bis Questie fertig geladen ist."
L["Nothing is tracked for %s."] = "Für %s wird nichts verfolgt." -- mt
L["+%d more to train"] = "+%d weitere zum Erlernen" -- mt
L["Also train"] = "Außerdem lernen" -- mt
L["Auctionator list: %s. Open the auction house, Shopping tab, pick it and Search; buy each row with a click."] =
	"Auctionator-Liste: %s. Öffnet das Auktionshaus, den Reiter „Einkaufen“, wählt die Liste und „Suchen“; kauft jede Zeile mit einem Klick."
L["On (the default), a reagent you could gather, fish or loot from creatures is bought at a vendor or the auction house. Off, getting it yourself costs nothing."] =
	"An (Standard): Ein Reagenz, das Ihr sammeln, fischen oder von Kreaturen erbeuten könntet, wird beim Händler oder im Auktionshaus gekauft. Aus: Es selbst zu besorgen kostet nichts."
L["On (the default), a reagent you could gather, fish or loot from creatures is bought at a vendor or the auction house. Off, getting it yourself costs what it would sell for."] =
	"An (Standard): Ein Reagenz, das Ihr sammeln, fischen oder von Kreaturen erbeuten könntet, wird beim Händler oder im Auktionshaus gekauft. Aus: Es selbst zu besorgen kostet seinen Verkaufswert."
L["Shift + wheel, or drag, scrolls the timeline sideways."] =
	"Umschalt + Mausrad oder Ziehen scrollt die Zeitleiste seitwärts."
L["Timeline"] = "Zeitleiste"
L["Turning Buy reagents on writes an Auctionator list with every auction reagent still missing."] =
	"Wenn Ihr „Reagenzien kaufen“ einschaltet, wird eine Auctionator-Liste mit allen noch fehlenden Auktionsreagenzien geschrieben."
L["Without Auctionator, a recipe's Search button fills the game's own auction box one reagent at a time."] =
	"Ohne Auctionator füllt die Schaltfläche „Suchen“ eines Rezepts das eigene Suchfeld des Spiels, ein Reagenz nach dem anderen."
L["%s needs ForeverCore. Install it from CurseForge, or choose Reinstall on ForeverCore in the CurseForge app."] =
	"%s benötigt ForeverCore. Installiert es von CurseForge oder wählt in der CurseForge-App bei ForeverCore die Option Neu installieren." -- mt
L["%s: the installed ForeverCore is another addon (%s). Remove it and install ForeverCore from CurseForge."] =
	"%s: Das installierte ForeverCore ist ein anderes Addon (%s). Entfernt es und installiert ForeverCore von CurseForge." -- mt
L["%s: ForeverCore is turned off. Enable it in the AddOns list to fix this."] =
	"%s: ForeverCore ist deaktiviert. Aktiviert es in der Addon-Liste, um das zu beheben." -- mt
L["%s: %s is out of date. Update it to fix this."] = "%s: %s ist nicht aktuell. Aktualisiert es, um das zu beheben." -- mt
L["%s: %s are out of date. Update them to fix this."] =
	"%s: %s sind nicht aktuell. Aktualisiert sie, um das zu beheben." -- mt
L["%s could not start. Reinstall %s to fix this."] = "%s konnte nicht starten. Installiert %s neu, um das zu beheben." -- mt
L["Region sale average"] = "Regionaler Verkaufsdurchschnitt"
L["Region sale average if higher"] = "Regionaler Verkaufsdurchschnitt, wenn höher"
L["Region sale averages need TradeSkillMaster and its desktop app. They estimate value from reported regional sales and purchases, with the vendor price as a floor. They do not guarantee a sale."] =
	"Regionale Verkaufsdurchschnitte benötigen TradeSkillMaster und dessen Desktop-App. Sie schätzen den Wert anhand gemeldeter regionaler Verkäufe und Käufe, mindestens jedoch zum Händlerpreis. Sie garantieren keinen Verkauf."

L["Counts include spares for an estimated %d%% chance to finish the whole route."] =
	"Die Mengen enthalten Reserven für eine geschätzte %d%% Chance, die gesamte Route abzuschließen." -- mt
L["Restock visit cost"] = "Kosten eines Nachschubbesuchs" -- mt
L["Not counted"] = "Nicht gezählt" -- mt
L["What one trip to buy more reagents is worth, in copper, when a run takes more crafts than planned. It is added to that reagent's purchase price only when it happens. Leave it at zero to count no trip."] =
	"Was ein Besuch zum Nachkaufen von Reagenzien in Kupfer wert ist, wenn ein Lauf mehr Handwerke braucht als geplant. Er wird nur dann zum Kaufpreis des Reagenzes addiert. Bei null wird kein Besuch gezählt." -- mt
L["%s (%s)"] = "%s (%s)"
L["%s profit per craft"] = "%s Gewinn pro Herstellung"
L["%s profit per skill-up"] = "%s Gewinn pro Fertigkeitspunkt"
L["Auction price"] = "Auktionspreis"
L["Auction prices from"] = "Auktionspreise von"
L["Auctionator"] = "Auctionator"

L["Skill %d to %d, %s"] = "Fertigkeit %d bis %d, %s" -- mt
L["Skill %d to %d, %s, at %s"] = "Fertigkeit %d bis %d, %s, an: %s" -- mt
L["%s, uses materials you have"] = "%s, verwendet Materialien aus Euren Taschen" -- mt
L["Unlearned recipe order"] = "Reihenfolge ungelernter Rezepte" -- mt
L["How recipes you have not learned are ordered. Learned recipes keep the selected recipe order."] =
	"Legt die Reihenfolge noch nicht erlernter Rezepte fest. Erlernte Rezepte behalten die gewählte Rezeptreihenfolge." -- mt
L["TSM regional sales per day"] = "Regionale Verkäufe pro Tag laut TSM" -- mt
L["Average sold per auction house in your region, reported by TSM."] =
	"Durchschnittlich verkaufte Menge pro Auktionshaus in Eurer Region, gemeldet von TSM." -- mt

L["Open %s from your spellbook."] = "Öffnet %s über Euer Zauberbuch."

L["Recipes on Shift"] = "Rezepte mit Umschalt" -- mt
L["Show recipes on Shift or always. Off hides reagent details, including route needs."] =
	"Rezepte mit Umschalt oder immer anzeigen. Aus blendet Reagenzdetails einschließlich des Routenbedarfs aus." -- mt
L["Show route needs on item tooltips"] = "Routenbedarf in Gegenstandstooltips anzeigen" -- mt
L["Show how much of an item your tracked routes still need. Turn this off to keep recipe details without the route line."] =
	"Zeigt, wie viel eines Gegenstands Eure verfolgten Routen noch benötigen. Ausschalten, um Rezeptdetails ohne die Routenzeile zu behalten." -- mt

L["Raises yellow and green skill-up chances by 4% of the base chance per Working Overtime rank, for a 20% increase at five ranks. It fits 408 logged crafts at five ranks; the lower ranks are an estimate. This starts off, so chances use the base formula."] =
	"Erhöht die Fertigkeitssteigerungschance bei gelben und grünen Rezepten pro Rang von Working Overtime um 4 % der Grundchance, bei fünf Rängen also um 20 %. Diese Schätzung passt zu 408 protokollierten Herstellungen bei fünf Rängen; die niedrigeren Ränge sind geschätzt. Dies ist anfangs aus, daher nutzen die Chancen die Basisformel." -- mt
L["Craft counts and shopping quantities are estimates. You may need more reagents."] =
	"Herstellungsanzahl und Einkaufsmengen sind Schätzungen. Möglicherweise benötigt Ihr mehr Reagenzien." -- mt
L["Include Working Overtime estimate"] = "Schätzung für Working Overtime einbeziehen" -- mt

L["No trainer of your faction teaches this recipe."] = "Kein Lehrer Eurer Fraktion lehrt dieses Rezept." -- mt
L["%s (level %d)"] = "%s (Stufe %d)" -- mt

L["Highest craft profit"] = "Höchster Gewinn pro Herstellung" -- mt

L["AHDB"] = "AHDB" -- mt

L["Naowh Forever"] = "Naowh Forever" -- mt

L["AHDB, %s"] = "AHDB, %s" -- mt

L["Naowh Forever, %s"] = "Naowh Forever, %s" -- mt

L["Forever Ledger"] = "Forever Ledger" -- mt

L["Forever Ledger, %s"] = "Forever Ledger, %s" -- mt

L["you loot it from creatures, would sell for %s"] = "Ihr plündert es von Kreaturen, Verkaufserlös %s" -- mt

L["you gather it (%s), would sell for %s"] = "Ihr sammelt es (%s), Verkaufserlös %s" -- mt

L["Scan the auction house with AHDB, or visit a vendor, to price reagents."] =
	"Scannt das Auktionshaus mit AHDB oder besucht einen Händler, um Reagenzien zu bepreisen." -- mt

L["Update Naowh Forever's auction data, or visit a vendor, to price reagents."] =
	"Aktualisiert die Auktionsdaten von Naowh Forever oder besucht einen Händler, um Reagenzien zu bepreisen." -- mt

L["Run a full scan in Forever Ledger, or visit a vendor, to price reagents."] =
	"Run a full scan in Forever Ledger, or visit a vendor, to price reagents." -- mt

L["Choose Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger. The chosen price wins; the others fill gaps. Tooltips show the observation's age when known."] =
	"Wählt Auctionator, TradeSkillMaster, AHDB, Naowh Forever oder Forever Ledger. Der gewählte Preis hat Vorrang; die anderen füllen Lücken. Tooltips zeigen das Alter der Beobachtung, wenn bekannt." -- mt

L["Sort recipes in one list, learned first, then unlearned. Highest craft profit includes grey recipes. Default restores categories."] =
	"Sortiert Rezepte in einer Liste, zuerst erlernte, dann nicht erlernte. Höchster Gewinn pro Herstellung umfasst graue Rezepte. Standard stellt Kategorien wieder her." -- mt

L["These reagents have no vendor price. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"Diese Reagenzien haben keinen Händlerpreis. Auktionspreise brauchen Auctionator/TradeSkillMaster, AHDB, Naowh Forever, Forever Ledger." -- mt
L["Select %s in the recipe list first."] = "Wähle zuerst %s in der Rezeptliste aus." -- mt

L["Show reagent search"] = "Reagenziensuche anzeigen"
L["Click Search in the Professions window to find missing reagents. Without Auctionator, each click fills the auction house search box with the next reagent."] =
	"Klicke im Berufsfenster auf Suchen, um fehlende Reagenzien zu finden. Ohne Auctionator trägt jeder Klick das nächste Reagenz in das Suchfeld des Auktionshauses ein."
L["Keep Auctionator shopping lists"] = "Auctionator-Einkaufslisten behalten"
L["Save lists for tracked routes set to Buy reagents and for recipe searches. Turn this off to stop saving lists and keep using Search."] =
	"Speichert Listen für verfolgte Routen mit Reagenzienkauf und für Rezept-Suchen. Deaktiviere dies, um keine Listen mehr zu speichern und die Suche weiter zu nutzen."

L["Price route"] = "Routenpreise abrufen" -- mt
L["Search for missing or old reagent prices using a temporary Auctionator shopping list."] =
	"Ruft fehlende oder veraltete Reagenzienpreise über eine temporäre Auctionator-Einkaufsliste ab." -- mt
L["Price route requires Auctionator."] = "Für Routenpreise wird Auctionator benötigt." -- mt
L["Wait for Auctionator to finish searching."] = "Warte, bis Auctionator die Suche abgeschlossen hat." -- mt
L["No missing or old reagent prices."] = "Alle Reagenzienpreise sind aktuell." -- mt
L["Auctionator could not start the route search."] = "Auctionator konnte die Routensuche nicht starten." -- mt
L["Farm gathered materials in Gathering Guide"] = "Gesammelte Materialien im Gathering Guide farmen" -- mt
L["The list keeps the game's own order while the gamepad interface is on."] =
	"Die Liste behält die eigene Reihenfolge des Spiels, solange die Gamepad-Oberfläche aktiv ist." -- mt


end
FT.embedded.SkillUpForever:Add("SkillUpForever", Component, "Locales/deDE.lua")
