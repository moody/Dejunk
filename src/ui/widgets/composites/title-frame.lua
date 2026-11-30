local ADDON_NAME = ... ---@type string
local Addon = select(2, ...) ---@type Addon
local B = Addon:GetModule("Blizzard")
local Colors = Addon:GetModule("Colors")

--- @class Widgets
local Widgets = Addon:GetModule("Widgets")

-- =============================================================================
-- LuaCATS Annotations
-- =============================================================================

--- @class TitleFrameWidgetOptions : FrameWidgetOptions
--- @field titleText? string
--- @field titleTemplate? string
--- @field titleJustify? "LEFT" | "RIGHT" | "CENTER"

-- =============================================================================
-- Widgets - Title Frame
-- =============================================================================

--- Creates a basic frame with title text.
--- @param options TitleFrameWidgetOptions
--- @return TitleFrameWidget frame
function Widgets:TitleFrame(options)
  -- Defaults.
  options.name = options.name or Widgets:GetUniqueName("TitleFrame")
  options.frameType = "Frame"
  options.titleText = options.titleText or ADDON_NAME
  options.titleTemplate = options.titleTemplate or B.FontObjects.Normal:GetName()
  options.titleJustify = options.titleJustify or "CENTER"

  local onUpdateTooltip = options.onUpdateTooltip
  options.onUpdateTooltip = nil

  --- @class TitleFrameWidget : FrameWidget
  local frame = self:Frame(options)

  -- Title button.
  frame.titleButton = self:Frame({
    name = "$parent_TitleBackground",
    frameType = "Button",
    parent = frame,
    points = { { "TOPLEFT" }, { "TOPRIGHT" } },
    onUpdateTooltip = onUpdateTooltip
  })
  frame.titleButton:SetBackdropColor(Colors.DarkGrey:GetRGB())
  frame.titleButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")

  -- Title text.
  frame.title = frame.titleButton:CreateFontString("$parent_Title", "ARTWORK", options.titleTemplate)
  frame.title:SetText(Colors.White(options.titleText))
  frame.title:SetPoint("LEFT", self:Padding(), 0)
  frame.title:SetPoint("RIGHT", -self:Padding(), 0)
  frame.title:SetJustifyH(options.titleJustify)
  frame.title:SetWordWrap(false)

  frame.titleButton:SetFontString(frame.title)
  frame.titleButton:SetHeight(frame.title:GetStringHeight() + self:Padding(2))

  return frame
end
