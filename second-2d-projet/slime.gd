extends CharacterBody2D

enum Direction { UP, DOWN, LEFT, RIGHT, NONE }

var last_choice: Direction = Direction.NONE
var choice_time: float = 1
var choice_timer: float = 0.0
var speed: float = 75.0
var health: int = 5
@onready var health_bar: ProgressBar = $HealthBar


func _physics_process(delta: float) -> void:
	if( health <= 0):
		queue_free()
	var direction: Direction

	if not is_on_floor():
		velocity += get_gravity() * delta

	if choice_timer <= 0.0:
		var choice = randi_range(0, 2)

		if choice == 0:
			direction = Direction.NONE
		elif choice == 1:
			direction = Direction.RIGHT
		else:
			direction = Direction.LEFT

		last_choice = direction
		choice_timer = choice_time
	else:
		direction = last_choice
		choice_timer -= delta

	_move(direction)
	move_and_slide()
	_stop_wall_jitter()


func _stop_wall_jitter() -> void:
	if not is_on_wall():
		return

	var wall_normal := get_wall_normal()

	if Input.is_action_pressed("right") and wall_normal.x < 0:
		velocity.x = 0
	elif Input.is_action_pressed("left") and wall_normal.x > 0:
		velocity.x = 0

func _move(dir: Direction) -> void:
	health_bar.value = health
	if dir == Direction.LEFT:
		$AnimatedSprite2D.play("walk")
		$AnimatedSprite2D.flip_h = false
		velocity.x = -speed
	elif dir == Direction.RIGHT:
		$AnimatedSprite2D.play("walk")
		$AnimatedSprite2D.flip_h = true
		velocity.x = speed
	else:
		$AnimatedSprite2D.play("idle")
		velocity.x = 0

func take_damage():
	health -= 1
	health_bar.value = health

	
func _on_area_2d_area_entered(area: Area2D):
	if(area.is_in_group("hurtbox")):
		print("slime was hit")
		var tween = create_tween()
		tween.tween_property($AnimatedSprite2D,"material:shader_parameter/amount",1.0,0.0)
		tween.tween_property($AnimatedSprite2D,"material:shader_parameter/amount",0,0.2)
		
		take_damage()
