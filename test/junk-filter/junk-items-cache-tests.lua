--- @diagnostic disable: undefined-global

local Harness = require("test/harness")
local Matchers = require("test/matchers")
local Mocks = require("test/mocks")

-- ============================================================================
-- Setup
-- ============================================================================

--- @type ItemFilterResult
local JUNK = "JUNK"
--- @type ItemFilterResult
local NOT_JUNK = "NOT_JUNK"
--- @type ItemFilterResult
local PASS = "PASS"

--- Returns `JunkItemsCache` and the spies of its mocks, from a new context where the modules it uses are mocks.
--- A test changes what a method returns with `GetStub()`.
--- @return JunkItemsCache JunkItemsCache
--- @return JunkItemsCacheTestSpies spies
local function setupContext()
  local Context = Harness:NewContext()

  local Blizzard = { Utils = {} }
  local BlizzardUtilsSpy = Mocks:CreateSpy(Blizzard.Utils)
  BlizzardUtilsSpy:Stub("GetElapsedTime"):Returns(0)

  -- Each color wraps its text in `name[...]`.
  local Colors = {}
  for _, name in ipairs({ "Grey", "Red", "White" }) do
    Colors[name] = function(text) return name:lower() .. "[" .. text .. "]" end
  end

  local BagItemsCache = {}
  local BagItemsCacheSpy = Mocks:CreateSpy(BagItemsCache)
  BagItemsCacheSpy:Stub("GetVersion"):Returns(0)

  -- Orders items by `price`, in place of the real comparison.
  local Items = { compareByStackPrice = function(a, b) return a.price < b.price end }
  local ItemsSpy = Mocks:CreateSpy(Items)
  ItemsSpy:Stub("IsItemLocked"):Returns(false)
  ItemsSpy:Stub("IsItemStillInBags"):Returns(true)

  local JunkFilter = {}
  local JunkFilterSpy = Mocks:CreateSpy(JunkFilter)
  JunkFilterSpy:Stub("GetSellBlockReason"):Returns(nil)

  local StateManager = {}
  local StateManagerSpy = Mocks:CreateSpy(StateManager)
  StateManagerSpy:Stub("GetGlobalState"):Returns({ inclusions = {}, exclusions = {} })
  StateManagerSpy:Stub("GetProfileState"):Returns({ settings = {} })

  -- Keeps the handler registered for each event, so a test can fire it.
  local handlers = {}
  local EventManager = {}
  local EventManagerSpy = Mocks:CreateSpy(EventManager)
  EventManagerSpy:Stub("On"):Invokes(function(_, event, handler) handlers[event] = handler end)

  Context:Load("src/events/events.lua")
  Context:SetModule("Blizzard", Blizzard)
  Context:SetModule("BagItemsCache", BagItemsCache)
  Context:SetModule("Colors", Colors)
  Context:SetModule("EventManager", EventManager)
  Context:SetModule("ItemFilters", { JUNK = JUNK, NOT_JUNK = NOT_JUNK, PASS = PASS })
  Context:SetModule("Items", Items)
  Context:SetModule("JunkFilter", JunkFilter)
  Context:SetModule("StateManager", StateManager)
  Context:Load("src/junk-filter/junk-items-cache.lua")

  --- @class JunkItemsCacheTestSpies
  local spies = {
    --- The version never changes. A test stubs `GetItems()` with `stubGetItems()`.
    BagItemsCacheSpy = BagItemsCacheSpy,

    --- The time is always 0.
    BlizzardUtilsSpy = BlizzardUtilsSpy,

    --- Every item is in the bags and is not locked.
    ItemsSpy = ItemsSpy,

    --- No item is blocked from being sold. A test stubs `GetResult()`.
    JunkFilterSpy = JunkFilterSpy,

    --- The settings and the global lists never change.
    StateManagerSpy = StateManagerSpy
  }

  --- Calls the handler that `JunkItemsCache` registered for a game event.
  --- @param event string
  function spies.fireEvent(event) handlers[event]() end

  --- @type Events
  spies.E = Context:GetModule("Events")

  return Context:GetModule("JunkItemsCache"), spies
end

--- Stubs `BagItemsCache:GetItems()` like the real method: it empties the given array, or a new one, and fills it
--- with `bagItems`.
--- @param bagItemsCacheSpy MockSpy
--- @param bagItems BagItem[]
local function stubGetItems(bagItemsCacheSpy, bagItems)
  bagItemsCacheSpy:Stub("GetItems"):Invokes(function(_, items)
    items = items or {}
    for key in pairs(items) do items[key] = nil end
    for i, item in ipairs(bagItems) do items[i] = item end
    return items
  end)
