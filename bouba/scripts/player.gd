extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitboxp = $hitBoxP
@onready var hurtboxp = $hurtBox
@onready var collision = $CollisionShape2D

signal healthChanged
const SPEED = 300.0
const JUMP_VELOCITY = -600.0
var alive = true
@onready var currentHealth: int = maxHealth
@export var maxHealth = 3
@export var knockbackPower: int = 500
var attackType: String
var currentAttack: bool

func _ready() -> void:
	currentAttack = false
	
func _physics_process(delta: float) -> void:
	Global.playerHurtbox = hitboxp
	# animation
	if is_on_floor() and !currentAttack:
		if velocity.x > 1 or velocity.x < -1:
			animated_sprite_2d.play("sprint")
		else:
			animated_sprite_2d.play("idle")
	# Add the gravity.
	if not is_on_floor():
		currentAttack = false
		velocity += get_gravity() * delta
		animated_sprite_2d.play("jump")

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
	
	if !currentAttack:
		if Input.is_action_just_pressed("Attack"):
			currentAttack = true
			if is_on_floor():
				attackType = "attack"
			set_damage(attackType)
			handle_attack_animation(attackType)
	
	if currentAttack:
		return

	move_and_slide()
	
	if direction == 1.0:
		animated_sprite_2d.flip_h = false
		hitboxp.scale.x = 1
		hurtboxp.scale.x = 1
		collision.scale.x = 1
	elif direction == -1.0:
		animated_sprite_2d.flip_h = true
		hitboxp.scale.x = -1
		hurtboxp.scale.x = -1
		collision.scale.x = -1

func handle_attack_animation(attackType):
	if currentAttack:
		animated_sprite_2d.play("attack")
		toggle_damage_collisions(attackType)
		

func toggle_damage_collisions(attackType):
	var hitboxpcollision = hitboxp.get_node("CollisionShape2D")
	var wait_time: float
	if attackType == "attack":
		wait_time = 0.1875
	hitboxpcollision.disabled = false
	await get_tree().create_timer(wait_time).timeout
	hitboxpcollision.disabled = true

func _on_hurt_box_area_entered(area: Area2D) -> void:
	if area.name == "hitBox":
		currentHealth -= 1
		if currentHealth < 0:
			currentHealth = maxHealth
		healthChanged.emit(currentHealth)
		currentAttack = false

	currentAttack = false
func set_damage(attackType):
	var DamagetoDeal: int
	if attackType == "attack":
		DamagetoDeal = 5
	Global.playerDamageAmount = DamagetoDeal

func _on_animated_sprite_2d_animation_finished() -> void:
	currentAttack = false
