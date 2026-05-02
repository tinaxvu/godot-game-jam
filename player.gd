extends CharacterBody2D

const SPEED = 150.0
const JUMP_STRENGTH = 40.0   
const JUMP_SPEED = 150.0     

var apples_collected = 0
var total_apples = 15
var time_remaining = 60.0
var game_active = true

var original_position = Vector2.ZERO
var is_jumping = false
var jump_phase = 0  

@onready var animated_sprite = $AnimatedSprite2D
@onready var timer_label = $timerLabel
@onready var apple_label = $applesLabel
@onready var result_label = $resultLabel

func _ready():
	update_hud()

func _physics_process(delta: float) -> void:
	if not game_active:
		return

	time_remaining -= delta
	if time_remaining <= 0:
		time_remaining = 0
		update_hud()
		game_over()
		return

	update_hud()

	var dir_x = Input.get_axis("move_left", "move_right")
	var dir_y = Input.get_axis("move_up", "move_down")

	if Input.is_action_just_pressed("jump") and not is_jumping:
		original_position = position
		is_jumping = true
		jump_phase = 1
		animated_sprite.play("default")

	if is_jumping:
		if jump_phase == 1:
			position.y -= JUMP_SPEED * delta
			if position.y <= original_position.y - JUMP_STRENGTH:
				position.y = original_position.y - JUMP_STRENGTH
				jump_phase = 2  
		elif jump_phase == 2:
			position.y += JUMP_SPEED * delta
			if position.y >= original_position.y:
				position.y = original_position.y
				is_jumping = false
				jump_phase = 0

	if not is_jumping:
		if dir_x != 0 or dir_y != 0:
			velocity.x = dir_x * SPEED
			velocity.y = dir_y * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.y = move_toward(velocity.y, 0, SPEED)
	else:
		velocity.x = dir_x * SPEED
		velocity.y = 0  

	move_and_slide()

	if is_jumping:
		animated_sprite.play("default")
	elif dir_x > 0:
		animated_sprite.flip_h = false
		animated_sprite.play("right")
	elif dir_x < 0:
		animated_sprite.flip_h = false
		animated_sprite.play("left")
	elif dir_y > 0:
		animated_sprite.play("up")
	elif dir_y < 0:
		animated_sprite.play("down")
	else:
		animated_sprite.play("default")

func update_hud():
	timer_label.text = str(int(snappedf(time_remaining, 1)))
	apple_label.text = str(apples_collected) + "/" + str(total_apples)

func apple_collected():
	apples_collected += 1
	update_hud()
	if apples_collected == total_apples:
		win()

func game_over():
	game_active = false
	result_label.text = "GAME OVER"
	timer_label.text = ""
	apple_label.text = ""
	
func win():
	game_active = false
	result_label.text = "YOU WIN!"
	timer_label.text = ""
	apple_label.text = ""
