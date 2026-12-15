extends Control

# It can replace "res://scene/talking.tscn" with something else for example hame someting
@export var game_scene_path: String = "res://Scene/chapter_1_office.tscn"

var _main_menu: VBoxContainer
var _options_menu: VBoxContainer
var _credits_menu: VBoxContainer

var _start_button: TextureButton
var _options_button: TextureButton
var _quit_button: TextureButton

func _ready() -> void:
	# Cache the main VBox that holds the title + buttons
	_main_menu = $CenterContainer/VBoxContainer/VBoxContainer
	
	# Cache the three buttons
	_start_button   = _main_menu.get_node("Start")
	_options_button = _main_menu.get_node("Options")
	_quit_button    = _main_menu.get_node("Quit")
	
	# Connect signals
	_start_button.pressed.connect(_on_start_pressed)
	_options_button.pressed.connect(_on_options_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)


func _on_start_pressed() -> void:
	if ResourceLoader.exists(game_scene_path):
		get_tree().change_scene_to_file(game_scene_path)
	else:
		push_error("Game scene not found: " + game_scene_path)


func _on_options_pressed() -> void:

	print("Options menu opened")

func _on_quit_pressed() -> void:
	get_tree().quit()

# Optional helper if you later add Options / Credits menus
func show_main_menu() -> void:
	if _options_menu:
		_options_menu.hide()
	if _credits_menu:
		_credits_menu.hide()
	_main_menu.show()
	_start_button.grab_focus()
