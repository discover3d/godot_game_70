extends CharacterBody2D

### Variables
## Editor visible
# '@export' makes the variable visible in the editor

#movement
@export var movement_speed: float = 50
@export var rotation_speed: float = .5
@export var degree_rotation: float = 5
#shooting
@export var bullet_scene : PackedScene

## Global 
var rotation_direction
var movement


### Main Functions
## This function executes
func _physics_process(delta):
	## Get inputs
	get_input()
	
	## Set rotation
	rotation += rotation_direction * rotation_speed * delta
	
	## Set velocity
	# Move only if not rotating
	if(rotation_direction == 0):
		velocity = Vector2(movement, 0).rotated(rotation) * movement_speed
	# Else stop moving
	else:
		velocity = Vector2(0, 0)
	
	## Move the player
	move_and_slide()

func _process(_delta):
	if(Input.is_action_just_pressed("shoot")):
		shoot()

### Functions
## This function gets all the necessary inputs
func get_input():
	## Reset direction
	rotation_direction = 0
	
	## Set the rotaion based on the input
	if(Input.get_action_strength("left")):
		rotation_direction -= degree_rotation
	if(Input.get_action_strength("right")):
		rotation_direction += degree_rotation
	
	## Set the direction of the movement
	movement = Input.get_action_strength("forward") - Input.get_action_strength("backward")


##
func shoot():
	# Instantiate bullet
	var bullet = bullet_scene.instantiate()
	
	get_parent().add_child(bullet)
	
	bullet.transform = $Muzzle.transform * self.transform
