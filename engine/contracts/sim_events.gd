class_name SimEvents
extends RefCounted
## Kontrak: peristiwa simulasi untuk UI, audio, dan QA.

signal born(id: int, species_id: StringName)
signal died(id: int, species_id: StringName, cause: StringName)
signal ate(eater_id: int, food_id: int)
