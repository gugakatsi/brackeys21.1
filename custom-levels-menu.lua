local CUSTOM_LEVELS_MENU = {}

CUSTOM_LEVELS_MENU.background_sprite = love.graphics.newImage('assets/background-custom-levels.png')
CUSTOM_LEVELS_MENU.background_sound = {}

CUSTOM_LEVELS_MENU.hint_buttons = {
  [1] = {
    title = 'up arrow',
    onPress = {},
    active = false,
  },
  [2] = {
    title = 'dwn arrow',
    onPress = {},
    active = false,
  },
  [3] = {
    title = 'to delete',
    onPress = {},
    active = false,
  },
  [4] = {
    title = 'E to edit',
    onPress = {},
    active = false,
  },
}

CUSTOM_LEVELS_MENU.selector = {}
CUSTOM_LEVELS_MENU.selector.index = 1

CUSTOM_LEVELS_MENU.scroll_indicator = {}

-- settings
CUSTOM_LEVELS_MENU.mapScaleFactor = 0.5

-- events
CUSTOM_LEVELS_MENU.onBackPress = {}
CUSTOM_LEVELS_MENU.onPlayPress = {}
CUSTOM_LEVELS_MENU.onNewOrLoadedCustomMap = {}

function CUSTOM_LEVELS_MENU.load(onBackPress, onPlayPress, onNewOrLoadedCustomMap)
  CUSTOM_LEVELS_MENU.onBackPress = onBackPress
  CUSTOM_LEVELS_MENU.onPlayPress = onPlayPress
  CUSTOM_LEVELS_MENU.onNewOrLoadedCustomMap = onNewOrLoadedCustomMap
end

function CUSTOM_LEVELS_MENU.update(dt)
end

function CUSTOM_LEVELS_MENU.draw()
  -- background
  love.graphics.draw(
    CUSTOM_LEVELS_MENU.background_sprite,
    0,
    0,
    0
  )
  -- curr level indicator
  CUSTOM_LEVELS_MENU.drawIndicator(CUSTOM_LEVELS_MENU.selector)
  -- hint buttons
  CUSTOM_LEVELS_MENU.drawHintButtons(CUSTOM_LEVELS_MENU.hint_buttons)
  -- levels
  local row = 1
  local alt_index = 1
  for index, level in pairs(table.load('custom-levels.lua') or {}) do
    -- draw box
    love.graphics.draw(
      gravity_box_sprite,
      100 + (alt_index - 1) * 156,
      166 + (row - 1) * 166,
      0,
      0.25,
      0.25,
      250,
      250
    )
    --
    CUSTOM_LEVELS_MENU.drawScaledMap(
      {
        100 + (alt_index - 1) * 156,
        166 + (row - 1) * 166
      },
      table.load('custom-levels.lua')[index]
    )
    -- draw minus scaled map
    alt_index = alt_index + 1
    if alt_index >= 5 then
      alt_index = 1
      row = row + 1
    end
  end
end

