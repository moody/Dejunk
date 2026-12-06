local Addon = select(2, ...) ---@type Addon
local B = Addon:GetModule("Blizzard")
local L = Addon:GetModule("Locale")

--- @class DefaultStates
local DefaultStates = Addon:GetModule("DefaultStates")

--- Bump whenever a state change requires a migration.
DefaultStates.CURRENT_VERSION = 4

DefaultStates.DEFAULT_PROFILE_ID = "DEFAULT_PROFILE"

--- Saved in place of a key when a binding has none.
DefaultStates.UNBOUND_KEY = ""

-- ============================================================================
-- LuaCATS Annotations
-- ============================================================================

--- Example: `{ ["itemId"] = true, ... }`
--- @alias ItemIdMap table<string, boolean>

--- @alias ItemQualityKey "poor" | "common" | "uncommon" | "rare" | "epic"

--- Whether each item quality is selected.
--- @class ItemQualitiesState
--- @field poor boolean
--- @field common boolean
--- @field uncommon boolean
--- @field rare boolean
--- @field epic boolean

--- How much the addon prints to chat. `REDUCED` prints only the main messages, and `VERBOSE` also prints details.
--- @alias ChatMessageDetail "REDUCED" | "VERBOSE"

--- The addon's chat messages. They can be turned on or off, and have a level of detail.
--- @class ChatMessagesState
--- @field enabled boolean
--- @field detail ChatMessageDetail

--- When the Expendable Items frame shows by itself. `NEVER` leaves it to the player, `LOOT_BAGS_FULL` shows it when the
--- bags are full while looting, `LOOT_ALWAYS` shows it whenever the loot window opens, and `ERROR_INVENTORY_FULL` shows
--- it when the game says the inventory is full. Only the two `LOOT_` choices hide it when the loot window closes.
--- @alias ExpendableItemsAutoShow "NEVER" | "LOOT_BAGS_FULL" | "LOOT_ALWAYS" | "ERROR_INVENTORY_FULL"

--- The item types that the Expendable Items frame lists besides junk items.
--- @class ExpendableItemsTypesState
--- @field equipment boolean Weapons, armor, rings, necklaces, and trinkets.
--- @field tradeGoods boolean
--- @field consumables boolean
--- @field other boolean Every item that is not in the other three.

--- The Expendable Items frame shown while looting.
--- @class ExpendableItemsFrameState
--- @field autoShow ExpendableItemsAutoShow
--- @field qualities ItemQualitiesState
--- @field types ExpendableItemsTypesState

--- Option that decides which items are junk. It can be turned on or off, and applies to selling, destroying, or both.
--- @class FilterOptionState
--- @field enabled boolean
--- @field scope ItemFilterScope

--- Option limited to the selected item qualities.
--- @class QualitiesOptionState : FilterOptionState
--- @field qualities ItemQualitiesState

--- Qualities option with an item level.
--- @class ItemLevelOptionState : QualitiesOptionState
--- @field value integer Item level threshold.

--- Qualities option that compares the price of an item's stack.
--- @class PriceOptionState : QualitiesOptionState
--- @field value integer Price threshold in copper.

--- Qualities option limited to the selected armor and weapon types.
--- @class EquipmentTypeOptionState : QualitiesOptionState
--- @field armor table<integer, boolean> Selected armor subclasses.
--- @field weapons table<integer, boolean> Selected weapon subclasses.

-- ============================================================================
-- DefaultStates - Global
-- ============================================================================

