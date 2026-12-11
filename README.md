# ForeverTools – ein Addon für alle unsere Funktionen

**Neu in 1.22.3: Addonpflege vom 11. Dezember.** SkillUp 1.22.2, privater ForeverCore 1.18.9, BigWigs 430.1 und BigWigs-Forever 12.1.1 integriert. Das Raidpaket enthält jetzt Dateien für Tiefengrabhügel und Hyjal; Timer sind laut Original noch in Arbeit, einzelne Begegnungen noch Platzhalter. Der Paketlader berücksichtigt Forever als Camelot/Mainline und lädt die richtige Sprache. Dadurch sind Aura-Warnungen enthalten; Retail-Inhaltspakete und Classic-Plugins werden nicht mehr registriert. Lokale Einstellungen und Anpassungen bleiben erhalten. Nach Installation WoW vollständig neu starten.

**Neu in 1.22.2: Addonpflege vom 10. Dezember.** Attune 16001-51, Disenchantry 1.3.7, BigWigs v430, ForeverCore 1.18.8 und Lerndaten aus What's Training 12.0.0 integriert; Kartendaten gegen Leatrix Maps 1.60.41 geprüft. BigWigs-Forever v12.1.0 ist eingebaut, enthält derzeit aber nur ein erstes Onyxia-Modul, keine Tiefengrabhügel-/Hyjal-Bossskripte. Questmarkierungen vermeiden doppelte Plaketten- und unnötige Tooltipabfragen. Lokale Anpassungen erhalten. Nach Installation WoW vollständig neu starten, damit neue Lua-Dateien geladen werden.

**Neu in 1.22.1: Charakterauswahl korrigiert.** Die Profilzuordnung verwendet die Charakter-GUID und funktioniert auch bei verborgenem Realmnamen. Die Auswahl zeigt den vollständigen Forever-Namen und verwendet einen WoW-Pfeil statt eines nicht darstellbaren Schriftzeichens. Eine leere Auswahlliste lässt sich nicht mehr öffnen. Bestehende Name-Realm-Profile werden bei lesbarer Zuordnung übernommen. Nach Installation /reload eingeben.

**Neu in 1.22.0: Charakterprofile.** Modulschalter und ForeverTools-Optionen werden getrennt nach Charakter und Realm gespeichert. Beim Login wird das passende Profil automatisch geladen. Oben im /ad-Menü zeigt ein Dropdown den Charakter; andere bereits erfasste Profile lassen sich dort bearbeiten, ohne die aktuell laufenden Tools zu verändern. Jeder Charakter erscheint nach seinem ersten Login mit dieser Version. Bestehende Einstellungen werden als Ausgangspunkt übernommen. Nach Installation /reload eingeben.

**Neu in 1.21.1: Sammelberufe und Würfelzähler.** Kräuter und Erzvorkommen leuchten passend zu den erlernten Berufen; kürschnereifähige Leichen werden für Kürschner ebenfalls markiert. Eigene Option unter /ad → Quest-Gegner. Würfeln zeigt kleine Zahlen direkt links neben Bedarf und Gier im originalen WoW-Beutewurf; das separate Fenster entfällt. Unlesbare oder mehrdeutige Wurfdaten werden mit ? angezeigt. Nach Installation WoW einmal vollständig neu starten.

**Neu in 1.21.0: Würfeln.** Zeigt bei Gruppenbeute je Gegenstand die Anzahl der Bedarf- und Gier-Würfe. Das Fenster erscheint automatisch, ist verschiebbar und behält beendete Würfe 30 Sekunden. Öffnen: /ftwuerfeln oder /ad → Würfeln. Vorschau: /ftwuerfeln test. Nach der ersten Installation WoW vollständig neu starten.

**Neu in 1.20.10: Addonpflege vom 7. Dezember.** SkillUp 1.21.1 mit privatem ForeverCore 1.18.4, Disenchantry 1.3.5, Nova Instance Tracker 2.38, BigWigs v429.3 und Simple Scrolling Loot 0.9.0 integriert. Die optionale Working-Overtime-Schätzung nutzt jetzt einen Multiplikator: bei fünf Punkten Grundchance × 1,20. Aktivieren: `/ftskillup` → „Schätzung für Working Overtime einbeziehen“. Lokale Anpassungen erhalten. Nach Installation WoW vollständig neu starten, damit neue Lua-Dateien geladen werden.

**Neu in 1.20.9: PallyPower-Synchronisierung.** Kurznamen aus Addonnachrichten werden eindeutig dem vollständigen Forever-Gruppennamen zugeordnet. Klassen-, Spieler- und Aurazuweisungen sowie PallyPower-Freigaben mit Zusatzdaten werden erkannt. Nach Installation `/reload` eingeben und im Zuweisungsfenster **Aktualisieren** drücken. Ein Test zwischen zwei echten Spielclients steht noch aus.

