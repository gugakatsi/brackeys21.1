require 'utils'

local level_placeholder = {
  static_objects = {},
  dynamic_objects = {},
}

local levels_placeholder_array = { level_placeholder }

levels = table.load('test-levels.lua') or levels_placeholder_array
