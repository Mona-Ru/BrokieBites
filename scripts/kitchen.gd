extends Control
# Godot 4.x — attach to a Control node (the scene root). UI is built in code.

const SAVE_PATH := "user://kitchen.json"

var recipes: Array = []      # [{name, ingredients:[{name, qty}], steps}]
var pantry: Dictionary = {}  # {"eggs": 6.0}

var recipe_list: ItemList
var detail: RichTextLabel
var r_name: LineEdit
var r_ingr: TextEdit
var r_steps: TextEdit
var pantry_list: ItemList
var p_name: LineEdit
var p_qty: SpinBox
var url_edit: LineEdit
var http: HTTPRequest

const FRACS := {"½": 0.5, "⅓": 0.333, "⅔": 0.667, "¼": 0.25, "¾": 0.75, "⅛": 0.125}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var t := Theme.new()
	t.default_font_size = 26   # raise for bigger text everywhere
	theme = t
	_load()
	_build_ui()
	_refresh()


# ---------- UI ----------
func _btn(text: String, cb: Callable, parent: Node) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(cb)
	b.custom_minimum_size = Vector2(0, 64)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(b)
	return b


func _build_ui() -> void:
	var tabs := TabContainer.new()
	tabs.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(tabs)

	# Recipes tab
	var rv := VBoxContainer.new()
	rv.name = "Recipes"
	tabs.add_child(rv)

	http = HTTPRequest.new()
	http.timeout = 15
	http.request_completed.connect(_on_http)
	add_child(http)

	var urow := HBoxContainer.new()
	rv.add_child(urow)
	url_edit = LineEdit.new()
	url_edit.placeholder_text = "Paste recipe link"
	url_edit.custom_minimum_size.y = 56
	url_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	url_edit.text_submitted.connect(_import_url)
	urow.add_child(url_edit)
	_btn("Import", _import_url, urow)

	recipe_list = ItemList.new()
	recipe_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	recipe_list.item_selected.connect(_show_recipe)
	rv.add_child(recipe_list)

	detail = RichTextLabel.new()
	detail.bbcode_enabled = true
	detail.custom_minimum_size.y = 160
	rv.add_child(detail)

	var row := HBoxContainer.new()
	rv.add_child(row)
	_btn("Cook (use ingredients)", _cook, row)
	_btn("Delete", _delete_recipe, row)

	r_name = LineEdit.new()
	r_name.placeholder_text = "Recipe name"
	r_name.custom_minimum_size.y = 56
	rv.add_child(r_name)

	r_ingr = TextEdit.new()
	r_ingr.placeholder_text = "One per line: name, qty\neggs, 2\nflour, 200"
	r_ingr.custom_minimum_size.y = 90
	rv.add_child(r_ingr)

	r_steps = TextEdit.new()
	r_steps.placeholder_text = "Steps"
	r_steps.custom_minimum_size.y = 70
	rv.add_child(r_steps)

	_btn("Save recipe", _add_recipe, rv)

	# Pantry tab
	var pv := VBoxContainer.new()
	pv.name = "Pantry"
	tabs.add_child(pv)

	p_name = LineEdit.new()
	p_name.placeholder_text = "Ingredient"
	p_name.custom_minimum_size.y = 56
	pv.add_child(p_name)

	p_qty = SpinBox.new()
	p_qty.max_value = 100000
	p_qty.step = 0.5
	p_qty.custom_minimum_size.y = 56
	p_qty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pv.add_child(p_qty)

	var prow := HBoxContainer.new()
	pv.add_child(prow)
	_btn("Add / Update", _set_pantry, prow)
	_btn("Remove", _remove_pantry, prow)

	pantry_list = ItemList.new()
	pantry_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pantry_list.custom_minimum_size.y = 200
	pantry_list.item_selected.connect(_pick_pantry)
	pv.add_child(pantry_list)


# ---------- Recipes ----------
func _missing(r: Dictionary) -> Array:
	var out := []
	for ing in r.ingredients:
		var have: float = pantry.get(ing.name, 0.0)
		if have < ing.qty:
			out.append("%s (need %s, have %s)" % [ing.name, ing.qty, have])
	return out


func _selected(list: ItemList) -> int:
	var s := list.get_selected_items()
	return s[0] if s.size() > 0 else -1


func _show_recipe(i: int) -> void:
	var r: Dictionary = recipes[i]
	var t := "[b]%s[/b]\n" % r.name
	for ing in r.ingredients:
		t += "• %s × %s\n" % [ing.name, ing.qty]
	t += "\n%s\n\n" % r.steps
	var miss := _missing(r)
	if miss.is_empty():
		t += "[color=green]You can make this![/color]"
	else:
		t += "[color=orange]Missing:[/color]\n" + "\n".join(miss)
	detail.text = t


func _add_recipe() -> void:
	var n := r_name.text.strip_edges()
	if n == "":
		return
	var ings := []
	for line in r_ingr.text.split("\n", false):
		var p := line.split(",")
		var iname := p[0].strip_edges().to_lower()
		if iname == "":
			continue
		ings.append({"name": iname, "qty": p[1].to_float() if p.size() > 1 else 1.0})
	recipes.append({"name": n, "ingredients": ings, "steps": r_steps.text})
	r_name.clear(); r_ingr.clear(); r_steps.clear()
	_save(); _refresh()


