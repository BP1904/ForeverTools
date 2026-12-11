-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
 -- Machine translated (2026-10-16); corrections welcome: https://github.com/cjber/skillup-forever/issues/new?template=translation.yml
-- Lines ending -- mt are machine translated; the others are Brainc3ll's, from Legacy Forever.
local _, ns = ...
if GetLocale() ~= "frFR" then
	return
end
local L = ns.L
L["SkillUp's page stays visible under a Professions skin."] =
	"La page de SkillUp reste visible sous un skin des métiers." -- mt
L["Show money beside each recipe. Turning this off keeps prices in the recipe tooltip."] =
	"Affiche l'argent à côté de chaque recette. Désactivé, les prix restent dans l'infobulle de la recette." -- mt
L["Show prices on recipe rows"] = "Afficher les prix sur les lignes de recettes" -- mt
L["Show recipe tooltip on hover"] = "Afficher l'infobulle de recette au survol" -- mt
L["Show the SkillUp tooltip beside the Professions window when hovering a recipe. Turn it off to keep the reagents clear."] =
	"Affiche l'infobulle SkillUp à côté de la fenêtre des métiers au survol d'une recette. Désactivez-la pour garder les composants dégagés." -- mt

L["%d of %d"] = "%d sur %d"
L["%d reagents have no price"] = "%d réactifs n'ont pas de prix"
L["%d to %d"] = "%d à %d" -- mt
L["%d, from %d to %d"] = "%d, de %d à %d" -- mt
L["%dd ago"] = "il y a %d j" -- mt
L["%s %d"] = "%s %d" -- mt
L["%s (%d): bundled %d, classic-db %d"] = "%s (%d) : fourni %d, classic-db %d" -- mt
L["%s (%d): bundled %s, the trainer wants %d"] = "%s (%d) : fourni %s, le maître demande %d" -- mt
L["%s (unlearned)"] = "%s (non apprise)" -- mt
L["%s is at %s."] = "%s se trouve à %s."
L["%s is in %s."] = "%s se trouve en %s." -- mt
L["%s trainer"] = "Maître de métier (%s)" -- mt
L["%s until %d"] = "%s jusqu'à %d" -- mt
L["%s, %d"] = "%s, %d" -- mt
L["%s, %s, to %d"] = "%s, %s, jusqu'à %d" -- mt
L["%s, source unknown"] = "%s, source inconnue" -- mt
L["%s: %d moved, %d confirmed at a trainer, %d wrong."] =
	"%s : %d déplacées, %d confirmées chez un maître, %d fausses." -- mt
L["+%d more"] = "+%d de plus" -- mt
L["/skillup skipped lists the recipes you skipped, with their IDs."] =
	"/skillup skipped liste les recettes ignorées, avec leur ID." -- mt
L["/skillup unskip <recipe ID> shows one again, /skillup unskip all every one."] =
	"/skillup unskip <recipe ID> en réaffiche une, /skillup unskip all les réaffiche toutes." -- mt
L["A Reagents tab on a merchant's window that lists the reagents your tracked routes still need from that merchant and their total cost. Buy them from the merchant's own window."] =
	"Un onglet Composants dans la fenêtre du marchand qui liste les composants dont vos routes suivies ont encore besoin chez ce marchand et leur coût total. Achetez-les dans la fenêtre du marchand."
