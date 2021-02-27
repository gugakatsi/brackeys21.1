require 'utils'

local level1 = {
  static_objects = {
    -- {
    --   item_name = 'portal',
    --   x = 500,
    --   y = 250,
    --   width = 35,
    --   height = 35,
    --   color = function() return 97, 56, 156 end,
    --   recipe = {
    --     'red',
    --     'green',
    --     'blue',
    --   }
    -- },
    -- {
    --   item_name = 'color',
    --   id = 'green',
    --   color = function() return 127, 255, 127 end,
    --   x = math.random(325, 550),
    --   y = math.random(175, 200),
    --   width = 15,
    --   height = 15
    -- },
    -- {
    --   item_name = 'color',
    --   id = 'red',
    --   color = function() return 254, 114, 114 end,
    --   x = math.random(325, 400),
    --   y = math.random(150, 450),
    --   width = 15,
    --   height = 15
    -- },
    -- {
    --   item_name = 'color',
    --   id = 'blue',
    --   color = function() return 127, 127, 255 end,
    --   x = math.random(425, 550),
    --   y = math.random(50, 350),
    --   width = 15,
    --   height = 15
    -- }
  },
  dynamic_objects = {},
}

local level2 = {}

local level3 = {}

local level4 = {}

levels = {
  table.load('test-levels.lua'),
  level2,
  level3,
  level4
}
