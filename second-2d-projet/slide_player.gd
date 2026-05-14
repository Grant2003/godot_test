extends Node


var max_slide := 16

func _ready() -> void:
	show_current_slide()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("previous_slide") and Global.slide > 1:
		Global.slide -= 1
		print(Global.slide)
		show_current_slide()

	if Input.is_action_just_pressed("next_slide") and Global.slide < max_slide:
		Global.slide += 1
		print(Global.slide)
		show_current_slide()

func show_current_slide() -> void:
	for i in range(1, max_slide + 1):
		var slide := get_node_or_null("slide_" + str(i))
		if slide:
			slide.visible = i == Global.slide
