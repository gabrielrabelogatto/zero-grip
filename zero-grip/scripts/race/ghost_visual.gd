class_name GhostVisual
extends Node3D

## Applies a translucent holographic cyan material override to all child meshes.

@export var ghost_color: Color = Color(0.20, 0.90, 1.0, 0.36)


func _ready() -> void:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = ghost_color
	mat.emission_enabled = true
	mat.emission = Color(0.12, 0.85, 1.0)
	mat.emission_energy_multiplier = 1.4
	mat.roughness = 0.15
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_apply_recursive(self, mat)


func _apply_recursive(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = mat
	for child in node.get_children():
		_apply_recursive(child, mat)
