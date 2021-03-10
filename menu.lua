local MENU = {}

MENU.background_sprite = love.graphics.newImage('assets/background-menu.png')
MENU.font = {}

MENU.current_button = 0
MENU.menu_buttons = {
  {
    title = 'play',
    onPress = {},
    active = true,
    margin_right = 150
  },
  {
    title = 'settings',
    onPress = {},
    active = false,
    margin_right = 400
  },
  {
    title = 'quit',
    onPress = {},
    active = false,
    margin_right = 120
  }
}

-- dynamic
MENU.running_text_titles = {
  {
    title = "This game is minimal",
    x = 0,
    y = love.graphics.getHeight() - 56
  },
  {
    title = "Colorful toys are wonderful things",
    x = 400,
    y = love.graphics.getHeight() - 56
  }
}
MENU.running_text_index = 1


function MENU.load()
end

function MENU.update(dt)
  for index, title_object in pairs(MENU.running_text_titles) do
    title_object.x = (title_object.x + 30 * dt) % love.graphics.getWidth()
  end
end

function MENU.draw()
  -- background
  love.graphics.draw(
    MENU.background_sprite,
    0,
    0,
    0
  )
  -- guis
  for index, button in pairs(MENU.menu_buttons) do
    love.graphics.setColor(1, 1, 1, 0.7)
    if button.active then love.graphics.setColor(1, 1, 1, 1) end

    -- shape
    love.graphics.rectangle(
      'fill',
      100 * (index - 1) + button.margin_right,
      225,
      120,
      70
    )

    -- title
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.print(
      button.title,
      100 * (index - 1) + button.margin_right + 8,
      225 + 16
    )
    love.graphics.setColor(255, 255, 255, 255)
  end
  -- running title
  for index, title_object in pairs(MENU.running_text_titles) do
    love.graphics.print(
      title_object.title,
      title_object.x,
      title_object.y
    )
  end
end

-- event bindings
function MENU.onMouseWheel(dx, dy)
  -- TODO maybe brightness level fun
end

function MENU.onKeyboardPress(key)
  if key == 'right' or key == 'd' then
    MENU.menu_buttons[MENU.current_button + 1].active = false
    MENU.current_button = (MENU.current_button + 1) % 4
    MENU.menu_buttons[MENU.current_button + 1].active = true
  elseif key == 'left' or key == 'a' then
    MENU.menu_buttons[MENU.current_button + 1].active = false
    MENU.current_button = (MENU.current_button - 1) % 4
    MENU.menu_buttons[MENU.current_button + 1].active = true
  elseif key == 'up' or key == 'w' then
    -- MENU.current_button = (MENU.current_button + 1) % #MENU.menu_buttons
  elseif key == 'down' or key == 's' then
    -- MENU.current_button = (MENU.current_button + 1) % #MENU.menu_buttons
  end
end

return MENU
