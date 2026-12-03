extends VBoxContainer
# Attach to the root of pantry_tab.tscn.
# In the Scene dock, right-click each node below -> "Access as Unique Name".

const SAVE_PATH := "user://pantry.json"

var pantry: Dictionary = {}

@onready var pantry_list: ItemList = %PantryList
@onready var name_edit: LineEdit = %NameEdit
@onready var qty_box: SpinBox = %QtyBox
@onready var save_button: Button = %SaveButton
@onready var remove_button: Button = %RemoveButton


func _ready() -> void:
	save_button.pressed.connect(_on_save)
	remove_button.pressed.connect(_on_remove)
	pantry_list.item_selected.connect(_on_pick)
	_load()
	_refresh()


func _on_save() -> void:
	var n := name_edit.text.strip_edges().to_lower()
	if n == "":
		return
	qty_box.apply()
	pantry[n] = qty_box.value
	_refresh()
	_save()
	name_edit.clear()
	qty_box.value = 0


func _on_remove() -> void:
	var sel := pantry_list.get_selected_items()
	if sel.is_empty():
		return
	pantry.erase(pantry_list.get_item_metadata(sel[0]))
	_refresh()
	_save()


func _on_pick(i: int) -> void:
	var k: String = pantry_list.get_item_metadata(i)
	name_edit.text = k
	qty_box.value = pantry[k]


func _refresh() -> void:
	pantry_list.clear()
	var keys := pantry.keys()
	keys.sort()
	for k in keys:
		var idx := pantry_list.add_item("%s × %s" % [k, pantry[k]])
		pantry_list.set_item_metadata(idx, k)


func _save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_error("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify(pantry))


func _load() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if data is Dictionary:
		pantry = data
