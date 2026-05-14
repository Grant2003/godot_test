extends CharacterBody2D 

signal hit
#friction
@export var acceleration : float = 1500.0
@export var friction : float = 1750.0
@export var speed = 200 
var can_move = true

var chooseAtk = 0
@onready var health_bar: ProgressBar = $HealthBar

@onready var sfx_jump: AudioStreamPlayer = $sfx_jump
@onready var sfx_dash: AudioStreamPlayer = $sfx_dash
@onready var sword_sfx_1: AudioStreamPlayer = $sword_sfx1
@onready var sword_sfx_2: AudioStreamPlayer = $sword_sfx2
@onready var sfx_hit: AudioStreamPlayer = $sfx_hit
@onready var camera_2d: Camera2D = $Camera2D

@export var attack_lunge_force : float = 250.0
@export var dash_force : float = 600.0

@export var jump_height : float = 150.0
@export var jump_time_to_peak : float = 0.3
@export var jump_time_to_descent : float = 0.3
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

@export var jump_cut_multiplier : float = 0.5

#coyote time
@export var coyote_time : float = 0.1
var coyote_timer : float = 0.0
#jump buffering
@export var jump_buffer_time : float = 0.1
var jump_buffer_timer : float = 0.0
@onready var jump_velocity : float = ((2.0 * jump_height) / jump_time_to_peak) * -1
@onready var jump_gravity : float = ((-2.0 * jump_height) / (jump_time_to_peak * jump_time_to_peak)) * -1
@onready var fall_gravity : float = ((-2.0 * jump_height) / (jump_time_to_descent * jump_time_to_descent)) * -1
var jump_timer : float
var expected_jump_time : float
var is_ascending : bool
var is_descending : bool
var is_jumping : bool
var is_double_jump_spent: bool
var is_attacking: bool 
var screen_size # Size of the game window.
var attack_buffered = false
var is_dashing: bool
var hit_timer = 0.0
var hit_time = 0.2
var is_invulnerable = false
var is_bouncing := false

func _ready():
	set_health_bar()
	screen_size = get_viewport_rect().size
	
 
func _get_gravity()-> float:
	return jump_gravity if velocity.y < 0.0 else fall_gravity
	
func _jump():
	sfx_jump.play()
	velocity.y = jump_velocity
	
func pause():
	var current_state = get_tree().paused
	get_tree().paused = !current_state  # Toggle the state
	$PauseMenuUI.visible = !current_state  # Show/hide menu
	
func invulnerable(is_vulnerable: bool):
	is_invulnerable = is_vulnerable
	print("invulnerable")
func _process(delta):
	if(hit_timer > 0):
		hit_timer -= delta
	

	
	if(is_attacking):  
		$AnimatedSprite2D.play("attack")
		$AnimationPlayer.play("attack",-1, 1)
		return
	if(is_dashing):
		$AnimatedSprite2D.play("dash",2)
		return
	if Input.is_action_just_pressed("attack"):
		$AnimatedSprite2D.play("attack")
		_attack()
	if Input.is_action_pressed("shift"):
		if Input.is_action_pressed("right"):
				$AnimatedSprite2D.animation = "run"
				$AnimatedSprite2D.scale.x = 2
		if Input.is_action_pressed("left"):
				$AnimatedSprite2D.animation = "run"
				$AnimatedSprite2D.scale.x = -2
	elif Input.is_action_pressed("right"):
		$AnimatedSprite2D.animation = "walk"
		$AnimatedSprite2D.scale.x = 2
	elif Input.is_action_pressed("left"):
		$AnimatedSprite2D.animation = "walk"
		$AnimatedSprite2D.scale.x = -2
	#jump anim
	if(is_ascending and is_jumping):
		$AnimatedSprite2D.animation = "jump_start"
	if(is_descending and is_jumping):
		$AnimatedSprite2D.animation = "jump_fall"
		
	if velocity.length() > 0:
		$AnimatedSprite2D.play("",3.0)
	else:
		if $AnimatedSprite2D.animation != "idle":
			$AnimatedSprite2D.play("idle")
	

	
