--- @diagnostic disable: undefined-global

local Harness = require("test/harness")
local Mocks = require("test/mocks")
local TestGame = require("test/test-game")

-- ============================================================================
-- Setup
-- ============================================================================

--- Returns `Items` and a test game, from a new context.
--- @return Items Items
--- @return TestGameInstance Game
local function setupContext()
  local Context = Harness:NewContext()
  local Game = TestGame:New(Context)

  Context:Load("src/items/items.lua")

  return Context:GetModule("Items"), Game
end

--- The facts about an item that `Items:IsItemEquipment()` asks the game. Each one is `false` unless set.
--- @class EquipmentFacts
--- @field isEquippable? boolean
--- @field isCosmetic? boolean The item is flagged as cosmetic.
--- @field isArmor? boolean
--- @field isWeapon? boolean
--- @field isGeneric? boolean
--- @field isCosmeticArmor? boolean The subclass is the Cosmetic armor subclass.
--- @field isFishingPole? boolean
--- @field isFinger? boolean
--- @field isNeck? boolean
--- @field isTrinket? boolean
--- @field isHoldable? boolean

--- Makes the fake `Blizzard` of the game answer the given facts about every item.
--- @param Game TestGameInstance
--- @param facts EquipmentFacts
local function stubEquipmentFacts(Game, facts)
  local ItemSpy = Mocks:CreateSpy(Game.Blizzard.Item)
  ItemSpy:Stub("IsEquippable"):Returns(facts.isEquippable == true)
  ItemSpy:Stub("IsCosmetic"):Returns(facts.isCosmetic == true)

  Game.Blizzard.ItemClass = {}
  local ItemClassSpy = Mocks:CreateSpy(Game.Blizzard.ItemClass)
  ItemClassSpy:Stub("IsArmor"):Returns(facts.isArmor == true)
  ItemClassSpy:Stub("IsWeapon"):Returns(facts.isWeapon == true)

  Game.Blizzard.ItemSubclass = {}
  local ItemSubclassSpy = Mocks:CreateSpy(Game.Blizzard.ItemSubclass)
  ItemSubclassSpy:Stub("IsGeneric"):Returns(facts.isGeneric == true)
  ItemSubclassSpy:Stub("IsCosmeticArmor"):Returns(facts.isCosmeticArmor == true)
  ItemSubclassSpy:Stub("IsFishingPole"):Returns(facts.isFishingPole == true)

  Game.Blizzard.InventoryType = {}
  local InventoryTypeSpy = Mocks:CreateSpy(Game.Blizzard.InventoryType)
  InventoryTypeSpy:Stub("IsFinger"):Returns(facts.isFinger == true)
  InventoryTypeSpy:Stub("IsNeck"):Returns(facts.isNeck == true)
  InventoryTypeSpy:Stub("IsTrinket"):Returns(facts.isTrinket == true)
  InventoryTypeSpy:Stub("IsHoldable"):Returns(facts.isHoldable == true)
end

-- ============================================================================
-- Tests - Items:IsItemRefundable()
-- ============================================================================

-- Test: returns true when the game reports seconds left to refund.
do
  local Items, Game = setupContext()
  Game.refundSeconds = 30
  assert(Items:IsItemRefundable({ bag = 0, slot = 1 }) == true)
end

-- Test: returns false when the game reports no refund window.
do
  local Items, Game = setupContext()
  Game.refundSeconds = nil
  assert(Items:IsItemRefundable({ bag = 0, slot = 1 }) == false)
end

-- Test: returns false when no seconds are left to refund.
do
  local Items, Game = setupContext()
  Game.refundSeconds = 0
  assert(Items:IsItemRefundable({ bag = 0, slot = 1 }) == false)
end

-- Test: stops asking the game once the item is found refundable.
do
  local Items, Game = setupContext()
  local item = { bag = 0, slot = 1 }
  Game.refundSeconds = 30
  Items:IsItemRefundable(item)

  Game.refundSeconds = nil

  assert(Items:IsItemRefundable(item) == true)
end

-- Test: keeps asking the game until the item is refundable, so a late refund time is found.
do
  local Items, Game = setupContext()
  local item = { bag = 0, slot = 1 }
  Game.refundSeconds = nil
  assert(Items:IsItemRefundable(item) == false)

  Game.refundSeconds = 30

  assert(Items:IsItemRefundable(item) == true)
end

-- Test: asks the game again once the remembered refund window has ended.
do
  local Items, Game = setupContext()
  local item = { bag = 0, slot = 1 }
  Game.refundSeconds = 30
  Items:IsItemRefundable(item)

  Game.refundSeconds = nil
  Game.time = Game.time + 31

  assert(Items:IsItemRefundable(item) == false)
end

-- ============================================================================
-- Tests - Items:GetStackPrice()
-- ============================================================================

-- Test: returns the price of the whole stack.
do
  local Items = setupContext()
  assert(Items:GetStackPrice({ price = 5, quantity = 3 }) == 15)
end

-- Test: returns 0 for an item with no sell price.
do
  local Items = setupContext()
  assert(Items:GetStackPrice({ noValue = true, price = 5, quantity = 3 }) == 0)
end

-- ============================================================================
-- Tests - Items.compareByStackPrice()
-- ============================================================================

-- Test: puts the lower stack price first.
do
  local Items = setupContext()
  local cheaper = { price = 5, quantity = 1 }
  local pricier = { price = 2, quantity = 4 }

  assert(Items.compareByStackPrice(cheaper, pricier) == true)
  assert(Items.compareByStackPrice(pricier, cheaper) == false)
end

