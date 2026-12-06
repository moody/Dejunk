--- @diagnostic disable: undefined-global, missing-fields

local Harness = require("test/harness")
local Matchers = require("test/matchers")
local Mocks = require("test/mocks")

-- ============================================================================
-- Setup
-- ============================================================================

--- Returns `TooltipUtils` and a spy that records the calls on the tooltip it is given. Each color returns its own
--- RGB values.
--- @return TooltipUtils TooltipUtils
--- @return MockSpy TooltipSpy
--- @return table tooltip
local function setupContext()
  local Context = Harness:NewContext()

  Context:SetModule("Colors", {
    Blue = { GetRGB = function() return 0.1, 0.2, 0.3 end },
    Gold = { GetRGB = function() return 0.4, 0.5, 0.6 end },
    White = { GetRGB = function() return 0.7, 0.8, 0.9 end }
  })

  Context:Load("src/ui/tooltip-utils.lua")

  local tooltip = {}
  local TooltipSpy = Mocks:CreateSpy(tooltip)
  TooltipSpy:Stub("SetText")
  TooltipSpy:Stub("AddLine")
  TooltipSpy:Stub("AddDoubleLine")

  return Context:GetModule("TooltipUtils"), TooltipSpy, tooltip
end

-- ============================================================================
-- Tests - TooltipUtils:SetText()
-- ============================================================================

-- Test: sets the text in white.
do
  local TooltipUtils, TooltipSpy, tooltip = setupContext()
  TooltipUtils:SetText(tooltip, "TEXT")
  assert(Matchers:IsDeepEqual(TooltipSpy.calls, { { "SetText", "TEXT", 0.7, 0.8, 0.9 } }))
end

-- ============================================================================
-- Tests - TooltipUtils:AddLine()
-- ============================================================================

-- Test: adds a wrapping line in gold.
do
  local TooltipUtils, TooltipSpy, tooltip = setupContext()
  TooltipUtils:AddLine(tooltip, "TEXT")
  assert(Matchers:IsDeepEqual(TooltipSpy.calls, { { "AddLine", "TEXT", 0.4, 0.5, 0.6, true } }))
end

-- ============================================================================
-- Tests - TooltipUtils:AddDoubleLine()
-- ============================================================================

-- Test: adds the left text in blue and the right text in white.
do
  local TooltipUtils, TooltipSpy, tooltip = setupContext()
  TooltipUtils:AddDoubleLine(tooltip, "LEFT", "RIGHT")
  assert(Matchers:IsDeepEqual(TooltipSpy.calls, {
    { "AddDoubleLine", "LEFT", "RIGHT", 0.1, 0.2, 0.3, 0.7, 0.8, 0.9 }
  }))
end

-- ============================================================================
-- Tests - TooltipUtils:AddBlankLine()
-- ============================================================================

-- Test: adds a line with a single space.
do
  local TooltipUtils, TooltipSpy, tooltip = setupContext()
  TooltipUtils:AddBlankLine(tooltip)
  assert(Matchers:IsDeepEqual(TooltipSpy.calls, { { "AddLine", " " } }))
end