end

--- Stubs `JunkFilter:GetResult()` to return `JUNK` for an item in `sellItems` when selling and in `destroyItems` when
--- destroying, and `PASS` for any other.
--- @param junkFilterSpy MockSpy
--- @param sellItems BagItem[]
--- @param destroyItems BagItem[]
local function stubGetResult(junkFilterSpy, sellItems, destroyItems)
  junkFilterSpy:Stub("GetResult"):Invokes(function(_, item, filterType)
    for _, junkItem in ipairs(filterType == "SELL" and sellItems or destroyItems) do
      if junkItem == item then return JUNK end
    end
    return PASS
  end)
end

--- Stubs `JunkFilter:GetResult()` to return `JUNK` or `NOT_JUNK`, as `isJunk` says, and `"<filterType> reason"`, such as
--- `"SELL reason"`.
--- @param junkFilterSpy MockSpy
--- @param isJunk boolean
local function stubGetResultReason(junkFilterSpy, isJunk)
  junkFilterSpy:Stub("GetResult"):Invokes(function(_, _, filterType)
    return isJunk and JUNK or NOT_JUNK, filterType .. " reason"
  end)
end

-- ============================================================================
-- Tests - JunkItemsCache:GetVersion()
-- ============================================================================

-- Test: stays the same while nothing changes.
do
  local JunkItemsCache = setupContext()
  local version = JunkItemsCache:GetVersion()
  assert(JunkItemsCache:GetVersion() == version)
end

-- Test: increases when the bag items cache changes.
do
  local JunkItemsCache, spies = setupContext()
  local version = JunkItemsCache:GetVersion()

  spies.BagItemsCacheSpy:GetStub("GetVersion"):Returns(1)

  assert(JunkItemsCache:GetVersion() > version)
end

-- Test: increases when the active profile's settings change.
do
  local JunkItemsCache, spies = setupContext()
  local version = JunkItemsCache:GetVersion()

  spies.StateManagerSpy:GetStub("GetProfileState"):Returns({ settings = {} })

  assert(JunkItemsCache:GetVersion() > version)
end

-- Test: increases when a global list changes.
do
  for _, listKey in ipairs({ "inclusions", "exclusions" }) do
    local JunkItemsCache, spies = setupContext()
    local globalState = { inclusions = {}, exclusions = {} }
    spies.StateManagerSpy:GetStub("GetGlobalState"):Returns(globalState)
    local version = JunkItemsCache:GetVersion()

    spies.StateManagerSpy:GetStub("GetGlobalState"):Returns({
      inclusions = globalState.inclusions,
      exclusions = globalState.exclusions,
      [listKey] = {}
    })

    assert(JunkItemsCache:GetVersion() > version, listKey)
  end
end

-- Test: increases when the player levels up.
do
  local JunkItemsCache, spies = setupContext()
  local version = JunkItemsCache:GetVersion()

  spies.fireEvent(spies.E.Wow.PlayerLevelUp)

  assert(JunkItemsCache:GetVersion() > version)
end

-- Test: stays the same when other global state changes.
do
  local JunkItemsCache, spies = setupContext()
  local globalState = { inclusions = {}, exclusions = {}, points = {} }
  spies.StateManagerSpy:GetStub("GetGlobalState"):Returns(globalState)
  local version = JunkItemsCache:GetVersion()

  spies.StateManagerSpy:GetStub("GetGlobalState"):Returns({
    inclusions = globalState.inclusions,
    exclusions = globalState.exclusions,
    points = {}
  })

  assert(JunkItemsCache:GetVersion() == version)
end

-- ============================================================================
-- Tests - JunkItemsCache:GetJunkItems()
-- ============================================================================

-- Test: returns the array it is given.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, {})
  local given = {}

  assert(JunkItemsCache:GetJunkItems(given) == given)
end

-- Test: keeps the items that are junk, and removes the rest.
do
  local JunkItemsCache, spies = setupContext()
  local itemA, itemB, itemC, itemD = { id = 1 }, { id = 2 }, { id = 3 }, { id = 4 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB, itemC, itemD })
  spies.JunkFilterSpy:Stub("GetResult"):Invokes(function(_, item) return item == itemC and JUNK or PASS end)

  local result = JunkItemsCache:GetJunkItems()

  assert(Matchers:IsDeepEqual(result, { itemC }))
end

