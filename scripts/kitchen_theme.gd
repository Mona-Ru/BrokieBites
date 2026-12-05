class_name KitchenTheme
extends RefCounted
# Warm paper-style theme. Use: theme = KitchenTheme.make()

const INK := Color("#3b2f2f")
const HINT := Color("#954535")
const EDGE := Color("#B08968")


static func _box(bg: Color, border: Color = Color.TRANSPARENT, bw: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(4)
	s.set_content_margin_all(6)
	return s


static func make() -> Theme:
	var t := Theme.new()
	t.default_font_size = 18

	# Buttons
	t.set_stylebox("normal", "Button", _box(Color("#E8C9A0"), EDGE, 2))
	t.set_stylebox("hover", "Button", _box(Color("#F0D5B0"), EDGE, 2))
	t.set_stylebox("pressed", "Button", _box(Color("#D9B58A"), EDGE, 2))
	t.set_stylebox("disabled", "Button", _box(Color("#E8DCC4"), Color("#CDBE9C"), 2))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(c, "Button", INK)
	t.set_color("font_disabled_color", "Button", HINT)

	# Text fields (SpinBox uses the LineEdit style)
	for type in ["LineEdit", "TextEdit"]:
		t.set_stylebox("normal", type, _box(Color("#FFF3D6"), EDGE, 2))
		t.set_stylebox("focus", type, _box(Color("#FFF3D6"), Color("#7a5c3e"), 2))
		t.set_color("font_color", type, INK)
		t.set_color("font_placeholder_color", type, HINT)
		t.set_color("caret_color", type, INK)

	# Lists: transparent so the page shows through
	t.set_stylebox("panel", "ItemList", StyleBoxEmpty.new())
	t.set_stylebox("focus", "ItemList", StyleBoxEmpty.new())
	var sel := _box(Color("#E8C9A0"))
	t.set_stylebox("selected", "ItemList", sel)
	t.set_stylebox("selected_focus", "ItemList", sel)
	t.set_stylebox("hovered", "ItemList", _box(Color("ba5c49d6")))
	for c in ["font_color", "font_selected_color", "font_hovered_color"]:
		t.set_color(c, "ItemList", INK)

	# Plain text
	t.set_color("font_color", "Label", INK)
	t.set_color("default_color", "RichTextLabel", INK)
	return t
