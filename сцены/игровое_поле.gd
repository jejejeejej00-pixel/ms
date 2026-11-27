extends Node2D

var speed = 1

var preparedBombs1 = [[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]]

var preparedNumbers1 = [[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]]

var preparedBombs2 = [[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]]

var preparedNumbers2 = [[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]]

var resetArray : Array = [[0,0,0,0,0],
	[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
	[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
	[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]]

var bomb_setting = 15
var bombChances = {
	"oneBomb": 20,
	"twoBombs": 60,
	"threeBombs": 20,
	"fourBombs": 10,
	"fiveBombs": 5,
}

var newBombChances = {}


func _ready() -> void:
	var allChances : float = 0
	for chance in bombChances.values():
		allChances += chance
		
	newBombChances = { # расчет вероятностей
		"first": bombChances["oneBomb"] / allChances,
		"second": bombChances["twoBombs"] / allChances,
		"third": bombChances["threeBombs"] / allChances,
		"fourth": bombChances["fourBombs"] / allChances,
		"fifth": bombChances["fiveBombs"] / allChances
	}
	
	print(newBombChances)
	#generation_onready(preparedBombs1, preparedNumbers1, preparedBombs2)
	
	#generation_onready(preparedBombs2, preparedNumbers2, preparedBombs1)


func generation_onready(Bombs1, preparedNumbers, Bombs2):
	placingBombs(Bombs1, bomb_setting)
	countNumbers(preparedNumbers, Bombs1, Bombs2)
	
	bombAndNumbPrint(Bombs1, preparedNumbers)

func generation_after(bombs1, preparedNumbers, bombs2):
	bombs1 = [[0,0,0,0,0],
	[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
	[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],
	[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]]
	placingBombs(bombs1, bomb_setting)
	countNumbers(preparedNumbers, bombs1, bombs2)
	
	bombAndNumbPrint(bombs1, preparedNumbers)
	return [bombs1, preparedNumbers, bombs2]


func bombAndNumbPrint(bombs, numbers):
	print("                      ",numbers[0])
	for i in range(0, 10):
		if i<9:
			print(bombs[i],"       ",numbers[i+1])
		else:
			print(bombs[i])


func countNumbers(numbers : Array, preparedField : Array, lastField: Array): #расчет цифр временного хранилища
	var newField = []
	var number = 0
	newField += lastField.slice(8)
	newField += preparedField
	for row in range(1, 11):
		for col in range(5):
			number = 0
			for r in range (row-1, row+2):
				for c in range (col-1, col+2):
					if 0 <= r and r <= 11 and 0 <= c and c <= 4:
						number += newField[r][c]
			numbers[row-1][col] = number - newField[row][col]

#поиск индексов расположения бомб либо пустыхх мест
func serchingBombs(row, bombOrNot): #ряд и обозначение нужны бомбы или пустые ячеййки(булевое)
	var bombs = []
	for i in range(5):
		if row[i] == bombOrNot:
			bombs.append(i)
	return bombs

func placingBombs(preparedBombs, bomb): #постановка бомб на временное хранилище
	if bomb == 0: return preparedBombs
	var row : int = randi_range(0, 9)
	var bombsInARow : int = preparedBombs[row].reduce(func(acc,n): return acc + n, 0)
	if bombsInARow > 4:
		placingBombs(preparedBombs, bomb)
	else:
		if randf() < newBombChances[newBombChances.keys()[bombsInARow]]:
			var emptySpaces = serchingBombs(preparedBombs[row], 0)
			preparedBombs[row][emptySpaces.pick_random()] = 1
			bomb -=1
		placingBombs(preparedBombs, bomb)