-- Test: keeps the items that are junk only for selling, and removes the rest.
do
  local JunkItemsCache, spies = setupContext()
  local sellOnly = { name = "a", price = 1, quantity = 1, quality = 1 }
  local both = { name = "a", price = 2, quantity = 1, quality = 1 }
  local notJunk = { name = "a", price = 3, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { sellOnly, both, notJunk })
  stubGetResult(spies.JunkFilterSpy, { sellOnly, both }, { both })

  local result = JunkItemsCache:GetJunkItems()

  assert(Matchers:IsDeepEqual(result, { sellOnly, both }))
end

-- Test: keeps the items that are junk only for destroying, and removes the rest.
do
  local JunkItemsCache, spies = setupContext()
  local destroyOnly = { name = "a", price = 1, quantity = 1, quality = 1 }
  local both = { name = "a", price = 2, quantity = 1, quality = 1 }
  local notJunk = { name = "a", price = 3, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { destroyOnly, both, notJunk })
  stubGetResult(spies.JunkFilterSpy, { both }, { destroyOnly, both })

  local result = JunkItemsCache:GetJunkItems()

  assert(Matchers:IsDeepEqual(result, { destroyOnly, both }))
end

-- Test: sorts the items with `Items.compareByStackPrice()`.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 5, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  local itemC = { name = "a", price = 3, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB, itemC })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")

  local result = JunkItemsCache:GetJunkItems()

  assert(Matchers:IsDeepEqual(result, { itemB, itemC, itemA }))
end

-- Test: keeps only the first `limit` items in sort order.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 5, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  local itemC = { name = "a", price = 3, quantity = 1, quality = 1 }
  local itemD = { name = "a", price = 1, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB, itemC, itemD })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")

  local result = JunkItemsCache:GetJunkItems(nil, 2)

  assert(Matchers:IsDeepEqual(result, { itemD, itemB }))
end

-- Test: keeps every item when `limit` is more than the number of junk items.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 5, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")

  local result = JunkItemsCache:GetJunkItems(nil, 10)

  assert(Matchers:IsDeepEqual(result, { itemB, itemA }))
end

-- Test: keeps locked items, without checking them.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 1, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  local IsItemLockedStub = spies.ItemsSpy:GetStub("IsItemLocked"):Returns(true)

  local result = JunkItemsCache:GetJunkItems()

  assert(Matchers:IsDeepEqual(result, { itemA, itemB }))
  assert(#IsItemLockedStub.calls == 0)
end

-- Test: leaves out an item that is no longer in the bags.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 1, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  JunkItemsCache:GetJunkItems()

  spies.ItemsSpy:GetStub("IsItemStillInBags"):Invokes(function(_, item) return item ~= itemA end)
  local result = JunkItemsCache:GetJunkItems()

  assert(Matchers:IsDeepEqual(result, { itemB }))
end

-- ============================================================================
-- Tests - JunkItemsCache junk items and the version
-- ============================================================================

-- Test: runs the filters once for each item, selling and destroying, however many times the items are read.
do
  local JunkItemsCache, spies = setupContext()
  local item = { name = "a", price = 1, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { item })
  local GetResultStub = spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")

  JunkItemsCache:GetJunkItems()
  JunkItemsCache:GetSellableJunkItems()
  JunkItemsCache:GetDestroyableJunkItems()
  JunkItemsCache:IsSellableJunkItem(item)
  JunkItemsCache:IsDestroyableJunkItem(item)

  assert(#GetResultStub.calls == 2)
  assert(GetResultStub.calls[1][2] == "SELL")
  assert(GetResultStub.calls[2][2] == "DESTROY")
end

-- Test: runs the filters again when the version changes.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, { { name = "a", price = 1, quantity = 1, quality = 1 } })
  local GetResultStub = spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  JunkItemsCache:GetJunkItems()

  spies.BagItemsCacheSpy:GetStub("GetVersion"):Returns(1)
  JunkItemsCache:GetJunkItems()

  assert(#GetResultStub.calls == 4)
end

-- Test: finds the junk items in the bag items of the new version.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 1, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  local bagItems = { itemA }
  stubGetItems(spies.BagItemsCacheSpy, bagItems)
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  JunkItemsCache:GetJunkItems()

  bagItems[1] = itemB
  spies.BagItemsCacheSpy:GetStub("GetVersion"):Returns(1)
  local result = JunkItemsCache:GetJunkItems()

  assert(Matchers:IsDeepEqual(result, { itemB }))
end

-- ============================================================================
-- Tests - JunkItemsCache:GetSellableJunkItems()
-- ============================================================================

-- Test: keeps only the first `limit` items in sort order.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 5, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")

  local result = JunkItemsCache:GetSellableJunkItems(nil, 1)

  assert(Matchers:IsDeepEqual(result, { itemB }))
end

-- Test: leaves out the items that are junk only for destroying.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 1, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  stubGetResult(spies.JunkFilterSpy, { itemB }, { itemA, itemB })

  local result = JunkItemsCache:GetSellableJunkItems()

  assert(Matchers:IsDeepEqual(result, { itemB }))
end

-- Test: leaves out locked items.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 1, quantity = 1, quality = 1, isLocked = true }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  local itemC = { name = "a", price = 3, quantity = 1, quality = 1, isLocked = true }
  local itemD = { name = "a", price = 4, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB, itemC, itemD })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  spies.ItemsSpy:GetStub("IsItemLocked"):Invokes(function(_, item) return item.isLocked == true end)

  local result = JunkItemsCache:GetSellableJunkItems()

  assert(Matchers:IsDeepEqual(result, { itemB, itemD }))
