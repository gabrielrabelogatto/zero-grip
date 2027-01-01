class_name GarageProfile
extends RefCounted

## Persistent Rocket League-style basic cosmetic inventory (100% Sculta 3D .glb assets, zero stat mods).

const SAVE_PATH: String = "user://garage_profile.json"
const BOOST_PLUME_SCENE: String = "res://assets/models/cosmetics/boost_plume.glb"

const MODELS: Dictionary = {
	"v1": {
		"label": "AERO-SLED V1",
		"scene": "res://assets/models/sleds/aero_sled_v1.glb",
		"thumb": "res://assets/ui/thumbs/sled_v1.png",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.24, 0.88, 1.0),
	},
	"rival": {
		"label": "VALKYRIE RIVAL",
		"scene": "res://assets/models/sleds/aero_sled_rival.glb",
		"thumb": "res://assets/ui/thumbs/sled_rival.png",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.62, 0.32, 1.0),
	},
	"hyperion": {
		"label": "HYPERION MK.III",
		"scene": "res://assets/models/sleds/aero_sled_rival.glb",
		"thumb": "res://assets/ui/thumbs/sled_hyperion.png",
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
		"thumb": "res://assets/ui/thumbs/paint_arctic_cyan.png",
		"rarity": "BASIC",
		"unlocked": true,
	},
	"fall_gold": {
		"label": "SUNNY GOLD",
		"hull": Color(1.0, 0.84, 0.2),
		"neon": Color(0.22, 0.88, 1.0),
		"thumb": "res://assets/ui/thumbs/paint_fall_gold.png",
		"rarity": "BASIC",
		"unlocked": true,
	},
	"zero_violet": {
		"label": "ROYAL PURPLE",
		"hull": Color(0.56, 0.26, 0.96),
		"neon": Color(1.0, 0.84, 0.2),
		"thumb": "res://assets/ui/thumbs/paint_zero_violet.png",
		"rarity": "BASIC",
		"unlocked": true,
	},
	"solar_flare": {
		"label": "SOLAR FLARE",
		"hull": Color(0.98, 0.56, 0.14),
		"neon": Color(1.0, 0.86, 0.28),
		"thumb": "res://assets/ui/thumbs/paint_solar_flare.png",
		"rarity": "BASIC",
		"unlocked": true,
	},
	"emerald_frost": {
		"label": "EMERALD FROST",
		"hull": Color(0.18, 0.86, 0.62),
		"neon": Color(0.15, 1.0, 0.72),
		"thumb": "res://assets/ui/thumbs/paint_emerald_frost.png",
		"rarity": "BASIC",
		"unlocked": true,
	},
	"crimson_ice": {
		"label": "CRIMSON ICE",
		"hull": Color(0.92, 0.18, 0.28),
		"neon": Color(1.0, 0.35, 0.45),
		"thumb": "res://assets/ui/thumbs/paint_crimson_ice.png",
		"rarity": "BASIC",
		"unlocked": true,
	},
	"cyber_magenta": {
		"label": "CYBER MAGENTA",
		"hull": Color(0.96, 0.22, 0.74),
		"neon": Color(0.28, 0.94, 1.0),
		"thumb": "res://assets/ui/thumbs/paint_cyber_magenta.png",
		"rarity": "SHOP",
		"unlocked": false,
	},
	"titanium_ice": {
		"label": "TITANIUM WHITE",
		"hull": Color(0.97, 0.98, 1.0),
		"neon": Color(1.0, 0.88, 0.24),
		"thumb": "res://assets/ui/thumbs/paint_titanium_ice.png",
		"rarity": "SHOP",
		"unlocked": false,
	},
}

