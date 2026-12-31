class_name GarageProfile
extends RefCounted

## Persistent player profile for race mode, AI difficulty, sled chassis, and paint cosmetics.

const SAVE_PATH: String = "user://garage_profile.json"

const MODELS: Dictionary = {
	"v1": {
		"label": "AERO-SLED V1",
		"scene": "res://assets/models/sleds/aero_sled_v1.glb",
	},
	"rival": {
		"label": "VALKYRIE RIVAL",
		"scene": "res://assets/models/sleds/aero_sled_rival.glb",
	},
}

const PAINTS: Dictionary = {
	"arctic_cyan": {
		"label": "ARCTIC CYAN",
		"hull": Color(0.88, 0.94, 1.0),
		"neon": Color(0.15, 0.88, 1.0),
	},
	"solar_flare": {
		"label": "SOLAR FLARE",
		"hull": Color(0.98, 0.62, 0.16),
		"neon": Color(1.0, 0.52, 0.12),
	},
	"zero_violet": {
		"label": "ZERO VIOLET",
		"hull": Color(0.58, 0.30, 0.95),
		"neon": Color(0.82, 0.35, 1.0),
	},
	"emerald_frost": {
		"label": "EMERALD FROST",
		"hull": Color(0.18, 0.86, 0.62),
		"neon": Color(0.15, 1.0, 0.68),
	},
	"crimson_ice": {
		"label": "CRIMSON ICE",
		"hull": Color(0.90, 0.18, 0.24),
		"neon": Color(1.0, 0.25, 0.32),
	},
}

const DIFFICULTIES: Array[String] = ["rookie", "pro", "ace"]
const MODEL_ORDER: Array[String] = ["v1", "rival"]
const PAINT_ORDER: Array[String] = ["arctic_cyan", "solar_flare", "zero_violet", "emerald_frost", "crimson_ice"]


static func default_profile() -> Dictionary:
	return {
		"race_mode": "versus_ai",
		"ai_difficulty": "pro",
		"sled_model": "v1",
		"paint_id": "arctic_cyan",
	}


static func load_profile() -> Dictionary:
	var data: Dictionary = default_profile()
	if not FileAccess.file_exists(SAVE_PATH):
		return data
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return data
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		var dict: Dictionary = parsed as Dictionary
		for key in data.keys():
			if dict.has(key):
				data[key] = str(dict[key])
	return data


static func save_profile(profile: Dictionary) -> void:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(profile, "\t"))
	file.close()


static func get_difficulty_scale(difficulty: String) -> float:
	match difficulty:
		"rookie":
			return 0.84
		"ace":
			return 1.04
		_:
			return 0.95


static func apply_cosmetics(racer: Node3D, model_id: String, paint_id: String) -> void:
	if racer == null:
		return
	var visuals: Node3D = racer.get_node_or_null("SledVisuals") as Node3D
	if visuals == null:
		return

	# Swap chassis model if requested
	var model_key: String = model_id if MODELS.has(model_id) else "v1"
	var existing_model: Node = visuals.get_node_or_null("AeroSledModel")
	var target_scene_path: String = MODELS[model_key]["scene"]
	if existing_model == null or existing_model.scene_file_path != target_scene_path:
		if existing_model != null:
			visuals.remove_child(existing_model)
			existing_model.queue_free()
		var packed: PackedScene = load(target_scene_path) as PackedScene
		if packed != null:
			var inst: Node3D = packed.instantiate() as Node3D
			if inst != null:
				inst.name = "AeroSledModel"
				inst.position = Vector3.ZERO
				inst.rotation = Vector3(0.0, PI, 0.0)
				visuals.add_child(inst)
				existing_model = inst

	# Apply paint tint to hull and neon materials
	var paint_key: String = paint_id if PAINTS.has(paint_id) else "arctic_cyan"
	var hull_col: Color = PAINTS[paint_key]["hull"]
	var neon_col: Color = PAINTS[paint_key]["neon"]

	if existing_model != null:
		_tint_meshes_recursive(existing_model, hull_col, neon_col)

	var thruster: OmniLight3D = visuals.get_node_or_null("ThrusterLight") as OmniLight3D
	if thruster != null:
		thruster.light_color = neon_col


static func _tint_meshes_recursive(node: Node, hull_col: Color, neon_col: Color) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		var lname: String = mi.name.to_lower()
		if mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var mat: Material = mi.get_active_material(s)
				if mat is StandardMaterial3D:
					var dup: StandardMaterial3D = (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
					if "glow" in lname or "neon" in lname or dup.emission_enabled:
						dup.albedo_color = neon_col
						dup.emission = neon_col
						mi.set_surface_override_material(s, dup)
					elif "hull" in lname or "wing" in lname:
						dup.albedo_color = hull_col
						mi.set_surface_override_material(s, dup)
	for child in node.get_children():
		_tint_meshes_recursive(child, hull_col, neon_col)
