function drawPlayerLives()
  love.graphics.setFont(tv_font)
  love.graphics.print(
    'Lives x9',
    750,
    32
  )
end

function drawPlayerTimer()
  love.graphics.setFont(tv_font)
  love.graphics.print(
    'Time 00:00:00',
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

function drawRunningText(titles)
  love.graphics.setColor(convertColorRange(0, 255, 0))
  for index, title_object in pairs(titles) do
    love.graphics.print(
      title_object.title,
      title_object.x,
      title_object.y
    )
  end
  love.graphics.setColor(255, 255, 255, 255)
end
