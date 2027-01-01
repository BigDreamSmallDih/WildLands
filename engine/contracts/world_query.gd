@abstract
class_name WorldQuery
extends RefCounted
## Kontrak: pertanyaan tentang lingkungan. Satuan meter dan derajat Celsius.
## Data dunia (termasuk air) hanya dimiliki implementasi kontrak ini.


@abstract func height(x: float, z: float) -> float


@abstract func biome(x: float, z: float) -> StringName


@abstract func water_depth(x: float, z: float) -> float


@abstract func temperature(x: float, z: float) -> float


## Titik air terdekat yang bisa dipakai minum (Vector3, water_depth > 0),
## atau null bila tidak ada dalam max_radius. Bila from sudah di air, from dikembalikan.
@abstract func find_water(from: Vector3, max_radius: float) -> Variant
