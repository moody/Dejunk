local ADDON_NAME = ... ---@type string
local Addon = select(2, ...) ---@type Addon
local B = Addon:GetModule("Blizzard")
local Colors = Addon:GetModule("Colors")
local TickerManager = Addon:GetModule("TickerManager")
local Widgets = Addon:GetModule("Widgets")

--- @class ComponentFactory
local ComponentFactory = Addon:GetModule("ComponentFactory")

-- =============================================================================
-- LuaCATS Annotations
-- =============================================================================

--- @class WindowComponentOptions
--- @field name string Used for the frame's name, gets prefixed with `Dejunk_`.
--- @field width integer
--- @field height integer
--- @field titleText string
--- @field isSpecialFrame? boolean Closes when Escape is pressed. Defaults to `true`.
--- @field frameStrata? FrameStrata Defaults to `HIGH`.
--- @field getPoint fun(): table Returns the point to apply.
--- @field setPoint fun(point: table) Called with the point to save after dragging.
--- @field onResetPoint fun() Called on Shift+Right-Click to reset the window's position.
--- @field refresh? fun() Called repeatedly while the window is visible.
--- @field onHide? fun() Called every time the window hides.

-- =============================================================================
-- ComponentFactory - Window
-- =============================================================================

--- Creates a draggable floating window with a title bar, addon icon, and close button.
--- Position is persisted and resettable with Shift+Right-Click.
--- @param options WindowComponentOptions
--- @return WindowComponent root
function ComponentFactory:Window(options)
  local root

  --- @class WindowComponent : WaffleFlexComponent
  --- @field TitleRow WaffleFlexComponent
  --- @field TitleNameRow WaffleFlexComponent
  --- @field TitleIcon WaffleFlexComponent
  --- @field TitleText TextComponent
  --- @field CloseButton WaffleFlexComponent
  root = Addon.Waffle:Flex({
    width = options.width,
    height = options.height,
    direction = "COLUMN",
    visibility = "GONE",

    defaultFrameFactory = function(parent)
      return Widgets:Frame({ parent = parent, backdrop = false, clipChildren = false })
    end,

    frameFactory = function(parent)
      local frame = Widgets:Frame({
        name = ADDON_NAME .. "_" .. options.name,
        enableClickHandling = true,
        enableDragging = true,
        frameStrata = options.frameStrata or "HIGH"
      })

      frame:SetClickHandler("RightButton", "SHIFT", options.onResetPoint)

      Widgets:ConfigureForPointSync({
        frame = frame,
        getPoint = options.getPoint,
        setPoint = options.setPoint
      })

      if options.isSpecialFrame ~= false then
        B.Utils:RegisterSpecialFrame(frame:GetName())
      end

      frame:Hide()
      frame:HookScript("OnHide", function()
        root:SetVisibility("GONE")
        if options.onHide then options.onHide() end
      end)

      -- Bind the refresh callback to the root frame, if given.
      if options.refresh then
        TickerManager:NewTicker(1 / 30, options.refresh):BindFrame(frame)
      end

      return frame
    end
  })

  root.TitleRow = root:AddRow({
    height = 32,
    paddingLeft = Widgets:Padding(),
    frameFactory = function(parent)
      local frame = Widgets:Frame({ parent = parent })
      frame:SetBackdropColor(Colors.DarkGrey:GetRGB())
      return frame
    end
  })

  root.TitleNameRow = root.TitleRow:AddRow({ gap = Widgets:Padding(0.5), align = "CENTER" })

  root.TitleIcon = root.TitleNameRow:AddChild({
    width = 22,
    height = 22,
    shrink = 0,

    --- @param parent Frame
    frameFactory = function(parent)
      local texture = parent:CreateTexture("$parent_TitleIcon", "ARTWORK")
      texture:SetTexture(Addon:GetAsset("dejunk-icon"))
      return texture
    end
  })

  root.TitleText = root.TitleNameRow:AttachComponent(ComponentFactory:Text({
    text = options.titleText,
    fontObject = B.FontObjects.Large,
    wordWrap = false
  }))

  root.CloseButton = root.TitleRow:AttachComponent(
    ComponentFactory:IconButton({
      name = "$parent_CloseButton",
      icon = Addon:GetAsset("x-icon"),
      iconSize = 14,
      highlightColor = Colors.Red,
      onClick = function()
        root:SetVisibility("GONE")
        root:Layout()
      end
    })
  )

  return root
end
