extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

signal healthChanged
const SPEED = 300.0
const JUMP_VELOCITY = -600.0
var alive = true
@onready var currentHealth: int = maxHealth
@export var maxHealth = 3

func _physics_process(delta: float) -> void:
	
	if !alive:
		return
	# animation
	if velocity.x > 1 or velocity.x < -1:
		animated_sprite_2d.animation = "sprint"
	else:
		animated_sprite_2d.animation = "idle"
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		animated_sprite_2d.animation = "jump"

	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("Go left", "Go right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	
	if direction == 1.0:
		animated_sprite_2d.flip_h = false
	elif direction == -1.0:
		animated_sprite_2d.flip_h = true

func attack():
	if Input.is_action_just_pressed("Attack"):
		animated_sprite_2d.animation = "roll"
		
func die() -> void:
	animated_sprite_2d.animation = "getting hurt"
	alive = false


func _on_hurt_box_area_entered(area: Area2D) -> void:
	if area.name == "hitBox":
		currentHealth -= 1
		if currentHealth < 0:
			currentHealth = maxHealth
		healthChanged.emit(currentHealth)
