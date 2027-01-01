class_name FlatWorld
extends WorldQuery
## Dunia datar untuk Milestone 0 dan test.


func height(_x: float, _z: float) -> float:
	return 0.0


func biome(_x: float, _z: float) -> StringName:
	return &"grassland"


func water_depth(_x: float, _z: float) -> float:
	return 0.0


func temperature(_x: float, _z: float) -> float:
	return 24.0
