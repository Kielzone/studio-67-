extends Area2D

signal interacted

@export var prompt_text := "Press E to check the case file"

@onready var prompt = $Prompt

var player_near := false
var used := false

func _ready():
	prompt.text = prompt_text
	prompt.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player") and not used:
		player_near = true
		prompt.visible = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_near = false
		prompt.visible = false

func _unhandled_input(event):
	if player_near and not used and event.is_action_pressed("interact"):
		used = true
		prompt.visible = false
		interacted.emit()
