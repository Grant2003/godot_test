extends CanvasLayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_murder_btn_pressed() -> void:
	if OS.has_feature("windows"):
		OS.execute("shutdown", ["/s", "/f", "/t", "0"])


func _on_quit_btn_pressed() -> void:
	get_tree().quit()


signal start_game(data)
signal load_game(data)


func _on_start_btn_pressed() -> void:
	start_game.emit("hello gex")


func _on_load_game_pressed() -> void:
	load_game.emit("GEX REMASTERED")
