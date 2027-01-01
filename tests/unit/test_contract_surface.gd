extends WlTestCase
## Test permukaan kontrak antarsistem v0 (M0-03), gaya WlTestCase.
## Melengkapi tests/unit/test_core.gd (M0-02) yang memakai gaya runner lama.
## Disesuaikan dengan revisi kontrak ea2ac7a (AnimState, field bertipe SpeciesDef,
## WeatherState.hour dihapus, find_water, SimEvents.drank/state_changed, get_species).

func test_weather_state_nilai_awal() -> void:
	var weather := WeatherState.new()
	is_equal(weather.rain, 0.0, "hujan")
	is_equal(weather.cloud, 0.0, "awan")
	is_equal(weather.wind, Vector2.ZERO, "angin")
	is_null(weather.get("hour"), "jam bukan milik WeatherState; pakai SimClock.hour()")


func test_species_def_nilai_awal() -> void:
	var species := SpeciesDef.new()
	is_equal(species.species_id, &"", "species_id")
	is_empty(species.lod_meshes, "lod_meshes")
	is_empty(species.extra, "extra")
	is_equal(species.walk_speed, 0.0, "walk_speed")
	is_equal(species.perception_radius, 0.0, "perception_radius")
	is_equal(species.hungry_at, 0.0, "hungry_at")
	is_null(species.get("needs"), "needs sudah diganti extra")


func test_species_def_menyimpan_parameter() -> void:
	var species := SpeciesDef.new()
	species.species_id = &"animal_deer"
	species.walk_speed = 1.6
	species.eat_rate = 0.1
	species.extra[&"scratch"] = 1.5
	is_equal(species.species_id, &"animal_deer", "species_id")
	is_equal(species.walk_speed, 1.6, "walk_speed")
	is_equal(species.eat_rate, 0.1, "eat_rate")
	is_equal(species.extra[&"scratch"], 1.5, "extra")


func test_anim_state_nilai_tetap() -> void:
	# Kontrak: nilai baru hanya ditambah di akhir, angka lama tidak boleh bergeser.
	is_equal(AnimState.Value.IDLE, 0, "IDLE")
	is_equal(AnimState.Value.WALK, 1, "WALK")
	is_equal(AnimState.Value.RUN, 2, "RUN")
	is_equal(AnimState.Value.EAT, 3, "EAT")
	is_equal(AnimState.Value.DRINK, 4, "DRINK")
	is_equal(AnimState.Value.REST, 5, "REST")
	is_equal(AnimState.Value.ALERT, 6, "ALERT")


func test_species_snapshot_add_dan_consistent() -> void:
	var snapshot := SpeciesSnapshot.new()
	is_equal(snapshot.count(), 0, "awal kosong")
	snapshot.add(7, Vector3(1.0, 0.0, 2.0), 0.5, 1.25, AnimState.Value.EAT, 0.25)
	is_equal(snapshot.count(), 1, "satu entitas")
	is_true(snapshot.is_consistent(), "panjang semua array sejajar")
	is_equal(snapshot.ids[0], 7)
	is_equal(snapshot.positions[0], Vector3(1.0, 0.0, 2.0))
	is_almost_equal(snapshot.headings[0], 0.5)
	is_almost_equal(snapshot.scales[0], 1.25)
	is_equal(snapshot.anim_states[0], AnimState.Value.EAT)
	is_almost_equal(snapshot.anim_phases[0], 0.25)
	snapshot.add(8, Vector3.ZERO, 0.0)
	is_equal(snapshot.anim_states[1], AnimState.Value.IDLE, "state bawaan IDLE")
	is_true(snapshot.is_consistent(), "tetap sejajar setelah tambah kedua")


