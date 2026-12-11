-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
 -- Machine translated (2026-10-16); corrections welcome: https://github.com/cjber/skillup-forever/issues/new?template=translation.yml
local _, ns = ...
if GetLocale() ~= "ptBR" then
	return
end
local L = ns.L
L["SkillUp's page stays visible under a Professions skin."] =
	"A página do SkillUp continua visível sob uma skin de profissões." -- mt
L["Show money beside each recipe. Turning this off keeps prices in the recipe tooltip."] =
	"Mostra o dinheiro ao lado de cada receita. Desligado, os preços continuam na dica da receita." -- mt
L["Show prices on recipe rows"] = "Mostrar preços nas linhas de receitas" -- mt
L["Show recipe tooltip on hover"] = "Mostrar dica da receita ao passar o mouse" -- mt
L["Show the SkillUp tooltip beside the Professions window when hovering a recipe. Turn it off to keep the reagents clear."] =
	"Mostra a dica do SkillUp ao lado da janela de profissões ao passar o mouse sobre uma receita. Desligue para deixar os reagentes visíveis." -- mt

L["%d of %d"] = "%d de %d"
L["%d reagents have no price"] = "%d reagentes não têm preço"
L["%d to %d"] = "%d a %d"
L["%d, from %d to %d"] = "%d, de %d a %d"
L["%dd ago"] = "há %d d"
L["%s %d"] = "%s %d"
L["%s (%d): bundled %d, classic-db %d"] = "%s (%d): incluído %d, classic-db %d"
L["%s (%d): bundled %s, the trainer wants %d"] = "%s (%d): incluído %s, o instrutor pede %d"
L["%s (unlearned)"] = "%s (não aprendida)"
L["%s is at %s."] = "%s está em %s."
L["%s is in %s."] = "%s está em %s."
L["%s trainer"] = "Instrutor de %s"
L["%s until %d"] = "%s até %d"
L["%s, %d"] = "%s, %d"
L["%s, %s, to %d"] = "%s, %s, até %d"
L["%s, source unknown"] = "%s, origem desconhecida"
L["%s: %d moved, %d confirmed at a trainer, %d wrong."] = "%s: %d movidas, %d confirmadas com um instrutor, %d erradas."
L["+%d more"] = "+%d a mais"
L["/skillup skipped lists the recipes you skipped, with their IDs."] =
	"/skillup skipped lista as receitas que você pulou, com seus IDs."
L["/skillup unskip <recipe ID> shows one again, /skillup unskip all every one."] =
	"/skillup unskip <recipe ID> mostra uma de novo, /skillup unskip all mostra todas."
L["A Reagents tab on a merchant's window that lists the reagents your tracked routes still need from that merchant and their total cost. Buy them from the merchant's own window."] =
	"Uma aba Reagentes na janela do mercador que lista os reagentes que suas rotas seguidas ainda precisam desse mercador e o custo total. Compre-os na própria janela do mercador."
