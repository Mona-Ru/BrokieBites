extends VBoxContainer


# Declare member variables here. Examples:
# var a = 2
# var b = "text"
var scene = preload("res://url_importer.tscn")
var scene2 = preload("res://recipe_form.tscn")



# Called when the node enters the scene tree for the first time.
func _ready():
	var instance = scene.instantiate()
	add_child(instance)
	var instance2 = scene2.instantiate()
	add_child(instance2)


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass
