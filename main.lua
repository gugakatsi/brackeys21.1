lume = require 'lume/lume'
Timer = require 'knife.timer'
moonshine = require 'moonshine'

require 'LevelManager'
require 'RecipeManager'
require 'utils'

-- other local modules
require 'guis'
MENU = require 'menu'
GAME_OVER_MENU = require 'game-over-menu'
GAME_WON_MENU = require 'game-won-menu'
HIGH_SCORES_MENU = require 'high-scores-menu'
CUSTOM_LEVELS_MENU = require 'custom-levels-menu'
EDITOR_MENU = require 'editor-menu'

-- Separating axis theorem
require 'SAT-utils'
SAT = require 'SAT'
vector = require 'vector'

-- editor and debugging
local debug = false
local angular_acceleration_mode = true

local editor = false
local editor_file_name = 'test-levels.lua'
local custom_level_mode = false
local edit_state = 'normal' -- normal, loading
local editing_loaded_level = false
local loaded_level_index = 1
local editorObjects = {}
local currentEditObject = nil
local editorObjectSkeleton = {}
editorObjectSkeleton.x = 32
editorObjectSkeleton.y = 32
editorObjectSkeleton.object = nil
editorObjectSkeleton.angle = 0

-- todo make it much abstract
local PortalSkeleton = {}
PortalSkeleton.type = 'portal'
PortalSkeleton.item_name = 'portal'
PortalSkeleton.x = 32
PortalSkeleton.y = 32
PortalSkeleton.width = 35
PortalSkeleton.height = 35
PortalSkeleton.color = {97, 56, 156}
PortalSkeleton.recipe = {
  'red',
  'green',
  'blue',
}
PortalSkeleton.angle = 0

local ColorSkeleton = {}
ColorSkeleton.type = 'color'
ColorSkeleton.item_name = 'color'
ColorSkeleton.id = 'red'
ColorSkeleton.color = {254, 114, 114}
ColorSkeleton.x = 32
ColorSkeleton.y = 32
ColorSkeleton.width = 15
ColorSkeleton.height = 15
ColorSkeleton.angle = 0

local BarricadeSkeleton = {}
BarricadeSkeleton.type = 'barricade'
BarricadeSkeleton.static = true
BarricadeSkeleton.x = 32
BarricadeSkeleton.y = 32
BarricadeSkeleton.width = 110
BarricadeSkeleton.height = 20
BarricadeSkeleton.angle = 0

local EnemySkeleton = {}
EnemySkeleton.type = 'impulsive'
EnemySkeleton.static = true
EnemySkeleton.currentRadius = 15
EnemySkeleton.startingRadius = 15
EnemySkeleton.endingRadius = 85
EnemySkeleton.shrinkTime = 5
EnemySkeleton.x = 50
EnemySkeleton.y = 50

local linearEnemySkeleton = {}
linearEnemySkeleton.type = 'linear'
linearEnemySkeleton.static = true
linearEnemySkeleton.startingY = 120
linearEnemySkeleton.endingY = 480
linearEnemySkeleton.movementTime = 5
linearEnemySkeleton.speed = 30
linearEnemySkeleton.speed_x = 0
linearEnemySkeleton.speed_y = 0
linearEnemySkeleton.x = 500
linearEnemySkeleton.y = 150
linearEnemySkeleton.width = 50
linearEnemySkeleton.height = 100
linearEnemySkeleton.angle = 0

local SwingEnemySkeleton = {}
SwingEnemySkeleton.type = 'swing'
SwingEnemySkeleton.static = true
SwingEnemySkeleton.width = 80
SwingEnemySkeleton.height = 15
SwingEnemySkeleton.x = 460
SwingEnemySkeleton.y = 225
SwingEnemySkeleton.angle = 0

-- menu
local possible_editor_objects = {}

local function saveLevel()
  local level = {
    static_objects = {},
    dynamic_objects = {}
  }

  for k, v in pairs(editorObjects) do
    table.insert(level.static_objects, v.object)
  end

  local existing_levels = table.load(editor_file_name) or {}

  if editing_loaded_level then
    existing_levels[loaded_level_index] = level
  elseif editing_loaded_level == false then
    table.insert(existing_levels, level)
  end

  table.save(existing_levels, editor_file_name)

  -- reset properties?
end

local function loadLevel(level_num)
  print('loading level ' .. level_num .. ' file: ' .. editor_file_name)
  local existing_levels = table.load(editor_file_name) or {}
  local pure_objects = exsiting_levels[level_num].static_objects
  local converted_objects = {}

  for k, v in pairs(pure_objects) do
    table.insert(converted_objects, {
      object = v,
      x = v.x,
      y = v.y,
      angle = v.angle
    })
  end

  editorObjects = converted_objects
  print('Lodaded level ' .. level_num)
end

local function drawEditorMenu()
end

local function setEditorObject(object, mx, my)
  currentEditObject = copy(editorObjectSkeleton)
  currentEditObject.x = mx
  currentEditObject.y = my
  currentEditObject.object = copy(object)
  currentEditObject.angle = 0
end

local function dismissEditorObject()
  currentEditObject = nil
end

local function onEditorUpdate(dt)
  if currentEditObject ~= nil then
    -- move object
    currentEditObject.x, currentEditObject.y = love.mouse.getX(), love.mouse.getY()
    currentEditObject.object.x, currentEditObject.object.y = love.mouse.getX(), love.mouse.getY()
  end

  if love.mouse.isDown(1) and currentEditObject == nil then
    for k, o in pairs(editorObjects) do
      local wh, hh

      if o.object.type == 'impulsive' then
        wh, hh = o.object.currentRadius/2, o.object.currentRadius/2
      else
        wh, hh = o.object.width/2, o.object.height/2
      end

      local clicked_on_editable_object = pointInBox(
        love.mouse.getX(),
        love.mouse.getY(),
        o.object.x,
        o.object.y,
        wh,
        hh
      )

      if clicked_on_editable_object then
        currentEditObject = o
      end
    end
  end
