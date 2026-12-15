extends CanvasLayer

signal chosen(index: int)

@onready var panel = $Panel
@onready var buttons = $Panel/Buttons

func _ready():
	panel.visible = false

# Usage: var pick = await choice_box.ask(["Let them in", "Ignore it"])
func ask(options: Array) -> int:
	for child in buttons.get_children():
		child.queue_free()

	for i in options.size():
		var b := Button.new()
		b.text = options[i]
		b.custom_minimum_size = Vector2(0, 60)
		b.add_theme_font_size_override("font_size", 28)
		b.pressed.connect(_on_pressed.bind(i))
		buttons.add_child(b)

	panel.visible = true
	var result: int = await chosen
	panel.visible = false
	return result

func _on_pressed(i: int):
	chosen.emit(i)
