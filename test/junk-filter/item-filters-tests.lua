--- @diagnostic disable: undefined-global, missing-fields

local Harness = require("test/harness")
local Mocks = require("test/mocks")

-- ============================================================================
-- Setup
-- ============================================================================

--- The item quality values that the filters compare against.
local Qualities = { Poor = 0, Common = 1, Uncommon = 2, Rare = 3, Epic = 4 }

--- Returns a mock list with the given name that contains no items.
--- @param name string
--- @return table list
--- @return MockSpy spy
local function mockList(name)
  local list = { name = name }
  local spy = Mocks:CreateSpy(list)
  spy:Stub("Contains"):Returns(false)
  return list, spy
end

--- Returns `ItemFilters` and the spies of its mocks, from a new context where the modules it uses are mocks. The
--- colors return their text unchanged, and coin text is the copper amount followed by `c`. A test changes what a
--- method returns with `GetStub()`.
--- @return ItemFilters ItemFilters
--- @return ItemFiltersTestSpies spies
local function setupContext()
  local Context = Harness:NewContext()

  local InventoryType = {}
  local InventoryTypeSpy = Mocks:CreateSpy(InventoryType)
  InventoryTypeSpy:Stub("IsCloak"):Returns(false)

  local ItemClass = {}
  local ItemClassSpy = Mocks:CreateSpy(ItemClass)
  ItemClassSpy:Stub("IsArmor"):Returns(true)
  ItemClassSpy:Stub("IsWeapon"):Returns(false)

  Context:SetModule("Blizzard", {
    Money = { GetCoinText = function(_, copper) return copper .. "c" end },
    Qualities = Qualities,
    InventoryType = InventoryType,
    ItemClass = ItemClass
  })

  local Items = {}
  local ItemsSpy = Mocks:CreateSpy(Items)
  ItemsSpy:Stub("IsItemEquipment"):Returns(true)
  ItemsSpy:Stub("IsItemBound"):Returns(false)
  ItemsSpy:Stub("IsItemWarbandEquipment"):Returns(true)
  ItemsSpy:Stub("IsItemArtifactRelic"):Returns(true)
  ItemsSpy:Stub("IsItemQuestItem"):Returns(true)
  ItemsSpy:Stub("GetItemLevel"):Returns(60)
  ItemsSpy:Stub("GetItemSubclassName"):Returns("Plate")
  Context:SetModule("Items", Items)

  local ProfileExclusions, ProfileExclusionsSpy = mockList("Profile Exclusions")
  local ProfileInclusions, ProfileInclusionsSpy = mockList("Profile Inclusions")
  local GlobalExclusions, GlobalExclusionsSpy = mockList("Global Exclusions")
  local GlobalInclusions, GlobalInclusionsSpy = mockList("Global Inclusions")
  Context:SetModule("Lists", {
    ProfileExclusions = ProfileExclusions,
    ProfileInclusions = ProfileInclusions,
    GlobalExclusions = GlobalExclusions,
    GlobalInclusions = GlobalInclusions
  })

  local Colors = Context:GetModule("Colors")
  Colors.Grey = function(text) return text end
  Colors.White = function(text) return text end
  Colors.Yellow = function(text) return text end
  Colors.ByQuality = {}

  Context:Load("src/locales/_enUS.lua")
  Context:Load("src/items/item-qualities.lua")
  Context:Load("src/junk-filter/item-filters.lua")

  --- @class ItemFiltersTestSpies
  local spies = {
    --- Every item is plate armor and not a cloak.
    InventoryTypeSpy = InventoryTypeSpy,
    ItemClassSpy = ItemClassSpy,

    --- Every item is equipment of item level 60. It is unbound, warband equipment, an artifact relic, and a quest item.
    ItemsSpy = ItemsSpy,

    --- No list contains any item.
    ProfileExclusionsSpy = ProfileExclusionsSpy,
    ProfileInclusionsSpy = ProfileInclusionsSpy,
    GlobalExclusionsSpy = GlobalExclusionsSpy,
    GlobalInclusionsSpy = GlobalInclusionsSpy
  }

  return Context:GetModule("ItemFilters"), spies
