extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var hit_sound: AudioStreamPlayer2D = $HitSound
@onready var rocket_sound: AudioStreamPlayer2D = $RocketSound

const MAX_SPEED = 200.0
const ACCELERATION = 800.0
const FRICTION = 300.0
const SCREEN_PADDING = 40.0

var is_colliding_anim := false

func _ready() -> void:
	# Listen for when any animation finishes playing
	animated_sprite_2d.animation_finished.connect(_on_animation_finished)

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("left", "right", "up", "down")
	
	# Only control animations if a collision animation isn't currently playing
	if not is_colliding_anim:
		if direction != Vector2.ZERO:
			animated_sprite_2d.play("flight")
			if not rocket_sound.playing:
				rocket_sound.play()
		else:
			animated_sprite_2d.play("idle")
			rocket_sound.stop()
	
	# Handle movement
	if direction != Vector2.ZERO:
		velocity = velocity.move_toward(direction * MAX_SPEED, ACCELERATION * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
	
		# Face the direction you're moving
	if direction.x < 0:
		animated_sprite_2d.flip_h = true
	elif direction.x > 0:
		animated_sprite_2d.flip_h = false
		
	# Keep the player inside the screen
	var screen := get_viewport_rect()
	global_position.x = clamp(global_position.x, screen.position.x + SCREEN_PADDING, screen.end.x - SCREEN_PADDING)
	global_position.y = clamp(global_position.y, screen.position.y + SCREEN_PADDING, screen.end.y - SCREEN_PADDING)

	# Trigger collision animation
	if move_and_slide() and not is_colliding_anim:
		is_colliding_anim = true
		animated_sprite_2d.play("death") 
		hit_sound.play()
		rocket_sound.stop()
		
		await get_tree().create_timer(1.0).timeout
		
		get_tree().change_scene_to_file("res://scene/death_screen.tscn")

func _on_animation_finished() -> void:
	# Unlock animation control once the hit animation ends
	if animated_sprite_2d.animation == "death":
		is_colliding_anim = false
