extends CharacterBody2D

@export var velocidade: float = 300.0
@export var gravidade: float = 1200.0
@export var forca_pulo: float = 420.0

func _physics_process(delta: float) -> void:
	var eixo: float = Input.get_axis("mover_esquerda", "mover_direita")
	velocity.x = eixo * velocidade
	
	if not is_on_floor():
		velocity.y += gravidade * delta
	else:
		velocity.y = 0.0
	
	if Input.is_action_just_pressed("pular") and is_on_floor():
		velocity.y = -forca_pulo
		
	move_and_slide()
