class_name SpeciesDef
extends Resource
## Kontrak: definisi spesies. Mesh diisi Gemini, parameter diisi Muse di file .tres.
## Kecepatan m/s, jarak meter, laju per detik simulasi, kebutuhan 0..1.
## Nilai 0 berarti tidak dipakai spesies itu.

@export var species_id: StringName
@export var lod_meshes: Array[Mesh] = []

@export_group("Gerak dan persepsi")
@export var walk_speed: float = 0.0
@export var run_speed: float = 0.0
@export var perception_radius: float = 0.0
@export var social_radius: float = 0.0

@export_group("Kebutuhan")
@export var hunger_rate: float = 0.0
@export var thirst_rate: float = 0.0
@export var energy_drain_rate: float = 0.0
@export var energy_regen_rate: float = 0.0
@export var eat_rate: float = 0.0  ## penurunan hunger saat makan
@export var drink_rate: float = 0.0  ## penurunan thirst saat minum

@export_group("Ambang")
@export var hungry_at: float = 0.0
@export var thirsty_at: float = 0.0
@export var tired_at: float = 0.0

@export_group("Eksperimen")
## Hanya untuk parameter yang belum pasti. Kunci snake_case; pindahkan ke field bila sudah tetap.
@export var extra: Dictionary[StringName, float] = {}
