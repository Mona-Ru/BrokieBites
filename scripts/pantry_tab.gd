extends MarginContainer
# Root of pantry_tab.tscn.
# Unique-name nodes: %PantryList (ItemList), %NameEdit (LineEdit), %QtyBox (SpinBox),
# %SaveButton (Button), %RemoveButton (Button)

@onready var pantry_list: ItemList = %PantryList
@onready var name_edit: LineEdit = %NameEdit
@onready var qty_box: SpinBox = %QtyBox
@onready var save_button: Button = %SaveButton
@onready var remove_button: Button = %RemoveButton

## Button functions initialized 
func _ready() -> void:
	KitchenData.changed.connect(_refresh)
	save_button.pressed.connect(_on_save)
	remove_button.pressed.connect(_on_remove)
	pantry_list.item_selected.connect(_on_pick)
	_refresh()

## Adds the ingredient to the pantry, or updates its quantity if it already exists
## The name is lowercased so it matches recipe ingredients. Clears the fields afterward.
func _on_save() -> void:
	var n := name_edit.text.strip_edges().to_lower()
	if n == "":
		return
	qty_box.apply()
	KitchenData.set_pantry(n, qty_box.value)
	name_edit.clear()
	qty_box.value = 0

# If ingredient is selected and remove is clicked, removes the pantry item
func _on_remove() -> void:
	var sel := pantry_list.get_selected_items()
	if sel.is_empty():
		return
	KitchenData.remove_pantry(pantry_list.get_item_metadata(sel[0]))


func _on_pick(i: int) -> void:
	var k: String = pantry_list.get_item_metadata(i)
	name_edit.text = k
	qty_box.value = KitchenData.pantry[k]


func _refresh() -> void:
	pantry_list.clear()
	var keys: Array = KitchenData.pantry.keys()
	keys.sort()
	for k in keys:
		var idx := pantry_list.add_item("%s × %s" % [k, KitchenData.pantry[k]])
		pantry_list.set_item_metadata(idx, k)
