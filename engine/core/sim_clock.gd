class_name SimClock
extends RefCounted
## Jam simulasi bertick tetap, terpisah dari frame rate.

const MAX_TICKS_PER_ADVANCE: int = 100
const EPSILON: float = 0.000001

var tick_rate: int
var ticks_per_day: int
var speed: float = 1.0
var paused: bool = false
var tick: int = 0

var _accumulator: float = 0.0


func _init(p_tick_rate: int = 10, p_ticks_per_day: int = 12000) -> void:
	if p_tick_rate <= 0 or p_ticks_per_day <= 0:
		push_error("SimClock: tick_rate dan ticks_per_day harus lebih dari 0")
	tick_rate = maxi(p_tick_rate, 1)
	ticks_per_day = maxi(p_ticks_per_day, 1)


## Mengembalikan jumlah tick yang harus dijalankan pemanggil.
## Kelebihan di atas MAX_TICKS_PER_ADVANCE dibuang agar game tidak macet.
func advance(delta_seconds: float) -> int:
	if paused or delta_seconds <= 0.0 or speed <= 0.0:
		return 0
	_accumulator += delta_seconds * speed * tick_rate
	var due: int = floori(_accumulator + EPSILON)
	_accumulator = maxf(_accumulator - due, 0.0)
	var steps: int = mini(due, MAX_TICKS_PER_ADVANCE)
	tick += steps
	return steps


## Sisa menuju tick berikutnya (0..1), untuk interpolasi tampilan.
func interpolation() -> float:
	return clampf(_accumulator, 0.0, 1.0)


func day() -> int:
	@warning_ignore("integer_division")
	return tick / ticks_per_day


func hour() -> float:
	return float(tick % ticks_per_day) / ticks_per_day * 24.0
