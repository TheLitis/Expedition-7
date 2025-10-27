--!strict

export type CylinderArea = {
	shape: "cylinder",
	center: Vector3,
	radius: number,
	height: number,
}

export type PolygonArea = {
	shape: "polygon",
	height: number,
	vertices: { Vector3 },
}

export type BoxArea = {
	shape: "box",
	min: Vector3,
	max: Vector3,
}

export type PlayableArea = CylinderArea | PolygonArea | BoxArea

local Geo = {}

function Geo.pointInAABB(point: Vector3, min: Vector3, max: Vector3): boolean
	return point.X >= min.X and point.Y >= min.Y and point.Z >= min.Z
		and point.X <= max.X and point.Y <= max.Y and point.Z <= max.Z
end

function Geo.pointInPolygonXZ(point: Vector3, vertices: { Vector3 }): boolean
	local windingNumber = 0
	for i = 1, #vertices do
		local v1 = vertices[i]
		local v2 = vertices[(i % #vertices) + 1]
		if v1.Z <= point.Z then
			if v2.Z > point.Z and ((point.X - v1.X) * (v2.Z - v1.Z) - (v2.X - v1.X) * (point.Z - v1.Z)) > 0 then
				windingNumber += 1
			end
		else
			if v2.Z <= point.Z and ((point.X - v1.X) * (v2.Z - v1.Z) - (v2.X - v1.X) * (point.Z - v1.Z)) < 0 then
				windingNumber -= 1
			end
		end
	end
	return windingNumber ~= 0
end

function Geo.distanceFromCylinderEdge(point: Vector3, center: Vector3, radius: number): number
	local planarPoint = Vector3.new(point.X, center.Y, point.Z)
	return (planarPoint - center).Magnitude - radius
end

function Geo.evaluatePlayable(area: PlayableArea, point: Vector3): (boolean, number)
	if area.shape == "cylinder" then
		local dist = Geo.distanceFromCylinderEdge(point, area.center, area.radius)
		local insideHeight = math.abs(point.Y - area.center.Y) <= area.height * 0.5
		return dist <= 0 and insideHeight, dist
	elseif area.shape == "polygon" then
		local inside = Geo.pointInPolygonXZ(point, area.vertices) and math.abs(point.Y - area.vertices[1].Y) <= area.height * 0.5
		if inside then
			return true, 0
		end
		local minDist = math.huge
		for _, vertex in ipairs(area.vertices) do
			local dist = (Vector3.new(point.X, vertex.Y, point.Z) - vertex).Magnitude
			if dist < minDist then
				minDist = dist
			end
		end
		return false, minDist
	elseif area.shape == "box" then
		local inside = Geo.pointInAABB(point, area.min, area.max)
		local dx = math.max(area.min.X - point.X, 0, point.X - area.max.X)
		local dy = math.max(area.min.Y - point.Y, 0, point.Y - area.max.Y)
		local dz = math.max(area.min.Z - point.Z, 0, point.Z - area.max.Z)
		local dist = math.sqrt(dx * dx + dy * dy + dz * dz)
		return inside, dist
	end
	return false, math.huge
end

return Geo