**Neu in 1.20.8: Addonpflege vom 3. Dezember.** Attune 16001-50, Disenchantry 1.3.4, Nova Instance Tracker 2.35 und SkillUp 1.18.0 mit privatem ForeverCore 1.17.9 integriert. GTFO-Forever-Daten gegen 6.12.5 und Kartendaten gegen Leatrix Maps 1.60.39 aktualisiert. Lokale Anpassungen erhalten. Nach Installation WoW einmal vollständig neu starten, damit neue Lua-Dateien geladen werden.

**Neu in 1.20.7: Native Buffcheck-Anzeige.** Der Client übernimmt die Zuordnung aktiver Buffs und den Countdown über native AuraContainer. Dadurch können gesperrte Raid-/Schlachtfeldbuffs direkt dargestellt werden, ohne dass Lua ihren Zustand auslesen muss. Die bisherige Anzeige bleibt als Ersatz erhalten. Schlafsack-Ausblendung auf Höchststufe bleibt erhalten. Nach Installation außerhalb des Kampfes `/reload` eingeben. Diagnose bei Problemen: `/ftbuff debug`.

**Neu in 1.20.6: Buffcheck im Raid und Schlafsack.** Lesbare Buffs werden auch hinter verdeckten Auraeinträgen erkannt; zusätzliche Namens-, Zauber-ID- und Legacyabfragen werden genutzt. Gesperrte Buffdaten zeigen keinen alten Fehlstatus mehr rot an. Bestätigte eigene Paladinsegen können als Schätzung (`~`) übernommen werden. Vollständig gesperrte Buffs ohne positiven Stand bleiben unbekannt. Der Schlafsack-Eintrag verschwindet auf Höchststufe automatisch, auch bei aktivem Bonus. Nach Installation außerhalb des Kampfes `/reload` eingeben.

**Neu in 1.20.5: Aktive Paladinaura anzeigen.** Ohne Aura-Zuweisung zeigt die Leiste die tatsächlich aktive Aura. Native Auraleistendaten erkennen Ein-/Ausschalten und Aurawechsel unabhängig von gesperrten Buffabfragen. Explizite Zuweisungen bleiben erhalten; unterschiedliche Ränge derselben Aura zählen als aktiv. Nach Installation außerhalb des Kampfes `/reload` eingeben.

**Neu in 1.20.4: Paladin im Schlachtfeld.** Bestätigte eigene Segen, Siegel und Zorn werden auch bei gesperrten Auraabfragen gemerkt. Die Restzeit aus dem Zaubererfolg ist mit `~` als Schätzung gekennzeichnet. Fehlgeschlagene Zauber erzeugen keine Timer; Tod und wieder lesbare Auradaten korrigieren die Erinnerung. Bereits verdeckte Buffs ohne vorherige Beobachtung lassen sich nicht nachträglich auslesen. Nach `/reload` einmal neu buffen. Die integrierten Addon-Versionen wurden erneut geprüft.

**Neu in 1.20.3: Paladin-Raidkorrektur.** Eigene Buffs werden im Raid über die Spielerkennung gelesen. Gezielte Segensabfragen und der Forever-Auraadapter erkennen lesbare Buffs trotz verdeckter Raid-Auren; verdeckte Einzelplätze brechen die Suche nicht mehr ab. Tatsächlich gesperrte Werte bleiben unbekannt. Attune 16001-46, Disenchantry 1.3.2, BigWigs v429.1, Lerndaten 11.4.11 und SkillUp 1.15.4 mit privatem ForeverCore 1.17.7 integriert. Nach Installation außerhalb des Kampfes `/reload` eingeben.

**Neu in 1.20.2: Addonpflege.** Attune 16001-45, Disenchantry 1.3.0, BigWigs v428.4, Nova 2.34, Lerndaten 11.4.9, ManaRise 1.12.41 und SkillUp 1.14.26 mit privatem ForeverCore 1.17.3 integriert. Kartendaten gegen Leatrix Maps 1.60.36 geprüft (inhaltlich unverändert). Lokale Fenster-, Preis-, Namensraum- und Kampfabsicherungen erhalten. Nach diesem Update WoW einmal vollständig neu starten, damit neue Lua-Dateien eingelesen werden.

