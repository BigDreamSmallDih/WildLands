extends SceneTree
## Runner minimal. Today AI boleh menggantinya dengan framework test (M0-03).

const SUITES: Array[String] = ["res://tests/unit/test_core.gd"]

var _failures: int = 0
var _checks: int = 0


func _init() -> void:
	for path: String in SUITES:
		var script: GDScript = load(path)
		if script == null or not script.can_instantiate():
			_failures += 1
			printerr("GAGAL memuat ", path)
			continue
		var suite: Object = script.new()
		for method: Dictionary in suite.get_method_list():
			var method_name: String = method["name"]
			if method_name.begins_with("test_"):
				var before: int = _checks
				suite.call(method_name, self)
				if _checks == before:
					_failures += 1
					printerr("GAGAL tanpa pemeriksaan: ", method_name)
	print("%d pemeriksaan, %d gagal" % [_checks, _failures])
	quit(0 if _failures == 0 and _checks > 0 else 1)


func check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("GAGAL: ", message)