-- Test: puts an item with no sell price before one with a price.
do
  local Items = setupContext()
  local noPrice = { noValue = true, price = 9, quantity = 1 }
  local priced = { price = 1, quantity = 1 }

  assert(Items.compareByStackPrice(noPrice, priced) == true)
  assert(Items.compareByStackPrice(priced, noPrice) == false)
end

-- Test: puts the lower quality first when the stack prices match.
do
  local Items = setupContext()
  local lower = { price = 5, quantity = 1, quality = 1 }
  local higher = { price = 5, quantity = 1, quality = 3 }

  assert(Items.compareByStackPrice(lower, higher) == true)
  assert(Items.compareByStackPrice(higher, lower) == false)
end

-- Test: orders by name when the stack prices and qualities match.
do
  local Items = setupContext()
  local first = { name = "a", price = 5, quantity = 1, quality = 1 }
  local second = { name = "b", price = 5, quantity = 1, quality = 1 }

  assert(Items.compareByStackPrice(first, second) == true)
  assert(Items.compareByStackPrice(second, first) == false)
end

-- Test: puts the lower quantity first when the stack prices, qualities, and names match.
do
  local Items = setupContext()
  local smaller = { name = "a", price = 4, quantity = 1, quality = 1 }
  local larger = { name = "a", price = 2, quantity = 2, quality = 1 }

  assert(Items.compareByStackPrice(smaller, larger) == true)
  assert(Items.compareByStackPrice(larger, smaller) == false)
end

-- Test: orders by bag when everything else matches.
do
  local Items = setupContext()
  local first = { name = "a", price = 5, quantity = 1, quality = 1, bag = 0, slot = 3 }
  local second = { name = "a", price = 5, quantity = 1, quality = 1, bag = 1, slot = 1 }

  assert(Items.compareByStackPrice(first, second) == true)
  assert(Items.compareByStackPrice(second, first) == false)
end

-- Test: orders by slot when everything else, including the bag, matches.
do
  local Items = setupContext()
  local first = { name = "a", price = 5, quantity = 1, quality = 1, bag = 0, slot = 1 }
  local second = { name = "a", price = 5, quantity = 1, quality = 1, bag = 0, slot = 2 }

  assert(Items.compareByStackPrice(first, second) == true)
  assert(Items.compareByStackPrice(second, first) == false)
end

-- Test: returns false when given the same item twice.
do
  local Items = setupContext()
  local item = { name = "a", price = 5, quantity = 1, quality = 1, bag = 0, slot = 1 }
  assert(Items.compareByStackPrice(item, item) == false)
end

-- ============================================================================
-- Tests - Items:IsItemEquipment()
-- ============================================================================

-- Test: returns false for an item that cannot be equipped.
do
  local Items, Game = setupContext()
  stubEquipmentFacts(Game, { isArmor = true })
  assert(Items:IsItemEquipment({ link = "LINK" }) == false)
end

-- Test: returns false for a cosmetic item.
do
  local Items, Game = setupContext()
  stubEquipmentFacts(Game, { isEquippable = true, isCosmetic = true, isArmor = true })
  assert(Items:IsItemEquipment({ link = "LINK" }) == false)
end

-- Test: returns true for armor of a specific subclass.
do
  local Items, Game = setupContext()
  stubEquipmentFacts(Game, { isEquippable = true, isArmor = true })
  assert(Items:IsItemEquipment({ link = "LINK" }) == true)
end

-- Test: returns false for armor of the Cosmetic subclass.
do
  local Items, Game = setupContext()
  stubEquipmentFacts(Game, { isEquippable = true, isArmor = true, isCosmeticArmor = true })
  assert(Items:IsItemEquipment({ link = "LINK" }) == false)
end

-- Test: returns false for armor of the Generic subclass, such as a shirt.
do
  local Items, Game = setupContext()
  stubEquipmentFacts(Game, { isEquippable = true, isArmor = true, isGeneric = true })
  assert(Items:IsItemEquipment({ link = "LINK", invType = "INVTYPE_BODY" }) == false)
end

-- Test: returns true for Generic armor that is a ring, neck, trinket, or holdable.
do
  for _, invTypeFact in ipairs({ "isFinger", "isNeck", "isTrinket", "isHoldable" }) do
    local Items, Game = setupContext()
    local facts = { isEquippable = true, isArmor = true, isGeneric = true }
    facts[invTypeFact] = true
    stubEquipmentFacts(Game, facts)

    assert(Items:IsItemEquipment({ link = "LINK" }) == true)
  end
end

-- Test: returns true for a weapon of a specific subclass.
do
  local Items, Game = setupContext()
  stubEquipmentFacts(Game, { isEquippable = true, isWeapon = true })
  assert(Items:IsItemEquipment({ link = "LINK" }) == true)
end

-- Test: returns false for a weapon of the Generic subclass.
do
  local Items, Game = setupContext()
  stubEquipmentFacts(Game, { isEquippable = true, isWeapon = true, isGeneric = true })
  assert(Items:IsItemEquipment({ link = "LINK" }) == false)
end

-- Test: returns false for a fishing pole.
do
  local Items, Game = setupContext()
  stubEquipmentFacts(Game, { isEquippable = true, isWeapon = true, isFishingPole = true })
  assert(Items:IsItemEquipment({ link = "LINK" }) == false)
end

-- Test: returns false for an item that is neither armor nor a weapon.
do
  local Items, Game = setupContext()
  stubEquipmentFacts(Game, { isEquippable = true })
  assert(Items:IsItemEquipment({ link = "LINK" }) == false)
end

print("All assertions passed.")
