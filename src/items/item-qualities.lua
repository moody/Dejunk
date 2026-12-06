local Addon = select(2, ...) ---@type Addon
local B = Addon:GetModule("Blizzard")

--- @class ItemQualities
local ItemQualities = Addon:GetModule("ItemQualities")

--- The state key of each item quality that has an option, by quality value.
--- @type table<integer, ItemQualityKey>
local KEYS = {
  [B.Qualities.Poor] = "poor",
  [B.Qualities.Common] = "common",
  [B.Qualities.Uncommon] = "uncommon",
  [B.Qualities.Rare] = "rare",
  [B.Qualities.Epic] = "epic"
}

-- ============================================================================
-- ItemQualities
-- ============================================================================

--- Returns the state key of the quality, or `nil` if it has no option.
--- @param quality integer?
--- @return ItemQualityKey?
function ItemQualities:GetKey(quality)
  return KEYS[quality]
end

--- Returns `true` if the quality is selected in `selected`.
--- @param quality integer?
--- @param selected ItemQualitiesState
--- @return boolean
function ItemQualities:IsSelected(quality, selected)
  local key = KEYS[quality]
  return key ~= nil and selected[key] == true
end

--- Returns `true` if an item of the quality can be treated as junk. Heirlooms can, though they have no option.
--- @param quality integer?
--- @return boolean
function ItemQualities:IsJunkable(quality)
  return KEYS[quality] ~= nil or quality == B.Qualities.Heirloom
end