const TOPPERS: Dictionary = {
	"none": {
		"label": "NO HAT",
		"scene": "",
		"thumb": "res://assets/ui/thumbs/thumb_none.png",
		"scale": 1.0,
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.42, 0.34, 0.62),
	},
	"royal_crown": {
		"label": "ROYAL CROWN",
		"scene": "res://assets/models/cosmetics/hat_royal_crown.glb",
		"thumb": "res://assets/ui/thumbs/hat_royal_crown.png",
		"scale": 1.0,
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(1.0, 0.84, 0.16),
	},
	"propeller_cap": {
		"label": "PROPELLER CAP",
		"scene": "res://assets/models/cosmetics/hat_propeller_cap.glb",
		"thumb": "res://assets/ui/thumbs/hat_propeller_cap.png",
		"scale": 1.0,
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.18, 0.82, 1.0),
	},
	"party_cone": {
		"label": "PARTY HAT",
		"scene": "res://assets/models/cosmetics/hat_party_cone.glb",
		"thumb": "res://assets/ui/thumbs/hat_party_cone.png",
		"scale": 1.0,
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.72, 0.28, 1.0),
	},
	"ice_crystal": {
		"label": "CRYO CRYSTAL",
		"scene": "res://assets/models/environment/ice_crystal.glb",
		"thumb": "res://assets/ui/thumbs/hat_ice_crystal.png",
		"scale": 0.22,
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.4, 0.95, 1.0),
	},
	"traffic_cone": {
		"label": "TRAFFIC CONE",
		"scene": "res://assets/models/cosmetics/hat_traffic_cone.glb",
		"thumb": "res://assets/ui/thumbs/hat_traffic_cone.png",
		"scale": 1.0,
		"rarity": "SHOP",
		"unlocked": false,
		"swatch": Color(1.0, 0.48, 0.1),
	},
	"angel_halo": {
		"label": "GOLDEN HALO",
		"scene": "res://assets/models/cosmetics/hat_golden_halo.glb",
		"thumb": "res://assets/ui/thumbs/hat_golden_halo.png",
		"scale": 1.0,
		"rarity": "SHOP",
		"unlocked": false,
		"swatch": Color(1.0, 0.92, 0.38),
	},
}

const ANTENNAS: Dictionary = {
	"none": {
		"label": "NO ANTENNA",
		"scene": "",
		"thumb": "res://assets/ui/thumbs/thumb_none.png",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.42, 0.34, 0.62),
	},
	"star_wand": {
		"label": "STAR WAND",
		"scene": "res://assets/models/cosmetics/antenna_star_wand.glb",
		"thumb": "res://assets/ui/thumbs/antenna_star_wand.png",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(1.0, 0.86, 0.18),
	},
	"cryo_orb": {
		"label": "CRYO ORB",
		"scene": "res://assets/models/cosmetics/antenna_cryo_orb.glb",
		"thumb": "res://assets/ui/thumbs/antenna_cryo_orb.png",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.16, 0.88, 1.0),
	},
	"flag_banner": {
		"label": "RACING PENNANT",
		"scene": "res://assets/models/cosmetics/antenna_pennant.glb",
		"thumb": "res://assets/ui/thumbs/antenna_pennant.png",
		"rarity": "BASIC",
		"unlocked": true,
		"swatch": Color(0.62, 0.26, 1.0),
	},
	"bolt_beacon": {
		"label": "LIGHTNING ROD",
		"scene": "res://assets/models/cosmetics/antenna_lightning_rod.glb",
		"thumb": "res://assets/ui/thumbs/antenna_lightning_rod.png",
		"rarity": "SHOP",
		"unlocked": false,
		"swatch": Color(1.0, 0.78, 0.16),
	},
}

const BOOSTS: Dictionary = {
	"cryo_cyan": {
		"label": "CRYO CYAN",
		"color": Color(0.15, 0.88, 1.0),
		"thumb": "res://assets/ui/thumbs/boost_cryo_cyan.png",
		"rarity": "BASIC",
		"unlocked": true,
	},
	"solar_gold": {
		"label": "SOLAR GOLD",
		"color": Color(1.0, 0.82, 0.16),
		"thumb": "res://assets/ui/thumbs/boost_solar_gold.png",
		"rarity": "BASIC",
		"unlocked": true,
	},
	"hyper_violet": {
		"label": "HYPER VIOLET",
		"color": Color(0.72, 0.28, 1.0),
		"thumb": "res://assets/ui/thumbs/boost_hyper_violet.png",
		"rarity": "BASIC",
		"unlocked": true,
	},
	"plasma_pink": {
		"label": "PLASMA PINK",
		"color": Color(1.0, 0.26, 0.72),
		"thumb": "res://assets/ui/thumbs/boost_plasma_pink.png",
		"rarity": "SHOP",
		"unlocked": false,
	},
}

