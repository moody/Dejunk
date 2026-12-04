local ADDON_NAME = ... ---@type string
local Addon = select(2, ...) ---@type Addon

--- @class Blizzard
local B = Addon:GetModule("Blizzard")

--- An empty table for loops over a missing result.
local EMPTY = {}

-- =============================================================================
-- Local Functions
-- =============================================================================

--- Throws an error saying that the game value at `path` does not exist on this client. It is the last alternative of a
--- lookup, as in `GetTime or throw("GetTime")`.
--- @param path string
--- @return any
local function throw(path)
  error(("The game value `%s` does not exist on this client."):format(path), 2)
end

-- =============================================================================
-- Globals
-- =============================================================================

-- Bindings.
local ClearOverrideBindings = ClearOverrideBindings or throw("ClearOverrideBindings")
local CreateKeyChordStringUsingMetaKeyState = CreateKeyChordStringUsingMetaKeyState or throw("CreateKeyChordStringUsingMetaKeyState")
local GetBindingAction = GetBindingAction or throw("GetBindingAction")
local GetBindingName = GetBindingName or throw("GetBindingName")
local GetBindingText = GetBindingText or throw("GetBindingText")
local GetConvertedKeyOrButton = GetConvertedKeyOrButton or throw("GetConvertedKeyOrButton")
local IsKeyPressIgnoredForBinding = IsKeyPressIgnoredForBinding or throw("IsKeyPressIgnoredForBinding")
local SetOverrideBindingClick = SetOverrideBindingClick or throw("SetOverrideBindingClick")

-- Color.
local CreateColorFromHexString = CreateColorFromHexString or throw("CreateColorFromHexString")
local GetItemQualityColor = C_Item.GetItemQualityColor or GetItemQualityColor or throw("GetItemQualityColor")
local WrapTextInColorCode = WrapTextInColorCode or throw("WrapTextInColorCode")

-- Container.
local BACKPACK_CONTAINER = BACKPACK_CONTAINER or throw("BACKPACK_CONTAINER")
local C_Container = C_Container or throw("C_Container")
local BagItemSearchBox = BagItemSearchBox
local ContainerFrameUtil_GetItemButtonAndContainer = ContainerFrameUtil_GetItemButtonAndContainer
local EventRegistry = EventRegistry or throw("EventRegistry")
local GetContainerItemID = C_Container.GetContainerItemID or throw("C_Container.GetContainerItemID")
local GetContainerItemInfo = C_Container.GetContainerItemInfo or throw("C_Container.GetContainerItemInfo")
local GetContainerNumFreeSlots = C_Container.GetContainerNumFreeSlots or throw("C_Container.GetContainerNumFreeSlots")
local GetContainerNumSlots = C_Container.GetContainerNumSlots or throw("C_Container.GetContainerNumSlots")
local GetContainerItemPurchaseInfo = C_Container.GetContainerItemPurchaseInfo or throw("C_Container.GetContainerItemPurchaseInfo")
local PickupContainerItem = C_Container.PickupContainerItem or throw("C_Container.PickupContainerItem")
local UseContainerItem = C_Container.UseContainerItem or throw("C_Container.UseContainerItem")
local IsItemAllowedInBankType = C_Bank and C_Bank.IsItemAllowedInBankType
local ItemLocation = ItemLocation or throw("ItemLocation")
local NUM_BAG_SLOTS = NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or throw("NUM_BAG_SLOTS")
local REAGENT_BAG = Enum.BagIndex and Enum.BagIndex.ReagentBag

-- Cursor.
local ClearCursor = ClearCursor or throw("ClearCursor")
local DeleteCursorItem = DeleteCursorItem or throw("DeleteCursorItem")
local GetCursorInfo = GetCursorInfo or throw("GetCursorInfo")

-- EquipmentSet. Missing on Classic Era and TBC.
local C_EquipmentSet = C_EquipmentSet
local GetEquipmentSetIDs = C_EquipmentSet and C_EquipmentSet.GetEquipmentSetIDs
local GetEquipmentSetItemLocations = C_EquipmentSet and C_EquipmentSet.GetItemLocations
local ITEM_INVENTORY_BAG_BIT_OFFSET = ITEM_INVENTORY_BAG_BIT_OFFSET
local ITEM_INVENTORY_LOCATION_BAGS = ITEM_INVENTORY_LOCATION_BAGS
local ITEM_INVENTORY_LOCATION_PLAYER = ITEM_INVENTORY_LOCATION_PLAYER

-- Game.
local GetAddOnMetadata = C_AddOns and C_AddOns.GetAddOnMetadata or throw("C_AddOns.GetAddOnMetadata")
local WOW_PROJECT_ID = WOW_PROJECT_ID or throw("WOW_PROJECT_ID")

-- Item.
local C_Item = C_Item or throw("C_Item")
local GetCurrentItemLevel = C_Item.GetCurrentItemLevel
local GetDetailedItemLevelInfo = C_Item.GetDetailedItemLevelInfo or GetDetailedItemLevelInfo or throw("GetDetailedItemLevelInfo")
local GetItemInfo = C_Item.GetItemInfo or GetItemInfo or throw("GetItemInfo")
local GetItemInfoInstant = C_Item.GetItemInfoInstant or GetItemInfoInstant or throw("GetItemInfoInstant")
local IsBound = C_Item.IsBound
local IsBoundToAccountUntilEquip = C_Item.IsBoundToAccountUntilEquip
local IsCosmeticItem = C_Item.IsCosmeticItem or IsCosmeticItem
local IsEquippableItem = C_Item.IsEquippableItem or IsEquippableItem or throw("IsEquippableItem")
local IsItemLocked = C_Item.IsLocked

-- ItemSubclass.
local GetItemSubClassInfo = C_Item.GetItemSubClassInfo or GetItemSubClassInfo or throw("GetItemSubClassInfo")

