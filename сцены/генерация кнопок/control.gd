extends Control

@onready var conteiner = $VBoxContainer
@onready var grid1 = $VBoxContainer/field1
@onready var grid2 = $VBoxContainer/field2

@onready var bombGenerate = $Node2D
@onready var timer = $Timer

var mineField1 : Array = [[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]]
var mineField2 : Array = [[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]]

var numbField1 : Array = [[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]]
var numbField2 : Array = [[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]]

var justStarted = true
var counts = [0,0,0]

func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	
	new_field1()
	
	timer.wait_time = 0.1
	timer.timeout.connect(timer_signal)
	timer.start()
	
	
	#mineField2 = bombGenerate.preparedBombs2
	#numbField2 = bombGenerate.preparedNumbers2
	#buttons_creator(mineField2.size(), grid2, 2)


func buttons_creator(field : Array, grid : GridContainer, field2 : Array, numbs : Array):
	for y in range(field.size()):
		for x in range(5):
			var button = Button.new()
			button.pressed.connect(button_pressed.bind(button, x, y, field, field2, numbs))
			button.custom_minimum_size = Vector2(100,100)
			button.scale.y = -1
			grid.add_child(button)
			grid.move_child(button,0)

func callculate_coords(coord : Array, button : Button, numbs : Array):
	var cells_around : Array = []
	#var newField : Array = []
	#newField += lastField.slice(8)
	#newField += preparedField
	for y in range (coord[0]-1, coord[0]+2):
		for x in range (coord[1]-1, coord[1]+2):
			if 0 <= x and x <= 4 and coord != [y,x]:
				cells_around.append([x, y])
	open_zeros(cells_around, button, numbs)
# preparedField, lastField,
# field1 : Array, field2 : Array,
func open_zeros(cells: Array, button : Button, numbs: Array):
	for i in cells:
		print(i)
		var x = i[0] ; var y = i[1]
		if i[1] == -1:
			button.text = str(numbs[1][y+10][x])
		elif i[1] == 10:
			button.text = str(numbs[1][y-10][x])
		else:
			button.text = str(numbs[0][y][x])

func button_pressed(button : Button, x : int, y : int, field1 : Array, field2 : Array, nums : Array):
	var field = []
	if y == 0:
		field = [field2[9][x], nums[0][y][x]]
	else: field = [field1[y-1][x], nums[0][y][x]]
	
	if field[0] == 1:
		button.text = "B"
	else:
		button.text = str(field[1])
		if field[1] == 0:
			callculate_coords([y,x], button, nums)

func timer_signal():
	conteiner.position.y += 2
	counts[2] += 2
	if counts[2] == 100:
		counts[1] += 1
		counts[2] = 0
	if counts[1] == 10:
		counts[1] = 0
		conteiner.position.y -= 1000
		conteiner.move_child(conteiner.get_child(1), 0)
	if counts[0] == 2:
		counts[0] = 0
	if counts[1] == 1 and counts[0]%2 == 0 and counts[2] == 0:
		counts[0] += 1
		new_field2()
	elif counts[1] == 1 and counts[0]%2 == 1 and counts[2] == 0:
		counts[0] += 1
		new_field1()

func new_field1():
	for i in grid1.get_children():
		i.queue_free()
	var per : Array = bombGenerate.generation_after(mineField1, numbField1, mineField2)
	mineField1 = per[0] ; numbField1 = per[1] ; mineField2 = per[2]
	buttons_creator(mineField1, grid1, mineField2, [numbField1, numbField2])

func new_field2():
	for i in grid2.get_children():
		i.queue_free()
	var per : Array = bombGenerate.generation_after(mineField2, numbField2, mineField1)
	mineField2 = per[0] ; numbField2 = per[1] ; mineField1 = per[2]
	buttons_creator(mineField2, grid2, mineField1, [numbField2, numbField1])
