@tool
@icon("igj_health_node.png")
## A custom node used to hold and update health amount and emit signals when health amount changes.
##
## This custom node can be used to add health capabilities that can be
## manipulated by calling the [method health_update] function. Signals will be sent 
## based on the health amount.
class_name Health
extends Node

## Called when the health is updated. Where [param amount] is the value 
## added to health and [param health] is the value after adding [param amount].[br]
## [color=orange]NOTE[/color] that a negative [param amount] will emit the [signal on_damage] signal
## and a positive [param amount] will emit the [signal on_heal] signal.
signal on_health_update(amount: int, health: int)

## Called when the health is updated with negative amount. The negative amount is emitted as [param damage][br]
## [color=orange]NOTE[/color] that this is emitted only if [member damageable] is set to true.
signal on_damage(damage: int, health: int)

## Called when the health is updated with positive amount. The positive amount is emitted as [param recovery][br]
## [color=orange]NOTE[/color] that this is emitted only if [member healable] is set to true.
signal on_heal(recovery: int, health: int)

## Called when the health becomes less than or equal 0.[br]
## [color=orange]NOTE[/color] that this is emitted only if [member damageable] is set to true.
signal on_death()

## Called when the health is updated with positive [param amount] and is currently 0 or negative in value.[br]
## [color=orange]NOTE[/color] that this is emitted only if [member revivable] is set to true.
signal on_revive(amount: int, health: int)

@export_group("Interface")
## The visual representation of the health.
@export var health_bar: TextureProgressBar

## The number of seconds before the health bar is hidden from view.[br]
## [color=orange]NOTE[/color] that if this value is set to 0, the health bar is always visible.
@export_range(0, 3) var hide_in_seconds: float = 0.5

@export_group("Amounts")
## The current amount of health.
@export var health: int = 100

## The maximum amount of health.
@export var max_amount: int = 100

@export_group("Switches")
## Turn this on if the health can be decreased.
@export var damageable: bool = true

## Turn this on if the health can be increased.
@export var healable: bool = true

## Turn this on if the health can be increased
## when the amount is already less than or equal 0.
@export var revivable: bool = false

var _show_timer: Timer

func _ready():
	_create_show_timer()
	sync_healthbar()

func _create_show_timer():
	_show_timer = Timer.new()
	add_child(_show_timer)
	_show_timer.one_shot = true
	_show_timer.wait_time = hide_in_seconds
	_show_timer.timeout.connect(_on_show_timer_timeout)

func _on_show_timer_timeout():
	if health_bar != null:
		if hide_in_seconds > 0:
			health_bar.visible = false
		else:
			health_bar.visible = true

## A function to synchronize the health bar with the current health amounts.
func sync_healthbar():
	if health_bar != null:
		health_bar.max_value = max_amount
		health_bar.value = health
		if hide_in_seconds > 0:
			health_bar.visible = false
		else:
			health_bar.visible = true

## A function that updates the health amount and emits signals based on amount.
func health_update(amount: int):
	if health <= 0 && !revivable: return
	if amount < 0 && !damageable: return
	if amount > 0 && !healable: return
	
	var old_health = health
	
	# check if exceeds maximum health
	if amount > max_amount || (health + amount) > max_amount:
		health = max_amount # set to maximum
	else:
		health += amount # add to health
	
	# ensure our health is 0 to avoid missing health amount when revived
	if health < 0: health = 0;
	
	emit_signal("on_health_update", amount, health)

	if health_bar != null:
		health_bar.visible = true
		health_bar.value = health
		if hide_in_seconds > 0:
			_show_timer.wait_time = hide_in_seconds
			_show_timer.start()

	if amount > 0:
		emit_signal("on_heal", amount, health)
		if old_health <= 0:
			emit_signal("on_revive", amount, health)
	elif amount < 0:
		emit_signal("on_damage", amount, health)

	if health <= 0:
		emit_signal("on_death")
