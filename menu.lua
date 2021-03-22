local MENU = {}

MENU.background_sprite = love.graphics.newImage('assets/background-menu.png')
MENU.font = {}

MENU.current_button = 0
MENU.menu_buttons = {
  [1] = {
    title = 'Play',
    desc = 'premade levels',
    onPress = {},
    active = true,
    margin_right = 150
  },
  [2] = {
    title = 'High scores',
    desc = 'toppy toppy',
    onPress = {},
    active = false,
    margin_right = 500
  },
  [3] = {
    title = 'Editor',
    desc = 'make your own',
    onPress = {},
    active = false,
    margin_right = 100
  },
  [4] = {
    title = 'Quit',
    desc = 'see you soon',
    onPress = {},
    active = false,
    margin_right = 150
  }
}

-- dynamic
MENU.running_text_titles = {
  {
    title = "This game is minimal",
    x = 0,
    y = love.graphics.getHeight() - 60
  },
  {
    title = "Colorful toys are wonderful things",
    x = 400,
    y = love.graphics.getHeight() - 60
  },
  {
    title = "Press play already",
    x = 900,
    y = love.graphics.getHeight() - 60
  }
}
MENU.running_text_index = 1

MENU.timer = 0


function MENU.load(onPlay, onQuit, onSettings, onEditor)
  MENU.menu_buttons[1].onPress = onPlay
  MENU.menu_buttons[2].onPress = onSettings
  MENU.menu_buttons[3].onPress = onEditor
  MENU.menu_buttons[4].onPress = onQuit

  Timer.tween(6, {
    [MENU] = { timer = 7 }
  })
end

function MENU.update(dt)
  turn_on_effect:send('turn_on_timer', MENU.timer)
  turn_on_effect:send('random_alpha_number', math.random(0, 1))

  for index, title_object in pairs(MENU.running_text_titles) do
    title_object.x = (title_object.x + 30 * dt) % (love.graphics.getWidth() + 400)
  end
end

function MENU.draw()
  love.graphics.setShader(turn_on_effect)
  -- background
  love.graphics.draw(
    MENU.background_sprite,
    0,
    0,
    0
  )
  -- guis
  love.graphics.setFont(default_font)
  for index = 1, #MENU.menu_buttons do
    local button = MENU.menu_buttons[index]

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

    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.print(
      button.desc,
      100 * (index - 1) + button.margin_right + 8,
      225 + 32
    )

    love.graphics.setColor(255, 255, 255, 255)
  end

  -- running title
  love.graphics.setFont(tv_font)
  for index, title_object in pairs(MENU.running_text_titles) do
    love.graphics.print(
      title_object.title,
      title_object.x,
      title_object.y
    )
  end
  -- bye shader
  love.graphics.setShader()
end

-- event bindings
function MENU.onMouseWheel(dx, dy)
  -- TODO maybe brightness level fun
end

function MENU.onKeyboardPress(key)
  if key == 'right' or key == 'd' then
    crt_button_sound:play()
    MENU.menu_buttons[MENU.current_button + 1].active = false
    MENU.current_button = (MENU.current_button + 1) % 4
    MENU.menu_buttons[MENU.current_button + 1].active = true
  elseif key == 'left' or key == 'a' then
    crt_button_sound:play()
    MENU.menu_buttons[MENU.current_button + 1].active = false
    MENU.current_button = (MENU.current_button - 1) % 4
    MENU.menu_buttons[MENU.current_button + 1].active = true
  elseif key == 'up' or key == 'w' then
    -- MENU.current_button = (MENU.current_button + 1) % #MENU.menu_buttons
  elseif key == 'down' or key == 's' then
    -- MENU.current_button = (MENU.current_button + 1) % #MENU.menu_buttons
  end

  -- handle press
  if key == 'enter' or key == 'space' then
    powerup_sound:play()
    MENU.menu_buttons[MENU.current_button + 1].onPress()
  end
end

return MENU
