local Addon = select(2, ...) ---@type Addon
local B = Addon:GetModule("Blizzard")

--- @class Items
local Items = Addon:GetModule("Items")

-- ============================================================================
-- Items
-- ============================================================================

--- Returns `true` if the given `bag` and `slot` does not contain an item.
--- @param bag integer
--- @param slot integer
--- @return boolean
function Items:IsBagSlotEmpty(bag, slot)
  return B.Container:GetItemId(bag, slot) == nil
end

--- Returns `true` if the given `item` is still in the same bag and slot.
--- @param item BagItem
--- @return boolean
function Items:IsItemStillInBags(item)
  return item.id == B.Container:GetItemId(item.bag, item.slot)
end

--- Returns the given `item`'s level using the item in its slot.
--- Falls back to the detailed level of its link, then falls back to the base level.
--- @param item BagItem
--- @return number
function Items:GetItemLevel(item)
  local itemLevel = B.Container:GetItemLevel(item.bag, item.slot)
  if itemLevel then return itemLevel end
  return B.Item:GetDetailedLevel(item.link) or item.baseItemLevel
end

--- Returns the localized name of the given `item`'s subclass.
--- @param item BagItem
--- @return string
function Items:GetItemSubclassName(item)
  return B.ItemSubclass:GetName(item.classId, item.subclassId)
end

--- Returns the price of the given `item`'s whole stack, or `0` if it has no sell price.
--- @param item BagItem
--- @return integer
function Items:GetStackPrice(item)
  return item.noValue and 0 or (item.price * item.quantity)
end

--- Item comparison function for sorting by stack price, quality, name, quantity, then bag and slot.
--- @param a BagItem
--- @param b BagItem
--- @return boolean
function Items.compareByStackPrice(a, b)
  local aPrice, bPrice = Items:GetStackPrice(a), Items:GetStackPrice(b)
  if aPrice ~= bPrice then return aPrice < bPrice end
  if a.quality ~= b.quality then return a.quality < b.quality end
  if a.name ~= b.name then return a.name < b.name end
  if a.quantity ~= b.quantity then return a.quantity < b.quantity end
  if a.bag ~= b.bag then return a.bag < b.bag end
  return a.slot < b.slot
end

--- Returns `true` if the given `item` is locked.
--- @param item BagItem
--- @return boolean
function Items:IsItemLocked(item)
  return B.Container:IsItemLocked(item.bag, item.slot)
end

--- Returns `true` if the given `item` is soulbound, account bound, or warband bound.
--- @param item BagItem
--- @return boolean
function Items:IsItemBound(item)
  return B.Container:IsItemBound(item.bag, item.slot)
end

--- Returns `true` if the given `item` can be treated as junk.
--- @param item BagItem
--- @return boolean
function Items:IsItemJunkable(item)
  return item.quality == Enum.ItemQuality.Poor or
      item.quality == (Enum.ItemQuality.Common or Enum.ItemQuality.Standard) or
      item.quality == (Enum.ItemQuality.Uncommon or Enum.ItemQuality.Good) or
      item.quality == Enum.ItemQuality.Rare or
      item.quality == Enum.ItemQuality.Epic or
      item.quality == Enum.ItemQuality.Heirloom
end

--- Returns `true` if the given `item` can be sold.
--- @param item BagItem
--- @return boolean
function Items:IsItemSellable(item)
  return not item.noValue and item.price > 0 and self:IsItemJunkable(item)
end

--- Returns `true` if the given `item` can be destroyed.
--- @param item BagItem
--- @return boolean
function Items:IsItemDestroyable(item)
  if B.ItemClass:IsBattlePet(item.classId) then
    return false
  end

  return self:IsItemJunkable(item)
end

--- Returns `true` if the given `item` can still be refunded. Asks the game until the item is refundable, then uses the
--- expiration time it remembered.
--- @param item BagItem
--- @return boolean
function Items:IsItemRefundable(item)
  local now = B.Utils:GetTime()
  if item.refundExpirationTime and item.refundExpirationTime > now then return true end

  local refundSeconds = B.Container:GetRefundSeconds(item.bag, item.slot)
  if refundSeconds and refundSeconds > 0 then
    item.refundExpirationTime = now + refundSeconds
    return true
  end

  return false
end

-- Items:IsItemEquipment()
do
  --- Returns `true` for a ring, neck, trinket, or holdable. The game files these under Generic armor.
  --- @param invType string
  --- @return boolean
  local function isJewelryOrHoldable(invType)
    return (
      B.InventoryType:IsFinger(invType) or
      B.InventoryType:IsNeck(invType) or
      B.InventoryType:IsTrinket(invType) or
      B.InventoryType:IsHoldable(invType)
    )
  end

  --- Returns `true` if the given `item` is equipment.
  --- @param item BagItem
  --- @return boolean
  function Items:IsItemEquipment(item)
    if not B.Item:IsEquippable(item.link) then return false end
    if B.Item:IsCosmetic(item.link) then return false end

    if B.ItemClass:IsArmor(item.classId) then
      if isJewelryOrHoldable(item.invType) then return true end
      return not (
        B.ItemSubclass:IsGeneric(item.classId, item.subclassId) or
        B.ItemSubclass:IsCosmeticArmor(item.classId, item.subclassId)
      )
    end

    if B.ItemClass:IsWeapon(item.classId) then
      return not (
        B.ItemSubclass:IsGeneric(item.classId, item.subclassId) or
        B.ItemSubclass:IsFishingPole(item.classId, item.subclassId)
      )
    end

    return false
  end
end

--- Returns `true` if the given `item` is equipment that can be placed in the warband bank.
--- @param item BagItem
--- @return boolean
function Items:IsItemWarbandEquipment(item)
  if not (B.Game.IS_RETAIL and self:IsItemEquipment(item)) then return false end
  return B.Container:IsItemWarbandEquipment(item.bag, item.slot)
end

--- Returns `true` if the game classifies the given `item` as a quest item.
--- @param item BagItem
--- @return boolean
function Items:IsItemQuestItem(item)
  return B.ItemClass:IsQuest(item.classId)
end

--- Returns `true` if the given `item` is an artifact relic.
--- @param item BagItem
--- @return boolean
function Items:IsItemArtifactRelic(item)
  return B.ItemSubclass:IsArtifactRelic(item.classId, item.subclassId)
end
