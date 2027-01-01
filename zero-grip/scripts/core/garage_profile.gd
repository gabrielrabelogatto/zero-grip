class_name GarageProfile
extends RefCounted

## Persistent Rocket League-style basic cosmetic inventory & profile (zero stat mods).

const SAVE_PATH: String = "user://garage_profile.json"

const MODELS: Dictionary = {
	"v1": {
		"label": "AERO-SLED V1",
		"scene": "res://assets/models/sleds/aero_sled_v1.glb",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.24, 0.88, 1.0),
	},
	"rival": {
		"label": "VALKYRIE RIVAL",
		"scene": "res://assets/models/sleds/aero_sled_rival.glb",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.62, 0.32, 1.0),
	},
	"hyperion": {
		"label": "HYPERION MK.III",
		"scene": "res://assets/models/sleds/aero_sled_rival.glb",
		"rarity": "SHOP",
		"unlocked": false,
		"swatch": Color(1.0, 0.82, 0.18),
	},
}

const PAINTS: Dictionary = {
	"arctic_cyan": {
		"label": "ARCTIC CYAN",
		"hull": Color(0.88, 0.94, 1.0),
		"neon": Color(0.15, 0.88, 1.0),
		"rarity": "BASIC",
		"unlocked": true,
	},
	"fall_gold": {
		"label": "SUNNY GOLD",
		"hull": Color(1.0, 0.84, 0.2),
		"neon": Color(0.22, 0.88, 1.0),
		"rarity": "BASIC",
		"unlocked": true,
	},
	"zero_violet": {
		"label": "ROYAL PURPLE",
		"hull": Color(0.56, 0.26, 0.96),
		"neon": Color(1.0, 0.84, 0.2),
		"rarity": "BASIC",
		"unlocked": true,
	},
	"solar_flare": {
		"label": "SOLAR FLARE",
		"hull": Color(0.98, 0.56, 0.14),
		"neon": Color(1.0, 0.86, 0.28),
		"rarity": "BASIC",
		"unlocked": true,
	},
	"emerald_frost": {
		"label": "EMERALD FROST",
		"hull": Color(0.18, 0.86, 0.62),
		"neon": Color(0.15, 1.0, 0.72),
		"rarity": "BASIC",
		"unlocked": true,
	},
	"crimson_ice": {
		"label": "CRIMSON ICE",
		"hull": Color(0.92, 0.18, 0.28),
		"neon": Color(1.0, 0.35, 0.45),
		"rarity": "BASIC",
		"unlocked": true,
	},
	"cyber_magenta": {
		"label": "CYBER MAGENTA",
		"hull": Color(0.96, 0.22, 0.74),
		"neon": Color(0.28, 0.94, 1.0),
		"rarity": "SHOP",
		"unlocked": false,
	},
	"titanium_ice": {
		"label": "TITANIUM WHITE",
		"hull": Color(0.97, 0.98, 1.0),
		"neon": Color(1.0, 0.88, 0.24),
		"rarity": "SHOP",
		"unlocked": false,
	},
}

const TOPPERS: Dictionary = {
	"none": {
		"label": "NO HAT",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.42, 0.34, 0.62),
	},
	"royal_crown": {
		"label": "ROYAL CROWN",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(1.0, 0.84, 0.16),
	},
	"propeller_cap": {
		"label": "PROPELLER CAP",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.18, 0.82, 1.0),
	},
	"party_cone": {
		"label": "PARTY HAT",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.72, 0.28, 1.0),
	},
	"ice_crystal": {
		"label": "CRYO CRYSTAL",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.4, 0.95, 1.0),
	},
	"traffic_cone": {
		"label": "TRAFFIC CONE",
		"rarity": "SHOP",
		"unlocked": false,
		"swatch": Color(1.0, 0.48, 0.1),
	},
	"angel_halo": {
		"label": "GOLDEN HALO",
		"rarity": "SHOP",
		"unlocked": false,
		"swatch": Color(1.0, 0.92, 0.38),
	},
}

