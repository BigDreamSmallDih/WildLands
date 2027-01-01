class_name FlatWorld
extends WorldQuery
## Dunia datar dengan satu kolam bundar, untuk Milestone 0 dan test.

const SHORE_INSET: float = 0.05
const POND_DEPTH: float = 0.5

var pond_center: Vector2  ## bidang XZ
var pond_radius: float


func _init(p_pond_center := Vector2(20.0, 0.0), p_pond_radius: float = 5.0) -> void:
	pond_center = p_pond_center
	pond_radius = p_pond_radius


func height(_x: float, _z: float) -> float:
	return 0.0


func biome(_x: float, _z: float) -> StringName:
	return &"grassland"


func water_depth(x: float, z: float) -> float:
	return POND_DEPTH if Vector2(x, z).distance_to(pond_center) <= pond_radius else 0.0


func temperature(_x: float, _z: float) -> float:
	return 24.0


func find_water(from: Vector3, max_radius: float) -> Variant:
	if pond_radius <= 0.0:
		return null
	if max_radius >= 0.0 and water_depth(from.x, from.z) > 0.0:
		return Vector3(from.x, 0.0, from.z)
	var offset: Vector2 = Vector2(from.x, from.z) - pond_center
	var reach: float = maxf(pond_radius - SHORE_INSET, 0.0)
	var point: Vector2 = pond_center + offset.limit_length(reach)
	var target := Vector3(point.x, 0.0, point.y)
	return target if Vector2(from.x, from.z).distance_to(point) <= max_radius else null
