extends CharacterBody2D

signal vida_atualizada(atual: float, maxima: float)

enum FaseAtaque { NENHUMA, INICIO, ATIVO, RECUPERACAO }
enum TipoAtaque { NENHUM, LEVE, PESADO }

@export var velocidade: float = 160.0
@export var velocidade_corrida: float = 240.0
@export var janela_toque_corrida: float = 0.28
@export var gravidade: float = 1200.0
@export var forca_pulo: float = 420.0
@export var velocidade_pulo_parede: float = 360.0
@export var alcance_pulo_parede: float = 24.0
@export var duracao_impulso_pulo_parede: float = 0.18
@export var velocidade_deslize_parede: float = 100.0
@export var velocidade_esquiva: float = 450.0
@export var duracao_esquiva: float = 0.25

@export var vida_maxima: float = 100.0
@export var dano_teste: float = 10.0

@export var duracao_invunerabilidade_apos_dano: float =0.6

@export var dano_ataque: float = 10.0
@export var duracao_inicio: float = 0.15
@export var duracao_ativo: float = 0.12
@export var duracao_recuperacao: float = 0.30
@export var dano_ataque_pesado: float = 25.0
@export var duracao_inicio_pesado: float = 0.25
@export var duracao_ativo_pesado: float = 0.18
@export var duracao_recuperacao_pesado: float = 0.45
@export var impacto_poise_ataque: float = 10.0
@export var impacto_poise_ataque_pesado: float = 30.0
@export var forca_empurrao_ataque: float = 120.0
@export var forca_empurrao_ataque_pesado: float = 220.0
@export var forca_empurrao_recebido: float = 180.0
@export var impulso_empurrao_recebido: float = 100.0

var _tempo_esquiva: float = 0.0
var _tempo_invulneravel: float = 0.0
var _janela_toque_esquerda: float = 0.0
var _janela_toque_direita: float = 0.0
var _direcao_corrida: float = 0.0
var _correndo: bool = false
var _tempo_impulso_pulo_parede: float = 0.0
var _direcao_impulso_pulo_parede: float = 0.0
var _pulo_parede_ativo: bool = false
var _deslizando_parede: bool = false
var _normal_parede_deslize: Vector2 = Vector2.ZERO
var _direcao_olhar: float = 1.0
var _direcao_esquiva: float = 1.0
var _vida_atual: float = 0.0
var _cor_visual_original: Color
var _fase_ataque: int = FaseAtaque.NENHUMA
var _tipo_ataque: int = TipoAtaque.NENHUM
var _combo_leve: int = 0
var _proximo_golpe_enfileirado: bool = false
var _tempo_fase_ataque: float = 0.0
var _posicao_hitbox_base: float = 0.0
var _alvos_atingidos: Array[Area2D] = []

@onready var hurtbox: Area2D = $Hurtbox
@onready var hitbox: Area2D = $Hitbox
@onready var visual: AnimatedSprite2D = $Visual

func _ready() -> void:
	_vida_atual = vida_maxima
	vida_atualizada.emit(_vida_atual, vida_maxima)
	_cor_visual_original = visual.modulate
	hurtbox.area_entered.connect(_ao_entrar_na_hurtbox)
	_posicao_hitbox_base = absf(hitbox.position.x)
	hitbox.monitoring = false
	hitbox.area_entered.connect(_ao_acertar_inimigo)
	print("Vida inicial: ", _vida_atual)


func _physics_process(delta: float) -> void:
	_processar_fase_ataque(delta)
	if is_on_floor():
		_pulo_parede_ativo = false
		_tempo_impulso_pulo_parede = 0.0
		_deslizando_parede = false
		_normal_parede_deslize = Vector2.ZERO

	if _tempo_invulneravel > 0.0:
		_tempo_invulneravel = maxf(_tempo_invulneravel - delta, 0.0)

	if _tempo_esquiva > 0.0:
		_correndo = false
		_processar_esquiva(delta)
	else:
		_processar_controles_normais(delta)

	_atualizar_animacao()
	move_and_slide()


