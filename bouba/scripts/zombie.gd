extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 100.0

var direction = -1
var health = 5
var dead = false
var taking_damage = false
var is_active = false

func add_gravity(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta

func move_enemy():
	velocity.x = SPEED * direction

func reverse_direction():
	if is_on_wall():
		direction = -direction
		
func _physics_process(delta: float) -> void:
	if !dead:
		animated_sprite_2d.play("walk")
		if direction == 1:
			animated_sprite_2d.flip_h = true
		elif direction == -1:
			animated_sprite_2d.flip_h = false
		add_gravity(delta)
		move_enemy()
	elif dead:
		velocity.x = 0
		animated_sprite_2d.play("damage")
		await get_tree().create_timer(1.0).timeout
		self.queue_free()
	move_and_slide()
	reverse_direction()
	

func take_damage(damage):
	health -= damage
	taking_damage = true
	if health <= 0:
		health = 0
		dead = true
		$hitBox/CollisionShape2D.set_deferred("disabled", true)

func _on_hit_box_area_entered(area: Area2D) -> void:
	if area == Global.playerHurtbox:
		var damage = Global.playerDamageAmount
		take_damage(damage)
