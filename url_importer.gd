extends HBoxContainer
# Root of url_importer.tscn.
# Unique-name nodes needed: %UrlEdit (LineEdit), %ImportButton (Button), %Http (HTTPRequest)

signal recipe_imported(recipe: Dictionary, source: String)
signal status(message: String)

@onready var url_edit: LineEdit = %UrlEdit
@onready var import_button: Button = %ImportButton
@onready var http: HTTPRequest = %HTTPRequest

var _busy := false
var _source := ""


func _ready() -> void:
	http.timeout = 15
	http.request_completed.connect(_on_http)
	import_button.pressed.connect(_import)
	url_edit.text_submitted.connect(_import)


func _import(_text: String = "") -> void:
	var u := url_edit.text.strip_edges()
	if u == "" or _busy:
		return
	_source = u
	_busy = true
	import_button.disabled = true
	status.emit("Fetching…")
	var err := http.request(u, ["User-Agent: Mozilla/5.0 (compatible; KitchenApp)"])
	if err != OK:
		_finish("That doesn't look like a valid link.")


func _on_http(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code >= 400:
		_finish("Couldn't load that page (status %d)." % code)
		return
	var recipe := RecipeParser.parse(body.get_string_from_utf8())
	if recipe.is_empty():
		_finish("No recipe data found on that page.")
		return
	_finish("Imported. Review the fields, then tap Save recipe.")
	url_edit.clear()
	recipe_imported.emit(recipe, _source)


func _finish(message: String) -> void:
	_busy = false
	import_button.disabled = false
	status.emit(message)