const ANTENNAS: Dictionary = {
	"none": {
		"label": "NO ANTENNA",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.42, 0.34, 0.62),
	},
	"star_wand": {
		"label": "STAR WAND",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(1.0, 0.86, 0.18),
	},
	"cryo_orb": {
		"label": "CRYO ORB",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.16, 0.88, 1.0),
	},
	"flag_banner": {
		"label": "RACING PENNANT",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.62, 0.26, 1.0),
	},
	"bolt_beacon": {
		"label": "LIGHTNING ROD",
		"rarity": "SHOP",
		"unlocked": false,
		"swatch": Color(1.0, 0.78, 0.16),
	},
}

const BOOSTS: Dictionary = {
	"cryo_cyan": {
		"label": "CRYO CYAN",
		"color": Color(0.15, 0.88, 1.0),
		"rarity": "BASIC",
		"unlocked": true,
	},
	"solar_gold": {
		"label": "SOLAR GOLD",
		"color": Color(1.0, 0.82, 0.16),
		"rarity": "BASIC",
		"unlocked": true,
	},
	"hyper_violet": {
		"label": "HYPER VIOLET",
		"color": Color(0.72, 0.28, 1.0),
		"rarity": "BASIC",
		"unlocked": true,
	},
	"plasma_pink": {
		"label": "PLASMA PINK",
		"color": Color(1.0, 0.26, 0.72),
		"rarity": "SHOP",
		"unlocked": false,
	},
}

const BLADES: Dictionary = {
	"frost_steel": {
		"label": "FROST STEEL",
		"color": Color(0.82, 0.92, 1.0),
		"emissive": false,
		"rarity": "BASIC",
		"unlocked": true,
	},
	"neon_cyan": {
		"label": "NEON CYAN",
		"color": Color(0.18, 0.92, 1.0),
		"emissive": true,
		"rarity": "BASIC",
		"unlocked": true,
	},
	"gold_edge": {
		"label": "GOLD EDGE",
		"color": Color(1.0, 0.84, 0.18),
		"emissive": true,
		"rarity": "BASIC",
		"unlocked": true,
	},
	"obsidian_violet": {
		"label": "OBSIDIAN VIOLET",
		"color": Color(0.58, 0.2, 0.96),
		"emissive": true,
		"rarity": "SHOP",
		"unlocked": false,
	},
}

const DIFFICULTIES: Array[String] = ["rookie", "pro", "ace"]
const MODEL_ORDER: Array[String] = ["v1", "rival", "hyperion"]
const PAINT_ORDER: Array[String] = ["arctic_cyan", "fall_gold", "zero_violet", "solar_flare", "emerald_frost", "crimson_ice", "cyber_magenta", "titanium_ice"]
const TOPPER_ORDER: Array[String] = ["none", "royal_crown", "propeller_cap", "party_cone", "ice_crystal", "traffic_cone", "angel_halo"]
const ANTENNA_ORDER: Array[String] = ["none", "star_wand", "cryo_orb", "flag_banner", "bolt_beacon"]
const BOOST_ORDER: Array[String] = ["cryo_cyan", "solar_gold", "hyper_violet", "plasma_pink"]
const BLADE_ORDER: Array[String] = ["frost_steel", "neon_cyan", "gold_edge", "obsidian_violet"]


