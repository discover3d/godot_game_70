extends Control

@onready var money_label = $MoneyLabel

func _ready():
	# 连接到游戏管理器的信号
	var game_manager = get_node("/root/Main/GameManager")
	if game_manager:
		game_manager.money_changed.connect(_on_money_changed)
	
	# 初始化显示
	update_money_display(0)

func _on_money_changed(new_amount: int):
	update_money_display(new_amount)

func update_money_display(amount: int):
	if money_label:
		money_label.text = "金钱: " + str(amount) + "元" 