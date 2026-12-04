class_name RecipeParser
extends RefCounted
# Pure parsing helpers. No scene needed; call RecipeParser.parse(html).

const FRACS := {"½": 0.5, "⅓": 0.333, "⅔": 0.667, "¼": 0.25, "¾": 0.75, "⅛": 0.125}


# Returns {name, ingredients:[{name, qty}], steps} or {} if no recipe found.
static func parse(html: String) -> Dictionary:
	var re := RegEx.new()
	re.compile("(?s)<script[^>]*application/ld\\+json[^>]*>(.*?)</script>")
	for m in re.search_all(html):
		var data = JSON.parse_string(m.get_string(1).strip_edges())
		var r := _find_recipe(data)
		if not r.is_empty():
			return _build(r)
	return {}


static func _build(r: Dictionary) -> Dictionary:
	var raw = r.get("recipeIngredient", [])
	if raw is String:
		raw = [raw]
	var ings: Array = []
	for s in raw:
		var p := parse_ingredient(clean(str(s)))
		if p[0] != "":
			ings.append({"name": p[0], "qty": p[1]})
	var steps: Array = []
	var n := 1
	for s in _steps(r.get("recipeInstructions", [])):
		steps.append("%d. %s" % [n, clean(str(s))])
		n += 1
	return {
		"name": clean(str(r.get("name", ""))),
		"ingredients": ings,
		"steps": "\n".join(steps),
	}


static func _find_recipe(d) -> Dictionary:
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


static func _steps(ins) -> Array:
	var out: Array = []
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


static func clean(s: String) -> String:
	var tags := RegEx.new()
	tags.compile("<[^>]+>")
	s = tags.sub(s, " ", true)
	for pair in [["&amp;", "&"], ["&#39;", "'"], ["&quot;", "\""], ["&nbsp;", " "]]:
		s = s.replace(pair[0], pair[1])
	return s.strip_edges()


static func _num(t: String) -> float:
	if FRACS.has(t):
		return FRACS[t]
	if "/" in t:
		var p := t.split("/")
		if p.size() == 2 and p[0].is_valid_float() and p[1].is_valid_float() and p[1].to_float() != 0.0:
			return p[0].to_float() / p[1].to_float()
		return -1.0
	return t.to_float() if t.is_valid_float() else -1.0


const UNITS := ["cup", "cups", "tbsp", "tablespoon", "tablespoons", "tsp", "teaspoon", "teaspoons",
	"oz", "ounce", "ounces", "lb", "lbs", "pound", "pounds", "g", "gram", "grams", "kg",
	"ml", "l", "pinch", "dash", "can", "cans", "clove", "cloves"]


# "1 1/2 cups flour, sifted" -> ["flour", 1.5]
# Drops the unit, "(notes)", text after a comma, and "or ..." alternatives.
static func parse_ingredient(s: String) -> Array:
	var paren := RegEx.new()
	paren.compile("\\([^)]*\\)?")   # removes (...) and an unclosed "(" with its text
	s = paren.sub(s, "", true)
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
	if i < parts.size() and parts[i].to_lower().trim_suffix(".") in UNITS:
		i += 1
	var ing := " ".join(parts.slice(i)).split(",")[0]
	ing = ing.split(" or ")[0].strip_edges().to_lower()
	return [ing, snappedf(qty, 0.01)]