-- Keys.
local IsAltKeyDown = IsAltKeyDown or throw("IsAltKeyDown")
local IsControlKeyDown = IsControlKeyDown or throw("IsControlKeyDown")
local IsShiftKeyDown = IsShiftKeyDown or throw("IsShiftKeyDown")

-- Merchant.
local GetRepairAllCost = GetRepairAllCost or throw("GetRepairAllCost")
local ITEM_REPAIR_SOUND = SOUNDKIT and SOUNDKIT.ITEM_REPAIR or throw("SOUNDKIT.ITEM_REPAIR")
local PlaySound = PlaySound or throw("PlaySound")
local RepairAllItems = RepairAllItems or throw("RepairAllItems")

-- Money.
local GetMoney = GetMoney or throw("GetMoney")
local GetMoneyString = GetMoneyString or throw("GetMoneyString")

-- Popup. Older clients have no `StaticPopup_ForEachShownDialog`.
local STATICPOPUP_NUMDIALOGS = STATICPOPUP_NUMDIALOGS
local StaticPopup_ForEachShownDialog = StaticPopup_ForEachShownDialog
local StaticPopup_Show = StaticPopup_Show or throw("StaticPopup_Show")
local StaticPopupDialogs = StaticPopupDialogs or throw("StaticPopupDialogs")

-- ScrollingEdit.
local ScrollingEdit_OnCursorChanged = ScrollingEdit_OnCursorChanged or throw("ScrollingEdit_OnCursorChanged")
local ScrollingEdit_OnTextChanged = ScrollingEdit_OnTextChanged or throw("ScrollingEdit_OnTextChanged")
local ScrollingEdit_OnUpdate = ScrollingEdit_OnUpdate or throw("ScrollingEdit_OnUpdate")

-- Tooltip.
local GetItemInfoFromHyperlink = GetItemInfoFromHyperlink or throw("GetItemInfoFromHyperlink")
local hooksecurefunc = hooksecurefunc or throw("hooksecurefunc")

-- Utils.
local CreateFrame = CreateFrame or throw("CreateFrame")
local GetNetStats = GetNetStats or throw("GetNetStats")
local GetNormalizedRealmName = GetNormalizedRealmName or throw("GetNormalizedRealmName")
local GetTime = GetTime or throw("GetTime")
local GetUnitName = GetUnitName or throw("GetUnitName")
local InCombatLockdown = InCombatLockdown or throw("InCombatLockdown")
local Settings = Settings or throw("Settings")
local SlashCmdList = SlashCmdList or throw("SlashCmdList")
local UISpecialFrames = UISpecialFrames or throw("UISpecialFrames")
local UnitName = UnitName or throw("UnitName")
local time = time or throw("time")
local fastrandom = fastrandom or throw("fastrandom")

-- =============================================================================
-- Blizzard - Strings
-- =============================================================================

--- The game's own localized strings.
B.Strings = {
  --- Name of the Alt key.
  --- @type string
  ALT_KEY_TEXT = ALT_KEY_TEXT or throw("ALT_KEY_TEXT"),

  --- Name of the Ctrl key.
  --- @type string
  CTRL_KEY_TEXT = CTRL_KEY_TEXT or throw("CTRL_KEY_TEXT"),

  --- Name of the Shift key.
  --- @type string
  SHIFT_KEY_TEXT = SHIFT_KEY_TEXT or throw("SHIFT_KEY_TEXT"),

  --- Name of the Poor item quality.
  --- @type string
  POOR_TEXT = ITEM_QUALITY0_DESC or throw("ITEM_QUALITY0_DESC"),

  --- Name of the Common item quality.
  --- @type string
  COMMON_TEXT = ITEM_QUALITY1_DESC or throw("ITEM_QUALITY1_DESC"),

  --- Name of the Uncommon item quality.
  --- @type string
  UNCOMMON_TEXT = ITEM_QUALITY2_DESC or throw("ITEM_QUALITY2_DESC"),

  --- Name of the Rare item quality.
  --- @type string
  RARE_TEXT = ITEM_QUALITY3_DESC or throw("ITEM_QUALITY3_DESC"),

  --- Name of the Epic item quality.
  --- @type string
  EPIC_TEXT = ITEM_QUALITY4_DESC or throw("ITEM_QUALITY4_DESC"),

  --- Text for an item that has no sell price.
  --- @type string
  NO_SELL_PRICE_TEXT = ITEM_UNSELLABLE or throw("ITEM_UNSELLABLE"),

  --- Label of the Accept button.
  --- @type string
  ACCEPT_TEXT = ACCEPT or throw("ACCEPT"),

  --- Label of the Cancel button.
  --- @type string
  CANCEL_TEXT = CANCEL or throw("CANCEL"),

  --- Label of the Yes button.
  --- @type string
  YES_TEXT = YES or throw("YES"),

  --- Label of the No button.
  --- @type string
  NO_TEXT = NO or throw("NO"),

  --- Prompt shown while a binding waits for a key. Takes the label of the binding and the name of the Escape key.
  --- @type string
  ASSIGN_KEY_PROMPT_TEXT = SETTINGS_BIND_KEY_TO_COMMAND_OR_CANCEL or throw("SETTINGS_BIND_KEY_TO_COMMAND_OR_CANCEL"),

  --- Title of the tooltip of a bound key. Takes the label of the binding and the text of the key.
  --- @type string
  KEY_BINDING_NAME_AND_KEY_TEXT = KEY_BINDING_NAME_AND_KEY or throw("KEY_BINDING_NAME_AND_KEY"),

  --- Hint shown in the tooltip of a bound key.
  --- @type string
  KEY_BINDING_TOOLTIP_TEXT = KEY_BINDING_TOOLTIP or throw("KEY_BINDING_TOOLTIP"),

  --- Message shown after a key is bound.
  --- @type string
  KEY_BOUND_TEXT = KEY_BOUND or throw("KEY_BOUND"),

  --- Message shown when a key is taken from another binding. Takes the label of that binding.
  --- @type string
  KEY_UNBOUND_ERROR_TEXT = KEY_UNBOUND_ERROR or throw("KEY_UNBOUND_ERROR"),

  --- Error message shown when a vendor does not buy an item.
  --- @type string
  VENDOR_DOESNT_BUY_ERROR_TEXT = ERR_VENDOR_DOESNT_BUY or throw("ERR_VENDOR_DOESNT_BUY"),

  --- Error message shown when the bags have no room for an item.
  --- @type string
  INVENTORY_FULL_ERROR_TEXT = ERR_INV_FULL or throw("ERR_INV_FULL"),

  --- Format of a number of hours, abbreviated. Takes the number.
  --- @type string
  HOURS_ABBREVIATED_TEXT = HOUR_ONELETTER_ABBR or throw("HOUR_ONELETTER_ABBR"),

  --- Format of a number of minutes, abbreviated. Takes the number.
  --- @type string
  MINUTES_ABBREVIATED_TEXT = MINUTE_ONELETTER_ABBR or throw("MINUTE_ONELETTER_ABBR"),

  --- Format of a number of seconds, abbreviated. Takes the number.
  --- @type string
  SECONDS_ABBREVIATED_TEXT = SECOND_ONELETTER_ABBR or throw("SECOND_ONELETTER_ABBR"),
}