**Fehlerkorrektur in 1.20.1:** Native Karten-, Atlas- und Tooltipabfragen der eingebetteten Addons laufen wieder im Client-Namensraum. Das behebt die protokollierte Vector2DMixin-/ColorMixin-Fehlerflut in SkillUp und ManaRise. Disenchantry verankert seinen Auktionsreiter nicht mehr an sich selbst; unsere Kartenpins werden erst nach Kampfende neu aufgebaut. Nach Installation außerhalb des Kampfes `/reload` eingeben.

**Neu in 1.20.0: ManaRise 1.12.29 integriert.** Zaubersymbole zeigen Mana, Wut, Energie und Fokus als Füllung. Einstellungen: `/ftmr`; Vorschau: `/ftmr test`, beenden mit `/ftmr test stop`. Ein-/Ausschalten über `/ad → ManaRise`. Deutsche Texte, Profile und Originalstile erhalten; verborgene Werte zusätzlich abgesichert. Zur ersten Aktivierung WoW vollständig neu starten. Analyse: [ManaRise-Analyse.md](ManaRise-Analyse.md).

**Neu in 1.19.0: SkillUp Forever 1.14.5 integriert.** Skillchancen, Rezeptkosten, Lernrouten, Einkaufslisten und Buffansichten direkt im Berufsfenster. Einstellungen: `/ftskillup`; Einkaufsliste: `/ftskillup shopping`. Neue Preisquelle „ForeverTools“ nutzt unsere gespeicherten Auktionsscans. Unser bisheriger Berufsplaner bleibt erhalten. Nach Installation außerhalb des Kampfes `/reload` eingeben; falls die neuen Dateien noch fehlen, WoW neu starten. Analyse: [SkillUp-Forever-Analyse.md](SkillUp-Forever-Analyse.md).

**Neu in 1.18.0: Simple Scrolling Loot 0.8.0 integriert.** Eigene Beute mit Symbolen, Qualitätsfarben und Mengen. Einstellungen: `/ftloot` oder `/ad → Beuteanzeige`; Vorschau: `/ftloot test`. Position: `/ftloot unlock`, danach `/ftloot lock`. Geldbeute bei Bedarf in den Originaleinstellungen (englisch) einschalten. Außerdem Attune 16001-43 und die Forever-Warnliste aus GTFO 6.12.4 übernommen. Nach Installation außerhalb des Kampfes `/reload` eingeben. Analyse: [Simple-Scrolling-Loot-Analyse.md](Simple-Scrolling-Loot-Analyse.md).

**Neu in 1.17.1: Addonpflege für den neuen Forever-Clientbuild 70959.** Attune 16001-42, Disenchantry 1.2.7 und Kartendaten 1.60.32 integriert. Alle installierten Einzeladdons und integrierten Komponenten geprüft; lokale Anpassungen erhalten. Nach Installation außerhalb des Kampfes `/reload` eingeben. Details: [Addon-Pruefung-2026-11-18.md](Addon-Pruefung-2026-11-18.md).

**Neu in 1.17.0: Questreste automatisch verkaufen.** Beim Händler verkauft ForeverTools eindeutig zugeordnete, verkaufbare Questgegenstände bereits abgegebener Quests. Aktive, offene und wiederholbare Quests sowie Queststarter bleiben geschützt. Schalter: `/ad → Händler & Taschen`. Vorschau ohne Verkauf: `/ftquestreste`. Benötigt das geladene Questie; unbekannte oder unverkäufliche Items bleiben in der Tasche. Nach Installation `/reload` eingeben.

**Neu in 1.16.16: Lua-Kampffehler behoben.** BigWigs greift bei Namensplaketten und Zielwechseln nicht mehr mit geschützten Gegnerkennungen auf seine Tabellen zu. Der Fehler ist im Spielprotokoll vom 16.11.2026 belegt. Disenchantry 1.2.6 integriert, eigene Anpassungen erhalten. Nach Installation außerhalb des Kampfes `/reload` eingeben.

**Neu in 1.16.15: Addonpflege.** Lerndaten 11.4.8 integriert und QuestieTrace auf 1.12.0 aktualisiert. Alle installierten und integrierten Addons erneut geprüft; lokale Anpassungen erhalten. Nach dem Update `/reload` eingeben. Details: [Addon-Pruefung-2026-11-16.md](Addon-Pruefung-2026-11-16.md).

**Neu in 1.16.14: Addonpflege.** Attune 16001-41, Disenchantry 1.2.5 und Lerndaten 11.4.7 integriert. Materialanzeige beim Entzaubern pro Charakter gespeichert, bestehende Einstellungen übernommen. Alle installierten Einzeladdons und integrierten Komponenten geprüft. Nach dem Update `/reload` eingeben. Details: [Addon-Pruefung-2026-11-14.md](Addon-Pruefung-2026-11-14.md).

