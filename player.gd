extends CharacterBody2D

enum FaseAtaque { NENHUMA, INICIO, ATIVO, RECUPERACAO }

@export var velocidade: float = 220.0
@export var gravidade: float = 1200.0
@export var forca_pulo: float = 420.0
@export var velocidade_esquiva: float = 450.0
@export var duracao_esquiva: float = 0.25

@export var vida_maxima: float = 100.0
@export var dano_teste: float = 10.0

@export var duracao_invunerabilidade_apos_dano: float =0.6

@export var dano_ataque: float = 10.0
@export var duracao_inicio: float = 0.15
@export var duracao_ativo: float = 0.12
@export var duracao_recuperacao: float = 0.30

var _tempo_esquiva: float = 0.0
var _tempo_invulneravel: float = 0.0
var _direcao_olhar: float = 1.0
var _direcao_esquiva: float = 1.0
var _vida_atual: float = 0.0
var _cor_visual_original: Color
var _fase_ataque: int = FaseAtaque.NENHUMA
var _tempo_fase_ataque: float = 0.0
var _posicao_hitbox_base: float = 0.0
var _alvos_atingidos: Array[Area2D] = []

@onready var hurtbox: Area2D = $Hurtbox
@onready var hitbox: Area2D = $Hitbox
@onready var visual: ColorRect = $Visual

func _ready() -> void:
	_vida_atual = vida_maxima
	_cor_visual_original = visual.color
	hurtbox.area_entered.connect(_ao_entrar_na_hurtbox)
	_posicao_hitbox_base = absf(hitbox.position.x)
	hitbox.monitoring = false
	hitbox.area_entered.connect(_ao_acertar_inimigo)
	print("Vida inicial: ", _vida_atual)


func _physics_process(delta: float) -> void:
	_processar_fase_ataque(delta)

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

	if Input.is_action_just_pressed("ataque_leve") and is_on_floor() and _fase_ataque == FaseAtaque.NENHUMA:
		_iniciar_ataque()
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
	
func _iniciar_ataque() -> void:
	_alvos_atingidos.clear()
	hitbox.position.x = _posicao_hitbox_base * _direcao_olhar
	_mudar_fase_ataque(FaseAtaque.INICIO)


func _processar_fase_ataque(delta: float) -> void:
	if _fase_ataque == FaseAtaque.NENHUMA:
		return

	_tempo_fase_ataque -= delta
	if _tempo_fase_ataque > 0.0:
		return

	match _fase_ataque:
		FaseAtaque.INICIO:
			_mudar_fase_ataque(FaseAtaque.ATIVO)
		FaseAtaque.ATIVO:
			_mudar_fase_ataque(FaseAtaque.RECUPERACAO)
		FaseAtaque.RECUPERACAO:
			_mudar_fase_ataque(FaseAtaque.NENHUMA)


func _mudar_fase_ataque(nova_fase: int) -> void:
	_fase_ataque = nova_fase

	match nova_fase:
		FaseAtaque.NENHUMA:
			_tempo_fase_ataque = 0.0
			hitbox.set_deferred("monitoring", false)
			visual.color = _cor_visual_original

		FaseAtaque.INICIO:
			_tempo_fase_ataque = duracao_inicio
			hitbox.set_deferred("monitoring", false)
			visual.color = Color(1.0, 0.55, 0.1, 1.0)
			print("Ataque: INICIO")

		FaseAtaque.ATIVO:
			_tempo_fase_ataque = duracao_ativo
			hitbox.set_deferred("monitoring", true)
			visual.color = Color(1.0, 0.15, 0.15, 1.0)
			print("Ataque: ATIVO")

		FaseAtaque.RECUPERACAO:
			_tempo_fase_ataque = duracao_recuperacao
			hitbox.set_deferred("monitoring", false)
			visual.color = Color(0.25, 0.65, 1.0, 1.0)
			print("Ataque: RECUPERACAO")
	
	
func _ao_acertar_inimigo(area: Area2D) -> void:
	if not area.is_in_group("hurtbox_inimigo"):
		return
		
	if area in _alvos_atingidos:
		return
		
	_alvos_atingidos.append(area)
	
	var alvo: Node = area.get_parent()
	if alvo.has_method("receber_dano"):
		alvo.call("receber_dano", dano_ataque)	
