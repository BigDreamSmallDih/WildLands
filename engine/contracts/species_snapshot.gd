class_name SpeciesSnapshot
extends RefCounted
## Kontrak: keadaan satu spesies pada satu tick. Semua array sejajar per indeks.

var ids := PackedInt64Array()
var positions := PackedVector3Array()
var headings := PackedFloat32Array()  ## radian terhadap sumbu Y, 0 = menghadap +Z
var scales := PackedFloat32Array()
var anim_states := PackedInt32Array()  ## AnimState.Value
var anim_phases := PackedFloat32Array()  ## 0..1


func add(id: int, position: Vector3, heading: float, scale: float = 1.0, anim_state: int = AnimState.Value.IDLE, anim_phase: float = 0.0) -> void:
	ids.append(id)
	positions.append(position)
	headings.append(heading)
	scales.append(scale)
	anim_states.append(anim_state)
	anim_phases.append(anim_phase)


func count() -> int:
	return ids.size()


func is_consistent() -> bool:
	var n: int = ids.size()
	return positions.size() == n and headings.size() == n and scales.size() == n \
			and anim_states.size() == n and anim_phases.size() == n
