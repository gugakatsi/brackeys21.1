lume = require 'lume/lume'

require 'levels'
require 'utils'

local debug = true

local gravity_point_x = love.graphics.getWidth()/2
local gravity_point_y = love.graphics.getHeight() - 50
local gravity_width = 900
local gravity_height = 10

local GravityBox = {}
GravityBox.margin_y = 50
GravityBox.margin_x = 200
GravityBox.x = love.graphics.getWidth()/2
GravityBox.y = love.graphics.getHeight()/2
GravityBox.angular_vel = 0
GravityBox.prev_angle = 0
GravityBox.prev_delta_angle = 0
GravityBox.angle = 0
GravityBox.height = 500
GravityBox.width = 500
GravityBox.prev_x_gravity = 0
GravityBox.prev_y_gravity = 0
GravityBox.x_gravity = 0
GravityBox.y_gravity = 0
GravityBox.objects = {}

local Ball = {}
Ball.static = false
Ball.sticking = 0
Ball.x = 500
Ball.y = 16
Ball.angle = 0
Ball.width = 25
Ball.height = 25
Ball.current_color = nil
Ball.color_stack = {}
Ball.nested_color_stack = {}

-- for reseting level table
local last_color_table = {}

local function initAssets()
  gravity_box_sprite = love.graphics.newImage('assets/box.png')
end

function love.load()
  --
  math.randomseed(os.time())
  -- assets etc...
  initAssets()
  -- curr level
  current_level = 1
  -- init player
  table.insert(GravityBox.objects, Ball)
end

function love.update(dt)
  GravityBox.update(dt)
end

function love.draw()
  -- For Logs
  if debug then
    love.graphics.print(table.concat({
      'Angle ' .. GravityBox.angle,
      'Actual angle ' .. GravityBox.angle % (math.pi*2),
      'Delta angle ' .. GravityBox.angle - GravityBox.prev_angle,
      'Angular velocity ' .. GravityBox.angular_vel,
      'Y gravity ' .. GravityBox.y_gravity,
      'X gravity ' .. GravityBox.x_gravity,
      'Is sticking ' .. Ball.sticking,
      'X ' .. Ball.x,
      'Y ' .. Ball.y,
      'Delta X' .. Ball.x - gravity_point_x,
      'Delta Y' .. Ball.y - gravity_point_y,
    }, '\n'), 16, 16)
  end

  --
  GravityBox.draw()
end

function love.wheelmoved(dx, dy)
  GravityBox.calculateGravity(dx, dy)
end

GravityBox.draw = function()
  love.graphics.draw(
    gravity_box_sprite,
    GravityBox.x,
    GravityBox.y,
    GravityBox.angle,
    0.5,
    0.5,
    250,
    250
  )

  love.graphics.translate(love.graphics.getWidth()/2, love.graphics.getHeight()/2)
  love.graphics.rotate(GravityBox.angle % (2 * math.pi))
  love.graphics.translate(-love.graphics.getWidth()/2, -love.graphics.getHeight()/2)

  drawLevel(levels[current_level])

  for k, o in pairs(GravityBox.objects) do
    o.draw(o.x + 200, o.y + 50)
  end

  -- debug
  if debug then
    love.graphics.rectangle('fill', 0, gravity_point_y, gravity_width, gravity_height)
  end
end