func _attack():
	chooseAtk = randi_range(0,1)
	print(chooseAtk)
	if(chooseAtk == 0):
		$sword_sfx1.play()
	else:
		$sword_sfx2.play()
	is_attacking = true
	
func _dash():
	sfx_dash.play()
	is_dashing = true
	
func _is_jumping():
	if(!is_on_floor()):
		is_jumping = true
		if velocity.y < 0:
			is_ascending = true
			is_descending = false
		elif velocity.y > 0:
			is_descending = true 
			is_ascending = false
	else:
		is_double_jump_spent = false;
		is_jumping = false

func _physics_process(delta):	
	if is_on_floor():
		coyote_timer = coyote_time
		is_bouncing = false
	else:
		coyote_timer -= delta
		
	_is_jumping()
	
	var speed_modificator = 1
	if Input.is_action_pressed("shift"):
		speed_modificator = 2
	var input_dir = _get_input_velocity()
	var target_speed: float = input_dir * speed * speed_modificator
	
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer -= delta

	if jump_buffer_timer > 0 and coyote_timer > 0:
		_jump()
		jump_buffer_timer = 0

	
	if input_dir != 0:
		velocity.x = move_toward(velocity.x, target_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, friction * delta)
		
	velocity.y += _get_gravity() * delta
	
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= jump_cut_multiplier
	if !is_bouncing:
		if Input.is_action_just_pressed("jump") and coyote_timer > 0:
			_jump()
		elif Input.is_action_just_pressed("jump") and !is_double_jump_spent:
			_jump()
			is_double_jump_spent = true
	if Input.is_action_just_pressed("attack") and not is_attacking:
		_attack()
		velocity.x += attack_lunge_force * (-1 if $AnimatedSprite2D.scale.x < 0 else 1)
	
	if Input.is_action_just_pressed("dash") and not is_dashing:
		_dash()
		velocity.x += dash_force * (-1 if $AnimatedSprite2D.scale.x < 0 else 1)
		
	if is_attacking and not is_on_floor() and velocity.y > 0:
		velocity.y *= 0.5

	if is_dashing and not is_on_floor() and velocity.y > 0:
		velocity.y *= 0.5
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
		
func _get_input_velocity() -> float:
	var horizontal := 0.0

	if(can_move):
		if Input.is_action_pressed("left"):
			horizontal -= 1.0
		if Input.is_action_pressed("right"):
			horizontal += 1.0
	return horizontal

	
func start(pos):
	position = pos
	show()
	$CollisionShape2D.disabled = false


func _on_animated_sprite_2d_animation_finished() -> void:
	is_dashing = false


func _on_area_2d_area_entered(area: Area2D) -> void:
	if(area.is_in_group("damaging")):
		print("damaged")
		sfx_hit.play()
		if(hit_timer <= 0):
			Global.health -= 1
			set_health_bar()
			print(Global.health)
			hit_timer = hit_time
			var tween = create_tween()
			tween.tween_property($AnimatedSprite2D,"material:shader_parameter/amount",1.0,0.0)
			tween.tween_property($AnimatedSprite2D,"material:shader_parameter/amount",0,0.2)
			_recoil()
			camera_2d.add_trauma(0.5)
	if(area.is_in_group("bouncing")):
		bounce()	
	if(area.is_in_group("pit")):
		Global.health = 0


func bounce() -> void:
	velocity.y = jump_velocity * 1.2
	is_bouncing = true
	
func set_health_bar():
	health_bar.value = Global.health
	
func _recoil()->void:
	if(is_ascending):
		velocity.y = 200
	elif(is_jumping):
		velocity.y = -700
	elif(velocity.x > 0):
		velocity.x = -300
	else:
		velocity.x = 300
	
	move_and_slide()
	return
	
func _on_sword_area_2d_area_entered(area) -> void:
	return

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	is_attacking = false

func _on_door_body_entered(body: Node2D) -> void:
	pass # Replace with function body.
