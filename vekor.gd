extends CharacterBody2D

signal vida_atualizada(atual: float, maxima: float)
signal poise_atualizado(atual: float, maximo: float)

enum Estado { AGUARDANDO, PERSEGUINDO, PREPARANDO, ATACANDO, RECUPERANDO, ATINGIDO, ATORDOADO, DERROTADO }

@export var vida_maxima: float = 100.0
@export var poise_maximo: float = 30.0
@export var velocidade: float = 80.0
@export var gravidade: float = 1200.0
@export var alcance_percepcao: float = 320.0
@export var alcance_vertical: float = 64.0
@export var alcance_ataque: float = 42.0
@export var dano_ataque: float = 10.0
@export var duracao_preparacao: float = 0.45
@export var duracao_ataque: float = 0.18
@export var duracao_recuperacao: float = 0.75
@export var duracao_reacao: float = 0.18
@export var duracao_atordoamento: float = 0.85
@export var desaceleracao: float = 900.0

var _vida_atual: float = 0.0
var _poise_atual: float = 0.0
var _estado: int = Estado.AGUARDANDO
var _tempo_estado: float = 0.0
var _direcao: float = -1.0
var _posicao_hitbox_base: float = 0.0
var _cor_visual_original: Color
var _jogador: Node2D

@onready var hitbox: Area2D = $Hitbox
@onready var visual: ColorRect = $Visual


func _ready() -> void:
	_vida_atual = vida_maxima
	_poise_atual = poise_maximo
	_jogador = get_tree().get_first_node_in_group("jogador") as Node2D
	_cor_visual_original = visual.color
	_posicao_hitbox_base = absf(hitbox.position.x)
	hitbox.monitoring = false
	vida_atualizada.emit(_vida_atual, vida_maxima)
	poise_atualizado.emit(_poise_atual, poise_maximo)
	print("Vekor pronto. PV: ", _vida_atual, " | Poise: ", _poise_atual)


func _physics_process(delta: float) -> void:
	if _estado == Estado.DERROTADO:
		return

	if not is_on_floor():
		velocity.y += gravidade * delta
	else:
		velocity.y = 0.0

	match _estado:
		Estado.AGUARDANDO, Estado.PERSEGUINDO:
			_processar_ia(delta)
		Estado.PREPARANDO:
			velocity.x = move_toward(velocity.x, 0.0, desaceleracao * delta)
			_tempo_estado -= delta
			if _tempo_estado <= 0.0:
				_mudar_estado(Estado.ATACANDO, duracao_ataque)
				print("Vekor: ataque ativo")
		Estado.ATACANDO:
			velocity.x = move_toward(velocity.x, 0.0, desaceleracao * delta)
			_tempo_estado -= delta
			if _tempo_estado <= 0.0:
				_mudar_estado(Estado.RECUPERANDO, duracao_recuperacao)
				print("Vekor: recuperação")
		Estado.RECUPERANDO:
			velocity.x = move_toward(velocity.x, 0.0, desaceleracao * delta)
			_tempo_estado -= delta
			if _tempo_estado <= 0.0:
				_mudar_estado(Estado.AGUARDANDO)
		Estado.ATINGIDO, Estado.ATORDOADO:
			velocity.x = move_toward(velocity.x, 0.0, desaceleracao * delta)
			_tempo_estado -= delta
			if _tempo_estado <= 0.0:
				if _estado == Estado.ATORDOADO:
					_poise_atual = poise_maximo
					poise_atualizado.emit(_poise_atual, poise_maximo)
					print("Vekor recuperou o poise")
				_mudar_estado(Estado.AGUARDANDO)

	move_and_slide()


func _processar_ia(delta: float) -> void:
	if not is_instance_valid(_jogador):
		_jogador = get_tree().get_first_node_in_group("jogador") as Node2D

	if _jogador == null:
		velocity.x = move_toward(velocity.x, 0.0, desaceleracao * delta)
		_mudar_estado(Estado.AGUARDANDO)
		return

	var diferenca_x: float = _jogador.global_position.x - global_position.x
	var diferenca_y: float = absf(_jogador.global_position.y - global_position.y)
	if absf(diferenca_x) > alcance_percepcao or diferenca_y > alcance_vertical:
		velocity.x = move_toward(velocity.x, 0.0, desaceleracao * delta)
		_mudar_estado(Estado.AGUARDANDO)
		return

	_direcao = signf(diferenca_x)
	if _direcao == 0.0:
		_direcao = 1.0
	visual.scale.x = _direcao
	hitbox.position.x = _posicao_hitbox_base * _direcao

	if absf(diferenca_x) <= alcance_ataque:
		velocity.x = 0.0
		_mudar_estado(Estado.PREPARANDO, duracao_preparacao)
		print("Vekor prepara o ataque")
	else:
		_mudar_estado(Estado.PERSEGUINDO)
		velocity.x = _direcao * velocidade


func _mudar_estado(novo_estado: int, duracao: float = 0.0) -> void:
	var estado_mudou: bool = _estado != novo_estado
	_estado = novo_estado
	_tempo_estado = duracao
	if not estado_mudou:
		return

	hitbox.set_deferred("monitoring", novo_estado == Estado.ATACANDO)

	match novo_estado:
		Estado.PREPARANDO:
			visual.color = Color(1.0, 0.55, 0.1, 1.0)
		Estado.ATACANDO:
			visual.color = Color(1.0, 0.15, 0.15, 1.0)
		Estado.RECUPERANDO:
			visual.color = Color(0.25, 0.65, 1.0, 1.0)
		Estado.ATINGIDO:
			visual.color = Color(1.0, 0.9, 0.2, 1.0)
		Estado.ATORDOADO:
			visual.color = Color(0.75, 0.35, 1.0, 1.0)
		Estado.DERROTADO:
			visual.color = Color(0.25, 0.25, 0.25, 1.0)
		_:
			visual.color = _cor_visual_original


func receber_dano(dano: float, impacto_poise: float = 10.0, origem: Vector2 = Vector2.ZERO, forca_empurrao: float = 120.0) -> void:
	if _estado == Estado.DERROTADO:
		return

	_vida_atual = maxf(_vida_atual - dano, 0.0)
	_poise_atual = maxf(_poise_atual - impacto_poise, 0.0)
	vida_atualizada.emit(_vida_atual, vida_maxima)
	poise_atualizado.emit(_poise_atual, poise_maximo)
	var direcao_empurrao: float = signf(global_position.x - origem.x)
	if direcao_empurrao == 0.0:
		direcao_empurrao = _direcao
	velocity.x = direcao_empurrao * forca_empurrao
	velocity.y = -70.0
	print("Vekor recebeu ", dano, " de dano. PV: ", _vida_atual, " | Poise: ", _poise_atual)

	if _vida_atual <= 0.0:
		_mudar_estado(Estado.DERROTADO)
		collision_layer = 0
		collision_mask = 0
		print("Vekor derrotado")
	elif _poise_atual <= 0.0:
		_mudar_estado(Estado.ATORDOADO, duracao_atordoamento)
		print("Vekor atordoado")
	else:
		_mudar_estado(Estado.ATINGIDO, duracao_reacao)


func obter_vida_atual() -> float:
	return _vida_atual


func obter_poise_atual() -> float:
	return _poise_atual
