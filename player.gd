extends CharacterBody2D

@export var velocidade: float = 220.0
@export var gravidade: float = 1200.0
@export var forca_pulo: float = 420.0
@export var velocidade_esquiva: float = 450.0
@export var duracao_esquiva: float = 0.25

@export var vida_maxima: float = 100.0
@export var dano_teste: float = 10.0

@export var duracao_invunerabilidade_apos_dano: float =0.6

var _tempo_esquiva: float = 0.0
var _tempo_invulneravel: float = 0.0
var _direcao_olhar: float = 1.0
var _direcao_esquiva: float = 1.0
var _vida_atual: float = 0.0

@onready var hurtbox: Area2D = $Hurtbox


func _ready() -> void:
	_vida_atual = vida_maxima
	hurtbox.area_entered.connect(_ao_entrar_na_hurtbox)
	print("Vida inicial: ", _vida_atual)


func _physics_process(delta: float) -> void:
	if _tempo_invulneravel > 0.0:
		_tempo_invulneravel = maxf(_tempo_invulneravel - delta, 0.0)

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

	if Input.is_action_just_pressed("esquivar") and is_on_floor():
		_direcao_esquiva = _direcao_olhar
		_tempo_esquiva = duracao_esquiva
		_tempo_invulneravel = duracao_esquiva
		velocity.x = _direcao_esquiva * velocidade_esquiva
		return

	if Input.is_action_just_pressed("pular") and is_on_floor():
		velocity.y = -forca_pulo


func _processar_esquiva(delta: float) -> void:
	_tempo_esquiva -= delta

	if _tempo_esquiva > 0.0:
		velocity.x = _direcao_esquiva * velocidade_esquiva
	else:
		_tempo_esquiva = 0.0
		velocity.x = 0.0

	if not is_on_floor():
		velocity.y += gravidade * delta
	else:
		velocity.y = 0.0


func _ao_entrar_na_hurtbox(area: Area2D) -> void:
	if not area.is_in_group("golpe_teste"):
		return

	if _tempo_invulneravel > 0.0:
		print("Dano evitado pela esquiva. Vida: ", _vida_atual)
		return

	_vida_atual = maxf(_vida_atual - dano_teste, 0.0)
	print("Golpe recebido. Vida: ", _vida_atual, " / ", vida_maxima)
	
	_tempo_invulneravel = duracao_invunerabilidade_apos_dano
