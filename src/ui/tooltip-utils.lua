local Addon = select(2, ...) ---@type Addon
local Colors = Addon:GetModule("Colors")

--- @class TooltipUtils
local TooltipUtils = Addon:GetModule("TooltipUtils")

--- Sets the title text of the tooltip. The text is `Colors.White` unless color-wrapped.
--- @param tooltip GameTooltip
--- @param text string
function TooltipUtils:SetText(tooltip, text)
  tooltip:SetText(text, Colors.White:GetRGB())
end

--- Adds a wrapping line to the tooltip. The text is `Colors.Gold` unless color-wrapped.
--- @param tooltip GameTooltip
--- @param text string
function TooltipUtils:AddLine(tooltip, text)
  local r, g, b = Colors.Gold:GetRGB()
  tooltip:AddLine(text, r, g, b, true)
end

--- Adds a line with a left and a right text. The left text is `Colors.Blue` and the right text is `Colors.White`
--- unless color-wrapped.
--- @param tooltip GameTooltip
--- @param leftText string
--- @param rightText string
function TooltipUtils:AddDoubleLine(tooltip, leftText, rightText)
  local leftR, leftG, leftB = Colors.Blue:GetRGB()
  local rightR, rightG, rightB = Colors.White:GetRGB()
  tooltip:AddDoubleLine(leftText, rightText, leftR, leftG, leftB, rightR, rightG, rightB)
end

--- Adds an empty line to the tooltip.
--- @param tooltip GameTooltip
function TooltipUtils:AddBlankLine(tooltip)
  tooltip:AddLine(" ")
end
