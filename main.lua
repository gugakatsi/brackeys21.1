require 'utils'

local gravity_point_x = love.graphics.getWidth()/2
local gravity_point_y = love.graphics.getHeight() - 50
local gravity_width = 900
local gravity_height = 10

local GravityBox = {}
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

local Gate = {}
Gate.static = true
Gate.x = 200
Gate.y = 200
Gate.width = 35
Gate.height = 35

function love.load()
  --
  gravity_box_sprite = love.graphics.newImage('assets/box.png')
  --
  table.insert(GravityBox.objects, Ball)
  table.insert(GravityBox.objects, Gate)
end

function love.update(dt)
  GravityBox.update(dt)
end

function love.draw()
  -- For Logs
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

  --
  love.graphics.rectangle('fill', 668, 550, 50, 50)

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
    1,
    1,
    250,
    250
  )

  love.graphics.translate(love.graphics.getWidth()/2, love.graphics.getHeight()/2)
  love.graphics.rotate(GravityBox.angle % (2 * math.pi))
  love.graphics.translate(-love.graphics.getWidth()/2, -love.graphics.getHeight()/2)

  for k, o in pairs(GravityBox.objects) do
    o.draw(o.x + 200, o.y + 50)
  end

  love.graphics.rectangle('fill', 0, gravity_point_y, gravity_width, gravity_height)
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
      y_g = 40
    elseif is_top_colliding then
      y_g = -40
    end
    -- check right and left
    if is_right_colliding then
      x_g = -40
    elseif is_left_colliding then
      x_g = 40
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

Ball.draw = function(x, y)
  love.graphics.setColor(1, 0.1, 1)
  love.graphics.draw(
    gravity_box_sprite,
    x,
    y,
    0,
    0.05,
    0.05,
    250,
    250
  )

  --
  love.graphics.origin()

  -- bottom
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

  love.graphics.setColor(255, 255, 255, 255)
end

Gate.draw = function(x, y)
  love.graphics.setColor(0.1, 1, 1)
  love.graphics.rectangle(
    'fill',
    x,
    y,
    Gate.width,
    Gate.height
  )
  love.graphics.setColor(255, 255, 255, 255)
end
