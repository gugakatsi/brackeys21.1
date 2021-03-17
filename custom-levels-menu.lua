local CUSTOM_LEVELS_MENU = {}

CUSTOM_LEVELS_MENU.background_sprite = love.graphics.newImage('assets/background-custom-levels.png')
CUSTOM_LEVELS_MENU.background_sound = {}

CUSTOM_LEVELS_MENU.selector = {}
CUSTOM_LEVELS_MENU.scroll_indicator = {}

function CUSTOM_LEVELS_MENU.load()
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
  -- levels
  local row = 1
  local alt_index = 1
  for index, level in pairs(levels) do
    -- draw box
    love.graphics.draw(
      gravity_box_sprite,
      100 + (alt_index - 1) * 156,
      150 + (row - 1) * 156,
      0,
      0.25,
      0.25,
      250,
      250
    )
    -- draw minus scaled map
    alt_index = alt_index + 1
    if alt_index >= 5 then
      alt_index = 1
      row = row + 1
    end
  end
end

CUSTOM_LEVELS_MENU.drawScaledMap = function(pos, scale, level)
end

return CUSTOM_LEVELS_MENU
