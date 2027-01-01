extends RefCounted


func test_clock_fixed_tick(t: Object) -> void:
	var clock := SimClock.new(10, 100)
	var total: int = 0
	for i in 60:
		total += clock.advance(1.0 / 60.0)
	t.check(total == 10, "1 detik pada 60 FPS = 10 tick, dapat %d" % total)


func test_clock_pause_speed_and_cap(t: Object) -> void:
	var clock := SimClock.new(10, 100)
	clock.paused = true
	t.check(clock.advance(1.0) == 0, "pause tidak menambah tick")
	clock.paused = false
	clock.speed = 2.0
	t.check(clock.advance(1.0) == 20, "kecepatan 2x")
	t.check(clock.advance(1000.0) == SimClock.MAX_TICKS_PER_ADVANCE, "catch-up dibatasi")


func test_clock_day_and_hour(t: Object) -> void:
	var clock := SimClock.new(10, 100)
	clock.tick = 250
	t.check(clock.day() == 2, "hari ke-2")
	t.check(is_equal_approx(clock.hour(), 12.0), "jam 12")


func test_rng_deterministic(t: Object) -> void:
	var a := SimRng.new(1234)
	var b := SimRng.new(1234)
	a.stream(&"weather").randi()
	t.check(a.stream(&"fauna").randi() == b.stream(&"fauna").randi(), "aliran tidak saling menggeser")
	t.check(SimRng.new(1).stream(&"fauna").randi() != SimRng.new(2).stream(&"fauna").randi(), "seed berbeda, hasil berbeda")


func test_snapshot(t: Object) -> void:
	var snapshot := SimSnapshot.new()
	snapshot.for_species(&"deer").add(1, Vector3.ZERO, 0.0)
	snapshot.for_species(&"deer").add(2, Vector3.ONE, PI)
	t.check(snapshot.species.size() == 1, "satu spesies")
	t.check(snapshot.for_species(&"deer").count() == 2, "dua individu")
	t.check(snapshot.for_species(&"deer").is_consistent(), "array sejajar")
	t.check(snapshot.get_species(&"wolf") == null, "spesies tak dikenal = null")
	t.check(snapshot.species.size() == 1, "membaca tidak menambah entri")


func test_flat_world(t: Object) -> void:
	var world: WorldQuery = FlatWorld.new()
	t.check(world.height(5.0, 5.0) == 0.0, "datar")
	t.check(world.biome(0.0, 0.0) == &"grassland", "biome")


func test_flat_world_water(t: Object) -> void:
	var world: WorldQuery = FlatWorld.new(Vector2(20.0, 0.0), 5.0)
	t.check(world.water_depth(0.0, 0.0) == 0.0, "darat")
	t.check(world.water_depth(20.0, 0.0) > 0.0, "kolam")
	var found: Variant = world.find_water(Vector3.ZERO, 30.0)
	t.check(found is Vector3, "air ditemukan")
	if found is Vector3:
		t.check(world.water_depth(found.x, found.z) > 0.0, "titik minum berair")
		t.check(found.x < 16.0, "titik di tepi terdekat")
	t.check(world.find_water(Vector3.ZERO, 5.0) == null, "di luar radius = null")
	var wet := Vector3(24.98, 0.0, 0.0)
	t.check(world.find_water(wet, 0.01) == wet, "sudah di air = titik itu sendiri")


func test_engine_does_not_depend_on_game(t: Object) -> void:
	var pending: Array[String] = ["res://engine"]
	var scanned: int = 0
	while not pending.is_empty():
		var dir: String = pending.pop_back()
		for sub: String in DirAccess.get_directories_at(dir):
			pending.append(dir.path_join(sub))
		for file: String in DirAccess.get_files_at(dir):
			if file.ends_with(".gd"):
				scanned += 1
				var source: String = FileAccess.get_file_as_string(dir.path_join(file))
				t.check(not source.contains("res://game"), "%s mengacu ke game/" % file)
	t.check(scanned > 0, "ada file engine yang diperiksa")
