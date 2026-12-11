# Addonprüfung vom 11. Dezember 2026

## Installierte Updates

**ForeverTools 1.22.3 ist im tatsächlichen Spielordner installiert.** 136 geänderte Dateien wurden kopiert; anschließend wurden alle 1.164 Addondateien mit der lokalen Quelle verglichen. Lokale Integrationen und Einstellungen bleiben erhalten.

| Integrierter Bestandteil | Bisher | Jetzt | Wesentliche Änderungen |
|---|---|---|---|
| [SkillUp](https://github.com/cjber/skillup-forever/releases/tag/v1.22.2) | 1.21.1 | 1.22.2 | Korrigierte Neuplanung, Berücksichtigung vorhandener Zwischenmaterialien, aktuelle QuestieDB-Schnittstelle, Verbesserungen bei Rezeptquellen und Einkaufslisten. |
| [Privater ForeverCore](https://github.com/cjber/forever-core/releases/tag/v1.18.9) | 1.18.8 | 1.18.9 | Korrekturen an Berufsfenstern und deren Darstellung. |
| [BigWigs](https://github.com/BigWigsMods/BigWigs/releases/tag/v430.1) | 430 | 430.1 | Forever-Schwierigkeitszuordnung, Balken und Sprachregistrierung korrigiert. |
| [BigWigs Forever](https://github.com/BigWigsMods/BigWigs_Forever/releases/tag/v12.1.1) | 12.1.0 | 12.1.1 | Jetzt Bossdateien für Tiefengrabhügel, Hyjal und Onyxia enthalten. |

Das Forever-Raidpaket enthält jetzt acht Bossmodule für Tiefengrabhügel, 13 für Hyjal und eines für Onyxia. **Der Funktionsumfang ist noch im Aufbau:** Einige Module enthalten Platzhalter, etwa Sonya Darkhollow; die Autoren arbeiten weiter an den Timern. Das Vorhandensein einer Bossdatei bedeutet daher noch keine vollständigen Warnungen.

## Korrekturen der Integration und Leistung

Der BigWigs-Importer berücksichtigt jetzt die tatsächliche Forever-Zuordnung der Quelldateien. Dadurch werden die vorgesehenen Aura-Funktionen geladen. Unpassende Retail-Raidpakete werden nicht mehr registriert: fünf passende Pakete statt zuvor 14. Bereits vorhandene, nun ungenutzte Dateien wurden nicht gelöscht.

Sprachdateien werden zusätzlich auf die gewählte Spielsprache begrenzt. Das verhindert Fehler durch die neuen, ursprünglich ungeschützten Übersetzungsdateien. Deutscher und englischer Start sowie das Laden der neuen Raidmodule wurden geprüft. Vorhandene lokale Anpassungen und Schutzabfragen wurden beim Abgleich mit den neuen Originaldateien erhalten.

Diese Änderungen vermeiden unnötige Registrierung und falsches Laden. Eine FPS- oder Speichermessung im laufenden Spiel wurde nicht durchgeführt.

## Weitere integrierte Addons

Die verfügbaren kompatiblen Versionen wurden auch für diese Bestandteile geprüft:

| Bestandteil | Geprüfter aktueller Stand |
|---|---|
| Attune | 16001-51 |
| Disenchantry | 1.3.7 |
| What's Training | 12.0.0 |
| Leatrix Maps | 1.60.41 |
| Nova Instance Tracker | 2.38 |
| ManaRise | 1.12.41 |
| ScrollingLoot | 0.9.0 |
| GTFO | 6.12.5 |
| Decursive | 2.9.0 RC5 Forever |
| Threat Plates | 13.3.12 |
| Experience | 2026.12.01.A |
| Auctionator | 359 |
| MinimapButtonBag | 1.26 |
| PallyPower als Vergleich für die eigene Paladin-Integration | 1.6.15 |

Die Positionskorrektur aus PallyPower 1.6.15 erfordert keine zusätzliche Änderung unserer eigenen Leiste: Sie speichert Ankerpunkt, relativen Ankerpunkt und Position bereits vollständig. Originaloberflächen werden nicht zusätzlich eingebaut.

## Eigenständige Addons

Diese aktuellen Versionen waren bereits installiert; sie wurden durch diesen Wartungslauf nicht erneut überschrieben:

| Bestandteil | Installierter Stand |
|---|---|
| AtlasLoot Classic Forever | 1.6.6, einschließlich Datenpaketen |
| AtlasLootClassic BiS / AtlasBIStooltips | jeweils 1.0.1 |
| Forever Dungeon Journal | 3.0.6 |
| Questie | 12.19.1 |
| QuestieDB | 1.1.13 |
| QuestieTrace | 1.15.0 |
| RareScanner | 1.60.1.20 |
| RXPGuides | 4.11.43 |
| AntiFettFinger / AutoRank | eigene lokale Versionen 1.0.0, unverändert |

ForeverLevelingBiS 1.16.0 war in der ersten Bestandsaufnahme vorhanden. Während der Prüfung verschwand dessen Ordner außerhalb dieses Wartungsablaufs. Diese externe Änderung wurde beibehalten; das Addon wurde nicht wieder hinzugefügt. Abschließend sind 19 Addonordner installiert.

## Prüfungen und Sicherung

- 534 automatisierte Tests erfolgreich, einschließlich tatsächlichem Start der integrierten Bibliotheken und Raidmodule im WoW-Mock.
- Vollständiger Offline-Installationstest des Releasepakets erfolgreich: 1.164 Dateien.
- 2.703 Lua-Dateien auf Lua-5.1-Syntax geprüft; 1.957 aktive TOC-/XML-Verweise aufgelöst.
- 3.797 installierte Dateien mit Originalarchiven verglichen. 66 nicht benötigte QuestieDB-Dateien anderer Spielvarianten sind wie bisher nicht installiert.
- Alle 1.164 ForeverTools-Dateien nach der Installation mit der Quelle abgeglichen; beide TOCs melden Version 1.22.3 und Interface 16001.
- Keine Spielkonfiguration oder SavedVariables geändert. Keine fremden Addondateien gelöscht.

Sicherung der ersetzten Dateien: `E:\Addons\.tools\deployment-backups\addon-update-20261211-095642`.

Prüfprotokolle, Archivprüfsummen und Installationsplan: `E:\Addons\.tools\addon-updates-2026-12-11`.

**WoW vollständig neu starten**, damit die geänderten Dateilisten sicher neu eingelesen werden. Die Prüfung ersetzt keinen Test während eines echten Raidkampfs.
