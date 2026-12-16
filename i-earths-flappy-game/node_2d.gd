
extends Node2D

@export var pipe_scene: PackedScene

const SCROLL_SPEED := 4.0
const PIPE_DELAY := 100.0
const PIPE_RANGE := 150.0
const MIN_PIPE_Y := 150.0
const GROUND_MARGIN := 80.0

var game_running := false
var game_over := false
var scroll := 0.0
var score := 0

var screen_size: Vector2
var ground_height: float
var pipes: Array[Node2D] = []

func _ready():
	screen_size = get_viewport_rect().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height() * $Ground.get_node("Sprite2D").scale.y
	new_game()

func new_game():
	game_running = false
	game_over = false
	score = 0
	scroll = 0.0
	$ScoreLabel.text = "SCORE: 0"
	$Ground.position.x = 0
	$PipeTimer.stop()
	pipes.clear()
	$GameOver.hide()
	get_tree().call_group("pipes", "queue_free")
	$Bird.reset()
	for pipe in pipes:
		if is_instance_valid(pipe):
			pipe.queue_free()

func _input(event):
	if game_over:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if not game_running:
				start_game()
			elif $Bird.flying:
				$Bird.flap()
				check_top()

func start_game():
	game_running = true
	$Bird.flying = true
	$Bird.flap()

	generate_pipes()
	$PipeTimer.start()

func _process(delta):
	if not game_running:
		return

	scroll += SCROLL_SPEED

	if scroll >= screen_size.x:
		scroll = 0.0

	$Ground.position.x = -scroll

	for pipe in pipes.duplicate():
		if not is_instance_valid(pipe):
			pipes.erase(pipe)
			continue

		pipe.position.x -= SCROLL_SPEED

		if pipe.position.x < -200:
			pipe.queue_free()
			pipes.erase(pipe)

func _on_pipe_timer_timeout():
	if game_running:
		generate_pipes()

func generate_pipes():
	if not pipe_scene:
		return

	var pipe = pipe_scene.instantiate()

	var min_y = MIN_PIPE_Y
	var max_y = screen_size.y - ground_height - GROUND_MARGIN

	if max_y <= min_y:
		pipe.queue_free()
		return

	var center_y = (min_y + max_y) / 2
	var spawn_y = randf_range(
		max(min_y, center_y - PIPE_RANGE),
		min(max_y, center_y + PIPE_RANGE)
	)

	pipe.position = Vector2(screen_size.x + PIPE_DELAY, spawn_y)

	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)

	add_child(pipe)
	pipes.append(pipe)

func scored():
	score += 1
	$ScoreLabel.text = "SCORE: " + str(score)

func check_top():
	if $Bird.position.y < 0:
		$Bird.falling = true
		stop_game()

func stop_game():
	if game_over:
		return

	$PipeTimer.stop()
	$Bird.flying = false
	$GameOver.show()
	game_running = false
	game_over = true

func bird_hit():
	$Bird.falling = true
	stop_game()

func _on_ground_hit():
	$Bird.falling = false
	stop_game()


func _on_game_over_restart():
	new_game()
