<p align="center"><img src="https://raw.githubusercontent.com/cjber/skillup-forever/main/media/icon-400.png" width="96" alt=""></p>

<h1 align="center">SkillUp Forever</h1>

<p align="center">
Classic profession-levelling numbers inside WoW: Forever's Professions window.<br>
<a href="https://github.com/cjber/skillup-forever/actions/workflows/ci.yml"><img src="https://github.com/cjber/skillup-forever/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
<a href="https://github.com/cjber/skillup-forever/releases/latest"><img src="https://img.shields.io/github/v/release/cjber/skillup-forever" alt="Latest release"></a>
<a href="https://www.curseforge.com/wow/addons/skillup-forever"><img src="https://img.shields.io/curseforge/dt/1705762?label=CurseForge%20downloads" alt="CurseForge downloads"></a>
<br><br><a href="https://github.com/sponsors/cjber"><img src="docs/github-sponsors-button.png" alt="Sponsor me on GitHub"></a> <a href="https://ko-fi.com/cjber"><img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="Support me on Ko-fi"></a>
</p>

SkillUp Forever shows skill-up chances, recipe costs and colour thresholds in the Professions window, with levelling routes, shopping lists, crafted gear and buffs in its side panel.

## Known limitations

- Unseen recipes use bundled colour thresholds that can be slightly off.
- Trainer fees, requirements and drops come from Classic databases, as the game lists none until you visit.
- Gathering node and corpse colours are estimated.
- Skill-up estimates include gear bonuses; whether the game counts them is unconfirmed.
- Some Demonsage may show no required skill, as one of its two objects lists none.
- With the gamepad interface on, the recipe list keeps the game's own order.
- Sorting the recipe list can block buying your free first bank tab. Run `/reload`, then open the bank again.
- On non-English clients, herb and ore node tooltips may show no required skill because bundled node names are English.
- Prices need an auction scan or a price addon; until then, steps show a price unknown.
- **Include Working Overtime estimate** is off by default. The estimate adds 4% of the base chance per rank. The 20% at rank five was fitted from 408 crafts. Lower ranks are extrapolated.
- Two tracked professions that share reagents can count the same bag items twice.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/skillup-forever/main/docs/screenshots/demo.gif" width="640" alt="Leatherworking levelling from 48 to 60 in the Professions window"></p>

Chances and costs update as your skill rises from 48 to 60.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/skillup-forever/main/docs/screenshots/window.png" width="640" alt="The Leatherworking window with SkillUp chances and costs alongside the recipe names, and a bracers tooltip with reagent prices and cost per skill-up"></p>

Recipe chances beside the names, and how the bracers' reagents are priced.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/skillup-forever/main/docs/screenshots/tooltip.png" width="640" alt="A recipe tooltip with the orange, yellow, green and grey thresholds on a bar, your skill marked, and each reagent's price and cost per skill-up"></p>

The thresholds on the game's own bar, then each reagent's price and cost per skill-up.

## Features

