extends CanvasLayer

var default_hp := 10
@onready var lp: Label = $LP

func _ready():
	lp.text = str(default_hp)

func update_HP(hp: int):
	lp.text = str(hp)
