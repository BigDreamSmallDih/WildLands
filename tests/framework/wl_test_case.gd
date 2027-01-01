class_name WlTestCase
extends RefCounted
## Kelas dasar test WILDLANDS (M0-03).
##
## Test mewarisi kelas ini dan menulis method berawalan `test_` tanpa parameter.
## Runner (tests/run_tests.gd) menyuntikkan dirinya lewat `_bind_runner()` sebelum
## memanggil tiap method test.
##
## Contoh:
##     extends WlTestCase
##
##     func test_clock_satu_detik() -> void:
##         var clock := SimClock.new(10, 100)
##         is_equal(clock.advance(1.0), 10, "1 detik = 10 tick")

var _runner: Object = null


func _bind_runner(runner: Object) -> void:
	_runner = runner


## Pemeriksaan dasar. Semua assertion di bawah memakai ini.
func check(condition: bool, message: String) -> bool:
	if _runner == null:
		push_error("WlTestCase belum dihubungkan ke runner; jalankan lewat tests/run_tests.gd")
		return false
	_runner.check(condition, message)
	return condition


func fail(message: String) -> void:
	check(false, message)


func is_true(actual: bool, message: String = "") -> void:
	check(actual == true, _detail(message, "diharapkan true, aktual %s" % str(actual)))


func is_false(actual: bool, message: String = "") -> void:
	check(actual == false, _detail(message, "diharapkan false, aktual %s" % str(actual)))


func is_equal(actual: Variant, expected: Variant, message: String = "") -> void:
	check(actual == expected, _detail(message, "diharapkan %s, aktual %s" % [str(expected), str(actual)]))


func is_not_equal(actual: Variant, not_expected: Variant, message: String = "") -> void:
	check(actual != not_expected, _detail(message, "tidak diharapkan %s" % str(not_expected)))


func is_almost_equal(actual: float, expected: float, epsilon: float = 0.00001, message: String = "") -> void:
	check(absf(actual - expected) <= epsilon, _detail(message, "diharapkan %f (+/- %f), aktual %f" % [expected, epsilon, actual]))


func is_greater(actual: float, than: float, message: String = "") -> void:
	check(actual > than, _detail(message, "diharapkan > %s, aktual %s" % [str(than), str(actual)]))


func is_greater_equal(actual: float, than: float, message: String = "") -> void:
	check(actual >= than, _detail(message, "diharapkan >= %s, aktual %s" % [str(than), str(actual)]))


func is_less(actual: float, than: float, message: String = "") -> void:
	check(actual < than, _detail(message, "diharapkan < %s, aktual %s" % [str(than), str(actual)]))


func is_less_equal(actual: float, than: float, message: String = "") -> void:
	check(actual <= than, _detail(message, "diharapkan <= %s, aktual %s" % [str(than), str(actual)]))


func is_null(actual: Variant, message: String = "") -> void:
	check(actual == null, _detail(message, "diharapkan null, aktual %s" % str(actual)))


func is_not_null(actual: Variant, message: String = "") -> void:
	check(actual != null, _detail(message, "diharapkan bukan null"))


func is_empty(collection: Variant, message: String = "") -> void:
	check(collection.is_empty(), _detail(message, "diharapkan kosong, aktual %d elemen" % collection.size()))


func has_key(dictionary: Dictionary, key: Variant, message: String = "") -> void:
	check(dictionary.has(key), _detail(message, "kunci %s tidak ada" % str(key)))


func _detail(message: String, detail: String) -> String:
	if message.is_empty():
		return detail
	return "%s: %s" % [message, detail]
