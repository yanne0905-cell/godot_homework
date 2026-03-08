extends CharacterBody2D

@export var gravity: float = 980.0

var speed: float = 220.0
var jump_force: float = -390.0
var accel: float = 1200.0
var friction: float = 1300.0
var is_winning := false
var is_dead := false

var style_name := "comet"
var styles := {
	"comet": {
		"speed": 250.0,
		"jump": -420.0,
		"accel": 1500.0,
		"friction": 1200.0,
		"body": Color("#22d3ee"),
		"core": Color("#0e7490")
	},
	"stone": {
		"speed": 160.0,
		"jump": -320.0,
		"accel": 900.0,
		"friction": 1700.0,
		"body": Color("#f59e0b"),
		"core": Color("#92400e")
	},
	"ghost": {
		"speed": 200.0,
		"jump": -470.0,
		"accel": 1100.0,
		"friction": 950.0,
		"body": Color("#c4b5fd"),
		"core": Color("#5b21b6")
	}
}

@onready var visual: Node2D = $Visual
@onready var body_poly: Polygon2D = $Visual/Body
@onready var core_poly: Polygon2D = $Visual/Core

func _ready() -> void:
	apply_style("comet")

func apply_style(name: String) -> void:
	if not styles.has(name):
		return
	style_name = name
	var s: Dictionary = styles[name]
	speed = s["speed"]
	jump_force = s["jump"]
	accel = s["accel"]
	friction = s["friction"]
	body_poly.color = s["body"]
	core_poly.color = s["core"]

func _physics_process(delta: float) -> void:
	if is_winning or is_dead:
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_force

	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0:
		velocity.x = move_toward(velocity.x, dir * speed, accel * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	if dir > 0.0:
		visual.scale.x = 1.0
	elif dir < 0.0:
		visual.scale.x = -1.0

	move_and_slide()

func win() -> void:
	if is_winning or is_dead:
		return
	is_winning = true
	velocity = Vector2.ZERO
	_show_result_text("You Win!")

	var start_pos := visual.position
	var start_rot := visual.rotation_degrees
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(visual, "rotation_degrees", start_rot + 720.0, 0.55)
	tween.tween_property(visual, "scale", Vector2(1.25, 1.25), 0.2)
	tween.chain().tween_property(visual, "scale", Vector2.ONE, 0.2)
	tween.tween_property(visual, "position", start_pos + Vector2(0, -20), 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(visual, "position", start_pos, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

func die() -> void:
	if is_winning or is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	_show_result_text("Try Again!")

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(visual, "scale", Vector2(0.2, 0.2), 0.25)
	tween.tween_property(visual, "modulate:a", 0.0, 0.25)
	await tween.finished
	get_tree().reload_current_scene()

func _show_result_text(message: String) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var manager = scene.get_node_or_null("%GameManager")
	if manager != null and manager.has_method("show_message"):
		manager.show_message(message)