func _atualizar_animacao() -> void:
	if _tempo_esquiva > 0.0:
		visual.flip_h = _direcao_esquiva < 0.0
		if visual.animation != &"esquiva" or not visual.is_playing():
			visual.play("esquiva")
		return

	if _deslizando_parede:
		visual.flip_h = _direcao_olhar < 0.0
		if visual.animation != &"deslizar_parede" or not visual.is_playing():
			visual.play("deslizar_parede")
		return

	if not is_on_floor():
		var direcao_animacao_pulo: float = _direcao_impulso_pulo_parede if _pulo_parede_ativo else _direcao_olhar
		visual.flip_h = direcao_animacao_pulo < 0.0
		var animacao_pulo: StringName = &"rebote_parede" if _pulo_parede_ativo else &"pulo"
		if visual.animation != animacao_pulo:
			visual.play(animacao_pulo)
		return

	if absf(velocity.x) > 1.0:
		visual.flip_h = velocity.x < 0.0
		var animacao_movimento: StringName = &"corrida" if _correndo else &"andar"
		if visual.animation != animacao_movimento or not visual.is_playing():
			visual.play(animacao_movimento)
		return

	visual.flip_h = _direcao_olhar < 0.0
	if visual.animation == &"esquiva" and visual.is_playing():
		return
	elif visual.animation == &"andar" or visual.animation == &"corrida":
		visual.play("frenagem")
	elif visual.animation == &"frenagem" and visual.is_playing():
		return
	elif visual.animation != &"parado" or not visual.is_playing():
		visual.play("parado")


func _processar_controles_normais(delta: float) -> void:
	_janela_toque_esquerda = maxf(_janela_toque_esquerda - delta, 0.0)
	_janela_toque_direita = maxf(_janela_toque_direita - delta, 0.0)

	if Input.is_action_just_pressed("mover_esquerda"):
		_direcao_corrida = -1.0 if _janela_toque_esquerda > 0.0 else 0.0
		_janela_toque_esquerda = janela_toque_corrida
		_janela_toque_direita = 0.0
	if Input.is_action_just_pressed("mover_direita"):
		_direcao_corrida = 1.0 if _janela_toque_direita > 0.0 else 0.0
		_janela_toque_direita = janela_toque_corrida
		_janela_toque_esquerda = 0.0

	if _direcao_corrida < 0.0 and not Input.is_action_pressed("mover_esquerda"):
		_direcao_corrida = 0.0
	elif _direcao_corrida > 0.0 and not Input.is_action_pressed("mover_direita"):
		_direcao_corrida = 0.0

	var eixo: float = Input.get_axis("mover_esquerda", "mover_direita")
	_correndo = eixo != 0.0 and signf(eixo) == _direcao_corrida
	var velocidade_atual: float = velocidade_corrida if _correndo else velocidade
	velocity.x = eixo * velocidade_atual
	if _tempo_impulso_pulo_parede > 0.0:
		_tempo_impulso_pulo_parede = maxf(_tempo_impulso_pulo_parede - delta, 0.0)
		if _tempo_impulso_pulo_parede > 0.0:
			velocity.x = _direcao_impulso_pulo_parede * velocidade_pulo_parede

	if eixo != 0.0:
		_direcao_olhar = signf(eixo)

	if not is_on_floor():
		velocity.y += gravidade * delta
	else:
		velocity.y = 0.0

	_deslizando_parede = false
	_normal_parede_deslize = Vector2.ZERO
	if not is_on_floor() and _tempo_impulso_pulo_parede <= 0.0 and eixo != 0.0:
		var normal_parede: Vector2 = _obter_normal_parede_na_direcao(signf(eixo))
		if absf(normal_parede.x) >= 0.5:
			_deslizando_parede = true
			_normal_parede_deslize = normal_parede
			_direcao_olhar = signf(eixo)
			velocity.y = clampf(velocity.y, 0.0, velocidade_deslize_parede)

	if Input.is_action_just_pressed("esquivar") and is_on_floor():
		if _fase_ataque == FaseAtaque.RECUPERACAO:
			_encerrar_ataque()
			print("Recuperação cancelada pela esquiva")

		_direcao_esquiva = _direcao_olhar
		_tempo_esquiva = duracao_esquiva
		_tempo_invulneravel = duracao_esquiva
		velocity.x = _direcao_esquiva * velocidade_esquiva
		return

	if _fase_ataque == FaseAtaque.NENHUMA and is_on_floor():
		if Input.is_action_just_pressed("ataque_pesado"):
			_iniciar_ataque_pesado()
			return
		if Input.is_action_just_pressed("ataque_leve"):
			_iniciar_combo_leve()
			return
	elif _tipo_ataque == TipoAtaque.LEVE and _combo_leve < 3:
		if Input.is_action_just_pressed("ataque_leve"):
			_proximo_golpe_enfileirado = true

	if Input.is_action_just_pressed("pular"):
		if is_on_floor():
			velocity.y = -forca_pulo
		elif _deslizando_parede:
			_iniciar_pulo_parede(_normal_parede_deslize)
		else:
			_iniciar_pulo_parede()


