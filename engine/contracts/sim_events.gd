class_name SimEvents
extends RefCounted
## Kontrak: peristiwa simulasi untuk UI, audio, dan QA.
##
## Pemilik: simulasi (Muse) membuat satu instance per simulasi dan membagikannya.
## Waktu: dipancarkan selama tick, sesuai urutan kejadian, sebelum snapshot
## tick itu diterbitkan. Pendengar tidak boleh memancarkan atau mengubah simulasi.
## Id: hewan dan petak tumbuhan memakai satu ruang id yang stabil dan tidak dipakai ulang.

## state_changed memakai state perilaku milik game/ (snake_case: idle, exploring,
## searching_food, resting), bukan AnimState.

signal born(id: int, species_id: StringName)
signal died(id: int, species_id: StringName, cause: StringName)
signal ate(eater_id: int, food_id: int)
signal drank(drinker_id: int, position: Vector3)
signal state_changed(id: int, from_state: StringName, to_state: StringName)
