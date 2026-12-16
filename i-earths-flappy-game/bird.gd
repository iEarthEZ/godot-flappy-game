
extends CharacterBody2D

const GRAVITY := 1000.0
const MAX_VEL := 600.0
const FLAP_SPEED := -500.0
const START_POS := Vector2(100, 400)

var flying := false
var falling := false

func _ready():
	reset()

func reset():
	flying = false
	falling = false
	velocity = Vector2.ZERO
	position = START_POS
	rotation = 0.0
	$AnimatedSprite2D.stop()
	$AnimatedSprite2D.frame = 0

func _physics_process(delta):
	if flying or falling:
		velocity.y = min(velocity.y + GRAVITY * delta, MAX_VEL)

		if flying:
			rotation = deg_to_rad(velocity.y * 0.05)
			$AnimatedSprite2D.play()
		else:
			rotation = PI / 2
			$AnimatedSprite2D.stop()

		move_and_collide(velocity * delta)
	else:
		$AnimatedSprite2D.stop()

func flap():
	if flying:
		velocity.y = FLAP_SPEED
