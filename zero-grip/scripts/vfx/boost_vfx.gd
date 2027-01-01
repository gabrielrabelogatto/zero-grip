class_name BoostVfx
extends Node3D

## AAA multi-layered Boost VFX controller for Zero Grip Aero-Sleds:
## 1) Sculta 3D boost_plume.glb with animated volumetric plasma shader
## 2) Dual high-velocity thruster spark jets (GPUParticles3D)
## 3) Dual world-space glowing plasma vapor trails (GPUParticles3D)
## 4) Radial sonic shockwave burst on ignition / Snap-Boost / Cryo-Pad
## 5) Optional screen-space radial speedlines for the player camera

const BOOST_PLUME_SCENE: String = "res://assets/models/cosmetics/boost_plume.glb"
const PLASMA_SHADER: Shader = preload("res://assets/shaders/boost_plasma.gdshader")
const SPEEDLINES_SHADER: Shader = preload("res://assets/shaders/boost_speedlines.gdshader")

const LEFT_NOZZLE: Vector3 = Vector3(-0.22, 0.30, 1.25)
const RIGHT_NOZZLE: Vector3 = Vector3(0.22, 0.30, 1.25)

var _boost_color: Color = Color(0.15, 0.88, 1.0)
var _active_color: Color = Color(0.15, 0.88, 1.0)
var _current_intensity: float = 0.0
var _target_intensity: float = 0.0
var _burst_flash: float = 0.0
var _was_active: bool = false
var _time: float = 0.0

var _plume_root: Node3D
var _plume_mats: Array[ShaderMaterial] = []
var _sparks_left: GPUParticles3D
var _sparks_right: GPUParticles3D
var _trail_left: GPUParticles3D
var _trail_right: GPUParticles3D
var _shockwave: GPUParticles3D
var _spark_mat: StandardMaterial3D
var _trail_mat: StandardMaterial3D
var _shock_mat: StandardMaterial3D

var _screen_layer: CanvasLayer
var _speedlines_mat: ShaderMaterial


func _ready() -> void:
	_build_sculta_plume()
	_build_thruster_particles()
	_apply_color_to_vfx(_boost_color)


func enable_player_screen_fx() -> void:
	if _screen_layer != null:
		return
	_screen_layer = CanvasLayer.new()
	_screen_layer.name = "BoostSpeedlinesLayer"
	_screen_layer.layer = 1
	add_child(_screen_layer)

	var rect: ColorRect = ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speedlines_mat = ShaderMaterial.new()
	_speedlines_mat.shader = SPEEDLINES_SHADER
	_speedlines_mat.set_shader_parameter("tint_color", _boost_color)
	_speedlines_mat.set_shader_parameter("intensity", 0.0)
	rect.material = _speedlines_mat
	_screen_layer.add_child(rect)


func set_boost_color(col: Color) -> void:
	_boost_color = col
	_active_color = col
	_apply_color_to_vfx(col)


func set_boost_state(
	active: bool,
	intensity: float = 1.0,
	speed_ratio: float = 0.0,
	override_color: Color = Color(0.0, 0.0, 0.0, 0.0)
) -> void:
	var desired_col: Color = override_color if override_color.a > 0.5 else _boost_color
	if not desired_col.is_equal_approx(_active_color):
		_active_color = desired_col
		_apply_color_to_vfx(_active_color)

	if active and not _was_active:
		trigger_burst(_active_color)
	_was_active = active

	_target_intensity = clampf(intensity, 0.0, 1.6) if active else 0.0

	if _sparks_left != null:
		_sparks_left.emitting = active
	if _sparks_right != null:
		_sparks_right.emitting = active
	if _trail_left != null:
		_trail_left.emitting = active or speed_ratio > 0.78
	if _trail_right != null:
		_trail_right.emitting = active or speed_ratio > 0.78

	if _speedlines_mat != null:
		var line_target: float = 0.0
		if active:
			line_target = clampf(0.45 + intensity * 0.55 + _burst_flash * 0.45, 0.0, 1.35)
		elif speed_ratio > 0.72:
			line_target = clampf((speed_ratio - 0.72) * 1.4, 0.0, 0.45)
		var cur: float = float(_speedlines_mat.get_shader_parameter("intensity"))
		_speedlines_mat.set_shader_parameter("intensity", lerpf(cur, line_target, 0.16))
		_speedlines_mat.set_shader_parameter("tint_color", _active_color)


func trigger_burst(burst_color: Color = Color(0.0, 0.0, 0.0, 0.0)) -> void:
	var col: Color = burst_color if burst_color.a > 0.5 else _active_color
	_burst_flash = 1.0
	if _shock_mat != null:
		_shock_mat.albedo_color = col.lightened(0.25)
		_shock_mat.emission = col
	if _shockwave != null:
		_shockwave.restart()
		_shockwave.emitting = true


