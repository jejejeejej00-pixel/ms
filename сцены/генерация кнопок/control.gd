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
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[1,1,1,1,1]]

var justStarted = true
var counts = [0,0,0]

func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	
	new_field1()
	buttons_creator([grid2, grid1], [mineField2, mineField1], [numbField2, numbField1])
	
	timer.wait_time = 0.1
	timer.timeout.connect(timer_signal)
	timer.start()
	
	
	#mineField2 = bombGenerate.preparedBombs2
	#numbField2 = bombGenerate.preparedNumbers2
	#buttons_creator(mineField2.size(), grid2, 2)


func buttons_creator(grids : Array, fields : Array, numbs : Array):
	for y in range(fields[0].size()):
		for x in range(5):
			var button = Button.new()
			button.pressed.connect(button_pressed.bind(button, x, y, fields, numbs, grids))
			button.custom_minimum_size = Vector2(100,100)
			button.scale.y = -1
			grids[0].add_child(button)
			grids[0].move_child(button,0)

func callculate_coords(coord : Array):
	var ids_around : Array = []
	var cells_around : Array = []
	for y in range (coord[0]-1, coord[0]+2):
		for x in range (coord[1]-1, coord[1]+2):
			if 0 <= x and x <= 4 and coord != [y,x]:
				ids_around.append(50 - (y*5 + x + 1))
				cells_around.append([x, y])
	return [cells_around, ids_around]

# preparedField, lastField,
# field1 : Array, field2 : Array,
func open_cell(info: Array, numbs: Array, grids : Array):
	for i in range(info[1].size()):
		var x = info[0][i][0] ; var y = info[0][i][1]
		if info[1][i] > 49:
			if is_instance_valid(grids[1].get_child(info[1][i] - 50)):
				if grids[1].get_child(info[1][i] - 50).get_text() == '':
					#button.text = str(numbs[1][y+10][x])
					grids[1].get_child(info[1][i] - 50).text = str(numbs[1][y+10][x])
					if numbs[1][y + 10][x] == 0:
						open_all_zeros([y+10,x], [numbs[1], numbs[0]], [grids[1], grids[0]])
		elif info[1][i] < 0:
			if is_instance_valid(grids[1].get_child(info[1][i] + 50)):
				if grids[1].get_child(info[1][i] + 50).get_text() == '':
					#button.text = str(numbs[1][y-10][x])
					grids[1].get_child(info[1][i] + 50).text = str(numbs[1][y-10][x])
					if numbs[1][y - 10][x] == 0:
						open_all_zeros([y-10,x], [numbs[1], numbs[0]], [grids[1], grids[0]])
		elif grids[0].get_child(info[1][i]) != null and info[1][i] < 50 and info[1][i] > -1:
			if grids[0].get_child(info[1][i]).get_text() == '':
				#button.text = str(numbs[0][y][x])
				grids[0].get_child(info[1][i]).text = str(numbs[0][y][x])
				if numbs[0][y][x] == 0:
					open_all_zeros([y,x], numbs, grids)

func open_all_zeros(coords : Array, nums : Array, grids: Array):
	var info = callculate_coords(coords)
	open_cell(info, nums, grids)

func button_pressed(button : Button, x : int, y : int, fields : Array, nums : Array, grids : Array):
	var field = []
	if y == 0:
		field = [fields[1][9][x], nums[0][y][x]]
	else: field = [fields[0][y-1][x], nums[0][y][x]]
	
	if field[0] == 1:
		button.text = "B"
	else:
		button.text = str(field[1])
		if field[1] == 0:
			open_all_zeros([y,x], nums, grids)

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
	buttons_creator([grid1, grid2], [mineField1, mineField2], [numbField1, numbField2])

func new_field2():
	for i in grid2.get_children():
		i.queue_free()
	var per : Array = bombGenerate.generation_after(mineField2, numbField2, mineField1)
	mineField2 = per[0] ; numbField2 = per[1] ; mineField1 = per[2]
	buttons_creator([grid2, grid1], [mineField2, mineField1], [numbField2, numbField1])
