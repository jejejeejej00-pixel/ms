extends Node2D

@onready var timer = $VBoxContainer/Timer
@onready var vBox = $VBoxContainer

var data_list = [
	[1, 1, 1, 1, 1],
	[1, 1, 1, 1, 1],
	[1, 1, 1, 1, 1],
	[1, 1, 1, 1, 1],
	[1, 1, 1, 1, 1],
	[1, 1, 1, 1, 1]
]

var current_index : int = 0
var max_rows : int = 5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	timer.wait_time = 1.0
	timer.timeout.connect(timer_signal)
	timer.start()

func timer_signal():
	var data_index = current_index % data_list.size()
	
	var row_data = data_list[data_index]
	
	var new_row = create_row(row_data, current_index)
	
	vBox.add_child(new_row)
	vBox.move_child(new_row,0)
	
	if vBox.get_child_count() > max_rows:
		var last_row = vBox.get_child(vBox.get_child_count() - 1)
		vBox.remove_child(last_row)
		last_row.queue_free()
	
	current_index += 1

func create_row(row_data : Array, row_index : int) -> HBoxContainer:
	var conteiner = HBoxContainer.new()
	
	conteiner.name = str(row_index)
	
	for i in range(5):
		var button = Button.new()
		button.text = str(row_data[i])
		button.custom_minimum_size = Vector2(50,50)
		
		button.pressed.connect(button_press.bind(button, row_index, i))
		conteiner.add_child(button)
	return conteiner

func button_press(button,row,column):
	print("нажали кнопку с координатами " + str(column) + str(row))
	button.text = '2'