static func default_profile() -> Dictionary:
	return {
		"race_mode": "versus_ai",
		"ai_difficulty": "pro",
		"sled_model": "v1",
		"paint_id": "arctic_cyan",
		"topper_id": "none",
		"antenna_id": "none",
		"boost_id": "cryo_cyan",
		"blades_id": "frost_steel",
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


static func reset_basic_cosmetics(profile: Dictionary) -> Dictionary:
	profile["sled_model"] = "v1"
	profile["paint_id"] = "arctic_cyan"
	profile["topper_id"] = "none"
	profile["antenna_id"] = "none"
	profile["boost_id"] = "cryo_cyan"
	profile["blades_id"] = "frost_steel"
	save_profile(profile)
	return profile


static func get_difficulty_scale(difficulty: String) -> float:
	match difficulty:
		"rookie":
			return 0.84
		"ace":
			return 1.04
		_:
			return 0.95


static func apply_cosmetics(
	racer: Node3D,
	model_id: String,
	paint_id: String,
	topper_id: String = "",
	antenna_id: String = "",
	boost_id: String = "",
	blades_id: String = ""
) -> void:
	if racer == null:
		return
	var visuals: Node3D = racer.get_node_or_null("SledVisuals") as Node3D
	if visuals == null:
		return

	# Resolve optional cosmetic slots from saved profile if omitted by legacy callers
	if topper_id == "" or antenna_id == "" or boost_id == "" or blades_id == "":
		var saved: Dictionary = load_profile()
		if topper_id == "":
			topper_id = str(saved.get("topper_id", "none"))
		if antenna_id == "":
			antenna_id = str(saved.get("antenna_id", "none"))
		if boost_id == "":
			boost_id = str(saved.get("boost_id", "cryo_cyan"))
		if blades_id == "":
			blades_id = str(saved.get("blades_id", "frost_steel"))

	# 1. Swap chassis model
	var model_key: String = model_id if MODELS.has(model_id) and bool(MODELS[model_id].get("unlocked", false)) else "v1"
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

	# 2. Apply Paint & Blades finish
	var paint_key: String = paint_id if PAINTS.has(paint_id) else "arctic_cyan"
	var hull_col: Color = PAINTS[paint_key]["hull"]
	var neon_col: Color = PAINTS[paint_key]["neon"]

	var blade_key: String = blades_id if BLADES.has(blades_id) else "frost_steel"
	var blade_col: Color = BLADES[blade_key]["color"]
	var blade_emissive: bool = bool(BLADES[blade_key].get("emissive", false))

	if existing_model != null:
		_tint_meshes_recursive(existing_model, hull_col, neon_col, blade_col, blade_emissive)

	# 3. Apply Boost color to thruster light
	var boost_key: String = boost_id if BOOSTS.has(boost_id) else "cryo_cyan"
	var boost_col: Color = BOOSTS[boost_key]["color"]
	var thruster: OmniLight3D = visuals.get_node_or_null("ThrusterLight") as OmniLight3D
	if thruster != null:
		thruster.light_color = boost_col

	# 4. Rebuild 3D Cosmetic Attachments (Toppers / Hats + Antennas + Boost Flame Preview)
	var old_attach: Node = visuals.get_node_or_null("CosmeticAttachments")
	if old_attach != null:
		visuals.remove_child(old_attach)
		old_attach.queue_free()

	var attach_root: Node3D = Node3D.new()
	attach_root.name = "CosmeticAttachments"
	visuals.add_child(attach_root)

	_build_topper(attach_root, topper_id)
	_build_antenna(attach_root, antenna_id)
	_build_boost_emitter(attach_root, boost_col)


static func _make_mat(col: Color, roughness: float = 0.28, metallic: float = 0.15, emissive_energy: float = 0.0) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = roughness
	mat.metallic = metallic
	if emissive_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = emissive_energy
	return mat


static func _build_topper(root: Node3D, topper_id: String) -> void:
	if topper_id == "none" or not TOPPERS.has(topper_id):
		return
	var mount: Node3D = Node3D.new()
	mount.name = "TopperMount"
	mount.position = Vector3(0.0, 0.72, 0.05)
	root.add_child(mount)

	if topper_id == "royal_crown":
		var gold_mat: StandardMaterial3D = _make_mat(Color(1.0, 0.84, 0.16), 0.18, 0.75, 0.25)
		var gem_mat: StandardMaterial3D = _make_mat(Color(0.18, 0.9, 1.0), 0.12, 0.2, 1.2)
		var band: MeshInstance3D = MeshInstance3D.new()
		var band_mesh: CylinderMesh = CylinderMesh.new()
		band_mesh.top_radius = 0.24
		band_mesh.bottom_radius = 0.21
		band_mesh.height = 0.12
		band.mesh = band_mesh
		band.material_override = gold_mat
		band.position = Vector3(0.0, 0.06, 0.0)
		mount.add_child(band)

		for i in range(5):
			var ang: float = float(i) * (TAU / 5.0)
			var spike: MeshInstance3D = MeshInstance3D.new()
			var sm: CylinderMesh = CylinderMesh.new()
			sm.top_radius = 0.015
			sm.bottom_radius = 0.055
			sm.height = 0.16
			spike.mesh = sm
			spike.material_override = gold_mat
			spike.position = Vector3(sin(ang) * 0.19, 0.18, cos(ang) * 0.19)
			mount.add_child(spike)

			var orb: MeshInstance3D = MeshInstance3D.new()
			var om: SphereMesh = SphereMesh.new()
			om.radius = 0.032
			om.height = 0.064
			orb.mesh = om
			orb.material_override = gem_mat
			orb.position = Vector3(sin(ang) * 0.19, 0.27, cos(ang) * 0.19)
			mount.add_child(orb)

	elif topper_id == "propeller_cap":
		var cap_mat: StandardMaterial3D = _make_mat(Color(0.48, 0.18, 0.94), 0.35, 0.05)
		var brim_mat: StandardMaterial3D = _make_mat(Color(0.14, 0.82, 1.0), 0.3, 0.05)
		var prop_mat: StandardMaterial3D = _make_mat(Color(1.0, 0.84, 0.16), 0.2, 0.3, 0.2)

		var dome: MeshInstance3D = MeshInstance3D.new()
		var dm: SphereMesh = SphereMesh.new()
		dm.radius = 0.24
		dm.height = 0.34
		dome.mesh = dm
		dome.material_override = cap_mat
		dome.position = Vector3(0.0, 0.06, 0.0)
		mount.add_child(dome)

		var brim: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.34, 0.04, 0.24)
		brim.mesh = bm
		brim.material_override = brim_mat
		brim.position = Vector3(0.0, 0.03, -0.2)
		mount.add_child(brim)

		var spinner: Node3D = Node3D.new()
		spinner.name = "SpinPropeller"
		spinner.position = Vector3(0.0, 0.26, 0.0)
		mount.add_child(spinner)

		var blade1: MeshInstance3D = MeshInstance3D.new()
		var b1m: BoxMesh = BoxMesh.new()
		b1m.size = Vector3(0.48, 0.025, 0.08)
		blade1.mesh = b1m
		blade1.material_override = prop_mat
		spinner.add_child(blade1)

		var blade2: MeshInstance3D = MeshInstance3D.new()
		var b2m: BoxMesh = BoxMesh.new()
		b2m.size = Vector3(0.08, 0.025, 0.48)
		blade2.mesh = b2m
		blade2.material_override = brim_mat
		spinner.add_child(blade2)

	elif topper_id == "party_cone":
		var cone_mat: StandardMaterial3D = _make_mat(Color(0.58, 0.2, 0.96), 0.25, 0.1)
		var pom_mat: StandardMaterial3D = _make_mat(Color(1.0, 0.86, 0.18), 0.2, 0.1, 0.6)
		var cone: MeshInstance3D = MeshInstance3D.new()
		var cm: CylinderMesh = CylinderMesh.new()
		cm.top_radius = 0.02
		cm.bottom_radius = 0.22
		cm.height = 0.42
		cone.mesh = cm
		cone.material_override = cone_mat
		cone.position = Vector3(0.0, 0.21, 0.0)
		mount.add_child(cone)

		var pom: MeshInstance3D = MeshInstance3D.new()
		var pm: SphereMesh = SphereMesh.new()
		pm.radius = 0.075
		pm.height = 0.15
		pom.mesh = pm
		pom.material_override = pom_mat
		pom.position = Vector3(0.0, 0.44, 0.0)
		mount.add_child(pom)

	elif topper_id == "ice_crystal":
		var packed: PackedScene = load("res://assets/models/environment/ice_crystal.glb") as PackedScene
		if packed != null:
			var inst: Node3D = packed.instantiate() as Node3D
			if inst != null:
				inst.scale = Vector3(0.22, 0.22, 0.22)
				inst.position = Vector3(0.0, 0.04, 0.0)
				mount.add_child(inst)


