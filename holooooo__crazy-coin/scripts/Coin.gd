extends Area2D

@onready var animated_sprite = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D

# 硬币状态枚举
enum CoinState {
	IDLE,      # 静止状态
	FLIPPING   # 翻飞状态
}

var current_state = CoinState.IDLE
var original_position: Vector2
var target_position: Vector2
var bounce_height = 150.0
var bounce_duration = 1.2
var fly_distance_min = 80.0
var fly_distance_max = 200.0

# 碰撞相关
var velocity = Vector2.ZERO
var bounce_force = 200.0
var friction = 0.95

# 区域引用
var coin_area: Node2D = null

func _ready():
	# 确保Area2D能够检测输入事件和碰撞
	monitoring = true
	monitorable = true
	
	# 设置输入检测
	input_event.connect(_on_input_event)
	# 连接碰撞信号
	area_entered.connect(_on_area_entered)
	
	original_position = global_position
	target_position = original_position
	
	# 设置初始状态为静止
	animated_sprite.play("default")
	animated_sprite.animation_finished.connect(_on_animation_finished)
	
	print("硬币初始化完成 - 位置：", global_position, "，状态：", current_state)

func set_coin_area(area: Node2D):
	# 设置硬币所属的区域
	coin_area = area
	print("硬币设置区域：", area.name if area else "无")

func _physics_process(delta):
	# 处理硬币间的碰撞后移动
	if velocity.length() > 1.0:
		global_position += velocity * delta
		velocity *= friction
		
		# 使用区域边界检测
		if coin_area and coin_area.has_method("clamp_position_to_bounds"):
			clamp_to_area()
		else:
			clamp_to_screen()

func _on_input_event(viewport, event, shape_idx):
	print("硬币收到输入事件：", event, "，当前状态：", current_state)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print("检测到鼠标左键点击")
		# 只有在静止状态才能被点击
		if current_state == CoinState.IDLE:
			print("硬币开始翻飞")
			start_flipping()
		else:
			print("硬币正在翻飞中，忽略点击")

func _on_area_entered(area):
	# 硬币间碰撞检测
	if area.has_method("get_current_state"):  # 确保是另一个硬币
		var other_coin = area
		var direction = (global_position - other_coin.global_position).normalized()
		
		# 如果方向为零（完全重叠），给一个随机方向
		if direction.length() < 0.1:
			direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
		
		# 应用弹开力
		velocity += direction * bounce_force
		
		# 给对方硬币也施加反向力
		if other_coin.has_method("apply_collision_force"):
			other_coin.apply_collision_force(-direction * bounce_force)

func apply_collision_force(force: Vector2):
	velocity += force

func start_flipping():
	if current_state != CoinState.IDLE:
		return
		
	current_state = CoinState.FLIPPING
	
	# 更新起始位置为当前实际位置
	original_position = global_position
	
	# 获得金钱
	var game_manager = get_node("/root/Main/GameManager")
	if game_manager:
		game_manager.add_money(1)
		print("增加1金钱")
	else:
		print("未找到GameManager")
	
	# 生成随机飞行目标
	generate_random_target()
	
	# 开始翻飞动画和飞行效果
	play_flip_animation()
	fly_to_target()

func generate_random_target():
	# 生成附近的随机位置，模拟硬币被抛起后落在周围
	var angle = randf() * 2 * PI
	var distance = randf_range(fly_distance_min, fly_distance_max)
	var offset = Vector2(cos(angle), sin(angle)) * distance
	target_position = original_position + offset
	
	# 确保目标位置在区域边界内
	if coin_area and coin_area.has_method("clamp_position_to_bounds"):
		target_position = coin_area.clamp_position_to_bounds(target_position)
		print("生成区域内附近目标：", target_position)
	else:
		# 确保目标位置在屏幕范围内
		var screen_size = get_viewport().get_visible_rect().size
		target_position.x = clamp(target_position.x, 50, screen_size.x - 50)
		target_position.y = clamp(target_position.y, 50, screen_size.y - 50)
		print("生成屏幕内附近目标：", target_position)

func play_flip_animation():
	# 播放翻飞动画
	animated_sprite.play("flipping")

func fly_to_target():
	# 创建抛物线飞行动画（会自动停止之前的 tween）
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_QUAD)
	
	# 计算抛物线参数 - 使用当前实际位置作为起点
	var start_pos = global_position
	var end_pos = target_position
	var peak_height = bounce_height
	
	# 使用自定义方法插值来创建抛物线轨迹
	tween.tween_method(
		func(progress: float):
			var current_pos = calculate_parabolic_position(start_pos, end_pos, peak_height, progress)
			global_position = current_pos,
		0.0,
		1.0,
		bounce_duration
	)
	
	# 飞行完成后更新原始位置
	tween.tween_callback(func(): original_position = global_position)

func calculate_parabolic_position(start: Vector2, end: Vector2, height: float, t: float) -> Vector2:
	# t 从 0 到 1，表示飞行进度
	# 水平位置线性插值
	var x = lerp(start.x, end.x, t)
	
	# 垂直位置使用抛物线公式：y = -4h*t*(t-1) + start_y + (end_y - start_y)*t
	# 这个公式在 t=0 时 y=start_y，t=1 时 y=end_y，t=0.5 时达到最高点
	var y_linear = lerp(start.y, end.y, t)
	var parabolic_offset = -4 * height * t * (t - 1)
	var y = y_linear - parabolic_offset
	
	return Vector2(x, y)

func _on_animation_finished():
	# 当翻飞动画完成后回到静止状态
	if animated_sprite.animation == "flipping":
		current_state = CoinState.IDLE
		animated_sprite.play("default")
		print("硬币翻飞完成，回到静止状态")

func clamp_to_area():
	# 使用区域边界限制硬币位置
	if not coin_area:
		return
		
	var old_position = global_position
	global_position = coin_area.clamp_position_to_bounds(global_position)
	
	# 如果位置被调整了，说明碰到了边界
	if old_position != global_position:
		velocity = coin_area.handle_boundary_collision(global_position, velocity)

func clamp_to_screen():
	# 限制硬币在屏幕范围内（备用方案）
	var screen_size = get_viewport().get_visible_rect().size
	var margin = 40.0  # 碰撞半径
	
	if global_position.x < margin:
		global_position.x = margin
		velocity.x = abs(velocity.x) * 0.5  # 反弹并减速
	elif global_position.x > screen_size.x - margin:
		global_position.x = screen_size.x - margin
		velocity.x = -abs(velocity.x) * 0.5
		
	if global_position.y < margin:
		global_position.y = margin
		velocity.y = abs(velocity.y) * 0.5
	elif global_position.y > screen_size.y - margin:
		global_position.y = screen_size.y - margin
		velocity.y = -abs(velocity.y) * 0.5

func get_current_state() -> CoinState:
	return current_state

func is_idle() -> bool:
	return current_state == CoinState.IDLE

func is_flipping() -> bool:
	return current_state == CoinState.FLIPPING 
