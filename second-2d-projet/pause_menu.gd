extends CanvasLayer

@onready var pause_menu: CanvasLayer = $"."

func _input(event):
	if event.is_action_pressed("escape"):
		var current_state = get_tree().paused
		get_tree().paused = !current_state  # Toggle the state
		pause_menu.visible = !current_state  # Show/hide menu

signal save_game(data)


func _on_save_button_pressed() -> void:
	print("sisggdsf")
	save_game.emit("mariogalaxyisashitfilm")
