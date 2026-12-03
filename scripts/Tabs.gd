extends TabContainer


# Declare member variables here. Examples:
# var a = 2
# var b = "text"

var pantryScene = preload("res://pantry_tab.tscn")
var recipeScene = preload("res://recipes_tab.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	var instance = pantryScene.instantiate()
	add_child(instance)
	var instance2 = recipeScene.instantiate()
	add_child(instance2)


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass
