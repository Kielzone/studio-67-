extends Control

signal finished

@onready var folder = $Folder
@onready var file_button = $FileButton
@onready var case_text = $CaseText
@onready var hint = $Hint

# How big the paper gets when opened
@export var zoom_scale := 6.0

# Where the text sits on the opened paper, as fractions: Rect2(x, y, width, height)
@export var text_rect := Rect2(0.10, 0.12, 0.80, 0.76)

# Four smudge bands on the opened paper, as fractions: Rect2(x, y, width, height)
@export var smudge_rects: Array[Rect2] = [
	Rect2(0.08, 0.10, 0.84, 0.20),
	Rect2(0.08, 0.31, 0.84, 0.20),
	Rect2(0.08, 0.52, 0.84, 0.20),
	Rect2(0.08, 0.73, 0.84, 0.20),
]

# How much mouse movement (in pixels) it takes to fully wipe one smudge
@export var wipe_needed := 500.0

var start_scale: Vector2
var start_pos: Vector2
var smudges: Array = []
var cleared := 0
var stage := 0   # 0 = folder + file, 1 = wiping, 2 = all clean

func _ready():
	start_scale = file_button.scale
	start_pos = file_button.position
	visible = false
	case_text.visible = false
	case_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	case_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	file_button.pressed.connect(_on_file_pressed)

func open():
	stage = 0
	cleared = 0
	_clear_smudges()
	case_text.visible = false
	file_button.scale = start_scale
	file_button.position = start_pos
	file_button.disabled = false
	folder.visible = true
	file_button.visible = true
	hint.text = "Click the file to read it"
	visible = true

func _clear_smudges():
	for s in smudges:
		if is_instance_valid(s.node):
			s.node.queue_free()
	smudges.clear()

func _on_file_pressed():
	if stage != 0:
		return
	stage = 1
	folder.visible = false
	hint.text = ""

	var tex_size: Vector2 = file_button.texture_normal.get_size()
	var final_size: Vector2 = tex_size * zoom_scale
	var final_pos: Vector2 = (get_viewport_rect().size - final_size) / 2.0

	var tw := create_tween().set_parallel(true)
	tw.tween_property(file_button, "scale", Vector2(zoom_scale, zoom_scale), 0.35)
	tw.tween_property(file_button, "position", final_pos, 0.35)
	await tw.finished

	# The label is never scaled, so the text stays sharp
	case_text.position = final_pos + final_size * text_rect.position
	case_text.size = final_size * text_rect.size
	case_text.visible = true

	_spawn_smudges(final_pos, final_size)
	hint.text = "The file is smudged. Hold the mouse and rub to clean it."

func _spawn_smudges(final_pos: Vector2, final_size: Vector2):
	for r in smudge_rects:
		var rect := ColorRect.new()
		rect.color = Color(0.08, 0.06, 0.05, 1.0)
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(rect)
		# Keep the smudge just above the text, with the hint on top
		move_child(rect, case_text.get_index() + 1)
		rect.position = final_pos + final_size * r.position
		rect.size = final_size * r.size
		smudges.append({"node": rect, "progress": 0.0, "done": false})

func _input(event):
	if stage != 1:
		return
	if event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		for s in smudges:
			if s.done:
				continue
			var node: ColorRect = s.node
			if node.get_global_rect().has_point(event.position):
				s.progress += event.relative.length()
				var left: float = 1.0 - s.progress / wipe_needed
				node.color.a = clamp(left, 0.0, 1.0)
				if s.progress >= wipe_needed:
					s.done = true
					node.queue_free()
					cleared += 1
					_check_done()

func _check_done():
	if cleared >= smudges.size():
		stage = 2
		hint.text = "All clear. Press E to close"
	else:
		hint.text = "Cleaned %d of %d" % [cleared, smudges.size()]

func _unhandled_input(event):
	if visible and stage == 2 and event.is_action_pressed("interact"):
		visible = false
		finished.emit()