end

local function onEditorDraw()
  if currentEditObject ~= nil then
    if currentEditObject.object.type == 'linear' then
      draw_linear_enemy(currentEditObject.object)
    elseif currentEditObject.object.type == 'impulsive' then
      draw_impulsive_enemy(currentEditObject.object)
    elseif currentEditObject.object.type == 'swing' then
      draw_swing_enemy(currentEditObject.object)
    elseif currentEditObject.object.type == 'barricade' then
      draw_barricade_enemy(currentEditObject.object)
    elseif currentEditObject.object.type == 'color' then
      drawColorObject(currentEditObject.object)
    elseif currentEditObject.object.type == 'portal' then
      drawPortalObject(currentEditObject.object)
    end
  end

  for k, o in pairs(editorObjects) do
    if o.object.type == 'linear' then
      draw_linear_enemy(o.object)
    elseif o.object.type == 'impulsive' then
      draw_impulsive_enemy(o.object)
    elseif o.object.type == 'swing' then
      draw_swing_enemy(o.object)
    elseif o.object.type == 'barricade' then
      draw_barricade_enemy(o.object)
    elseif o.object.type == 'color' then
      drawColorObject(o.object)
    elseif o.object.type == 'portal' then
      drawPortalObject(o.object)
    end
  end
end

local function onEditorMouseWheel(dx, dy)
  if currentEditObject ~= nil and currentEditObject.object.type ~= 'impulsive' then
    currentEditObject.object.angle = currentEditObject.object.angle + dy * 0.1
  end
end

local function onEditorKeyboardPress(key)
  -- overall
  if key == 'escape' then
    if currentEditObject ~= nil then
      table.insert(editorObjects, currentEditObject)
      dismissEditorObject()
    elseif currentEditObject == nil then
      -- load prev state
      if custom_level_mode then
        game_state = 'custom-levels'
      else
        game_state = 'play'
      end
      -- reset stuff
      custom_level_mode = false
      editor = false
      editing_loaded_level = false
      editing_state = 'normal'
    end
  elseif key == 'delete' then
    if currentEditObject ~= nil then
      table.remove(editorObjects, lume.find(currentEditObject))
      currentEditObject = nil
    end
  elseif key == 'l' then
    editing_state = 'loading'
  end

  -- menu objects
  if editing_state == 'normal' then
    if key == '1' then
      print('please plase')
      setEditorObject(EnemySkeleton, love.mouse.getX(), love.mouse.getY())
    elseif key == '2' then
      setEditorObject(linearEnemySkeleton, love.mouse.getX(), love.mouse.getY())
    elseif key == '3' then
      setEditorObject(SwingEnemySkeleton, love.mouse.getX(), love.mouse.getY())
    elseif key == '4' then
      setEditorObject(ColorSkeleton, love.mouse.getX(), love.mouse.getY())
    elseif key == '5' then
      setEditorObject(PortalSkeleton, love.mouse.getX(), love.mouse.getY())
    elseif key == '6' then
      setEditorObject(BarricadeSkeleton, love.mouse.getX(), love.mouse.getY())
    end
  elseif editing_state == 'loading' then
    -- TODO check length and index
    if tonumber(key) ~= nil then
      loaded_level_index = tonumber(key)
      loadLevel(tonumber(key))
      editing_loaded_level = true
      editing_state = 'normal'
    end
  end

  -- save to file
  if key == 's' then
    saveLevel()
  end
end

local function onEditorObjectDismiss()
end

-- game
local game_state = 'menu' -- play, menu, splash, game-over, game-won, custom-levels, high-scores

local gravity_point_x = love.graphics.getWidth()/2
local gravity_point_y = love.graphics.getHeight() - 50
local gravity_width = 900
local gravity_height = 10
local s_margin_x = 0
local s_margin_y = 200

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
-- binded States for other Enemies
GravityBox.impulsive_enemy_state = 'growing' -- growing, shrinking
GravityBox.swing_enemy_state = 'swinging'

local Ball = {}
Ball.is_colliding_with_enemy = false
Ball.is_colliding_with_color = false
Ball.sticking = 0
Ball.static = false
Ball.x = 350
Ball.y = 16
Ball.angle = 0
Ball.width = 15
Ball.height = 15
Ball.current_color = nil
Ball.color_stack = {}
Ball.nested_color_stack = {}

-- top level indicator
local Indicator = {}
Indicator.x = 32
Indicator.y = 0

local Instructions = {}
Instructions.x = 0
Instructions.y = 0
Instructions.objects = {
  {
    type = "lives",
    title = "3x",
    sprite = ""
  },
  {
    type = "recipe",
    title = "color order",
    sprite = ""
  }
}

