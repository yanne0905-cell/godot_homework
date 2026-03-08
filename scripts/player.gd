extends CharacterBody2D


const SPEED = 130.0
const JUMP_VELOCITY = -300.0

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
@export var void_y := 140.0

@onready var animated_sprite = $AnimatedSprite2D

var spawn_position := Vector2.ZERO
var is_winning := false
var is_dead := false

func _ready():
	spawn_position = global_position

func _physics_process(delta):
	if is_winning or is_dead:
		return


	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction: -1, 0, 1
	var direction = Input.get_axis("move_left", "move_right")
	
	# Flip the Sprite
	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true
	
	# Play animations
	if is_on_floor():
		if direction == 0:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("run")
	else:
		animated_sprite.play("jump")
	
	# Apply movement
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	move_and_slide()

func die():
	if is_dead or is_winning:
		return

	is_dead = true
	velocity = Vector2.ZERO
	animated_sprite.play("idle")
	animated_sprite.scale = Vector2(0.9, 0.9)
	await get_tree().create_timer(0.2).timeout
	_respawn_to_spawn()

func win():
	if is_winning or is_dead:
		return

	is_winning = true
	velocity = Vector2.ZERO
	animated_sprite.play("idle")

	var tween := create_tween()
	tween.tween_property(animated_sprite, "scale", Vector2(1.2, 1.2), 0.12)
	tween.tween_property(animated_sprite, "scale", Vector2.ONE, 0.12)
	tween.tween_property(animated_sprite, "rotation", deg_to_rad(15.0), 0.08)
	tween.tween_property(animated_sprite, "rotation", deg_to_rad(-15.0), 0.08)
	tween.tween_property(animated_sprite, "rotation", 0.0, 0.08)
	await tween.finished
	await get_tree().create_timer(0.2).timeout
	_respawn_to_spawn()

func _respawn_to_spawn() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	animated_sprite.scale = Vector2.ONE
	animated_sprite.rotation = 0.0
	animated_sprite.play("idle")
	is_dead = false
	is_winning = false
