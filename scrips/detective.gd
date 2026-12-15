extends CharacterBody2D

const SPEED := 150.0
@export var min_x := 60.0
@export var max_x := 1217.0

@onready var sprite = $AnimatedSprite2D

var can_move := true

func _physics_process(_delta):
	if not can_move:
		velocity = Vector2.ZERO
		sprite.play("idle")
		return

	var dir := Input.get_axis("ui_left", "ui_right")
	velocity = Vector2(dir * SPEED, 0)
	move_and_slide()

	position.x = clamp(position.x, min_x, max_x)

	if dir != 0:
		sprite.flip_h = dir < 0
		sprite.play("walk")
	else:
		sprite.play("idle")
