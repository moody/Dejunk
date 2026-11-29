local Addon = select(2, ...) ---@type Addon
local B = Addon:GetModule("Blizzard")

--- @class Colors
local Colors = Addon:GetModule("Colors")

-- =============================================================================
-- Local Functions
-- =============================================================================

--- Creates a color from the given AARRGGBB hex string.
--- @param hex string AARRGGBB
--- @return Color
local function createColor(hex)
  --- @type colorRGBA
  local color = CreateColorFromHexString(hex)

  --- @class Color
  --- @overload fun(text: string | number): string
  local wrapper = setmetatable({}, {
    __call = function(self, text, alpha)
      alpha = (alpha or 1) * 255
      local _hex = ("%.2x%.2x%.2x%.2x"):format(alpha, color:GetRGBAsBytes())
      return WrapTextInColorCode(text or "", _hex)
    end
  })

  --- Returns the color's normalized RGB values.
  --- @return number r, number g, number b
  function wrapper:GetRGB()
    return color:GetRGB()
  end

  --- Returns the color's normalized RGBA values.
  --- @param alpha? number normalized alpha (optional override)
  --- @return number r, number g, number b, number? a
  function wrapper:GetRGBA(alpha)
    local r, g, b, a = color:GetRGBA()
    return r, g, b, alpha or a
  end

  --- Returns the color as an AARRGGBB hex string.
  --- @param alpha number normalized alpha
  --- @return string hex
  function wrapper:GetHex(alpha)
    alpha = (alpha or 1) * 255
    return ("%.2x%.2x%.2x%.2x"):format(alpha, color:GetRGBAsBytes())
  end

  --- @cast wrapper Color
  return wrapper
end

-- =============================================================================
-- Colors
-- =============================================================================

Colors.Backdrop = createColor("FF121212")
Colors.Black = createColor("FF000000")
Colors.Blue = createColor("FF4FAFE3")
Colors.DarkGrey = createColor("FF1E1E1E")
Colors.Gold = createColor("FFFFD100")
Colors.Green = createColor("FF4FE34F")
Colors.Grey = createColor("FF9D9D9D")
Colors.Pink = createColor("FFDD75DD")
Colors.Red = createColor("FFE34F4F")
Colors.White = createColor("FFFFFFFF")
Colors.Yellow = createColor("FFE3E34F")

--- Returns `text` with color codes removed.
--- @param text? any
--- @return string
function Colors:Strip(text)
  return (tostring(text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

-- =============================================================================
-- Colors - Item Quality
-- =============================================================================

--- Item quality colors, indexed by the quality value.
--- @type table<integer, Color>
Colors.ByQuality = {}

B.Color:ForEachQualityColor(function(quality, hex)
  Colors.ByQuality[quality] = createColor(hex)
end)

Colors.QualityPoor = Colors.ByQuality[B.Qualities.Poor]
Colors.QualityCommon = Colors.ByQuality[B.Qualities.Common]
Colors.QualityUncommon = Colors.ByQuality[B.Qualities.Uncommon]
Colors.QualityRare = Colors.ByQuality[B.Qualities.Rare]
Colors.QualityEpic = Colors.ByQuality[B.Qualities.Epic]
