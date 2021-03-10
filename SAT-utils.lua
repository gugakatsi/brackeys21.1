function getPolyForRect(rect)
  local sat_body = getSatBodyforRect(rect)
  local vertices = math.rect_vertices(sat_body.position, sat_body.size, sat_body.rot)
  local v = {}
  for i=1, #vertices do
    table.insert(v,vertices[i][1])
    table.insert(v, vertices[i][2])
  end

  return v
end

function getSatBodyforRect(rect)
  return {
    position = {
      rect.x,
      rect.y
    },
    size = {
      rect.width,
      rect.height
    },
    rot = rect.angle,
    type = "poly"
  }
end

function math.rect_vertices(position, size, rotation)
  local vertices = {}
  local v = {}
  local w = size[1]/2
  local h = size[2]/2
  v1 = vector.rotate({ position[1]-w, position[2] - h}, position, rotation)
  v2 = vector.rotate({ position[1]+w, position[2] - h}, position, rotation)
  v3 = vector.rotate({position[1]+w, position[2] + h}, position, rotation)
  v4 = vector.rotate({position[1]-w,  position[2] + h}, position, rotation)

  table.insert(vertices, v1)
  table.insert(vertices, v2)
  table.insert(vertices, v3)
  table.insert(vertices, v4)
  return vertices
end

function poly_regular(n, r, origin)
  local poly = {}
  local angle = -math.rad(360/n)

  local v1 = {origin[1] + r, origin[2]}

  table.insert(poly, v1[1])
  table.insert(poly, v1[2])

  for i= 2 , n do
    local v2 = vector.rotate(v1, origin, angle*(i-1))
    table.insert(poly, v2[1])
    table.insert(poly, v2[2])
  end

  return {vertices = poly, position = origin}
end
