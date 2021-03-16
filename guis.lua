function drawPlayerLives(lives)
  love.graphics.setFont(tv_font)
  love.graphics.print(
    'Lives x' .. lives,
    750,
    32
  )
end

function drawPlayerTimer(t_ms, t_s, t_m)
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

-- running title
function updateRunningText(titles, dt)
  for index, title_object in pairs(titles) do
    title_object.x = (title_object.x + 30 * dt) % (love.graphics.getWidth() + 400)
  end
end

function drawRunningText(titles, error)
  love.graphics.setColor(convertColorRange(0, 255, 0))
  if error then love.graphics.setColor(1, 0, 0) end
  for index, title_object in pairs(titles) do
    love.graphics.print(
      title_object.title,
      title_object.x,
      title_object.y
    )
  end
  love.graphics.setColor(255, 255, 255, 255)
end
