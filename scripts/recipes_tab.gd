extends MarginContainer
# Root of recipes_tab.tscn.
# Unique-name nodes: %UrlImporter, %RecipeList (ItemList), %RecipeDetail, %RecipeForm

@onready var importer: Node = %UrlImporter
@onready var recipe_list: ItemList = %RecipeList
@onready var detail: Node = %RecipeDetail
@onready var form: Node = %RecipeForm

var selected := -1


## Setting up button functions
func _ready() -> void:
	KitchenData.changed.connect(_refresh)
	importer.recipe_imported.connect(form.fill)
	importer.status.connect(detail.show_message)
	recipe_list.item_selected.connect(_on_select)
	detail.cook_pressed.connect(_on_cook)
	detail.delete_pressed.connect(_on_delete)
	_refresh()

## Rebuilds the recipe list from KitchenData (✔ = can make now, ✖ = missing ingredients),
## then restores the selection and detail panel, or shows a prompt if nothing is selected.
func _refresh() -> void:
	recipe_list.clear()
	for r in KitchenData.recipes:
		var ok: bool = KitchenData.missing(r).is_empty()
		recipe_list.add_item(("✔ " if ok else "✖ ") + r.name)
	if selected >= 0 and selected < KitchenData.recipes.size():
		recipe_list.select(selected)
		detail.show_recipe(KitchenData.recipes[selected])
	else:
		selected = -1
	
	if selected < 0:
		detail.show_message("Select a recipe to see its ingredients and steps.")


func _on_select(i: int) -> void:
	selected = i
	detail.show_recipe(KitchenData.recipes[i])


func _on_cook() -> void:
	if selected < 0:
		return
	if not KitchenData.cook(selected):
		detail.show_recipe(KitchenData.recipes[selected])  # shows what's missing


func _on_delete() -> void:
	if selected < 0:
		return
	KitchenData.delete_recipe(selected)
	selected = -1
	detail.clear()
