extends CharacterBody2D


const GRAVITY = 420.0
const JUMP_VELOCITY = -180.0

@onready var AS = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta
	if not get_parent().game_running:
		AS.play("idle")
	else:
		if is_on_floor():
			if Input.is_action_pressed("ui_accept"):
				velocity.y = JUMP_VELOCITY
			else:
				AS.play("run")
		else:
			AS.play("jump")

	move_and_slide()
