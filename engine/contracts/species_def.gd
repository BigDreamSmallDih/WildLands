class_name SpeciesDef
extends Resource
## Kontrak: definisi spesies. Mesh diisi Gemini, parameter kebutuhan diisi Muse.

@export var species_id: StringName
@export var lod_meshes: Array[Mesh] = []
@export var needs: Dictionary[StringName, float] = {}