local titles = {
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

-- timer and lives
t_ms = 0
t_s = 0
t_m = 0
lives = 9

-- for reseting level table
local root_color_table = {}
local last_color_table = {}

local function initAssets()
  -- fonts
  default_font = love.graphics.getFont()
  tv_font = love.graphics.newFont('fonts/OverpassMono-Regular.ttf', 20)
  -- sounds
  crt_turn_on_sound = love.audio.newSource('sounds/crt_turn_on_long.wav', 'static')
  crt_button_sound = love.audio.newSource('sounds/crt_button_sound.wav', 'static')
  hurt_sound = love.audio.newSource('sounds/hurt-1.wav', 'static')
  pickup_sound = love.audio.newSource('sounds/pickup.wav', 'static')
  powerup_sound = love.audio.newSource('sounds/powerup-1.wav', 'static')
  -- sprites
  gravity_box_sprite = love.graphics.newImage('assets/box.png')
  indicator_sprite = love.graphics.newImage('assets/indicator.png')
  background_sprite = love.graphics.newImage('assets/background.png')
  main_menu_test = love.graphics.newImage('assets/main_menu.png')
end

local function initShaders()
  effect = moonshine(moonshine.effects.crt).chain(moonshine.effects.vignette)

  impulsive_effect = love.graphics.newShader[[
     extern number curr_radius;
     vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
       vec4 pixel = Texel(texture, texture_coords );
       pixel.a = (100 - curr_radius + 70)/255;
       return pixel * color;
     }
  ]]

  turn_on_effect = love.graphics.newShader[[
     extern number turn_on_timer;
     extern number random_alpha_number;

     vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
       vec4 pixel = Texel(texture, texture_coords);
       if (turn_on_timer < 7) {
         pixel.a =  random_alpha_number;
       }
       return pixel * color;
     }
  ]]

  invert_effect = love.graphics.newShader[[
     vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
       vec4 pixel = Texel(texture, texture_coords);

       if (mod(texture_coords.x*10, 2) == 0) {
         pixel.r = 0;
         pixel.g = 0;
         pixel.b = 0;
         pixel.a = 1;
       } else {
         pixel.r = 1;
         pixel.g = 1;
         pixel.b = 1;
         pixel.a = 1;
       }
       return pixel;
     }
  ]]
end

local function initTweensAndTimers()
  Timer.every(6, function()
    Timer.tween(2.45, {
      [EnemySkeleton] = {
        currentRadius = EnemySkeleton.endingRadius
      }
    }):finish(function()
      Timer.tween(2.45, {
        [EnemySkeleton] = {
          currentRadius = EnemySkeleton.startingRadius
        }
      })
    end)
  end)

  -- swing
  -- linear enemy
  Timer.every(4, function()
    Timer.tween(2, {
      [SwingEnemySkeleton] = {
        angle = math.rad(360)
      }
    }):finish(function()
      Timer.tween(2, {
        [SwingEnemySkeleton] = {
          angle = math.rad(0)
        }
      })
    end)
  end)

  -- Timer
  Timer.every(0.001, function()
    if game_state == 'play'and lives > 0 then
      if lives > 0 then
        t_ms = t_ms + 1

        if math.floor(t_ms) >= 1000 then
          t_ms = 0
          t_s = t_s + 1
        end

        if t_s > 59 then
          t_s = 0
          t_m = t_m + 1
        end
      end
    end
  end)
end

function onPlayPress(index, custom)
  if custom then
    game_state = 'play'
    current_level = index
    lives = 9
    levels = table.load('custom-levels.lua')
    root_color_table = table.load('custom-levels.lua')[current_level].static_objects
    t_m, t_s, t_ms = 0, 0, 0
    save_as_last_color_table(levels[current_level].static_objects)
    -- reset ball properties
    Ball.current_color = nil
    Ball.color_stack = {}
    Ball.nested_color_stack = {}
    print('plei custom' .. game_state)
  else
    game_state = 'play'
    current_level = 1
    lives = 9
    levels = table.load('test-levels.lua')
    root_color_table = table.load('test-levels.lua')[current_level].static_objects
    t_m, t_s, t_ms = 0, 0, 0
    save_as_last_color_table(levels[current_level].static_objects)
    -- reset ball properties
    Ball.current_color = nil
    Ball.color_stack = {}
    Ball.nested_color_stack = {}
    print('plei ' .. game_state)
  end
end

function onSettingsPress()
  print('high scores in this case')
  game_state = 'high-scores'
end

function onEditorPress()
  print('editor')
  game_state = 'custom-levels'
end

function onEditMapPress(map, premade)
  --
  editor = true
  editing_state = 'normal'
  custom_level_mode = not premade
  --
  if premade then
    editor_file_name = 'test-levels.lua'
  else
    editor_file_name = 'custom-levels.lua'
  end
  --
  if map ~= nil then
    editing_loaded_level = true
    loadLevel(map)
  end
end

function onNewOrLoadedCustomMap(map)
  onEditMapPress(map, false)
  game_state = 'play'
end

function onQuitPress()
  love.event.quit()
end

function onBackPress()
  print('back to main menu')
  game_state = 'menu'
end

function love.load()
  --
  -- love.graphics.setDefaultFilter("nearest")
  --
  math.randomseed(os.time())
  -- init other screens and modals
  MENU.load(onPlayPress, onQuitPress, onSettingsPress, onEditorPress)
  GAME_OVER_MENU.load(onBackPress, onPlayPress, onSettingsPress)
  GAME_WON_MENU.load(onBackPress, onPlayPress, onSettingsPress)
  HIGH_SCORES_MENU.load(onBackPress)
  CUSTOM_LEVELS_MENU.load(onBackPress, onPlayPress, onNewOrLoadedCustomMap)
  EDITOR_MENU.load()
  -- init shaders
  initShaders()
  -- assets etc...
  initAssets()
  -- play intro Sound
  crt_turn_on_sound:play()
  -- curr level
  current_level = 1
  root_color_table = table.load('test-levels.lua')[current_level].static_objects
  save_as_last_color_table(levels[current_level].static_objects)
  -- init player
  -- table.insert(GravityBox.objects, get_new_impulsive_enemy(445, 175))
  -- table.insert(GravityBox.objects, SwingEnemySkeleton)
  table.insert(GravityBox.objects, Ball)
  -- init enemies and other mechanics
  initTweensAndTimers()
end

