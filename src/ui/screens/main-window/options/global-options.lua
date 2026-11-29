local Addon = select(2, ...) ---@type Addon
local ActionCreators = Addon:GetModule("ActionCreators")
local ExpendableItemsFrame = Addon:GetModule("ExpendableItemsFrame")
local Colors = Addon:GetModule("Colors")
local L = Addon:GetModule("Locale")
local MinimapIcon = Addon:GetModule("MinimapIcon")
local OptionsBuilder = Addon:GetModule("OptionsBuilder")
local Seller = Addon:GetModule("Seller")
local StateManager = Addon:GetModule("StateManager")
local TooltipUtils = Addon:GetModule("TooltipUtils")

--- @class MainWindowOptions
local MainWindowOptions = Addon:GetModule("MainWindowOptions")

-- ============================================================================
-- MainWindowOptions - Global
-- ============================================================================

--- Creates the panel of global-scoped options.
--- @return TitledPanelComponent panel
function MainWindowOptions:CreateGlobalOptionsPanel()
  local panel, container = OptionsBuilder:CreatePanel({
    titleText = Colors.Blue(L.GLOBAL_OPTIONS_TEXT),
    titleJustify = "LEFT",
    descriptionText = L.GLOBAL_OPTIONS_DESCRIPTION
  })

  local safety = OptionsBuilder:AddGroup(container, L.SAFETY)

  -- Safe destroy.
  safety:AddOptionCard({
    labelText = L.SAFE_DESTROY_TEXT,
    descriptionText = L.SAFE_DESTROY_DESCRIPTION,
    get = function() return StateManager:GetGlobalState().safeDestroy end,
    set = function(value) StateManager:Dispatch(ActionCreators.Global.setSafeDestroy(value)) end
  })

  -- Safe sell.
  safety:AddOptionCard({
    labelText = L.SAFE_SELL_TEXT,
    descriptionText = L.SAFE_SELL_DESCRIPTION:format(Seller.SAFE_SELL_LIMIT),
    get = function() return StateManager:GetGlobalState().safeSell end,
    set = function(value) StateManager:Dispatch(ActionCreators.Global.setSafeSell(value)) end
  })

  local interface = OptionsBuilder:AddGroup(container, L.INTERFACE)

  -- Merchant button.
  interface:AddOptionCard({
    labelText = L.MERCHANT_BUTTON_TEXT,
    descriptionText = L.MERCHANT_BUTTON_DESCRIPTION,
    get = function() return StateManager:GetGlobalState().merchantButton end,
    set = function(value) StateManager:Dispatch(ActionCreators.Global.setMerchantButton(value)) end,
    onRightClick = function()
      StateManager:Dispatch(ActionCreators.Global.points.merchantButton.reset())
    end,
    onUpdateTooltip = function(_, tooltip)
      TooltipUtils:SetText(tooltip, L.MERCHANT_BUTTON_TEXT)
      TooltipUtils:AddLine(tooltip, Addon:SubjectDescription(L.RIGHT_CLICK, L.RESET_POSITION))
    end
  })

  -- Minimap icon.
  interface:AddOptionCard({
    labelText = L.MINIMAP_ICON_TEXT,
    descriptionText = L.MINIMAP_ICON_DESCRIPTION,
    get = function() return MinimapIcon:IsEnabled() end,
    set = function(value) MinimapIcon:SetEnabled(value) end
  })

  -- Auto junk frame.
  interface:AddOptionCard({
    labelText = L.AUTO_JUNK_FRAME_TEXT,
    descriptionText = L.AUTO_JUNK_FRAME_DESCRIPTION,
    get = function() return StateManager:GetGlobalState().autoJunkFrame end,
    set = function(value) StateManager:Dispatch(ActionCreators.Global.setAutoJunkFrame(value)) end
  })

  -- Auto lootable frame.
  interface:AddOptionCard({
    labelText = L.AUTO_LOOTABLE_FRAME_TEXT,
    descriptionText = L.AUTO_LOOTABLE_FRAME_DESCRIPTION,
    get = function() return StateManager:GetGlobalState().autoLootableFrame end,
    set = function(value) StateManager:Dispatch(ActionCreators.Global.setAutoLootableFrame(value)) end
  })

  -- Expendable items frame.
  do
    local function getState() return StateManager:GetGlobalState().expendableItemsFrame end
    local mergeAction = ActionCreators.Global.mergeExpendableItemsFrame

    local box = interface:AddActionCard({
      labelText = L.EXPENDABLE_ITEMS_FRAME_TEXT,
      descriptionText = L.EXPENDABLE_ITEMS_FRAME_DESCRIPTION:format(
        Colors.White(L.TYPES),
        Colors.White(L.QUALITIES)
      ),
      icon = Addon:GetAsset("trash-icon"),
      onLeftClick = function() ExpendableItemsFrame:Toggle() end,
      onRightClick = function()
        StateManager:Dispatch(ActionCreators.Global.points.expendableItemsFrame.reset())
      end,
      onUpdateTooltip = function(_, tooltip)
        TooltipUtils:SetText(tooltip, L.EXPENDABLE_ITEMS_FRAME_TEXT)
        TooltipUtils:AddLine(tooltip, Addon:SubjectDescription(L.LEFT_CLICK, L.TOGGLE))
        TooltipUtils:AddLine(tooltip, Addon:SubjectDescription(L.RIGHT_CLICK, L.RESET_POSITION))
      end
    }):AddSettingsBox()

    box:AddChoiceLine(
      L.AUTO_SHOW,
      {
        { value = "NEVER", text = L.NEVER, tooltipText = L.AUTO_SHOW_NEVER_TOOLTIP },
        { value = "LOOT_BAGS_FULL", text = L.LOOT_BAGS_FULL, tooltipText = L.AUTO_SHOW_LOOT_BAGS_FULL_TOOLTIP },
        { value = "LOOT_ALWAYS", text = L.LOOT_ALWAYS, tooltipText = L.AUTO_SHOW_LOOT_ALWAYS_TOOLTIP },
        { value = "ERROR_INVENTORY_FULL", text = L.ERROR_INVENTORY_FULL, tooltipText = L.AUTO_SHOW_ERROR_INVENTORY_FULL_TOOLTIP }
      },
      function() return getState().autoShow end,
      function(value) StateManager:Dispatch(mergeAction({ autoShow = value })) end
    )

    box:AddTypesLine(getState, mergeAction)
    box:AddQualitiesLine(getState, mergeAction)
  end

  -- Chat messages.
  interface:AddOptionCard({
    labelText = L.CHAT_MESSAGES_TEXT,
    descriptionText = L.CHAT_MESSAGES_DESCRIPTION,
    get = function() return StateManager:GetGlobalState().chatMessages.enabled end,
    set = function(value) StateManager:Dispatch(ActionCreators.Global.mergeChatMessages({ enabled = value })) end
  }):AddSettingsBox():AddChoiceLine(
    L.DETAIL,
    {
      { value = "REDUCED", text = L.REDUCED, tooltipText = L.CHAT_MESSAGES_REDUCED_TOOLTIP },
      { value = "VERBOSE", text = L.VERBOSE, tooltipText = L.CHAT_MESSAGES_VERBOSE_TOOLTIP }
    },
    function() return StateManager:GetGlobalState().chatMessages.detail end,
    function(value) StateManager:Dispatch(ActionCreators.Global.mergeChatMessages({ detail = value })) end
  )

  local bags = OptionsBuilder:AddGroup(container, L.BAGS)

  -- Bag item tooltips.
  bags:AddOptionCard({
    labelText = L.BAG_ITEM_TOOLTIPS_TEXT,
    descriptionText = L.BAG_ITEM_TOOLTIPS_DESCRIPTION,
    get = function() return StateManager:GetGlobalState().itemTooltips end,
    set = function(value) StateManager:Dispatch(ActionCreators.Global.setItemTooltips(value)) end
  })

  -- Bag item icons.
  bags:AddOptionCard({
    labelText = L.BAG_ITEM_ICONS_TEXT,
    descriptionText = L.BAG_ITEM_ICONS_DESCRIPTION,
    get = function() return StateManager:GetGlobalState().itemIcons end,
    set = function(value) StateManager:Dispatch(ActionCreators.Global.setItemIcons(value)) end
  }):AddSettingsBox():AddChoiceLine(
    L.SIZE,
    {
      { value = "SMALL", text = L.SMALL },
      { value = "LARGE", text = L.LARGE }
    },
    function() return StateManager:GetGlobalState().itemIconStyle end,
    function(value) StateManager:Dispatch(ActionCreators.Global.setItemIconStyle(value)) end
  )

  return panel
end
