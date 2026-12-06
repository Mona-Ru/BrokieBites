extends HBoxContainer
# Root of url_importer.tscn.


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

# button function for importing a URL
func _import(_text: String = "") -> void:
	# Url initialize, remove white space before and after text
	var u := url_edit.text.strip_edges()
	if u == "" or _busy:
		return
	_source = u
	_busy = true
	import_button.disabled = true
	status.emit("Fetching…") # sends out a status to user, that URL is being fetched
	var err := http.request(u, ["User-Agent: Mozilla/5.0 (compatible; KitchenApp)"])	# tells the HTTPRequest node to download the page at the URL u
	if err != OK:	# if statement if fetch does not work
		_finish("That doesn't look like a valid link.") 


func _on_http(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	# Result success says if the website even connected at all, whilst code refers to error messages such as 404 not found
	if result != HTTPRequest.RESULT_SUCCESS or code >= 400:
		_finish("Couldn't load that page (status %d)." % code)	# Sends error code
		return
	var recipe := RecipeParser.parse(body.get_string_from_utf8())	# Convert the downloaded page to text, then pull the recipe (name, ingredients, steps) out of it
	# Sends a message wether if recipe data is not found
	if recipe.is_empty():
		_finish("No recipe data found on that page.")
		return
	_finish("Imported. Review the fields, then tap to Save recipe.")
	# clears url text box after failing or acheiving to get recipe and shows source
	url_edit.clear()
	recipe_imported.emit(recipe, _source)


func _finish(message: String) -> void:
	_busy = false
	import_button.disabled = false
	status.emit(message)