end

--- Returns a state with every quality selected.
--- @return ItemQualitiesState qualities
local function getQualitiesState()
  return { poor = true, common = true, uncommon = true, rare = true, epic = true }
end

-- ============================================================================
-- Tests - Filter scope
-- ============================================================================

-- Test: a scope of one filter type applies only to that type.
do
  local ItemFilters = setupContext()
  local sellState = { enabled = true, scope = "SELL" }
  local destroyState = { enabled = true, scope = "DESTROY" }

  assert(ItemFilters:ExcludeQuestItems({}, sellState, "SELL") == ItemFilters.NOT_JUNK)
  assert(ItemFilters:ExcludeQuestItems({}, sellState, "DESTROY") == ItemFilters.PASS)
  assert(ItemFilters:ExcludeQuestItems({}, destroyState, "DESTROY") == ItemFilters.NOT_JUNK)
  assert(ItemFilters:ExcludeQuestItems({}, destroyState, "SELL") == ItemFilters.PASS)
end

-- Test: a scope of both applies to each filter type.
do
  local ItemFilters = setupContext()
  local state = { enabled = true, scope = "BOTH" }

  assert(ItemFilters:ExcludeQuestItems({}, state, "SELL") == ItemFilters.NOT_JUNK)
  assert(ItemFilters:ExcludeQuestItems({}, state, "DESTROY") == ItemFilters.NOT_JUNK)
end

-- ============================================================================
-- Tests - ItemFilters:ExcludeAboveItemLevel()
-- ============================================================================

