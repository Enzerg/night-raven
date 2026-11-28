extends CharacterBody2D

@export var velocidade: float = 300.0
@export var gravidade: float = 1200.0
@export var forca_pulo: float = 420.0
@export var velocidade_esquiva: float = 450.0
@export var duracao_esquiva: float = 0.25

var _tempo_esquiva: float = 0.0
var _direcao_olhar: float = 1.0
var _direcao_esquiva: float = 1.0


func _physics_process(delta: float) -> void:
	if _tempo_esquiva > 0.0:
		_processar_esquiva(delta)
	else:
		_processar_controles_normais(delta)
		
	move_and_slide()
	
func _processar_controles_normais(delta: float) -> void:	
	var eixo: float = Input.get_axis("mover_esquerda", "mover_direita")
	velocity.x = eixo * velocidade
	
	if eixo != 0.0:
		_direcao_olhar = signf(eixo)
	
	if not is_on_floor():
		velocity.y += gravidade * delta
	else:
		velocity.y = 0.0
	
	#==============================Esquiva=============================
	if Input.is_action_just_pressed("esquiva") and is_on_floor():
		_direcao_esquiva = _direcao_olhar
		_tempo_esquiva = duracao_esquiva
		velocity.x = _direcao_esquiva * velocidade_esquiva
		return
	#===========================Pulo===================================
	if Input.is_action_just_pressed("pular") and is_on_floor():
		velocity.y = -forca_pulo
		
	move_and_slide()
	
func _processar_esquiva(delta: float) -> void:
	_tempo_esquiva -= delta
	
	if _tempo_esquiva > 0.0:
		velocity.x = _direcao_olhar * velocidade_esquiva
	else:
		_tempo_esquiva = 0.0
		velocity.x = 0.0
	
	if not is_on_floor():
		velocity.y += gravidade * delta
	else:
		velocity.y = 0.0