end

-- Test: skips locked items without counting them toward `limit`.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 1, quantity = 1, quality = 1, isLocked = true }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  local itemC = { name = "a", price = 3, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB, itemC })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  spies.ItemsSpy:GetStub("IsItemLocked"):Invokes(function(_, item) return item.isLocked == true end)

  local result = JunkItemsCache:GetSellableJunkItems(nil, 1)

  assert(Matchers:IsDeepEqual(result, { itemB }))
end

-- Test: leaves out items that cannot be sold right now.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 1, quantity = 1, quality = 1, isBlocked = true }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  spies.JunkFilterSpy:GetStub("GetSellBlockReason"):Invokes(function(_, item)
    return item.isBlocked and "reason" or nil
  end)

  local result = JunkItemsCache:GetSellableJunkItems()

  assert(Matchers:IsDeepEqual(result, { itemB }))
end

-- Test: leaves out an item that is no longer in the bags.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 1, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  JunkItemsCache:GetSellableJunkItems()

  spies.ItemsSpy:GetStub("IsItemStillInBags"):Invokes(function(_, item) return item ~= itemA end)
  local result = JunkItemsCache:GetSellableJunkItems()

  assert(Matchers:IsDeepEqual(result, { itemB }))
end

-- ============================================================================
-- Tests - JunkItemsCache:GetDestroyableJunkItems()
-- ============================================================================

-- Test: keeps only the first `limit` items in sort order.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 5, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")

  local result = JunkItemsCache:GetDestroyableJunkItems(nil, 1)

  assert(Matchers:IsDeepEqual(result, { itemB }))
end

-- Test: leaves out the items that are junk only for selling.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 1, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  stubGetResult(spies.JunkFilterSpy, { itemA, itemB }, { itemB })

  local result = JunkItemsCache:GetDestroyableJunkItems()

  assert(Matchers:IsDeepEqual(result, { itemB }))
end

-- Test: leaves out locked items.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 1, quantity = 1, quality = 1, isLocked = true }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  spies.ItemsSpy:GetStub("IsItemLocked"):Invokes(function(_, item) return item.isLocked == true end)

  local result = JunkItemsCache:GetDestroyableJunkItems()

  assert(Matchers:IsDeepEqual(result, { itemB }))
end

-- Test: keeps items that cannot be sold right now.
do
  local JunkItemsCache, spies = setupContext()
  local item = { name = "a", price = 1, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { item })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  spies.JunkFilterSpy:GetStub("GetSellBlockReason"):Returns("reason")

  local result = JunkItemsCache:GetDestroyableJunkItems()

  assert(Matchers:IsDeepEqual(result, { item }))
end

-- ============================================================================
-- Tests - JunkItemsCache:GetNumJunkItems()
-- ============================================================================

-- Test: returns how many items are sellable junk and how many are destroyable junk.
do
  local JunkItemsCache, spies = setupContext()
  local sellOnlyA = { name = "a", price = 1, quantity = 1, quality = 1 }
  local sellOnlyB = { name = "a", price = 1, quantity = 1, quality = 1 }
  local both = { name = "a", price = 1, quantity = 1, quality = 1 }
  local destroyOnly = { name = "a", price = 1, quantity = 1, quality = 1 }
  local notJunk = { name = "a", price = 1, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { sellOnlyA, sellOnlyB, both, destroyOnly, notJunk })
  stubGetResult(spies.JunkFilterSpy, { sellOnlyA, sellOnlyB, both }, { both, destroyOnly })

  local numSellable, numDestroyable = JunkItemsCache:GetNumJunkItems()

  assert(numSellable == 3)
  assert(numDestroyable == 2)