const BLADES: Dictionary = {
	"frost_steel": {
		"label": "FROST STEEL",
		"color": Color(0.82, 0.92, 1.0),
		"thumb": "res://assets/ui/thumbs/blade_frost_steel.png",
		"emissive": false,
		"rarity": "BASIC",
		"unlocked": true,
	},
	"neon_cyan": {
		"label": "NEON CYAN",
		"color": Color(0.18, 0.92, 1.0),
		"thumb": "res://assets/ui/thumbs/blade_neon_cyan.png",
		"emissive": true,
		"rarity": "BASIC",
		"unlocked": true,
	},
	"gold_edge": {
		"label": "GOLD EDGE",
		"color": Color(1.0, 0.84, 0.18),
		"thumb": "res://assets/ui/thumbs/blade_gold_edge.png",
		"emissive": true,
		"rarity": "BASIC",
		"unlocked": true,
	},
	"obsidian_violet": {
		"label": "OBSIDIAN VIOLET",
		"color": Color(0.58, 0.2, 0.96),
		"thumb": "res://assets/ui/thumbs/blade_obsidian_violet.png",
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

const SHOP_PRICES: Dictionary = {
	"sled_model:hyperion": 850,
	"paint_id:cyber_magenta": 350,
	"paint_id:titanium_ice": 450,
	"topper_id:traffic_cone": 300,
	"topper_id:angel_halo": 650,
	"antenna_id:bolt_beacon": 400,
	"boost_id:plasma_pink": 500,
	"blades_id:obsidian_violet": 450,
}

const SHOP_DESCRIPTIONS: Dictionary = {
	"sled_model:hyperion": "Prototype interceptor chassis with aggressive twin-canard aero profile.",
	"paint_id:cyber_magenta": "High-gloss neon magenta coat with electric arctic cyan trim.",
	"paint_id:titanium_ice": "Mirror-polished titanium white finish with solar gold energy lines.",
	"topper_id:traffic_cone": "Classic high-vis sculpted safety cone with dual reflective bands.",
	"topper_id:angel_halo": "Floating radiant golden halo ring with orbiting light pips.",
	"antenna_id:bolt_beacon": "Industrial Tesla coil mast crowned with an electric thunderbolt.",
	"boost_id:plasma_pink": "Superheated magenta plasma exhaust with glowing shock rings.",
	"blades_id:obsidian_violet": "Dark violet anodized cryo-blades with glowing neon edges.",
}

const STARTING_COINS: int = 1500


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
		"coins": STARTING_COINS,
		"owned_items": [],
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
			if not dict.has(key):
				continue
			if key == "coins":
				data["coins"] = maxi(0, int(dict["coins"]))
			elif key == "owned_items":
				var raw_owned: Variant = dict["owned_items"]
				var cleaned: Array[String] = []
				if typeof(raw_owned) == TYPE_ARRAY:
					for entry in (raw_owned as Array):
						cleaned.append(str(entry))
				data["owned_items"] = cleaned
			else:
				data[key] = str(dict[key])
	return data


static func save_profile(profile: Dictionary) -> void:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(profile, "\t"))
	file.close()


static func get_coins(profile: Dictionary) -> int:
	return maxi(0, int(profile.get("coins", STARTING_COINS)))


static func add_coins(amount: int) -> int:
	var profile: Dictionary = load_profile()
	var next_coins: int = maxi(0, get_coins(profile) + amount)
	profile["coins"] = next_coins
	save_profile(profile)
	return next_coins


static func make_item_key(profile_key: String, item_id: String) -> String:
	return "%s:%s" % [profile_key, item_id]


static func is_item_unlocked(profile: Dictionary, profile_key: String, item_id: String, catalog: Dictionary) -> bool:
	if catalog.has(item_id) and bool(catalog[item_id].get("unlocked", false)):
		return true
	var owned: Variant = profile.get("owned_items", [])
	if typeof(owned) == TYPE_ARRAY:
		var item_key: String = make_item_key(profile_key, item_id)
		return (owned as Array).has(item_key)
	return false


static func get_item_price(profile_key: String, item_id: String) -> int:
	return int(SHOP_PRICES.get(make_item_key(profile_key, item_id), 350))


static func buy_item(profile: Dictionary, profile_key: String, item_id: String, price: int) -> bool:
	var item_key: String = make_item_key(profile_key, item_id)
	var owned: Array = []
	var raw_owned: Variant = profile.get("owned_items", [])
	if typeof(raw_owned) == TYPE_ARRAY:
		owned = (raw_owned as Array).duplicate()
	if owned.has(item_key):
		return true
	var coins: int = get_coins(profile)
	if coins < price:
		return false
	profile["coins"] = coins - price
	owned.append(item_key)
	profile["owned_items"] = owned
	save_profile(profile)
	return true


static func get_shop_catalog() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	var sources: Array[Dictionary] = [
		{"tab": "hats", "cat": "HAT", "profile_key": "topper_id", "catalog": TOPPERS, "order": TOPPER_ORDER},
		{"tab": "body", "cat": "CHASSIS", "profile_key": "sled_model", "catalog": MODELS, "order": MODEL_ORDER},
		{"tab": "antenna", "cat": "ANTENNA", "profile_key": "antenna_id", "catalog": ANTENNAS, "order": ANTENNA_ORDER},
		{"tab": "boost", "cat": "BOOST", "profile_key": "boost_id", "catalog": BOOSTS, "order": BOOST_ORDER},
		{"tab": "paint", "cat": "PAINT", "profile_key": "paint_id", "catalog": PAINTS, "order": PAINT_ORDER},
		{"tab": "blades", "cat": "BLADES", "profile_key": "blades_id", "catalog": BLADES, "order": BLADE_ORDER},
	]
	for src in sources:
		var cat_dict: Dictionary = src["catalog"] as Dictionary
		var ord: Array[String] = src["order"] as Array[String]
		var pkey: String = str(src["profile_key"])
		for id in ord:
			var entry: Dictionary = cat_dict[id] as Dictionary
			if bool(entry.get("unlocked", false)):
				continue
			var ikey: String = make_item_key(pkey, id)
			var swatch: Color = Color(0.24, 0.88, 1.0)
			if entry.has("hull"):
				swatch = entry["hull"] as Color
			elif entry.has("color"):
				swatch = entry["color"] as Color
			elif entry.has("swatch"):
				swatch = entry["swatch"] as Color
			items.append({
				"tab": str(src["tab"]),
				"cat_label": str(src["cat"]),
				"profile_key": pkey,
				"id": id,
				"label": str(entry.get("label", id.to_upper())),
				"thumb": str(entry.get("thumb", "")),
				"swatch": swatch,
				"price": get_item_price(pkey, id),
				"desc": str(SHOP_DESCRIPTIONS.get(ikey, "Premium Zero Grip cosmetic item.")),
			})
	return items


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

	# 1. Swap Sculta 3D chassis model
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

	# 4. Rebuild Sculta 3D Cosmetic Attachments (100% .glb models, zero Godot primitives)
	var old_attach: Node = visuals.get_node_or_null("CosmeticAttachments")
	if old_attach != null:
		visuals.remove_child(old_attach)
		old_attach.queue_free()

	var attach_root: Node3D = Node3D.new()
	attach_root.name = "CosmeticAttachments"
	visuals.add_child(attach_root)

	_mount_sculta_topper(attach_root, topper_id)
	_mount_sculta_antenna(attach_root, antenna_id)
	_mount_sculta_boost_plume(attach_root, boost_col)


static func _mount_sculta_topper(root: Node3D, topper_id: String) -> void:
	if topper_id == "none" or not TOPPERS.has(topper_id):
		return
	var scene_path: String = str(TOPPERS[topper_id].get("scene", ""))
	if scene_path == "":
		return
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		return
	var inst: Node3D = packed.instantiate() as Node3D
	if inst == null:
		return
	inst.name = "TopperModel"
	var sc: float = float(TOPPERS[topper_id].get("scale", 1.0))
	inst.scale = Vector3(sc, sc, sc)
	inst.position = Vector3(0.0, 0.56, -0.06)
	inst.rotation = Vector3(0.0, PI, 0.0)
	root.add_child(inst)


static func _mount_sculta_antenna(root: Node3D, antenna_id: String) -> void:
	if antenna_id == "none" or not ANTENNAS.has(antenna_id):
		return
	var scene_path: String = str(ANTENNAS[antenna_id].get("scene", ""))
	if scene_path == "":
		return
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		return
	var inst: Node3D = packed.instantiate() as Node3D
	if inst == null:
		return
	inst.name = "AntennaModel"
	inst.position = Vector3(-0.36, 0.42, 0.98)
	inst.rotation = Vector3(0.0, PI, 0.0)
	root.add_child(inst)


static func _mount_sculta_boost_plume(root: Node3D, boost_col: Color) -> void:
	var packed: PackedScene = load(BOOST_PLUME_SCENE) as PackedScene
	if packed == null:
		return
	var inst: Node3D = packed.instantiate() as Node3D
	if inst == null:
		return
	inst.name = "BoostPreviewFlame"
	inst.position = Vector3(0.0, 0.30, 1.24)
	inst.visible = false
	root.add_child(inst)
	_tint_emissive_recursive(inst, boost_col)


static func _tint_emissive_recursive(node: Node, col: Color) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var mat: Material = mi.get_active_material(s)
				if mat is StandardMaterial3D:
					var dup: StandardMaterial3D = (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
					dup.albedo_color = col
					dup.emission_enabled = true
					dup.emission = col
					dup.emission_energy_multiplier = 2.6
					mi.set_surface_override_material(s, dup)
	for child in node.get_children():
		_tint_emissive_recursive(child, col)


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