GravityBox.update = function(dt)
  -- check raycasts for intersection
  local is_bottom_colliding, bx1, by1 = segmentVsSegment(
    (Ball.x + 200),
    (Ball.y + 50),
    (Ball.x + 200) + math.cos(GravityBox.angle + math.rad(90)) * 900,
    (Ball.y + 50) + math.sin(GravityBox.angle + math.rad(90)) * 900,
    0,
    gravity_point_y,
    900,
    gravity_point_y
  )

  local is_top_colliding, tx1, ty1 = segmentVsSegment(
    (Ball.x + 200),
    (Ball.y + 50),
    (Ball.x + 200) - math.cos(GravityBox.angle + math.rad(90)) * 900,
    (Ball.y + 50) - math.sin(GravityBox.angle + math.rad(90)) * 900,
    0,
    gravity_point_y,
    900,
    gravity_point_y
  )

  local is_left_colliding, lx1, ly1 = segmentVsSegment(
    (Ball.x + 200),
    (Ball.y + 50),
    (Ball.x + 200) - math.cos(GravityBox.angle + math.rad(180)) * 900,
    (Ball.y + 50) - math.sin(GravityBox.angle + math.rad(180)) * 900,
    0,
    gravity_point_y,
    900,
    gravity_point_y
  )

  local is_right_colliding, rx1, ry1 = segmentVsSegment(
    (Ball.x + 200),
    (Ball.y + 50),
    (Ball.x + 200) + math.cos(GravityBox.angle + math.rad(180)) * 900,
    (Ball.y + 50) + math.sin(GravityBox.angle + math.rad(180)) * 900,
    0,
    gravity_point_y,
    900,
    gravity_point_y
  )

  if is_bottom_colliding or is_top_colliding or is_right_colliding or is_left_colliding then
    local y_g, x_g = 0, 0
    -- check and top and bottom
    if is_bottom_colliding then
      y_g = 60
    elseif is_top_colliding then
      y_g = -60
    end
    -- check right and left
    if is_right_colliding then
      x_g = -60
    elseif is_left_colliding then
      x_g = 60
    end

    GravityBox.y_gravity = y_g
    GravityBox.x_gravity = x_g
  else
    GravityBox.y_gravity = 0
  end

  Ball.update(dt)

  -- apply Gravity and Check for edges
  for k, o in pairs(GravityBox.objects) do
    if o.static == false then

    end
  end
end

GravityBox.calculateGravity = function(dx, dy)
  GravityBox.prev_delta_angle = GravityBox.angle - GravityBox.prev_angle
  GravityBox.prev_angle = GravityBox.angle
  GravityBox.angle = GravityBox.angle + (dy * 0.1)

  GravityBox.prev_x_gravity = GravityBox.x_gravity
  GravityBox.prev_y_gravity = GravityBox.y_gravity

  local x_dy, y_dy = dy, dy
  local delta_angle = GravityBox.angle - GravityBox.prev_angle
  GravityBox.angular_vel = GravityBox.angular_vel + delta_angle

  if delta_angle > GravityBox.prev_delta_angle or delta_angle < GravityBox.prev_delta_angle then

  end

  -- if Ball.isInAir() then
  --   GravityBox.x_gravity = GravityBox.x_gravity + dy * 2
  --   GravityBox.y_gravity = GravityBox.y_gravity - dy * 2
  -- else
  --   Ball.sticking = 0
  --   GravityBox.x_gravity = GravityBox.x_gravity + dy * 10
  --   GravityBox.y_gravity = GravityBox.y_gravity - dy * 10
  -- end
end

Ball.isInAir = function()
  if Ball.sticking == 1 then
    return false
  end
  return true
end

Ball.update = function(dt)
  -- collisions
  for k, v in pairs(levels[current_level]) do
    for index, object in pairs(v) do
      if object.item_name == 'color' then
        Ball.handleColorCollision(index, object, dt)
      elseif object.item_name == 'portal' then
        Ball.handlePortalCollision(index, object, dt)
      end
    end
  end

  -- gravity
  local o = Ball
  if (o.y + 50) <= 525 and (o.y + 50) >= 50 then
    o.y = o.y + GravityBox.y_gravity * dt
  else
    o.sticking = 1
    if (o.y + 50) >= 525 then
      o.y = o.y - 2
      GravityBox.y_gravity = 0
    elseif (o.y + 50) <= 50 then
      o.y = o.y + 2
      GravityBox.y_gravity = 0
    end
  end

  if (o.x + 200) >= 210 and (o.x + 200) <= 675 then
    o.x = o.x + GravityBox.x_gravity * dt
  else
    o.sticking = 1
    if (o.x + 200) <= 210 then
      o.x = o.x + 2
      GravityBox.x_gravity = 0
    elseif (o.x + 200) >= 675 then
      o.x = o.x - 2
      GravityBox.x_gravity = 0
    end
  end
end

Ball.drawGradient = function(x, y)
  local grad_width = Ball.width / #Ball.color_stack
  local grad_height = Ball.height

  for index, value in pairs(Ball.color_stack) do
    local r, g, b, a = convertColorRange(Ball.nested_color_stack[value].color())
    love.graphics.setColor(r, g, b, a)
    love.graphics.rectangle(
      'fill',
      x + (index - 1) * grad_width,
      y,
      grad_width,
      grad_height
    )
    love.graphics.setColor(255, 255, 255, 255)
  end
