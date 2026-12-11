-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
 ---@type string, SkillUpNamespace
local _, ns = ...

if ns.broken then
	return
end

-- What goes stale when something changes. A writer says what changed with ns.Changed; the game's own
-- changes arrive as the events below. Only this file knows which caches that drops and which views it
-- redraws: each once per change, caches before views, in ORDER.

-- The route page only arms its redraw timer, so its place among the views is free. So is the hovered
-- tooltip's: it only marks the row for its next update, which the game asks for on its own.
---@type SkillUpStale[]
local ORDER = {
	"schematics",
	"prices",
	"craftCosts",
	"sourceEvidence",
	"plans",
	"replan",
	"bags",
	"trackedNeeds",
	"tooltipRoute",
	"tooltipRouteTools",
	"api",
	"route",
	"recipeList",
	"tracker",
	"trainer",
	"routeTab",
	"pages",
	"gear",
	"buffs",
	"tooltipCache",
	"tooltip",
	"auctionSearch",
	"detailsBar",
	"recipePreview",
	"shoppingList",
	"windowScale",
}

---@type table<SkillUpChange, table<SkillUpStale, true>>
-- The item, node and corpse tooltip lines read recipes, skill and settings; the route index reads the tracked
-- routes and the tools the bags lack. The two are dropped separately, so a bag or item change that moves no
-- answer does not rebuild the lines a hover redraws.
local STALE = {
	planReady = {
		tooltipRoute = true,
		api = true,
		route = true,
		auctionSearch = true,
		tracker = true,
		shoppingList = true,
	},
	sourceEvidence = { sourceEvidence = true, api = true },
	-- What a profession's recipes are or need: a recipe learned, or the open window's scan finding a learned
	-- flag, a live grey, skill points or a schematic the plans were built without. The plan is built from all
	-- of it.
	recipes = {
		recipeList = true,
		recipePreview = true,
		tooltipCache = true,
		tooltipRoute = true,
		schematics = true,
		plans = true,
		trackedNeeds = true,
		api = true,
		route = true,
		tracker = true,
		gear = true,
		buffs = true,
		auctionSearch = true,
		detailsBar = true,
		shoppingList = true,
	},
	-- The profession window opened or moved to another profession: what shows it follows, from plans kept as
	-- they are. A list update while it is open is qualified by Core/Live.lua's scan, which marks this only
	-- when the open profession, its skill or the known recipes actually moved.
	window = {
		recipeList = true,
		recipePreview = true,
		tooltipCache = true,
		tooltipRoute = true,
		api = true,
		route = true,
		tracker = true,
		gear = true,
		buffs = true,
		auctionSearch = true,
		detailsBar = true,
		shoppingList = true,
	},
	-- A skill line moved: often a weapon or defense skill-up in combat, nothing a plan reads. A plan is keyed by
	-- its profession's skill, bonus and cap, so a profession's own skill-up rebuilds that one plan on its next ask.
	-- `trackedNeeds` is left to that plan key too: a weapon skill-up must not rebuild every tracked route.
	skill = {
		recipeList = true,
		recipePreview = true,
		tooltipCache = true,
		tooltipRoute = true,
		api = true,
		route = true,
		tracker = true,
		detailsBar = true,
		buffs = true,
		shoppingList = true,
	},
	-- A Legacy talent changed what a skill-up is worth: every chance shown, planned or priced moves.
	talents = {
		recipePreview = true,
		tooltipCache = true,
		tooltipRoute = true,
		plans = true,
		trackedNeeds = true,
		api = true,
		route = true,
		recipeList = true,
		tracker = true,
		trainer = true,
		detailsBar = true,
		tooltip = true,
		shoppingList = true,
	},
	-- A profession learned or dropped changes what counts as gathered, so what things cost.
	professions = {
		tooltipCache = true,
		tooltipRoute = true,
		prices = true,
		plans = true,
		trackedNeeds = true,
		api = true,
		route = true,
		recipeList = true,
		tracker = true,
		gear = true,
		buffs = true,
		shoppingList = true,
	},
	prices = {
		recipePreview = true,
		tooltipCache = true,
		tooltipRoute = true,
		prices = true,
		plans = true,
		trackedNeeds = true,
		api = true,
		route = true,
		recipeList = true,
		tracker = true,
		shoppingList = true,
	},
	-- A bag change does not drop `trackedNeeds`: UI/Shopping.lua's plan and missing-tool key tells a tool
	-- that came or went from a bag of unrelated loot. The tooltip's item lines do not read the bags at all;
	-- only the route index does, and only when the tools a route lacks actually moved. `bags` is Plan.lua's own
	-- check, made when something next asks for the plan: a route a step can no longer afford to craft is planned
	-- afresh there, and any other bag change keeps it (#621).
	bags = {
		recipePreview = true,
		bags = true,
		tooltipRouteTools = true,
		api = true,
		route = true,
		tracker = true,
		shoppingList = true,
	},
	-- An unlearned recipe's output level arrived for the recipe list's item level filter.
	recipeFilter = { recipeList = true },
	-- Item data arrived; `names` when the public list was waiting on it. An item tooltip's lines hold no item
	-- name, and a route's tooltip lines hold no shopping source, so `tooltipCache` and `tooltipRoute` stay.
	-- `trackedNeeds` stays too: the one item-data input its list reads, a vendor sell price
	-- (Integrations/Prices.lua's SellPrice), reports `prices` when it arrives. Item data arrives for any item,
	-- from any addon, so dropping the list here rebuilt every tracked route on every hover. `tracker` stays for
	-- the same reason: UI/Shopping.lua keeps the names its section is waiting on and reports the tracker only
	-- when one of them arrives, so a tooltip hover draws no section (#526).
	items = {
		recipePreview = true,
		route = true,
		gear = true,
		buffs = true,
		shoppingList = true,
	},
	-- The name the tracker was waiting on arrived. Only that section draws item names, so only it redraws
	-- (UI/Shopping.lua); the item data event itself drops nothing for it (#526).
	trackerNames = { tracker = true },
	names = { api = true },
	level = {
		tooltipCache = true,
		tooltipRoute = true,
		api = true,
		route = true,
		recipeList = true,
		tracker = true,
		gear = true,
		buffs = true,
		shoppingList = true,
	},
	zone = { api = true },
	-- A merchant opened, restocked or closed: the tracker's buy button. A price it records reports `prices`.
	merchant = { tracker = true, shoppingList = true },
	-- Fees and requirements recorded at a trainer.
	fees = {
		recipePreview = true,
		tooltipCache = true,
		tooltipRoute = true,
		plans = true,
		trackedNeeds = true,
		api = true,
		route = true,
		tracker = true,
		shoppingList = true,
	},
	-- Where scrolls, vendors and trainers are, read from Questie and AtlasLoot or seen at a merchant's window.
	-- A vendor-sold recipe's scroll price is a plan input too (#358).
	sources = {
		craftCosts = true,
		recipePreview = true,
		recipeList = true,
		tooltipCache = true,
		tooltipRoute = true,
		plans = true,
		trackedNeeds = true,
		api = true,
		route = true,
		tracker = true,
		tooltip = true,
		gear = true,
		buffs = true,
		shoppingList = true,
	},
	-- Where an item's vendors or droppers stand, read for a line that names them. No plan reads it: a vendor
	-- read a price depends on reports `sources` (Integrations/Catalogue.lua).
	places = {
		recipePreview = true,
		recipeList = true,
		tooltipCache = true,
		tooltipRoute = true,
		api = true,
		route = true,
		tracker = true,
		tooltip = true,
		gear = true,
		buffs = true,
		shoppingList = true,
	},
	target = {
		tooltipCache = true,
		tooltipRoute = true,
		plans = true,
		trackedNeeds = true,
		api = true,
		route = true,
		tracker = true,
		shoppingList = true,
	},
	tracking = {
		tooltipCache = true,
		tooltipRoute = true,
		trackedNeeds = true,
		api = true,
		route = true,
		tracker = true,
		shoppingList = true,
	},
	windowScale = { windowScale = true },
	settings = {
		recipePreview = true,
		tooltipCache = true,
		tooltipRoute = true,
		prices = true,
		plans = true,
		-- A setting is the player's own choice: the route they were following is planned again from it.
		replan = true,
		trackedNeeds = true,
		api = true,
		route = true,
		recipeList = true,
		tracker = true,
		trainer = true,
		routeTab = true,
		pages = true,
		gear = true,
		buffs = true,
		auctionSearch = true,
		detailsBar = true,
		shoppingList = true,
	},
	-- The preview covers the recipe pane and temporarily hides the auction action for the selected learned recipe.
	preview = { auctionSearch = true },
	-- The page's Replan button: the player asked for this route afresh, so the one they were following is
	-- forgotten (`replan`) and every view that draws a plan goes with the plans. Nothing else moved.
	replan = {
		tooltipCache = true,
		tooltipRoute = true,
		plans = true,
		replan = true,
		trackedNeeds = true,
		api = true,
		route = true,
		recipeList = true,
		tracker = true,
		trainer = true,
		auctionSearch = true,
		shoppingList = true,
	},
}

---@type table<string, SkillUpChange>
local EVENTS = {
	TRADE_SKILL_DATA_SOURCE_CHANGED = "window",
	NEW_RECIPE_LEARNED = "recipes",
	TRADE_SKILL_SHOW = "window",
	SKILL_LINES_CHANGED = "skill",
	ITEM_DATA_LOAD_RESULT = "items",
	PLAYER_LEVEL_UP = "level",
	ZONE_CHANGED_NEW_AREA = "zone",
	MERCHANT_SHOW = "merchant",
	MERCHANT_UPDATE = "merchant",
	MERCHANT_CLOSED = "merchant",
}

-- The name each stale handler's failure is kept under for /skillup report, made once.
---@type table<SkillUpStale, string>
local LABELS = {}
for _, name in ipairs(ORDER) do
	LABELS[name] = "stale " .. name
end

---@type table<SkillUpStale, fun(priceItems?: table<integer, true>)>
local handlers = {}
---@type table<SkillUpStale, fun()[]>
local observers = {}
---@type table<string, (fun(): SkillUpChange?, table<integer, true>?)[]>
local watchers = {}

---@param kinds table<SkillUpChange, true>
---@param priceItems? table<integer, true>
local function Apply(kinds, priceItems)
	-- Other plan inputs in the same event still invalidate all plans.
	if kinds.replan and not ns.RoutePriceUpdateSkillLine() then
		priceItems = nil
	end
	for kind in pairs(kinds) do
		if kind ~= "prices" and kind ~= "sources" and kind ~= "replan" and STALE[kind].plans then
			priceItems = nil
		end
	end
	local stale = {}
	for kind in pairs(kinds) do
		for name in pairs(STALE[kind]) do
			stale[name] = true
		end
	end
	for _, name in ipairs(ORDER) do
		-- Batch these views' redraws until the queued price or replan jobs finish.
		if
			(name == "route" or name == "auctionSearch")
			and (priceItems or kinds.replan or kinds.planReady)
			and ns.RoutePlansPending()
		then
			stale[name] = nil
		end
		local handler = stale[name] and handlers[name]
		if handler then
			-- One failing cache or view doesn't stop the rest; the error is kept for /skillup report.
			ns.core.SafeCall(LABELS[name], handler, priceItems)
		end
		local notified = stale[name] and observers[name]
		if notified then
			for _, observer in ipairs(notified) do
				ns.core.SafeCall(LABELS[name], observer)
			end
		end
	end
end

-- Something changed that no event below reports: a setting, a target, a price.
---@param kind SkillUpChange
---@param also SkillUpChange?
---@param priceItems? table<integer, true> Items whose prices or seller observations changed.
function ns.Changed(kind, also, priceItems)
	assert(STALE[kind], kind)
	local kinds = { [kind] = true }
	if also then
		assert(STALE[also], also)
		kinds[also] = true
	end
	Apply(kinds, priceItems)
end

-- How the owner of a cache drops it, or of a view redraws it. A view registers once its frames exist;
-- until then it has nothing to redraw. A hidden view registers nil, so changes run no handler for it.
---@param name SkillUpStale
---@param handler (fun(priceItems?: table<integer, true>))?
function ns.WhenStale(name, handler)
	handlers[name] = handler
end

---@param name SkillUpStale
---@param observer fun()
function ns.WhenStaleObserver(name, observer)
	observers[name] = observers[name] or {}
	observers[name][#observers[name] + 1] = observer
end

-- Item data SkillUp asked for and has not had yet. Item data arrives for any item any addon or the game asked
-- for, on every bag open, merchant page and player coming into view; only SkillUp's own requests change what it
-- shows, so the rest is ignored at the door (#846). An answer clears its request, loaded or not.
---@type table<integer, true>
local requestedItems = {}

-- Ask the client for an item's data; its arrival is then a change SkillUp hears.
---@param itemID integer
function ns.RequestItemData(itemID)
	requestedItems[itemID] = true
	C_Item.RequestLoadItemDataByID(itemID)
end

-- Item data SkillUp asked for arrives in bursts, a route page's names at once. The first of a frame applies at
-- once; the rest of that frame's burst joins one pass on the next frame, so a burst costs at most one pass a
-- frame however long it runs (#846). Bag and merchant bursts are already one pass: the game batches bag slots
-- into BAG_UPDATE_DELAYED, which changes something only when a count SkillUp read moved (ReadCountsMoved below),
-- and what they drop rebuilds lazily (tests/idle_cpu_spec.lua).
local BURSTS = { ITEM_DATA_LOAD_RESULT = true }
---@type number?
local burstFrame
---@type table<SkillUpChange, true>?
local deferred

local function ApplyDeferred()
	local kinds = deferred
	deferred = nil
	if kinds then
		Apply(kinds)
	end
end

local frame = CreateFrame("Frame")
for event in pairs(EVENTS) do
	frame:RegisterEvent(event)
end
frame:SetScript("OnEvent", function(_, event, ...)
	if event == "ITEM_DATA_LOAD_RESULT" then
		local itemID = ...
		if not requestedItems[itemID] then
			return
		end
		requestedItems[itemID] = nil
	end
	local kinds = {}
	if EVENTS[event] then
		kinds[EVENTS[event]] = true
	end
	local priceItems
	local globalPrices = false
	for _, watcher in ipairs(watchers[event] or {}) do
		local ok, kind, items = ns.core.SafeCall(event, watcher, ...)
		if ok and kind then
			kinds[kind] = true
			if kind == "prices" or kind == "sources" then
				if items then
					priceItems = priceItems or {}
					for itemID in pairs(items) do
						priceItems[itemID] = true
					end
				else
					globalPrices = true
				end
			end
		end
	end
	if BURSTS[event] then
		local now = GetTime()
		if burstFrame == now then
			if not deferred then
				deferred = {}
				C_Timer.After(0, ApplyDeferred)
			end
			for kind in pairs(kinds) do
				deferred[kind] = true
			end
			return
		end
		burstFrame = now
	end
	Apply(kinds, not globalPrices and priceItems or nil)
end)

-- The item counts SkillUp has read, by item: in the bags alone and with the bank. Every plan, list and solver
-- reads the bags through ns.Have or RouteDemand.Count, which note each item here, so these are the only counts
-- anything SkillUp shows depends on. BAG_UPDATE_DELAYED fires on every slot the game touches, many times a minute
-- with nothing SkillUp reads moving (a bag sorted, a quest item, loot of other items); it is a bag change only
-- when one of these counts moved, so a cached plan is not rebuilt for nothing (#850).
-- Each bag event reads these items' counts again: the reagents and results of the plans SkillUp has made, far
-- cheaper than the plan rebuild it saves.
---@type table<integer, { bags: integer?, all: integer? }>
local readCounts = {}

---@param itemID integer
---@param includeBank boolean
---@return integer?
local function CountNow(itemID, includeBank)
	local ok, count = pcall(C_Item.GetItemCount, itemID, includeBank)
	return ok and ns.Readable(count) or nil
end

-- Called by every reader of a bag count, so the next bag event checks this item.
---@param itemID integer
function ns.NoteItemCount(itemID)
	if not readCounts[itemID] then
		readCounts[itemID] = { bags = CountNow(itemID, false), all = CountNow(itemID, true) }
	end
end

-- Whether a count SkillUp read moved since the last bag event; it takes the new counts as seen. A count the
-- client won't hand over is unknown, not unchanged: it counts as a move, as every bag event did before #850, and
-- stays unknown so the first count it hands over afterwards moves too.
---@return boolean
local function ReadCountsMoved()
	local moved = false
	for itemID, seen in pairs(readCounts) do
		local bags, all = CountNow(itemID, false), CountNow(itemID, true)
		if bags == nil or all == nil or bags ~= seen.bags or all ~= seen.all then
			moved = true
		end
		seen.bags, seen.all = bags, all
	end
	return moved
end

-- A file's own work on a game event, run before anything is dropped or redrawn for it. It returns
-- what else it found changed, which joins the event's own change in one pass. It is given the event's arguments.
---@param event WowEvent
---@param watcher fun(...): SkillUpChange?, table<integer, true>?
function ns.WhenEvent(event, watcher)
	watchers[event] = watchers[event] or {}
	table.insert(watchers[event], watcher)
	frame:RegisterEvent(event)
end

-- Changing specialisation changes which lessons and patterns a route can use. SPELLS_CHANGED also
-- fires for unrelated spells, so only invalidate recipes when one of these spell flags moves.
local specialisations = {}
for _, requirements in ipairs({ ns.ScrollAbilities, ns.TrainerAbilities }) do
	for _, spell in pairs(requirements) do
		specialisations[spell] = false
	end
end

ns.WhenEvent("SPELLS_CHANGED", function()
	local changed = false
	for spell, previous in pairs(specialisations) do
		local known = C_SpellBook.IsSpellKnown(spell)
		if known ~= previous then
			specialisations[spell] = known
			changed = true
		end
	end
	return changed and "recipes" or nil
end)

ns.WhenEvent("BAG_UPDATE_DELAYED", function()
	return ReadCountsMoved() and "bags" or nil
end)

ns.WhenEvent("BANKFRAME_OPENED", function()
	return ReadCountsMoved() and "bags" or nil
end)


end
FT.embedded.SkillUpForever:Add("SkillUpForever", Component, "Core/Changes.lua")