-- =============================================================================
-- Blizzard - Font Objects
-- =============================================================================

--- The game's own font objects.
B.FontObjects = {
  --- Small text, 10 pixels high on a Latin client.
  --- @type Font
  Small = GameFontNormalSmall or throw("GameFontNormalSmall"),

  --- Default text, 12 pixels high on a Latin client.
  --- @type Font
  Normal = GameFontNormal or throw("GameFontNormal"),

  --- Medium text, 14 pixels high on a Latin client.
  --- @type Font
  Medium = GameFontNormalMed2 or throw("GameFontNormalMed2"),

  --- Large text, 16 pixels high on a Latin client.
  --- @type Font
  Large = GameFontNormalLarge or throw("GameFontNormalLarge"),

  --- Outlined numbers, as in the stack count of a bag item.
  --- @type Font
  Number = NumberFontNormal or throw("NumberFontNormal"),
}

-- =============================================================================
-- Blizzard - Qualities
-- =============================================================================

--- The game's own item quality values.
B.Qualities = {
  --- @type integer
  Poor = Enum.ItemQuality.Poor or throw("Enum.ItemQuality.Poor"),

  --- Named `Standard` on some clients.
  --- @type integer
  Common = Enum.ItemQuality.Common or Enum.ItemQuality.Standard or throw("Enum.ItemQuality.Common"),

  --- Named `Good` on some clients.
  --- @type integer
  Uncommon = Enum.ItemQuality.Uncommon or Enum.ItemQuality.Good or throw("Enum.ItemQuality.Uncommon"),

  --- @type integer
  Rare = Enum.ItemQuality.Rare or throw("Enum.ItemQuality.Rare"),

  --- @type integer
  Epic = Enum.ItemQuality.Epic or throw("Enum.ItemQuality.Epic"),

  --- @type integer
  Heirloom = Enum.ItemQuality.Heirloom or throw("Enum.ItemQuality.Heirloom")
}

-- =============================================================================
-- Blizzard - Frames
-- =============================================================================

--- The game's own frames.
B.Frames = {
  --- The game tooltip.
  GameTooltip = GameTooltip or throw("GameTooltip"),

  --- The merchant frame.
  Merchant = MerchantFrame or throw("MerchantFrame"),

  --- The frame that every other frame is a descendant of.
  UIParent = UIParent or throw("UIParent"),
}

-- =============================================================================
-- Blizzard - Game
-- =============================================================================

--- The game's own version flags, and the addon's version.
B.Game = {
  IS_RETAIL = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE,
  IS_VANILLA = WOW_PROJECT_ID == WOW_PROJECT_CLASSIC,
  IS_TBC = WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC,
  IS_WRATH = WOW_PROJECT_ID == WOW_PROJECT_WRATH_CLASSIC,
  IS_CATA = WOW_PROJECT_ID == WOW_PROJECT_CATACLYSM_CLASSIC,
  IS_MISTS = WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC,
  IS_FOREVER = WOW_PROJECT_ID == WOW_PROJECT_CAMELOT,

  --- The `Version` field of the addon's TOC file.
  --- @type string
  ADDON_VERSION = GetAddOnMetadata(ADDON_NAME, "Version")
}

-- =============================================================================
-- Blizzard - Bindings
-- =============================================================================

--- Functions for override bindings, which the game does not save, and the keys they use.
B.Bindings = {}

--- Clears every override binding set for `owner`. Cannot be called in combat.
--- @param owner Frame
function B.Bindings:ClearOverrides(owner)
  ClearOverrideBindings(owner)
end

--- Makes `key` click the button named `buttonName`, taking priority over other
--- override bindings. Cannot be called in combat.
--- @param owner Frame
--- @param key string
--- @param buttonName string
function B.Bindings:SetClickOverride(owner, key, buttonName)
  SetOverrideBindingClick(owner, true, key, buttonName)
end

--- Returns the key for a key name or mouse button name with the held modifiers,
--- such as `CTRL-BUTTON4`, or `nil` for a modifier key.
--- @param input string
--- @return string? key
function B.Bindings:GetKeyFromInput(input)
  local key = GetConvertedKeyOrButton(input)
  if IsKeyPressIgnoredForBinding(key) then return nil end
  return CreateKeyChordStringUsingMetaKeyState(key)
end

--- Returns the name of the game's own binding that uses `key`, or `nil` if none
--- does. Override bindings are not included.
--- @param key string
--- @return string? name
function B.Bindings:GetGameBindingName(key)
  local action = GetBindingAction(key)
  if action ~= "" then return GetBindingName(action) end
