local Addon = select(2, ...) ---@type Addon
local B = Addon:GetModule("Blizzard")
local E = Addon:GetModule("Events")
local EventManager = Addon:GetModule("EventManager")

--- @class Popup
local Popup = Addon:GetModule("Popup")

Popup.keys = {}

-- ============================================================================
-- LuaCATS Annotations
-- ============================================================================

--- @class PopupConfirmOptions
--- @field text? string
--- @field alert? boolean Shows a warning icon.
--- @field onAccept? fun(self: table)
--- @field onCancel? fun(self: table)
--- @field onShow? fun(self: table)
--- @field onHide? fun(self: table)

--- @class PopupGetIntegerOptions : PopupConfirmOptions
--- @field initialValue? string | number
--- @field onAccept? fun(self: table, value: integer)

--- @class PopupGetStringOptions : PopupConfirmOptions
--- @field initialValue? string
--- @field onAccept? fun(self: table, value: string)

-- ============================================================================
-- Events
-- ============================================================================

local function handlePopup(popup)
  if popup and popup:IsShown() and Popup.keys[popup.which] then
    popup:Hide()
  end
end

EventManager:On(E.StateUpdated, function()
  B.Popup:ForEachShown(handlePopup)
end)

-- ============================================================================
-- Local Functions
-- ============================================================================

local function registerPopup(popupKey, popup)
  Popup.keys[popupKey] = true
  B.Popup:Register(popupKey, popup)
  return popupKey, popup
end

--- Registers a single-edit-box popup and returns a `show(options)` function
--- that wires it up. `parse(text)` both validates the edit box's text (`nil`
--- means invalid, disabling button1) and transforms it into the value handed
--- to `options.onAccept`.
--- @param popupKey string
--- @param parse fun(text: string): any
--- @return fun(options: table)
local function newTextInputPopup(popupKey, parse)
  local popupKey, popup = registerPopup(popupKey, {
    button1 = B.Strings.ACCEPT_TEXT,
    button2 = B.Strings.CANCEL_TEXT,
    timeout = 0,
    exclusive = 1,
    whileDead = 1,
    hideOnEscape = 1,
    hasEditBox = true,
    EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
    EditBoxOnTextChanged = function(self)
      B.Popup:GetButton1(self:GetParent()):SetEnabled(parse(self:GetText()) ~= nil)
    end,
  })

  return function(options)
    popup.text = options.text

    popup.EditBoxOnEnterPressed = function(self)
      local parent = self:GetParent()
      if B.Popup:GetButton1(parent):IsEnabled() then
        if options.onAccept then options.onAccept(self, parse(self:GetText())) end
        parent:Hide()
      end
    end

    popup.OnAccept = function(self)
      if options.onAccept then
        options.onAccept(self, parse(B.Popup:GetEditBox(self):GetText()))
      end
    end
    popup.OnCancel = options.onCancel

    popup.OnShow = function(self)
      local editBox = B.Popup:GetEditBox(self)
      editBox:SetText(options.initialValue or "")
      editBox:HighlightText()
      editBox:SetCursorPosition(editBox:GetNumLetters())
      B.Popup:GetButton1(self):SetEnabled(parse(editBox:GetText()) ~= nil)
      if options.onShow then options.onShow(self) end
    end
    popup.OnHide = options.onHide

    B.Popup:Show(popupKey)
  end
end

-- ============================================================================
-- Popup
-- ============================================================================

-- Popup:Confirm()
do
  local popupKey, popup = registerPopup("DEJUNK_CONFIRM_POPUP", {
    button1 = B.Strings.YES_TEXT,
    button2 = B.Strings.NO_TEXT,
    timeout = 0,
    exclusive = 1,
    whileDead = 1,
    hideOnEscape = 1,
  })

  --- Shows a plain yes/no confirmation popup.
  --- @param options PopupConfirmOptions
  function Popup:Confirm(options)
    popup.text = options.text
    popup.showAlert = options.alert
    popup.OnAccept = options.onAccept
    popup.OnCancel = options.onCancel
    popup.OnShow = options.onShow
    popup.OnHide = options.onHide

    B.Popup:Show(popupKey)
  end
end

-- Popup:GetInteger()
do
  local show = newTextInputPopup("DEJUNK_GET_INTEGER_POPUP", function(value)
    local value = tonumber(value or "", 10)
    local isInt = type(value) == "number" and value == math.floor(value)
    return isInt and math.floor(value) or nil
  end)

  --- Shows a popup requiring a valid integer input.
  --- @param options PopupGetIntegerOptions
  function Popup:GetInteger(options)
    show(options)
  end
end

-- Popup:GetString()
do
  local show = newTextInputPopup("DEJUNK_GET_STRING_POPUP", function(value)
    value = (value or ""):trim()
    if value == "" then return nil end
    return value
  end)

  --- Shows a popup requiring a non-empty text input.
  --- @param options PopupGetStringOptions
  function Popup:GetString(options)
    show(options)
  end
end
