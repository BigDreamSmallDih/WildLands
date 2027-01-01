extends WlTestCase
## Test permukaan kontrak antarsistem v0 (M0-03), gaya WlTestCase.
## Melengkapi tests/unit/test_core.gd (M0-02) yang memakai gaya runner lama.

func test_weather_state_nilai_awal() -> void:
	var weather := WeatherState.new()
	is_equal(weather.rain, 0.0, "hujan")
	is_equal(weather.cloud, 0.0, "awan")
	is_equal(weather.wind, Vector2.ZERO, "angin")
	is_equal(weather.hour, 12.0, "jam")


func test_species_def_nilai_awal() -> void:
	var species := SpeciesDef.new()
	is_equal(species.species_id, &"", "species_id")
	is_empty(species.lod_meshes, "lod_meshes")
	is_empty(species.needs, "needs")


func test_species_snapshot_add_dan_consistent() -> void:
	var snapshot := SpeciesSnapshot.new()
	is_equal(snapshot.count(), 0, "awal kosong")
	snapshot.add(7, Vector3(1.0, 0.0, 2.0), 0.5, 1.25, 2, 0.25)
	is_equal(snapshot.count(), 1, "satu entitas")
	is_true(snapshot.is_consistent(), "panjang semua array sejajar")
	is_equal(snapshot.ids[0], 7)
	is_equal(snapshot.positions[0], Vector3(1.0, 0.0, 2.0))
	is_almost_equal(snapshot.headings[0], 0.5)
	is_almost_equal(snapshot.scales[0], 1.25)
	is_equal(snapshot.anim_states[0], 2)
	is_almost_equal(snapshot.anim_phases[0], 0.25)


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


func test_clock_interpolasi_di_rentang_nol_satu() -> void:
	var clock := SimClock.new(10, 100)
	clock.advance(0.04)
	var interpolation: float = clock.interpolation()
	is_greater_equal(interpolation, 0.0, "batas bawah")
	is_less(interpolation, 1.0, "batas atas")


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
