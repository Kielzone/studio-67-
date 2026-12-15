extends Node2D

@onready var detective = $Detective
@onready var viewer = $UI/CaseViewer
@onready var fade = $FadeLayer/Fade
@onready var dialogue = $DialogueBox

const INTRO := [
	{"who": "", "text": "It was an ordinary Monday morning."},
	{"who": "", "text": "A freshly brewed cup of coffee sat on her desk, beside a towering pile of paperwork waiting to be reviewed. This was her life."},
	{"who": "", "text": "As a rookie, one might think she was already taking too much. But in a field like hers, what she was doing was barely enough."},
	{"who": "", "text": "She had to work three times, ten times, perhaps even a hundred times harder just to prove that she deserved to be there."},
	{"who": "", "text": "After all, being a woman in a profession dominated by men was never going to be easy."},
]

const AFTER_FILE := [
	{"who": "Detective", "text": "The Tanim Bala case... another complicated investigation."},
]

func _ready():
	$CaseFile.interacted.connect(_on_case_opened)
	viewer.finished.connect(_on_viewer_finished)
	_intro()

func _intro():
	detective.can_move = false
	fade.visible = true
	fade.color = Color(0, 0, 0, 1)
	await get_tree().create_timer(0.6).timeout
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 0.0, 2.0)
	await tw.finished
	await dialogue.play(INTRO)
	detective.can_move = true

func _on_case_opened():
	detective.can_move = false
	viewer.open()

@onready var choice_box = $ChoiceBox

const IGNORE_KNOCK := [
	{"who": "Chief", "text": "Detective! Are you there?"},
	{"who": "Detective", "text": "Sorry, Chief, I didn't realize it was you. Come in."},
]

const CHIEF_SCENE := [
	{"who": "Chief", "text": "I have a new case for you."},
	{"who": "Detective", "text": "But this is already my fifth case, Chief. I haven't even finished the first three you assigned to me."},
	{"who": "Chief", "text": "Ang mga babaeng baguhan katulad mo, sumusunod lang dapat sa utos."},
	{"who": "", "text": "A rookie. That's all they ever saw her as."},
	{"who": "", "text": "She clenched her jaw. She knew arguing would get her nowhere."},
]

func _on_viewer_finished():
	await dialogue.play(AFTER_FILE)
	await _knock_sequence()

func _knock_sequence():
	# Knock knock. Add an AudioStreamPlayer later for the sound.
	await get_tree().create_timer(0.8).timeout
	detective.get_node("Question").visible = true

	var pick: int = await dialogue.ask(["Let them in", "Ignore it"])
	detective.get_node("Question").visible = false

	if pick == 1:
		await dialogue.play(IGNORE_KNOCK)

	await dialogue.play(CHIEF_SCENE)
	print("Next: new case file, then fade out")