end

Ball.draw = function(x, y)
  if #Ball.color_stack > 0 then
    Ball.drawGradient(x, y)
  end

  love.graphics.rectangle(
    'line',
     x,
     y,
     Ball.width,
     Ball.height
   )

  -- debug
  love.graphics.origin()

  -- bottom
  if debug then
    love.graphics.setColor(1, 0.2, 0)
    love.graphics.line(
      x,
      y,
      x + math.cos(GravityBox.angle + math.rad(90)) * 900,
      y + math.sin(GravityBox.angle + math.rad(90)) * 900
    )
    -- top
    love.graphics.setColor(1, 0.8, 0)
    love.graphics.line(
      x,
      y,
      x - math.cos(GravityBox.angle + math.rad(90)) * 900,
      y - math.sin(GravityBox.angle + math.rad(90)) * 900
    )
    -- right
    love.graphics.setColor(1, 0.1, 1)
    love.graphics.line(
      x,
      y,
      x + math.cos(GravityBox.angle + math.rad(180)) * 900,
      y + math.sin(GravityBox.angle + math.rad(180)) * 900
    )

    -- left
    love.graphics.setColor(1, 0.5, 0.5)
    love.graphics.line(
      x,
      y,
      x - math.cos(GravityBox.angle + math.rad(180)) * 900,
      y - math.sin(GravityBox.angle + math.rad(180)) * 900
    )
  end

  love.graphics.setColor(255, 255, 255, 255)
end

Ball.handleColorCollision = function(index, object, dt)
  if checkCollision({
    x = Ball.x + 200,
    y = Ball.y + 50,
    width = Ball.width,
    height = Ball.height
  }, object) then
    -- hecky way or shortcut
    Ball.nested_color_stack[object.id] = object
    --
    if Ball.current_color ~= nil then
      local current_color_index = lume.find(levels[current_level].static_objects[1].recipe, Ball.current_color)
      local collided_color_index = lume.find(levels[current_level].static_objects[1].recipe, object.id)
      if (current_color_index - collided_color_index) == -1 then
        save_as_last_color_table(levels[current_level].static_objects)
        table.remove(levels[current_level].static_objects, index)
        Ball.current_color = object.id
        table.insert(Ball.color_stack, #Ball.color_stack + 1,object.id)
      else
        local last_color_table = get_last_color_table()
        levels[current_level].static_objects = last_color_table
        Ball.current_color = Ball.color_stack[#Ball.color_stack - 1] -- maybe throws error
        -- table.remove(Ball.color_stack, #Ball.color_stack)
        save_as_last_color_table(levels[current_level].static_objects)
      end
    else
      Ball.current_color = object.id
      table.insert(Ball.color_stack, #Ball.color_stack + 1, object.id)
      table.remove(levels[current_level].static_objects, index)
      save_as_last_color_table(levels[current_level].static_objects)
    end
  end
end

Ball.handlePortalCollision = function(index, object, dt)
  if checkCollision(Ball, object) then
  end
end

-- Level and Enemy stuff

function drawColorObject(object)
  local r, g, b, a = object.color()
  love.graphics.setColor(convertColorRange(r, g, b, a))

  love.graphics.rectangle(
    'fill',
     object.x,
     object.y,
     15,
     15
   )

   love.graphics.setColor(255, 255, 255, 255)
end

function drawPortalObject(object)
  local r, g, b, a = object.color()
  love.graphics.setColor(convertColorRange(r, g, b, a))

  love.graphics.rectangle(
    'fill',
     object.x,
     object.y,
     object.width,
     object.height
   )

   love.graphics.setColor(255, 255, 255, 255)
end

function drawTransparencyObject(object)
end

function drawLevel(level)
  for k, v in pairs(level) do
    if #v > 0 then
      for index, object in pairs(v) do
        if object.item_name == 'portal' then
          drawPortalObject(object)
        elseif object.item_name == 'color' then
          drawColorObject(object)
        end
      end
    end
  end
end

-- Utilities
function save_as_last_color_table(table)
  last_color_table = table
end

function get_last_color_table()
  if last_color_table ~= nil then
    return last_color_table
  end
  return {}
end
