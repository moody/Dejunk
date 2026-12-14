local _, Addon = ...
local E = Addon:GetModule("Events") ---@class Events

-- ============================================================================
-- Dejunk Events
-- ============================================================================

E.ActiveProfileChanged = "Dejunk_ActiveProfileChanged"
E.ActiveProfileReset = "Dejunk_ActiveProfileReset"
E.AttemptedToDestroyItem = "Dejunk_AttemptedToDestroyItem"
E.AttemptedToSellItem = "Dejunk_AttemptedToSellItem"
E.BagsUpdated = "Dejunk_BagsUpdated"
E.ConfirmedItemDestroyed = "Dejunk_ConfirmedItemDestroyed"
E.ConfirmedItemSold = "Dejunk_ConfirmedItemSold"
E.FailedToDestroyItem = "Dejunk_FailedToDestroyItem"
E.FailedToSellItem = "Dejunk_FailedToSellItem"
E.ItemLogged = "Dejunk_ItemLogged"
E.KeybindingBound = "Dejunk_KeybindingBound"
E.KeybindingListeningChanged = "Dejunk_KeybindingListeningChanged"
E.KeybindingRemoved = "Dejunk_KeybindingRemoved"
E.ListItemCannotBeParsed = "Dejunk_ListItemCannotBeParsed"
E.ListItemFailedToParse = "Dejunk_ListItemFailedToParse"
E.ListItemParsed = "Dejunk_ListItemParsed"
E.MayNotHaveDestroyedItem = "Dejunk_MayNotHaveDestroyedItem"
E.MayNotHaveSoldItem = "Dejunk_MayNotHaveSoldItem"
E.SellerStarted = "Dejunk_SellerStarted"
E.SellerStopped = "Dejunk_SellerStopped"
E.StateUpdated = "Dejunk_StateUpdated"
E.StoreCreated = "Dejunk_StoreCreated"

-- ============================================================================
-- WoW Events
-- ============================================================================

E.Wow = {
  BagUpdate = "BAG_UPDATE",
  BagUpdateDelayed = "BAG_UPDATE_DELAYED",
  EquipmentSetsChanged = "EQUIPMENT_SETS_CHANGED",
  InventorySearchUpdate = "INVENTORY_SEARCH_UPDATE",
  ItemLocked = "ITEM_LOCKED",
  ItemUnlocked = "ITEM_UNLOCKED",
  LootClosed = "LOOT_CLOSED",
  LootOpened = "LOOT_OPENED",
  MerchantClosed = "MERCHANT_CLOSED",
  MerchantShow = "MERCHANT_SHOW",
  PlayerLevelUp = "PLAYER_LEVEL_UP",
  PlayerLogin = "PLAYER_LOGIN",
  PlayerRegenEnabled = "PLAYER_REGEN_ENABLED",
  UIErrorMessage = "UI_ERROR_MESSAGE"
}
