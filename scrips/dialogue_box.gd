extends CanvasLayer

signal finished
signal chosen(index: int)

@onready var narration_panel = $NarrationPanel
@onready var character_panel = $CharacterPanel
@onready var choice_panel = $ChoicePanel
@onready var choice_buttons = $ChoicePanel/Buttons
@onready var narration_text = $NarrationPanel/Text
@onready var char_text = $CharacterPanel/Text
@onready var name_label = $CharacterPanel/NameTag/Name
@onready var portrait = $CharacterPanel/Portrait
@onready var arrow = $CharacterPanel/Arrow

@export var chars_per_second := 40.0

var choice_font: Font = preload("res://Assets/pansyhand.ttf")

# Keep your own portrait lines here
var portraits := {
	"Detective": preload("res://Assets/detective_portrait.png"),
	"Chief": preload("res://Assets/chief_portrait.png"),
}

var lines: Array = []
var index := 0
var typing := false
var active := false
var tween: Tween
var current_text: Label

func _ready():
	narration_panel.visible = false
	character_panel.visible = false
	choice_panel.visible = false
	visible = false

# Usage: await dialogue.play(LINES)
func play(new_lines: Array):
	lines = new_lines
	index = 0
	active = true
	visible = true
	choice_panel.visible = false
	_show_line()
	await finished

# Usage: var pick: int = await dialogue.ask(["Let them in", "Ignore it"])
func ask(options: Array) -> int:
	narration_panel.visible = false
	character_panel.visible = false
	for child in choice_buttons.get_children():
		child.queue_free()

	for i in options.size():
		var b := Button.new()
		b.text = options[i]
		b.custom_minimum_size = Vector2(0, 50)
		b.add_theme_font_size_override("font_size", 24)
		b.add_theme_font_override("font", choice_font)
		b.add_theme_color_override("font_color", Color.WHITE)
		b.add_theme_color_override("font_hover_color", Color("ffd166"))
		b.flat = true
		b.pressed.connect(_on_choice_pressed.bind(i))
		choice_buttons.add_child(b)
		if i == 0:
			b.grab_focus.call_deferred()

	visible = true
	choice_panel.visible = true
	var result: int = await chosen
	choice_panel.visible = false
	visible = false
	return result

func _on_choice_pressed(i: int):
	chosen.emit(i)

func _show_line():
	var line: Dictionary = lines[index]
	var who: String = line.get("who", "")
	var is_narration := who == ""

	narration_panel.visible = is_narration
	character_panel.visible = not is_narration

	if is_narration:
		current_text = narration_text
	else:
		current_text = char_text
		name_label.text = who
		portrait.texture = portraits.get(who, null)
		portrait.visible = portrait.texture != null

	arrow.visible = false
	current_text.text = line["text"]
	current_text.visible_ratio = 0.0
	typing = true

	if tween:
		tween.kill()
	var duration: float = current_text.text.length() / chars_per_second
	tween = create_tween()
	tween.tween_property(current_text, "visible_ratio", 1.0, duration)
	tween.finished.connect(_on_typed)

func _on_typed():
	typing = false
	if character_panel.visible:
		arrow.visible = true

func _input(event):
	if not active:
		return
	var pressed: bool = event.is_action_pressed("ui_accept") \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if not pressed:
		return
	get_viewport().set_input_as_handled()

	if typing:
		tween.kill()
		current_text.visible_ratio = 1.0
		_on_typed()
	else:
		index += 1
		if index >= lines.size():
			active = false
			visible = false
			finished.emit()
		else:
			_show_line()