**Neu in 1.16.13: Addonpflege.** Attune 16001-40, BigWigs v427.9, Nova 2.32, Disenchantry 1.2.4, Lerndaten 11.4.3 und Kartendaten 1.60.31 integriert. Unsere Fenster-, Kampf- und Menüanpassungen bleiben erhalten. Nach dem Update `/reload` eingeben. Details: [Addon-Pruefung-2026-11-12.md](Addon-Pruefung-2026-11-12.md).

**Neu in 1.16.12: Minimap-Button.** Das Schmiede-Symbol hängt direkt am linken Minimap-Rand und trägt einen runden Rahmen wie beim Dungeon Journal. Nach dem Update `/reload` eingeben.

**Neu in 1.16.11: Attune aktualisiert.** Die integrierte Forever-Version steigt auf 16001-39: abschaltbare Sounds, ausblendbare Kategorien, VC/DM-Namenswahl und korrigierte Dungeon-Questketten. Suche und Navigation bleiben erhalten. Nach dem Update `/reload` eingeben.

**Neu in 1.16.10: Paladinfenster im Kampf öffnen.** Das Zahnrad an der Paladinleiste schaltet die Zuweisungsansicht auch im Kampf um. „Optionen“ öffnet/schließt die Detailansicht; X und Escape schließen weiter. Die Fenster werden vorab vorbereitet, Buffziele und Zuweisungen bleiben im Kampf geschützt. Nach Installation außerhalb des Kampfes `/reload` eingeben.

**Neu in 1.16.9: Weniger Hintergrundarbeit.** Alle 21 ForeverTools-Module auf weitere Verbesserungen geprüft. Questmarkierungen prüfen alle 0,5 Sekunden; neue Plaketten und Questereignisse reagieren sofort. Die schnellen Threat-Plates-Updates bleiben erhalten. Bankaufnahme, Material-Tooltips, Berufsscans, Auktionsscans und Karten vermeiden doppelte Arbeit. Nach dem Update `/reload` eingeben. Einzelheiten: [Verbesserungen-2026-11-09.md](Verbesserungen-2026-11-09.md).

**Bank unterwegs:** Ein **Bank**-Button im kombinierten Blizzard-Rucksack öffnet den gespeicherten Bankinhalt mit Symbolen, Stapelmengen und Suche. Nach `/reload` einmal die Bank besuchen, danach ist die Ansicht auch unterwegs über den Button oder `/ftbank` verfügbar. Der letzte Stand wird pro Charakter gespeichert.

**Berufsplaner:** `/ftberufe` zeigt Herstellungsmengen aus Taschen und gespeicherter Bank, fehlende Rezepte mit Quelle sowie einen Skillvorschlag. Zum Start Bank und jeden Herstellberuf öffnen, dann „Neu scannen“. Maus über einem Rezept zeigt Materialien und Fehlmengen. Im Skillplan werden gemeinsame Materialien verrechnet; „bestenfalls“ ist wegen zufälliger Skillpunkte keine Garantie. Bedienung und Grenzen stehen in `ForeverTools/README.md`.

**Neu in 1.16.8: Attune aktualisiert.** Die integrierte Forever-Version steigt von 16001-34 auf 16001-38: Charakterfortschritt, „Attune: Next“, ausblendbare Ketten und ergänzte RoL-Voraussetzungen. Der neue Fenster- und Ereignisablauf wird beim Modulwechsel berücksichtigt. Nach dem Update `/reload` eingeben.

**Neu in 1.16.7: Update-Helfer repariert.** Die Dateiprüfung berücksichtigt nun alle enthaltenen Addondateien, einschließlich BigWigs-Schriften und `!Options.lua`. Betroffene alte Helfer müssen einmalig ersetzt und neu gestartet werden; anschließend kann wieder der Ingame-Update-Button verwendet werden. Der vollständige echte Release-Katalog wird jetzt zusätzlich im PowerShell-Test installiert und geprüft.

**Neu in 1.16.6: Threat-Plates-Kampffehler korrigiert.** Die Lebensfüllung verwendet einen eigenen Anzeigebalken. Dadurch werden die Blizzard-TextStatusBar-Aufrufe vermieden, die in Version 1.16.5 beim Kampf Fehler mit geschützten Zahlen auslösen konnten. Nach dem Update `/reload` eingeben. Prüfung: 336 automatisierte Tests einschließlich des nachgestellten Fehlerpfads; die Bestätigung im betroffenen Spielclient steht noch aus.

