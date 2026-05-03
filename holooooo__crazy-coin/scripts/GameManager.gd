extends Node

signal money_changed(new_amount)

var money: int = 0

func _ready():
	# 连接信号到UI更新
	money_changed.connect(_on_money_changed)

func add_money(amount: int):
	money += amount
	money_changed.emit(money)
	print("获得金钱: +", amount, " 总金钱: ", money)

func _on_money_changed(new_amount: int):
	# 这里可以添加音效或其他反馈
	pass

func get_money() -> int:
	return money 