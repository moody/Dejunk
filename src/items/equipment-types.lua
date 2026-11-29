local Addon = select(2, ...) ---@type Addon
local B = Addon:GetModule("Blizzard")

--- @class EquipmentTypes
local EquipmentTypes = Addon:GetModule("EquipmentTypes")

-- ============================================================================
-- EquipmentTypes
-- ============================================================================

--- Returns `true` if the given `item`'s armor or weapon type is selected.
--- Cloaks never match, since they are Cloth armor every class can wear.
--- @param item BagItem
--- @param armor table<integer, boolean> Selected armor subclasses.
--- @param weapons table<integer, boolean> Selected weapon subclasses.
--- @return boolean
function EquipmentTypes:IsItemTypeSelected(item, armor, weapons)
  if B.InventoryType:IsCloak(item.invType) then return false end
  if B.ItemClass:IsArmor(item.classId) then return armor[item.subclassId] == true end
  if B.ItemClass:IsWeapon(item.classId) then return weapons[item.subclassId] == true end
  return false
end
