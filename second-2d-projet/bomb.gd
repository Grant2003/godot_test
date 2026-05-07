extends CharacterBody2D


const SPEED = 200.0
const STOP_DISTANCE = 100
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var player = null


func _ready():
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player")
		return
		
	if player == null:
		return

	var direction: Vector2 = player.global_position - global_position
	var distance = direction.length()
	if(distance < STOP_DISTANCE):
		return
	velocity = direction.normalized() * SPEED
	move_and_slide()
	if direction.x < 0:
		animated_sprite_2d.flip_h = true
	elif direction.x > 0:
		animated_sprite_2d.flip_h = false