func _delete_recipe() -> void:
	var i := _selected(recipe_list)
	if i < 0:
		return
	recipes.remove_at(i)
	detail.text = ""
	_save(); _refresh()


func _cook() -> void:
	var i := _selected(recipe_list)
	if i < 0:
		return
	var r: Dictionary = recipes[i]
	if not _missing(r).is_empty():
		_show_recipe(i)
		return
	for ing in r.ingredients:
		pantry[ing.name] = pantry.get(ing.name, 0.0) - ing.qty
		if pantry[ing.name] <= 0.0:
			pantry.erase(ing.name)
	_save(); _refresh()
	_show_recipe(i)


# ---------- Import from link ----------
func _import_url(_text: String = "") -> void:
	var u := url_edit.text.strip_edges()
	if u == "":
		return
	detail.text = "Fetching…"
	var err := http.request(u, ["User-Agent: Mozilla/5.0 (compatible; KitchenApp)"])
	if err != OK:
		detail.text = "That doesn't look like a valid link."


func _on_http(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code >= 400:
		detail.text = "Couldn't load that page (status %d)." % code
		return
	var html := body.get_string_from_utf8()
	var re := RegEx.new()
	re.compile("(?s)<script[^>]*application/ld\\+json[^>]*>(.*?)</script>")
	for m in re.search_all(html):
		var data = JSON.parse_string(m.get_string(1).strip_edges())
		var r := _find_recipe(data)
		if not r.is_empty():
			_fill_form(r)
			return
	detail.text = "No recipe data found on that page."


func _find_recipe(d) -> Dictionary:
	if d is Array:
		for x in d:
			var r := _find_recipe(x)
			if not r.is_empty():
				return r
	elif d is Dictionary:
		var t = d.get("@type", "")
		if t == "Recipe" or (t is Array and "Recipe" in t):
			return d
		if d.has("@graph"):
			return _find_recipe(d["@graph"])
	return {}


func _steps(ins) -> Array:
	var out := []
	if ins is String:
		out.append(ins)
	elif ins is Array:
		for x in ins:
			out.append_array(_steps(x))
	elif ins is Dictionary:
		if ins.has("itemListElement"):
			out.append_array(_steps(ins["itemListElement"]))
		elif ins.has("text"):
			out.append(str(ins["text"]))
	return out


func _clean(s: String) -> String:
	var tags := RegEx.new()
	tags.compile("<[^>]+>")
	s = tags.sub(s, " ", true)
	for pair in [["&amp;", "&"], ["&#39;", "'"], ["&quot;", "\""], ["&nbsp;", " "]]:
		s = s.replace(pair[0], pair[1])
	return s.strip_edges()


func _num(t: String) -> float:
	if FRACS.has(t):
		return FRACS[t]
	if "/" in t:
		var p := t.split("/")
		if p.size() == 2 and p[0].is_valid_float() and p[1].is_valid_float() and p[1].to_float() != 0.0:
			return p[0].to_float() / p[1].to_float()
		return -1.0
	return t.to_float() if t.is_valid_float() else -1.0


func _parse_ingredient(s: String) -> Array:
	var parts := s.split(" ", false)
	var qty := 0.0
	var i := 0
	while i < parts.size():
		var v := _num(parts[i])
		if v < 0.0:
			break
		qty += v
		i += 1
	if i == 0:
		qty = 1.0
	var ing := " ".join(parts.slice(i)).split(",")[0].strip_edges().to_lower()
	return [ing, snappedf(qty, 0.01)]


func _fill_form(r: Dictionary) -> void:
	r_name.text = _clean(str(r.get("name", "")))
	var lines := []
	for s in r.get("recipeIngredient", []):
		var p := _parse_ingredient(_clean(str(s)))
		if p[0] != "":
			lines.append("%s, %s" % [p[0], p[1]])
	r_ingr.text = "\n".join(lines)
	var steps := []
	var n := 1
	for s in _steps(r.get("recipeInstructions", [])):
		steps.append("%d. %s" % [n, _clean(s)])
		n += 1
	steps.append("\nSource: " + url_edit.text.strip_edges())
	r_steps.text = "\n".join(steps)
	url_edit.clear()
	detail.text = "Imported. Review the fields below, then tap Save recipe."


# ---------- Pantry ----------
func _pick_pantry(i: int) -> void:
	var k: String = pantry_list.get_item_metadata(i)
	p_name.text = k
	p_qty.value = pantry[k]


func _set_pantry() -> void:
	var n := p_name.text.strip_edges().to_lower()
	if n == "":
		return
	p_qty.apply()   # commit a typed value even if Enter wasn't pressed
	pantry[n] = p_qty.value
	_refresh()
	_save()
	p_name.clear()
	p_qty.value = 0


func _remove_pantry() -> void:
	var i := _selected(pantry_list)
	if i < 0:
		return
	pantry.erase(pantry_list.get_item_metadata(i))
	_save(); _refresh()


# ---------- Refresh / persistence ----------
func _refresh() -> void:
	recipe_list.clear()
	for r in recipes:
		var ok := _missing(r).is_empty()
		recipe_list.add_item(("✔ " if ok else "✖ ") + r.name)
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
	f.store_string(JSON.stringify({"recipes": recipes, "pantry": pantry}))


func _load() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if data is Dictionary:
		recipes = data.get("recipes", [])
		pantry = data.get("pantry", {})
