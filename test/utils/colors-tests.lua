--- @diagnostic disable: undefined-global, missing-fields

local Harness = require("test/harness")
local Matchers = require("test/matchers")
local Mocks = require("test/mocks")

-- ============================================================================
-- Setup
-- ============================================================================

--- Returns a game color with the given bytes (0 to 255) and normalized RGBA values (0 to 1).
--- @param bytes integer[] Red, green, and blue.
--- @param rgba number[] Red, green, blue, and alpha.
--- @return table
local function createGameColor(bytes, rgba)
  return {
    GetRGBAsBytes = function() return unpack(bytes) end,
    GetRGBA = function() return unpack(rgba) end
  }
end

local WHITE = createGameColor({ 255, 255, 255 }, { 1, 1, 1, 1 })
local RED = createGameColor({ 255, 0, 0 }, { 1, 0, 0, 1 })
local GREEN = createGameColor({ 0, 255, 0 }, { 0, 1, 0, 1 })
local HALF_GREEN = createGameColor({ 0, 255, 0 }, { 0, 1, 0, 0.5 })

--- @class TestColorsOptions
--- @field gameColors? table<string, table> What `B.Color:FromHex()` returns for each hex. Any other hex gives white.
--- @field qualityColors? { quality: integer, hex: string }[] What `B.Color:ForEachQualityColor()` reports.
--- @field qualities? table<string, integer> The `B.Qualities` values, by name.

--- Returns `Colors` from a new context. `B.Color:Wrap()` wraps the text as `|c<hex>text|r`, as the game does.
--- @param options? TestColorsOptions
--- @return Colors Colors
local function setupContext(options)
  options = options or {}

  local Context = Harness:NewContext()

  local Color = {}
  local ColorSpy = Mocks:CreateSpy(Color)
  ColorSpy:Stub("FromHex"):Invokes(function(_, hex) return (options.gameColors or {})[hex] or WHITE end)
  ColorSpy:Stub("Wrap"):Invokes(function(_, text, hex) return "|c" .. hex .. text .. "|r" end)
  ColorSpy:Stub("ForEachQualityColor"):Invokes(function(_, callback)
    for _, entry in ipairs(options.qualityColors or {}) do callback(entry.quality, entry.hex) end
  end)

  Context:SetModule("Blizzard", { Color = Color, Qualities = options.qualities or {} })
  Context:Load("src/utils/colors.lua")

  return Context:GetModule("Colors")
end

-- ============================================================================
-- Tests - Colors:Strip()
-- ============================================================================

-- Test: removes the color codes from text.
do
  local Colors = setupContext()
  assert(Colors:Strip("|cffff0000red|r and |cff00ff00green|r") == "red and green")
end

-- Test: returns text without color codes unchanged.
do
  local Colors = setupContext()
  assert(Colors:Strip("plain text") == "plain text")
end

-- Test: returns an empty string for no text.
do
  local Colors = setupContext()
  assert(Colors:Strip() == "")
end

-- ============================================================================
-- Tests - Color call
-- ============================================================================

-- Test: wraps the text in the color's opaque hex.
do
  local Colors = setupContext({
    qualityColors = { { quality = 7, hex = "RED" } },
    gameColors = { RED = RED }
  })

  assert(Colors.ByQuality[7]("TEXT") == "|cffff0000TEXT|r")
end

-- Test: wraps the text in the hex with the given alpha.
do
  local Colors = setupContext()
  assert(Colors.White("TEXT", 0) == "|c00ffffffTEXT|r")
end

-- Test: wraps an empty string for no text.
do
  local Colors = setupContext()
  assert(Colors.White(nil) == "|cffffffff|r")
end

-- ============================================================================
-- Tests - Color:GetHex()
-- ============================================================================

-- Test: returns the color's opaque hex by default.
do
  local Colors = setupContext({
    qualityColors = { { quality = 7, hex = "RED" } },
    gameColors = { RED = RED }
  })

  assert(Colors.ByQuality[7]:GetHex() == "ffff0000")
end

-- Test: returns the hex with the given alpha.
do
  local Colors = setupContext()
  assert(Colors.White:GetHex(0) == "00ffffff")
end

-- ============================================================================
-- Tests - Color:GetRGBA()
-- ============================================================================

-- Test: returns the color's own alpha when none is given.
do
  local Colors = setupContext({
    qualityColors = { { quality = 7, hex = "HALF_GREEN" } },
    gameColors = { HALF_GREEN = HALF_GREEN }
  })

  assert(Matchers:IsDeepEqual({ Colors.ByQuality[7]:GetRGBA() }, { 0, 1, 0, 0.5 }))
end

-- Test: returns the given alpha in place of the color's own, including 0.
do
  local Colors = setupContext({
    qualityColors = { { quality = 7, hex = "HALF_GREEN" } },
    gameColors = { HALF_GREEN = HALF_GREEN }
  })

  assert(Matchers:IsDeepEqual({ Colors.ByQuality[7]:GetRGBA(0.25) }, { 0, 1, 0, 0.25 }))
  assert(Matchers:IsDeepEqual({ Colors.ByQuality[7]:GetRGBA(0) }, { 0, 1, 0, 0 }))
end

-- ============================================================================
-- Tests - Colors.ByQuality
-- ============================================================================

-- Test: has a color for each reported quality, and the named quality colors match their values.
do
  local Colors = setupContext({
    qualityColors = { { quality = 7, hex = "RED" }, { quality = 9, hex = "GREEN" } },
    gameColors = { RED = RED, GREEN = GREEN },
    qualities = { Poor = 7, Epic = 9 }
  })

  assert(Colors.ByQuality[7]:GetHex() == "ffff0000")
  assert(Colors.ByQuality[9]:GetHex() == "ff00ff00")
  assert(Colors.ByQuality[8] == nil)

  assert(Colors.QualityPoor == Colors.ByQuality[7])
  assert(Colors.QualityEpic == Colors.ByQuality[9])
  assert(Colors.QualityRare == nil)
end

print("All assertions passed.")