static func _build_antenna(root: Node3D, antenna_id: String) -> void:
	if antenna_id == "none" or not ANTENNAS.has(antenna_id):
		return
	var mount: Node3D = Node3D.new()
	mount.name = "AntennaMount"
	mount.position = Vector3(-0.36, 0.42, 1.02)
	root.add_child(mount)

	var pole_mat: StandardMaterial3D = _make_mat(Color(0.84, 0.9, 0.98), 0.2, 0.75)
	var pole: MeshInstance3D = MeshInstance3D.new()
	var pm: CylinderMesh = CylinderMesh.new()
	pm.top_radius = 0.014
	pm.bottom_radius = 0.022
	pm.height = 0.82
	pole.mesh = pm
	pole.material_override = pole_mat
	pole.position = Vector3(0.0, 0.41, 0.0)
	mount.add_child(pole)

	if antenna_id == "star_wand":
		var star: MeshInstance3D = MeshInstance3D.new()
		var sm: BoxMesh = BoxMesh.new()
		sm.size = Vector3(0.16, 0.16, 0.16)
		star.mesh = sm
		star.rotation = Vector3(0.78, 0.78, 0.0)
		star.material_override = _make_mat(Color(1.0, 0.86, 0.16), 0.15, 0.4, 1.1)
		star.position = Vector3(0.0, 0.88, 0.0)
		mount.add_child(star)
	elif antenna_id == "cryo_orb":
		var orb: MeshInstance3D = MeshInstance3D.new()
		var om: SphereMesh = SphereMesh.new()
		om.radius = 0.1
		om.height = 0.2
		orb.mesh = om
		orb.material_override = _make_mat(Color(0.16, 0.9, 1.0), 0.1, 0.2, 1.4)
		orb.position = Vector3(0.0, 0.88, 0.0)
		mount.add_child(orb)
	elif antenna_id == "flag_banner":
		var flag: MeshInstance3D = MeshInstance3D.new()
		var fm: BoxMesh = BoxMesh.new()
		fm.size = Vector3(0.025, 0.18, 0.34)
		flag.mesh = fm
		flag.material_override = _make_mat(Color(0.6, 0.22, 1.0), 0.3, 0.1, 0.45)
		flag.position = Vector3(0.0, 0.74, 0.17)
		mount.add_child(flag)