func _iniciar_pulo_parede(normal_parede: Vector2 = Vector2.ZERO) -> void:
	if absf(normal_parede.x) < 0.5:
		normal_parede = _obter_normal_parede_proxima()
	if absf(normal_parede.x) < 0.5:
		return

	_deslizando_parede = false
	_normal_parede_deslize = Vector2.ZERO
	_direcao_impulso_pulo_parede = signf(normal_parede.x)
	_direcao_olhar = _direcao_impulso_pulo_parede
	_tempo_impulso_pulo_parede = duracao_impulso_pulo_parede
	_pulo_parede_ativo = true
	_correndo = false
	velocity.x = _direcao_impulso_pulo_parede * velocidade_pulo_parede
	velocity.y = -forca_pulo
	print("Pulo na parede para a direção ", _direcao_impulso_pulo_parede)


func _obter_normal_parede_proxima() -> Vector2:
	if is_on_wall():
		var normal_atual: Vector2 = get_wall_normal()
		if absf(normal_atual.x) >= 0.5:
			return normal_atual

	var direcoes: Array[float] = [-1.0, 1.0]
	for direcao in direcoes:
		var normal: Vector2 = _obter_normal_parede_na_direcao(direcao)
		if absf(normal.x) >= 0.5:
			return normal

	return Vector2.ZERO


func _obter_normal_parede_na_direcao(direcao_movimento: float) -> Vector2:
	if absf(direcao_movimento) < 0.5:
		return Vector2.ZERO

	var normal_esperada: float = -signf(direcao_movimento)
	if is_on_wall():
		var normal_atual: Vector2 = get_wall_normal()
		if absf(normal_atual.x) >= 0.5 and signf(normal_atual.x) == normal_esperada:
			return normal_atual

	var colisao: KinematicCollision2D = KinematicCollision2D.new()
	var movimento: Vector2 = Vector2(signf(direcao_movimento) * alcance_pulo_parede, 0.0)
	if test_move(global_transform, movimento, colisao):
		var normal: Vector2 = colisao.get_normal()
		if absf(normal.x) >= 0.5 and signf(normal.x) == normal_esperada:
			return normal

	return Vector2.ZERO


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
	var golpe_inimigo: bool = area.is_in_group("golpe_inimigo")
	if not area.is_in_group("golpe_teste") and not golpe_inimigo:
		return

	if _tempo_invulneravel > 0.0:
		print("Dano evitado pela esquiva. Vida: ", _vida_atual)
		return

	var dano_recebido: float = dano_teste
	var atacante: Node2D = area.get_parent() as Node2D
	if golpe_inimigo and atacante != null:
		var dano_configurado: Variant = atacante.get("dano_ataque")
		if dano_configurado != null:
			dano_recebido = float(dano_configurado)

	_vida_atual = maxf(_vida_atual - dano_recebido, 0.0)
	vida_atualizada.emit(_vida_atual, vida_maxima)
	print("Golpe recebido. Vida: ", _vida_atual, " / ", vida_maxima)

	if golpe_inimigo and atacante != null:
		var direcao_empurrao: float = signf(global_position.x - atacante.global_position.x)
		if direcao_empurrao == 0.0:
			direcao_empurrao = -_direcao_olhar
		velocity.x = direcao_empurrao * forca_empurrao_recebido
		velocity.y = -impulso_empurrao_recebido

	_tempo_invulneravel = duracao_invunerabilidade_apos_dano