func _process(delta: float) -> void:
	_time += delta
	_burst_flash = maxf(0.0, _burst_flash - delta * 2.8)
	var rate: float = 16.0 if _target_intensity > _current_intensity else 10.0
	_current_intensity = lerpf(_current_intensity, _target_intensity, minf(1.0, delta * rate))

	var total_power: float = _current_intensity + _burst_flash * 0.55
	if _plume_root != null:
		var show_plume: bool = total_power > 0.04
		_plume_root.visible = show_plume
		if show_plume:
			var pulse: float = 1.0 + sin(_time * 32.0) * 0.10
			var width_scale: float = clampf(0.72 + total_power * 0.34, 0.55, 1.35)
			var length_scale: float = clampf((0.45 + total_power * 0.92) * pulse, 0.35, 1.95)
			_plume_root.scale = Vector3(width_scale, width_scale, length_scale)
			for sm in _plume_mats:
				sm.set_shader_parameter("intensity", total_power)


func _build_sculta_plume() -> void:
	var packed: PackedScene = load(BOOST_PLUME_SCENE) as PackedScene
	if packed == null:
		return
	var inst: Node3D = packed.instantiate() as Node3D
	if inst == null:
		return
	inst.name = "BoostPreviewFlame"
	inst.position = Vector3(0.0, 0.30, 1.24)
	inst.visible = false
	add_child(inst)
	_plume_root = inst
	_apply_plasma_shader_recursive(inst)


func _apply_plasma_shader_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var sm: ShaderMaterial = ShaderMaterial.new()
				sm.shader = PLASMA_SHADER
				sm.set_shader_parameter("boost_color", _boost_color)
				sm.set_shader_parameter("core_color", Color(0.95, 0.99, 1.0, 1.0))
				sm.set_shader_parameter("intensity", 1.0)
				mi.set_surface_override_material(s, sm)
				_plume_mats.append(sm)
	for child in node.get_children():
		_apply_plasma_shader_recursive(child)


func _build_thruster_particles() -> void:
	var glow_tex: GradientTexture2D = _make_radial_glow_texture(false)
	var ring_tex: GradientTexture2D = _make_radial_glow_texture(true)

	# 1. High-speed plasma embers / sparks material (additive billboard)
	_spark_mat = StandardMaterial3D.new()
	_spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_spark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_spark_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_spark_mat.vertex_color_use_as_albedo = true
	_spark_mat.albedo_texture = glow_tex
	_spark_mat.emission_enabled = true
	_spark_mat.emission_energy_multiplier = 2.6

	var spark_mesh: QuadMesh = QuadMesh.new()
	spark_mesh.size = Vector2(0.14, 0.14)
	spark_mesh.material = _spark_mat

	_sparks_left = _create_spark_emitter("BoostSparksLeft", LEFT_NOZZLE, spark_mesh)
	_sparks_right = _create_spark_emitter("BoostSparksRight", RIGHT_NOZZLE, spark_mesh)

	# 2. World-space plasma vapor trail material
	_trail_mat = StandardMaterial3D.new()
	_trail_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_trail_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_trail_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_trail_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_trail_mat.vertex_color_use_as_albedo = true
	_trail_mat.albedo_texture = glow_tex
	_trail_mat.emission_enabled = true
	_trail_mat.emission_energy_multiplier = 2.0

	var trail_mesh: QuadMesh = QuadMesh.new()
	trail_mesh.size = Vector2(0.32, 0.32)
	trail_mesh.material = _trail_mat

	_trail_left = _create_trail_emitter("BoostTrailLeft", LEFT_NOZZLE, trail_mesh)
	_trail_right = _create_trail_emitter("BoostTrailRight", RIGHT_NOZZLE, trail_mesh)

	# 3. Sonic shockwave ring burst on ignition / Snap-Boost / Cryo-Pad
	_shock_mat = StandardMaterial3D.new()
	_shock_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_shock_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_shock_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_shock_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_shock_mat.vertex_color_use_as_albedo = true
	_shock_mat.albedo_texture = ring_tex
	_shock_mat.emission_enabled = true
	_shock_mat.emission_energy_multiplier = 3.2

	var shock_mesh: QuadMesh = QuadMesh.new()
	shock_mesh.size = Vector2(1.4, 1.4)
	shock_mesh.material = _shock_mat

	_shockwave = GPUParticles3D.new()
	_shockwave.name = "BoostShockwave"
	_shockwave.position = Vector3(0.0, 0.30, 1.32)
	_shockwave.amount = 2
	_shockwave.lifetime = 0.28
	_shockwave.one_shot = true
	_shockwave.explosiveness = 1.0
	_shockwave.emitting = false
	_shockwave.local_coords = false
	_shockwave.draw_pass_1 = shock_mesh

	var shock_pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	shock_pm.direction = Vector3(0.0, 0.0, 1.0)
	shock_pm.spread = 0.0
	shock_pm.initial_velocity_min = 2.0
	shock_pm.initial_velocity_max = 3.5
	shock_pm.gravity = Vector3.ZERO
	var shock_curve: Curve = Curve.new()
	shock_curve.add_point(Vector2(0.0, 0.22))
	shock_curve.add_point(Vector2(1.0, 1.65))
	var shock_scale_tex: CurveTexture = CurveTexture.new()
	shock_scale_tex.curve = shock_curve
	shock_pm.scale_curve = shock_scale_tex

	var shock_grad: Gradient = Gradient.new()
	shock_grad.set_color(0, Color(1.0, 1.0, 1.0, 0.95))
	shock_grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var shock_col_tex: GradientTexture1D = GradientTexture1D.new()
	shock_col_tex.gradient = shock_grad
	shock_pm.color_ramp = shock_col_tex

	_shockwave.process_material = shock_pm
	add_child(_shockwave)


