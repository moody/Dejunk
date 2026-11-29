local Addon = select(2, ...) ---@type Addon
local B = Addon:GetModule("Blizzard")
local BagItemsCache = Addon:GetModule("BagItemsCache")

--- @class EquipmentSetsCache
local EquipmentSetsCache = Addon:GetModule("EquipmentSetsCache")

local cache = {}

-- ============================================================================
-- Local Functions
-- ============================================================================

--- Caches the slot of an equipment set item.
--- @param bag integer
--- @param slot integer
local function cacheSlot(bag, slot)
  cache[BagItemsCache:GetSlotKey(bag, slot)] = true
end

-- ============================================================================
-- Functions
-- ============================================================================

--- Refreshes the cache.
function EquipmentSetsCache:Refresh()
  if Addon.IS_VANILLA or Addon.IS_TBC then return end

  for k in pairs(cache) do cache[k] = nil end

  B.EquipmentSet:ForEachBagSlot(cacheSlot)
end

--- Returns `true` if the given `bag` and `slot` contains an equipment set item,
--- based on the current state of the cache.
--- @param bag number
--- @param slot number
function EquipmentSetsCache:IsBagSlotCached(bag, slot)
  return cache[BagItemsCache:GetSlotKey(bag, slot)] == true
end
