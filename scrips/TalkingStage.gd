extends Control

signal dialogue_finished

@export var typing_speed: float = 0.03 # Seconds per character

@onready var background: TextureRect = $Background
@onready var character_sprite: TextureRect = $CharacterSprite
@onready var dialogue_box: PanelContainer = $DialogueBox
@onready var speaker_label: Label = $DialogueBox/MarginContainer/VBoxContainer/SpeakerLabel
@onready var dialogue_text: RichTextLabel = $DialogueBox/MarginContainer/VBoxContainer/DialogueText
@onready var choice_container: VBoxContainer = $ChoiceContainer

# Dialogue script organized by scene/branch ID
var story: Dictionary = {
}

var current_branch: String = "start"
var current_index: int = 0
var is_typing: bool = false
var awaiting_choice: bool = false
var type_tween: Tween


func _ready() -> void:
	choice_container.hide()
	start_branch("start")


func start_branch(branch_id: String) -> void:
	if not story.has(branch_id):
		push_error("Branch not found: " + branch_id)
		return
	current_branch = branch_id
	current_index = 0
	show_line()


func show_line() -> void:
	clear_choices()
	var lines: Array = story[current_branch]
	if current_index >= lines.size():
		end_dialogue()
		return

	var line: Dictionary = lines[current_index]

	# Update background if specified
	if line.has("bg"):
		_set_texture(background, line["bg"])

	# Update character sprite if specified
	if line.has("sprite"):
		_set_texture(character_sprite, line["sprite"])

	# Update speaker and text
	speaker_label.text = line.get("speaker", "")
	dialogue_text.text = line.get("text", "")
	dialogue_text.visible_characters = 0

	# Typewriter animation
	if type_tween and type_tween.is_valid():
		type_tween.kill()

	var total_chars := dialogue_text.get_total_character_count()
	if total_chars > 0:
		is_typing = true
		type_tween = create_tween()
		type_tween.tween_property(
			dialogue_text,
			"visible_characters",
			total_chars,
			total_chars * typing_speed
		)
		type_tween.finished.connect(_on_typing_finished.bind(line))
	else:
		_on_typing_finished(line)


func _on_typing_finished(line: Dictionary) -> void:
	is_typing = false
	dialogue_text.visible_characters = -1 # Show all characters

	if line.has("choices"):
		show_choices(line["choices"])

	get_viewport().set_input_as_handled()

	if is_typing:
		# Skip typewriter effect and display full line immediately
		if type_tween and type_tween.is_valid():
			type_tween.kill()
		var current_line: Dictionary = story[current_branch][current_index]
		_on_typing_finished(current_line)
	else:
		var current_line: Dictionary = story[current_branch][current_index]
		if current_line.get("end", false):
			end_dialogue()
		elif current_line.has("next"):
			start_branch(current_line["next"])
		else:
			current_index += 1
			show_line()


func show_choices(choices: Array) -> void:
	awaiting_choice = true
	choice_container.show()

	for choice in choices:
		var btn := Button.new()
		btn.text = choice["text"]
		btn.pressed.connect(_on_choice_selected.bind(choice["next"]))
		choice_container.add_child(btn)


func _on_choice_selected(next_branch: String) -> void:
	awaiting_choice = false
	choice_container.hide()
	start_branch(next_branch)


func clear_choices() -> void:
	for child in choice_container.get_children():
		child.queue_free()


func end_dialogue() -> void:
	dialogue_box.hide()
	choice_container.hide()
	dialogue_finished.emit()


func _set_texture(target: TextureRect, path: String) -> void:
	if path == "":
		target.texture = null
	elif ResourceLoader.exists(path):
		target.texture = load(path)
	else:
		push_warning("Missing texture: " + path)
