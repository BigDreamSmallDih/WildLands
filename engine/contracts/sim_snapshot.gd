class_name SimSnapshot
extends RefCounted
## Kontrak: Muse menulis, rendering membaca.

var tick: int = 0
var species: Dictionary[StringName, SpeciesSnapshot] = {}


func for_species(species_id: StringName) -> SpeciesSnapshot:
	if not species.has(species_id):
		species[species_id] = SpeciesSnapshot.new()
	return species[species_id]
