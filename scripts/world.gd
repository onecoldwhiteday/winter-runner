extends Node2D

var ice_rock = preload("res://objects/ice_rock.tscn")
var stump = preload("res://objects/stump.tscn")
var obstacle_types := [ice_rock, stump]
var instantiated_obstacles: Array

@onready var ground = $ground;
@onready var fox = $fox;
@onready var start_label = $hud.get_node("start");

const FRAME_RATE := 60

const FOX_START_POS := Vector2i(69, 138)
const CAM_START_POS := Vector2i(160,90)

var difficulty
const MAX_DIFFICULTY: int = 2

var speed: float
const START_SPEED: float = 1.0
const MAX_SPEED: int = 5
var screen_size: Vector2i
var ground_height: int
var game_running: float

var score: int
const SCORE_MODIFIER: int = 10
var high_score: int
const SPEED_MODIFIER: int = 5000
var last_obstacle

func _ready() -> void:
	screen_size = Vector2i(320, 180)
	ground_height = 32
	$GameOver.get_node("Button").pressed.connect(new_game)
	new_game()

func new_game() -> void:
	fox.AS.play('idle')
	score = 0
	update_score()
	game_running = false
	get_tree().paused = false
	difficulty = 0

	for obstacle in instantiated_obstacles:
		obstacle.queue_free();
	instantiated_obstacles.clear();

	$GameOver.hide()
	start_label.show()

	$fox.position = FOX_START_POS
	$fox.velocity = Vector2i(0, 0)
	$Camera2D.position = CAM_START_POS
	$ground.position = Vector2i(321, 180)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if game_running:
		start_label.hide()

		# difficulty progression
		speed = START_SPEED + score / (SPEED_MODIFIER * 100)
		if speed > MAX_SPEED:
			speed = MAX_SPEED
		adjust_difficulty()

		generate_obstacles()

		score += int(speed)
		update_score()

		$fox.position.x += speed
		$Camera2D.position.x += speed

		# remove obstacles off the screen
		for obstacle in instantiated_obstacles:
			if obstacle.position.x < ($Camera2D.position.x - screen_size.x):
				remove_obstacle(obstacle)

		if $Camera2D.position.x - $ground.position.x > screen_size.x * .5:
			$ground.position.x += screen_size.x
	else:
		if Input.is_action_pressed("ui_accept"):
			game_running = true

func update_score() -> void:
	$hud.get_node("score_container").get_node("score").text = str(score / SCORE_MODIFIER)

func check_high_score() -> void:
	if score > high_score:
		high_score = score
	if high_score > 0:
		$hud.get_node("best_container").get_node('best').text = "HI " + str(high_score / SCORE_MODIFIER)

func generate_obstacles() -> void:
	# TODO: adjust random number
	if instantiated_obstacles.is_empty() or last_obstacle.position.x < score + randi_range(1, 250):
		var obstacle_type = obstacle_types[randi() % obstacle_types.size()]
		var max_obstacles = difficulty + 1

		for i in range(randi() % max_obstacles + 1):
			var obstacle_instance = obstacle_type.instantiate()

			var obstacle_sprite = obstacle_instance.get_node("Sprite2D")
			var obstacle_height = obstacle_sprite.texture.get_height()
			var obstacle_scale = obstacle_sprite.scale

			var obstacle_x: int = screen_size.x + score + 100 + (i * 100)
			var obstacle_y: int = screen_size.y - ground_height - (obstacle_height * obstacle_scale.y  / 2 )
			last_obstacle = obstacle_instance
			add_obstacle(last_obstacle, obstacle_x, obstacle_y)

func add_obstacle(obstacle, x, y) -> void:
	obstacle.position = Vector2i(x, y)
	obstacle.body_entered.connect(hit_obstacle)
	add_child(obstacle)
	instantiated_obstacles.append(obstacle)

func remove_obstacle(obstacle):
	obstacle.queue_free()
	instantiated_obstacles.erase(obstacle)

func hit_obstacle(body):
	if body.name == 'fox':
		game_over()

func adjust_difficulty():
	difficulty = score / SPEED_MODIFIER
	if difficulty > MAX_DIFFICULTY:
		difficulty = MAX_DIFFICULTY

func game_over():
	check_high_score()
	get_tree().paused = true
	game_running = false
	fox.AS.play('froze')
	$GameOver.show()
