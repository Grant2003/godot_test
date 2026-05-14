extends CanvasLayer

signal save_game(data)
signal load_game(data)
signal quit_game(data)
var menu_opened = false

func _ready() -> void:
	menu_opened = get_parent().menu_opened
	visible = false
	layer = 100
	_set_process_always_recursive(self)

func _set_process_always_recursive(node: Node) -> void:
	node.process_mode = Node.PROCESS_MODE_ALWAYS
	for child in node.get_children():
		_set_process_always_recursive(child)

func _input(event: InputEvent) -> void:
	menu_opened = get_parent().menu_opened
	if event.is_action_pressed("escape") && !menu_opened:
		get_tree().paused = !get_tree().paused
		visible = get_tree().paused

func _on_save_button_pressed() -> void:
	print("save pressed")
	save_game.emit("mariogalaxyisashitfilm")


func _on_quit_button_pressed() -> void:
	print("quit pressed")
	quit_game.emit("mariogalaxyisashitfilm")


func _on_load_button_pressed() -> void:
	print("load pressed")
	get_tree().paused = !get_tree().paused
	load_game.emit("mariogalaxyisashitfilm")
	visible = false
