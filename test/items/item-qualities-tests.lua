--- @diagnostic disable: undefined-global, missing-fields

local Harness = require("test/harness")

-- ============================================================================
-- Setup
-- ============================================================================

--- The item quality values that the module compares against.
local Qualities = { Poor = 0, Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Heirloom = 7 }

--- A quality value that has no option and is not an heirloom.
local OTHER_QUALITY = 5

--- Returns `ItemQualities` and the default states, from a new context.
--- @return ItemQualities ItemQualities
--- @return DefaultStates DefaultStates
local function setupContext()
  local Context = Harness:NewContext()
  Context:SetModule("Blizzard", {
    Frames = { Merchant = { GetName = function() return "MerchantFrame" end } },
    Qualities = Qualities
  })

  Context:Load("src/store/default-states.lua")
  Context:Load("src/items/item-qualities.lua")

  return Context:GetModule("ItemQualities"), Context:GetModule("DefaultStates")
end

-- ============================================================================
-- Tests - ItemQualities:GetKey()
-- ============================================================================

-- Test: returns the state key of each quality that has an option.
do
  local ItemQualities = setupContext()

  assert(ItemQualities:GetKey(Qualities.Poor) == "poor")
  assert(ItemQualities:GetKey(Qualities.Common) == "common")
  assert(ItemQualities:GetKey(Qualities.Uncommon) == "uncommon")
  assert(ItemQualities:GetKey(Qualities.Rare) == "rare")
  assert(ItemQualities:GetKey(Qualities.Epic) == "epic")
end

-- Test: returns nothing for a quality that has no option, including heirlooms and no quality.
do
  local ItemQualities = setupContext()

  assert(ItemQualities:GetKey(Qualities.Heirloom) == nil)
  assert(ItemQualities:GetKey(OTHER_QUALITY) == nil)
  assert(ItemQualities:GetKey(nil) == nil)
end

-- Test: every key it returns is a quality in the default state.
do
  local ItemQualities, DefaultStates = setupContext()
  local defaultQualities = DefaultStates.Profile.settings.includeByQuality.qualities

  for _, quality in ipairs({ Qualities.Poor, Qualities.Common, Qualities.Uncommon, Qualities.Rare, Qualities.Epic }) do
    assert(defaultQualities[ItemQualities:GetKey(quality)] ~= nil)
  end
end

-- ============================================================================
-- Tests - ItemQualities:IsSelected()
-- ============================================================================

-- Test: returns true for a quality that is selected.
do
  local ItemQualities = setupContext()
  local selected = { poor = false, common = false, uncommon = false, rare = true, epic = false }

  assert(ItemQualities:IsSelected(Qualities.Rare, selected) == true)
end

-- Test: returns false for a quality that is not selected.
do
  local ItemQualities = setupContext()
  local selected = { poor = true, common = true, uncommon = true, rare = true, epic = false }

  assert(ItemQualities:IsSelected(Qualities.Epic, selected) == false)
end

-- Test: returns false for a quality that has no option, even when every option is selected.
do
  local ItemQualities = setupContext()
  local selected = { poor = true, common = true, uncommon = true, rare = true, epic = true }

  assert(ItemQualities:IsSelected(Qualities.Heirloom, selected) == false)
  assert(ItemQualities:IsSelected(OTHER_QUALITY, selected) == false)
  assert(ItemQualities:IsSelected(nil, selected) == false)
end

-- ============================================================================
-- Tests - ItemQualities:IsJunkable()
-- ============================================================================

-- Test: returns true for each quality that has an option.
do
  local ItemQualities = setupContext()

  for _, quality in ipairs({ Qualities.Poor, Qualities.Common, Qualities.Uncommon, Qualities.Rare, Qualities.Epic }) do
    assert(ItemQualities:IsJunkable(quality) == true)
  end
end

-- Test: returns true for heirlooms.
do
  local ItemQualities = setupContext()
  assert(ItemQualities:IsJunkable(Qualities.Heirloom) == true)
end

-- Test: returns false for any other quality and for no quality.
do
  local ItemQualities = setupContext()

  assert(ItemQualities:IsJunkable(OTHER_QUALITY) == false)
  assert(ItemQualities:IsJunkable(nil) == false)
end

print("All assertions passed.")