**Neu in 1.16.5: Lebensbalken und Journal-Button.** Threat Plates synchronisiert Lebenswert und Maximum zusätzlich direkt mit dem nativen Balken, damit ungefüllte NPC- und Spielerbalken aktualisiert werden. Das Schmiede-Symbol sitzt weiter links; der vorhandene DungeonJournal-Button wird nach dem Laden über der Minimap gehalten. Nach dem Update `/reload` eingeben. Prüfung: 335 automatisierte Tests bestanden; die Anzeige beim betroffenen Freund muss im Spiel bestätigt werden.

**Neu in 1.16.2: Erfahrungsleiste und korrigierter Addonstart.** Im Schmiede-Schnellmenü auf **Erfahrungsleiste** klicken oder `/ftxp show` eingeben. Enthalten sind XP, Erholung, fertige Quest-XP, XP/h, Levelprognose und Spielzeiten. Einstellungen unter `/ad → Erfahrungsleiste`. Eine aktive EasyExperienceBar-Einzelversion wird nach Übernahme der Anzeigeeinstellungen für den Charakter deaktiviert; nach dem Hinweis nochmals `/reload` eingeben. Danach kann der Originalordner entfernt werden.

Nicht unterstützte klassische Auktionsereignisse stoppen den Addonstart nicht mehr. Modulhäkchen, nachfolgende Module und Schmiede-Symbol werden wieder eingerichtet. Ein einzelner Modulfehler blockiert die übrigen Module nicht mehr. Die klassische Auktionssuche bleibt auf Clients ohne passende API nicht verfügbar. Prüfung: 331 Tests; die Startkorrektur wurde zusätzlich im Spiel bestätigt.

**Neu in 1.15.0: BigWigs und Nova Instance Tracker sind vollständig eingebaut.** Öffnen über das Schmiede-Schnellmenü oder `/ad → BigWigs / Nova Instance Tracker → Optionen`. Direktbefehle: `/ftbw` für BigWigs-Einstellungen, `/ftnit` für den Instanzverlauf und `/ftnit options` für Nova-Einstellungen. Auch `/bw` und `/nit` bleiben nach der Umstellung verfügbar. Die beiden Modulschalter werden mit `/reload` übernommen.

Beim ersten Laden werden Einstellungen und Verlauf aus aktiven Einzelversionen kopiert. Die alten Addons werden für den aktuellen Charakter deaktiviert; nach dem Hinweis **nochmals `/reload`** eingeben. Ihre Ordner und Originaldaten bleiben als Sicherung erhalten. Alle Laufzeitdateien und Medien liegen in ForeverTools. BigWigs übernimmt den vorhandenen Umfang von v427.8 einschließlich der installierten Bossmodule; ein Classic-/Forever-Bosspaket war bisher nicht installiert und wird dadurch nicht ergänzt. Nova 2.31 behält seine Forever-Erkennung und Instanzlimits. Darstellung und Bosswarnungen im Spiel müssen noch geprüft werden.

**Neu in 1.14.1: Schnellmenü am Schmiede-Symbol.** Linksklick auf den ForeverTools-Minimapbutton öffnet **Attune** und **Disenchantry**. Dort öffnet Linksklick die Funktion, Rechtsklick deren Einstellungen. **Module verwalten**, Rechtsklick auf das Schmiede-Symbol oder `/ad` öffnet die bisherige Modulübersicht. Abgeschaltete Module sind im Schnellmenü ausgegraut. Escape schließt das Schnellmenü. MinimapButtonButton wird dafür nicht benötigt. Nach dem Update `/reload` eingeben.

**Neu in 1.14.0: Attune ist eigenständig integriert.** `/ftattune` oder `/ad → Attune: Freischaltungen und Questketten → Optionen` öffnet Freischaltungen, Dungeon- und Klassenquests mit Fortschritt, Karten und Belohnungen. Das separate Attune ist nicht erforderlich. Eine aktive Einzelversion wird nach einmaliger Datenübernahme für den aktuellen Charakter deaktiviert; nach dem Hinweis nochmals `/reload` eingeben. Details und Rechtehinweise: [Attune-Analyse.md](Attune-Analyse.md).

**Neu in 1.13.0:** Die Lernübersicht ist aus dem Zauber-/Berufsbuch erreichbar, berücksichtigt Rufpreise und setzt Lehrer-Kartenpunkte. Grimoires werden pro Begleiterfamilie erkannt. Disenchantry erhält ein eigenes, optionales Minimapsymbol: `/ad → Entzaubern: Disenchantry → Optionen → Eigenes Disenchantry-Minimapsymbol anzeigen`. Nach dem Update `/reload` eingeben.