end

--- Returns the text the game shows for a key.
--- @param key string
--- @return string text
function B.Bindings:GetKeyText(key)
  return GetBindingText(key)
end

-- =============================================================================
-- Blizzard - Color
-- =============================================================================

--- Game functions for colors.
B.Color = {}

--- Calls `callback(quality, hex)` for every item quality that has a color. `hex` is the AARRGGBB color string.
--- @param callback fun(quality: integer, hex: string)
function B.Color:ForEachQualityColor(callback)
  for _, quality in pairs(Enum.ItemQuality) do
    local _, _, _, hex = GetItemQualityColor(quality)
    if hex then callback(quality, hex) end
  end
end

--- Returns the color for an AARRGGBB hex string.
--- @param hex string
--- @return colorRGBA
function B.Color:FromHex(hex)
  return CreateColorFromHexString(hex)
end

--- Returns the text wrapped in the color codes for an AARRGGBB hex string.
--- @param text string
--- @param hex string
--- @return string
function B.Color:Wrap(text, hex)
  return WrapTextInColorCode(text, hex)
end

-- =============================================================================
-- Blizzard - Container
-- =============================================================================

--- Game functions for the bags.
B.Container = {}

--- Returns an iterator over every slot in the bags, in order. Each step gives the `bag`, the `slot`, and the ID of the
--- item in it, which is `nil` for an empty slot. Usage:
--- ```
--- for bag, slot, itemId in B.Container:IterateSlots() do
---   -- Do stuff.
--- end
--- ```
--- @return function
function B.Container:IterateSlots()
  local bag, slot = BACKPACK_CONTAINER, 0
  local numSlots = GetContainerNumSlots(bag)

  return function()
    slot = slot + 1

    if slot > numSlots then
      slot = 1

      -- Move to next bag
      repeat
        bag = bag + 1
        if bag > NUM_BAG_SLOTS then return nil end
        numSlots = GetContainerNumSlots(bag)
      until numSlots > 0
    end

    return bag, slot, GetContainerItemID(bag, slot)
  end
end

--- Returns `true` if the bag holds any kind of item. The reagent bag and specialty bags, such as a quiver, do not.
--- @param bag integer
--- @return boolean
function B.Container:IsGeneralBag(bag)
  if bag == REAGENT_BAG then return false end
  local _, bagType = GetContainerNumFreeSlots(bag)
  return bagType == 0
end

--- Returns `true` if a general bag has a free slot.
--- @return boolean
function B.Container:HasFreeGeneralSlots()
  for bag = BACKPACK_CONTAINER, NUM_BAG_SLOTS do
    if GetContainerNumFreeSlots(bag) > 0 and self:IsGeneralBag(bag) then
      return true
    end
  end

  return false
end

--- Returns the number of free slots in the general bags.
--- @return integer
function B.Container:GetNumFreeGeneralSlots()
  local numFreeSlots = 0

  for bag = BACKPACK_CONTAINER, NUM_BAG_SLOTS do
    if self:IsGeneralBag(bag) then
      numFreeSlots = numFreeSlots + GetContainerNumFreeSlots(bag)
    end
  end

  return numFreeSlots
end

--- Returns the ID of the item in the slot, or `nil` if the slot is empty.
--- @param bag integer
--- @param slot integer
--- @return integer? itemId
function B.Container:GetItemId(bag, slot)
  return GetContainerItemID(bag, slot)
end

--- Returns the text in the game's bag search box, or an empty string if there is none.
--- @return string
function B.Container:GetSearchText()
  return BagItemSearchBox and BagItemSearchBox:GetText() or ""
end

--- Returns the game's bag frame button for the slot, or `nil` if it is not shown.
--- @param bag integer
--- @param slot integer
--- @return Frame?
function B.Container:GetBagSlotFrame(bag, slot)
  if ContainerFrameUtil_GetItemButtonAndContainer then
    return (ContainerFrameUtil_GetItemButtonAndContainer(bag, slot))
  end

  local containerBag = bag + 1
  local containerSlot = GetContainerNumSlots(bag) - slot + 1
  return _G[("ContainerFrame%sItem%s"):format(containerBag, containerSlot)]
end

--- Calls `callback` when the player opens a bag or all bags.
--- @param callback function
function B.Container:RegisterOpenCallback(callback)
  EventRegistry:RegisterCallback("ContainerFrame.OpenBag", callback)
  EventRegistry:RegisterCallback("ContainerFrame.OpenAllBags", callback)
end

-- B.Container:GetItemInfo()
do
  --- @class BagItemInfoBuffer : ContainerItemInfo
  local t = {}

  --- Returns the item in the slot as a table with the fields `bag`, `slot`, `texture`, `quantity`, `quality`,
  --- `lootable`, `link`, `noValue`, and `id`, or `nil` if the slot is empty.
  --- @param bag integer
  --- @param slot integer
  --- @return BagItemInfo? item
  function B.Container:GetItemInfo(bag, slot)
    --- @class BagItemInfo : table
    local item = GetContainerItemInfo(bag, slot)
    if type(item) ~= "table" then return nil end

    for k in pairs(t) do t[k] = nil end
    for k in pairs(item) do
      t[k] = item[k]
      item[k] = nil
    end

    item.bag = bag
    item.slot = slot
    item.texture = t.iconFileID
    item.quantity = t.stackCount
    item.quality = t.quality
    item.lootable = t.hasLoot
    item.link = t.hyperlink
    item.noValue = t.hasNoValue
    item.id = t.itemID

    return item
  end
end

--- Returns the seconds left to refund the item in the slot, or `nil` if it has no refund window.
--- @param bag integer
--- @param slot integer
--- @return number? seconds
function B.Container:GetRefundSeconds(bag, slot)
  local purchaseInfo = GetContainerItemPurchaseInfo(bag, slot, false)
  return purchaseInfo and purchaseInfo.refundSeconds
end

