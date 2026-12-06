extends VBoxContainer
# Root of recipe_form.tscn.
# Unique-name nodes: %NameEdit (LineEdit), %IngredientsEdit (TextEdit),
# %StepsEdit (TextEdit), %SaveButton (Button)

@onready var name_edit: LineEdit = %NameEdit
@onready var ingredients_edit: TextEdit = %IngredientsEdit
@onready var steps_edit: TextEdit = %StepsEdit
@onready var save_button: Button = %SaveButton

## placeholder text and sets save_button to call upon function _on_save
func _ready() -> void:
	ingredients_edit.placeholder_text = "One per line: name, qty\neggs, 2\nflour, 200"
	save_button.pressed.connect(_on_save)


## Called by recipes_tab when the importer finds a recipe.
func fill(recipe: Dictionary, source: String) -> void:
	name_edit.text = recipe.name
	var lines: Array = []
	for ing in recipe.ingredients:
		lines.append("%s, %s" % [ing.name, ing.qty])
	ingredients_edit.text = "\n".join(lines)
	steps_edit.text = recipe.steps + "\n\nSource: " + source

## Saves the form as a new recipe, then clears the fields.
## Ingredients are read one per line as "name, qty"; a missing qty defaults to 1.
func _on_save() -> void:
	var n := name_edit.text.strip_edges()
	if n == "":
		return
	var ings: Array = []
	for line in ingredients_edit.text.split("\n", false):
		var p := line.split(",")
		var iname := p[0].strip_edges().to_lower()
		if iname == "":
			continue
		ings.append({"name": iname, "qty": p[1].to_float() if p.size() > 1 else 1.0})
	KitchenData.add_recipe({"name": n, "ingredients": ings, "steps": steps_edit.text})
	name_edit.clear()
	ingredients_edit.clear()
	steps_edit.clear()
