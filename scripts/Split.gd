extends VSplitContainer


# Declare member variables here. Examples:
# var a = 2
# var b = "text"
var scene = preload("res://recipe_detail.tscn")

# Called when the node enters the scene tree for the first time.
func _ready():
	var instance = scene.instantiate()
	add_child(instance)

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass
