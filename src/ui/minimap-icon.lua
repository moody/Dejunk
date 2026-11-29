local ADDON_NAME = ... ---@type string
local Addon = select(2, ...) ---@type Addon
local ActionCreators = Addon:GetModule("ActionCreators")
local B = Addon:GetModule("Blizzard")
local Colors = Addon:GetModule("Colors")
local Commands = Addon:GetModule("Commands")
local E = Addon:GetModule("Events")
local EventManager = Addon:GetModule("EventManager")
local JunkItemsCache = Addon:GetModule("JunkItemsCache")
local L = Addon:GetModule("Locale")
local LDB = Addon:GetLibrary("LDB") ---@type LibDataBroker-1.1
local LDBIcon = Addon:GetLibrary("LDBIcon") ---@type LibDBIcon-1.0
local StateManager = Addon:GetModule("StateManager")
local TickerManager = Addon:GetModule("TickerManager")
local Tooltip = Addon:GetModule("Tooltip")

--- @class MinimapIcon
local MinimapIcon = Addon:GetModule("MinimapIcon")

-- =============================================================================
-- Local Functions
-- =============================================================================

--- Ripped from LibDBIcon to keep tooltip positioning behavior consistent.
local function getAnchors(frame)
  local x, y = frame:GetCenter()
  if not x or not y then return "CENTER" end
  local parentWidth, parentHeight = B.Frames.UIParent:GetSize()
  local hhalf = (x > parentWidth * 2 / 3) and "RIGHT" or (x < parentWidth / 3) and "LEFT" or ""
  local vhalf = (y > parentHeight / 2) and "TOP" or "BOTTOM"
  return vhalf .. hhalf, frame, (vhalf == "TOP" and "BOTTOM" or "TOP") .. hhalf
end

--- @param frame Frame
local function onUpdateTooltip(frame)
  Tooltip:ClearLines()

  if B.Keys:IsAltDown() then
    local item = JunkItemsCache:GetNextDestroyableJunkItem()
    if item then
      Tooltip:SetBagItem(item.bag, item.slot)
      Tooltip:AddLine(" ")
      Tooltip:AddDoubleLine(L.RIGHT_CLICK, Colors.Red(L.DESTROY))
      Tooltip:Show()
      return
    end

    Tooltip:AddLine(Colors.White(L.NO_JUNK_ITEMS_TO_DESTROY))
    Tooltip:Show()
    return
  end

  Tooltip:AddDoubleLine(Colors.Blue(ADDON_NAME), Colors.Grey(Addon.VERSION))
  Tooltip:AddLine(" ")
  Tooltip:AddDoubleLine(
    Colors.Yellow(L.JUNK_ITEMS) .. " " .. JunkItemsCache:GetNumJunkItemsText(),
    B.Money:GetCoinText(JunkItemsCache:GetTotalJunkPrice())
  )
  Tooltip:AddLine(" ")
  Tooltip:AddDoubleLine(Colors.Gold(L.LEFT_CLICK), L.TOGGLE_MAIN_WINDOW)
  Tooltip:AddDoubleLine(Colors.Gold(L.RIGHT_CLICK), L.TOGGLE_JUNK_FRAME)
  Tooltip:AddDoubleLine(
    Colors.Gold(Addon:Concat("+", B.Strings.ALT_KEY_TEXT, L.RIGHT_CLICK)),
    Colors.Red(L.DESTROY_NEXT_ITEM)
  )
  Tooltip:Show()
end

-- =============================================================================
-- LibDBIcon
-- =============================================================================

EventManager:Once(E.StoreCreated, function()
  local object = LDB:NewDataObject(ADDON_NAME, {
    type = "data source",
    text = ADDON_NAME,
    icon = Addon:GetAsset("dejunk-icon"),

    OnClick = function(_, button)
      if button == "LeftButton" and not B.Keys:IsAltDown() then
        Commands.options()
      end

      if button == "RightButton" then
        if B.Keys:IsAltDown() then Commands.destroy() else Commands.junk() end
      end
    end,

    --- @param frame Frame|any
    OnEnter = function(frame)
      -- Tooltip will repeatedly call `UpdateTooltip()` on the frame when passed to `SetOwner()`.
      Tooltip:SetOwner(frame, "ANCHOR_NONE")
      Tooltip:SetPoint(getAnchors(frame))
      frame.UpdateTooltip = onUpdateTooltip
      frame:UpdateTooltip()
    end,

    OnLeave = function()
      Tooltip:Hide()
    end,
  })

  local debouncePatchMinimapIcon
  do
    local patchCache = {}
    local debounce = TickerManager:NewDebouncer(0.2, function()
      StateManager:GetStore():Dispatch(ActionCreators.Global.patchMinimapIcon(patchCache))
      for k in pairs(patchCache) do patchCache[k] = nil end
    end)

    --- Helper function to debounce a `PatchMinimapIcon` action.
    --- @param key string
    --- @param value any
    debouncePatchMinimapIcon = function(key, value)
      patchCache[key] = value
      debounce()
    end
  end

  -- When the minimap icon is being dragged, LibDBIcon sets `db.minimapPos` on every frame update.
  -- Therefore, we use a metatable to debounce changes.
  local db = setmetatable({}, {
    __index = function(t, k)
      return StateManager:GetGlobalState().minimapIcon[k]
    end,
    __newindex = function(t, k, v)
      debouncePatchMinimapIcon(k, v)
    end
  })

  LDBIcon:Register(ADDON_NAME, object, db)

  -- Listen for the `StateUpdated` event and refresh the icon.
  EventManager:On(E.StateUpdated, function()
    LDBIcon:Refresh(ADDON_NAME, db)
  end)

  --- Returns `true` if the minimap icon is visible.
  --- @return boolean
  function MinimapIcon:IsEnabled()
    return not StateManager:GetGlobalState().minimapIcon.hide
  end

  --- Sets the visibility of the minimap icon.
  --- @param enabled boolean
  function MinimapIcon:SetEnabled(enabled)
    StateManager:GetStore():Dispatch(ActionCreators.Global.patchMinimapIcon({ hide = not enabled }))
  end
end)