--- Default state for global settings.
--- @class GlobalState
DefaultStates.Global = {
  autoJunkFrame = false,
  autoLootableFrame = false,
  --- @type ChatMessagesState
  chatMessages = { enabled = true, detail = "REDUCED" },
  --- @type ExpendableItemsFrameState
  expendableItemsFrame = {
    autoShow = "LOOT_BAGS_FULL",
    qualities = { poor = true, common = true, uncommon = false, rare = false, epic = false },
    types = { equipment = true, tradeGoods = true, consumables = true, other = false }
  },
  itemIcons = false,
  --- @type ItemIconStyle
  itemIconStyle = "SMALL",
  itemTooltips = true,
  merchantButton = true,
  minimapIcon = { hide = false },
  safeDestroy = true,
  safeSell = false,

  --- @type ItemIdMap
  inclusions = {},
  --- @type ItemIdMap
  exclusions = {},

  --- Maps binding names to keys.
  --- Example: `{ toggleMainWindow = "CTRL-O", ... }`
  --- @enum (key) BindingName
  keybindings = {
    toggleMainWindow = DefaultStates.UNBOUND_KEY,
    toggleJunkFrame = DefaultStates.UNBOUND_KEY,
    toggleLootableFrame = DefaultStates.UNBOUND_KEY,
    toggleExpendableItemsFrame = DefaultStates.UNBOUND_KEY,
    startSelling = DefaultStates.UNBOUND_KEY,
    destroyNextItem = DefaultStates.UNBOUND_KEY,
    addOrRemoveProfileInclusions = DefaultStates.UNBOUND_KEY,
    addOrRemoveProfileExclusions = DefaultStates.UNBOUND_KEY,
    addOrRemoveGlobalInclusions = DefaultStates.UNBOUND_KEY,
    addOrRemoveGlobalExclusions = DefaultStates.UNBOUND_KEY
  },

  points = {
    mainWindow = { point = "CENTER", relativePoint = "CENTER", offsetX = 0, offsetY = 50 },
    junkFrame = { point = "CENTER", relativePoint = "CENTER", offsetX = 0, offsetY = 50 },
    lootableFrame = { point = "CENTER", relativePoint = "CENTER", offsetX = 0, offsetY = 50 },
    transportFrame = { point = "CENTER", relativePoint = "CENTER", offsetX = 0, offsetY = 50 },
    merchantButton = { point = "TOPLEFT", relativeTo = B.Frames.Merchant:GetName(), relativePoint = "TOPLEFT", offsetX = 60, offsetY = -28 },
    expendableItemsFrame = { point = "CENTER", relativePoint = "CENTER", offsetX = 300, offsetY = 50 }
  }
}

-- ============================================================================
-- DefaultStates - Profiles
-- ============================================================================

--- @class ProfilesState
DefaultStates.Profiles = {
  activeProfileId = DefaultStates.DEFAULT_PROFILE_ID,

  --- Maps player character keys to profile IDs.
  --- Example: `{ ["<character-key>"] = "<profile-id>", ... }`
  --- @type table<string, string>
  characterMap = {},

  --- Maps profile IDs to profiles.
  --- Example: `{ ["<profile-id>"] = <ProfileState>, ... }`
  --- @type table<string, ProfileState>
  profileMap = {}
}

-- ============================================================================
-- DefaultStates - Profile
-- ============================================================================

--- Default state for a new profile.
--- @class ProfileState
DefaultStates.Profile = {
  id = DefaultStates.DEFAULT_PROFILE_ID,
  name = L.DEFAULT_PROFILE_NAME,
  settings = {
    autoRepair = false,
    autoSell = false,

    --- @type ItemLevelOptionState
    excludeAboveItemLevel = {
      enabled = false,
      value = 0,
      scope = "BOTH",
      qualities = { poor = true, common = true, uncommon = true, rare = true, epic = true }
    },
    --- @type PriceOptionState
    excludeAbovePrice = {
      enabled = false,
      value = 0,
      scope = "DESTROY",
      qualities = { poor = true, common = true, uncommon = true, rare = true, epic = true }
    },
    --- @type EquipmentTypeOptionState
    excludeByEquipmentType = {
      enabled = false,
      scope = "BOTH",
      qualities = { poor = true, common = true, uncommon = true, rare = true, epic = true },
      armor = {},
      weapons = {}
    },
    --- @type FilterOptionState
    excludeEquipmentSets = { enabled = true, scope = "BOTH" },
    --- @type FilterOptionState
    excludeQuestItems = { enabled = true, scope = "BOTH" },
    --- @type QualitiesOptionState
    excludeUnboundEquipment = {
      enabled = false,
      scope = "BOTH",
      qualities = { poor = true, common = true, uncommon = true, rare = true, epic = true }
    },
    --- @type QualitiesOptionState
    excludeWarbandEquipment = {
      enabled = false,
      scope = "BOTH",
      qualities = { poor = true, common = true, uncommon = true, rare = true, epic = true }
    },

    --- @type ItemLevelOptionState
    includeBelowItemLevel = {
      enabled = false,
      value = 0,
      scope = "BOTH",
      qualities = { poor = true, common = false, uncommon = false, rare = false, epic = false }
    },
    --- @type PriceOptionState
    includeBelowPrice = {
      enabled = false,
      value = 0,
      scope = "SELL",
      qualities = { poor = true, common = false, uncommon = false, rare = false, epic = false }
    },
    --- @type EquipmentTypeOptionState
    includeByEquipmentType = {
      enabled = false,
      scope = "BOTH",
      qualities = { poor = true, common = false, uncommon = false, rare = false, epic = false },
      armor = {},
      weapons = {}
    },
    --- @type QualitiesOptionState
    includeByQuality = {
      enabled = true,
      scope = "BOTH",
      qualities = { poor = true, common = false, uncommon = false, rare = false, epic = false }
    },
    --- @type FilterOptionState
    includeArtifactRelics = { enabled = false, scope = "BOTH" },

    --- @type ItemIdMap
    inclusions = {},
    --- @type ItemIdMap
    exclusions = {},
  }
}
