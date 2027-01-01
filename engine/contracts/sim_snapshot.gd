class_name SimSnapshot
extends RefCounted
## Kontrak: Muse menulis, rendering membaca.

var tick: int = 0
var species: Dictionary[StringName, SpeciesSnapshot] = {}


## Untuk penulis: membuat entri bila belum ada.
func for_species(species_id: StringName) -> SpeciesSnapshot:
	if not species.has(species_id):
		species[species_id] = SpeciesSnapshot.new()
	return species[species_id]


## Untuk pembaca: tidak mengubah snapshot, null bila spesies tidak ada.
func get_species(species_id: StringName) -> SpeciesSnapshot:
	return species.get(species_id)
