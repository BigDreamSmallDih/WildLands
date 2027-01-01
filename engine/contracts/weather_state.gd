class_name WeatherState
extends RefCounted
## Kontrak: Muse mengisi, rendering hanya membaca.

var rain: float = 0.0  ## 0..1
var cloud: float = 0.0  ## 0..1
var wind: Vector2 = Vector2.ZERO  ## meter per detik, bidang XZ
var hour: float = 12.0  ## 0..24