-- Test: equipment above the item level is not junk, with a reason naming the option.
do
  local ItemFilters = setupContext()
  local state = { enabled = true, value = 50, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeAboveItemLevel({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.NOT_JUNK)
  assert(reason == "Profile Options > Exclude Above Item Level (50)")
end

-- Test: passes when the option is disabled.
do
  local ItemFilters = setupContext()
  local state = { enabled = false, value = 50, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeAboveItemLevel({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item is not equipment.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("IsItemEquipment"):Returns(false)
  local state = { enabled = true, value = 50, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeAboveItemLevel({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item level is not above the value.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("GetItemLevel"):Returns(50)
  local state = { enabled = true, value = 50, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeAboveItemLevel({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item's quality is not selected.
do
  local ItemFilters = setupContext()
  local qualities = { poor = true, common = true, uncommon = true, rare = true, epic = false }
  local state = { enabled = true, value = 50, scope = "BOTH", qualities = qualities }

  local result, reason = ItemFilters:ExcludeAboveItemLevel({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the filter type is not in the option's scope.
do
  local ItemFilters = setupContext()
  local state = { enabled = true, value = 50, scope = "SELL", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeAboveItemLevel({ quality = Qualities.Epic }, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- ============================================================================
-- Tests - ItemFilters:ByLists()
-- ============================================================================

-- Test: an item on the profile exclusions list is not junk, with the list as the reason.
do
  local ItemFilters, spies = setupContext()
  spies.ProfileExclusionsSpy:GetStub("Contains"):Returns(true)

  local result, reason = ItemFilters:ByLists({})

  assert(result == ItemFilters.NOT_JUNK)
  assert(reason == "Lists > Profile Exclusions")
end

-- Test: an item on the profile inclusions list is junk, with the list as the reason.
do
  local ItemFilters, spies = setupContext()
  spies.ProfileInclusionsSpy:GetStub("Contains"):Returns(true)

  local result, reason = ItemFilters:ByLists({})

  assert(result == ItemFilters.JUNK)
  assert(reason == "Lists > Profile Inclusions")
end

-- Test: an item on the global exclusions list is not junk, with the list as the reason.
do
  local ItemFilters, spies = setupContext()
  spies.GlobalExclusionsSpy:GetStub("Contains"):Returns(true)

  local result, reason = ItemFilters:ByLists({})

  assert(result == ItemFilters.NOT_JUNK)
  assert(reason == "Lists > Global Exclusions")
end

-- Test: an item on the global inclusions list is junk, with the list as the reason.
do
  local ItemFilters, spies = setupContext()
  spies.GlobalInclusionsSpy:GetStub("Contains"):Returns(true)

  local result, reason = ItemFilters:ByLists({})

  assert(result == ItemFilters.JUNK)
  assert(reason == "Lists > Global Inclusions")
end

-- Test: an item that is on no list passes, with no reason.
do
  local ItemFilters = setupContext()

  local result, reason = ItemFilters:ByLists({})

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: a profile exclusion wins over a profile inclusion.
do
  local ItemFilters, spies = setupContext()
  spies.ProfileExclusionsSpy:GetStub("Contains"):Returns(true)
  spies.ProfileInclusionsSpy:GetStub("Contains"):Returns(true)

  local result = ItemFilters:ByLists({})

  assert(result == ItemFilters.NOT_JUNK)
end

-- Test: a profile inclusion wins over a global exclusion.
do
  local ItemFilters, spies = setupContext()
  spies.ProfileInclusionsSpy:GetStub("Contains"):Returns(true)
  spies.GlobalExclusionsSpy:GetStub("Contains"):Returns(true)

  local result = ItemFilters:ByLists({})

  assert(result == ItemFilters.JUNK)
end

-- Test: a global exclusion wins over a global inclusion.
do
  local ItemFilters, spies = setupContext()
  spies.GlobalExclusionsSpy:GetStub("Contains"):Returns(true)
  spies.GlobalInclusionsSpy:GetStub("Contains"):Returns(true)

  local result = ItemFilters:ByLists({})

  assert(result == ItemFilters.NOT_JUNK)
end

-- ============================================================================
-- Tests - ItemFilters:ExcludeEquipmentSets()
-- ============================================================================

-- Test: an item in an equipment set is not junk, with a reason naming the option.
do
  local ItemFilters = setupContext()

  local result, reason = ItemFilters:ExcludeEquipmentSets({ isEquipmentSet = true }, { enabled = true, scope = "BOTH" }, "SELL")

  assert(result == ItemFilters.NOT_JUNK)
  assert(reason == "Profile Options > Exclude Equipment Sets")
end

-- Test: passes when the option is disabled.
do
  local ItemFilters = setupContext()

  local result, reason = ItemFilters:ExcludeEquipmentSets({ isEquipmentSet = true }, { enabled = false, scope = "BOTH" }, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item is not in an equipment set.
do
  local ItemFilters = setupContext()

  local result, reason = ItemFilters:ExcludeEquipmentSets({ isEquipmentSet = false }, { enabled = true, scope = "BOTH" }, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the filter type is not in the option's scope.
do
  local ItemFilters = setupContext()
  local state = { enabled = true, scope = "SELL" }

  local result, reason = ItemFilters:ExcludeEquipmentSets({ isEquipmentSet = true }, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- ============================================================================
-- Tests - ItemFilters:ExcludeUnboundEquipment()
-- ============================================================================

-- Test: unbound equipment of a selected quality is not junk, with a reason naming the option.
do
  local ItemFilters = setupContext()
  local state = { enabled = true, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeUnboundEquipment({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.NOT_JUNK)
  assert(reason == "Profile Options > Exclude Unbound Equipment")
end

-- Test: passes when the option is disabled.
do
  local ItemFilters = setupContext()
  local state = { enabled = false, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeUnboundEquipment({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item is not equipment.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("IsItemEquipment"):Returns(false)
  local state = { enabled = true, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeUnboundEquipment({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item is bound.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("IsItemBound"):Returns(true)
  local state = { enabled = true, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeUnboundEquipment({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item's quality is not selected.
do
  local ItemFilters = setupContext()
  local qualities = getQualitiesState()
  qualities.epic = false
  local state = { enabled = true, scope = "BOTH", qualities = qualities }

  local result, reason = ItemFilters:ExcludeUnboundEquipment({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the filter type is not in the option's scope.
do
  local ItemFilters = setupContext()
  local state = { enabled = true, scope = "SELL", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeUnboundEquipment({ quality = Qualities.Epic }, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- ============================================================================
-- Tests - ItemFilters:ExcludeWarbandEquipment()
-- ============================================================================

-- Test: warband equipment of a selected quality is not junk, with a reason naming the option.
do
  local ItemFilters = setupContext()
  local state = { enabled = true, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeWarbandEquipment({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.NOT_JUNK)
  assert(reason == "Profile Options > Exclude Warband Equipment")
end

-- Test: passes when the option is disabled.
do
  local ItemFilters = setupContext()
  local state = { enabled = false, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeWarbandEquipment({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item is not warband equipment.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("IsItemWarbandEquipment"):Returns(false)
  local state = { enabled = true, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeWarbandEquipment({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item's quality is not selected.
do
  local ItemFilters = setupContext()
  local qualities = getQualitiesState()
  qualities.epic = false
  local state = { enabled = true, scope = "BOTH", qualities = qualities }

  local result, reason = ItemFilters:ExcludeWarbandEquipment({ quality = Qualities.Epic }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the filter type is not in the option's scope.
do
  local ItemFilters = setupContext()
  local state = { enabled = true, scope = "SELL", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeWarbandEquipment({ quality = Qualities.Epic }, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- ============================================================================
-- Tests - ItemFilters:ExcludeByEquipmentType()
-- ============================================================================

-- Test: equipment of a selected type and quality is not junk, with a reason naming the option and the type.
do
  local ItemFilters = setupContext()
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = { enabled = true, scope = "BOTH", qualities = getQualitiesState(), armor = { [item.subclassId] = true }, weapons = {} }

  local result, reason = ItemFilters:ExcludeByEquipmentType(item, state, "SELL")

  assert(result == ItemFilters.NOT_JUNK)
  assert(reason == "Profile Options > Exclude By Equipment Type (Plate)")
end

-- Test: passes when the option is disabled.
do
  local ItemFilters = setupContext()
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = { enabled = false, scope = "BOTH", qualities = getQualitiesState(), armor = { [item.subclassId] = true }, weapons = {} }

  local result, reason = ItemFilters:ExcludeByEquipmentType(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item is not equipment.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("IsItemEquipment"):Returns(false)
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = { enabled = true, scope = "BOTH", qualities = getQualitiesState(), armor = { [item.subclassId] = true }, weapons = {} }

  local result, reason = ItemFilters:ExcludeByEquipmentType(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item's type is not selected.
do
  local ItemFilters = setupContext()
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = { enabled = true, scope = "BOTH", qualities = getQualitiesState(), armor = {}, weapons = {} }

  local result, reason = ItemFilters:ExcludeByEquipmentType(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: a weapon is matched against the selected weapon types, not the armor types.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("GetItemSubclassName"):Returns("Sword")
  spies.ItemClassSpy:GetStub("IsArmor"):Returns(false)
  spies.ItemClassSpy:GetStub("IsWeapon"):Returns(true)
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local weaponSelected = {
    enabled = true,
    scope = "BOTH",
    qualities = getQualitiesState(),
    armor = {},
    weapons = { [item.subclassId] = true }
  }
  local armorSelected = {
    enabled = true,
    scope = "BOTH",
    qualities = getQualitiesState(),
    armor = { [item.subclassId] = true },
    weapons = {}
  }

  assert(ItemFilters:ExcludeByEquipmentType(item, weaponSelected, "SELL") == ItemFilters.NOT_JUNK)
  assert(ItemFilters:ExcludeByEquipmentType(item, armorSelected, "SELL") == ItemFilters.PASS)
end

-- Test: passes for a cloak, even when its armor type is selected.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("GetItemSubclassName"):Returns("Cloth")
  spies.InventoryTypeSpy:GetStub("IsCloak"):Returns(true)
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = {
    enabled = true,
    scope = "BOTH",
    qualities = getQualitiesState(),
    armor = { [item.subclassId] = true },
    weapons = {}
  }

  local result = ItemFilters:ExcludeByEquipmentType(item, state, "SELL")

  assert(result == ItemFilters.PASS)
end

-- Test: passes when the item's quality is not selected.
do
  local ItemFilters = setupContext()
  local qualities = getQualitiesState()
  qualities.epic = false
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = { enabled = true, scope = "BOTH", qualities = qualities, armor = { [item.subclassId] = true }, weapons = {} }

  local result, reason = ItemFilters:ExcludeByEquipmentType(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the filter type is not in the option's scope.
do
  local ItemFilters = setupContext()
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = { enabled = true, scope = "SELL", qualities = getQualitiesState(), armor = { [item.subclassId] = true }, weapons = {} }

  local result, reason = ItemFilters:ExcludeByEquipmentType(item, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- ============================================================================
-- Tests - ItemFilters:ExcludeQuestItems()
-- ============================================================================

-- Test: a quest item is not junk, with a reason naming the option.
do
  local ItemFilters = setupContext()

  local result, reason = ItemFilters:ExcludeQuestItems({}, { enabled = true, scope = "BOTH" }, "SELL")

  assert(result == ItemFilters.NOT_JUNK)
  assert(reason == "Profile Options > Exclude Quest Items")
end

-- Test: passes when the option is disabled.
do
  local ItemFilters = setupContext()

  local result, reason = ItemFilters:ExcludeQuestItems({}, { enabled = false, scope = "BOTH" }, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item is not a quest item.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("IsItemQuestItem"):Returns(false)

  local result, reason = ItemFilters:ExcludeQuestItems({}, { enabled = true, scope = "BOTH" }, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the filter type is not in the option's scope.
do
  local ItemFilters = setupContext()

  local result, reason = ItemFilters:ExcludeQuestItems({}, { enabled = true, scope = "SELL" }, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- ============================================================================
-- Tests - ItemFilters:IncludeByQuality()
-- ============================================================================

-- Test: an item of a selected quality is junk, with a reason naming the option.
do
  local ItemFilters = setupContext()
  local state = { enabled = true, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeByQuality({ quality = Qualities.Poor }, state, "SELL")

  assert(result == ItemFilters.JUNK)
  assert(reason == "Profile Options > Include By Quality")
end

-- Test: passes when the option is disabled.
do
  local ItemFilters = setupContext()
  local state = { enabled = false, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeByQuality({ quality = Qualities.Poor }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item's quality is not selected.
do
  local ItemFilters = setupContext()
  local qualities = getQualitiesState()
  qualities.poor = false
  local state = { enabled = true, scope = "BOTH", qualities = qualities }

  local result, reason = ItemFilters:IncludeByQuality({ quality = Qualities.Poor }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the filter type is not in the option's scope.
do
  local ItemFilters = setupContext()
  local state = { enabled = true, scope = "SELL", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeByQuality({ quality = Qualities.Poor }, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- ============================================================================
-- Tests - ItemFilters:IncludeBelowItemLevel()
-- ============================================================================

-- Test: equipment below the item level is junk, with a reason naming the option and the value.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("GetItemLevel"):Returns(40)
  local state = { enabled = true, value = 50, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeBelowItemLevel({ quality = Qualities.Poor }, state, "SELL")

  assert(result == ItemFilters.JUNK)
  assert(reason == "Profile Options > Include Below Item Level (50)")
end

-- Test: passes when the option is disabled.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("GetItemLevel"):Returns(40)
  local state = { enabled = false, value = 50, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeBelowItemLevel({ quality = Qualities.Poor }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item is not equipment.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("IsItemEquipment"):Returns(false)
  spies.ItemsSpy:GetStub("GetItemLevel"):Returns(40)
  local state = { enabled = true, value = 50, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeBelowItemLevel({ quality = Qualities.Poor }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item level is not below the value.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("GetItemLevel"):Returns(50)
  local state = { enabled = true, value = 50, scope = "BOTH", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeBelowItemLevel({ quality = Qualities.Poor }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item's quality is not selected.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("GetItemLevel"):Returns(40)
  local qualities = getQualitiesState()
  qualities.poor = false
  local state = { enabled = true, value = 50, scope = "BOTH", qualities = qualities }

  local result, reason = ItemFilters:IncludeBelowItemLevel({ quality = Qualities.Poor }, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the filter type is not in the option's scope.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("GetItemLevel"):Returns(40)
  local state = { enabled = true, value = 50, scope = "SELL", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeBelowItemLevel({ quality = Qualities.Poor }, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- ============================================================================
-- Tests - ItemFilters:IncludeByEquipmentType()
-- ============================================================================

-- Test: equipment of a selected type and quality is junk, with a reason naming the option and the type.
do
  local ItemFilters = setupContext()
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = { enabled = true, scope = "BOTH", qualities = getQualitiesState(), armor = { [item.subclassId] = true }, weapons = {} }

  local result, reason = ItemFilters:IncludeByEquipmentType(item, state, "SELL")

  assert(result == ItemFilters.JUNK)
  assert(reason == "Profile Options > Include By Equipment Type (Plate)")
end

-- Test: passes when the option is disabled.
do
  local ItemFilters = setupContext()
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = { enabled = false, scope = "BOTH", qualities = getQualitiesState(), armor = { [item.subclassId] = true }, weapons = {} }

  local result, reason = ItemFilters:IncludeByEquipmentType(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item is not equipment.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("IsItemEquipment"):Returns(false)
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = { enabled = true, scope = "BOTH", qualities = getQualitiesState(), armor = { [item.subclassId] = true }, weapons = {} }

  local result, reason = ItemFilters:IncludeByEquipmentType(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item's type is not selected.
do
  local ItemFilters = setupContext()
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = { enabled = true, scope = "BOTH", qualities = getQualitiesState(), armor = {}, weapons = {} }

  local result, reason = ItemFilters:IncludeByEquipmentType(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item's quality is not selected.
do
  local ItemFilters = setupContext()
  local qualities = getQualitiesState()
  qualities.epic = false
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = { enabled = true, scope = "BOTH", qualities = qualities, armor = { [item.subclassId] = true }, weapons = {} }

  local result, reason = ItemFilters:IncludeByEquipmentType(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the filter type is not in the option's scope.
do
  local ItemFilters = setupContext()
  local item = { quality = Qualities.Epic, subclassId = 1 }
  local state = { enabled = true, scope = "SELL", qualities = getQualitiesState(), armor = { [item.subclassId] = true }, weapons = {} }

  local result, reason = ItemFilters:IncludeByEquipmentType(item, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- ============================================================================
-- Tests - ItemFilters:IncludeArtifactRelics()
-- ============================================================================

-- Test: an artifact relic is junk, with a reason naming the option.
do
  local ItemFilters = setupContext()

  local result, reason = ItemFilters:IncludeArtifactRelics({}, { enabled = true, scope = "BOTH" }, "SELL")

  assert(result == ItemFilters.JUNK)
  assert(reason == "Profile Options > Include Artifact Relics")
end

-- Test: passes when the option is disabled.
do
  local ItemFilters = setupContext()

  local result, reason = ItemFilters:IncludeArtifactRelics({}, { enabled = false, scope = "BOTH" }, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item is not an artifact relic.
do
  local ItemFilters, spies = setupContext()
  spies.ItemsSpy:GetStub("IsItemArtifactRelic"):Returns(false)

  local result, reason = ItemFilters:IncludeArtifactRelics({}, { enabled = true, scope = "BOTH" }, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the filter type is not in the option's scope.
do
  local ItemFilters = setupContext()
  local state = { enabled = true, scope = "SELL" }

  local result, reason = ItemFilters:IncludeArtifactRelics({}, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- ============================================================================
-- Tests - ItemFilters:ExcludeAbovePrice()
-- ============================================================================

-- Test: an item priced above the value is not junk, with a reason naming the option and the value.
do
  local ItemFilters = setupContext()
  local item = { price = 600, quantity = 1, quality = Qualities.Epic }
  local state = { enabled = true, value = 500, scope = "DESTROY", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeAbovePrice(item, state, "DESTROY")

  assert(result == ItemFilters.NOT_JUNK)
  assert(reason == "Profile Options > Exclude Above Price (500c)")
end

-- Test: passes when the option is disabled.
do
  local ItemFilters = setupContext()
  local item = { price = 600, quantity = 1, quality = Qualities.Epic }
  local state = { enabled = false, value = 500, scope = "DESTROY", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeAbovePrice(item, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the filter type is not in the option's scope.
do
  local ItemFilters = setupContext()
  local item = { price = 600, quantity = 1, quality = Qualities.Epic }
  local state = { enabled = true, value = 500, scope = "DESTROY", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeAbovePrice(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the price is not above the value.
do
  local ItemFilters = setupContext()
  local item = { price = 500, quantity = 1, quality = Qualities.Epic }
  local state = { enabled = true, value = 500, scope = "DESTROY", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeAbovePrice(item, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: compares the price of the whole stack.
do
  local ItemFilters = setupContext()
  local item = { price = 100, quantity = 10, quality = Qualities.Epic }
  local state = { enabled = true, value = 500, scope = "DESTROY", qualities = getQualitiesState() }

  local result = ItemFilters:ExcludeAbovePrice(item, state, "DESTROY")

  assert(result == ItemFilters.NOT_JUNK)
end

-- Test: passes for an item flagged as having no value.
do
  local ItemFilters = setupContext()
  local item = { noValue = true, price = 100, quantity = 1, quality = Qualities.Epic }
  local state = { enabled = true, value = 0, scope = "DESTROY", qualities = getQualitiesState() }

  local result, reason = ItemFilters:ExcludeAbovePrice(item, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the item's quality is not selected.
do
  local ItemFilters = setupContext()
  local item = { price = 600, quantity = 1, quality = Qualities.Epic }
  local qualities = getQualitiesState()
  qualities.epic = false
  local state = { enabled = true, value = 500, scope = "DESTROY", qualities = qualities }

  local result, reason = ItemFilters:ExcludeAbovePrice(item, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- ============================================================================
-- Tests - ItemFilters:IncludeBelowPrice()
-- ============================================================================

-- Test: an item priced below the value is junk, with a reason naming the option and the value.
do
  local ItemFilters = setupContext()
  local item = { price = 400, quantity = 1, quality = Qualities.Poor }
  local state = { enabled = true, value = 500, scope = "SELL", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeBelowPrice(item, state, "SELL")

  assert(result == ItemFilters.JUNK)
  assert(reason == "Profile Options > Include Below Price (500c)")
end

-- Test: passes when the option is disabled.
do
  local ItemFilters = setupContext()
  local item = { price = 400, quantity = 1, quality = Qualities.Poor }
  local state = { enabled = false, value = 500, scope = "SELL", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeBelowPrice(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the filter type is not in the option's scope.
do
  local ItemFilters = setupContext()
  local item = { price = 400, quantity = 1, quality = Qualities.Poor }
  local state = { enabled = true, value = 500, scope = "SELL", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeBelowPrice(item, state, "DESTROY")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes when the price is not below the value.
do
  local ItemFilters = setupContext()
  local item = { price = 500, quantity = 1, quality = Qualities.Poor }
  local state = { enabled = true, value = 500, scope = "SELL", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeBelowPrice(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: compares the price of the whole stack.
do
  local ItemFilters = setupContext()
  local item = { price = 100, quantity = 10, quality = Qualities.Poor }
  local state = { enabled = true, value = 500, scope = "SELL", qualities = getQualitiesState() }

  local result, reason = ItemFilters:IncludeBelowPrice(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end

-- Test: passes for an item with no value.
do
  local ItemFilters = setupContext()
  local flagged = { noValue = true, price = 100, quantity = 1, quality = Qualities.Poor }
  local priceless = { noValue = false, price = 0, quantity = 1, quality = Qualities.Poor }
  local state = { enabled = true, value = 500, scope = "SELL", qualities = getQualitiesState() }

  assert(ItemFilters:IncludeBelowPrice(flagged, state, "SELL") == ItemFilters.PASS)
  assert(ItemFilters:IncludeBelowPrice(priceless, state, "SELL") == ItemFilters.PASS)
end

-- Test: passes when the item's quality is not selected.
do
  local ItemFilters = setupContext()
  local item = { price = 400, quantity = 1, quality = Qualities.Poor }
  local qualities = getQualitiesState()
  qualities.poor = false
  local state = { enabled = true, value = 500, scope = "SELL", qualities = qualities }

  local result, reason = ItemFilters:IncludeBelowPrice(item, state, "SELL")

  assert(result == ItemFilters.PASS)
  assert(reason == nil)
end