function love.update(dt)
  impulsive_effect:send("curr_radius", EnemySkeleton.currentRadius)

  Timer.update(dt)
  updateLevel(levels[current_level], dt)
  GravityBox.update(dt)

  -- play state gui
  if game_state == 'play' then
    -- gui update
    updateRunningText(titles, dt)
    if lives <= 0 then
      game_state = 'game-over'
    end
  end

  if editor then
    onEditorUpdate(dt)
  end

  if game_state == 'menu' then
    MENU.update(dt)
  elseif game_state == 'game-over' then
    GAME_OVER_MENU.update(dt)
  elseif game_state == 'game-won' then
    GAME_WON_MENU.update(dt)
  elseif game_state == 'high-scores' then
    HIGH_SCORES_MENU.update(dt)
  elseif game_state == 'custom-levels' then
    CUSTOM_LEVELS_MENU.update(dt)
  end
end

function love.draw()
  if game_state == 'play' then
    effect(function()
      love.graphics.setColor(convertColorRange(29, 175, 163))
      love.graphics.rectangle(
        'fill',
        0,
        0,
        900,
        600
      )
      love.graphics.setColor(255, 255, 255, 255)
      love.graphics.draw(background_sprite, 0, 0, 0)
      -- For Logs
      if debug and not editor then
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
      Indicator.draw()
      drawPlayerLives(lives)
      drawPlayerTimer(t_ms, t_s, t_m)
      drawRunningText(titles)
      -- test
      if editor then
        EDITOR_MENU.draw()
      end
    end)
  elseif game_state == 'menu' then
    effect(function()
      MENU.draw()
    end)
  elseif game_state == 'game-over' then
    effect(function()
      GAME_OVER_MENU.draw()
    end)
  elseif game_state == 'game-won' then
    effect(function()
      GAME_WON_MENU.draw()
    end)
  elseif game_state == 'high-scores' then
    effect(function()
      HIGH_SCORES_MENU.draw()
    end)
  elseif game_state == 'custom-levels' then
    effect(function()
      CUSTOM_LEVELS_MENU.draw()
    end)
  end

  -- editor
  if editor then
    onEditorDraw()
  end
end

function love.wheelmoved(dx, dy)
  if not editor then
    GravityBox.calculateGravity(dx, dy)
  elseif editor then
    onEditorMouseWheel(dx, dy)
  end
end

function love.keypressed(key, scancode, isrepeat)
  if key == 'e' then
    editor = not editor
    --
    -- if editor then
    --   onEditorPress(nil, custom_level_mode)
    -- end
  end

  if not editor then
    -- casual presses
  elseif editor then
    onEditorKeyboardPress(key)
  end

  if game_state == 'menu' then
    MENU.onKeyboardPress(key)
  elseif game_state == 'game-over' then
    GAME_OVER_MENU.onKeyboardPress(key)
  elseif game_state == 'custom-levels' then
    CUSTOM_LEVELS_MENU.onKeyboardPress(key)
  elseif game_state == 'high-scores' then
    HIGH_SCORES_MENU.onKeyboardPress(key)
  end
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

  if not editor then
    drawLevel(levels[current_level])
  end

  for k, o in pairs(GravityBox.objects) do
    if o.static then
      -- todo
    else
      o.draw(o.x + s_margin_x, o.y + s_margin_y)
    end
  end

  -- debug
  if debug then
    love.graphics.rectangle('fill', 0, gravity_point_y, gravity_width, gravity_height)
  end
end

