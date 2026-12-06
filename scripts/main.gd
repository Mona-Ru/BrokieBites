extends Control

# loads theme in to replace original Godot colors
func _ready() -> void:
	theme = KitchenTheme.make()