end

-- Test: does not count locked items.
do
  local JunkItemsCache, spies = setupContext()
  local lockedSell = { name = "a", price = 1, quantity = 1, quality = 1, isLocked = true }
  local sell = { name = "a", price = 2, quantity = 1, quality = 1 }
  local lockedDestroy = { name = "a", price = 3, quantity = 1, quality = 1, isLocked = true }
  local destroy = { name = "a", price = 4, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { lockedSell, sell, lockedDestroy, destroy })
  stubGetResult(spies.JunkFilterSpy, { lockedSell, sell }, { lockedDestroy, destroy })
  spies.ItemsSpy:GetStub("IsItemLocked"):Invokes(function(_, item) return item.isLocked == true end)

  local numSellable, numDestroyable = JunkItemsCache:GetNumJunkItems()

  assert(numSellable == 1)
  assert(numDestroyable == 1)
end

-- Test: keeps the counts before the interval has passed.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, { { name = "a", price = 1, quantity = 1, quality = 1 } })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  local numSellable, numDestroyable = JunkItemsCache:GetNumJunkItems()

  assert(numSellable == 1)
  assert(numDestroyable == 1)

  spies.ItemsSpy:GetStub("IsItemLocked"):Returns(true)
  spies.BlizzardUtilsSpy:GetStub("GetElapsedTime"):Returns(JunkItemsCache.COUNT_INTERVAL_SECONDS - 0.01)
  numSellable, numDestroyable = JunkItemsCache:GetNumJunkItems()

  assert(numSellable == 1)
  assert(numDestroyable == 1)
end

-- Test: counts again once the interval has passed.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, { { name = "a", price = 1, quantity = 1, quality = 1 } })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  local numSellable, numDestroyable = JunkItemsCache:GetNumJunkItems()

  assert(numSellable == 1)
  assert(numDestroyable == 1)

  spies.ItemsSpy:GetStub("IsItemLocked"):Returns(true)
  spies.BlizzardUtilsSpy:GetStub("GetElapsedTime"):Returns(JunkItemsCache.COUNT_INTERVAL_SECONDS)
  numSellable, numDestroyable = JunkItemsCache:GetNumJunkItems()

  assert(numSellable == 0)
  assert(numDestroyable == 0)
end

-- Test: counts again when the version changes.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, { { name = "a", price = 1, quantity = 1, quality = 1 } })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  local numSellable, numDestroyable = JunkItemsCache:GetNumJunkItems()

  assert(numSellable == 1)
  assert(numDestroyable == 1)

  spies.ItemsSpy:GetStub("IsItemLocked"):Returns(true)
  spies.BagItemsCacheSpy:GetStub("GetVersion"):Returns(1)
  numSellable, numDestroyable = JunkItemsCache:GetNumJunkItems()

  assert(numSellable == 0)
  assert(numDestroyable == 0)
end

-- ============================================================================
-- Tests - JunkItemsCache:GetNumJunkItemsText()
-- ============================================================================

-- Test: returns `(-/-)` before the bag items have been scanned.
do
  local JunkItemsCache = setupContext()
  assert(JunkItemsCache:GetNumJunkItemsText() == "grey[(white[-]/red[-])]")
end

-- Test: returns the sellable and destroyable counts once the bag items have been scanned.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 1, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  stubGetResult(spies.JunkFilterSpy, { itemA, itemB }, { itemB })
  spies.BagItemsCacheSpy:GetStub("GetVersion"):Returns(1)

  assert(JunkItemsCache:GetNumJunkItemsText() == "grey[(white[2]/red[1])]")
end

-- Test: returns the new counts when they change.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, { { name = "a", price = 1, quantity = 1, quality = 1 } })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  spies.BagItemsCacheSpy:GetStub("GetVersion"):Returns(1)

  assert(JunkItemsCache:GetNumJunkItemsText() == "grey[(white[1]/red[1])]")

  spies.ItemsSpy:GetStub("IsItemLocked"):Returns(true)
  spies.BagItemsCacheSpy:GetStub("GetVersion"):Returns(2)

  assert(JunkItemsCache:GetNumJunkItemsText() == "grey[(white[0]/red[0])]")
end

-- ============================================================================
-- Tests - JunkItemsCache:GetNumSellBlockedJunkItems()
-- ============================================================================

