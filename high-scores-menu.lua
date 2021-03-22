local HIGH_SCORES_MENU = {}

HIGH_SCORES_MENU.background_sprite = love.graphics.newImage('assets/background-high-scores.png')
HIGH_SCORES_MENU.background_sound = {}

HIGH_SCORES_MENU.running_text_titles = {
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

-- fake high Scores
HIGH_SCORES_MENU.scores = {}
-- format
-- {
--   ['date'] = '12 Mar 2021 8:04 pm',
--   ['t_m'] = 5,
--   ['t_s'] = 30,
--   ['t_ms'] = 563
-- },

HIGH_SCORES_MENU.onBackPress = {}

function HIGH_SCORES_MENU.load(onBackPress)
  HIGH_SCORES_MENU.scores = table.load('high-scores.lua') or {}
  HIGH_SCORES_MENU.scores = lume.sort(HIGH_SCORES_MENU.scores, function(a, b)
    return (a.t_m + a.t_s + a.t_ms*0.001) < (b.t_m + b.t_s + b.t_ms*0.001)
  end)

  HIGH_SCORES_MENU.onBackPress = onBackPress
end

function HIGH_SCORES_MENU.update(dt)
  updateRunningText(HIGH_SCORES_MENU.running_text_titles, dt)
end

function HIGH_SCORES_MENU.draw()
  -- background
  love.graphics.draw(
    HIGH_SCORES_MENU.background_sprite,
    0,
    0,
    0
  )
  --
  love.graphics.setFont(default_font)
  local row = 1
  local alt_index = 1
  for index, score in pairs(HIGH_SCORES_MENU.scores) do
    -- background rect
    love.graphics.setColor(1, 1, 1, 0.97)
    love.graphics.rectangle(
      'fill',
      100 + (row - 1) * 232,
      150 + (alt_index - 1) * 100,
      196,
      66
    )
    -- text
    love.graphics.setColor(0, 0, 0, 1)
    HIGH_SCORES_MENU.drawTimer(
      {
        116 + (row - 1) * 232,
        150 + (alt_index - 1) * 100 + 16
      },
      score.t_ms,
      score.t_s,
      score.t_m
    )
    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.print(
      score.date,
      116 + (row - 1) * 232,
      150 + (alt_index - 1) * 100 + 36
    )
    -- index num on right
    love.graphics.print(
      "#" .. index,
      270 + (row - 1) * 232,
      150 + (alt_index - 1) * 100 + 24
    )

    alt_index = alt_index + 1

    -- row and y
    if index%3 == 0 then
      row = row + 1
      alt_index = 1
    end
  end
  --
  love.graphics.setFont(tv_font)
  drawRunningText(HIGH_SCORES_MENU.running_text_titles)
end

HIGH_SCORES_MENU.onKeyboardPress = function(key)
  if key == 'escape' then
    HIGH_SCORES_MENU.onBackPress()
  end
end

-- private funcs

HIGH_SCORES_MENU.drawTimer = function(pos, t_ms, t_s, t_m)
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

  -- love.graphics.setFont(tv_font)
  love.graphics.print(
    'Time ' .. min_str .. ':' .. sec_str .. ':' .. mili_sec_str,
    pos[1],
    pos[2]
  )
end

return HIGH_SCORES_MENU