**Neu in 1.12.0: Disenchantry ist integriert.** Öffnen über `/ad → Entzaubern: Disenchantry → Optionen` oder `/ftde`. Enthalten sind Gegenstandsauswahl, Schutzfilter, Sperrlisten, Materialprognosen, Hauptfenster, Kompaktleiste, Tastenkürzel und Statistik. Preise kommen zuerst aus unserem Auktionsscan; ein separates Disenchantry oder Auctionator wird nicht benötigt. Nach dem Update `/reload` eingeben. Eine aktive alte Disenchantry-Einzelversion wird nach Übernahme ihrer Einstellungen für den aktuellen Charakter deaktiviert; nach dem entsprechenden Hinweis nochmals `/reload` eingeben.

**Neu in 1.11.0: „Was kann ich lernen?“** Die Lernübersicht nach dem Vorbild von What's Training ist direkt integriert: `/ad → Was kann ich lernen? → Optionen → Lernübersicht öffnen` oder `/ftlernen`. Vier Ansichten zeigen Klassenzauber, Waffenmeister, Begleiter und Berufsrezepte. Dazu kommen nächste Ränge, Voraussetzungen, Grundpreise, Suche, Ausblenden per Umschalt-Klick und Hinweise bei Stufenaufstieg. Ein separates What's Training ist nicht nötig. Nach dem Update `/reload` eingeben.

**Neu in 1.10.0: Auktionshaus erweitert – ohne separates Auctionator.** Unter `/ad → Auktionshaus → Optionen` stehen jetzt **Kaufen**, **Verkaufen**, **Eigene Auktionen**, **Einkaufslisten** und **Verlauf** bereit. Käufe und Abbrüche laden das Angebot erneut und verlangen eine Bestätigung. Verkaufsansicht mit Stückpreis, Stapelgröße, Stapelanzahl, Konkurrenzvergleich und Mehrfach-Einstellen. Eigene Auktionen lassen sich über alle Seiten auf Unterbietungen prüfen. Dazu kommen benannte Listen, Suchfilter, Text-Import/Export, Such- und Preisverlauf sowie Materialkosten und Gewinnschätzung für das ausgewählte Berufsrezept. Nach dem Update `/reload` eingeben.

**Neu in 1.9.0: Eigenes Auktionshaus-Modul ohne Auctionator.** Unter `/ad → Auktionshaus → Optionen` das Fenster öffnen oder beim Auktionator auf **FT Auktionshaus** klicken. Vollscan starten, danach Stückpreis und Verkaufsvorschlag im Gegenstands-Tooltip lesen. Namen eingeben, zur Einkaufsliste hinzufügen und per Klick suchen. Kaufen und Einstellen erfolgen über das normale Spielfenster. Nach dem Update `/reload` eingeben. Das alte Auctionator ist nicht erforderlich und kann in der Addon-Auswahl deaktiviert werden.

Für **WoW Forever 1.60.1.70425 / Interface 16001**. Alle Funktionen liegen im einzigen Addon-Ordner **ForeverTools**: Händler & Taschen, Quests, Materialien, Paladin, GTFO, Threat Plates, Decursive, **Anti Fett Finger**, **Auto Rank** und **Karten**. Jedes Modul ist in der gemeinsamen Übersicht einzeln schaltbar.