-- Test: counts the junk items for selling that cannot be sold right now.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, {
    { name = "a", price = 1, quantity = 1, quality = 1, isJunk = true, isBlocked = true },
    { name = "a", price = 1, quantity = 1, quality = 1, isJunk = true, isBlocked = true },
    { name = "a", price = 1, quantity = 1, quality = 1, isJunk = true },
    { name = "a", price = 1, quantity = 1, quality = 1, isBlocked = true },
    { name = "a", price = 1, quantity = 1, quality = 1 }
  })
  spies.JunkFilterSpy:Stub("GetResult"):Invokes(function(_, item) return item.isJunk == true and JUNK or PASS end)
  spies.JunkFilterSpy:GetStub("GetSellBlockReason"):Invokes(function(_, item)
    return item.isBlocked and "reason" or nil
  end)

  assert(JunkItemsCache:GetNumSellBlockedJunkItems() == 2)
end

-- ============================================================================
-- Tests - JunkItemsCache:GetTotalJunkPrice()
-- ============================================================================

-- Test: returns the total of the stack prices of the junk items.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { price = 1, stackPrice = 30 }
  local itemB = { price = 2, stackPrice = 12 }
  local notJunk = { price = 3, stackPrice = 500 }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB, notJunk })
  stubGetResult(spies.JunkFilterSpy, { itemA, itemB }, { itemA })
  spies.ItemsSpy:Stub("GetStackPrice"):Invokes(function(_, item) return item.stackPrice end)

  assert(JunkItemsCache:GetTotalJunkPrice() == 42)
end

-- Test: returns 0 when there are no junk items.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, { { price = 1, stackPrice = 30 } })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(PASS)
  spies.ItemsSpy:Stub("GetStackPrice"):Invokes(function(_, item) return item.stackPrice end)

  assert(JunkItemsCache:GetTotalJunkPrice() == 0)
end

-- Test: includes locked items.
do
  local JunkItemsCache, spies = setupContext()
  local locked = { price = 1, stackPrice = 30, isLocked = true }
  local unlocked = { price = 2, stackPrice = 12 }
  stubGetItems(spies.BagItemsCacheSpy, { locked, unlocked })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  spies.ItemsSpy:GetStub("IsItemLocked"):Invokes(function(_, item) return item.isLocked == true end)
  spies.ItemsSpy:Stub("GetStackPrice"):Invokes(function(_, item) return item.stackPrice end)

  assert(JunkItemsCache:GetTotalJunkPrice() == 42)
end

-- ============================================================================
-- Tests - JunkItemsCache:GetNextSellableJunkItem()
-- ============================================================================

-- Test: returns the first sellable junk item in sort order.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 5, quantity = 1, quality = 1, canSell = true }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1, canSell = true }
  local itemC = { name = "a", price = 1, quantity = 1, quality = 1, canSell = false }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB, itemC })
  spies.JunkFilterSpy:Stub("GetResult"):Invokes(function(_, item) return item.canSell and JUNK or PASS end)

  assert(JunkItemsCache:GetNextSellableJunkItem() == itemB)
end

-- Test: returns nil when no item is sellable junk.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, { {} })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(PASS)

  assert(JunkItemsCache:GetNextSellableJunkItem() == nil)
end

-- Test: skips a locked item.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 5, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1, isLocked = true }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  spies.ItemsSpy:GetStub("IsItemLocked"):Invokes(function(_, item) return item.isLocked == true end)

  assert(JunkItemsCache:GetNextSellableJunkItem() == itemA)
end

-- Test: returns nil when every sellable junk item is locked.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, { { name = "a", price = 2, quantity = 1, quality = 1 } })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  spies.ItemsSpy:GetStub("IsItemLocked"):Returns(true)

  assert(JunkItemsCache:GetNextSellableJunkItem() == nil)
end

-- Test: stops checking locks at the first item that is not locked.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, {
    { name = "a", price = 1, quantity = 1, quality = 1 },
    { name = "a", price = 2, quantity = 1, quality = 1 },
    { name = "a", price = 3, quantity = 1, quality = 1 }
  })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  local IsItemLockedStub = spies.ItemsSpy:GetStub("IsItemLocked"):Returns(false)

  JunkItemsCache:GetNextSellableJunkItem()

  assert(#IsItemLockedStub.calls == 1)
end

-- ============================================================================
-- Tests - JunkItemsCache:GetNextDestroyableJunkItem()
-- ============================================================================

-- Test: returns the first destroyable junk item in sort order.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 5, quantity = 1, quality = 1, canDestroy = true }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1, canDestroy = true }
  local itemC = { name = "a", price = 1, quantity = 1, quality = 1, canDestroy = false }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB, itemC })
  spies.JunkFilterSpy:Stub("GetResult"):Invokes(function(_, item) return item.canDestroy and JUNK or PASS end)

  assert(JunkItemsCache:GetNextDestroyableJunkItem() == itemB)
