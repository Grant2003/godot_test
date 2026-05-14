extends CharacterBody2D

const SPEED = 200.0
const RETREAT_SPEED = 300.0
const ATTACK_DISTANCE = 70.0
const RETREAT_TIME = 0.2
const ATTACK_COOLDOWN = 0.4

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

enum State {
	CHASE,
	ATTACK,
	RETREAT
}

var state: State = State.CHASE
var player: Node2D = null
var retreat_timer := 0.0
var attack_timer := 0.0
var retreat_direction := Vector2.ZERO

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player")
		return

	var direction: Vector2 = player.global_position - global_position
	var distance := direction.length()

	match state:
		State.CHASE:
			_chase(direction, distance)
		State.ATTACK:
			_attack(delta, direction)
		State.RETREAT:
			_retreat(delta)

	move_and_slide()
	_update_flip(direction)

func _chase(direction: Vector2, distance: float) -> void:
	if distance <= ATTACK_DISTANCE:
		velocity = Vector2.ZERO
		state = State.ATTACK
		attack_timer = ATTACK_COOLDOWN
		
		print("enemy attacks")
		return

	velocity = direction.normalized() * SPEED

func _attack(delta: float, direction: Vector2) -> void:
	velocity = Vector2.ZERO
	attack_timer -= delta

	if attack_timer <= 0.0:
		retreat_direction = -direction.normalized()
		retreat_timer = RETREAT_TIME
		state = State.RETREAT

func _retreat(delta: float) -> void:
	velocity = retreat_direction * RETREAT_SPEED
	retreat_timer -= delta

	if retreat_timer <= 0.0:
		state = State.CHASE

func _update_flip(direction: Vector2) -> void:
	if direction.x < 0:
		animated_sprite_2d.flip_h = true
	elif direction.x > 0:
		animated_sprite_2d.flip_h = false
