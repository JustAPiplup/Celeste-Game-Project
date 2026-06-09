extends CharacterBody2D

@export var speed = 120 
@export var jump_limit: int = 1

var jump_count: int
var screen_size # Size of the game window.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
const JUMP_POWER: float = -400.0

const DASH_SPEED = 450.0
const DASH_DURATION = 0.3

var is_dashing: bool = false
var can_dash: bool = true
var dash_direction: Vector2 = Vector2.ZERO



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("player")
	screen_size = get_viewport_rect().size
	position = Vector2(50, 6850) 
	pass 


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
# Player Movement 
	var velocity = Vector2.ZERO 
	if Input.is_action_pressed("move_right"):
		velocity.x += 1
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
	
		
	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()
		
	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size)
	


func _physics_process(delta):

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		jump_count = jump_limit

	# Jump
	if Input.is_action_just_pressed("jump") and jump_count > 0:
		velocity.y = JUMP_POWER
		jump_count -= 1
	

	# Horizontal movement
	var direction = Input.get_axis("move_left", "move_right")

#	Animation Logic
	if velocity.y > 0:
		$AnimatedSprite2D.play("fall")

	elif velocity.y < 0:
			$AnimatedSprite2D.play("jump")
	else:
		if velocity.x != 0:
			$AnimatedSprite2D.play("run")
		else:
			$AnimatedSprite2D.play("main")
		
#	Dash
	if Input.is_action_just_pressed("dash"):
		$DashTimer.start()
		speed *= 2
		velocity.x = direction * speed
		
		
	if direction:
		velocity.x = direction * speed
		$AnimatedSprite2D.flip_h = direction < 0
	else:
		velocity.x = 0

	if is_dashing:
		move_and_slide()
		return
	
	var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	#Check for Dash Input
	if Input.is_action_just_pressed("dash") and can_dash:
		start_dash(input_dir)

	if input_dir.x != 0:
		velocity.x = input_dir.x * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	if is_on_floor():
		can_dash = true
	
	move_and_slide()
	
func start_dash(input_dir: Vector2):
	is_dashing = true
	can_dash = false
	
	# Determine dash direction
	if input_dir == Vector2.ZERO:
		var facing_right = scale.x > 0
		dash_direction = Vector2.RIGHT if facing_right else Vector2.LEFT
	else:
#Keeps the speed normal, no matter the direction
		dash_direction = input_dir.normalized()
	
	#The dash Speed
	velocity = dash_direction * DASH_SPEED
	
	# Stops dash after a certain amount of time
	get_tree().create_timer(DASH_DURATION).timeout.connect(end_dash)
	

func end_dash():
	#When Dash end keeps some momentum
	is_dashing = false
	velocity = dash_direction * speed 




func _on_dash_timer_timeout() -> void:
	#reset speed to normal after dash 
	speed = 120

func _on_idle_timer_timeout() -> void:
	$AnimatedSprite2D.play("idle")
	
