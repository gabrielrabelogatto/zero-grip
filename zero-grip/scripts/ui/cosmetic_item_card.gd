class_name CosmeticItemCard
extends Button

## Reusable Rocket League-style 3D thumbnail item card used by both Garage and Item Shop.

const LOCK_ICON: Texture2D = preload("res://assets/ui/icons/ic_lock.svg")

@onready var _preview_frame: PanelContainer = %PreviewFrame
@onready var _thumb_rect: TextureRect = %ThumbRect
@onready var _category_label: Label = %CategoryLabel
@onready var _badge_panel: PanelContainer = %BadgePanel
@onready var _lock_icon: TextureRect = %LockIcon
@onready var _badge_label: Label = %BadgeLabel
@onready var _name_label: Label = %NameLabel


func configure_garage(label_txt: String, swatch_col: Color, thumb_path: String, unlocked: bool, equipped: bool) -> void:
	custom_minimum_size = Vector2(0, 136)
	_apply_card_style(
		Color(0.10, 0.24, 0.36, 0.82) if equipped else (Color(0.08, 0.10, 0.20, 0.82) if unlocked else Color(0.06, 0.07, 0.14, 0.72)),
		Color(1.0, 0.84, 0.18, 1.0) if equipped else (Color(0.22, 0.78, 1.0, 0.45) if unlocked else Color(1.0, 0.76, 0.20, 0.28)),
		Color(1.0, 0.88, 0.28, 1.0) if equipped else Color(0.28, 0.92, 1.0, 0.92)
	)
	_apply_preview_frame(swatch_col if unlocked else swatch_col.darkened(0.55), thumb_path, Color(1, 1, 1, 1) if unlocked else Color(0.55, 0.58, 0.72, 0.78))

	_category_label.visible = false
	_name_label.text = label_txt
	_name_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.72, 1.0) if equipped else (Color(0.95, 0.97, 1.0, 1.0) if unlocked else Color(0.68, 0.72, 0.84, 0.82)))

	if equipped or not unlocked:
		_badge_panel.visible = true
		_lock_icon.visible = not unlocked
		_badge_label.text = "EQUIPPED" if equipped else "SHOP"
		_set_badge_style(
			Color(1.0, 0.82, 0.14, 0.95) if equipped else Color(0.16, 0.14, 0.28, 0.92),
			Color(0.08, 0.04, 0.18, 1.0) if equipped else Color(1.0, 0.86, 0.34, 0.95)
		)
	else:
		_badge_panel.visible = false


func configure_shop(label_txt: String, cat_txt: String, swatch_col: Color, thumb_path: String, price: int, owned: bool, equipped: bool, selected: bool) -> void:
	custom_minimum_size = Vector2(0, 152)
	_apply_card_style(
		Color(0.14, 0.22, 0.36, 0.88) if selected else (Color(0.08, 0.16, 0.22, 0.82) if owned else Color(0.08, 0.09, 0.20, 0.84)),
		Color(1.0, 0.85, 0.18, 1.0) if selected else (Color(0.18, 0.86, 0.62, 0.65) if owned else Color(0.24, 0.78, 1.0, 0.42)),
		Color(1.0, 0.88, 0.28, 1.0)
	)
	_apply_preview_frame(swatch_col, thumb_path, Color(1, 1, 1, 1))

	_category_label.visible = true
	_category_label.text = cat_txt
	_name_label.text = label_txt
	_name_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.72, 1.0) if selected else Color(0.95, 0.97, 1.0, 1.0))

	_badge_panel.visible = true
	_lock_icon.visible = false
	if equipped:
		_badge_label.text = "EQUIPPED"
		_set_badge_style(Color(1.0, 0.82, 0.14, 0.96), Color(0.08, 0.04, 0.18, 1.0))
	elif owned:
		_badge_label.text = "OWNED"
		_set_badge_style(Color(0.14, 0.82, 0.56, 0.94), Color(0.04, 0.12, 0.10, 1.0))
	else:
		_badge_label.text = "%d CR" % price
		_set_badge_style(Color(0.12, 0.10, 0.24, 0.94), Color(1.0, 0.86, 0.28, 1.0))


func _apply_card_style(bg_col: Color, border_col: Color, hover_border_col: Color) -> void:
	var normal_sb: StyleBoxFlat = StyleBoxFlat.new()
	normal_sb.set_corner_radius_all(10)
	normal_sb.border_width_left = 2
	normal_sb.border_width_top = 2
	normal_sb.border_width_right = 2
	normal_sb.border_width_bottom = 3
	normal_sb.bg_color = bg_col
	normal_sb.border_color = border_col

	var hover_sb: StyleBoxFlat = normal_sb.duplicate() as StyleBoxFlat
	hover_sb.bg_color = bg_col.lightened(0.12)
	hover_sb.border_color = hover_border_col

	add_theme_stylebox_override("normal", normal_sb)
	add_theme_stylebox_override("hover", hover_sb)
	add_theme_stylebox_override("pressed", normal_sb)


func _apply_preview_frame(accent_col: Color, thumb_path: String, tint: Color) -> void:
	var pf_sb: StyleBoxFlat = StyleBoxFlat.new()
	pf_sb.bg_color = Color(0.04, 0.05, 0.12, 0.90)
	pf_sb.set_corner_radius_all(7)
	pf_sb.border_width_bottom = 2
	pf_sb.border_color = accent_col
	_preview_frame.add_theme_stylebox_override("panel", pf_sb)

	if not thumb_path.is_empty() and ResourceLoader.exists(thumb_path):
		_thumb_rect.texture = load(thumb_path) as Texture2D
		_thumb_rect.visible = true
		_thumb_rect.modulate = tint
	else:
		_thumb_rect.texture = null
		_thumb_rect.visible = false


func _set_badge_style(bg_col: Color, font_col: Color) -> void:
	var b_sb: StyleBoxFlat = StyleBoxFlat.new()
	b_sb.set_corner_radius_all(4)
	b_sb.bg_color = bg_col
	b_sb.content_margin_left = 4.0
	b_sb.content_margin_right = 4.0
	_badge_panel.add_theme_stylebox_override("panel", b_sb)
	_badge_label.add_theme_color_override("font_color", font_col)