end

-- Test: returns nil when no item is destroyable junk.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, { {} })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(PASS)

  assert(JunkItemsCache:GetNextDestroyableJunkItem() == nil)
end

-- Test: skips a locked item.
do
  local JunkItemsCache, spies = setupContext()
  local itemA = { name = "a", price = 5, quantity = 1, quality = 1 }
  local itemB = { name = "a", price = 2, quantity = 1, quality = 1, isLocked = true }
  stubGetItems(spies.BagItemsCacheSpy, { itemA, itemB })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  spies.ItemsSpy:GetStub("IsItemLocked"):Invokes(function(_, item) return item.isLocked == true end)

  assert(JunkItemsCache:GetNextDestroyableJunkItem() == itemA)
end

-- Test: returns nil when every destroyable junk item is locked.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, { { name = "a", price = 2, quantity = 1, quality = 1 } })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  spies.ItemsSpy:GetStub("IsItemLocked"):Returns(true)

  assert(JunkItemsCache:GetNextDestroyableJunkItem() == nil)
end

-- Test: stops checking locks at the first item that is not locked.
do
  local JunkItemsCache, spies = setupContext()
  stubGetItems(spies.BagItemsCacheSpy, {
    { name = "a", price = 1, quantity = 1, quality = 1 },
    { name = "a", price = 2, quantity = 1, quality = 1 },
    { name = "a", price = 3, quantity = 1, quality = 1 }
  })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")
  local IsItemLockedStub = spies.ItemsSpy:GetStub("IsItemLocked"):Returns(false)

  JunkItemsCache:GetNextDestroyableJunkItem()

  assert(#IsItemLockedStub.calls == 1)
end

-- ============================================================================
-- Tests - JunkItemsCache:GetResult()
-- ============================================================================

-- Test: returns the result and the reason of each filter type.
do
  local JunkItemsCache, spies = setupContext()
  local item = { name = "a", price = 1, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { item })
  spies.JunkFilterSpy:Stub("GetResult"):Invokes(function(_, _, filterType)
    if filterType == "SELL" then return JUNK, "sell reason" end
    return NOT_JUNK, "destroy reason"
  end)

  local sellResult, sellReason = JunkItemsCache:GetResult(item, "SELL")
  local destroyResult, destroyReason = JunkItemsCache:GetResult(item, "DESTROY")

  assert(sellResult == JUNK)
  assert(sellReason == "sell reason")
  assert(destroyResult == NOT_JUNK)
  assert(destroyReason == "destroy reason")
end

-- Test: returns NOT_JUNK for an item that a filter excluded, and PASS for one that no filter matched.
do
  local JunkItemsCache, spies = setupContext()
  local excluded = { name = "a", price = 1, quantity = 1, quality = 1 }
  local unmatched = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { excluded, unmatched })
  spies.JunkFilterSpy:Stub("GetResult"):Invokes(function(_, item) return item == excluded and NOT_JUNK or PASS end)

  local excludedResult = JunkItemsCache:GetResult(excluded, "DESTROY")
  local unmatchedResult = JunkItemsCache:GetResult(unmatched, "DESTROY")

  assert(excludedResult == NOT_JUNK)
  assert(unmatchedResult == PASS)
end

-- Test: returns nil for an item that is not one of the bag items.
do
  local JunkItemsCache, spies = setupContext()
  local item = { name = "a", price = 1, quantity = 1, quality = 1 }
  local otherItem = { name = "a", price = 2, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { item })
  spies.JunkFilterSpy:Stub("GetResult"):Returns(JUNK, "reason")

  local result, reason = JunkItemsCache:GetResult(otherItem, "SELL")

  assert(result == nil)
  assert(reason == nil)
end

-- ============================================================================
-- Tests - JunkItemsCache:IsSellableJunkItem()
-- ============================================================================

-- Test: returns true and the sell reason for a junk item.
do
  local JunkItemsCache, spies = setupContext()
  local item = { name = "a", price = 1, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { item })
  stubGetResultReason(spies.JunkFilterSpy, true)

  local isSellableJunk, reason = JunkItemsCache:IsSellableJunkItem(item)

  assert(isSellableJunk == true)
  assert(reason == "SELL reason")
end

-- Test: returns false and the block reason for a junk item that cannot be sold right now.
do
  local JunkItemsCache, spies = setupContext()
  local item = { name = "a", price = 1, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { item })
  stubGetResultReason(spies.JunkFilterSpy, true)
  spies.JunkFilterSpy:GetStub("GetSellBlockReason"):Returns("block reason")

  local isSellableJunk, reason = JunkItemsCache:IsSellableJunkItem(item)

  assert(isSellableJunk == false)
  assert(reason == "block reason")
