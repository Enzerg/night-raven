extends CharacterBody2D

@export var velocidade: float = 220.0
@export var gravidade: float = 1200.0

func _physics_process(delta: float) -> void:
	var eixo: float = Input.get_axis("mover_esquerda", "mover_direita")
	velocity.x = eixo * velocidade
	
	if not is_on_floor():
		velocity.y += gravidade * delta
	else:
		velocity.y = 0.0
		
	move_and_slide()
