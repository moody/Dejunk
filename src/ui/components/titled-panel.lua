local Addon = select(2, ...) ---@type Addon
local B = Addon:GetModule("Blizzard")
local Colors = Addon:GetModule("Colors")
local Widgets = Addon:GetModule("Widgets")

--- @class ComponentFactory
local ComponentFactory = Addon:GetModule("ComponentFactory")

-- =============================================================================
-- LuaCATS Annotations
-- =============================================================================

--- @class TitledPanelComponentOptions
--- @field titleText string
--- @field titleJustify? "LEFT" | "CENTER" | "RIGHT" Defaults to `CENTER`.
--- @field onUpdateTooltip? fun(self: FrameWidget, tooltip: GameTooltip) Shown while hovering the title bar.
--- @field onClick? fun(button: string) Called when the title bar is clicked with the left or right button.

--- @class TitledPanelFooterOptions
--- @field text string
--- @field fontObject? Font Defaults to `B.FontObjects.Normal`.
--- @field color? Color Defaults to `Colors.White`.

-- =============================================================================
-- ComponentFactory - TitledPanel
-- =============================================================================

--- Creates a bordered panel with a title bar.
--- @param options TitledPanelComponentOptions
--- @return TitledPanelComponent root
function ComponentFactory:TitledPanel(options)
  --- @class TitledPanelComponent : WaffleFlexComponent
  --- @field TitleBar WaffleFlexComponent
  --- @field Content WaffleFlexComponent Fills the panel below the title bar, inset by `Widgets:Padding()`.
  local root = Addon.Waffle:Flex({
    direction = "COLUMN",

    defaultFrameFactory = function(parent)
      return Widgets:Frame({ parent = parent, backdrop = false, clipChildren = false })
    end,

    frameFactory = function(parent)
      return Widgets:Frame({ parent = parent })
    end
  })

  root.TitleBar = root:AddRow({
    height = "AUTO",
    frameFactory = function(parent)
      local frame = Widgets:Frame({
        parent = parent,
        frameType = "Button",
        onUpdateTooltip = options.onUpdateTooltip
      })
      frame:SetBackdropColor(Colors.DarkGrey:GetRGB())

      if options.onClick then
        frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        frame:SetScript("OnClick", function(_, button) options.onClick(button) end)
      end

      return frame
    end
  })

  local titleBarText = root.TitleBar:AddChild({
    height = "AUTO",
    margin = Widgets:Padding(),

    --- @param parent Frame
    frameFactory = function(parent)
      local fontString = parent:CreateFontString(nil, "ARTWORK", B.FontObjects.Normal:GetName())
      fontString:SetJustifyH(options.titleJustify or "CENTER")
      fontString:SetWordWrap(false)
      fontString:SetText(options.titleText)
      return fontString
    end,

    --- @param fontString FontString
    --- @param width number
    onMeasure = function(fontString, width)
      return width, fontString:GetStringHeight()
    end
  })

  root.Content = root:AddColumn({ padding = Widgets:Padding() })

  --- Sets the title text.
  --- @param text string
  function root:SetTitleText(text)
    titleBarText:WhenFrameReady(function(fontString)
      fontString:SetText(text)
    end)
  end

  --- Adds a bar below the content with a centered line of text. Call it after the content is built.
  --- @param footerOptions TitledPanelFooterOptions
  --- @return TextComponent text
  function root:AddFooter(footerOptions)
    local footer = self:AddRow({
      height = "AUTO",
      padding = Widgets:Padding(),
      frameFactory = function(parent)
        local frame = Widgets:Frame({ parent = parent })
        frame:SetBackdropColor(Colors.DarkGrey:GetRGB())
        return frame
      end
    })

    return footer:AttachComponent(ComponentFactory:Text({
      text = footerOptions.text,
      fontObject = footerOptions.fontObject,
      color = footerOptions.color,
      justifyH = "CENTER"
    }))
  end

  return root
end
