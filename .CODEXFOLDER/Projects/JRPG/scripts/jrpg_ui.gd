extends RefCounted

const BackdropShader := preload("res://.CODEXFOLDER/Projects/JRPG/shaders/jrpg_backdrop.gdshader")
const PanelSheenShader := preload("res://.CODEXFOLDER/Projects/JRPG/shaders/jrpg_panel_sheen.gdshader")

const INK := Color(0.055, 0.07, 0.13, 0.92)
const INK_DARK := Color(0.025, 0.03, 0.07, 0.96)
const BLUE := Color(0.12, 0.33, 0.62, 0.92)
const CYAN := Color(0.32, 0.86, 1.0, 1.0)
const GOLD := Color(1.0, 0.72, 0.28, 1.0)
const ROSE := Color(1.0, 0.30, 0.42, 1.0)
const TEXT := Color(0.94, 0.97, 1.0, 1.0)
const MUTED := Color(0.63, 0.75, 0.88, 1.0)


static func add_backdrop(parent: CanvasItem) -> ColorRect:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = BackdropShader
	bg.material = material
	parent.add_child(bg)
	return bg


static func add_sheen(parent: Control, tint: Color = BLUE) -> ColorRect:
	var sheen := ColorRect.new()
	sheen.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = PanelSheenShader
	material.set_shader_parameter("tint", tint)
	sheen.material = material
	parent.add_child(sheen)
	return sheen


static func panel_style(fill: Color = INK, border: Color = CYAN, width: int = 2) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.48)
	style.shadow_size = 10
	style.shadow_offset = Vector2(0, 4)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style


static func button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := panel_style(fill, border, 2)
	style.set_corner_radius_all(6)
	style.shadow_size = 5
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style


static func style_button(button: Button, accent: Color = CYAN) -> void:
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_color_override("font_color", TEXT)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_focus_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color(0.08, 0.1, 0.16))
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_stylebox_override("normal", button_style(Color(0.09, 0.12, 0.22, 0.94), Color(accent.r, accent.g, accent.b, 0.68)))
	button.add_theme_stylebox_override("hover", button_style(Color(0.14, 0.22, 0.36, 0.98), accent))
	button.add_theme_stylebox_override("pressed", button_style(accent, Color.WHITE))
	button.add_theme_stylebox_override("focus", button_style(Color(0.16, 0.23, 0.38, 1.0), GOLD))


static func style_label(label: Label, size: int = 18, color: Color = TEXT) -> void:
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.78))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.add_theme_font_size_override("font_size", size)


static func style_bar(bar: ProgressBar, fill: Color) -> void:
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", panel_style(Color(0.02, 0.025, 0.05, 0.88), Color(0.22, 0.29, 0.43, 0.9), 1))
	bar.add_theme_stylebox_override("fill", panel_style(fill, Color(fill.r + 0.16, fill.g + 0.12, fill.b + 0.1, 1.0), 1))
	bar.add_theme_font_size_override("font_size", 12)


static func make_tag(text: String, accent: Color = GOLD) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	style_label(label, 13, accent)
	label.add_theme_stylebox_override("normal", panel_style(Color(0.02, 0.025, 0.05, 0.82), Color(accent.r, accent.g, accent.b, 0.7), 1))
	label.custom_minimum_size = Vector2(86, 24)
	return label
