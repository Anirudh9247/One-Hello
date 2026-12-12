class_name JournalTheme
extends RefCounted

const PARCHMENT := Color("faf3e6")
const PAPER_INSET := Color("f2e6d0")
const WALNUT := Color("5b3e2b")
const HONEY_OAK := Color("8c6239")
const AMBER := Color("e59a3c")
const NIGHT_INDIGO := Color("1b263b")
const SAGE := Color("7ba05b")
const ESPRESSO := Color("2d221c")
const MUTED_WALNUT := Color("6a5243")
const CLAY_WARN := Color("b85d43")
const HUD_BG := Color("1b263bf0")

static func make_panel_style(
	bg: Color = PARCHMENT,
	border: Color = WALNUT,
	border_width: int = 2,
	radius: int = 12,
	margin_h: float = 18.0,
	margin_v: float = 16.0
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = margin_h
	style.content_margin_right = margin_h
	style.content_margin_top = margin_v
	style.content_margin_bottom = margin_v
	return style

static func style_button(button: Button, primary: bool = false, dark_surface: bool = false) -> void:
	var normal_bg := AMBER if primary else (Color("2c3952") if dark_surface else PAPER_INSET)
	var hover_bg := Color("efa84c") if primary else (Color("3a4b6b") if dark_surface else Color("e9d8bc"))
	var pressed_bg := Color("cf832a") if primary else (Color("1e293d") if dark_surface else Color("dec9a6"))
	var disabled_bg := Color("242e42") if dark_surface else Color("ebe1cf")
	var border := WALNUT if primary else (HONEY_OAK if not dark_surface else Color("8c6239"))
	var text_col := ESPRESSO if not dark_surface else PARCHMENT
	var disabled_text := Color("8c97a8") if dark_surface else Color("9e8d7d")

	button.add_theme_stylebox_override("normal", make_panel_style(normal_bg, border, 2 if primary else 1, 8, 14.0, 8.0))
	button.add_theme_stylebox_override("hover", make_panel_style(hover_bg, WALNUT if not dark_surface else AMBER, 2 if primary else 1, 8, 14.0, 8.0))
	button.add_theme_stylebox_override("pressed", make_panel_style(pressed_bg, WALNUT, 2 if primary else 1, 8, 14.0, 8.0))
	button.add_theme_stylebox_override("disabled", make_panel_style(disabled_bg, Color("48556a") if dark_surface else Color("cbbba5"), 1, 8, 14.0, 8.0))
	button.add_theme_stylebox_override("focus", make_panel_style(hover_bg, AMBER, 2, 8, 14.0, 8.0))
	button.add_theme_color_override("font_color", text_col)
	button.add_theme_color_override("font_hover_color", text_col)
	button.add_theme_color_override("font_pressed_color", text_col)
	button.add_theme_color_override("font_focus_color", text_col)
	button.add_theme_color_override("font_disabled_color", disabled_text)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

static func style_option_button(option: OptionButton) -> void:
	style_button(option, false, false)
	var popup := option.get_popup()
	if popup != null:
		popup.add_theme_stylebox_override("panel", make_panel_style(PARCHMENT, WALNUT, 2, 8, 8.0, 8.0))
		popup.add_theme_stylebox_override("hover", make_panel_style(Color("edd9b8"), HONEY_OAK, 1, 6, 8.0, 6.0))
		popup.add_theme_color_override("font_color", ESPRESSO)
		popup.add_theme_color_override("font_hover_color", ESPRESSO)
		popup.add_theme_color_override("font_accelerator_color", MUTED_WALNUT)

static func style_label(label: Label, size: int = 15, color: Color = ESPRESSO) -> void:
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
