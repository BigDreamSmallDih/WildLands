extends SceneTree
## Runner test WILDLANDS (M0-03).
##
## Pemakaian dari akar repo, setelah `godot --headless --import`:
##     godot --headless -s tests/run_tests.gd
##     godot --headless -s tests/run_tests.gd -- --filter=test_core
##
## Suite dicari otomatis: semua file `tests/**/test_*.gd`.
## Dua gaya test didukung:
##   1. extends WlTestCase, `func test_xxx() -> void`, pakai assertion bawaan.
##   2. Gaya lama runner M0-02: extends RefCounted, `func test_xxx(t: Object)`,
##      lalu memanggil `t.check(kondisi, "pesan")`.
## Exit code 0 bila semua lulus, 1 bila ada yang gagal.

const TESTS_ROOT: String = "res://tests"
const SUITE_PREFIX: String = "test_"

var _checks: int = 0
var _failures: int = 0
var _filter: String = ""


func _init() -> void:
	_parse_args()
	var suites: Array[String] = _discover_suites(TESTS_ROOT)
	suites.sort()
	var suite_count: int = 0
	var tests_run: int = 0
	var tests_failed: int = 0

	for path: String in suites:
		var script: GDScript = load(path)
		if script == null or not script.can_instantiate():
			_failures += 1
			tests_failed += 1
			printerr("GAGAL memuat suite: %s" % path)
			continue
		var suite: Object = script.new()
		suite_count += 1
		var is_case: bool = suite is WlTestCase
		if is_case:
			suite._bind_runner(self)
		for method: Dictionary in suite.get_method_list():
			var method_name: String = method["name"]
			if not method_name.begins_with("test_"):
				continue
			var full_name: String = "%s::%s" % [path, method_name]
			if not _filter.is_empty() and not full_name.contains(_filter):
				continue
			tests_run += 1
			var checks_before: int = _checks
			var failures_before: int = _failures
			var started_ms: int = Time.get_ticks_msec()
			if is_case or method["args"].is_empty():
				suite.call(method_name)
			else:
				suite.call(method_name, self)
			var elapsed_ms: int = Time.get_ticks_msec() - started_ms
			if _checks == checks_before:
				_failures += 1
				printerr("  GAGAL %s (%d ms): tidak memanggil assertion apa pun" % [full_name, elapsed_ms])
			elif _failures > failures_before:
				printerr("  GAGAL %s (%d ms)" % [full_name, elapsed_ms])
			else:
				print("  LULUS %s (%d ms)" % [full_name, elapsed_ms])
			if _failures > failures_before:
				tests_failed += 1

	if tests_run == 0:
		printerr("Tidak ada test yang dijalankan (filter: '%s')." % _filter)
		quit(1)
		return
	print("")
	print("Ringkasan: %d suite, %d test, %d pemeriksaan, %d gagal" % [suite_count, tests_run, _checks, _failures])
	quit(0 if _failures == 0 else 1)


## Dipanggil WlTestCase.check(); publik saja.
func check(condition: bool, message: String) -> bool:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("    GAGAL: %s" % message)
	return condition


func _parse_args() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--filter="):
			_filter = arg.trim_prefix("--filter=")


func _discover_suites(dir_path: String) -> Array[String]:
	var found: Array[String] = []
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return found
	for file_name: String in dir.get_files():
		if file_name.begins_with(SUITE_PREFIX) and file_name.ends_with(".gd"):
			found.append(dir_path.path_join(file_name))
	for sub_dir: String in dir.get_directories():
		found.append_array(_discover_suites(dir_path.path_join(sub_dir)))
	return found