-- B.Container:GetItemLevel(), IsItemLocked(), IsItemBound(), and IsItemWarbandEquipment()
do
  -- Reused by the functions below.
  local location = ItemLocation:CreateEmpty()

  --- Returns the item level of the item in the slot, or `nil` if the game cannot tell.
  --- @param bag integer
  --- @param slot integer
  --- @return number? itemLevel
  function B.Container:GetItemLevel(bag, slot)
    location:SetBagAndSlot(bag, slot)
    local success, itemLevel = pcall(GetCurrentItemLevel, location)
    if success and itemLevel then return itemLevel end
  end

  --- Returns `true` if the item in the slot is locked. Also returns `true` if the game cannot tell.
  --- @param bag integer
  --- @param slot integer
  --- @return boolean isLocked
  function B.Container:IsItemLocked(bag, slot)
    location:SetBagAndSlot(bag, slot)
    local success, isLocked = pcall(IsItemLocked, location)
    if success then return isLocked end
    return true
  end

  --- Returns `true` if the item in the slot is soulbound, account bound, or warband bound.
  --- @param bag integer
  --- @param slot integer
  --- @return boolean
  function B.Container:IsItemBound(bag, slot)
    location:SetBagAndSlot(bag, slot)

    local success, isBound = pcall(IsBound, location)
    if success and isBound then return true end

    success, isBound = pcall(IsBoundToAccountUntilEquip, location)
    if success and isBound then return true end

    return false
  end

  --- Returns `true` if the item in the slot can be placed in the warband bank. Always `false` on clients without one.
  --- @param bag integer
  --- @param slot integer
  --- @return boolean
  function B.Container:IsItemWarbandEquipment(bag, slot)
    if not IsItemAllowedInBankType then return false end
    location:SetBagAndSlot(bag, slot)
    local success, isWarband = pcall(IsItemAllowedInBankType, Enum.BankType.Account, location)
    return (success and isWarband) or false
  end
end

--- Picks up the item in the slot onto the cursor.
--- @param bag integer
--- @param slot integer
function B.Container:PickupItem(bag, slot)
  PickupContainerItem(bag, slot)
end

--- Uses the item in the slot, as a right-click does.
--- @param bag integer
--- @param slot integer
function B.Container:UseItem(bag, slot)
  UseContainerItem(bag, slot)
end

-- =============================================================================
-- Blizzard - Cursor
-- =============================================================================

--- Functions for the item held on the cursor.
B.Cursor = {}

--- Returns the ID of the item held on the cursor, or `nil` if it holds no item.
--- @return number? itemId
function B.Cursor:GetItemId()
  local infoType, itemId = GetCursorInfo()
  if infoType == "item" then return itemId end
end

--- Empties the cursor.
function B.Cursor:Clear()
  ClearCursor()
end

--- Destroys the item held on the cursor.
function B.Cursor:DeleteItem()
  DeleteCursorItem()
end

-- =============================================================================
-- Blizzard - EquipmentSet
-- =============================================================================

--- Game functions for equipment sets.
B.EquipmentSet = {}

--- Calls `callback(bag, slot)` for every bag slot that holds an equipment set item. Does nothing on clients without
--- equipment sets.
--- @param callback fun(bag: integer, slot: integer)
function B.EquipmentSet:ForEachBagSlot(callback)
  if not (GetEquipmentSetIDs and GetEquipmentSetItemLocations) then return end

  for _, equipmentSetId in pairs(GetEquipmentSetIDs() or EMPTY) do
    for _, itemLocation in pairs(GetEquipmentSetItemLocations(equipmentSetId) or EMPTY) do
      -- See: Blizzard_FrameXML/Shared/EquipmentManager.lua -> `EquipmentManager_GetLocationData()`.
      if itemLocation and itemLocation >= 0 then
        local player = bit.band(itemLocation, ITEM_INVENTORY_LOCATION_PLAYER) ~= 0
        local bags = bit.band(itemLocation, ITEM_INVENTORY_LOCATION_BAGS) ~= 0
        if player and bags then
          itemLocation = itemLocation - ITEM_INVENTORY_LOCATION_PLAYER - ITEM_INVENTORY_LOCATION_BAGS
          local bag = bit.rshift(itemLocation, ITEM_INVENTORY_BAG_BIT_OFFSET)
          local slot = itemLocation - bit.lshift(bag, ITEM_INVENTORY_BAG_BIT_OFFSET)
          callback(bag, slot)
        end
      end
    end
  end
end

-- =============================================================================
-- Blizzard - InventoryType
-- =============================================================================

--- Game functions for inventory types, the equipment slot an item goes in.
B.InventoryType = {}

--- Returns `true` if the inventory type is a ring.
--- @param invType string
--- @return boolean
function B.InventoryType:IsFinger(invType)
  return invType == "INVTYPE_FINGER"
end

--- Returns `true` if the inventory type is a necklace.
--- @param invType string
--- @return boolean
function B.InventoryType:IsNeck(invType)
  return invType == "INVTYPE_NECK"
end

--- Returns `true` if the inventory type is a trinket.
--- @param invType string
--- @return boolean
function B.InventoryType:IsTrinket(invType)
  return invType == "INVTYPE_TRINKET"
end

--- Returns `true` if the inventory type is an off-hand holdable.
--- @param invType string
--- @return boolean
function B.InventoryType:IsHoldable(invType)
  return invType == "INVTYPE_HOLDABLE"
end

--- Returns `true` if the inventory type is a cloak.
--- @param invType string
--- @return boolean
function B.InventoryType:IsCloak(invType)
  return invType == "INVTYPE_CLOAK"
end

-- =============================================================================
-- Blizzard - Item
-- =============================================================================

--- Game functions for items.
B.Item = {}

