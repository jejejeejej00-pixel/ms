extends Node2D

@onready var timer = $Timer

var max_value : int = 30
var value : int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)
	timer.start()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_timer_timeout():
	value += 1
	if value >= max_value:
		value = 0
		print("сброс значения")
	
