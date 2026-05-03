extends Node2D
class_name CoinArea

@onready var area_bounds = $AreaBounds
@onready var coins_container = $CoinsContainer

# 区域边界（相对于CoinArea的本地坐标）
var area_rect: Rect2
var margin: float = 40.0  # 硬币半径

func _ready():
	# 计算区域边界
	calculate_area_bounds()
	
	# 为所有硬币设置区域引用
	setup_coins()

func calculate_area_bounds():
	# 从ReferenceRect获取边界信息
	var bounds_rect = area_bounds.get_rect()
	area_rect = Rect2(
		global_position + bounds_rect.position,
		bounds_rect.size
	)
	print("硬币区域边界：", area_rect)

func setup_coins():
	# 为容器中的所有硬币设置区域引用
	for child in coins_container.get_children():
		if child.has_method("set_coin_area"):
			child.set_coin_area(self)

func is_position_in_bounds(pos: Vector2) -> bool:
	# 检查位置是否在区域边界内（考虑硬币半径）
	var adjusted_rect = Rect2(
		area_rect.position + Vector2(margin, margin),
		area_rect.size - Vector2(margin * 2, margin * 2)
	)
	return adjusted_rect.has_point(pos)

func clamp_position_to_bounds(pos: Vector2) -> Vector2:
	# 将位置限制在区域边界内
	var adjusted_rect = Rect2(
		area_rect.position + Vector2(margin, margin),
		area_rect.size - Vector2(margin * 2, margin * 2)
	)
	
	return Vector2(
		clamp(pos.x, adjusted_rect.position.x, adjusted_rect.position.x + adjusted_rect.size.x),
		clamp(pos.y, adjusted_rect.position.y, adjusted_rect.position.y + adjusted_rect.size.y)
	)

func handle_boundary_collision(coin_pos: Vector2, velocity: Vector2) -> Vector2:
	# 处理边界碰撞，返回新的速度向量
	var new_velocity = velocity
	var adjusted_rect = Rect2(
		area_rect.position + Vector2(margin, margin),
		area_rect.size - Vector2(margin * 2, margin * 2)
	)
	
	# 检查左右边界
	if coin_pos.x <= adjusted_rect.position.x or coin_pos.x >= adjusted_rect.position.x + adjusted_rect.size.x:
		new_velocity.x = -new_velocity.x * 0.7  # 反弹并减速
	
	# 检查上下边界
	if coin_pos.y <= adjusted_rect.position.y or coin_pos.y >= adjusted_rect.position.y + adjusted_rect.size.y:
		new_velocity.y = -new_velocity.y * 0.7  # 反弹并减速
	
	return new_velocity

func get_random_position_in_bounds() -> Vector2:
	# 在区域内生成随机位置
	var adjusted_rect = Rect2(
		area_rect.position + Vector2(margin, margin),
		area_rect.size - Vector2(margin * 2, margin * 2)
	)
	
	return Vector2(
		randf_range(adjusted_rect.position.x, adjusted_rect.position.x + adjusted_rect.size.x),
		randf_range(adjusted_rect.position.y, adjusted_rect.position.y + adjusted_rect.size.y)
	)

func get_area_bounds() -> Rect2:
	return area_rect 