--- Returns the name, base item level, inventory type, price, class ID, and subclass ID of an item, or `nil` until it
--- is cached.
--- @param itemInfo string | number Item ID, link, or name.
--- @return string? name
--- @return number? baseItemLevel
--- @return string? invType
--- @return number? price Of one item, in copper.
--- @return number? classId
--- @return number? subclassId
function B.Item:GetInfo(itemInfo)
  local name, _, _, baseItemLevel, _, _, _, _, invType, _, price, classId, subclassId = GetItemInfo(itemInfo)
  return name, baseItemLevel, invType, price, classId, subclassId
end

--- Returns the name, link, quality, texture, price, and class ID of an item, or `nil` until it is cached.
--- @param itemInfo string | number Item ID, link, or name.
--- @return string? name
--- @return string? link
--- @return number? quality
--- @return number? texture
--- @return number? price Of one item, in copper.
--- @return number? classId
function B.Item:GetBasicInfo(itemInfo)
  local name, link, quality, _, _, _, _, _, _, texture, price, classId = GetItemInfo(itemInfo)
  return name, link, quality, texture, price, classId
end

--- Returns the link of an item, or `nil` until it is cached.
--- @param itemInfo string | number Item ID, link, or name.
--- @return string? link
function B.Item:GetLink(itemInfo)
  local _, link = GetItemInfo(itemInfo)
  return link
end

--- Returns `true` if the item exists, even if it is not cached yet.
--- @param itemInfo string | number Item ID, link, or name.
--- @return boolean
function B.Item:Exists(itemInfo)
  return GetItemInfoInstant(itemInfo) ~= nil
end

--- Returns the detailed item level of an item, or `nil` if the game cannot tell.
--- @param itemInfo string | number Item ID, link, or name.
--- @return number? itemLevel
function B.Item:GetDetailedLevel(itemInfo)
  local itemLevel = GetDetailedItemLevelInfo(itemInfo)
  return itemLevel
end

--- Returns `true` if the item can be equipped.
--- @param itemInfo string | number Item ID, link, or name.
--- @return boolean
function B.Item:IsEquippable(itemInfo)
  return IsEquippableItem(itemInfo)
end

--- Returns `true` if the item is cosmetic. Always `false` on clients without cosmetic items.
--- @param itemInfo string | number Item ID, link, or name.
--- @return boolean
function B.Item:IsCosmetic(itemInfo)
  return (IsCosmeticItem and IsCosmeticItem(itemInfo)) or false
end

-- =============================================================================
-- Blizzard - ItemClass
-- =============================================================================

--- Game functions for item classes.
B.ItemClass = {}

--- Returns `true` if the class is armor.
--- @param classId integer
--- @return boolean
function B.ItemClass:IsArmor(classId)
  return classId == Enum.ItemClass.Armor
end

--- Returns `true` if the class is weapons.
--- @param classId integer
--- @return boolean
function B.ItemClass:IsWeapon(classId)
  return classId == Enum.ItemClass.Weapon
end

--- Returns `true` if the class is battle pets. Always `false` on clients without them.
--- @param classId integer
--- @return boolean
function B.ItemClass:IsBattlePet(classId)
  return Enum.ItemClass.Battlepet ~= nil and classId == Enum.ItemClass.Battlepet
end

--- Returns `true` if the class is quest items.
--- @param classId integer
--- @return boolean
function B.ItemClass:IsQuest(classId)
  return classId == Enum.ItemClass.Questitem
end

--- Returns `true` if the class is trade goods.
--- @param classId integer
--- @return boolean
function B.ItemClass:IsTradeGood(classId)
  return classId == Enum.ItemClass.Tradegoods
end

--- Returns `true` if the class is consumables.
--- @param classId integer
--- @return boolean
function B.ItemClass:IsConsumable(classId)
  return classId == Enum.ItemClass.Consumable
end

-- =============================================================================
-- Blizzard - ItemSubclass
-- =============================================================================

--- Game functions for item subclasses.
B.ItemSubclass = {}

--- @class EquipmentType
--- @field subclassId integer
--- @field name string Localized subclass name.

-- Libram, Idol, and Totem, until Cataclysm merged them into Relic.
local HAS_CLASS_RELICS = B.Game.IS_VANILLA or B.Game.IS_TBC or B.Game.IS_WRATH or B.Game.IS_FOREVER

-- Thrown, until Mists of Pandaria removed it.
local HAS_THROWN = HAS_CLASS_RELICS or B.Game.IS_CATA