CUSTOM_LEVELS_MENU.onKeyboardPress = function(key)
  -- scrolling
  if key == 'up' then

  elseif key == 'down' then

  end
  -- choosing level
  if key == 'left' and CUSTOM_LEVELS_MENU.selector.index > 0 then
    CUSTOM_LEVELS_MENU.selector.index = CUSTOM_LEVELS_MENU.selector.index - 1
  elseif key == 'right' then
    CUSTOM_LEVELS_MENU.selector.index = (CUSTOM_LEVELS_MENU.selector.index + 1) % (#levels + 1)
  end
  -- editing level , go back ...
  if key == 'esc' then
    CUSTOM_LEVELS_MENU.onBackPress()
  elseif key == 'delete' then
    -- TODO delete level
  end
  -- play TODO
  if key == 'p' then
    CUSTOM_LEVELS_MENU.onPlayPress(CUSTOM_LEVELS_MENU.selector.index, true)
    --CUSTOM_LEVELS_MENU.onNewOrLoadedCustomMap(CUSTOM_LEVELS_MENU.selector.index)
  end

  -- new map
  if key == 'n' then
    CUSTOM_LEVELS_MENU.onNewOrLoadedCustomMap(nil)
  end
end

-- private funcs

CUSTOM_LEVELS_MENU.drawIndicator = function(indicator)
  local x, y = 0, 0
  local alt_index = indicator.index
  local row = math.floor(indicator.index/5)
  if row >= 1 then alt_index = alt_index - (row*4) end
  --
  x = 100 + (alt_index - 1) * 156
  y = 66 + row * 169
  --
  love.graphics.setColor(convertColorRange(255, 255, 0))
  love.graphics.draw(
    indicator_sprite,
    x,
    y,
    0,
    0.15,
    0.35
  )
  love.graphics.setColor(255, 255, 255, 255)
end

CUSTOM_LEVELS_MENU.drawHintButtons = function(hint_buttons)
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

CUSTOM_LEVELS_MENU.drawScaledMap = function(pos, level)
  for k, v in pairs(level) do
    if #v > 0 then
      for index, object in pairs(v) do
        local scale_settings = {
          x = pos[1],
          y = pos[2],
          endX = pos[1] + 125,
          endY = pos[2] + 125
        }

        if object.item_name == 'portal' then
          drawPortalObjectScaled(object, scale_settings)
        elseif object.item_name == 'color' then
          drawColorObjectScaled(object, scale_settings)
        end

        if object.type == 'impulsive' then
          draw_impulsive_enemy_scaled(object, scale_settings)
        elseif object.type == 'linear' then
          -- draw_linear_enemy_scaled(object)
        elseif object.type == 'swing' then
          draw_swing_enemy_scaled(object, scale_settings)
        elseif object.type == 'barricade' then
          draw_barricade_enemy_scaled(object, scale_settings)
        end

      end
    end
  end
end

-- drawing helper funcs
function draw_impulsive_enemy_scaled(imp_enemy, scale_settings)
  love.graphics.setColor(convertColorRange(240, 240, 236))
  love.graphics.circle(
    'fill',
    (imp_enemy.x - 335)/2 + (scale_settings.x - 125/2),
    (imp_enemy.y - 185)/2 + (scale_settings.y - 125/2),
    15 * CUSTOM_LEVELS_MENU.mapScaleFactor
  )
  love.graphics.setColor(255, 255, 255, 255)
end

function draw_linear_enemy_scaled(lin_enemy, scale_settings)
  love.graphics.push()

  -- draw polygon
  love.graphics.setColor(convertColorRange(240, 240, 236))
  love.graphics.polygon('fill', getPolyForRect({
    x = (lin_enemy.x - 335)/2 + (scale_settings.x - 125/2),
    y = (lin_enemy.y - 185)/2 + (scale_settings.y - 125/2),
    width = lin_enemy.width * CUSTOM_LEVELS_MENU.mapScaleFactor,
    height = lin_enemy.height * CUSTOM_LEVELS_MENU.mapScaleFactor,
    angle = lin_enemy.angle
  }))
  love.graphics.setColor(255, 255, 255, 255)

  love.graphics.pop()
end

function draw_swing_enemy_scaled(swg_enemy, scale_settings)
  love.graphics.push()
  --
  love.graphics.setColor(convertColorRange(240, 240, 236))
  love.graphics.polygon(
    'fill',
    getPolyForRect({
      x = (swg_enemy.x - 335)/2 + (scale_settings.x - 125/2),
      y = (swg_enemy.y - 185)/2 + (scale_settings.y - 125/2),
      height = swg_enemy.height * CUSTOM_LEVELS_MENU.mapScaleFactor,
      width = swg_enemy.width * CUSTOM_LEVELS_MENU.mapScaleFactor,
      angle = swg_enemy.angle,
    })
  )
  love.graphics.polygon(
    'fill',
    getPolyForRect({
      x = (swg_enemy.x - 335)/2 + (scale_settings.x - 125/2),
      y = (swg_enemy.y - 185)/2 + (scale_settings.y - 125/2),
      height = swg_enemy.width * CUSTOM_LEVELS_MENU.mapScaleFactor,
      width = swg_enemy.height * CUSTOM_LEVELS_MENU.mapScaleFactor,
      angle = swg_enemy.angle,
    })
  )
  love.graphics.setColor(255, 255, 255, 255)
  --
  love.graphics.pop()
end

function draw_barricade_enemy_scaled(barricade, scale_settings)
  love.graphics.push()

  -- love.graphics.translate(barricade.x, barricade.y)
  -- love.graphics.rotate(math.abs(barricade.angle))
  -- love.graphics.translate(-barricade.x - barricade.width/2, -barricade.y - barricade.height/2)
  love.graphics.setColor(0, 0, 0, .9)

  love.graphics.polygon('fill', getPolyForRect({
    x = (barricade.x - 335 + 10)/2 + (scale_settings.x - 125/2),
    y = (barricade.y - 185 + 10)/2 + (scale_settings.y - 125/2),
    width = barricade.width * CUSTOM_LEVELS_MENU.mapScaleFactor,
    height = barricade.height * CUSTOM_LEVELS_MENU.mapScaleFactor,
    angle = barricade.angle
  }))

  love.graphics.setColor(255, 255, 255, 255)

  love.graphics.pop()
end

function drawPortalObjectScaled(object, scale_settings)
  local r, g, b, a = object.color[1], object.color[2], object.color[3], nil
  love.graphics.setColor(convertColorRange(r, g, b, a))

  love.graphics.polygon('fill', getPolyForRect({
    x = (object.x - 335 + 10)/2 + (scale_settings.x - 125/2),
    y = (object.y - 185 + 10)/2 + (scale_settings.y - 125/2),
    width = object.width * CUSTOM_LEVELS_MENU.mapScaleFactor,
    height = object.height * CUSTOM_LEVELS_MENU.mapScaleFactor,
    angle = object.angle
  }))

  love.graphics.setColor(255, 255, 255, 255)
end

function drawColorObjectScaled(object, scale_settings)
  local r, g, b, a = object.color[1], object.color[2], object.color[3], nil
  love.graphics.setColor(convertColorRange(r, g, b, a))

  love.graphics.polygon('fill', getPolyForRect({
    x = (object.x - 335 + 10)/2 + (scale_settings.x - 125/2),
    y = (object.y - 185 + 10)/2 + (scale_settings.y - 125/2),
    width = object.width * CUSTOM_LEVELS_MENU.mapScaleFactor,
    height = object.height * CUSTOM_LEVELS_MENU.mapScaleFactor,
    angle = object.angle
  }))

  love.graphics.setColor(255, 255, 255, 255)
end

return CUSTOM_LEVELS_MENU