static func _build_boost_emitter(root: Node3D, boost_col: Color) -> void:
	var flame: MeshInstance3D = MeshInstance3D.new()
	flame.name = "BoostPreviewFlame"
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.16
	cm.bottom_radius = 0.02
	cm.height = 0.85
	flame.mesh = cm
	flame.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	flame.position = Vector3(0.0, 0.36, 1.75)
	flame.material_override = _make_mat(boost_col, 0.1, 0.0, 2.2)
	flame.visible = false
	root.add_child(flame)


static func _tint_meshes_recursive(
	node: Node,
	hull_col: Color,
	neon_col: Color,
	blade_col: Color,
	blade_emissive: bool
) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		var lname: String = mi.name.to_lower()
		if mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var mat: Material = mi.get_active_material(s)
				if mat is StandardMaterial3D:
					var dup: StandardMaterial3D = (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
					if "blade" in lname or "runner" in lname or "ski" in lname or "rail" in lname:
						dup.albedo_color = blade_col
						dup.metallic = 0.72
						dup.roughness = 0.18
						if blade_emissive:
							dup.emission_enabled = true
							dup.emission = blade_col
							dup.emission_energy_multiplier = 0.75
						mi.set_surface_override_material(s, dup)
					elif "glow" in lname or "neon" in lname or dup.emission_enabled:
						dup.albedo_color = neon_col
						dup.emission = neon_col
						mi.set_surface_override_material(s, dup)
					elif "hull" in lname or "wing" in lname or "body" in lname:
						dup.albedo_color = hull_col
						mi.set_surface_override_material(s, dup)
	for child in node.get_children():
		_tint_meshes_recursive(child, hull_col, neon_col, blade_col, blade_emissive)
