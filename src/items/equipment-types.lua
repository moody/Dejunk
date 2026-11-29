local Addon = select(2, ...) ---@type Addon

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
  if item.invType == "INVTYPE_CLOAK" then return false end
  if item.classId == Enum.ItemClass.Armor then return armor[item.subclassId] == true end
  if item.classId == Enum.ItemClass.Weapon then return weapons[item.subclassId] == true end
  return false
end