GravityBox.update = function(dt)
  -- angular accel
  GravityBox.angle = GravityBox.angle + GravityBox.angular_vel * dt
  GravityBox.angular_vel = GravityBox.angular_vel - GravityBox.angular_vel * math.min(dt * 1.5, 0.0150)

  -- check raycasts for intersection
  local is_bottom_colliding, bx1, by1 = segmentVsSegment(
    (Ball.x + s_margin_x),
    (Ball.y + s_margin_y),
    (Ball.x + s_margin_x) + math.cos(GravityBox.angle + math.rad(90)) * 900,
    (Ball.y + s_margin_y) + math.sin(GravityBox.angle + math.rad(90)) * 900,
    0,
    gravity_point_y,
    900,
    gravity_point_y
  )

  local is_top_colliding, tx1, ty1 = segmentVsSegment(
    (Ball.x + s_margin_x),
    (Ball.y + s_margin_y),
    (Ball.x + s_margin_x) - math.cos(GravityBox.angle + math.rad(90)) * 900,
    (Ball.y + s_margin_y) - math.sin(GravityBox.angle + math.rad(90)) * 900,
    0,
    gravity_point_y,
    900,
    gravity_point_y
  )

  local is_left_colliding, lx1, ly1 = segmentVsSegment(
    (Ball.x + s_margin_x),
    (Ball.y + s_margin_y),
    (Ball.x + s_margin_x) - math.cos(GravityBox.angle + math.rad(180)) * 900,
    (Ball.y + s_margin_y) - math.sin(GravityBox.angle + math.rad(180)) * 900,
    0,
    gravity_point_y,
    900,
    gravity_point_y
  )

  local is_right_colliding, rx1, ry1 = segmentVsSegment(
    (Ball.x + s_margin_x),
    (Ball.y + s_margin_y),
    (Ball.x + s_margin_x) + math.cos(GravityBox.angle + math.rad(180)) * 900,
    (Ball.y + s_margin_y) + math.sin(GravityBox.angle + math.rad(180)) * 900,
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
end

GravityBox.calculateGravity = function(dx, dy)
  -- GravityBox.prev_delta_angle = GravityBox.angle - GravityBox.prev_angle
  -- GravityBox.prev_angle = GravityBox.angle
  -- GravityBox.angle = GravityBox.angle + (dy * 0.1)
  --
  -- GravityBox.prev_x_gravity = GravityBox.x_gravity
  -- GravityBox.prev_y_gravity = GravityBox.y_gravity
  --
  -- local x_dy, y_dy = dy, dy
  -- local delta_angle = GravityBox.angle - GravityBox.prev_angle
  -- GravityBox.angular_vel = GravityBox.angular_vel + delta_angle
  --
  -- if delta_angle > GravityBox.prev_delta_angle or delta_angle < GravityBox.prev_delta_angle then
  --
  -- end
  GravityBox.angular_vel = GravityBox.angular_vel + 0.5 * dy
end

-- Indicator
Indicator.draw = function()
  love.graphics.draw(
    indicator_sprite,
    Indicator.x,
    Indicator.y,
    0,
    0.5
  )
end

-- Ball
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

  -- temporarily enemy hack
  for k, o in pairs(root_color_table) do
    if o.type == 'impulsive' then
      local is_c_colliding = circleVsBox(
        o.x + 0,
        o.y + 0,
        EnemySkeleton.currentRadius,
        Ball.x + s_margin_x,
        Ball.y + s_margin_y,
        Ball.width/2,
        Ball.height/2
      )
      if is_c_colliding then
        Ball.is_colliding_with_enemy = true
        --
        if Ball.current_color ~= nil then
          print('Before impulsive ' .. Ball.current_color)
          Ball.current_color = nil
          if Ball.is_colliding_with_color == false then
            lives = lives - 1
          end
        end
        --
        Ball.current_color = nil
        Ball.color_stack = {}
        levels[current_level].static_objects = table.load('test-levels.lua')[current_level].static_objects
      else
        --
        Ball.is_colliding_with_enemy = false
      end
    elseif o.type == 'swing' then
      local swing_sat_body1 = getSatBodyforRect({
        x = o.x,
        y = o.y,
        width = o.width,
        height = o.height,
        angle = SwingEnemySkeleton.angle
      })
      local swing_sat_body2 = getSatBodyforRect({
        x = o.x,
        y = o.y,
        width = o.height,
        height = o.width,
        angle = SwingEnemySkeleton.angle
      })
      local ball_sat_body = getSatBodyforRect({
        x = Ball.x + s_margin_x,
        y = Ball.y + s_margin_y,
        angle = 0,
        width = Ball.width,
        height = Ball.height,
      })
      -- polies
      local sat_ball = SAT.new_poly(
        ball_sat_body.position,
        math.rect_vertices(ball_sat_body.position, ball_sat_body.size, ball_sat_body.rot)
      )
      local sat_swing1 = SAT.new_poly(
        swing_sat_body1.position,
        math.rect_vertices(swing_sat_body1.position, swing_sat_body1.size, swing_sat_body1.rot)
      )
      local sat_swing2 = SAT.new_poly(
        swing_sat_body2.position,
        math.rect_vertices(swing_sat_body2.position, swing_sat_body2.size, swing_sat_body2.rot)
      )
      -- checking collisions 2 swing vs 1 ball
      local collide1, mtv_axis1, mtv1 = SAT.is_colliding(sat_ball, sat_swing1, false)
      local collide2, mtv_axis2, mtv2 = SAT.is_colliding(sat_ball, sat_swing2, false)
      -- collision response
      if collide1 or collide2 then
        --
        Ball.is_colliding_with_enemy = true
        --
        if Ball.current_color ~= nil then
          print('Before Swing ' .. Ball.current_color)
          print('Is Enemy colliding ' .. tostring(Ball.is_colliding_with_enemy))
          Ball.current_color = nil
          if Ball.is_colliding_with_color == false then
            lives = lives - 1
          end
        end
        -- push Ball back
        -- local axis
        -- if collide1 then axis = mtv_axis1 end
        -- if collide2 then axis = mtv_axis2 end
        --
        -- local normalized_gravity_vector = vector.normalize({GravityBox.x_gravity, GravityBox.y_gravity})
        -- local angle = lume.angle(
        --   normalized_gravity_vector[1],
        --   normalized_gravity_vector[2],
        --   axis[1],
        --   axis[2]
        -- )
        --
        -- Ball.x = Ball.x - math.cos(angle) * 30
        -- Ball.y = Ball.y - math.cos(angle) * 30
        --
        Ball.current_color = nil
        Ball.color_stack = {}
        levels[current_level].static_objects = table.load('test-levels.lua')[current_level].static_objects
      elseif not collide1 and not collide2 then
        --
        Ball.is_colliding_with_enemy = false
      end
    elseif o.type == 'barricade' or o.type == 'linear' then
      local ball_sat_body = getSatBodyforRect({
        x = Ball.x + s_margin_x,
        y = Ball.y + s_margin_y,
        angle = 0,
        width = Ball.width,
        height = Ball.height,
      })
      local barricade_sat_body = getSatBodyforRect(o)

      local sat_1 = SAT.new_poly(
        ball_sat_body.position,
        math.rect_vertices(ball_sat_body.position, ball_sat_body.size, ball_sat_body.rot)
      )
      local sat_2 = SAT.new_poly(
        barricade_sat_body.position,
        math.rect_vertices(barricade_sat_body.position, barricade_sat_body.size, barricade_sat_body.rot)
      )

      local collide, mtv_axis, mtv = SAT.is_colliding(sat_1, sat_2, false)
      if collide then
        --
        if o.type == 'barricade' then
          -- testing rotated object
          -- print('COLLIDE')
          -- print_r(mtv_axis)
          -- print_r(vector.normalize({GravityBox.x_gravity, GravityBox.y_gravity}))
          -- print('Subed vector')
          -- print_r(vector.substract(
          --   vector.normalize({GravityBox.x_gravity, GravityBox.y_gravity}),
          --   mtv_axis
          -- ))
          -- print('========')

          local normalized_gravity_vector = vector.normalize({GravityBox.x_gravity, GravityBox.y_gravity})
          local sub_vector = vector.substract(
            normalized_gravity_vector,
            mtv_axis
          )
          Ball.angle = o.angle

          -- angular velocity style ?
          -- print(lume.angle(
          --   normalized_gravity_vector[1],
          --   normalized_gravity_vector[2],
          --   mtv_axis[1],
          --   mtv_axis[2]
          -- ))
          local angle = lume.angle(
            normalized_gravity_vector[1],
            normalized_gravity_vector[2],
            mtv_axis[1],
            mtv_axis[2]
          )

          GravityBox.x_gravity = GravityBox.x_gravity + math.cos(angle) * 20
          GravityBox.y_gravity = GravityBox.y_gravity + math.sin(angle) * 20

          Ball.x = (Ball.x) + mtv_axis[1]*1
          Ball.y = (Ball.y) + mtv_axis[2]*1

          --
        elseif o.type == 'linear' then
          -- Not with barricado
          Ball.is_colliding_with_enemy = true
          -- remove color or whatever
          if Ball.current_color ~= nil then
            print('Before ' .. Ball.current_color)
            Ball.current_color = nil
            if Ball.is_colliding_with_color == false then
              lives = lives - 1
            end
            -- print('After ' .. Ball.current_color)
          end
          --
          Ball.current_color = nil
          Ball.color_stack = {}
          levels[current_level].static_objects = table.load('test-levels.lua')[current_level].static_objects
        end
      else
        -- mgoni
        Ball.is_colliding_with_enemy = false
      end
    end
  end

  -- Gravity
  local o = Ball
  if (o.y + s_margin_y) <= 415 and (o.y + s_margin_y) >= 185 then
    o.y = o.y + GravityBox.y_gravity * dt
  else
    o.sticking = 1
    if (o.y + s_margin_y) >= 400 then
      o.y = o.y - 2
      GravityBox.y_gravity = 0
    elseif (o.y + s_margin_y) <= 200 then
      o.y = o.y + 2
      GravityBox.y_gravity = 0
    end
  end

  if (o.x + s_margin_x) >= 335 and (o.x + s_margin_x) <= 565 then
    o.x = o.x + GravityBox.x_gravity * dt
  else
    o.sticking = 1
    if (o.x + s_margin_x) <= 335 then
      o.x = o.x + 2
      GravityBox.x_gravity = 0
    elseif (o.x + s_margin_x) >= 475 then
      o.x = o.x - 2
      GravityBox.x_gravity = 0
    end
  end
end

Ball.drawGradient = function(x, y)
  local grad_width = Ball.width / #Ball.color_stack
  local grad_height = Ball.height

  if #Ball.color_stack ~= #recipes[current_level] then
    for index, id in pairs(Ball.color_stack) do
      local value = Ball.nested_color_stack[id]
      local r, g, b, a = convertColorRange(value.color[1], value.color[2], value.color[3], nil)
      love.graphics.setColor(r, g, b, a)
      love.graphics.polygon('fill', getPolyForRect({
         x = x + (index - 1) * grad_width,
         y = y,
         width = grad_width,
         height = grad_height,
         angle = 0
      }))
      love.graphics.setColor(255, 255, 255, 255)
    end
  elseif #Ball.color_stack == #recipes[current_level] then
    -- recipe is built then
    love.graphics.setColor(convertColorRange(97, 56, 156))
    love.graphics.polygon('fill', getPolyForRect({
       x = x,
       y = y,
       width = Ball.width,
       height = Ball.height,
       angle = 0
    }))
    love.graphics.setColor(255, 255, 255, 255)
  end
end

Ball.draw = function(x, y)
  if #Ball.color_stack > 0 then
    Ball.drawGradient(x, y)
  end

  love.graphics.setColor(0, 0, 0, 1)

  local sat_body = getSatBodyforRect({
    x = x,
    y = y,
    width = Ball.width,
    height = Ball.height,
    angle = Ball.angle
  })

  local vertices = math.rect_vertices(sat_body.position, sat_body.size, sat_body.rot)
  local v = {}
  for i=1, #vertices do
    table.insert(v, vertices[i][1])
    table.insert(v, vertices[i][2])
  end

  love.graphics.polygon("line", v)
  -- love.graphics.rectangle(
  --   'line',
  --    x,
  --    y,
  --    Ball.width,
  --    Ball.height
  --  )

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

    -- test
    -- love.graphics.line(
    --   x,
    --   y,
    --   x - math.cos(GravityBox.angle + math.rad(135)) * 900,
    --   y - math.sin(GravityBox.angle + math.rad(135)) * 900
    -- )
  end

  love.graphics.setColor(255, 255, 255, 255)
end

Ball.handleColorCollision = function(index, object, dt)
  --
  local ball_sat_body = getSatBodyforRect({
     x = Ball.x + s_margin_x,
     y = Ball.y + s_margin_y,
     angle = 0,
     width = Ball.width,
     height = Ball.height,
  })
  local color_sat_body = getSatBodyforRect(object)
  --
  local sat_ball = SAT.new_poly(
     ball_sat_body.position,
     math.rect_vertices(ball_sat_body.position, ball_sat_body.size, ball_sat_body.rot)
  )
  local sat_color = SAT.new_poly(
     color_sat_body.position,
     math.rect_vertices(color_sat_body.position, color_sat_body.size, color_sat_body.rot)
  )
  --
  local collide, mtv_axis, mtv = SAT.is_colliding(sat_ball, sat_color, false)
  --
  if collide and Ball.is_colliding_with_enemy == false then
    --
    Ball.is_colliding_with_color = true
    --
    Ball.nested_color_stack[object.id] = object
    --
    if Ball.current_color ~= nil then
      local current_color_index = lume.find(recipes[current_level], Ball.current_color)
      local collided_color_index = lume.find(recipes[current_level], object.id)
      if checkIfIsCorrectColor(object.id) then
        -- play sound
        pickup_sound:play()
        --
        save_as_last_color_table(levels[current_level].static_objects)
        table.remove(levels[current_level].static_objects, index)
        Ball.current_color = object.id
        table.insert(Ball.color_stack, object.id)
        -- hecky way or shortcut
        -- Ball.nested_color_stack[object.id] = object
        -- table.insert(Ball.nested_color_stack, object)
      else
        -- play sound
        hurt_sound:play()
        --
        local last_color_table = get_last_color_table()
        levels[current_level].static_objects = last_color_table
        Ball.current_color = Ball.color_stack[#Ball.color_stack - 1] -- maybe throws error
        table.remove(Ball.color_stack, #Ball.color_stack)
        -- table.remove(Ball.nested_color_stack, #Ball.color_stack)
        save_as_last_color_table(levels[current_level].static_objects)
      end
    else
      -- play sound
      -- pickup_sound:play()
      --
      save_as_last_color_table(levels[current_level].static_objects)
      Ball.current_color = object.id
      table.insert(Ball.color_stack, object.id)
      -- table.insert(Ball.nested_color_stack, object)
      table.remove(levels[current_level].static_objects, index)
    end
  -- not colliding with color
  else
    Ball.is_colliding_with_color = false
  end
end

Ball.handlePortalCollision = function(index, object, dt)
  --
  local ball_sat_body = getSatBodyforRect({
     x = Ball.x + s_margin_x,
     y = Ball.y + s_margin_y,
     angle = 0,
     width = Ball.width,
     height = Ball.height,
  })
  local portal_sat_body = getSatBodyforRect(object)
  --
  local sat_ball = SAT.new_poly(
     ball_sat_body.position,
     math.rect_vertices(ball_sat_body.position, ball_sat_body.size, ball_sat_body.rot)
  )
  local sat_portal = SAT.new_poly(
     portal_sat_body.position,
     math.rect_vertices(portal_sat_body.position, portal_sat_body.size, portal_sat_body.rot)
  )
  --
  local collide, mtv_axis, mtv = SAT.is_colliding(sat_ball, sat_portal, false)
  --
  if collide then
    local recipe = recipes[current_level]
    local s1, s2 = table.concat(Ball.color_stack, ''), table.concat(recipe)
    if s1 == s2 then
      if current_level == 6 then
        saveScore(t_m, t_s, t_ms)
        HIGH_SCORES_MENU.scores = table.load('high-scores.lua')
        --
        game_state = 'game-won'
      else
        powerup_sound:play()
        --
        current_level = current_level + 1
        Ball.color_stack = {}
        Ball.nested_color_stack = {}
        Ball.current_color = nil
        -- save current new level table WAS BUG :d
        root_color_table = table.load('test-levels.lua')[current_level].static_objects
        save_as_last_color_table(levels[current_level].static_objects)
        -- update gui
        Indicator.x = (current_level - 1) * 150 + 32
      end
    end
  end
end

-- Level and Enemy stuff
-- Enemy
function get_new_impulsive_enemy(x, y)
  local imp_enemy = copy(EnemySkeleton)
  imp_enemy.x = x
  imp_enemy.y = y
  return imp_enemy
end

function draw_impulsive_enemy(imp_enemy)
  love.graphics.setColor(convertColorRange(240, 240, 236))
  love.graphics.circle(
    'fill',
    imp_enemy.x,
    imp_enemy.y,
    EnemySkeleton.currentRadius
  )
  love.graphics.setColor(255, 255, 255, 255)
end

function update_impulsive_enemy(imp_enemy, dt)
end

-- linear
function calculateDirection(lin_enemy)
  local x, y
  x = math.cos(lin_enemy.angle + math.rad(90))
  y = math.sin(lin_enemy.angle + math.rad(90))

  print('ox ' .. lin_enemy.x .. ' x ' .. x)
  print('oy ' .. lin_enemy.y .. ' y ' .. y)
end

function update_linear_enemy(lin_enemy, dt)
  local linear_speed_x = lin_enemy.speed * math.cos(lin_enemy.angle + math.rad(90)) * 3
  local linear_speed_y = lin_enemy.speed * math.sin(lin_enemy.angle + math.rad(90)) * 3

  lin_enemy.x = lin_enemy.x + linear_speed_x * dt
  lin_enemy.y = lin_enemy.y + linear_speed_y * dt

  if lin_enemy.x >= 550 then
    lin_enemy.x = 330
  elseif lin_enemy.x <= 325 then
    lin_enemy.x = 330
  end

  if lin_enemy.y <= 175 then
    lin_enemy.y = 180
  elseif lin_enemy.y >= 550 then
    lin_enemy.y = 180
  end
end

function draw_linear_enemy(lin_enemy)
  love.graphics.push()

  -- love.graphics.translate(lin_enemy.x, lin_enemy.y)
  -- love.graphics.rotate(math.abs(lin_enemy.angle))
  -- love.graphics.translate(-lin_enemy.x - lin_enemy.width/2, -lin_enemy.y - lin_enemy.height/2)

  -- draw polygon
  love.graphics.setColor(convertColorRange(240, 240, 236))
  love.graphics.polygon('fill', getPolyForRect(lin_enemy))
  love.graphics.setColor(255, 255, 255, 255)

  love.graphics.pop()

  if debug then
    love.graphics.line(
      lin_enemy.x + lin_enemy.width/2,
      lin_enemy.y + lin_enemy.height/2,
      lin_enemy.x + lin_enemy.width/2 + math.cos(lin_enemy.angle + math.rad(90)) * 100,
      lin_enemy.y + lin_enemy.height/2 + math.sin(lin_enemy.angle + math.rad(90)) * 100
    )
  end
end

function draw_swing_enemy(swg_enemy)
  love.graphics.push()
  --
  love.graphics.setColor(convertColorRange(240, 240, 236))
  love.graphics.polygon(
    'fill',
    getPolyForRect({
      x = swg_enemy.x,
      y = swg_enemy.y,
      height = swg_enemy.height,
      width = swg_enemy.width,
      angle = SwingEnemySkeleton.angle,
    })
  )
  love.graphics.polygon(
    'fill',
    getPolyForRect({
      x = swg_enemy.x,
      y = swg_enemy.y,
      height = swg_enemy.width,
      width = swg_enemy.height,
      angle = SwingEnemySkeleton.angle,
    })
  )
  love.graphics.setColor(255, 255, 255, 255)
  --
  love.graphics.pop()
end

function update_swing_enemy(swg_enemy, dt)
end

-- Barricado
function update_barricade_enemy(barricade, dt)
end

function draw_barricade_enemy(barricade)
  love.graphics.push()

  -- love.graphics.translate(barricade.x, barricade.y)
  -- love.graphics.rotate(math.abs(barricade.angle))
  -- love.graphics.translate(-barricade.x - barricade.width/2, -barricade.y - barricade.height/2)
  love.graphics.setColor(0, 0, 0, .9)

  love.graphics.polygon('fill', getPolyForRect(barricade))

  love.graphics.setColor(255, 255, 255, 255)

  love.graphics.pop()
end

-- Level/map
function drawColorObject(object)
  local r, g, b, a = object.color[1], object.color[2], object.color[3], nil
  love.graphics.setColor(convertColorRange(r, g, b, a))


  love.graphics.polygon('fill', getPolyForRect(object))
  -- love.graphics.rectangle(
  --   'fill',
  --    object.x,
  --    object.y,
  --    15,
  --    15
  --  )

   love.graphics.setColor(255, 255, 255, 255)
end

function drawPortalObject(object)
  local r, g, b, a = object.color[1], object.color[2], object.color[3], nil
  love.graphics.setColor(convertColorRange(r, g, b, a))

  love.graphics.polygon('fill', getPolyForRect(object))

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

  -- static objects because of color objects reseting
  for k1, object in pairs(root_color_table) do
    if object.type == 'impulsive' then
      love.graphics.setShader(impulsive_effect)
      draw_impulsive_enemy(object)
      love.graphics.setShader()
    elseif object.type == 'linear' then
      love.graphics.setShader(impulsive_effect)
      draw_linear_enemy(object)
      love.graphics.setShader()
    elseif object.type == 'swing' then
      draw_swing_enemy(object)
    elseif object.type == 'barricade' then
      draw_barricade_enemy(object)
    end
  end
end

function updateLevel(level, dt)
  -- for k, v in pairs(level) do
  --   if #v > 0 then
  --     for index, object in pairs(v) do
  --       if object.type == 'linear' then
  --         update_linear_enemy(object, dt)
  --       elseif object.type == 'swing' then
  --         update_swing_enemy(object, dt)
  --       elseif object.type == 'impulsive' then
  --         update_impulsive_enemy(object, dt)
  --       end
  --     end
  --   end
  -- end
  for k, object in pairs(root_color_table) do
    if object.type == 'linear' then
      update_linear_enemy(object, dt)
    elseif object.type == 'swing' then
      update_swing_enemy(object, dt)
    elseif object.type == 'impulsive' then
      update_impulsive_enemy(object, dt)
    end
  end
end

-- Utilities
function checkIfIsCorrectColor(color)
  local recipe = recipes[current_level]

  local possible_color_stack = (copy(Ball.color_stack))
  table.insert(possible_color_stack, color)

  -- print('Before reverse')
  -- print_r(possible_color_stack)

  local compare_recipe = lume.slice(recipe, 1, #possible_color_stack)
  local s1, s2 = table.concat(possible_color_stack, ''), table.concat(compare_recipe)

  -- print(s1 .. ' ---- ' .. s2)
  if s2 ~= s1 then
    return false
  end
  return true
end

function revert_table(t)
  local reverted_table = {}
  for i = #t, 1, -1 do
    print(t[i])
    table.insert(reverted_table, t[i])
  end
  print_r(reverted_table)
  return reverted_table
end

function reset_stat_table()
end

function save_as_last_color_table(table)
  last_color_table = copy(table)
end

function get_last_color_table()
  if last_color_table ~= nil then
    return last_color_table
  end
  return {}
end

-- high scores and stuff
local months = {
  'jan',
  'feb',
  'mar',
  'apr',
  'may',
  'jun',
  'jul',
  'aug',
  'sep',
  'oct',
  'nov',
  'dec'
}

local days = {
  'sunday',
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday'
}

function saveScore(t_m, t_s, t_ms)
  local date = os.date("%x") .. " " .. os.date("%X")

  local new_score = {
    ['t_m'] = t_m,
    ['t_s'] = t_s,
    ['t_ms'] = t_ms,
    ['date'] = date,
  }

  local current_high_score_table = table.load('high-scores.lua') or {}
  table.insert(current_high_score_table, new_score)
  current_high_score_table = lume.sort(current_high_score_table, function(a, b)
    return (a.t_m + a.t_s + a.t_ms*0.001) < (b.t_m + b.t_s + b.t_ms*0.001)
  end)

  table.save(current_high_score_table, 'high-scores.lua')
end
