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
HIGH_SCORES_MENU.scores = {
  {
    ['date'] = '12 Mar 2021 8:04 pm',
    ['t_m'] = 5,
    ['t_s'] = 30,
    ['t_ms'] = 563
  },
  {
    ['date'] = '15 Mar 2021 11:04 pm',
    ['t_m'] = 6,
    ['t_s'] = 50,
    ['t_ms'] = 221
  },
  {
    ['date'] = '12 May 2021 6:14 am',
    ['t_m'] = 8,
    ['t_s'] = 30,
    ['t_ms'] = 120
  }
}

function HIGH_SCORES_MENU.load(onBackPress)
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
  for index, score in pairs(HIGH_SCORES_MENU.scores) do
    -- background rect
    love.graphics.setColor(1, 1, 1, 0.97)
    love.graphics.rectangle(
      'fill',
      100,
      150 + (index - 1) * 100,
      196,
      66
    )
    -- text
    love.graphics.setColor(0, 0, 0, 1)
    HIGH_SCORES_MENU.drawTimer(
      {
        116,
        150 + (index - 1) * 100 + 16
      },
      score.t_ms,
      score.t_s,
      score.t_m
    )
    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.print(
      score.date,
      116,
      150 + (index - 1) * 100 + 36
    )
    -- index num on right
    love.graphics.print(
      "#" .. index,
      270,
      150 + (index - 1) * 100 + 24
    )
  end
  --
  love.graphics.setFont(tv_font)
  drawRunningText(HIGH_SCORES_MENU.running_text_titles)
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
