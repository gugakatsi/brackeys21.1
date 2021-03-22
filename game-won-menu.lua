local GAME_WON_MENU = {}

GAME_WON_MENU.background_sprite = love.graphics.newImage('assets/background-game-won.png')
GAME_WON_MENU.background_sound = {}

GAME_WON_MENU.current_button = 0
GAME_WON_MENU.menu_buttons = {
  [1] = {
    title = 'Play again',
    desc = 'restart',
    onPress = {},
    active = true,
    margin_right = 150
  },
  [2] = {
    title = 'Main Menu',
    desc = 'toppy toppy',
    onPress = {},
    active = false,
    margin_right = 500
  },
  [3] = {
    title = 'High Scores',
    desc = 'see you soon',
    onPress = {},
    active = false,
    margin_right = 100
  },
}

GAME_WON_MENU.running_text_titles = {
  {
    title = "Great you're #2",
    x = 0,
    y = love.graphics.getHeight() - 60
  },
  {
    title = "focus focus",
    x = 400,
    y = love.graphics.getHeight() - 60
  },
  {
    title = "Maybe create custom lvls",
    x = 900,
    y = love.graphics.getHeight() - 60
  }
}

function GAME_WON_MENU.load(onBackPress, onPlay, onHighScores)
  GAME_WON_MENU.menu_buttons[1].onPress = onPlay
  GAME_WON_MENU.menu_buttons[2].onPress = onBackPress
  GAME_WON_MENU.menu_buttons[3].onPress = onHighScores
end

function GAME_WON_MENU.update(dt)
  updateRunningText(GAME_WON_MENU.running_text_titles, dt)
end

function GAME_WON_MENU.draw()
  -- background
  love.graphics.draw(
    GAME_WON_MENU.background_sprite,
    0,
    0,
    0
  )
  -- guis
  love.graphics.setFont(default_font)
  for index = 1, #GAME_WON_MENU.menu_buttons do
    local button = GAME_WON_MENU.menu_buttons[index]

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

  -- timer gui
  love.graphics.setColor(convertColorRange(0, 255, 0))
  drawPlayerTimer(t_ms, t_s, t_m)
  drawPlayerLives(0)
  -- running text
  drawRunningText(GAME_WON_MENU.running_text_titles)
  love.graphics.setColor(255, 255, 255, 255)
end

function GAME_WON_MENU.onKeyboardPress(key)
  if key == 'right' or key == 'd' then
    crt_button_sound:play()
    GAME_WON_MENU.menu_buttons[GAME_WON_MENU.current_button + 1].active = false
    GAME_WON_MENU.current_button = (GAME_WON_MENU.current_button + 1) % 3
    GAME_WON_MENU.menu_buttons[GAME_WON_MENU.current_button + 1].active = true
  elseif key == 'left' or key == 'a' then
    crt_button_sound:play()
    GAME_WON_MENU.menu_buttons[GAME_WON_MENU.current_button + 1].active = false
    GAME_WON_MENU.current_button = (GAME_WON_MENU.current_button - 1) % 3
    GAME_WON_MENU.menu_buttons[GAME_WON_MENU.current_button + 1].active = true
  elseif key == 'up' or key == 'w' then
    -- MENU.current_button = (MENU.current_button + 1) % #MENU.menu_buttons
  elseif key == 'down' or key == 's' then
    -- MENU.current_button = (MENU.current_button + 1) % #MENU.menu_buttons
  end

  -- handle press
  if key == 'enter' or key == 'space' then
    powerup_sound:play()
    GAME_WON_MENU.menu_buttons[GAME_WON_MENU.current_button + 1].onPress()
  end
end

-- private funcs
GAME_WON_MENU.drawTimer = function(t_ms, t_s, t_m)
  local mili_sec_str, sec_str, min_str = tostring(t_ms), tostring(t_s), tostring(t_m)

  if t_s < 10 then
    sec_str = '0' .. sec_str
  end

  if t_m < 10 then
    min_str = '0' .. min_str
  end

  if t_ms < 10 then
    mili_sec_str = '000' .. mili_sec_str
  elseif t_ms > 10 and t_ms < 100 then
    mili_sec_str = '00' .. mili_sec_str
  elseif t_ms > 100 and t_ms < 1000 then
    mili_sec_str = '0' .. mili_sec_str
  end

  love.graphics.setFont(tv_font)
  love.graphics.print(
    'Time ' .. min_str .. ':' .. sec_str .. ':' .. mili_sec_str,
    400,
    32
  )
end

return GAME_WON_MENU
