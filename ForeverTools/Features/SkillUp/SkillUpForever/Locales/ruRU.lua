-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
 -- Machine translated (2026-10-16); corrections welcome: https://github.com/cjber/skillup-forever/issues/new?template=translation.yml
local _, ns = ...
if GetLocale() ~= "ruRU" then
	return
end
local L = ns.L
L["SkillUp's page stays visible under a Professions skin."] =
	"Страница SkillUp остаётся видимой под скином профессий." -- mt
L["Show money beside each recipe. Turning this off keeps prices in the recipe tooltip."] =
	"Показывать деньги рядом с каждым рецептом. Если выключить, цены останутся в подсказке рецепта." -- mt
L["Show prices on recipe rows"] = "Показывать цены в строках рецептов" -- mt
L["Show recipe tooltip on hover"] = "Показывать подсказку рецепта при наведении" -- mt
L["Show the SkillUp tooltip beside the Professions window when hovering a recipe. Turn it off to keep the reagents clear."] =
	"Показывать подсказку SkillUp рядом с окном профессий при наведении на рецепт. Выключите, чтобы не закрывать реагенты." -- mt

L["%d of %d"] = "%d из %d"
L["%d reagents have no price"] = "У %d реагентов нет цены"
L["%d to %d"] = "%d–%d"
L["%d, from %d to %d"] = "%d, с %d до %d"
L["%dd ago"] = "%d дн. назад"
L["%s %d"] = "%s %d"
L["%s (%d): bundled %d, classic-db %d"] = "%s (%d): в аддоне %d, classic-db %d"
L["%s (%d): bundled %s, the trainer wants %d"] = "%s (%d): в аддоне %s, учитель требует %d"
L["%s (unlearned)"] = "%s (не изучено)"
L["%s is at %s."] = "%s находится здесь: %s."
L["%s is in %s."] = "%s находится в зоне %s."
L["%s trainer"] = "Учитель (%s)"
L["%s until %d"] = "%s до %d"
L["%s, %d"] = "%s, %d"
L["%s, %s, to %d"] = "%s, %s, до %d"
L["%s, source unknown"] = "%s, источник неизвестен"
L["%s: %d moved, %d confirmed at a trainer, %d wrong."] =
	"%s: перемещено %d, подтверждено у учителя %d, неверно %d."
L["+%d more"] = "и еще %d"
L["/skillup skipped lists the recipes you skipped, with their IDs."] =
	"/skillup skipped показывает пропущенные рецепты с их ID."
L["/skillup unskip <recipe ID> shows one again, /skillup unskip all every one."] =
	"/skillup unskip <recipe ID> возвращает один рецепт, /skillup unskip all — все."
L["A Reagents tab on a merchant's window that lists the reagents your tracked routes still need from that merchant and their total cost. Buy them from the merchant's own window."] =
	"Вкладка «Реагенты» в окне торговца со списком реагентов, которые ещё нужны вашим отслеживаемым маршрутам у этого торговца, и их общей стоимостью. Покупайте их в окне торговца."