--- Returns the selectable armor subclasses for this game version, in display order.
--- @return integer[]
local function getArmorSubclassIds()
  local ids = {
    Enum.ItemArmorSubclass.Cloth,
    Enum.ItemArmorSubclass.Leather,
    Enum.ItemArmorSubclass.Mail,
    Enum.ItemArmorSubclass.Plate,
    Enum.ItemArmorSubclass.Shield
  }

  if HAS_CLASS_RELICS then
    ids[#ids + 1] = Enum.ItemArmorSubclass.Libram
    ids[#ids + 1] = Enum.ItemArmorSubclass.Idol
    ids[#ids + 1] = Enum.ItemArmorSubclass.Totem
  end

  if B.Game.IS_WRATH then ids[#ids + 1] = Enum.ItemArmorSubclass.Sigil end
  if B.Game.IS_CATA then ids[#ids + 1] = Enum.ItemArmorSubclass.Relic end

  return ids
end

--- Returns the selectable weapon subclasses for this game version, in display order.
--- @return integer[]
local function getWeaponSubclassIds()
  local ids = {
    Enum.ItemWeaponSubclass.Dagger,
    Enum.ItemWeaponSubclass.Unarmed,
    Enum.ItemWeaponSubclass.Axe1H,
    Enum.ItemWeaponSubclass.Mace1H,
    Enum.ItemWeaponSubclass.Sword1H
  }

  if B.Game.IS_RETAIL then ids[#ids + 1] = Enum.ItemWeaponSubclass.Warglaive end

  ids[#ids + 1] = Enum.ItemWeaponSubclass.Axe2H
  ids[#ids + 1] = Enum.ItemWeaponSubclass.Mace2H
  ids[#ids + 1] = Enum.ItemWeaponSubclass.Sword2H
  ids[#ids + 1] = Enum.ItemWeaponSubclass.Polearm
  ids[#ids + 1] = Enum.ItemWeaponSubclass.Staff
  ids[#ids + 1] = Enum.ItemWeaponSubclass.Bows
  ids[#ids + 1] = Enum.ItemWeaponSubclass.Crossbow
  ids[#ids + 1] = Enum.ItemWeaponSubclass.Guns

  if HAS_THROWN then ids[#ids + 1] = Enum.ItemWeaponSubclass.Thrown end

  ids[#ids + 1] = Enum.ItemWeaponSubclass.Wand

  return ids
end

--- Returns an `EquipmentType` for each of the given subclasses.
--- @param classId integer
--- @param subclassIds integer[]
--- @return EquipmentType[]
local function toEquipmentTypes(classId, subclassIds)
  local types = {}
  for _, subclassId in ipairs(subclassIds) do
    types[#types + 1] = {
      subclassId = subclassId,
      name = B.ItemSubclass:GetName(classId, subclassId)
    }
  end
  return types
end

--- Returns the localized name of an item subclass.
--- @param classId integer
--- @param subclassId integer
--- @return string name
function B.ItemSubclass:GetName(classId, subclassId)
  local name = GetItemSubClassInfo(classId, subclassId)
  return name
end

--- Returns `true` for the Generic subclass of armor and of weapons.
--- @param classId integer
--- @param subclassId integer
--- @return boolean
function B.ItemSubclass:IsGeneric(classId, subclassId)
  if classId == Enum.ItemClass.Armor then return subclassId == Enum.ItemArmorSubclass.Generic end
  if classId == Enum.ItemClass.Weapon then return subclassId == Enum.ItemWeaponSubclass.Generic end
  return false
end

--- Returns `true` for the Cosmetic subclass of armor. Always `false` on clients without it.
--- @param classId integer
--- @param subclassId integer
--- @return boolean
function B.ItemSubclass:IsCosmeticArmor(classId, subclassId)
  local cosmetic = Enum.ItemArmorSubclass.Cosmetic
  return cosmetic ~= nil and classId == Enum.ItemClass.Armor and subclassId == cosmetic
end

--- Returns `true` for the fishing pole subclass of weapons.
--- @param classId integer
--- @param subclassId integer
--- @return boolean
function B.ItemSubclass:IsFishingPole(classId, subclassId)
  return classId == Enum.ItemClass.Weapon and subclassId == Enum.ItemWeaponSubclass.Fishingpole
end

--- Returns `true` for the artifact relic subclass of gems. Always `false` on clients without it.
--- @param classId integer
--- @param subclassId integer
--- @return boolean
function B.ItemSubclass:IsArtifactRelic(classId, subclassId)
  local artifactRelic = Enum.ItemGemSubclass and Enum.ItemGemSubclass.Artifactrelic
  return artifactRelic ~= nil and classId == Enum.ItemClass.Gem and subclassId == artifactRelic
end

do
  --- @type EquipmentType[]?
  local armorTypes

  --- Returns the armor types selectable in this game version, in display order.
  --- @return EquipmentType[]
  function B.ItemSubclass:GetArmorTypes()
    armorTypes = armorTypes or toEquipmentTypes(Enum.ItemClass.Armor, getArmorSubclassIds())
    return armorTypes
  end
end

do
  --- @type EquipmentType[]?
  local weaponTypes

  --- Returns the weapon types selectable in this game version, in display order.
  --- @return EquipmentType[]
  function B.ItemSubclass:GetWeaponTypes()
    weaponTypes = weaponTypes or toEquipmentTypes(Enum.ItemClass.Weapon, getWeaponSubclassIds())
    return weaponTypes
  end
end

-- =============================================================================
-- Blizzard - Keys
-- =============================================================================

--- Functions for the modifier keys.
B.Keys = {}

--- Returns `true` if either Alt key is held.
--- @return boolean
function B.Keys:IsAltDown()
  return IsAltKeyDown()
end

--- Returns `true` if either Control key is held.
--- @return boolean
function B.Keys:IsControlDown()
  return IsControlKeyDown()
end

--- Returns `true` if either Shift key is held.
--- @return boolean
function B.Keys:IsShiftDown()
  return IsShiftKeyDown()
end

-- =============================================================================
-- Blizzard - Merchant
-- =============================================================================

--- Game functions for merchants.
B.Merchant = {}

--- Returns `true` if the merchant frame is shown.
--- @return boolean
function B.Merchant:IsOpen()
  return B.Frames.Merchant:IsShown()
end

--- Returns the copper cost to repair all items, and `true` if they can be repaired.
--- @return number cost
--- @return boolean? canRepair
function B.Merchant:GetRepairAllCost()
  return GetRepairAllCost()
end

--- Repairs all items and plays the repair sound.
function B.Merchant:RepairAllItems()
  RepairAllItems()
  PlaySound(ITEM_REPAIR_SOUND)
end

-- =============================================================================
-- Blizzard - Money
-- =============================================================================

--- Game functions for money.
B.Money = {}

--- Returns the amount of copper as text with coin icons.
--- @param copper number
--- @return string
function B.Money:GetCoinText(copper)
  return GetMoneyString(copper)
end

--- Returns the copper the player has.
--- @return number copper
function B.Money:GetPlayerMoney()
  return GetMoney()
end

-- =============================================================================
-- Blizzard - Popup
-- =============================================================================

--- Game functions for the game's static popups.
B.Popup = {}

--- Registers the popup definition under `key`, so `Show()` can show it.
--- @param key string
--- @param definition table
function B.Popup:Register(key, definition)
  StaticPopupDialogs[key] = definition
end

--- Shows the popup registered under `key`.
--- @param key string
function B.Popup:Show(key)
  StaticPopup_Show(key)
end

--- Calls `callback(popup)` for every popup that is shown.
--- @param callback fun(popup: table)
function B.Popup:ForEachShown(callback)
  if StaticPopup_ForEachShownDialog then
    StaticPopup_ForEachShownDialog(callback)
  else
    for i = 1, STATICPOPUP_NUMDIALOGS do
      local popup = _G["StaticPopup" .. i]
      if popup then callback(popup) end
    end
  end
end

--- Returns the first button of a shown popup.
--- @param popup table
--- @return Button
function B.Popup:GetButton1(popup)
  if type(popup.GetButton1) == "function" then return popup:GetButton1() end
  return popup.button1
end

--- Returns the edit box of a shown popup that has one.
--- @param popup table
--- @return EditBox
function B.Popup:GetEditBox(popup)
  if type(popup.GetEditBox) == "function" then return popup:GetEditBox() end
  return popup.editBox
end

-- =============================================================================
-- Blizzard - ScrollingEdit
-- =============================================================================

--- Game functions that keep the text cursor of a multiline edit box in view inside a scroll frame.
B.ScrollingEdit = {}

--- Call from the edit box's `OnCursorChanged` script.
--- @param editBox Frame
--- @param x number
--- @param y number
--- @param width number
--- @param height number
function B.ScrollingEdit:OnCursorChanged(editBox, x, y, width, height)
  ScrollingEdit_OnCursorChanged(editBox, x, y, width, height)
end

--- Call from the edit box's `OnTextChanged` script.
--- @param editBox Frame
--- @param scrollFrame Frame
function B.ScrollingEdit:OnTextChanged(editBox, scrollFrame)
  ScrollingEdit_OnTextChanged(editBox, scrollFrame)
end

--- Call from the edit box's `OnUpdate` script.
--- @param editBox Frame
--- @param elapsed number Seconds since the last update.
--- @param scrollFrame Frame
function B.ScrollingEdit:OnUpdate(editBox, elapsed, scrollFrame)
  ScrollingEdit_OnUpdate(editBox, elapsed, scrollFrame)
end

-- =============================================================================
-- Blizzard - Tooltip
-- =============================================================================

--- Functions for reading the game tooltip.
B.Tooltip = {}

--- Returns the ID of the item shown in the game tooltip, or `nil` if it shows
--- no item.
--- @return number? itemId
function B.Tooltip:GetItemId()
  local name, link = B.Frames.GameTooltip:GetItem()
  if name and link then return (GetItemInfoFromHyperlink(link)) end
end

--- Calls `callback(tooltip, bag, slot)` every time the game tooltip is set to a bag item, after the game has filled it.
--- @param callback fun(tooltip: GameTooltip, bag: integer, slot: integer)
function B.Tooltip:HookBagItem(callback)
  hooksecurefunc(B.Frames.GameTooltip, "SetBagItem", callback)
end

-- =============================================================================
-- Blizzard - Utils
-- =============================================================================

--- Game functions that have no group of their own yet.
B.Utils = {}

--- Creates a frame.
--- @generic T
--- @param frameType `T` | FrameType
--- @param name? string
--- @param parent? Frame
--- @param template? string
--- @return T frameType
function B.Utils:CreateFrame(frameType, name, parent, template)
  return CreateFrame(frameType, name, parent, template)
end

--- Returns a string in the format: `"CharName-RealmName"`. On Forever it is the full name alone, since the realm
--- there is not guaranteed to be unique.
--- @return string
function B.Utils:GetCharacterKey()
  if B.Game.IS_FOREVER then return GetUnitName("player") end
  return ("%s-%s"):format(UnitName("player"), GetNormalizedRealmName())
end

--- Returns the current highest latency value in seconds.
--- @param minLatency? number
--- @return number latency value will always be `>= 0.2` seconds
function B.Utils:GetLatency(minLatency)
  local _, _, home, world = GetNetStats()
  local latency = math.max(home, world) * 0.001
  return math.max(latency, minLatency or 0.2)
end

--- Returns a 64-bit unique identifier.
--- @return string
function B.Utils:GetShortUID()
  return ("%04x%04x%04x%04x"):format(
    fastrandom(0, 0xFFFF),
    fastrandom(0, 0xFFFF),
    fastrandom(0, 0xFFFF),
    fastrandom(0, 0xFFFF)
  )
end

--- Returns the current time in seconds, for measuring intervals such as timeouts.
--- It is the same for every call within a frame.
--- @return number
function B.Utils:GetElapsedTime()
  return GetTime()
end

--- Returns the current time in whole seconds since 1970, for timestamps that are kept or shown,
--- such as a log entry's age.
--- @return integer
function B.Utils:GetUnixTime()
  return time()
end

--- Registers a slash command.
--- @param name string Key the handler is registered under.
--- @param commands string[] What the player types, such as `/dejunk`. Each one runs the handler.
--- @param handler fun(message: string) Called with the text after the command.
function B.Utils:RegisterSlashCommand(name, commands, handler)
  for i, command in ipairs(commands) do _G["SLASH_" .. name .. i] = command end
  SlashCmdList[name] = handler
end

--- Closes the frame with the given name when Escape is pressed.
--- @param frameName string
function B.Utils:RegisterSpecialFrame(frameName)
  table.insert(UISpecialFrames, frameName)
end

--- Adds a page to the game's AddOns options, showing the given frame.
--- @param frame Frame
--- @param name string Shown in the AddOns list. Also the page's ID.
function B.Utils:RegisterAddOnCategory(frame, name)
  local category = Settings.RegisterCanvasLayoutCategory(frame, name)
  category.ID = name
  Settings.RegisterAddOnCategory(category)
end

--- Returns `true` while the game blocks protected actions, such as changing
--- keybindings.
--- @return boolean
function B.Utils:InCombatLockdown()
  return InCombatLockdown()
end