func _iniciar_combo_leve() -> void:
	_tipo_ataque = TipoAtaque.LEVE
	_combo_leve = 1
	_iniciar_golpe_leve()


func _iniciar_golpe_leve() -> void:
	_alvos_atingidos.clear()
	hitbox.position.x = _posicao_hitbox_base * _direcao_olhar
	print("Combo leve: golpe ", _combo_leve)
	_mudar_fase_ataque(FaseAtaque.INICIO)


func _iniciar_proximo_golpe_leve() -> void:
	_combo_leve += 1
	_proximo_golpe_enfileirado = false
	_iniciar_golpe_leve()


func _iniciar_ataque_pesado() -> void:
	_tipo_ataque = TipoAtaque.PESADO
	_combo_leve = 0
	_proximo_golpe_enfileirado = false
	_alvos_atingidos.clear()
	hitbox.position.x = _posicao_hitbox_base * _direcao_olhar
	print("Ataque pesado iniciado")
	_mudar_fase_ataque(FaseAtaque.INICIO)


func _encerrar_ataque() -> void:
	_tipo_ataque = TipoAtaque.NENHUM
	_combo_leve = 0
	_proximo_golpe_enfileirado = false
	_mudar_fase_ataque(FaseAtaque.NENHUMA)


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
			if _tipo_ataque == TipoAtaque.LEVE and _proximo_golpe_enfileirado and _combo_leve < 3:
				_iniciar_proximo_golpe_leve()
			else:
				_encerrar_ataque()


func _mudar_fase_ataque(nova_fase: int) -> void:
	_fase_ataque = nova_fase

	match nova_fase:
		FaseAtaque.NENHUMA:
			_tempo_fase_ataque = 0.0
			hitbox.set_deferred("monitoring", false)
			visual.modulate = _cor_visual_original

		FaseAtaque.INICIO:
			_tempo_fase_ataque = duracao_inicio_pesado if _tipo_ataque == TipoAtaque.PESADO else duracao_inicio
			hitbox.set_deferred("monitoring", false)
			visual.modulate = Color(1.0, 0.55, 0.1, 1.0)
			print("Ataque: INICIO")

		FaseAtaque.ATIVO:
			_tempo_fase_ataque = duracao_ativo_pesado if _tipo_ataque == TipoAtaque.PESADO else duracao_ativo
			hitbox.set_deferred("monitoring", true)
			visual.modulate = Color(1.0, 0.15, 0.15, 1.0)
			print("Ataque: ATIVO")

		FaseAtaque.RECUPERACAO:
			_tempo_fase_ataque = duracao_recuperacao_pesado if _tipo_ataque == TipoAtaque.PESADO else duracao_recuperacao
			hitbox.set_deferred("monitoring", false)
			visual.modulate = Color(0.25, 0.65, 1.0, 1.0)
			print("Ataque: RECUPERACAO")
	
	
func _ao_acertar_inimigo(area: Area2D) -> void:
	if _fase_ataque != FaseAtaque.ATIVO:
		return

	if not area.is_in_group("hurtbox_inimigo"):
		return
		
	if area in _alvos_atingidos:
		return
		
	_alvos_atingidos.append(area)
	
	var alvo: Node = area.get_parent()
	if alvo.has_method("receber_dano"):
		var dano_aplicado: float = dano_ataque_pesado if _tipo_ataque == TipoAtaque.PESADO else dano_ataque
		var impacto_poise: float = impacto_poise_ataque_pesado if _tipo_ataque == TipoAtaque.PESADO else impacto_poise_ataque
		var forca_empurrao: float = forca_empurrao_ataque_pesado if _tipo_ataque == TipoAtaque.PESADO else forca_empurrao_ataque
		alvo.call("receber_dano", dano_aplicado, impacto_poise, global_position, forca_empurrao)


func obter_vida_atual() -> float:
	return _vida_atual