L["A material your professions gather costs what selling it would bring instead of nothing: its auction price after the 5% cut, or its vendor sell price if that is more. Used for the route and the costs on recipe rows. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"Un matériau que vos métiers récoltent coûte ce que sa vente rapporterait au lieu de rien : son prix aux enchères après la commission de 5 %, ou son prix de vente au marchand s'il est plus élevé. Utilisé pour le parcours et les coûts sur les lignes de recettes. Les prix aux enchères nécessitent Auctionator/TradeSkillMaster / AHDB / Naowh Forever / Forever Ledger." -- mt
L["Keeps the shared Forever tracker where you put it. The grip at its top no longer drags it."] =
	"Garde le suivi Forever partagé là où vous l'avez placé. La poignée en haut ne le déplace plus." -- mt
L["Lock the tracker"] = "Verrouiller le suivi" -- mt

L["AH"] = "HV" -- mt
L["Add the start of each recipe's difficulty range. This is separate from the skill needed to learn it."] =
	"Ajoute le début de la plage de difficulté de chaque recette. Ce n'est pas la compétence requise pour l'apprendre." -- mt
L["Addon"] = "Addon" -- mt
L["Also for this slot"] = "Aussi pour cet emplacement" -- mt
L["Annotate trainer recipes"] = "Annoter les recettes du maître" -- mt
L["Another craft makes this recipe, not yours."] = "Un autre métier fabrique cette recette, pas le vôtre." -- mt
L["Another crafter"] = "Autre artisan" -- mt
L["At the %d cap: no trainer teaches the next rank."] = "Au maximum de %d : aucun maître n'enseigne le rang suivant." -- mt
L["At the cursor"] = "Au curseur" -- mt
L["AtlasLoot is installed but not running: enable it in the AddOns list, or update it if out of date."] =
	"AtlasLoot est installé mais inactif : activez-le dans la liste des add-ons, ou mettez-le à jour s'il est périmé." -- mt
L["Auction house"] = "Hôtel des ventes" -- mt
L["Auction price if higher"] = "Prix aux enchères s'il est plus élevé" -- mt
L["Auctionator hasn't seen these reagents yet: scan the auction house with it to price them."] =
	"Auctionator n'a pas encore vu ces composants : analysez l'hôtel des ventes avec lui pour les estimer." -- mt
L["Auctionator's scan when the auction house opens is off: turn it on in Auctionator, Basic Options."] =
	"L'analyse d'Auctionator à l'ouverture de l'hôtel des ventes est désactivée : activez-la dans Auctionator, « Basic Options »." -- mt
L["Auctionator, %s"] = "Auctionator, %s" -- mt
L["Back"] = "Dos" -- mt
L["Beside the Professions window"] = "À côté de la fenêtre des métiers" -- mt
L["Buy %d %s"] = "Acheter %d %s" -- mt
L["Buy %s"] = "Acheter %s" -- mt
L["Buy %s at %d"] = "Acheter %s à %d" -- mt
L["Buy and read %s at %d"] = "Acheter et lire %s à %d" -- mt
L["Buy and read %s at %d (level %d)"] = "Acheter et lire %s à %d (niveau %d)" -- mt
L["Buy reagents"] = "Acheter les composants" -- mt
L["Buy reagents at the auction house"] = "Acheter les composants à l'hôtel des ventes" -- mt
L["Buy these items on the Merchant tab."] = "Achetez ces objets dans l'onglet « Marchand »." -- mt
L["Can learn it"] = "Peut l'apprendre" -- mt
L["Cheapest skill-up"] = "Point de compétence le moins cher" -- mt
L["Chest"] = "Torse" -- mt
L["Click for a waypoint to %s."] = "Cliquez pour un point de passage vers %s." -- mt
L["Click for a waypoint."] = "Cliquez pour un point de passage." -- mt
L["Click to craft %d."] = "Cliquez pour en fabriquer %d." -- mt
L["Click to open the recipe."] = "Cliquez pour ouvrir la recette." -- mt
L["Click to show a recipe again."] = "Cliquez pour réafficher une recette." -- mt
L["Close"] = "Fermer" -- mt
L["Compare the lowest known crafting cost per item with its Auctionator price after the 5% cut."] =
	"Compare le coût de fabrication unitaire le plus bas connu au prix d'Auctionator après déduction de la commission de 5 %." -- mt
L["Complete %s at %d"] = "Terminer %s à %d" -- mt
L["Complete %s at %d (level %d)"] = "Terminer %s à %d (niveau %d)" -- mt
L["Complete %s first: you're at your cap."] = "Terminez d'abord %s : vous êtes au maximum." -- mt
L["Cost"] = "Coût" -- mt
L["Count what crafts sell for"] = "Compter la valeur de vente des fabrications" -- mt
L["Craft %d %s"] = "Fabriquer %d %s" -- mt
L["Craft %d of %d× %s"] = "Fabriquer %d sur %d× %s" -- mt
L["Craft %d× %s"] = "Fabriquer %d× %s" -- mt
L["Craft %s"] = "Fabriquer %s" -- mt
L["Craft"] = "Fabriquer"
L["Craft next"] = "Fabriquer la suivante" -- mt
L["Only show gear from my professions"] = "Afficher uniquement l’équipement de mes métiers"
L["Crafted gear"] = "Équipement fabriqué" -- mt
L["Crafting cost: %s / Auctionator sale: %s"] = "Coût de fabrication : %s / Vente selon Auctionator : %s" -- mt
L["Crafts"] = "Fabrications" -- mt
L["Don't count it"] = "Ne pas compter" -- mt
L["Dropped by"] = "Butin de" -- mt
L["Each"] = "L'unité" -- mt
L["Every recipe that uses it"] = "Chaque recette qui l'utilise" -- mt
L["Fee"] = "Frais" -- mt
L["Fees"] = "Frais"
L["Feet"] = "Pieds" -- mt
L["Finger"] = "Doigt" -- mt
L["First used at"] = "Utilisé dès" -- mt
L["Gather %d %s"] = "Récolter %d %s" -- mt
L["Gathering skill on nodes"] = "Compétence de récolte sur les gisements" -- mt
L["Hands"] = "Mains" -- mt
L["Have (bags and bank)"] = "Possédé (sacs et banque)" -- mt
L["Head"] = "Tête" -- mt
L["Herb and ore node tooltips show the skill they need and its colour at yours. Skinnable corpses show ? until the skinning rule is confirmed on Forever."] =
	"Les infobulles des herbes et gisements affichent la compétence requise et sa couleur à votre niveau. Les cadavres dépeçables affichent ? tant que la règle du dépeçage n'est pas confirmée sur Forever." -- mt
L["Install AtlasLoot to see the recipes vendors, quests and drops would add."] =
	"Installez AtlasLoot pour voir les recettes qu'ajouteraient marchands, quêtes et butins." -- mt
L["Install QuestieDB and AtlasLoot to see where recipes, vendors and trainers are."] =
	"Installez QuestieDB et AtlasLoot pour voir où se trouvent recettes, marchands et maîtres." -- mt
L["Install QuestieDB to see vendors, quests and trainers, with waypoints to them."] =
	"Installez QuestieDB pour voir marchands, quêtes et maîtres, avec des points de passage." -- mt
L["Its trainer should teach these at your skill now:"] =
	"Son maître devrait vous enseigner ceci à votre compétence actuelle :" -- mt
L["Kept in the Auctionator list '%s'."] = "Conservé dans la liste Auctionator « %s »." -- mt
L["Latest Auctionator prices."] = "Derniers prix d'Auctionator." -- mt
L["Latest Auctionator prices: rescan to update old prices."] =
	"Derniers prix d'Auctionator : relancez une analyse pour actualiser les anciens prix." -- mt
L["Learn a crafting profession to plan a route."] = "Apprenez un métier d'artisanat pour planifier un parcours." -- mt
L["Legs"] = "Jambes" -- mt
L["Level %d"] = "Niveau %d" -- mt
L["Level %d %s"] = "Niveau %d %s" -- mt
L["Made at"] = "Fabriqué à" -- mt
L["Main hand"] = "Main droite" -- mt
L["Missing reagents for this step."] = "Composants manquants pour cette étape." -- mt
L["Money on recipe rows"] = "Argent sur les lignes de recettes" -- mt
L["Nearest trainer"] = "Maître le plus proche" -- mt
L["Nearest vendor"] = "Marchand le plus proche" -- mt
L["Neck"] = "Cou" -- mt
L["Need %d more %s"] = "Encore %d %s nécessaires" -- mt
L["Need a %s in your bags."] = "Il faut %s dans vos sacs." -- mt
L["Needs %s %d"] = "Requiert %s %d" -- mt
L["Needs %s, sells back %s"] = "Nécessite %s, rapporte %s"
L["Needs %s, sells back %s (incomplete)"] = "Nécessite %s, rapporte %s (incomplet)" -- mt
L["Net per craft"] = "Net par fabrication" -- mt
L["Newest recipes first"] = "Recettes les plus récentes en premier" -- mt
L["Next to the recipe"] = "À côté de la recette" -- mt
L["No crafted gear for your level and class yet."] =
	"Pas encore d'équipement fabriqué pour votre niveau et votre classe." -- mt
L["No crafted gear you can make yet. Tick the box above to see gear you cannot make."] =
	"Pas encore d'équipement que vous pouvez fabriquer. Cochez la case ci-dessus pour voir celui que vous ne pouvez pas fabriquer." -- mt
L["No skill data for this recipe yet."] = "Pas encore de données de compétence pour cette recette." -- mt
L["No trainer teaches this rank: a book does."] = "Aucun maître n'enseigne ce rang : un livre le fait." -- mt
L["Preview recipe"] = "Aperçu de la recette" -- mt
L["No trainer teaches this rank: a quest does."] = "Aucun maître n'enseigne ce rang : une quête le fait." -- mt
L["Not this recipe"] = "Pas cette recette" -- mt
L["Nothing priced you know skills up past %d."] =
	"Rien de ce que vous connaissez et qui a un prix ne fait progresser au-delà de %d." -- mt
L["Nothing to buy for this route."] = "Rien à acheter pour ce parcours." -- mt
L["Nothing to craft on this route."] = "Rien à fabriquer sur ce parcours." -- mt
L["Nothing you know skills up past %d."] = "Rien de ce que vous connaissez ne fait progresser au-delà de %d." -- mt
L["Off hand"] = "Main gauche" -- mt
L["On %s"] = "Sur %s" -- mt
L["One line in chat the first time a new version loads."] =
	"Une ligne dans la discussion au premier chargement d'une nouvelle version." -- mt
L["Open"] = "Ouvrir"
L["Open %s to craft from here."] = "Ouvrez %s pour fabriquer d'ici." -- mt
L["Open recipe"] = "Ouvrir la recette" -- mt
L["Per craft"] = "Par fabrication" -- mt
L["Per skill-up"] = "Par point de compétence" -- mt
L["Per skill-up is the cost of one skill point. Per craft is what one craft costs or earns, shown on recipes that no longer give skill too."] =
	"Par point de compétence : le coût d'un point. Par fabrication : ce qu'une fabrication coûte ou rapporte, affiché aussi sur les recettes qui ne font plus progresser." -- mt
L["Price"] = "Prix" -- mt
L["Prices"] = "Prix" -- mt
L["Profession reagents"] = "Composants de métier" -- mt
L["Profit per craft"] = "Bénéfice par fabrication" -- mt
L["Profit per skill-up"] = "Bénéfice par point de compétence" -- mt
L["Quest"] = "Quête"
L["Quest giver"] = "Donneur de quête" -- mt
L["Raises your skill cap to %d."] = "Porte votre maximum de compétence à %d." -- mt
L["Ranged"] = "À distance" -- mt
L["Read %s at %d"] = "Lire %s à %d" -- mt
L["Read %s at %d (level %d)"] = "Lire %s à %d (niveau %d)" -- mt
L["Read %s first: you're at your cap."] = "Lisez d'abord %s : vous êtes au maximum." -- mt
L["Reagent tooltips"] = "Infobulles des composants" -- mt
L["Reagents"] = "Composants" -- mt
L["Reagents  (have / need)"] = "Composants  (possédés / requis)" -- mt
L["Reagents for"] = "Composants pour" -- mt
L["Reagents in hand"] = "Composants en main" -- mt
L["Reagents still needed"] = "Composants encore requis" -- mt
L["Recipe rows"] = "Lignes de recettes" -- mt
L["Recipe tooltip position"] = "Position de l'infobulle des recettes" -- mt
L["Recipes from vendors, quests and drops that would carry it on:"] =
	"Recettes de marchands, de quêtes et de butin qui permettraient de continuer :" -- mt
L["Required skill, skill-up chance and cost on profession trainer recipes, and which one is best to train next for your route."] =
	"Compétence requise, chance de gain et coût sur les recettes des maîtres de métier, et laquelle apprendre ensuite pour votre parcours." -- mt
L["Requires"] = "Requiert" -- mt
L["Replan"] = "Replanifier" -- mt
L["Resizes the Shopping list and its copy window, and changes the size of reagent text on SkillUp profession pages."] =
	"Redimensionne la liste d'achats et sa fenêtre de copie, et modifie la taille du texte des composants sur les pages de métiers de SkillUp." -- mt
L["Route"] = "Parcours" -- mt
L["Route and trainer"] = "Parcours et maître" -- mt
L["Route incomplete: %d recipes left out because their costs or sale values are unknown."] =
	"Itinéraire incomplet : %d recettes exclues car leurs coûts ou valeurs de vente sont inconnus." -- mt
L["Route needs"] = "Requis par le parcours" -- mt
L["Route: %d/%d · %s to %d"] = "Parcours : %d/%d · %s jusqu'à %d" -- mt
L["Sales"] = "Ventes"
L["Scales the shared Forever tracker. 100% matches the game's own tracker."] =
	"Ajuste la taille du suivi Forever partagé. 100 % correspond au suivi du jeu." -- mt
L["Scan the auction house with Auctionator, or visit a vendor, to price reagents."] =
	"Analysez l'hôtel des ventes avec Auctionator, ou rendez visite à un marchand, pour estimer les composants." -- mt
L["Scroll"] = "Recette" -- mt
L["Search"] = "Recherche" -- mt
L["Sells for"] = "Se vend" -- mt
L["Sells for x%g"] = "Se vend x%g" -- mt
L["Set waypoint"] = "Placer un point de passage" -- mt
L["Shift-click to link the scroll."] = "Maj-clic pour lier la recette." -- mt
L["Shift: used in %d of your recipes"] = "Maj : utilisé dans %d de vos recettes" -- mt
L["Shoulder"] = "Épaule" -- mt
L["Show again: %s"] = "Réaffichée : %s" -- mt
L["Show gear I cannot make yet"] = "Afficher l'équipement que je ne peux pas fabriquer" -- mt
L["Show prices on crafted item tooltips"] = "Afficher les prix dans les infobulles des objets fabriqués" -- mt
L["Show profession routes in the objective tracker. Hiding them keeps your tracked professions and targets."] =
	"Afficher les parcours de métier dans le suivi des objectifs. Les masquer conserve vos métiers suivis et vos cibles." -- mt
L["Show skill on recipe rows"] = "Afficher la compétence sur les lignes" -- mt
L["Show skill range start on rows"] = "Afficher le début de plage sur les lignes" -- mt
L["Show the merchant Reagents tab"] = "Afficher l'onglet Composants du marchand"
L["Show the crafted gear tab"] = "Afficher l'onglet Équipement fabriqué" -- mt
L["Show the levelling route tab"] = "Afficher l'onglet Parcours de progression" -- mt
L["Show tracked professions"] = "Afficher les métiers suivis" -- mt
L["Skill  %d/%d     Target"] = "Compétence  %d/%d     Cible" -- mt
L["Skill points a craft"] = "Points de compétence par fabrication" -- mt
L["Skill range start"] = "Début de plage" -- mt
L["Skill range starts at %d"] = "La plage commence à %d" -- mt
L["Skill-up chance"] = "Chance de gain de compétence" -- mt
L["Skill-up chance and cost per skill-up at the right of each recipe."] =
	"Chance de gain de compétence et coût par point à droite de chaque recette." -- mt
L["Skill-up chance: %d%%"] = "Chance de gain de compétence : %d%%" -- mt
L["SkillUp report"] = "Rapport SkillUp" -- mt
L["Skipped (%d)"] = "Ignorées (%d)" -- mt
L["Skipped (%d):"] = "Ignorées (%d) :" -- mt
L["Sold by"] = "Vendu par" -- mt
L["Sort recipes"] = "Trier les recettes" -- mt
L["Source"] = "Source" -- mt
L["Source unknown"] = "Source inconnue" -- mt
L["Stop tracking"] = "Ne plus suivre"
L["Subtract what the crafted item sells for from its cost. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger, are after the 5% cut, and may not sell."] =
	"Soustrait de son coût ce que l'objet fabriqué rapporte à la vente. Les prix aux enchères nécessitent Auctionator/TradeSkillMaster / AHDB / Naowh Forever / Forever Ledger, s'entendent après la commission de 5 % et ne garantissent pas la vente." -- mt
L["Taught by %s trainers."] = "Enseignée par les maîtres de métier (%s)." -- mt
L["The place this recipe is taught isn't known yet."] = "On ne sait pas encore où cette recette est enseignée." -- mt
L["The rest comes from a vendor or your gathering."] = "Le reste vient d'un marchand ou de votre récolte." -- mt
L["The route asks for %d to reach %d in 9 runs of 10; a worse run needs more."] =
	"Le parcours compte %d pour atteindre %d 9 fois sur 10 ; avec moins de chance, il en faut plus." -- mt
L["The source of this recipe isn't known."] = "La source de cette recette est inconnue." -- mt
L["To buy"] = "À acheter" -- mt
L["Tool"] = "Outil" -- mt
L["Tooltips and sorting"] = "Infobulles et tri" -- mt
L["Track"] = "Suivre" -- mt
L["Tracker scale"] = "Taille du suivi" -- mt
L["Train %s"] = "Apprendre %s" -- mt
L["Train %s at %d"] = "Apprendre %s à %d" -- mt
L["Train %s at %d (level %d)"] = "Apprendre %s à %d (niveau %d)" -- mt
L["Train %s first."] = "Apprenez d'abord %s." -- mt
L["Train %s first: you're at your cap."] = "Apprenez d'abord %s : vous êtes au maximum." -- mt
L["Trinket"] = "Bijou" -- mt
L["Update QuestieDB to see vendors, quests and trainers, with waypoints to them."] =
	"Mettez QuestieDB à jour pour voir marchands, quêtes et maîtres, avec des points de passage." -- mt
L["Used in"] = "Utilisé dans" -- mt
L["Value gathered materials at what they'd sell for"] = "Valoriser les matériaux récoltés à leur prix de vente" -- mt
L["Vendor"] = "Marchand" -- mt
L["Vendor reagents"] = "Composants de marchand" -- mt
L["Vendor sell price"] = "Prix de vente au marchand" -- mt
L["Visit a vendor to price reagents. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"Rendez visite à un marchand pour estimer les composants. Les prix aux enchères nécessitent Auctionator/TradeSkillMaster / AHDB / Naowh Forever / Forever Ledger." -- mt
L["Waist"] = "Taille" -- mt
L["Waypoint to a trainer"] = "Point de passage vers un maître" -- mt
L["Waypoint to a vendor: %s"] = "Point de passage vers un marchand : %s" -- mt
L["Waypoint to the quest giver: %s"] = "Point de passage vers le donneur de quête : %s" -- mt
L["What's new after an update"] = "Nouveautés après une mise à jour"
L["Where the tooltip goes when you hover a recipe. Beside the window, it stays clear of the reagents."] =
	"Où l'infobulle s'affiche quand vous survolez une recette. À côté de la fenêtre, elle ne cache pas les composants." -- mt
L["Window scale"] = "Échelle de la fenêtre" -- mt
L["World drop"] = "Butin mondial" -- mt
L["Wrist"] = "Poignets" -- mt
L["You have it"] = "Vous l'avez"
L["You have this book: read it."] = "Vous avez ce livre : lisez-le." -- mt
L["You know it"] = "Connue" -- mt
L["You: %d"] = "Vous : %d" -- mt
L["Your bags allow %d of the route's %d."] = "Vos sacs permettent %d des %d du parcours." -- mt
L["Your bags and bank have enough."] = "Vos sacs et votre banque en ont assez." -- mt
L["can't identify the profession %s (%s); please report it."] = "métier %s (%s) non reconnu ; merci de le signaler." -- mt
L["couldn't add tracked reagents to the objective tracker; please report it."] =
	"impossible d'ajouter les composants suivis au suivi des objectifs ; merci de le signaler." -- mt
L["crafts"] = "fabrications" -- mt
L["drop"] = "butin" -- mt
L["every skipped recipe is back in the route."] = "toutes les recettes ignorées sont de retour dans le parcours." -- mt
L["files are missing: restart the game (not /reload) after updating."] =
	"des fichiers manquent : relancez le jeu (pas /reload) après la mise à jour." -- mt
L["for %s"] = "pour %s" -- mt
L["gather"] = "récolte" -- mt
L["green"] = "vert" -- mt
L["grey"] = "gris" -- mt
L["item %d"] = "objet %d" -- mt
L["level %d"] = "niveau %d" -- mt
L["makes %d %s"] = "produit %d %s" -- mt
L["no price"] = "sans prix" -- mt
L["no skipped recipes: right-click a step on the route page and choose Not this recipe."] =
	"aucune recette ignorée : faites un clic droit sur une étape du parcours et choisissez « Pas cette recette »." -- mt
L["no trainer requirements to check."] = "aucune condition de maître à vérifier." -- mt
L["none"] = "aucun" -- mt
L["nothing to search for here: what's missing comes from a vendor or your gathering."] =
	"rien à chercher ici : ce qui manque vient d'un marchand ou de votre récolte." -- mt
L["open a profession first."] = "ouvrez d'abord un métier." -- mt
L["open the auction house's Buy tab, then search again."] =
	"ouvrez l'onglet Acheter de l'hôtel des ventes, puis relancez la recherche." -- mt
L["orange"] = "orange" -- mt
L["over 3 weeks ago"] = "il y a plus de 3 semaines" -- mt
L["profession %d"] = "métier %d" -- mt
L["quest"] = "quête" -- mt
L["recipe %d"] = "recette %d" -- mt
L["route set to %s, %s."] = "parcours tracé vers %s, %s." -- mt
L["searching for %s: you need %d more."] = "recherche de %s : il vous en faut encore %d." -- mt
L["sorting failed and has been turned off: %s"] = "le tri a échoué et a été désactivé : %s" -- mt
L["the %s book"] = "le livre %s" -- mt
L["the %s quest"] = "la quête %s" -- mt
L["the reagent names are still loading; search again in a moment."] =
	"les noms des composants chargent encore ; relancez la recherche dans un instant." -- mt
L["today"] = "aujourd'hui" -- mt
L["tracked, but the objective tracker section isn't attached; please report it."] =
	"suivi, mais la section du suivi des objectifs n'est pas attachée ; merci de le signaler." -- mt
L["unknown age"] = "âge inconnu" -- mt
L["unknown location"] = "lieu inconnu" -- mt
L["updated to %s. %s"] = "mis à jour vers la version %s. %s"
L["vendor"] = "marchand" -- mt
L["waypoint set to %s, %s."] = "point de passage placé vers %s, %s." -- mt
L["world drop"] = "butin mondial" -- mt
L["yellow"] = "jaune" -- mt
L["you gather it (%s)"] = "vous le récoltez (%s)" -- mt
L["you gather it (%s), valued at its AH price"] = "vous le récoltez (%s), valorisé au prix de l'HV" -- mt
L["you gather it (%s), valued at its vendor sell price"] =
	"vous le récoltez (%s), valorisé à son prix de vente au marchand" -- mt
L["your bags and bank already hold the reagents for that many."] =
	"vos sacs et votre banque contiennent déjà les composants pour autant." -- mt
L["No step yet: learn or train a %s recipe that skills up."] =
	"Pas encore d'étape : apprenez ou entraînez une recette de %s qui fait monter la compétence." -- mt
L["Show thresholds bar on the recipe"] = "Afficher la barre de seuils sur la recette" -- mt
L["The orange, yellow, green and grey thresholds and where your skill sits, under the recipe in the Professions window. Turn it off if it covers the reagents."] =
	"Les seuils orange, jaune, vert et gris et l'emplacement de votre compétence, sous la recette dans la fenêtre des métiers. Désactivez-le s'il couvre les composants." -- mt
L["%s (%s to %d)"] = "%s (%s jusqu'à %d)" -- mt
L["Buying for %s"] = "Achats pour %s" -- mt
L["  %d items have no price yet"] = "  %d objets n'ont pas encore de prix"
L["%d x %s - %s each"] = "%d x %s - %s l'unité"
L["%d x %s - price unknown"] = "%d x %s - prix inconnu"
L["%s to %d"] = "%s à %d"
L[" · "] = " · " -- mt
L[", "] = ", "
L[", price seen %d days ago"] = ", prix vu il y a %d jours"
L["/skillup export - show the trainer requirements this character has seen, to paste into a report"] =
	"/skillup export - affiche les conditions de maître que ce personnage a vues, à coller dans un rapport"
L["/skillup issue - report a bug or request a feature with a ready-made GitHub issue link"] =
	"/skillup issue - signale un bug ou demande une fonctionnalité avec un lien d'issue GitHub prêt à l'emploi"
L["/skillup report - show a report to copy into a bug report"] =
	"/skillup report - affiche un rapport à copier dans un rapport de bug"
L[": "] = " : "
L["A buy trip needs Shortest Path Forever."] = "Un voyage d'achat nécessite Shortest Path Forever."
L["Copy list"] = "Copier la liste"
L["Copy shopping list"] = "Copier la liste d'achats"
L["Gather"] = "Récolte"
L["Need %d, have %d, missing %d  %s  %s each  %s"] = "Besoin %d, vous avez %d, il manque %d  %s  %s l'unité  %s"
L["No tracked profession"] = "Aucun métier suivi"
L["No vendor or trainer on the shopping list has a known location."] =
	"Aucun marchand ou maître sur la liste d'achats n'a d'emplacement connu."
L["Nothing is missing from the shopping list."] = "Il ne manque rien dans la liste d'achats."
L["Nothing to buy"] = "Rien à acheter"
L["Plan buy trip"] = "Planifier les achats"
L["Plan this route again from today's prices and recipes."] =
	"Replanifier ce parcours avec les prix et recettes du jour." -- mt
L["Shopping list"] = "Liste d'achats"
L["Shortest Path Forever cannot plan the full trip; setting a waypoint to the first stop."] =
	"Shortest Path Forever ne peut pas planifier tout le trajet ; un point de passage vers le premier arrêt est placé."
L["Shortest Path Forever is needed to plan the full trip; setting a waypoint to the first stop."] =
	"Shortest Path Forever est nécessaire pour planifier tout le trajet ; un point de passage vers le premier arrêt est placé."
L["SkillUp Forever shopping list"] = "Liste d'achats SkillUp Forever"
L["The text is selected. Press Ctrl+C (Cmd+C on a Mac) to copy it."] =
	"Le texte est sélectionné : Ctrl+C (Cmd+C sur Mac) pour le copier."
L["Total for priced items: "] = "Total des objets avec prix : "
L["Unknown"] = "Inconnu"
L["no trainer requirement seen yet: open a profession trainer, then try again."] =
	"aucune condition de maître vue pour l'instant : ouvrez un maître de métier, puis réessayez."
L["on %s"] = "sur %s"
L["price unknown"] = "prix inconnu"
L["Unpin recipe"] = "Détacher la recette" -- mt
L["Pin for skill-ups"] = "Épingler pour progresser" -- mt
L["Right-click to pin or skip this recipe."] = "Clic droit pour épingler ou ignorer cette recette." -- mt
L["Unpin: %s"] = "Détacher : %s" -- mt
L["Pinned for skill-ups."] = "Épinglée pour progresser." -- mt
L["Skill range unknown."] = "Plage de compétence inconnue." -- mt
L["Already grey: no skill-ups."] = "Déjà grise : aucun gain de compétence." -- mt
L["Requires skill %d."] = "Requiert une compétence de %d." -- mt
L["Learn this recipe first."] = "Apprenez cette recette d’abord." -- mt
L["Reagents not priced yet."] = "Prix des composants encore inconnus." -- mt
L["Outside this route or a newer pin takes priority."] =
	"Hors de ce parcours ou une recette épinglée plus récemment est prioritaire." -- mt
L["Pinned: %s"] = "Épinglée : %s" -- mt
L["The newest pin takes priority where skill ranges overlap."] =
	"La recette épinglée le plus récemment est prioritaire si les plages se chevauchent." -- mt
L["Pinned (%d)"] = "Épinglées (%d)" -- mt
L["crafted"] = "fabriqué" -- mt
L["List unlearned recipes"] = "Lister les recettes non apprises" -- mt
L["Adds the recipes of the open profession you have not learned under an Unlearned divider, greyed and marked with a trainer or recipe item and the skill it asks. Click a row to preview the recipe."] =
	"Ajoute les recettes du métier ouvert que vous n'avez pas apprises sous un séparateur Non apprises, grisées et marquées d'un maître ou d'une recette et de la compétence demandée. Cliquez sur une ligne pour afficher un aperçu de la recette." -- mt
L["Not learned · %s"] = "Non apprise · %s" -- mt
L["Trainer"] = "Maître" -- mt
L["Recipe item"] = "Recette" -- mt
L["listing unlearned recipes failed: %s"] = "échec de la liste des recettes non apprises : %s" -- mt
L["Nothing on this route can be gathered, fished or looted by you, so the switch changes nothing for it."] =
	"Vous ne pouvez rien récolter, pêcher ou piller sur des créatures sur ce parcours, l'option ne change donc rien ici." -- mt
L["Loot %d %s from creatures"] = "Piller %d %s sur des créatures" -- mt
L["you loot it from creatures"] = "vous le pillez sur des créatures" -- mt
L["you loot it from creatures, valued at its AH price"] =
	"vous le pillez sur des créatures, valorisé à son prix aux enchères" -- mt
L["you loot it from creatures, valued at its vendor sell price"] =
	"vous le pillez sur des créatures, valorisé à son prix de vente au marchand" -- mt
L["Shift-click crafts all %d."] = "Maj-clic fabrique les %d." -- mt
L["The game's Craft button is not ready for this recipe."] =
	"Le bouton Fabriquer du jeu n'est pas prêt pour cette recette." -- mt
L["vendor, limited stock"] = "vendeur, stock limité" -- mt
L["Sells %d at a time"] = "Vend %d à la fois" -- mt
L["This route is mostly %s: %d recipes are left out until their costs or sale values are known."] =
	"Cet itinéraire utilise surtout %s : %d recettes sont exclues tant que leurs coûts ou valeurs de vente sont inconnus." -- mt
L["Price self-supplied reagents at auction values"] = "Price self-supplied reagents at auction values" -- mt
L["A reagent you gather, loot or already own costs what selling it would bring - its auction price after the 5% cut, or its vendor sell price if that is more - instead of counting as free. With no market price it stays unpriced rather than free. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"A reagent you gather, loot or already own costs what selling it would bring - its auction price after the 5% cut, or its vendor sell price if that is more - instead of counting as free. With no market price it stays unpriced rather than free. Auction prices need Auctionator/TradeSkillMaster / AHDB / Naowh Forever / Forever Ledger." -- mt

-- Shared debug log (ForeverCore's Core/Log.lua).
L["Only buffs for your level"] = "Uniquement les améliorations pour votre niveau" -- mt
L["Lists only the recipes whose product is a buff you can use at your level: elixirs, flasks, Well Fed food, protection potions, stones, oils and armour kits. Highest required level first. Learned recipes come first, then unlearned ones when those are listed."] =
	"Affiche uniquement les recettes dont le produit est une amélioration que vous pouvez utiliser à votre niveau : élixirs, flacons, nourriture Bien nourri, potions de protection, pierres, huiles et kits d'armure. Le niveau requis le plus élevé d'abord. Les recettes apprises d'abord, puis les non apprises quand elles sont listées." -- mt
L["%s: %s"] = "%s : %s" -- mt
L["%s drops in %s"] = "%s tombe à %s" -- mt
L["Made by %s %d"] = "Fabriqué par %s %d" -- mt
L["Made by %s"] = "Fabriqué par %s" -- mt
L["%s at %d"] = "%s à %d" -- mt
L["A tab at the bottom of the Professions window listing the buff consumables this profession makes, by the skill they unlock at and what each one is for. It opens from the SkillUp side tab, beside the route and crafted gear tabs."] =
	"Un onglet en bas de la fenêtre des métiers, qui liste les consommables d'amélioration de ce métier selon la compétence à laquelle ils se débloquent et leur utilité. Il s'ouvre depuis l'onglet latéral de SkillUp, à côté des onglets du parcours et de l'équipement fabriqué." -- mt
L["A tab at the bottom of the Professions window listing the newest crafted item this character can equip in each slot. It opens from the SkillUp side tab, beside the route and buffs tabs."] =
	"Un onglet en bas de la fenêtre des métiers, qui liste pour chaque emplacement le plus récent objet fabriqué que ce personnage peut équiper. Il s'ouvre depuis l'onglet latéral de SkillUp, à côté des onglets du parcours et des améliorations." -- mt
L["A tab at the bottom of the Professions window with a route to your target skill and its reagents. It opens from the SkillUp side tab, beside the crafted gear and buffs tabs. Tracked professions stay in the objective tracker either way."] =
	"Un onglet en bas de la fenêtre des métiers avec un parcours vers votre compétence cible et ses composants. Il s'ouvre depuis l'onglet latéral de SkillUp, à côté des onglets de l'équipement fabriqué et des améliorations. Les métiers suivis restent dans le suivi des objectifs dans tous les cas." -- mt
L["Above your level"] = "Au-dessus de votre niveau" -- mt
L["Buffs"] = "Améliorations" -- mt
L["Known"] = "Connu" -- mt
L["Later"] = "Plus tard" -- mt
L["Learn now"] = "Apprendre maintenant" -- mt
L["No buff items for your level yet."] = "Aucun objet d'amélioration pour votre niveau pour l'instant." -- mt
L["Only for level %d"] = "Seulement pour le niveau %d" -- mt
L["Show the buffs tab"] = "Afficher l'onglet des améliorations" -- mt
L["SkillUp"] = "SkillUp" -- mt
L["This profession makes no buff items."] = "Ce métier ne fabrique aucun objet d'amélioration." -- mt
L["spell %d"] = "sort %d" -- mt
L["Buffs by %s skill"] = "Améliorations par %s" -- mt
L["Skill  %d/%d"] = "Compétence  %d/%d" -- mt
L["Other crafters"] = "Autres artisans" -- mt
L["No profession here makes buff items."] = "Aucun métier ne fabrique d'objet d'amélioration." -- mt
L["Latest TradeSkillMaster prices."] = "Derniers prix TradeSkillMaster." -- mt
L["TradeSkillMaster"] = "TradeSkillMaster" -- mt
L["TradeSkillMaster has no price for these reagents: update its AuctionDB with the TSM desktop app."] =
	"TradeSkillMaster n'a pas de prix pour ces composants : mettez à jour son AuctionDB avec l'application de bureau TSM." -- mt
L["Update TradeSkillMaster's AuctionDB with the TSM desktop app, or visit a vendor, to price reagents."] =
	"Mettez à jour l'AuctionDB de TradeSkillMaster avec l'application de bureau TSM, ou rendez-vous chez un vendeur, pour estimer les composants." -- mt
L["Waiting for Questie to finish loading."] = "En attente du chargement complet de Questie."
L["Nothing is tracked for %s."] = "Rien n'est suivi pour %s." -- mt
L["+%d more to train"] = "+%d autres à apprendre" -- mt
L["Also train"] = "À apprendre aussi" -- mt
L["Auctionator list: %s. Open the auction house, Shopping tab, pick it and Search; buy each row with a click."] =
	"Liste Auctionator : %s. Ouvrez l'hôtel des ventes, l'onglet Achats, choisissez la liste et cherchez ; achetez chaque ligne d'un clic."
L["On (the default), a reagent you could gather, fish or loot from creatures is bought at a vendor or the auction house. Off, getting it yourself costs nothing."] =
	"Activé (par défaut) : un composant que vous pourriez récolter, pêcher ou piller sur des créatures s'achète chez un vendeur ou à l'hôtel des ventes. Désactivé : le récupérer soi-même ne coûte rien."
L["On (the default), a reagent you could gather, fish or loot from creatures is bought at a vendor or the auction house. Off, getting it yourself costs what it would sell for."] =
	"Activé (par défaut) : un composant que vous pourriez récolter, pêcher ou piller sur des créatures s'achète chez un vendeur ou à l'hôtel des ventes. Désactivé : le récupérer soi-même coûte ce qu'il se vendrait."
L["Shift + wheel, or drag, scrolls the timeline sideways."] =
	"Maj + molette, ou glisser, fait défiler la chronologie latéralement."
L["Timeline"] = "Chronologie"
L["Turning Buy reagents on writes an Auctionator list with every auction reagent still missing."] =
	"Activer Acheter des composants écrit une liste Auctionator avec tous les composants d'hôtel des ventes encore manquants."
L["Without Auctionator, a recipe's Search button fills the game's own auction box one reagent at a time."] =
	"Sans Auctionator, le bouton Rechercher d'une recette remplit la boîte de recherche du jeu, un composant à la fois."
L["%s needs ForeverCore. Install it from CurseForge, or choose Reinstall on ForeverCore in the CurseForge app."] =
	"%s nécessite ForeverCore. Installez-le depuis CurseForge ou choisissez Réinstaller pour ForeverCore dans l'application CurseForge." -- mt
L["%s: the installed ForeverCore is another addon (%s). Remove it and install ForeverCore from CurseForge."] =
	"%s : le ForeverCore installé est un autre add-on (%s). Supprimez-le et installez ForeverCore depuis CurseForge." -- mt
L["%s: ForeverCore is turned off. Enable it in the AddOns list to fix this."] =
	"%s : ForeverCore est désactivé. Activez-le dans la liste des add-ons pour corriger cela." -- mt
L["%s: %s is out of date. Update it to fix this."] = "%s : %s n'est pas à jour. Mettez-le à jour pour corriger cela." -- mt
L["%s: %s are out of date. Update them to fix this."] =
	"%s : %s ne sont pas à jour. Mettez-les à jour pour corriger cela." -- mt
L["%s could not start. Reinstall %s to fix this."] = "%s n'a pas pu démarrer. Réinstallez %s pour corriger cela." -- mt
L["Region sale average"] = "Prix de vente régional moyen" -- mt
L["Region sale average if higher"] = "Prix de vente régional moyen si supérieur" -- mt
L["Region sale averages need TradeSkillMaster and its desktop app. They estimate value from reported regional sales and purchases, with the vendor price as a floor. They do not guarantee a sale."] =
	"Les prix de vente régionaux moyens nécessitent TradeSkillMaster et son application de bureau. Ils estiment la valeur à partir des ventes et achats régionaux enregistrés, sans descendre sous le prix de vente au marchand. Ils ne garantissent pas une vente." -- mt

L["Counts include spares for an estimated %d%% chance to finish the whole route."] =
	"Les quantités incluent une réserve pour une chance estimée de %d%% de terminer toute la route." -- mt
L["Restock visit cost"] = "Coût d'une visite de réapprovisionnement" -- mt
L["Not counted"] = "Non compté" -- mt
L["What one trip to buy more reagents is worth, in copper, when a run takes more crafts than planned. It is added to that reagent's purchase price only when it happens. Leave it at zero to count no trip."] =
	"Ce que vaut en cuivre un trajet pour racheter des composants quand une série demande plus de fabrications que prévu. Il n'est ajouté au prix d'achat de ce composant que lorsqu'il a lieu. Laissez zéro pour ne compter aucun trajet." -- mt
L["%s (%s)"] = "%s (%s)" -- mt
L["%s profit per craft"] = "%s de bénéfice par fabrication" -- mt
L["%s profit per skill-up"] = "%s de bénéfice par point de compétence" -- mt
L["Auction price"] = "Prix aux enchères" -- mt
L["Auction prices from"] = "Prix aux enchères de" -- mt
L["Auctionator"] = "Auctionator" -- mt

L["Skill %d to %d, %s"] = "Compétence de %d à %d, %s" -- mt
L["Skill %d to %d, %s, at %s"] = "Compétence de %d à %d, %s, à %s" -- mt
L["%s, uses materials you have"] = "%s, utilise des matériaux que vous avez" -- mt
L["Unlearned recipe order"] = "Ordre des recettes non apprises" -- mt
L["How recipes you have not learned are ordered. Learned recipes keep the selected recipe order."] =
	"Ordre des recettes que vous n’avez pas encore apprises. Les recettes apprises conservent l’ordre choisi." -- mt
L["TSM regional sales per day"] = "Ventes régionales par jour selon TSM" -- mt
L["Average sold per auction house in your region, reported by TSM."] =
	"Quantité moyenne vendue par hôtel des ventes dans votre région, indiquée par TSM." -- mt

L["Open %s from your spellbook."] = "Ouvrez %s depuis votre grimoire."

L["Recipes on Shift"] = "Recettes avec Maj" -- mt
L["Show recipes on Shift or always. Off hides reagent details, including route needs."] =
	"Afficher les recettes avec Maj ou en permanence. Désactivé masque les détails des composants, y compris les besoins des routes." -- mt
L["Show route needs on item tooltips"] = "Afficher les besoins des routes dans les infobulles des objets" -- mt
L["Show how much of an item your tracked routes still need. Turn this off to keep recipe details without the route line."] =
	"Affiche la quantité d'un objet encore nécessaire à vos routes suivies. Désactivez cette option pour garder les détails des recettes sans la ligne de route." -- mt

L["Raises yellow and green skill-up chances by 4% of the base chance per Working Overtime rank, for a 20% increase at five ranks. It fits 408 logged crafts at five ranks; the lower ranks are an estimate. This starts off, so chances use the base formula."] =
	"Augmente les chances de gagner un point de compétence avec les recettes jaunes et vertes de 4 % de la chance de base par rang de Working Overtime, soit 20 % à cinq rangs. Cette estimation correspond à 408 fabrications enregistrées à cinq rangs ; les rangs inférieurs sont extrapolés. Cette option est désactivée par défaut, les chances utilisent donc la formule de base." -- mt
L["Craft counts and shopping quantities are estimates. You may need more reagents."] =
	"Le nombre de fabrications et les quantités à acheter sont des estimations. Vous pourriez avoir besoin de plus de composants." -- mt
L["Include Working Overtime estimate"] = "Inclure l’estimation de Working Overtime" -- mt

L["No trainer of your faction teaches this recipe."] = "Aucun maître de votre faction n'enseigne cette recette." -- mt
L["%s (level %d)"] = "%s (niveau %d)" -- mt

L["Highest craft profit"] = "Bénéfice par fabrication le plus élevé" -- mt

L["AHDB"] = "AHDB" -- mt

L["Naowh Forever"] = "Naowh Forever" -- mt

L["AHDB, %s"] = "AHDB, %s" -- mt

L["Naowh Forever, %s"] = "Naowh Forever, %s" -- mt

L["Forever Ledger"] = "Forever Ledger" -- mt

L["Forever Ledger, %s"] = "Forever Ledger, %s" -- mt

L["you loot it from creatures, would sell for %s"] = "butin des créatures, se vendrait %s" -- mt

L["you gather it (%s), would sell for %s"] = "vous le récoltez (%s), se vendrait %s" -- mt

L["Scan the auction house with AHDB, or visit a vendor, to price reagents."] =
	"Analysez l’hôtel des ventes avec AHDB ou rendez visite à un marchand pour obtenir les prix des composants." -- mt

L["Update Naowh Forever's auction data, or visit a vendor, to price reagents."] =
	"Mettez à jour les données d’enchères de Naowh Forever ou rendez visite à un marchand pour obtenir les prix des composants." -- mt

L["Run a full scan in Forever Ledger, or visit a vendor, to price reagents."] =
	"Run a full scan in Forever Ledger, or visit a vendor, to price reagents." -- mt

L["Choose Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger. The chosen price wins; the others fill gaps. Tooltips show the observation's age when known."] =
	"Choisissez Auctionator, TradeSkillMaster, AHDB, Naowh Forever ou Forever Ledger. Le prix choisi est prioritaire ; les autres complètent les données manquantes. Les infobulles affichent l’ancienneté de l’observation si elle est connue." -- mt

L["Sort recipes in one list, learned first, then unlearned. Highest craft profit includes grey recipes. Default restores categories."] =
	"Trie les recettes en une liste, apprises puis non apprises. Le bénéfice par fabrication inclut les recettes grises. Par défaut rétablit les catégories." -- mt

L["These reagents have no vendor price. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"Ces composants n'ont pas de prix chez les marchands. Les prix aux enchères nécessitent Auctionator/TradeSkillMaster, AHDB, Naowh Forever, Forever Ledger." -- mt
L["Select %s in the recipe list first."] = "Sélectionnez d'abord %s dans la liste des recettes." -- mt

L["Show reagent search"] = "Afficher la recherche de composants"
L["Click Search in the Professions window to find missing reagents. Without Auctionator, each click fills the auction house search box with the next reagent."] =
	"Cliquez sur Rechercher dans la fenêtre des métiers pour trouver les composants manquants. Sans Auctionator, chaque clic saisit le composant suivant dans le champ de recherche de l’hôtel des ventes."
L["Keep Auctionator shopping lists"] = "Conserver les listes d’achats Auctionator"
L["Save lists for tracked routes set to Buy reagents and for recipe searches. Turn this off to stop saving lists and keep using Search."] =
	"Enregistre des listes pour les parcours suivis avec achat de composants et pour les recherches de recettes. Désactivez cette option pour arrêter d’enregistrer les listes tout en gardant la recherche."

L["Price route"] = "Actualiser les prix du parcours" -- mt
L["Search for missing or old reagent prices using a temporary Auctionator shopping list."] =
	"Recherche les prix de composants manquants ou périmés avec une liste d’achats temporaire Auctionator." -- mt
L["Price route requires Auctionator."] = "La recherche des prix du parcours nécessite Auctionator." -- mt
L["Wait for Auctionator to finish searching."] = "Attendez qu’Auctionator termine la recherche." -- mt
L["No missing or old reagent prices."] = "Tous les prix des composants sont à jour." -- mt
L["Auctionator could not start the route search."] = "Auctionator n’a pas pu lancer la recherche pour le parcours." -- mt
L["Farm gathered materials in Gathering Guide"] = "Farmer les matériaux récoltés dans Gathering Guide" -- mt
L["The list keeps the game's own order while the gamepad interface is on."] =
	"La liste garde l'ordre du jeu tant que l'interface manette est active." -- mt


end
FT.embedded.SkillUpForever:Add("SkillUpForever", Component, "Locales/frFR.lua")