L["A material your professions gather costs what selling it would bring instead of nothing: its auction price after the 5% cut, or its vendor sell price if that is more. Used for the route and the costs on recipe rows. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"Материал, который добывают ваши профессии, стоит столько, сколько принесла бы его продажа, а не ноль: цена на аукционе за вычетом 5% комиссии или цена продажи торговцу, если она выше. Учитывается в маршруте и стоимости в строках рецептов. Для цен аукциона нужен Auctionator, TradeSkillMaster, AHDB, Naowh Forever или Forever Ledger."
L["Keeps the shared Forever tracker where you put it. The grip at its top no longer drags it."] =
	"Оставляет общий трекер Forever там, где вы его поставили. Ручка сверху больше его не перетаскивает."
L["Lock the tracker"] = "Закрепить трекер"

L["AH"] = "Аук."
L["Add the start of each recipe's difficulty range. This is separate from the skill needed to learn it."] =
	"Показывает начало диапазона сложности каждого рецепта. Это не навык, нужный для изучения."
L["Addon"] = "Модификация"
L["Also for this slot"] = "Еще для этой ячейки"
L["Annotate trainer recipes"] = "Подсказки к рецептам учителя"
L["Another craft makes this recipe, not yours."] =
	"Этот рецепт создает другая профессия, не ваша."
L["Another crafter"] = "Другой ремесленник"
L["At the %d cap: no trainer teaches the next rank."] =
	"Предел %d: ни один учитель не обучает следующему рангу."
L["At the cursor"] = "У курсора"
L["AtlasLoot is installed but not running: enable it in the AddOns list, or update it if out of date."] =
	"AtlasLoot установлен, но не работает: включите его в списке модификаций или обновите, если он устарел."
L["Auction house"] = "Аукционный дом"
L["Auction price if higher"] = "Цена аукциона, если выше"
L["Auctionator hasn't seen these reagents yet: scan the auction house with it to price them."] =
	"Auctionator еще не видел эти реагенты: просканируйте им аукцион, чтобы узнать цены."
L["Auctionator's scan when the auction house opens is off: turn it on in Auctionator, Basic Options."] =
	"Сканирование Auctionator при открытии аукциона выключено: включите его в Auctionator, «Basic Options»."
L["Auctionator, %s"] = "Auctionator, %s"
L["Back"] = "Спина"
L["Beside the Professions window"] = "Рядом с окном профессий"
L["Buy %d %s"] = "Купить %d %s"
L["Buy %s"] = "Купить %s" -- mt
L["Buy %s at %d"] = "Купить %s на %d" -- mt
L["Buy and read %s at %d"] = "Купить и прочитать %s на %d"
L["Buy and read %s at %d (level %d)"] = "Купить и прочитать %s на %d (уровень %d)"
L["Buy reagents"] = "Купить реагенты"
L["Buy reagents at the auction house"] = "Купить реагенты на аукционе"
L["Buy these items on the Merchant tab."] =
	"Купите эти предметы на вкладке «Торговец»." -- mt
L["Can learn it"] = "Можно изучить"
L["Cheapest skill-up"] = "Самый дешевый рост навыка"
L["Chest"] = "Грудь"
L["Click for a waypoint to %s."] = "Щелкните, чтобы поставить точку маршрута: %s."
L["Click for a waypoint."] = "Щелкните, чтобы поставить точку маршрута."
L["Click to craft %d."] = "Щелкните, чтобы создать %d."
L["Click to open the recipe."] = "Щелкните, чтобы открыть рецепт."
L["Click to show a recipe again."] = "Щелкните, чтобы вернуть рецепт."
L["Close"] = "Закрыть"
L["Compare the lowest known crafting cost per item with its Auctionator price after the 5% cut."] =
	"Сравнивает наименьшую известную стоимость изготовления одного предмета с его ценой по данным Auctionator за вычетом комиссии 5%." -- mt
L["Complete %s at %d"] = "Выполнить %s на %d"
L["Complete %s at %d (level %d)"] = "Выполнить %s на %d (уровень %d)"
L["Complete %s first: you're at your cap."] =
	"Сначала выполните %s: вы достигли предела."
L["Cost"] = "Стоимость"
L["Count what crafts sell for"] = "Учитывать цену продажи созданного"
L["Craft %d %s"] = "Создать %d %s"
L["Craft %d of %d× %s"] = "Создать %d из %d× %s"
L["Craft %d× %s"] = "Создать %d× %s"
L["Craft %s"] = "Создать %s"
L["Craft"] = "Создать"
L["Craft next"] = "Создать следующее"
L["Only show gear from my professions"] =
	"Показывать только экипировку моих профессий"
L["Crafted gear"] = "Созданное снаряжение"
L["Crafting cost: %s / Auctionator sale: %s"] =
	"Стоимость изготовления: %s / Цена продажи по Auctionator: %s" -- mt
L["Crafts"] = "Созданий"
L["Don't count it"] = "Не учитывать"
L["Dropped by"] = "Добыча с"
L["Each"] = "За шт."
L["Every recipe that uses it"] = "Все рецепты, где он нужен"
L["Fee"] = "Плата"
L["Fees"] = "Сборы"
L["Feet"] = "Ступни"
L["Finger"] = "Палец"
L["First used at"] = "Впервые нужен на"
L["Gather %d %s"] = "Добыть %d %s"
L["Gathering skill on nodes"] = "Навык сбора на месторождениях"
L["Hands"] = "Кисти рук"
L["Have (bags and bank)"] = "Есть (сумки и банк)"
L["Head"] = "Голова"
L["Herb and ore node tooltips show the skill they need and its colour at yours. Skinnable corpses show ? until the skinning rule is confirmed on Forever."] =
	"Подсказки трав и рудных жил показывают нужный навык и его цвет для вашего. Для свежуемых трупов показывается ?, пока правило снятия шкур не подтверждено на Forever."
L["Install AtlasLoot to see the recipes vendors, quests and drops would add."] =
	"Установите AtlasLoot, чтобы видеть рецепты от торговцев, заданий и добычи."
L["Install QuestieDB and AtlasLoot to see where recipes, vendors and trainers are."] =
	"Установите QuestieDB и AtlasLoot, чтобы видеть, где рецепты, торговцы и учителя."
L["Install QuestieDB to see vendors, quests and trainers, with waypoints to them."] =
	"Установите QuestieDB, чтобы видеть торговцев, задания и учителей с точками маршрута."
L["Its trainer should teach these at your skill now:"] =
	"Учитель уже должен обучить вас этому при вашем навыке:"
L["Kept in the Auctionator list '%s'."] = "Сохранено в списке Auctionator «%s»."
L["Latest Auctionator prices."] = "Последние цены Auctionator."
L["Latest Auctionator prices: rescan to update old prices."] =
	"Последние цены Auctionator: просканируйте снова, чтобы обновить старые."
L["Learn a crafting profession to plan a route."] =
	"Изучите ремесленную профессию, чтобы спланировать маршрут."
L["Legs"] = "Ноги"
L["Level %d"] = "Уровень %d"
L["Level %d %s"] = "Уровень %d, %s"
L["Made at"] = "Создается у"
L["Main hand"] = "Правая рука"
L["Missing reagents for this step."] = "Для этого шага не хватает реагентов."
L["Money on recipe rows"] = "Деньги в строках рецептов"
L["Nearest trainer"] = "Ближайший учитель"
L["Nearest vendor"] = "Ближайший торговец"
L["Neck"] = "Шея"
L["Need %d more %s"] = "Нужно еще %d %s"
L["Need a %s in your bags."] = "Нужен предмет в сумках: %s."
L["Needs %s %d"] = "Требуется %s %d"
L["Needs %s, sells back %s"] = "Нужно %s, вернёт %s"
L["Needs %s, sells back %s (incomplete)"] = "Нужно %s, вернёт %s (неполно)"
L["Net per craft"] = "Итого за создание"
L["Newest recipes first"] = "Сначала новые рецепты"
L["Next to the recipe"] = "Рядом с рецептом"
L["No crafted gear for your level and class yet."] =
	"Пока нет созданного снаряжения для вашего уровня и класса."
L["No crafted gear you can make yet. Tick the box above to see gear you cannot make."] =
	"Пока нет снаряжения, которое вы можете создать. Отметьте флажок выше, чтобы видеть то, что вы создать не можете."
L["No skill data for this recipe yet."] =
	"Для этого рецепта пока нет данных о навыке."
L["No trainer teaches this rank: a book does."] =
	"Этому рангу обучает не учитель, а книга."
L["No trainer teaches this rank: a quest does."] =
	"Этому рангу обучает не учитель, а задание."
L["Preview recipe"] = "Предпросмотр рецепта" -- mt
L["Not this recipe"] = "Не этот рецепт"
L["Nothing priced you know skills up past %d."] =
	"Ничто известное вам с ценой не повышает навык выше %d."
L["Nothing to buy for this route."] = "Для этого маршрута покупать нечего."
L["Nothing to craft on this route."] = "На этом маршруте создавать нечего."
L["Nothing you know skills up past %d."] =
	"Ничто известное вам не повышает навык выше %d."
L["Off hand"] = "Левая рука"
L["On %s"] = "На %s"
L["One line in chat the first time a new version loads."] =
	"Одна строка в чате при первой загрузке новой версии."
L["Open"] = "Открыть"
L["Open %s to craft from here."] = "Откройте %s, чтобы создавать отсюда."
L["Open recipe"] = "Открыть рецепт"
L["Per craft"] = "За создание"
L["Per skill-up"] = "За очко навыка"
L["Per skill-up is the cost of one skill point. Per craft is what one craft costs or earns, shown on recipes that no longer give skill too."] =
	"За единицу навыка — стоимость одного очка навыка. За создание — сколько стоит или приносит одно создание, в том числе для рецептов, которые больше не повышают навык."
L["Price"] = "Цена"
L["Prices"] = "Цены"
L["Profession reagents"] = "Реагенты профессий"
L["Profit per craft"] = "Прибыль за создание"
L["Profit per skill-up"] = "Прибыль за очко навыка"
L["Quest"] = "Задание"
L["Quest giver"] = "Выдает задание"
L["Raises your skill cap to %d."] = "Повышает предел навыка до %d."
L["Ranged"] = "Дальний бой"
L["Read %s at %d"] = "Прочитать %s на %d"
L["Read %s at %d (level %d)"] = "Прочитать %s на %d (уровень %d)"
L["Read %s first: you're at your cap."] =
	"Сначала прочитайте %s: вы достигли предела."
L["Reagent tooltips"] = "Подсказки реагентов"
L["Reagents"] = "Реагенты"
L["Reagents  (have / need)"] = "Реагенты  (есть / нужно)"
L["Reagents for"] = "Реагенты для"
L["Reagents in hand"] = "Реагенты собраны"
L["Reagents still needed"] = "Еще нужны реагенты"
L["Recipe rows"] = "Строки рецептов"
L["Recipe tooltip position"] = "Положение подсказки рецепта"
L["Recipes from vendors, quests and drops that would carry it on:"] =
	"Рецепты от торговцев, заданий и добычи, с которыми можно продолжить:"
L["Required skill, skill-up chance and cost on profession trainer recipes, and which one is best to train next for your route."] =
	"Требуемый навык, шанс повышения и стоимость в рецептах учителей профессий, а также какой изучить следующим для вашего маршрута."
L["Requires"] = "Требуется"
L["Replan"] = "Перепланировать"
L["Resizes the Shopping list and its copy window, and changes the size of reagent text on SkillUp profession pages."] =
	"Меняет размер списка покупок и окна его копирования, а также размер текста реагентов на страницах профессий SkillUp." -- mt
L["Route"] = "Маршрут"
L["Route and trainer"] = "Маршрут и учитель"
L["Route incomplete: %d recipes left out because their costs or sale values are unknown."] =
	"Маршрут неполный: исключено рецептов: %d. Их затраты или стоимость продажи неизвестны."
L["Route needs"] = "Нужно маршруту"
L["Route: %d/%d · %s to %d"] = "Маршрут: %d/%d • %s до %d"
L["Sales"] = "Продажа"
L["Scales the shared Forever tracker. 100% matches the game's own tracker."] =
	"Меняет размер общей панели отслеживания Forever. 100% – как панель отслеживания игры."
L["Scan the auction house with Auctionator, or visit a vendor, to price reagents."] =
	"Просканируйте аукцион с Auctionator или посетите торговца, чтобы узнать цены реагентов."
L["Scroll"] = "Рецепт"
L["Search"] = "Поиск"
L["Sells for"] = "Продается за"
L["Sells for x%g"] = "Продается за x%g"
L["Set waypoint"] = "Поставить точку маршрута"
L["Shift-click to link the scroll."] = "SHIFT+щелчок — ссылка на рецепт."
L["Shift: used in %d of your recipes"] = "SHIFT: используется в ваших рецептах: %d"
L["Shoulder"] = "Плечо"
L["Show again: %s"] = "Снова показан: %s"
L["Show gear I cannot make yet"] =
	"Показывать снаряжение, которое я пока не могу создать"
L["Show prices on crafted item tooltips"] =
	"Показывать цены в подсказках изготовленных предметов" -- mt
L["Show profession routes in the objective tracker. Hiding them keeps your tracked professions and targets."] =
	"Показывать маршруты профессий в списке задач. Скрытие сохраняет отслеживаемые профессии и цели."
L["Show skill on recipe rows"] = "Навык в строках рецептов"
L["Show skill range start on rows"] = "Начало диапазона в строках"
L["Show the merchant Reagents tab"] = "Показывать вкладку «Реагенты» у торговца"
L["Show the crafted gear tab"] = "Вкладка созданного снаряжения"
L["Show the levelling route tab"] = "Вкладка маршрута прокачки"
L["Show tracked professions"] = "Показывать отслеживаемые профессии"
L["Skill  %d/%d     Target"] = "Навык  %d/%d     Цель"
L["Skill points a craft"] = "Очков навыка за создание"
L["Skill range start"] = "Начало диапазона"
L["Skill range starts at %d"] = "Диапазон начинается с %d"
L["Skill-up chance"] = "Шанс повышения навыка"
L["Skill-up chance and cost per skill-up at the right of each recipe."] =
	"Шанс повышения навыка и стоимость за очко справа от каждого рецепта."
L["Skill-up chance: %d%%"] = "Шанс повышения навыка: %d%%"
L["SkillUp report"] = "Отчет SkillUp"
L["Skipped (%d)"] = "Пропущено (%d)"
L["Skipped (%d):"] = "Пропущено (%d):"
L["Sold by"] = "Продает"
L["Sort recipes"] = "Сортировка рецептов"
L["Source"] = "Источник"
L["Source unknown"] = "Источник неизвестен"
L["Stop tracking"] = "Не отслеживать"
L["Subtract what the crafted item sells for from its cost. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger, are after the 5% cut, and may not sell."] =
	"Вычитает из стоимости цену продажи созданного предмета. Для цен аукциона нужен Auctionator, TradeSkillMaster, AHDB, Naowh Forever или Forever Ledger; они указаны за вычетом 5% комиссии, и предмет может не продаться."
L["Taught by %s trainers."] = "Обучают учителя (%s)."
L["The place this recipe is taught isn't known yet."] =
	"Где обучают этому рецепту, пока неизвестно."
L["The rest comes from a vendor or your gathering."] =
	"Остальное — от торговца или из вашей добычи."
L["The route asks for %d to reach %d in 9 runs of 10; a worse run needs more."] =
	"Маршрут рассчитывает на %d, чтобы достичь %d в 9 случаях из 10; при меньшей удаче понадобится больше."
L["The source of this recipe isn't known."] = "Источник этого рецепта неизвестен."
L["To buy"] = "К покупке"
L["Tool"] = "Инструмент"
L["Tooltips and sorting"] = "Подсказки и сортировка"
L["Track"] = "Отслеживать"
L["Tracker scale"] = "Размер панели отслеживания"
L["Train %s"] = "Изучить %s"
L["Train %s at %d"] = "Изучить %s на %d"
L["Train %s at %d (level %d)"] = "Изучить %s на %d (уровень %d)"
L["Train %s first."] = "Сначала изучите %s."
L["Train %s first: you're at your cap."] = "Сначала изучите %s: вы достигли предела."
L["Trinket"] = "Аксессуар"
L["Update QuestieDB to see vendors, quests and trainers, with waypoints to them."] =
	"Обновите QuestieDB, чтобы видеть торговцев, задания и учителей с точками маршрута."
L["Used in"] = "Используется в"
L["Value gathered materials at what they'd sell for"] =
	"Оценивать добытые материалы по цене продажи"
L["Vendor"] = "Торговец"
L["Vendor reagents"] = "Реагенты торговцев"
L["Vendor sell price"] = "Цена продажи торговцу"
L["Visit a vendor to price reagents. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"Посетите торговца, чтобы узнать цены реагентов. Для цен аукциона нужен Auctionator, TradeSkillMaster, AHDB, Naowh Forever или Forever Ledger."
L["Waist"] = "Пояс"
L["Waypoint to a trainer"] = "Точка маршрута к учителю"
L["Waypoint to a vendor: %s"] = "Точка маршрута к торговцу: %s"
L["Waypoint to the quest giver: %s"] = "Точка маршрута к тому, кто дает задание: %s"
L["What's new after an update"] = "Что нового после обновления"
L["Where the tooltip goes when you hover a recipe. Beside the window, it stays clear of the reagents."] =
	"Где появляется подсказка при наведении на рецепт. Рядом с окном она не закрывает реагенты."
L["Window scale"] = "Масштаб окна" -- mt
L["World drop"] = "Случайная добыча"
L["Wrist"] = "Запястья"
L["You have it"] = "У вас есть"
L["You have this book: read it."] = "У вас есть эта книга: прочитайте ее."
L["You know it"] = "Изучено"
L["You: %d"] = "Вы: %d"
L["Your bags allow %d of the route's %d."] =
	"В сумках хватает места на %d из %d для маршрута."
L["Your bags and bank have enough."] = "В сумках и банке достаточно."
L["can't identify the profession %s (%s); please report it."] =
	"не удалось определить профессию %s (%s); пожалуйста, сообщите об этом."
L["couldn't add tracked reagents to the objective tracker; please report it."] =
	"не удалось добавить отслеживаемые реагенты в список задач; пожалуйста, сообщите об этом."
L["crafts"] = "созданий"
L["drop"] = "добыча"
L["every skipped recipe is back in the route."] =
	"все пропущенные рецепты возвращены в маршрут."
L["files are missing: restart the game (not /reload) after updating."] =
	"не хватает файлов: перезапустите игру (не /reload) после обновления."
L["for %s"] = "для %s"
L["gather"] = "добыча"
L["green"] = "зеленый"
L["grey"] = "серый"
L["item %d"] = "предмет %d"
L["level %d"] = "уровень %d"
L["makes %d %s"] = "создает %d %s"
L["no price"] = "нет цены"
L["no skipped recipes: right-click a step on the route page and choose Not this recipe."] =
	"пропущенных рецептов нет: щелкните правой кнопкой по шагу на странице маршрута и выберите «Не этот рецепт»."
L["no trainer requirements to check."] = "нет требований учителей для проверки."
L["none"] = "нет"
L["nothing to search for here: what's missing comes from a vendor or your gathering."] =
	"здесь искать нечего: недостающее — от торговца или из вашей добычи."
L["open a profession first."] = "сначала откройте профессию."
L["open the auction house's Buy tab, then search again."] =
	"откройте вкладку «Купить» на аукционе и повторите поиск."
L["orange"] = "оранжевый"
L["over 3 weeks ago"] = "более 3 недель назад"
L["profession %d"] = "профессия %d"
L["quest"] = "задание"
L["recipe %d"] = "рецепт %d"
L["route set to %s, %s."] = "маршрут проложен: %s, %s."
L["searching for %s: you need %d more."] = "поиск: %s; нужно еще %d."
L["sorting failed and has been turned off: %s"] = "сортировка не удалась и выключена: %s"
L["the %s book"] = "книга «%s»"
L["the %s quest"] = "задание «%s»"
L["the reagent names are still loading; search again in a moment."] =
	"названия реагентов еще загружаются; повторите поиск чуть позже."
L["today"] = "сегодня"
L["tracked, but the objective tracker section isn't attached; please report it."] =
	"отслеживается, но раздел в списке задач не прикреплен; пожалуйста, сообщите об этом."
L["unknown age"] = "возраст неизвестен"
L["unknown location"] = "место неизвестно"
L["updated to %s. %s"] = "обновлено до %s. %s"
L["vendor"] = "торговец"
L["waypoint set to %s, %s."] = "точка маршрута поставлена: %s, %s."
L["world drop"] = "случайная добыча"
L["yellow"] = "желтый"
L["you gather it (%s)"] = "вы добываете это (%s)"
L["you gather it (%s), valued at its AH price"] = "вы добываете это (%s), по цене аукциона"
L["you gather it (%s), valued at its vendor sell price"] =
	"вы добываете это (%s), по цене продажи торговцу"
L["your bags and bank already hold the reagents for that many."] =
	"в сумках и банке уже есть реагенты на это количество."
L["No step yet: learn or train a %s recipe that skills up."] =
	"Пока нет шага: изучите или освойте рецепт (%s), повышающий навык."
L["Show thresholds bar on the recipe"] = "Показывать полосу порогов на рецепте" -- mt
L["The orange, yellow, green and grey thresholds and where your skill sits, under the recipe in the Professions window. Turn it off if it covers the reagents."] =
	"Оранжевый, жёлтый, зелёный и серый пороги и ваше место на них, под рецептом в окне профессий. Отключите, если она закрывает реагенты." -- mt
L["%s (%s to %d)"] = "%s (%s до %d)" -- mt
L["Buying for %s"] = "Покупка для %s" -- mt
L["  %d items have no price yet"] = "  %d предметов пока без цены"
L["%d x %s - %s each"] = "%d x %s - %s за штуку"
L["%d x %s - price unknown"] = "%d x %s - цена неизвестна"
L["%s to %d"] = "%s до %d"
L[" · "] = " • "
L[", "] = ", "
L[", price seen %d days ago"] = ", цена замечена %d дн. назад"
L["/skillup export - show the trainer requirements this character has seen, to paste into a report"] =
	"/skillup export - показать требования учителя, которые видел этот персонаж, чтобы вставить их в отчет"
L["/skillup issue - report a bug or request a feature with a ready-made GitHub issue link"] =
	"/skillup issue - сообщить об ошибке или попросить новую возможность с готовой ссылкой на issue GitHub"
L["/skillup report - show a report to copy into a bug report"] =
	"/skillup report - показать отчет, чтобы скопировать его в сообщение об ошибке"
L[": "] = ": "
L["A buy trip needs Shortest Path Forever."] =
	"Для поездки за покупками нужен Shortest Path Forever."
L["Copy list"] = "Копировать список"
L["Copy shopping list"] = "Копировать список покупок"
L["Gather"] = "Добыча"
L["Need %d, have %d, missing %d  %s  %s each  %s"] =
	"Нужно %d, есть %d, не хватает %d  %s  %s за штуку  %s"
L["No tracked profession"] = "Нет отслеживаемых профессий"
L["No vendor or trainer on the shopping list has a known location."] =
	"Ни у одного торговца или учителя в списке покупок нет известного местоположения."
L["Nothing is missing from the shopping list."] = "В списке покупок все есть."
L["Nothing to buy"] = "Нечего покупать"
L["Plan buy trip"] = "Спланировать покупки"
L["Plan this route again from today's prices and recipes."] =
	"Спланировать этот маршрут заново по сегодняшним ценам и рецептам."
L["Shopping list"] = "Список покупок"
L["Shortest Path Forever cannot plan the full trip; setting a waypoint to the first stop."] =
	"Shortest Path Forever не может спланировать весь путь; ставится точка маршрута к первой остановке."
L["Shortest Path Forever is needed to plan the full trip; setting a waypoint to the first stop."] =
	"Для планирования всего пути нужен Shortest Path Forever; ставится точка маршрута к первой остановке."
L["SkillUp Forever shopping list"] = "Список покупок SkillUp Forever"
L["The text is selected. Press Ctrl+C (Cmd+C on a Mac) to copy it."] =
	"Текст выделен. Нажмите Ctrl+C (Cmd+C на Mac), чтобы скопировать его."
L["Total for priced items: "] = "Всего по предметам с ценой: "
L["Unknown"] = "Неизвестно"
L["no trainer requirement seen yet: open a profession trainer, then try again."] =
	"требования учителя пока не видны: откройте учителя профессии и повторите попытку."
L["on %s"] = "у %s"
L["price unknown"] = "цена неизвестна"
L["Unpin recipe"] = "Открепить рецепт" -- mt
L["Pin for skill-ups"] = "Закрепить для повышения навыка" -- mt
L["Right-click to pin or skip this recipe."] =
	"Щёлкните правой кнопкой, чтобы закрепить или пропустить рецепт." -- mt
L["Unpin: %s"] = "Открепить: %s" -- mt
L["Pinned for skill-ups."] = "Закреплён для повышения навыка." -- mt
L["Skill range unknown."] = "Диапазон навыка неизвестен." -- mt
L["Already grey: no skill-ups."] = "Уже серый: навык не повышается." -- mt
L["Requires skill %d."] = "Требуется навык %d." -- mt
L["Learn this recipe first."] = "Сначала изучите этот рецепт." -- mt
L["Reagents not priced yet."] = "Цены на реагенты ещё неизвестны." -- mt
L["Outside this route or a newer pin takes priority."] =
	"Вне этого маршрута или более новый закреплённый рецепт имеет приоритет." -- mt
L["Pinned: %s"] = "Закреплён: %s" -- mt
L["The newest pin takes priority where skill ranges overlap."] =
	"При пересечении диапазонов приоритет у рецепта, закреплённого последним." -- mt
L["Pinned (%d)"] = "Закреплено (%d)" -- mt
L["crafted"] = "создано" -- mt
L["List unlearned recipes"] = "Показывать неизученные рецепты"
L["Adds the recipes of the open profession you have not learned under an Unlearned divider, greyed and marked with a trainer or recipe item and the skill it asks. Click a row to preview the recipe."] =
	"Добавляет неизученные рецепты открытой профессии под разделителем «Не изучено», серым и с пометкой учителя или рецепта и требуемого навыка. Нажмите на строку, чтобы открыть предварительный просмотр рецепта."
L["Not learned · %s"] = "Не изучено • %s"
L["Trainer"] = "Учитель"
L["Recipe item"] = "Рецепт"
L["listing unlearned recipes failed: %s"] =
	"не удалось показать неизученные рецепты: %s"
L["Nothing on this route can be gathered, fished or looted by you, so the switch changes nothing for it."] =
	"На этом маршруте вам нечего собрать, выловить или выбить из существ, поэтому переключатель здесь ничего не меняет." -- mt
L["Loot %d %s from creatures"] = "Выбить %d %s из существ" -- mt
L["you loot it from creatures"] = "вы выбиваете его из существ" -- mt
L["you loot it from creatures, valued at its AH price"] =
	"вы выбиваете его из существ, по цене аукциона" -- mt
L["you loot it from creatures, valued at its vendor sell price"] =
	"вы выбиваете его из существ, по цене продажи торговцу" -- mt
L["Shift-click crafts all %d."] = "Shift-щелчок создает все %d." -- mt
L["The game's Craft button is not ready for this recipe."] =
	"Кнопка «Создать» в игре не готова для этого рецепта." -- mt
L["vendor, limited stock"] = "торговец, ограниченный запас" -- mt
L["Sells %d at a time"] = "Продаёт по %d за раз" -- mt
L["This route is mostly %s: %d recipes are left out until their costs or sale values are known."] =
	"В этом маршруте в основном используется %s: рецептов исключено: %d, пока не станут известны их затраты или стоимость продажи."
L["Price self-supplied reagents at auction values"] = "Price self-supplied reagents at auction values" -- mt
L["A reagent you gather, loot or already own costs what selling it would bring - its auction price after the 5% cut, or its vendor sell price if that is more - instead of counting as free. With no market price it stays unpriced rather than free. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"Реагент, который вы собираете, добываете с существ или уже имеете, стоит столько, сколько принесла бы его продажа, — цена на аукционе за вычетом 5% комиссии или цена продажи торговцу, если она выше, — а не считается бесплатным. Без рыночной цены он остаётся неоценённым, а не становится бесплатным. Для цен аукциона нужен Auctionator, TradeSkillMaster, AHDB, Naowh Forever или Forever Ledger."

-- Shared debug log (ForeverCore's Core/Log.lua).
L["Only buffs for your level"] =
	"Только положительные эффекты для вашего уровня"
L["Lists only the recipes whose product is a buff you can use at your level: elixirs, flasks, Well Fed food, protection potions, stones, oils and armour kits. Highest required level first. Learned recipes come first, then unlearned ones when those are listed."] =
	"Показывает только рецепты, чей предмет дает положительный эффект, доступный вам на вашем уровне: эликсиры, флаконы, еда «Сытость», защитные зелья, точильные камни, масла и наборы для доспехов. Сначала с самым высоким требуемым уровнем. Сначала изученные рецепты, затем неизученные, если они показаны."
L["%s: %s"] = "%s: %s" -- mt
L["%s drops in %s"] = "%s выпадает в %s" -- mt
L["Made by %s %d"] = "Изготовлено: %s %d" -- mt
L["Made by %s"] = "Изготовлено: %s" -- mt
L["%s at %d"] = "%s на %d" -- mt
L["A tab at the bottom of the Professions window listing the buff consumables this profession makes, by the skill they unlock at and what each one is for. It opens from the SkillUp side tab, beside the route and crafted gear tabs."] =
	"Вкладка внизу окна профессий со списком усиливающих расходников этой профессии, по навыку, на котором они открываются, и их назначению. Открывается с боковой вкладки SkillUp, рядом с вкладками маршрута и изготовленной экипировки." -- mt
L["A tab at the bottom of the Professions window listing the newest crafted item this character can equip in each slot. It opens from the SkillUp side tab, beside the route and buffs tabs."] =
	"Вкладка внизу окна профессий: самый новый изготовленный предмет, который этот персонаж может надеть в каждую ячейку. Открывается с боковой вкладки SkillUp, рядом с вкладками маршрута и усилений." -- mt
L["A tab at the bottom of the Professions window with a route to your target skill and its reagents. It opens from the SkillUp side tab, beside the crafted gear and buffs tabs. Tracked professions stay in the objective tracker either way."] =
	"Вкладка внизу окна профессий с маршрутом до целевого навыка и его реагентов. Открывается с боковой вкладки SkillUp, рядом с вкладками изготовленной экипировки и усилений. Отслеживаемые профессии в любом случае остаются в отслеживании целей." -- mt
L["Above your level"] = "Выше вашего уровня" -- mt
L["Buffs"] = "Усиления" -- mt
L["Known"] = "Известно" -- mt
L["Later"] = "Позже" -- mt
L["Learn now"] = "Изучить сейчас" -- mt
L["No buff items for your level yet."] =
	"Пока нет предметов усиления для вашего уровня." -- mt
L["Only for level %d"] = "Только для уровня %d" -- mt
L["Show the buffs tab"] = "Показывать вкладку усилений" -- mt
L["SkillUp"] = "SkillUp" -- mt
L["This profession makes no buff items."] =
	"Эта профессия не создаёт предметы усиления." -- mt
L["spell %d"] = "заклинание %d" -- mt
L["Buffs by %s skill"] = "Усиления: %s" -- mt
L["Skill  %d/%d"] = "Навык  %d/%d" -- mt
L["Other crafters"] = "Другие ремесленники" -- mt
L["No profession here makes buff items."] =
	"Ни одна профессия не создаёт предметы усиления." -- mt
L["Latest TradeSkillMaster prices."] = "Последние цены TradeSkillMaster." -- mt
L["TradeSkillMaster"] = "TradeSkillMaster" -- mt
L["TradeSkillMaster has no price for these reagents: update its AuctionDB with the TSM desktop app."] =
	"У TradeSkillMaster нет цены на эти реагенты: обновите его AuctionDB через приложение TSM для компьютера." -- mt
L["Update TradeSkillMaster's AuctionDB with the TSM desktop app, or visit a vendor, to price reagents."] =
	"Обновите AuctionDB TradeSkillMaster через приложение TSM для компьютера или посетите торговца, чтобы оценить реагенты." -- mt
L["Waiting for Questie to finish loading."] = "Ожидание окончания загрузки Questie."
L["Nothing is tracked for %s."] = "Для %s ничего не отслеживается." -- mt
L["+%d more to train"] = "ещё %d выучить" -- mt
L["Also train"] = "Также выучить" -- mt
L["Auctionator list: %s. Open the auction house, Shopping tab, pick it and Search; buy each row with a click."] =
	"Список Auctionator: %s. Откройте аукцион, вкладку «Покупки», выберите список и нажмите «Поиск»; покупайте каждую строку одним щелчком."
L["On (the default), a reagent you could gather, fish or loot from creatures is bought at a vendor or the auction house. Off, getting it yourself costs nothing."] =
	"Вкл. (по умолчанию): реагент, который можно собрать, выловить или добыть с существ, покупается у торговца или на аукционе. Выкл.: добыть его самостоятельно ничего не стоит."
L["On (the default), a reagent you could gather, fish or loot from creatures is bought at a vendor or the auction house. Off, getting it yourself costs what it would sell for."] =
	"Вкл. (по умолчанию): реагент, который можно собрать, выловить или добыть с существ, покупается у торговца или на аукционе. Выкл.: добыть его самостоятельно стоит столько, за сколько его можно продать."
L["Shift + wheel, or drag, scrolls the timeline sideways."] =
	"Shift + колесо мыши или перетаскивание прокручивает временную шкалу вбок."
L["Timeline"] = "Временная шкала"
L["Turning Buy reagents on writes an Auctionator list with every auction reagent still missing."] =
	"Если включить «Купить реагенты», будет записан список Auctionator со всеми недостающими аукционными реагентами."
L["Without Auctionator, a recipe's Search button fills the game's own auction box one reagent at a time."] =
	"Без Auctionator кнопка «Поиск» рецепта заполняет собственную строку поиска аукциона игры по одному реагенту за раз."
L["%s needs ForeverCore. Install it from CurseForge, or choose Reinstall on ForeverCore in the CurseForge app."] =
	"%s требует ForeverCore. Установите его с CurseForge или выберите «Переустановить» для ForeverCore в приложении CurseForge." -- mt
L["%s: the installed ForeverCore is another addon (%s). Remove it and install ForeverCore from CurseForge."] =
	"%s: установленный ForeverCore является другой модификацией (%s). Удалите его и установите ForeverCore с CurseForge." -- mt
L["%s: ForeverCore is turned off. Enable it in the AddOns list to fix this."] =
	"%s: ForeverCore отключён. Включите его в списке модификаций, чтобы исправить это." -- mt
L["%s: %s is out of date. Update it to fix this."] =
	"%s: %s устарел. Обновите его, чтобы это исправить." -- mt
L["%s: %s are out of date. Update them to fix this."] =
	"%s: %s устарели. Обновите их, чтобы это исправить." -- mt
L["%s could not start. Reinstall %s to fix this."] =
	"%s не удалось запустить. Переустановите %s, чтобы это исправить." -- mt
L["Region sale average"] = "Средняя цена продажи в регионе"
L["Region sale average if higher"] = "Средняя цена продажи в регионе, если выше"
L["Region sale averages need TradeSkillMaster and its desktop app. They estimate value from reported regional sales and purchases, with the vendor price as a floor. They do not guarantee a sale."] =
	"Для средних цен продажи в регионе нужны TradeSkillMaster и его приложение для компьютера. Они оценивают стоимость по зарегистрированным региональным продажам и покупкам, но не ниже цены продажи торговцу. Продажа не гарантируется."

L["Counts include spares for an estimated %d%% chance to finish the whole route."] =
	"Количество включает запас для примерно %d%% вероятности пройти весь маршрут." -- mt
L["Restock visit cost"] = "Стоимость похода за пополнением" -- mt
L["Not counted"] = "Не учитывается" -- mt
L["What one trip to buy more reagents is worth, in copper, when a run takes more crafts than planned. It is added to that reagent's purchase price only when it happens. Leave it at zero to count no trip."] =
	"Сколько в меди стоит один поход за дополнительными реагентами, когда на серию уходит больше изготовлений, чем планировалось. Он добавляется к цене покупки этого реагента только когда происходит. Оставьте ноль, чтобы не учитывать походы." -- mt
L["%s (%s)"] = "%s (%s)"
L["%s profit per craft"] = "%s прибыли за создание"
L["%s profit per skill-up"] = "%s прибыли за очко навыка"
L["Auction price"] = "Цена аукциона"
L["Auction prices from"] = "Цены аукциона из"
L["Auctionator"] = "Auctionator"

L["Skill %d to %d, %s"] = "Навык с %d до %d, %s" -- mt
L["Skill %d to %d, %s, at %s"] = "Навык с %d до %d, %s, у: %s" -- mt
L["%s, uses materials you have"] = "%s, использует материалы, которые у вас есть" -- mt
L["Unlearned recipe order"] = "Порядок неизученных рецептов" -- mt
L["How recipes you have not learned are ordered. Learned recipes keep the selected recipe order."] =
	"Порядок рецептов, которые вы ещё не изучили. Изученные рецепты сохраняют выбранный порядок." -- mt
L["TSM regional sales per day"] = "Продажи в регионе за день по данным TSM" -- mt
L["Average sold per auction house in your region, reported by TSM."] =
	"Среднее количество продаж на один аукционный дом в вашем регионе по данным TSM." -- mt

L["Open %s from your spellbook."] = "Откройте %s в книге заклинаний."

L["Recipes on Shift"] = "Рецепты по Shift" -- mt
L["Show recipes on Shift or always. Off hides reagent details, including route needs."] =
	"Показывать рецепты по Shift или всегда. Выключение скрывает сведения о реагентах, включая потребности маршрутов." -- mt
L["Show route needs on item tooltips"] =
	"Показывать потребности маршрутов в подсказках предметов" -- mt
L["Show how much of an item your tracked routes still need. Turn this off to keep recipe details without the route line."] =
	"Показывает, сколько предметов ещё нужно для отслеживаемых маршрутов. Отключите, чтобы оставить сведения о рецептах без строки маршрута." -- mt

L["Raises yellow and green skill-up chances by 4% of the base chance per Working Overtime rank, for a 20% increase at five ranks. It fits 408 logged crafts at five ranks; the lower ranks are an estimate. This starts off, so chances use the base formula."] =
	"Повышает вероятность получения очка навыка по жёлтым и зелёным рецептам на 4% от базовой вероятности за ранг Working Overtime, то есть на 20% при пяти рангах. Эта оценка соответствует 408 записанным изготовлениям при пяти рангах; низшие ранги экстраполированы. По умолчанию это отключено, поэтому вероятности считаются по базовой формуле." -- mt
L["Craft counts and shopping quantities are estimates. You may need more reagents."] =
	"Количество изготовлений и объёмы покупок приблизительны. Может потребоваться больше реагентов." -- mt
L["Include Working Overtime estimate"] = "Учитывать оценку Working Overtime" -- mt

L["No trainer of your faction teaches this recipe."] =
	"Ни один учитель вашей фракции не обучает этому рецепту." -- mt
L["%s (level %d)"] = "%s (уровень %d)" -- mt

L["Highest craft profit"] = "Наибольшая прибыль за изготовление" -- mt

L["AHDB"] = "AHDB" -- mt

L["Naowh Forever"] = "Naowh Forever" -- mt

L["AHDB, %s"] = "AHDB, %s" -- mt

L["Naowh Forever, %s"] = "Naowh Forever, %s" -- mt

L["Forever Ledger"] = "Forever Ledger"

L["Forever Ledger, %s"] = "Forever Ledger, %s"

L["you loot it from creatures, would sell for %s"] =
	"добывается с существ, можно продать за %s" -- mt

L["you gather it (%s), would sell for %s"] = "вы собираете (%s), можно продать за %s" -- mt

L["Scan the auction house with AHDB, or visit a vendor, to price reagents."] =
	"Просканируйте аукцион с AHDB или посетите торговца, чтобы узнать цены реагентов." -- mt

L["Update Naowh Forever's auction data, or visit a vendor, to price reagents."] =
	"Обновите данные аукциона Naowh Forever или посетите торговца, чтобы узнать цены реагентов." -- mt

L["Run a full scan in Forever Ledger, or visit a vendor, to price reagents."] =
	"Запустите полное сканирование в Forever Ledger или посетите торговца, чтобы узнать цены реагентов."

L["Choose Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger. The chosen price wins; the others fill gaps. Tooltips show the observation's age when known."] =
	"Выберите Auctionator, TradeSkillMaster, AHDB, Naowh Forever или Forever Ledger. Выбранная цена в приоритете, остальные восполняют пробелы. В подсказках указано, насколько свежа цена, если это известно."

L["Sort recipes in one list, learned first, then unlearned. Highest craft profit includes grey recipes. Default restores categories."] =
	"Сортирует рецепты в одном списке: сначала изученные, затем неизученные. Сортировка по прибыли включает серые рецепты. По умолчанию восстанавливает категории." -- mt

L["These reagents have no vendor price. Auction prices need Auctionator, TradeSkillMaster, AHDB, Naowh Forever or Forever Ledger."] =
	"У этих реагентов нет цены у торговца. Для цен аукциона нужен Auctionator, TradeSkillMaster, AHDB, Naowh Forever или Forever Ledger."
L["Select %s in the recipe list first."] = "Сначала выберите %s в списке рецептов." -- mt

L["Show reagent search"] = "Показывать поиск реагентов"
L["Click Search in the Professions window to find missing reagents. Without Auctionator, each click fills the auction house search box with the next reagent."] =
	"Нажмите «Поиск» в окне профессий, чтобы найти недостающие реагенты. Без Auctionator каждое нажатие подставляет следующий реагент в строку поиска аукциона."
L["Keep Auctionator shopping lists"] = "Сохранять списки покупок Auctionator"
L["Save lists for tracked routes set to Buy reagents and for recipe searches. Turn this off to stop saving lists and keep using Search."] =
	"Сохраняет списки для отслеживаемых маршрутов с покупкой реагентов и для поиска по рецептам. Отключите, чтобы перестать сохранять списки и продолжать пользоваться поиском."

L["Price route"] = "Узнать цены для маршрута" -- mt
L["Search for missing or old reagent prices using a temporary Auctionator shopping list."] =
	"Ищет недостающие или устаревшие цены на реагенты с помощью временного списка покупок Auctionator." -- mt
L["Price route requires Auctionator."] = "Для поиска цен по маршруту нужен Auctionator." -- mt
L["Wait for Auctionator to finish searching."] = "Дождитесь окончания поиска в Auctionator." -- mt
L["No missing or old reagent prices."] = "Все цены на реагенты актуальны." -- mt
L["Auctionator could not start the route search."] =
	"Auctionator не удалось начать поиск по маршруту." -- mt
L["Farm gathered materials in Gathering Guide"] =
	"Фармить собираемые материалы в Gathering Guide" -- mt
L["The list keeps the game's own order while the gamepad interface is on."] =
	"Список сохраняет порядок игры, пока включён интерфейс геймпада." -- mt


end
FT.embedded.SkillUpForever:Add("SkillUpForever", Component, "Locales/ruRU.lua")
