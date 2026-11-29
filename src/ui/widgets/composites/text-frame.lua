local Addon = select(2, ...) ---@type Addon
local B = Addon:GetModule("Blizzard")
local L = Addon:GetModule("Locale")
local TooltipUtils = Addon:GetModule("TooltipUtils")

--- @class Widgets
local Widgets = Addon:GetModule("Widgets")

-- =============================================================================
-- LuaCATS Annotations
-- =============================================================================

--- @class TextFrameWidgetOptions : ScrollableTitleFrameWidgetOptions

-- =============================================================================
-- Widgets - Text Frame
-- =============================================================================

--- Creates a `ScrollableTitleFrame` with a multiline edit box.
--- @param options TextFrameWidgetOptions
--- @return TextFrameWidget frame
function Widgets:TextFrame(options)
  -- Defaults.
  options.name = Addon:IfNil(options.name, Widgets:GetUniqueName("TextFrame"))
  options.titleTemplate = nil
  options.titleJustify = "CENTER"

  options.onUpdateTooltip = function(self, tooltip)
    TooltipUtils:SetText(tooltip, options.titleText)
    TooltipUtils:AddLine(tooltip, options.descriptionText)
    TooltipUtils:AddBlankLine(tooltip)
    TooltipUtils:AddDoubleLine(tooltip, L.LEFT_CLICK, L.SELECT_ALL)
    TooltipUtils:AddDoubleLine(tooltip, L.RIGHT_CLICK, L.CLEAR)
  end

  --- @class TextFrameWidget : ScrollableTitleFrameWidget
  local frame = Widgets:ScrollableTitleFrame(options)

  -- Title button.
  frame.titleButton:SetScript("OnClick", function(_, button)
    -- Select all.
    if button == "LeftButton" then
      frame.editBox:SetFocus()
      frame.editBox:HighlightText()
      frame.editBox:SetCursorPosition(frame.editBox:GetNumLetters())
    end
    -- Clear.
    if button == "RightButton" then
      frame.editBox:SetText("")
      frame.editBox:ClearFocus()
    end
  end)

  --- Edit box.
  --- @type FrameWidget | EditBox
  frame.editBox = Widgets:Frame({
    name = "$parent_EditBox",
    frameType = "EditBox",
    parent = frame.scrollFrame,
    backdrop = false,
    clipChildren = false
  })
  frame.editBox:SetFontObject(B.FontObjects.Normal)
  frame.editBox:SetTextColor(1, 1, 1)
  frame.editBox:SetAutoFocus(false)
  frame.editBox:SetMultiLine(true)
  frame.editBox:SetCountInvisibleLetters(true)

  ScrollingEdit_OnCursorChanged(frame.editBox, 0, 0, 0, 0)
  frame.editBox:SetScript("OnCursorChanged", ScrollingEdit_OnCursorChanged)

  frame.editBox:SetScript("OnEscapePressed", function(self)
    frame.editBox:ClearFocus()
    frame.editBox:HighlightText(0, 0)
  end)

  frame.editBox:SetScript("OnTextChanged", function(self)
    ScrollingEdit_OnTextChanged(self, frame.scrollFrame)
  end)

  frame.editBox:SetScript("OnUpdate", function(self, elapsed)
    ScrollingEdit_OnUpdate(self, elapsed, frame.scrollFrame)
    frame.slider:SetValue(frame.scrollFrame:GetVerticalScroll())
  end)

  -- Scroll frame.
  frame.scrollFrame:SetScrollChild(frame.editBox)
  frame.scrollFrame:SetScript("OnMouseDown", function(self)
    frame.editBox:SetFocus()
    frame.editBox:HighlightText(0, 0)
    frame.editBox:SetCursorPosition(frame.editBox:GetNumLetters())
  end)

  return frame
end
