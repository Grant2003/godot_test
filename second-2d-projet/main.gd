extends Node

@onready var fade: CanvasLayer = $fade
@onready var death: CanvasLayer = $death
@onready var main_menu: CanvasLayer = $"Main menu"

var player 

var is_dying := false
var current_level: Node = null
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


func _process(delta: float) -> void:
	if Global.health == 0 and not is_dying:
		die()

func die() -> void:
	is_dying = true	
	player.invulnerable(true)
	player.can_move = false
	if OS.has_feature("windows"):
		OS.alert("You died bozo", "death :( ")
	await death.die(1, 1).finished
	Global.health = 10
	is_dying = false

	

	
func _load_level()-> void:
	current_level = get_node("Level")
	if(current_level):
		current_level.queue_free()
	var level_path = "res://levels/level%s.tscn" % Global.level
	current_level = load(level_path).instantiate()
	add_child(current_level)
	await fade.fade(0.1, 1.5).finished
	var door = current_level.get_node_or_null("door")
	if door:
		door.body_entered.connect(_on_door_body_entered)
	player = current_level.get_node_or_null("player")

	
	
func _on_door_body_entered(body : Node2D)-> void:
	if body.name == "player":
		body.invulnerable(true)
		body.can_move = false
		await fade.fade(1.0, 1.5).finished
		Global.level+=1
		_load_level()
		body.can_move = true
		

	


func _on_main_menu_start_game(data: Variant) -> void:
	main_menu.hide()
	_load_level()
	
func save():
	var save_dict = {
		"filename" : get_scene_file_path(),
		"parent" : get_parent().get_path(),
		"current_level" : Global.level,
		"current_health": Global.health
	}
	return save_dict
# Note: This can be called from anywhere inside the tree. This function is
# path independent.
# Go through everything in the persist category and ask them to return a
# dict of relevant variables.
func save_game():
	var save_file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	var save_nodes = get_tree().get_nodes_in_group("Persist")
	
	var data = save()

		# JSON provides a static method to serialized JSON string.
	var json_string = JSON.stringify(save())

		# Store the save dictionary as a new line in the save file.
	save_file.store_line(json_string)
func load_game():
	if not FileAccess.file_exists("user://savegame.save"):
		return # Error! We don't have a save to load.
	var save_file = FileAccess.open("user://savegame.save", FileAccess.READ)
	while save_file.get_position() < save_file.get_length():
		var json_string = save_file.get_line()

		# Creates the helper class to interact with JSON.
		var json = JSON.new()

		# Check if there is any error while parsing the JSON string, skip in case of failure.
		var parse_result = json.parse(json_string)
		if not parse_result == OK:
			print("JSON Parse Error: ", json.get_error_message(), " in ", json_string, " at line ", json.get_error_line())
			continue

		# Get the data from the JSON object.
		var node_data = json.data
		Global.level = int(node_data["current_level"])
		Global.health = node_data["current_health"]
		print(Global.health)
		print(Global.level)

func _on_death_restart_game(data: Variant) -> void:
	print(data)
	_load_level()




func _on_main_menu_load_game(data: Variant) -> void:
	load_game()


func _on_pause_menu_save_game(data: Variant) -> void:
	print("sigma balls")
	save_game()
