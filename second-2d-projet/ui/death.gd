extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect
@onready var label: Label = $Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	color_rect.color.a= 0.0
	var label_color := label.get_theme_color("font_color")
	label.modulate.a = 0.0
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func die(target_alpha: float, duration: float = 1.0):

	var tween = create_tween()
	tween.tween_property(color_rect, "color:a", target_alpha, duration)
	tween.parallel().tween_property(label, "modulate:a", target_alpha, duration)
	return tween


func _on_quit_btn_pressed() -> void:
	get_tree().quit()

func _on_restart_btn_pressed() -> void:
	restart_game.emit("hello gex")
	die(0,1)

	
signal restart_game(data)
	
signal save_game(data)

func _on_save_btn_pressed() -> void:
	save_game.emit("mariogalaxyisashitfilm")