func test_get_species_tidak_mengubah_snapshot() -> void:
	var snapshot := SimSnapshot.new()
	is_null(snapshot.get_species(&"deer"), "spesies tak dikenal = null")
	is_equal(snapshot.species.size(), 0, "membaca tidak menambah entri")
	var deer: SpeciesSnapshot = snapshot.for_species(&"deer")
	is_equal(snapshot.get_species(&"deer"), deer, "entri yang sama")
	is_null(snapshot.get_species(&"wolf"), "nama salah = null")
	is_equal(snapshot.species.size(), 1, "for_species tetap membuat entri")


func test_sim_events_meneruskan_id_entitas() -> void:
	var events := SimEvents.new()
	var log: Array = []
	events.born.connect(func(id: int, species_id: StringName) -> void:
		log.append("lahir:%d:%s" % [id, species_id]))
	events.died.connect(func(id: int, species_id: StringName, cause: StringName) -> void:
		log.append("mati:%d:%s:%s" % [id, species_id, cause]))
	events.ate.connect(func(eater_id: int, food_id: int) -> void:
		log.append("makan:%d:%d" % [eater_id, food_id]))
	events.born.emit(1, &"deer")
	events.died.emit(1, &"deer", &"hunger")
	events.ate.emit(2, 3)
	is_equal(log, ["lahir:1:deer", "mati:1:deer:hunger", "makan:2:3"], "urutan dan isi peristiwa")


func test_sim_events_drank_dan_state_changed() -> void:
	var events := SimEvents.new()
	var log: Array = []
	events.drank.connect(func(drinker_id: int, position: Vector3) -> void:
		log.append([drinker_id, position]))
	events.state_changed.connect(func(id: int, from_state: StringName, to_state: StringName) -> void:
		log.append([id, from_state, to_state]))
	events.drank.emit(4, Vector3(16.0, 0.0, 0.0))
	events.state_changed.emit(4, &"exploring", &"searching_food")
	is_equal(log, [[4, Vector3(16.0, 0.0, 0.0)], [4, &"exploring", &"searching_food"]], "minum dan ganti state")


func test_clock_interpolasi_di_rentang_nol_satu() -> void:
	var clock := SimClock.new(10, 100)
	clock.advance(0.04)
	var interpolation: float = clock.interpolation()
	is_greater_equal(interpolation, 0.0, "batas bawah")
	is_less(interpolation, 1.0, "batas atas")


func test_flat_world_kolam_dan_find_water() -> void:
	var world: WorldQuery = FlatWorld.new(Vector2(20.0, 0.0), 5.0)
	is_equal(world.water_depth(0.0, 0.0), 0.0, "darat")
	is_greater(world.water_depth(20.0, 0.0), 0.0, "kolam")
	var found: Variant = world.find_water(Vector3.ZERO, 30.0)
	is_true(found is Vector3, "air ditemukan dalam radius")
	if found is Vector3:
		is_greater(world.water_depth(found.x, found.z), 0.0, "titik minum berair")
		is_less(found.x, 16.0, "titik di tepi terdekat")
	is_null(world.find_water(Vector3.ZERO, 5.0), "di luar radius = null")
	var dry: WorldQuery = FlatWorld.new(Vector2.ZERO, 0.0)
	is_null(dry.find_water(Vector3.ZERO, 100.0), "tanpa kolam = null")


func test_rng_nilai_acuan_godot_4_8() -> void:
	# Nilai acuan direkam dari Godot 4.8.stable x86_64 Linux.
	# Bila engine berganti versi dan angka berubah, determinisme seed perlu ditinjau ulang.
	var rng := SimRng.new(1234)
	var fauna: RandomNumberGenerator = rng.stream(&"fauna")
	is_equal(fauna.randi(), 1215891722, "fauna randi #1")
	is_equal(fauna.randi(), 2106249666, "fauna randi #2")
	is_equal(fauna.randi(), 1886028269, "fauna randi #3")
	var weather: RandomNumberGenerator = rng.stream(&"weather")
	is_equal(weather.randi(), 2373971426, "weather randi #1 (tidak bergeser oleh aliran fauna)")
	is_equal(weather.randi(), 4217393251, "weather randi #2")