**[HTML-Anleitung herunterladen](https://github.com/BP1904/ForeverTools/releases/latest/download/Anleitung.html)** – im Browser öffnen oder direkt an Freunde weitergeben. Die Quelldatei liegt unter [Anleitung.html](Anleitung.html).

## Für Freunde: einmal einrichten

1. **[ForeverTools.zip herunterladen](https://github.com/BP1904/ForeverTools/releases/latest/download/ForeverTools.zip)** und öffnen.
2. Den darin enthaltenen Ordner **ForeverTools** nach **`Interface\AddOns`** ziehen.
3. WoW vollständig neu starten und **ForeverTools** aktivieren. Fertig.

Die Datei liegt danach direkt unter `Interface\AddOns\ForeverTools\ForeverTools.toc`. Das fertige Paket enthält keinen zusätzlichen `ForeverTools-main`-Ordner. Menü: **`/ad`**, **`/forevertools`** oder das Schmiede-Symbol an der Minimap. Separate Installationen von Anti Fett Finger und Auto Rank sind nicht erforderlich.

## Ein Update aktualisiert alles

**Neu in 1.8.4:** Menethil und alle anderen Flugpunkte werden für beide Fraktionen angezeigt. Die Karte lässt sich durch Ziehen an der oberen Titelleiste verschieben; die Position wird gespeichert. Nach dem Update **`/reload`** eingeben.

**Seit 1.8.3:** Flugpunkte erscheinen nur auf einzelnen Gebietskarten. Horde-Flugpunkte sind rot, Allianz-Flugpunkte blau. Nach dem Update **`/reload`** eingeben.

**Seit 1.8.2:** Gebietsstufen erscheinen nur beim Darüberfahren direkt neben dem Gebietsnamen oben. Flugpunkte verwenden jetzt die native Kartenverwaltung und zusätzlich die aktuellen Clientdaten. Nach dem Update **`/reload`** eingeben.

**Seit 1.8.1:** Ein Fehler beim ersten Laden der Karte ist behoben. Flugpunkte und Gebietsstufen aktualisieren sich unabhängig von der Kartenaufdeckung. Auf der Kontinentkarte erscheinen jetzt ebenfalls Flugpunkte sowie die Stufen der einzelnen Gebiete. Nach dem Update **`/reload`** eingeben.

**Seit 1.8.0:** Kartenfunktionen im Leatrix-Stil sind integriert: **`/ad → Karten: Leatrix-Stil → Optionen`**. Unerforschte Bereiche werden blau aufgedeckt; Instanzen, Flugpunkte und Reiseorte erhalten Symbole. Dazu kommen Koordinaten und Gebietsstufen. Karte an der **oberen Titelleiste** verschieben; Größe und Position über die Aktionen ändern bzw. zurücksetzen. Eine aktive Leatrix-Maps-Einzelversion hat Vorrang. Nach dem Update genügt **`/reload`**.

**Seit 1.7.4:** Der Update-Helfer wird nicht mehr durch unbestätigte Windows-Meldungen angehalten. `Update.cmd` prüft den tatsächlichen Start, erkennt bereits laufende ältere Helfer und zeigt Startfehler an. Protokolle liegen lokal unter `%LOCALAPPDATA%\ForeverTools` im Unterordner des Spielclients.

**Seit 1.7.3:** Das Funkeln der Quest-Gegner wurde entfernt. Ausrufezeichen, Fortschrittszähler und das Funkeln der Sammelobjekte bleiben erhalten.

**Seit 1.7.2:** Update-Aufträge bleiben beim verspäteten Start oder Neustart des Windows-Helfers erhalten. Im Spiel erscheint ein Hinweis auf die Windows-Fertigmeldung und den zweiten `/reload`.

**Seit 1.7.0:** Quest-Gegner erhalten ein gelbes Questzeichen mit kompaktem Fortschritt wie **2/7** über dem Namen. Quest-Sammelobjekte können funkeln und zeigen den Zähler beim Darüberfahren im Tooltip. Einstellungen: **`/ad → Quest-Gegner → Optionen`**. Die Funkeloption passt Umrandungen und bei Bedarf die Partikeldichte an; vorherige Werte werden beim Abschalten wiederhergestellt. Nach dem ersten Update einmal WoW vollständig neu starten.

**Jägermunition:** Unter `/ad → Händler & Taschen → Optionen` ist „Jäger: Köcher / Munitionsbeutel auffüllen“ standardmäßig aktiv. Beim Öffnen eines passenden Händlers kauft das Addon die beste Munition für eure Stufe und angelegte Fernkampfwaffe: Pfeile für Bogen/Armbrust, Kugeln für Schusswaffen. Es füllt nur den verfügbaren Platz im passenden Köcher/Munitionsbeutel und berücksichtigt Gold und Händlervorrat. Ohne passenden Beutel wird nichts gekauft. **Umschalt beim Öffnen des Händlers gedrückt halten**, um den Munitionskauf einmal auszusetzen.

**Einmal nach der Installation `Update.cmd` im ForeverTools-Ordner doppelklicken.** Dadurch wird der Helfer gestartet und für die automatische Ausführung bei eurer Windows-Anmeldung eingerichtet. Das muss nach einem Neustart nicht wiederholt werden. Er läuft unsichtbar im Hintergrund; sein Symbol findet ihr neben der Windows-Uhr. Keine Ordnerauswahl und kein offenes Helferfenster nötig.

Danach im Spiel einfach **`/ad → Update`** drücken – ohne zusätzlichen Bestätigungsdialog. Der Button speichert den Update-Auftrag und lädt die Oberfläche neu. Der Hintergrundhelfer lädt alle Module gemeinsam. Sobald Windows **„Update fertig“** meldet, im Spiel **`/reload`** eingeben. Dieser zweite Reload bleibt notwendig, damit WoW die heruntergeladenen Dateien einliest. WoW selbst darf keine Dateien herunterladen oder Windows-Programme starten. Die Menü-Fußzeile zeigt den zuletzt geprüften GitHub-Stand.

Windows PowerShell 5.1 und Internetzugriff auf GitHub reichen aus; kein Python, Git oder GitHub-Account nötig. Erfolg oder Fehler erscheinen als Windows-Hinweis neben der Uhr und im lokalen Protokoll. Die Hinweise müssen nicht bestätigt werden. Falls Windows die Hinweise unterdrückt, lässt sich der Stand nach `/reload` im Addon-Menü prüfen. Rechtsklick auf das ForeverTools-Symbol neben der Windows-Uhr bietet **„Autostart ausschalten und beenden“**. Es wird ausschließlich eine Verknüpfung im Autostartordner des aktuellen Windows-Benutzers angelegt. Ohne offenen Update-Auftrag wird nichts heruntergeladen. Erledigte Aufträge merkt sich der Helfer lokal unter `%LOCALAPPDATA%\ForeverTools`; beim Neustart holt er offene Aufträge nach. Die bisherige `ForeverTools-Updater.cmd` im Quellcode-Download kann die Einrichtung ebenfalls vornehmen.

**Falls der alte Updater festhängt:** Das aktuelle ZIP über den installierten ForeverTools-Ordner kopieren. Eine noch offene Windows-Meldung des alten Helfers bestätigen und ihn über sein Symbol neben der Windows-Uhr mit **„Update-Helfer beenden“** schließen (alternativ Windows neu starten) und **`Update.cmd`** im installierten Ordner starten. Danach im Spiel Update anklicken, die Windows-Fertigmeldung abwarten und `/reload` eingeben.

## Übergang von den alten Einzeladdons

Bei bereits aktivierten Einzelversionen übernimmt ForeverTools beim nächsten Laden ihre Einstellungen für den aktuellen Charakter, einschließlich Schalter, Buttonposition und Auto-Rank-Verlauf. In dieser Sitzung wird die bereits geladene Funktion weiterverwendet, damit keine doppelten Tastensperren oder Leistenänderungen entstehen. Die jeweilige alte Einzelversion wird für diesen Charakter deaktiviert; ab dem folgenden `/reload` verwendet ForeverTools seine eingebauten Funktionen. Andere Charaktere werden bei ihrem nächsten Login einzeln umgestellt.

Die ursprünglichen Ordner und SavedVariables werden dabei nicht gelöscht. Bereits manuell deaktivierte Einzelversionen werden nicht geladen und können ihre alten Einstellungen nicht automatisch übergeben. Für deren Übernahme einmal die betreffende Einzelversion zusammen mit ForeverTools aktivieren und neu laden. Nur **ForeverTools** muss danach aktiv bleiben.

Wer eine ältere Version installiert hat, erhält `Update.cmd` auch über den bisherigen Updater oder durch Überkopieren des fertigen ZIP-Pakets.

## Für die Entwicklung

Alle neuen Funktionen als Module unter `ForeverTools/Modules` bzw. als interne Komponenten unter `ForeverTools/Features` ergänzen und in beiden TOC-Dateien eintragen. Menüeinträge über `FT:RegisterModule` registrieren. `addons.json` enthält dauerhaft nur **ForeverTools**. `python tools/build_catalog.py` erstellt dessen vollständige Dateiliste mit SHA-256-Prüfsummen. Separate Addon-Ordner werden vom Katalogbau und aktuellen Updater abgelehnt.

Vor jedem Push nach `main`: Tests ausführen und mit `python tools/build_release.py` Katalog und fertiges Paket bauen. Das ZIP unter `.tools/releases/ForeverTools.zip` als Release-Datei **ForeverTools.zip** veröffentlichen. Für Freunde ausschließlich den oben verlinkten fertigen Download teilen, nicht GitHubs automatisch erzeugten Quellcode-Download.

`main` ist der gemeinsame Update-Kanal. Der Updater lädt einen festen Commit, prüft alle Dateien vor dem Kopieren und sichert überschriebene Dateien für die Wiederherstellung bei Kopierfehlern. Der interne Helfer wird mitkopiert und beim nächsten manuellen Start verwendet. Heruntergeladene Programme werden während des Updates nicht gestartet. Andere Addons und Spieleinstellungen bleiben erhalten; eigene Änderungen innerhalb von ForeverTools können überschrieben werden. Veraltete Dateien werden nicht automatisch gelöscht.

Der lokale Ordner `AddOns` mit fremden Referenzaddons, alte lokale Einzelversionen, ZIP-Dateien und `.tools` werden nicht veröffentlicht. Einstellungen oder Kontodaten werden nicht zu GitHub hochgeladen.

Tests: `python -m unittest discover -s tests` (Lupa mit Lua 5.1 in `.tools`). Updater-Tests: `powershell -NoProfile -ExecutionPolicy Bypass -File tests/test_updater.ps1`.
