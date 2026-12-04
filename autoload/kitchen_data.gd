extends Node
# Autoload this as "KitchenData" (Project Settings -> Globals -> Autoload).

signal changed

const SAVE_PATH := "user://kitchen.json"

var recipes: Array = []      # [{name, ingredients:[{name, qty}], steps}]
var pantry: Dictionary = {}  # {"eggs": 6.0}


func _ready() -> void:
	load_data()


func add_recipe(recipe: Dictionary) -> void:
	recipes.append(recipe)
	_commit()


func delete_recipe(index: int) -> void:
	if index < 0 or index >= recipes.size():
		return
	recipes.remove_at(index)
	_commit()


func set_pantry(item: String, qty: float) -> void:
	pantry[item] = qty
	_commit()


func remove_pantry(item: String) -> void:
	pantry.erase(item)
	_commit()


func missing(recipe: Dictionary) -> Array:
	var out: Array = []
	for ing in recipe.ingredients:
		var have: float = pantry.get(ing.name, 0.0)
		if have < ing.qty:
			out.append("%s (need %s, have %s)" % [ing.name, ing.qty, have])
	return out


func cook(index: int) -> bool:
	if index < 0 or index >= recipes.size():
		return false
	var r: Dictionary = recipes[index]
	if not missing(r).is_empty():
		return false
	for ing in r.ingredients:
		var left: float = pantry.get(ing.name, 0.0) - ing.qty
		if left <= 0.0:
			pantry.erase(ing.name)
		else:
			pantry[ing.name] = left
	_commit()
	return true


func _commit() -> void:
	save_data()
	changed.emit()


func save_data() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_error("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify({"recipes": recipes, "pantry": pantry}))


func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if data is Dictionary:
		recipes = data.get("recipes", [])
		pantry = data.get("pantry", {})
	changed.emit()
