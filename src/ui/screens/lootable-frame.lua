local Addon = select(2, ...) ---@type Addon
local ActionCreators = Addon:GetModule("ActionCreators")
local B = Addon:GetModule("Blizzard")
local BagItemsCache = Addon:GetModule("BagItemsCache")
local Colors = Addon:GetModule("Colors")
local ComponentFactory = Addon:GetModule("ComponentFactory")
local E = Addon:GetModule("Events")
local EventManager = Addon:GetModule("EventManager")
local Items = Addon:GetModule("Items")
local L = Addon:GetModule("Locale")
local StateManager = Addon:GetModule("StateManager")
local TooltipUtils = Addon:GetModule("TooltipUtils")
local Widgets = Addon:GetModule("Widgets")

--- @class LootableFrame
local LootableFrame = Addon:GetModule("LootableFrame")

local LOOTABLE_CARD_COUNT = 5
local TITLE_TEXT_FORMAT = ("%s %s"):format(
  Colors.Yellow(L.LOOTABLE_ITEMS),
  Colors.Grey("(%s)"):format(Colors.White("%s"))
)

local Components = {}

-- ============================================================================
-- Local Functions
-- ============================================================================

--- The bag items that are lootable and not ignored.
local lootableItems = {}

--- `true` while the frame is open if `Auto Lootable Frame` opened it.
local autoOpened = false

--- Item IDs ignored for the remainder of the session.
--- @type table<number, true>
local ignoredItemIds = {}

--- Repopulates `lootableItems` with the current lootable, non-ignored items.
local function updateLootableItems()
  BagItemsCache:GetItems(lootableItems)
  for i = #lootableItems, 1, -1 do
    if not lootableItems[i].lootable or ignoredItemIds[lootableItems[i].id] then
      table.remove(lootableItems, i)
    end
  end
end

-- Refresh components based on lootable item data.
local function refreshComponents()
  updateLootableItems()

  if autoOpened and #lootableItems == 0 then
    LootableFrame:Hide()
    return
  end

  Components.Root.TitleText:SetText(TITLE_TEXT_FORMAT:format(#lootableItems))
end

-- ============================================================================
-- Root Component
-- ============================================================================

Components.Root = ComponentFactory:Window({
  name = "LootableFrame",
  width = 250,
  height = 250,
  frameStrata = "LOW",
  isSpecialFrame = false,
  titleText = TITLE_TEXT_FORMAT:format("-"),
  getPoint = function() return StateManager:GetGlobalState().points.lootableFrame end,
  setPoint = function(point) StateManager:Dispatch(ActionCreators.Global.points.lootableFrame.set(point)) end,
  onResetPoint = function() StateManager:Dispatch(ActionCreators.Global.points.lootableFrame.reset()) end,
  refresh = refreshComponents,
  onHide = function() autoOpened = false end
})

-- ============================================================================
-- Content Components
-- ============================================================================

-- Panel around the item list.
Components.LootablePanel = Components.Root:AddColumn({ padding = Widgets:Padding() }):AddChild({
  padding = Widgets:Padding(),

  --- @param parent Frame
  frameFactory = function(parent)
    return Widgets:Frame({ parent = parent })
  end
})

Components.ItemList = Components.LootablePanel:AttachComponent(ComponentFactory:ItemList({
  cardCount = LOOTABLE_CARD_COUNT,
  getItems = function() return lootableItems end,
  emptyText = L.NO_LOOTABLE_ITEMS,
  isItemEnabled = function(item) return not Items:IsItemLocked(item) end,

  onUpdateItemTooltip = function(item, tooltip)
    tooltip:SetBagItem(item.bag, item.slot)
    TooltipUtils:AddBlankLine(tooltip)
    TooltipUtils:AddDoubleLine(tooltip, L.LEFT_CLICK, L.LOOT)
  end,

  onItemClick = function(item, button)
    if button == "LeftButton" then
      if Addon:IsBusy() then return end
      if not Items:IsItemStillInBags(item) then return end
      if Items:IsItemLocked(item) then return end
      B.Container:UseItem(item.bag, item.slot)
    end
  end,

  -- Ignores every item sharing this item's ID for the remainder of the session.
  iconButtons = {
    {
      icon = Addon:GetAsset("eye-slash-icon"),
      highlightColor = Colors.Yellow,
      onClick = function(item) ignoredItemIds[item.id] = true end,
      onUpdateTooltip = function(_, tooltip)
        TooltipUtils:SetText(tooltip, L.IGNORE)
        TooltipUtils:AddLine(tooltip, L.IGNORE_LOOTABLE_ITEM_TOOLTIP)
      end
    }
  }
}))

-- ============================================================================
-- LootableFrame
-- ============================================================================

function LootableFrame:Show()
  Components.Root:SetVisibility("VISIBLE")
  Components.Root:Layout()
end

function LootableFrame:Hide()
  Components.Root:SetVisibility("GONE")
  Components.Root:Layout()
end

function LootableFrame:Toggle()
  if Components.Root:IsVisible() then
    self:Hide()
  else
    self:Show()
  end
end

--- Returns the number of lootable items that are not ignored.
--- @return integer
function LootableFrame:GetNumLootableItems()
  updateLootableItems()
  return #lootableItems
end

-- ============================================================================
-- Events
-- ============================================================================

EventManager:On(E.BagsUpdated, function()
  if not StateManager:GetGlobalState().autoLootableFrame then return end

  updateLootableItems()

  if #lootableItems == 0 then
    if autoOpened then LootableFrame:Hide() end
  elseif not Components.Root:IsVisible() then
    autoOpened = true
    LootableFrame:Show()
  end
end)