L["A material your professions gather costs what selling it would bring instead of nothing: its auction price after the 5% cut, or its vendor sell price if that is more. Used for the route and the costs on recipe rows. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"Um material que suas profissões coletam custa o que renderia vendê-lo, em vez de nada: o preço no leilão após a taxa de 5%, ou o preço de venda ao comerciante, se for maior. Usado na rota e nos custos das linhas de receita. Preços de leilão precisam do Auctionator/TradeSkillMaster / AHDB / Naowh Forever / Forever Ledger."
L["Keeps the shared Forever tracker where you put it. The grip at its top no longer drags it."] =
	"Mantém o rastreador Forever compartilhado onde você o colocou. A alça no topo não o arrasta mais."
L["Lock the tracker"] = "Travar o rastreador"

L["AH"] = "CL"
L["Add the start of each recipe's difficulty range. This is separate from the skill needed to learn it."] =
	"Mostra o início da faixa de dificuldade de cada receita. Isso é diferente da perícia necessária para aprendê-la."
L["Addon"] = "AddOn"
L["Also for this slot"] = "Também para este espaço"
L["Annotate trainer recipes"] = "Anotar receitas do instrutor"
L["Another craft makes this recipe, not yours."] = "Outra profissão cria esta receita, não a sua."
L["Another crafter"] = "Outro artesão"
L["At the %d cap: no trainer teaches the next rank."] = "No limite de %d: nenhum instrutor ensina o próximo nível."
L["At the cursor"] = "No cursor"
L["AtlasLoot is installed but not running: enable it in the AddOns list, or update it if out of date."] =
	"O AtlasLoot está instalado, mas não está ativo: ative-o na lista de AddOns ou atualize-o se estiver desatualizado."
L["Auction house"] = "Casa de leilões"
L["Auction price if higher"] = "Preço de leilão, se maior"
L["Auctionator hasn't seen these reagents yet: scan the auction house with it to price them."] =
	"O Auctionator ainda não viu estes reagentes: escaneie a casa de leilões com ele para precificá-los."
L["Auctionator's scan when the auction house opens is off: turn it on in Auctionator, Basic Options."] =
	'O escaneamento do Auctionator ao abrir a casa de leilões está desligado: ative-o no Auctionator, "Basic Options".'
L["Auctionator, %s"] = "Auctionator, %s"
L["Back"] = "Costas"
L["Beside the Professions window"] = "Ao lado da janela de profissões"
L["Buy %d %s"] = "Comprar %d %s"
L["Buy %s"] = "Comprar %s" -- mt
L["Buy %s at %d"] = "Comprar %s em %d" -- mt
L["Buy and read %s at %d"] = "Comprar e ler %s em %d"
L["Buy and read %s at %d (level %d)"] = "Comprar e ler %s em %d (nível %d)"
L["Buy reagents"] = "Comprar reagentes"
L["Buy reagents at the auction house"] = "Comprar reagentes na casa de leilões"
L["Buy these items on the Merchant tab."] = "Compre estes itens na aba Mercador." -- mt
L["Can learn it"] = "Pode aprender"
L["Cheapest skill-up"] = "Ponto de perícia mais barato"
L["Chest"] = "Torso"
L["Click for a waypoint to %s."] = "Clique para um ponto de referência até %s."
L["Click for a waypoint."] = "Clique para um ponto de referência."
L["Click to craft %d."] = "Clique para criar %d."
L["Click to open the recipe."] = "Clique para abrir a receita."
L["Click to show a recipe again."] = "Clique para mostrar uma receita de novo."
L["Close"] = "Fechar"
L["Compare the lowest known crafting cost per item with its Auctionator price after the 5% cut."] =
	"Compara o menor custo de criação conhecido por unidade com o preço do Auctionator após descontar a taxa de 5%." -- mt
L["Complete %s at %d"] = "Concluir %s em %d"
L["Complete %s at %d (level %d)"] = "Concluir %s em %d (nível %d)"
L["Complete %s first: you're at your cap."] = "Conclua %s primeiro: você está no limite."
L["Cost"] = "Custo"
L["Count what crafts sell for"] = "Contar o valor de venda das criações"
L["Craft %d %s"] = "Criar %d %s"
L["Craft %d of %d× %s"] = "Criar %d de %d× %s"
L["Craft %d× %s"] = "Criar %d× %s"
L["Craft %s"] = "Criar %s"
L["Craft"] = "Criar"
L["Craft next"] = "Criar a próxima"
L["Only show gear from my professions"] = "Mostrar apenas equipamentos das minhas profissões"
L["Crafted gear"] = "Equipamento criado"
L["Crafting cost: %s / Auctionator sale: %s"] = "Custo de criação: %s / Venda segundo o Auctionator: %s" -- mt
L["Crafts"] = "Criações"
L["Don't count it"] = "Não contar"
L["Dropped by"] = "Saque de"
L["Each"] = "Cada"
L["Every recipe that uses it"] = "Todas as receitas que o usam"
L["Fee"] = "Taxa"
L["Fees"] = "Taxas"
L["Feet"] = "Pés"
L["Finger"] = "Dedo"
L["First used at"] = "Usado a partir de"
L["Gather %d %s"] = "Coletar %d %s"
L["Gathering skill on nodes"] = "Perícia de coleta em nódulos e ervas"
L["Hands"] = "Mãos"
L["Have (bags and bank)"] = "Tem (bolsas e banco)"
L["Head"] = "Cabeça"
L["Herb and ore node tooltips show the skill they need and its colour at yours. Skinnable corpses show ? until the skinning rule is confirmed on Forever."] =
	"As dicas de ervas e nódulos de minério mostram a perícia necessária e sua cor no seu nível. Corpos esfoláveis mostram ? até a regra de esfolamento ser confirmada no Forever."
L["Install AtlasLoot to see the recipes vendors, quests and drops would add."] =
	"Instale o AtlasLoot para ver as receitas que comerciantes, missões e saques adicionariam."
L["Install QuestieDB and AtlasLoot to see where recipes, vendors and trainers are."] =
	"Instale o QuestieDB e o AtlasLoot para ver onde estão receitas, comerciantes e instrutores."
L["Install QuestieDB to see vendors, quests and trainers, with waypoints to them."] =
	"Instale o QuestieDB para ver comerciantes, missões e instrutores, com pontos de referência."
L["Its trainer should teach these at your skill now:"] = "O instrutor deve ensinar isto na sua perícia atual:"
L["Kept in the Auctionator list '%s'."] = 'Guardado na lista do Auctionator "%s".'
L["Latest Auctionator prices."] = "Preços mais recentes do Auctionator."
L["Latest Auctionator prices: rescan to update old prices."] =
	"Preços mais recentes do Auctionator: escaneie de novo para atualizar os antigos."
L["Learn a crafting profession to plan a route."] = "Aprenda uma profissão de criação para planejar uma rota."
L["Legs"] = "Pernas"
L["Level %d"] = "Nível %d"
L["Level %d %s"] = "Nível %d %s"
L["Made at"] = "Criado em"
L["Main hand"] = "Mão principal"
L["Missing reagents for this step."] = "Faltam reagentes para esta etapa."
L["Money on recipe rows"] = "Dinheiro nas linhas de receitas"
L["Nearest trainer"] = "Instrutor mais próximo"
L["Nearest vendor"] = "Comerciante mais próximo"
L["Neck"] = "Pescoço"
L["Need %d more %s"] = "Faltam %d %s"
L["Need a %s in your bags."] = "Você precisa de %s nas bolsas."
L["Needs %s %d"] = "Requer %s %d"
L["Needs %s, sells back %s"] = "Precisa de %s, rende %s"
L["Needs %s, sells back %s (incomplete)"] = "Precisa de %s, rende %s (incompleto)"
L["Net per craft"] = "Líquido por criação"
L["Newest recipes first"] = "Receitas mais recentes primeiro"
L["Next to the recipe"] = "Ao lado da receita"
L["No crafted gear for your level and class yet."] = "Ainda não há equipamento criado para seu nível e classe."
L["No crafted gear you can make yet. Tick the box above to see gear you cannot make."] =
	"Ainda não há equipamento que você possa criar. Marque a caixa acima para ver o que você não pode criar."
L["No skill data for this recipe yet."] = "Ainda não há dados de perícia para esta receita."
L["No trainer teaches this rank: a book does."] = "Nenhum instrutor ensina este nível: um livro ensina."
L["Preview recipe"] = "Prévia da receita" -- mt
L["No trainer teaches this rank: a quest does."] = "Nenhum instrutor ensina este nível: uma missão ensina."
L["Not this recipe"] = "Esta receita não"
L["Nothing priced you know skills up past %d."] = "Nada com preço que você conhece sobe a perícia além de %d."
L["Nothing to buy for this route."] = "Nada a comprar para esta rota."
L["Nothing to craft on this route."] = "Nada a criar nesta rota."
L["Nothing you know skills up past %d."] = "Nada que você conhece sobe a perícia além de %d."
L["Off hand"] = "Mão secundária"
L["On %s"] = "Em %s"
L["One line in chat the first time a new version loads."] =
	"Uma linha no bate-papo na primeira vez que uma nova versão carrega."
L["Open"] = "Abrir"
L["Open %s to craft from here."] = "Abra %s para criar daqui."
L["Open recipe"] = "Abrir receita"
L["Per craft"] = "Por criação"
L["Per skill-up"] = "Por ponto de perícia"
L["Per skill-up is the cost of one skill point. Per craft is what one craft costs or earns, shown on recipes that no longer give skill too."] =
	"Por ponto de perícia é o custo de um ponto. Por criação é quanto uma criação custa ou rende, mostrado também em receitas que não dão mais perícia."
L["Price"] = "Preço"
L["Prices"] = "Preços"
L["Profession reagents"] = "Reagentes de profissão"
L["Profit per craft"] = "Lucro por criação"
L["Profit per skill-up"] = "Lucro por ponto de perícia"
L["Quest"] = "Missão"
L["Quest giver"] = "Recrutador de missão"
L["Raises your skill cap to %d."] = "Eleva seu limite de perícia para %d."
L["Ranged"] = "Longo alcance"
L["Read %s at %d"] = "Ler %s em %d"
L["Read %s at %d (level %d)"] = "Ler %s em %d (nível %d)"
L["Read %s first: you're at your cap."] = "Leia %s primeiro: você está no limite."
L["Reagent tooltips"] = "Dicas de reagentes"
L["Reagents"] = "Reagentes"
L["Reagents  (have / need)"] = "Reagentes  (tem / precisa)"
L["Reagents for"] = "Reagentes para"
L["Reagents in hand"] = "Reagentes em mãos"
L["Reagents still needed"] = "Reagentes que faltam"
L["Recipe rows"] = "Linhas de receita"
L["Recipe tooltip position"] = "Posição da dica de receita"
L["Recipes from vendors, quests and drops that would carry it on:"] =
	"Receitas de comerciantes, missões e saques que permitiriam continuar:"
L["Required skill, skill-up chance and cost on profession trainer recipes, and which one is best to train next for your route."] =
	"Perícia necessária, chance de ponto e custo nas receitas dos instrutores de profissão, e qual é melhor treinar em seguida para sua rota."
L["Requires"] = "Requer"
L["Replan"] = "Replanejar"
L["Resizes the Shopping list and its copy window, and changes the size of reagent text on SkillUp profession pages."] =
	"Redimensiona a lista de compras e sua janela de cópia e altera o tamanho do texto dos reagentes nas páginas de profissões do SkillUp." -- mt
L["Route"] = "Rota"
L["Route and trainer"] = "Rota e instrutor"
L["Route incomplete: %d recipes left out because their costs or sale values are unknown."] =
	"Rota incompleta: %d receitas excluídas porque seus custos ou valores de venda são desconhecidos."
L["Route needs"] = "A rota precisa"
L["Route: %d/%d · %s to %d"] = "Rota: %d/%d · %s até %d"
L["Sales"] = "Vendas"
L["Scales the shared Forever tracker. 100% matches the game's own tracker."] =
	"Ajusta o tamanho do rastreador Forever compartilhado. 100% corresponde ao rastreador do jogo."
L["Scan the auction house with Auctionator, or visit a vendor, to price reagents."] =
	"Escaneie a casa de leilões com o Auctionator ou visite um comerciante para precificar reagentes."
L["Scroll"] = "Receita"
L["Search"] = "Procurar"
L["Sells for"] = "Vende por"
L["Sells for x%g"] = "Vende por x%g"
L["Set waypoint"] = "Definir ponto de referência"
L["Shift-click to link the scroll."] = "Shift-clique para vincular a receita."
L["Shift: used in %d of your recipes"] = "Shift: usado em %d das suas receitas"
L["Shoulder"] = "Ombros"
L["Show again: %s"] = "Mostrando de novo: %s"
L["Show gear I cannot make yet"] = "Mostrar equipamento que ainda não posso criar"
L["Show prices on crafted item tooltips"] = "Mostrar preços nas dicas de itens criados" -- mt
L["Show profession routes in the objective tracker. Hiding them keeps your tracked professions and targets."] =
	"Mostra rotas de profissão no rastreador de objetivos. Ocultá-las mantém suas profissões rastreadas e metas."
L["Show skill on recipe rows"] = "Mostrar perícia nas linhas"
L["Show skill range start on rows"] = "Mostrar início da faixa nas linhas"
L["Show the merchant Reagents tab"] = "Mostrar a aba Reagentes do mercador"
L["Show the crafted gear tab"] = "Mostrar a aba de equipamento criado"
L["Show the levelling route tab"] = "Mostrar a aba da rota de evolução"
L["Show tracked professions"] = "Mostrar profissões rastreadas"
L["Skill  %d/%d     Target"] = "Perícia  %d/%d     Meta"
L["Skill points a craft"] = "Pontos de perícia por criação"
L["Skill range start"] = "Início da faixa"
L["Skill range starts at %d"] = "A faixa começa em %d"
L["Skill-up chance"] = "Chance de ponto de perícia"
L["Skill-up chance and cost per skill-up at the right of each recipe."] =
	"Chance de ponto de perícia e custo por ponto à direita de cada receita."
L["Skill-up chance: %d%%"] = "Chance de ponto de perícia: %d%%"
L["SkillUp report"] = "Relatório do SkillUp"
L["Skipped (%d)"] = "Puladas (%d)"
L["Skipped (%d):"] = "Puladas (%d):"
L["Sold by"] = "Vendido por"
L["Sort recipes"] = "Classificar receitas"
L["Source"] = "Origem"
L["Source unknown"] = "Origem desconhecida"
L["Stop tracking"] = "Não rastrear"
L["Subtract what the crafted item sells for from its cost. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger, are after the 5% cut, and may not sell."] =
	"Subtrai do custo o valor de venda do item criado. Preços de leilão precisam do Auctionator/TradeSkillMaster / AHDB / Naowh Forever / Forever Ledger, são após a taxa de 5% e podem não vender."
L["Taught by %s trainers."] = "Ensinada por instrutores de %s."
L["The place this recipe is taught isn't known yet."] = "Ainda não se sabe onde esta receita é ensinada."
L["The rest comes from a vendor or your gathering."] = "O resto vem de um comerciante ou da sua coleta."
L["The route asks for %d to reach %d in 9 runs of 10; a worse run needs more."] =
	"A rota conta com %d para chegar a %d em 9 de 10 vezes; com menos sorte, serão necessários mais."
L["The source of this recipe isn't known."] = "A origem desta receita é desconhecida."
L["To buy"] = "A comprar"
L["Tool"] = "Ferramenta"
L["Tooltips and sorting"] = "Dicas e classificação"
L["Track"] = "Rastrear"
L["Tracker scale"] = "Tamanho do rastreador"
L["Train %s"] = "Treinar %s"
L["Train %s at %d"] = "Treinar %s em %d"
L["Train %s at %d (level %d)"] = "Treinar %s em %d (nível %d)"
L["Train %s first."] = "Treine %s primeiro."
L["Train %s first: you're at your cap."] = "Treine %s primeiro: você está no limite."
L["Trinket"] = "Berloque"
L["Update QuestieDB to see vendors, quests and trainers, with waypoints to them."] =
	"Atualize o QuestieDB para ver comerciantes, missões e instrutores, com pontos de referência."
L["Used in"] = "Usado em"
L["Value gathered materials at what they'd sell for"] = "Avaliar materiais coletados pelo valor de venda"
L["Vendor"] = "Comerciante"
L["Vendor reagents"] = "Reagentes de comerciante"
L["Vendor sell price"] = "Preço de venda ao comerciante"
L["Visit a vendor to price reagents. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"Visite um comerciante para precificar reagentes. Preços de leilão precisam do Auctionator/TradeSkillMaster / AHDB / Naowh Forever / Forever Ledger."
L["Waist"] = "Cintura"
L["Waypoint to a trainer"] = "Ponto de referência até um instrutor"
L["Waypoint to a vendor: %s"] = "Ponto de referência até um comerciante: %s"
L["Waypoint to the quest giver: %s"] = "Ponto de referência até o recrutador: %s"
L["What's new after an update"] = "Novidades após uma atualização"
L["Where the tooltip goes when you hover a recipe. Beside the window, it stays clear of the reagents."] =
	"Onde a dica aparece ao passar o cursor sobre uma receita. Ao lado da janela, ela não cobre os reagentes."
L["Window scale"] = "Escala da janela" -- mt
L["World drop"] = "Espólio do Mundo"
L["Wrist"] = "Pulsos"
L["You have it"] = "Você tem"
L["You have this book: read it."] = "Você tem este livro: leia-o."
L["You know it"] = "Você conhece"
L["You: %d"] = "Você: %d"
L["Your bags allow %d of the route's %d."] = "Suas bolsas permitem %d dos %d da rota."
L["Your bags and bank have enough."] = "Suas bolsas e banco têm o suficiente."
L["can't identify the profession %s (%s); please report it."] =
	"profissão %s (%s) não identificada; por favor, informe."
L["couldn't add tracked reagents to the objective tracker; please report it."] =
	"não foi possível adicionar os reagentes rastreados ao rastreador de objetivos; por favor, informe."
L["crafts"] = "criações"
L["drop"] = "saque"
L["every skipped recipe is back in the route."] = "todas as receitas puladas voltaram à rota."
L["files are missing: restart the game (not /reload) after updating."] =
	"faltam arquivos: reinicie o jogo (não /reload) após atualizar."
L["for %s"] = "para %s"
L["gather"] = "coleta"
L["green"] = "verde"
L["grey"] = "cinza"
L["item %d"] = "item %d"
L["level %d"] = "nível %d"
L["makes %d %s"] = "cria %d %s"
L["no price"] = "sem preço"
L["no skipped recipes: right-click a step on the route page and choose Not this recipe."] =
	'nenhuma receita pulada: clique com o botão direito numa etapa da página da rota e escolha "Esta receita não".'
L["no trainer requirements to check."] = "nenhum requisito de instrutor para verificar."
L["none"] = "nenhum"
L["nothing to search for here: what's missing comes from a vendor or your gathering."] =
	"nada para procurar aqui: o que falta vem de um comerciante ou da sua coleta."
L["open a profession first."] = "abra uma profissão primeiro."
L["open the auction house's Buy tab, then search again."] = "abra a aba Comprar da casa de leilões e procure de novo."
L["orange"] = "laranja"
L["over 3 weeks ago"] = "há mais de 3 semanas"
L["profession %d"] = "profissão %d"
L["quest"] = "missão"
L["recipe %d"] = "receita %d"
L["route set to %s, %s."] = "rota definida até %s, %s."
L["searching for %s: you need %d more."] = "procurando %s: faltam %d."
L["sorting failed and has been turned off: %s"] = "a classificação falhou e foi desligada: %s"
L["the %s book"] = "o livro %s"
L["the %s quest"] = "a missão %s"
L["the reagent names are still loading; search again in a moment."] =
	"os nomes dos reagentes ainda estão carregando; procure de novo em instantes."
L["today"] = "hoje"
L["tracked, but the objective tracker section isn't attached; please report it."] =
	"rastreado, mas a seção do rastreador de objetivos não está fixada; por favor, informe."
L["unknown age"] = "idade desconhecida"
L["unknown location"] = "local desconhecido"
L["updated to %s. %s"] = "atualizado para %s. %s"
L["vendor"] = "comerciante"
L["waypoint set to %s, %s."] = "ponto de referência definido até %s, %s."
L["world drop"] = "espólio do mundo"
L["yellow"] = "amarelo"
L["you gather it (%s)"] = "você coleta (%s)"
L["you gather it (%s), valued at its AH price"] = "você coleta (%s), avaliado pelo preço na CL"
L["you gather it (%s), valued at its vendor sell price"] =
	"você coleta (%s), avaliado pelo preço de venda ao comerciante"
L["your bags and bank already hold the reagents for that many."] =
	"suas bolsas e banco já têm os reagentes para essa quantidade."
L["No step yet: learn or train a %s recipe that skills up."] =
	"Nenhum passo ainda: aprenda ou treine uma receita de %s que suba a habilidade."
L["Show thresholds bar on the recipe"] = "Mostrar a barra de limites na receita" -- mt
L["The orange, yellow, green and grey thresholds and where your skill sits, under the recipe in the Professions window. Turn it off if it covers the reagents."] =
	"Os limites laranja, amarelo, verde e cinza e onde sua perícia está, sob a receita na janela de profissões. Desative se cobrir os reagentes." -- mt
L["%s (%s to %d)"] = "%s (%s até %d)" -- mt
L["Buying for %s"] = "Comprando para %s" -- mt
L["  %d items have no price yet"] = "  %d itens ainda não têm preço"
L["%d x %s - %s each"] = "%d x %s - %s cada"
L["%d x %s - price unknown"] = "%d x %s - preço desconhecido"
L["%s to %d"] = "%s a %d"
L[" · "] = " · "
L[", "] = ", "
L[", price seen %d days ago"] = ", preço visto há %d dias"
L["/skillup export - show the trainer requirements this character has seen, to paste into a report"] =
	"/skillup export - mostra os requisitos de instrutor que este personagem viu, para colar em um relatório"
L["/skillup issue - report a bug or request a feature with a ready-made GitHub issue link"] =
	"/skillup issue - relata um erro ou pede um recurso com um link de issue do GitHub pronto"
L["/skillup report - show a report to copy into a bug report"] =
	"/skillup report - mostra um relatório para copiar em um relatório de erro"
L[": "] = ": "
L["A buy trip needs Shortest Path Forever."] = "Uma viagem de compra precisa do Shortest Path Forever."
L["Copy list"] = "Copiar lista"
L["Copy shopping list"] = "Copiar lista de compras"
L["Gather"] = "Coleta"
L["Need %d, have %d, missing %d  %s  %s each  %s"] = "Precisa %d, tem %d, faltam %d  %s  %s cada  %s"
L["No tracked profession"] = "Nenhuma profissão rastreada"
L["No vendor or trainer on the shopping list has a known location."] =
	"Nenhum comerciante ou instrutor da lista de compras tem um local conhecido."
L["Nothing is missing from the shopping list."] = "Não falta nada na lista de compras."
L["Nothing to buy"] = "Nada para comprar"
L["Plan buy trip"] = "Planejar compra"
L["Plan this route again from today's prices and recipes."] =
	"Planeje esta rota novamente com os preços e receitas de hoje."
L["Shopping list"] = "Lista de compras"
L["Shortest Path Forever cannot plan the full trip; setting a waypoint to the first stop."] =
	"O Shortest Path Forever não consegue planejar a viagem inteira; definindo um ponto de referência até a primeira parada."
L["Shortest Path Forever is needed to plan the full trip; setting a waypoint to the first stop."] =
	"O Shortest Path Forever é necessário para planejar a viagem inteira; definindo um ponto de referência até a primeira parada."
L["SkillUp Forever shopping list"] = "Lista de compras do SkillUp Forever"
L["The text is selected. Press Ctrl+C (Cmd+C on a Mac) to copy it."] =
	"O texto está selecionado. Pressione Ctrl+C (Cmd+C no Mac) para copiá-lo."
L["Total for priced items: "] = "Total dos itens com preço: "
L["Unknown"] = "Desconhecido"
L["no trainer requirement seen yet: open a profession trainer, then try again."] =
	"nenhum requisito de instrutor visto ainda: abra um instrutor de profissão e tente de novo."
L["on %s"] = "em %s"
L["price unknown"] = "preço desconhecido"
L["Unpin recipe"] = "Desafixar receita" -- mt
L["Pin for skill-ups"] = "Fixar para ganhar perícia" -- mt
L["Right-click to pin or skip this recipe."] = "Clique com o botão direito para fixar ou ignorar esta receita." -- mt
L["Unpin: %s"] = "Desafixar: %s" -- mt
L["Pinned for skill-ups."] = "Fixada para ganhar perícia." -- mt
L["Skill range unknown."] = "Faixa de perícia desconhecida." -- mt
L["Already grey: no skill-ups."] = "Já está cinza: não concede perícia." -- mt
L["Requires skill %d."] = "Requer perícia %d." -- mt
L["Learn this recipe first."] = "Aprenda esta receita primeiro." -- mt
L["Reagents not priced yet."] = "Reagentes ainda sem preço." -- mt
L["Outside this route or a newer pin takes priority."] =
	"Fora desta rota ou uma receita fixada mais recentemente tem prioridade." -- mt
L["Pinned: %s"] = "Fixada: %s" -- mt
L["The newest pin takes priority where skill ranges overlap."] =
	"A receita fixada mais recentemente tem prioridade quando as faixas se sobrepõem." -- mt
L["Pinned (%d)"] = "Fixadas (%d)" -- mt
L["crafted"] = "fabricado" -- mt
L["List unlearned recipes"] = "Listar receitas não aprendidas"
L["Adds the recipes of the open profession you have not learned under an Unlearned divider, greyed and marked with a trainer or recipe item and the skill it asks. Click a row to preview the recipe."] =
	"Adiciona as receitas da profissão aberta que você não aprendeu sob um divisor Não aprendida, em cinza e marcadas com um instrutor ou uma receita e a perícia exigida. Clique em uma linha para ver a prévia da receita."
L["Not learned · %s"] = "Não aprendida · %s"
L["Trainer"] = "Instrutor"
L["Recipe item"] = "Receita"
L["listing unlearned recipes failed: %s"] = "falha ao listar receitas não aprendidas: %s"
L["Nothing on this route can be gathered, fished or looted by you, so the switch changes nothing for it."] =
	"Nesta rota você não pode coletar, pescar nem saquear criaturas, então a opção não muda nada." -- mt
L["Loot %d %s from creatures"] = "Saquear %d %s de criaturas" -- mt
L["you loot it from creatures"] = "você o saqueia de criaturas" -- mt
L["you loot it from creatures, valued at its AH price"] =
	"você o saqueia de criaturas, avaliado pelo preço de leilão" -- mt
L["you loot it from creatures, valued at its vendor sell price"] =
	"você o saqueia de criaturas, avaliado pelo preço de venda ao comerciante" -- mt
L["Shift-click crafts all %d."] = "Shift-clique cria todos os %d." -- mt
L["The game's Craft button is not ready for this recipe."] =
	"O botão Criar do jogo não está pronto para esta receita." -- mt
L["vendor, limited stock"] = "vendedor, estoque limitado" -- mt
L["Sells %d at a time"] = "Vende %d por vez" -- mt
L["This route is mostly %s: %d recipes are left out until their costs or sale values are known."] =
	"Esta rota usa principalmente %s: %d receitas são excluídas até que seus custos ou valores de venda sejam conhecidos."
L["Price self-supplied reagents at auction values"] = "Price self-supplied reagents at auction values" -- mt
L["A reagent you gather, loot or already own costs what selling it would bring - its auction price after the 5% cut, or its vendor sell price if that is more - instead of counting as free. With no market price it stays unpriced rather than free. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"A reagent you gather, loot or already own costs what selling it would bring - its auction price after the 5% cut, or its vendor sell price if that is more - instead of counting as free. With no market price it stays unpriced rather than free. Auction prices need Auctionator/TradeSkillMaster / AHDB / Naowh Forever / Forever Ledger." -- mt

-- Shared debug log (ForeverCore's Core/Log.lua).
L["Only buffs for your level"] = "Apenas melhorias para o seu nível"
L["Lists only the recipes whose product is a buff you can use at your level: elixirs, flasks, Well Fed food, protection potions, stones, oils and armour kits. Highest required level first. Learned recipes come first, then unlearned ones when those are listed."] =
	"Lista apenas as receitas cujo produto é uma melhoria que você pode usar no seu nível: elixires, frascos, comida de Bem Alimentado, poções de proteção, pedras, óleos e kits de armadura. Maior nível exigido primeiro. Receitas aprendidas primeiro, depois as não aprendidas quando elas são listadas."
L["%s: %s"] = "%s: %s" -- mt
L["%s drops in %s"] = "%s cai em %s" -- mt
L["Made by %s %d"] = "Feito por %s %d" -- mt
L["Made by %s"] = "Feito por %s" -- mt
L["%s at %d"] = "%s em %d" -- mt
L["A tab at the bottom of the Professions window listing the buff consumables this profession makes, by the skill they unlock at and what each one is for. It opens from the SkillUp side tab, beside the route and crafted gear tabs."] =
	"Uma aba na parte inferior da janela de profissões que lista os consumíveis de bônus que esta profissão fabrica, pela perícia em que são desbloqueados e para que servem. Ela abre pela aba lateral do SkillUp, ao lado das abas de rota e equipamento fabricado." -- mt
L["A tab at the bottom of the Professions window listing the newest crafted item this character can equip in each slot. It opens from the SkillUp side tab, beside the route and buffs tabs."] =
	"Uma aba na parte inferior da janela de profissões com o item fabricado mais recente que este personagem pode equipar em cada espaço. Ela abre pela aba lateral do SkillUp, ao lado das abas de rota e bônus." -- mt
L["A tab at the bottom of the Professions window with a route to your target skill and its reagents. It opens from the SkillUp side tab, beside the crafted gear and buffs tabs. Tracked professions stay in the objective tracker either way."] =
	"Uma aba na parte inferior da janela de profissões com uma rota até sua perícia alvo e seus reagentes. Ela abre pela aba lateral do SkillUp, ao lado das abas de equipamento fabricado e bônus. Profissões rastreadas continuam no rastreador de objetivos de qualquer forma." -- mt
L["Above your level"] = "Acima do seu nível" -- mt
L["Buffs"] = "Bônus" -- mt
L["Known"] = "Conhecido" -- mt
L["Later"] = "Mais tarde" -- mt
L["Learn now"] = "Aprender agora" -- mt
L["No buff items for your level yet."] = "Ainda não há itens de bônus para o seu nível." -- mt
L["Only for level %d"] = "Apenas para nível %d" -- mt
L["Show the buffs tab"] = "Mostrar a aba de bônus" -- mt
L["SkillUp"] = "SkillUp" -- mt
L["This profession makes no buff items."] = "Esta profissão não fabrica itens de bônus." -- mt
L["spell %d"] = "feitiço %d" -- mt
L["Buffs by %s skill"] = "Bônus por %s" -- mt
L["Skill  %d/%d"] = "Perícia  %d/%d" -- mt
L["Other crafters"] = "Outros artesãos" -- mt
L["No profession here makes buff items."] = "Nenhuma profissão fabrica itens de bônus." -- mt
L["Latest TradeSkillMaster prices."] = "Preços mais recentes do TradeSkillMaster." -- mt
L["TradeSkillMaster"] = "TradeSkillMaster" -- mt
L["TradeSkillMaster has no price for these reagents: update its AuctionDB with the TSM desktop app."] =
	"O TradeSkillMaster não tem preço para estes reagentes: atualize o AuctionDB com o aplicativo de desktop do TSM." -- mt
L["Update TradeSkillMaster's AuctionDB with the TSM desktop app, or visit a vendor, to price reagents."] =
	"Atualize o AuctionDB do TradeSkillMaster com o aplicativo de desktop do TSM, ou visite um vendedor, para precificar os reagentes." -- mt
L["Waiting for Questie to finish loading."] = "Aguardando o Questie terminar de carregar."
L["Nothing is tracked for %s."] = "Nada está sendo acompanhado para %s." -- mt
L["+%d more to train"] = "+%d mais para aprender" -- mt
L["Also train"] = "Também aprender" -- mt
L["Auctionator list: %s. Open the auction house, Shopping tab, pick it and Search; buy each row with a click."] =
	"Lista do Auctionator: %s. Abra a casa de leilões, a aba Compras, escolha a lista e Buscar; compre cada linha com um clique."
L["On (the default), a reagent you could gather, fish or loot from creatures is bought at a vendor or the auction house. Off, getting it yourself costs nothing."] =
	"Ativado (padrão): um reagente que você poderia coletar, pescar ou saquear de criaturas é comprado de um vendedor ou da casa de leilões. Desativado: obtê-lo você mesmo não custa nada."
L["On (the default), a reagent you could gather, fish or loot from creatures is bought at a vendor or the auction house. Off, getting it yourself costs what it would sell for."] =
	"Ativado (padrão): um reagente que você poderia coletar, pescar ou saquear de criaturas é comprado de um vendedor ou da casa de leilões. Desativado: obtê-lo você mesmo custa o que ele venderia."
L["Shift + wheel, or drag, scrolls the timeline sideways."] =
	"Shift + roda, ou arrastar, rola a linha do tempo para os lados."
L["Timeline"] = "Linha do tempo"
L["Turning Buy reagents on writes an Auctionator list with every auction reagent still missing."] =
	"Ativar Comprar reagentes grava uma lista do Auctionator com todos os reagentes de leilão ainda faltando."
L["Without Auctionator, a recipe's Search button fills the game's own auction box one reagent at a time."] =
	"Sem o Auctionator, o botão Buscar de uma receita preenche a caixa de leilões do jogo, um reagente por vez."
L["%s needs ForeverCore. Install it from CurseForge, or choose Reinstall on ForeverCore in the CurseForge app."] =
	"%s precisa do ForeverCore. Instale-o pelo CurseForge ou escolha Reinstalar no ForeverCore no aplicativo CurseForge." -- mt
L["%s: the installed ForeverCore is another addon (%s). Remove it and install ForeverCore from CurseForge."] =
	"%s: o ForeverCore instalado é outro AddOn (%s). Remova-o e instale o ForeverCore pelo CurseForge." -- mt
L["%s: ForeverCore is turned off. Enable it in the AddOns list to fix this."] =
	"%s: o ForeverCore está desativado. Ative-o na lista de AddOns para corrigir isso." -- mt
L["%s: %s is out of date. Update it to fix this."] = "%s: %s está desatualizado. Atualize-o para corrigir isso." -- mt
L["%s: %s are out of date. Update them to fix this."] = "%s: %s estão desatualizados. Atualize-os para corrigir isso." -- mt
L["%s could not start. Reinstall %s to fix this."] = "%s não pôde iniciar. Reinstale %s para corrigir isso." -- mt
L["Region sale average"] = "Média regional de vendas"
L["Region sale average if higher"] = "Média regional de vendas se for maior"
L["Region sale averages need TradeSkillMaster and its desktop app. They estimate value from reported regional sales and purchases, with the vendor price as a floor. They do not guarantee a sale."] =
	"As médias regionais de vendas exigem TradeSkillMaster e seu aplicativo de desktop. Elas estimam o valor com compras e vendas regionais registradas, com o preço de venda ao comerciante como mínimo. Elas não garantem uma venda."

L["Counts include spares for an estimated %d%% chance to finish the whole route."] =
	"As quantidades incluem reservas para uma chance estimada de %d%% de concluir toda a rota." -- mt
L["Restock visit cost"] = "Custo de uma visita de reabastecimento" -- mt
L["Not counted"] = "Não contabilizado" -- mt
L["What one trip to buy more reagents is worth, in copper, when a run takes more crafts than planned. It is added to that reagent's purchase price only when it happens. Leave it at zero to count no trip."] =
	"Quanto vale em cobre uma viagem para comprar mais reagentes quando uma sequência exige mais fabricações do que o planejado. Só é somado ao preço de compra desse reagente quando acontece. Deixe em zero para não contar nenhuma viagem." -- mt
L["%s (%s)"] = "%s (%s)"
L["%s profit per craft"] = "%s de lucro por criação"
L["%s profit per skill-up"] = "%s de lucro por ponto de habilidade"
L["Auction price"] = "Preço de leilão"
L["Auction prices from"] = "Preços de leilão de"
L["Auctionator"] = "Auctionator"

L["Skill %d to %d, %s"] = "Perícia de %d a %d, %s" -- mt
L["Skill %d to %d, %s, at %s"] = "Perícia de %d a %d, %s, em %s" -- mt
L["%s, uses materials you have"] = "%s, usa materiais que você já tem" -- mt
L["Unlearned recipe order"] = "Ordem das receitas não aprendidas" -- mt
L["How recipes you have not learned are ordered. Learned recipes keep the selected recipe order."] =
	"Ordem das receitas que você ainda não aprendeu. As receitas aprendidas mantêm a ordem selecionada." -- mt
L["TSM regional sales per day"] = "Vendas regionais por dia segundo o TSM" -- mt
L["Average sold per auction house in your region, reported by TSM."] =
	"Quantidade média vendida por casa de leilões na sua região, informada pelo TSM." -- mt

L["Open %s from your spellbook."] = "Abra %s pelo seu grimório."

L["Recipes on Shift"] = "Receitas com Shift" -- mt
L["Show recipes on Shift or always. Off hides reagent details, including route needs."] =
	"Mostra receitas com Shift ou sempre. Desativado oculta os detalhes de reagentes, incluindo as necessidades das rotas." -- mt
L["Show route needs on item tooltips"] = "Mostrar necessidades das rotas nas dicas de itens" -- mt
L["Show how much of an item your tracked routes still need. Turn this off to keep recipe details without the route line."] =
	"Mostra quanto de um item suas rotas acompanhadas ainda precisam. Desative para manter os detalhes de receitas sem a linha da rota." -- mt

L["Raises yellow and green skill-up chances by 4% of the base chance per Working Overtime rank, for a 20% increase at five ranks. It fits 408 logged crafts at five ranks; the lower ranks are an estimate. This starts off, so chances use the base formula."] =
	"Aumenta a chance de ganhar perícia com receitas amarelas e verdes em 4% da chance base por grau de Working Overtime, chegando a 20% com cinco graus. Esta estimativa corresponde a 408 fabricações registradas com cinco graus; os graus inferiores são uma extrapolação. Isto começa desativado, então as chances usam a fórmula básica." -- mt
L["Craft counts and shopping quantities are estimates. You may need more reagents."] =
	"As quantidades de criações e compras são estimativas. Você pode precisar de mais reagentes." -- mt
L["Include Working Overtime estimate"] = "Incluir estimativa de Working Overtime" -- mt

L["No trainer of your faction teaches this recipe."] = "Nenhum instrutor da sua facção ensina esta receita." -- mt
L["%s (level %d)"] = "%s (nível %d)" -- mt

L["Highest craft profit"] = "Maior lucro por criação" -- mt

L["AHDB"] = "AHDB" -- mt

L["Naowh Forever"] = "Naowh Forever" -- mt

L["AHDB, %s"] = "AHDB, %s" -- mt

L["Naowh Forever, %s"] = "Naowh Forever, %s" -- mt

L["Forever Ledger"] = "Forever Ledger" -- mt

L["Forever Ledger, %s"] = "Forever Ledger, %s" -- mt

L["you loot it from creatures, would sell for %s"] = "você saqueia de criaturas, venderia por %s" -- mt

L["you gather it (%s), would sell for %s"] = "você coleta (%s), venderia por %s" -- mt

L["Scan the auction house with AHDB, or visit a vendor, to price reagents."] =
	"Faça uma varredura na casa de leilões com AHDB ou visite um comerciante para obter preços de reagentes." -- mt

L["Update Naowh Forever's auction data, or visit a vendor, to price reagents."] =
	"Atualize os dados de leilões do Naowh Forever ou visite um comerciante para obter preços de reagentes." -- mt

L["Run a full scan in Forever Ledger, or visit a vendor, to price reagents."] =
	"Run a full scan in Forever Ledger, or visit a vendor, to price reagents." -- mt

L["Choose Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger. The chosen price wins; the others fill gaps. Tooltips show the observation's age when known."] =
	"Escolha Auctionator, TradeSkillMaster, AHDB, Naowh Forever ou Forever Ledger. O preço escolhido tem prioridade; os outros preenchem as lacunas. As dicas mostram a idade da observação quando conhecida." -- mt

L["Sort recipes in one list, learned first, then unlearned. Highest craft profit includes grey recipes. Default restores categories."] =
	"Ordena receitas em uma lista, aprendidas primeiro, depois não aprendidas. Maior lucro por criação inclui receitas cinzas. Padrão restaura as categorias." -- mt

L["These reagents have no vendor price. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"Estes reagentes não têm preço de comerciante. Preços de leilão precisam do Auctionator/TradeSkillMaster, AHDB, Naowh Forever, Forever Ledger." -- mt
L["Select %s in the recipe list first."] = "Selecione %s na lista de receitas primeiro." -- mt

L["Show reagent search"] = "Mostrar a busca de reagentes"
L["Click Search in the Professions window to find missing reagents. Without Auctionator, each click fills the auction house search box with the next reagent."] =
	"Clique em Buscar na janela de profissões para encontrar os reagentes que faltam. Sem Auctionator, cada clique coloca o próximo reagente no campo de busca da casa de leilões."
L["Keep Auctionator shopping lists"] = "Manter listas de compras do Auctionator"
L["Save lists for tracked routes set to Buy reagents and for recipe searches. Turn this off to stop saving lists and keep using Search."] =
	"Salva listas para rotas acompanhadas com a opção Comprar reagentes e para buscas de receitas. Desative para parar de salvar listas e continuar usando a busca."

L["Price route"] = "Consultar preços da rota" -- mt
L["Search for missing or old reagent prices using a temporary Auctionator shopping list."] =
	"Busca preços de reagentes ausentes ou desatualizados com uma lista de compras temporária do Auctionator." -- mt
L["Price route requires Auctionator."] = "O Auctionator é necessário para consultar os preços da rota." -- mt
L["Wait for Auctionator to finish searching."] = "Aguarde o Auctionator concluir a busca." -- mt
L["No missing or old reagent prices."] = "Todos os preços dos reagentes estão atualizados." -- mt
L["Auctionator could not start the route search."] = "O Auctionator não conseguiu iniciar a busca da rota." -- mt
L["Farm gathered materials in Gathering Guide"] = "Coletar materiais no Gathering Guide" -- mt
L["The list keeps the game's own order while the gamepad interface is on."] =
	"A lista mantém a ordem do próprio jogo enquanto a interface de controle estiver ativa." -- mt


end
FT.embedded.SkillUpForever:Add("SkillUpForever", Component, "Locales/ptBR.lua")