func _create_spark_emitter(node_name: String, pos: Vector3, mesh: Mesh) -> GPUParticles3D:
	var p: GPUParticles3D = GPUParticles3D.new()
	p.name = node_name
	p.position = pos
	p.amount = 44
	p.lifetime = 0.28
	p.emitting = false
	p.local_coords = false
	p.draw_pass_1 = mesh

	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.07
	pm.direction = Vector3(0.0, 0.02, 1.0)
	pm.spread = 16.0
	pm.initial_velocity_min = 11.0
	pm.initial_velocity_max = 19.0
	pm.gravity = Vector3(0.0, 0.4, 0.0)
	pm.damping_min = 4.0
	pm.damping_max = 8.0

	var sc: Curve = Curve.new()
	sc.add_point(Vector2(0.0, 1.15))
	sc.add_point(Vector2(0.5, 0.72))
	sc.add_point(Vector2(1.0, 0.0))
	var sc_tex: CurveTexture = CurveTexture.new()
	sc_tex.curve = sc
	pm.scale_curve = sc_tex

	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var col_tex: GradientTexture1D = GradientTexture1D.new()
	col_tex.gradient = grad
	pm.color_ramp = col_tex

	p.process_material = pm
	add_child(p)
	return p


func _create_trail_emitter(node_name: String, pos: Vector3, mesh: Mesh) -> GPUParticles3D:
	var p: GPUParticles3D = GPUParticles3D.new()
	p.name = node_name
	p.position = pos
	p.amount = 64
	p.lifetime = 0.36
	p.emitting = false
	p.local_coords = false
	p.draw_pass_1 = mesh

	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
	pm.direction = Vector3(0.0, 0.0, 1.0)
	pm.spread = 4.0
	pm.initial_velocity_min = 2.5
	pm.initial_velocity_max = 4.5
	pm.gravity = Vector3.ZERO

	var sc: Curve = Curve.new()
	sc.add_point(Vector2(0.0, 0.95))
	sc.add_point(Vector2(0.4, 0.75))
	sc.add_point(Vector2(1.0, 0.05))
	var sc_tex: CurveTexture = CurveTexture.new()
	sc_tex.curve = sc
	pm.scale_curve = sc_tex

	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 1.0, 1.0, 0.75))
	grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var col_tex: GradientTexture1D = GradientTexture1D.new()
	col_tex.gradient = grad
	pm.color_ramp = col_tex

	p.process_material = pm
	add_child(p)
	return p


func _make_radial_glow_texture(is_ring: bool) -> GradientTexture2D:
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	var g: Gradient = Gradient.new()
	if is_ring:
		g.set_offset(0, 0.0)
		g.set_color(0, Color(1.0, 1.0, 1.0, 0.0))
		g.add_point(0.58, Color(1.0, 1.0, 1.0, 0.0))
		g.add_point(0.76, Color(1.0, 1.0, 1.0, 1.0))
		g.set_offset(g.get_point_count() - 1, 1.0)
		g.set_color(g.get_point_count() - 1, Color(1.0, 1.0, 1.0, 0.0))
	else:
		g.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
		g.add_point(0.35, Color(1.0, 1.0, 1.0, 0.78))
		g.set_color(g.get_point_count() - 1, Color(1.0, 1.0, 1.0, 0.0))
	tex.gradient = g
	return tex


func _apply_color_to_vfx(col: Color) -> void:
	for sm in _plume_mats:
		sm.set_shader_parameter("boost_color", col)
		sm.set_shader_parameter("core_color", col.lerp(Color(1.0, 1.0, 1.0), 0.72))
	if _spark_mat != null:
		_spark_mat.albedo_color = col.lightened(0.18)
		_spark_mat.emission = col
	if _trail_mat != null:
		_trail_mat.albedo_color = col
		_trail_mat.emission = col
	if _shock_mat != null:
		_shock_mat.albedo_color = col.lightened(0.25)
		_shock_mat.emission = col
	if _speedlines_mat != null:
		_speedlines_mat.set_shader_parameter("tint_color", col)