- **Recipe rows and tooltips** show skill-up chance, cost, colour thresholds and what your bags can make.
- **Sorting and filters** order by skill range start, chance, cheapest skill-ups, craft profit or newest learned, or show buffs only. Find these options at the bottom of the Filter menu using a mouse or keyboard.
- **Unlearned recipes** can be shown, positioned relative to learned recipes and sorted separately. Their greyed rows show the trainer or recipe item. Search and *Has skill up* narrow them. Click one for a read-only preview, or right-click its route step and choose **Preview recipe**.
- **Levelling routes** list the crafts, trainer visits, skill books and rank quests to your target skill, each with its amount and cost. [Route details](docs/route.md#levelling-route).
- **Shopping lists** count reagents against bags and bank and update Auctionator. At the auction house, *Search* finds missing reagents. [Shopping details](docs/route.md#shopping-list).
- **Trainer annotations** show chance and cost, with a green arrow on the best recipe for your route.
- **Reagent tooltips**, on in settings, show what tracked routes need. Shift lists recipes using the item and names their professions. Herb and ore nodes show the skill needed, coloured at yours.
- **Crafted gear** shows the newest craftable item for each slot, with its recipe and reagents. [Gear details](docs/gear.md).
- **Buffs** show what each profession can make for your level on a skill timeline. [Buffs details](docs/buffs.md).

<p align="center"><img src="https://raw.githubusercontent.com/cjber/skillup-forever/main/docs/screenshots/route.png" width="640" alt="The SkillUp route tab: training and crafting steps from 48 to 73 with their costs, and the reagents they need"></p>

The route from 48 to 73, in order, with each step's cost.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/skillup-forever/main/docs/screenshots/shopping-list.png" width="640" alt="The standalone SkillUp shopping list with source groups, missing counts and prices"></p>

What is missing, grouped by source, with bag and alt holdings beside prices.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/skillup-forever/main/docs/screenshots/gear.png" width="640" alt="The Crafted gear tab: item slots down both sides and along the bottom, each showing the newest crafted item, with one slot's recipe, reagents and status in the middle"></p>

Each slot's newest craft for this character.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/skillup-forever/main/docs/screenshots/buffs.png" width="640" alt="The Buffs tab: the Cooking buff timeline scrolled to the next rank, with column skill numbers, the rank divider, the legend, and the selected buff's words, source and reagents"></p>

Each effect by the skill it is learned at, with the selected buff's source.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/skillup-forever/main/docs/screenshots/tracker.png" width="320" alt="The objective tracker with Leatherworking to 73, the next training step and the reagents still missing"></p>

Tracked beside your quests: the next trainer visit and what is missing.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/skillup-forever/main/docs/screenshots/trainer.png" width="320" alt="An Apprentice Leatherworking trainer's recipes, each with its skill-up chance and cost, and a green arrow on the vest"></p>

Each trainer recipe's chance and cost, with a green arrow on the best next one.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/skillup-forever/main/docs/screenshots/reagent.png" width="320" alt="Ruined Leather Scraps' tooltip with how much the tracked route needs"></p>

Hover a reagent to see what your routes still need.

## Install

Install it from [CurseForge](https://www.curseforge.com/wow/addons/skillup-forever), or take the zip from [Releases](https://github.com/cjber/skillup-forever/releases) and extract it into the client's `Interface/AddOns/` folder (`_forever_` on the live client).

## Usage

Open a profession and the numbers are already there.

| Command | What it does |
|---|---|
| `/skillup` | Open settings (also in Settings → AddOns or the addon compartment) |
| `/skillup skipped` | List the recipes you skipped. Restore them with `/skillup unskip <ID>` or `all` |
| `/skillup audit` | Compare the bundled thresholds with the colours the game shows |
| `/skillup report` | Show a report to copy into a bug report |
| `/skillup issue` | Open a ready-made GitHub issue link for a bug or feature request |
| `/skillup shopping`, `/skillup shop` | Open the shopping list, copy it, or plan a buy trip with Shortest Path Forever |
| `/skillup trainers` | List the trainer skill requirements SkillUp guessed and which a trainer confirmed |

Settings cover rows and tooltips, prices, sort order, the tabs and trainer annotations. Crafted gear and reagent tooltips start off, one setting each.

**Show prices on crafted item tooltips** (Settings, Tooltips and sorting) compares an item's lowest known crafting cost with its latest Auctionator price after the cut, including on chat links.

## Prices

Bought reagents use the cheapest known vendor or auction price. Visiting a vendor records prices and reputation discounts. *Buy reagents* is on by default, so gathered materials are bought. Choose gathering to supply them yourself. *Value gathered materials at what they'd sell for* costs them at their sale value. [Pricing details](docs/route.md#prices).

Auction prices come from Auctionator, TradeSkillMaster's AuctionDB, AHDB, Naowh Forever or Forever Ledger. *Auction prices from* picks the source and the rest fill gaps.

A craft's vendor sell value comes off its cost, or its auction value after the 5% cut if you choose.

## How the numbers work

Each recipe has four thresholds: orange (start of its skill range), yellow, green and grey. Chance follows the Classic formula:

| Colour | Chance |
|---|---|
| Orange | 100% |
| Yellow, green | `(grey − skill) / (grey − yellow)` |
| Grey, or at your skill cap | 0% |

The colour comes from the game, the grey band uses its live value where the client reports one, and missing or contradictory ranges show `?`.

**Found a wrong number?** Run `/skillup report` in that profession and paste it into a [Wrong number issue](https://github.com/cjber/skillup-forever/issues/new?template=wrong_number.yml).

## Works alongside

All optional: Auctionator, TradeSkillMaster, AHDB, Naowh Forever and Forever Ledger supply auction prices. Auctionator takes the shopping list, TomTom draws arrows and Syndicator shows alts' reagents. [Questie](https://www.curseforge.com/wow/addons/questie) names the vendors, quests and trainers in the route. [AtlasLoot Classic Forever](https://www.curseforge.com/wow/addons/atlasloot-forever) names the scroll that teaches each recipe.

<!-- forever-family:start -->

## The Forever addons

Each one works on its own, and they work together when you install more than one.

| Addon | What it does | Issues |
|---|---|---|
| [Shortest Path Forever](https://www.curseforge.com/wow/addons/shortest-path-forever) | Plans journeys on foot, by air, by sea and through portals, with directions in the tracker. | [Issues](https://github.com/cjber/shortest-path-forever/issues) |
| [Adventure Guide Forever](https://www.curseforge.com/wow/addons/adventure-guide-forever) | Suggests quests for your level and routes you from one to the next. | [Issues](https://github.com/cjber/adventure-guide-forever/issues) |
| [SkillUp Forever](https://www.curseforge.com/wow/addons/skillup-forever) | Shows skill-up chances, recipe costs and levelling routes in the Professions window. | [Issues](https://github.com/cjber/skillup-forever/issues) |
| [Legacy Forever](https://www.curseforge.com/wow/addons/legacy-forever) | Shows your unfinished Legacy challenges on the world map and tracks the ones you choose. | [Issues](https://github.com/cjber/legacy-forever/issues) |
| [Tweaks Forever](https://www.curseforge.com/wow/addons/tweaks-forever) | Adds quest automation, rare alerts and merchant options to the game's settings. | [Issues](https://github.com/cjber/tweaks-forever/issues) |
| [Field Guide Forever](https://www.curseforge.com/wow/addons/field-guide-forever) | Keeps a cosmetic journal of the creatures you kill, zone by zone. | [Issues](https://github.com/cjber/field-guide-forever/issues) |
| [Commissions Forever](https://www.curseforge.com/wow/addons/commissions-forever) | Lists your commission turn-ins, the materials in your bags and the next NPC to visit. | [Issues](https://github.com/cjber/commissions-forever/issues) |
| [Macro Assist Forever](https://www.curseforge.com/wow/addons/macro-assist-forever) | Adds a macro window with every macro in one list, a mono editor with live checks, and history. | [Issues](https://github.com/cjber/macro-assist-forever/issues) |

Bug reports, feature requests and pull requests are welcome on each addon's GitHub. Everyone whose report or idea ships is thanked by name on the Thanks page in game, in the store page and in the changelog, unless they ask not to be.

For help, ideas and each day's release notes, join [cjber's Workshop on Discord](https://discord.gg/FpHugGxRJY).

<!-- forever-family:end -->

With [Shortest Path Forever](https://www.curseforge.com/wow/addons/shortest-path-forever), clicking a trainer or vendor in the route plans the trip, nearest by travel time. [Adventure Guide Forever](https://www.curseforge.com/wow/addons/adventure-guide-forever) shows each profession's next steps in its Professions tab. The tracker column is shared with their sections and Legacy Forever's.

## Development

Link the checkout into the game (`ln -s "$PWD" ".../Interface/AddOns/SkillUpForever"`) and run the gate in [Commands in AGENTS.md](AGENTS.md#commands). CI adds actionlint, zizmor, gitleaks and the project rules. [tools/README.md](tools/README.md) covers the data generators.

**Releasing:** follow the [release skill](.agents/skills/release/SKILL.md). The BigWigs packager publishes each changelog entry to GitHub and CurseForge.

**Translating:** German, French, Spanish, Brazilian Portuguese, Russian, Korean and Chinese, machine translated; corrections welcome through the [translation form](https://github.com/cjber/skillup-forever/issues/new?template=translation.yml).

**Contributing:** read [CONTRIBUTING.md](https://github.com/cjber/.github/blob/main/CONTRIBUTING.md) and [AGENTS.md](AGENTS.md) first. Report security problems privately, as [SECURITY.md](https://github.com/cjber/.github/blob/main/SECURITY.md) describes.

## Support

The addon is free and stays GPL-3.0. If it saves you time, you can [sponsor me on GitHub](https://github.com/sponsors/cjber) or [buy me a coffee on Ko-fi](https://ko-fi.com/cjber).

## Credits

Thresholds come from the game via [wago.tools](https://wago.tools), trainer fees, drop chances and gathered reagents from [CMaNGOS classic-db](https://github.com/cmangos/classic-db) (GPL-3.0), the gathering nodes new in Forever from Wowhead and the Warcraft Wiki, and vendor reagents from [LibPeriodicTable-3.1](https://github.com/doadin/libperiodictable-3-1) (LGPL-2.1). The node colour idea came from [Polestar](https://github.com/fitzforge/polestar) by Fitz. SkillUp uses no Polestar code, and Fitz is welcome to use ours.

<!-- forever-credits:start -->

Thanks to kopuliak, bromidious, prokn4h, Mouchoir, xh43k, sundered1985, Chuujitsuna, st3nlee, cursebandit, CorvidofShadows13, user_eq5vm5qd1sa8e2e7, hella_v, analavenger, jugg__, 0xTrk, fusionley, davef1n, trias6657, iPulse, cotijelucie, CtrlDKhayos, Mystic-W, adamhl8, MatthewSokol, TheCyberKnight, leepeque, airplaner, makubob, okaybumble, user_u14t41nfioo0lomr, ZMasterKing, sirbobbydanger, alexaroth, GoinBallistic, knetoen, user_oin05iu5ioauw23u, Bogdanov89, Amryu, Trejonv, Declan_Does, thetruekritze, Aperolll, b-morgan, sn0rlacks, woke3k, oriax06, treadpool, BeneG_, fantqt, blaauwe, user_euigz728rowxf4f7, high_knuth52, jovial_torvalds97, ratman_codes, irspeshal, snoochiedk, linhkawa, ratman-codes, jp7312, Joly0, Tinter, user_2z94vp7dvu2wcvai, user_2md58226ziq3j0em, cheeq, Mirades96, p1tu, Laddylucks, thirex, axejess, user_g496wu46adiwjuc5, noenken, ayacostv, user_46x8szwptrswqttc, AlteredIgor, Benjy_Boi, DemDragons, user_nd8yffdjkebopqym, vulpeep, messajahswe, user_bvgv4fnauhmhf9i7, puschie286, Belth, yavinn, rissole, codipherus, keerp, yusufdanis, Diamondclaw, mimmordino, soviman1, Yivry, luna, FreakinNerd, nookie909, vladdoubrov, _spada, SanyaBane, Rambomst, ItachiGrave, .phear, Brainc3ll, berserkerlxl, SilentGentlemanSG, BallaRa, kurila11478, Bolthorr, TechnoHunter, Viper2042, Syrberus, zazomazzo, Setuaro, 3kinex, icouldonlygetthisname, jakeyjake07, Rekalicious, leenagil-coder, Weythx, lokitako, Rawveggie, hardliquor, CodexFD, rockhumper84, Kozoaku, turkeyfire69, Kirdan, rick1tz, time2w8, ThePNAG, derzwiebelritter, Ekallo, Sogu, achubbert, jackthereaper_, qwertzyxc, Da_Tronic, shenhyrosame, davefin, tindrith, VeryViscid, sincityforge2018, BlaugranaGames, roaringwaves, focused_khorana73, _zylo and everyone who reported a bug or asked for a feature.

<!-- forever-credits:end -->

## Licence

GPL-3.0-or-later. Vendors, quests, NPC places and scroll recipes are read in game from your installed Questie and AtlasLoot. Their data stays in those addons. Every input and its licence: [THIRD_PARTY.md](THIRD_PARTY.md).

Made by Cillian Berragan · [cillian.dev](https://cillian.dev) · [GitHub](https://github.com/cjber) · [Twitter](https://twitter.com/cjberragan)

Built with AI assistance.