end

-- Test: returns false and the sell reason for an item that is not junk, even if it cannot be sold right now.
do
  local JunkItemsCache, spies = setupContext()
  local item = { name = "a", price = 1, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { item })
  stubGetResultReason(spies.JunkFilterSpy, false)
  spies.JunkFilterSpy:GetStub("GetSellBlockReason"):Returns("block reason")

  local isSellableJunk, reason = JunkItemsCache:IsSellableJunkItem(item)

  assert(isSellableJunk == false)
  assert(reason == "SELL reason")
end

-- Test: returns the reasons of the new items after the version changes.
do
  local JunkItemsCache, spies = setupContext()
  local oldItem = { name = "a", price = 1, quantity = 1, quality = 1 }
  local newItem = { name = "a", price = 2, quantity = 1, quality = 1 }
  local bagItems = { oldItem }
  local reason = "old reason"
  stubGetItems(spies.BagItemsCacheSpy, bagItems)
  spies.JunkFilterSpy:Stub("GetResult"):Invokes(function() return JUNK, reason end)
  JunkItemsCache:IsSellableJunkItem(oldItem)

  bagItems[1] = newItem
  reason = "new reason"
  spies.BagItemsCacheSpy:GetStub("GetVersion"):Returns(1)
  local isNewSellable, newReason = JunkItemsCache:IsSellableJunkItem(newItem)
  local isOldSellable, oldReason = JunkItemsCache:IsSellableJunkItem(oldItem)

  assert(isNewSellable == true)
  assert(newReason == "new reason")
  assert(isOldSellable == false)
  assert(oldReason == nil)
end

-- ============================================================================
-- Tests - JunkItemsCache:IsDestroyableJunkItem()
-- ============================================================================

-- Test: returns true and the destroy reason for a junk item.
do
  local JunkItemsCache, spies = setupContext()
  local item = { name = "a", price = 1, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { item })
  stubGetResultReason(spies.JunkFilterSpy, true)

  local isDestroyableJunk, reason = JunkItemsCache:IsDestroyableJunkItem(item)

  assert(isDestroyableJunk == true)
  assert(reason == "DESTROY reason")
end

-- Test: returns false and the destroy reason for an item that is not junk.
do
  local JunkItemsCache, spies = setupContext()
  local item = { name = "a", price = 1, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { item })
  stubGetResultReason(spies.JunkFilterSpy, false)

  local isDestroyableJunk, reason = JunkItemsCache:IsDestroyableJunkItem(item)

  assert(isDestroyableJunk == false)
  assert(reason == "DESTROY reason")
end

-- Test: returns true for a junk item that cannot be sold right now.
do
  local JunkItemsCache, spies = setupContext()
  local item = { name = "a", price = 1, quantity = 1, quality = 1 }
  stubGetItems(spies.BagItemsCacheSpy, { item })
  stubGetResultReason(spies.JunkFilterSpy, true)
  spies.JunkFilterSpy:GetStub("GetSellBlockReason"):Returns("block reason")

  local isDestroyableJunk, reason = JunkItemsCache:IsDestroyableJunkItem(item)

  assert(isDestroyableJunk == true)
  assert(reason == "DESTROY reason")
end

-- Test: returns the reasons of the new items after the version changes.
do
  local JunkItemsCache, spies = setupContext()
  local oldItem = { name = "a", price = 1, quantity = 1, quality = 1 }
  local newItem = { name = "a", price = 2, quantity = 1, quality = 1 }
  local bagItems = { oldItem }
  local reason = "old reason"
  stubGetItems(spies.BagItemsCacheSpy, bagItems)
  spies.JunkFilterSpy:Stub("GetResult"):Invokes(function() return JUNK, reason end)
  JunkItemsCache:IsDestroyableJunkItem(oldItem)

  bagItems[1] = newItem
  reason = "new reason"
  spies.BagItemsCacheSpy:GetStub("GetVersion"):Returns(1)
  local isNewDestroyable, newReason = JunkItemsCache:IsDestroyableJunkItem(newItem)
  local isOldDestroyable, oldReason = JunkItemsCache:IsDestroyableJunkItem(oldItem)

  assert(isNewDestroyable == true)
  assert(newReason == "new reason")
  assert(isOldDestroyable == false)
  assert(oldReason == nil)
end

print("All assertions passed.")
