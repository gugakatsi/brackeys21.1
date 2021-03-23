local EDITOR_MENU = {}

EDITOR_MENU.background_sprite = love.graphics.newImage('assets/background-menu.png')
EDITOR_MENU.background_sprite = {}

EDITOR_MENU.item_menu = {
  [1] = {
    title = 'Impulsive',
    onPress = {},
    active = false,
  },
  [2] = {
    title = 'Linear',
    onPress = {},
    active = false,
  },
  [3] = {
    title = 'Swing',
    onPress = {},
    active = false,
  },
  [4] = {
    title = 'Color',
    onPress = {},
    active = false,
  },
  [5] = {
    title = 'Portal',
    onPress = {},
    active = false,
  },
  [6] = {
    title = 'Barricade',
    onPress = {},
    active = false,
  },
}

EDITOR_MENU.side_menu = {
  [1] = {
    title = 'rotate object',
    onPress = {},
    active = false,
  },
  [2] = {
    title = 'place object',
    onPress = {},
    active = false,
  },
  [3] = {
    title = 'delete object',
    onPress = {},
    active = false,
  },
  [4] = {
    title = 'play test',
    onPress = {},
    active = false,
  },
}

EDITOR_MENU.top_menu = {}

function EDITOR_MENU.load()
end

function EDITOR_MENU.update(dt)
end

function EDITOR_MENU.draw()
  EDITOR_MENU.drawItemHintButtons(EDITOR_MENU.item_menu)
  EDITOR_MENU.drawSideHintButtons(EDITOR_MENU.side_menu)
end

function EDITOR_MENU.onKeyboardPress(key)
end

EDITOR_MENU.drawSideHintButtons = function(hint_buttons)
  love.graphics.setFont(default_font)
  for index, button in pairs(hint_buttons) do
    -- rect
    love.graphics.setColor(1, 1, 1, 0.97)
    love.graphics.rectangle(
      'fill',
      love.graphics.getWidth() - 132,
      100 + (index - 1) * 100,
      84,
      84
    )
    -- icon TODO

    -- text
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.print(
      button.title,
      love.graphics.getWidth() - 116,
      166 + (index - 1) * 100 - 6
    )
  end
  --
  love.graphics.setColor(255, 255, 255, 255)
end

EDITOR_MENU.drawItemHintButtons = function(hint_buttons)
  love.graphics.setFont(default_font)
  local row = 1
  local alt_index = 1
  for index, button in pairs(hint_buttons) do
    -- rect
    love.graphics.setColor(1, 1, 1, 0.97)
    love.graphics.rectangle(
      'fill',
      48 + (row - 1) * 100,
      100 + (alt_index - 1) * 100,
      84,
      84
    )
    -- icon TODO

    -- text
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.print(
      button.title,
      56 + (row - 1) * 100,
      166 + (alt_index - 1) * 100 - 6
    )
    -- alt index
    alt_index = alt_index + 1
    -- row
    if index%3 == 0 then
      row = row + 1
      alt_index = 1
    end
  end
  --
  love.graphics.setColor(255, 255, 255, 255)
end

return EDITOR_MENU
