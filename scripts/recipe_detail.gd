extends VBoxContainer
# Root of recipe_detail.tscn.
# Unique-name nodes: %Text (RichTextLabel, bbcode on), %CookButton, %DeleteButton

signal cook_pressed
signal delete_pressed

@onready var text: RichTextLabel = %Text
@onready var cook_button: Button = %CookButton
@onready var delete_button: Button = %DeleteButton


func _ready() -> void:
	text.bbcode_enabled = true
	cook_button.pressed.connect(func(): cook_pressed.emit())
	delete_button.pressed.connect(func(): delete_pressed.emit())

## Shows recipe and tells you wether or not you could make it
## If not, text will show what ingredients are missing
func show_recipe(r: Dictionary) -> void:
	var t := "[b]%s[/b]\n" % _esc(r.name)
	for ing in r.ingredients:
		t += "• %s × %s\n" % [_esc(ing.name), ing.qty]
	t += "\n%s\n\n" % _esc(r.steps)
	var miss: Array = KitchenData.missing(r)
	if miss.is_empty():
		t += "[color=green]You can make this![/color]"
	else:
		t += "[color=8B112C]Missing:[/color]\n" + _esc("\n".join(miss))
	text.text = t


func show_message(message: String) -> void:
	text.text = _esc(message)


func clear() -> void:
	text.text = ""


func _esc(s: String) -> String:
	return s.replace("[", "[lb]")
