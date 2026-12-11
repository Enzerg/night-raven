extends CharacterBody2D

signal vida_atualizada(atual: float, maxima: float)

enum FaseAtaque { NENHUMA, INICIO, ATIVO, RECUPERACAO }
enum TipoAtaque { NENHUM, LEVE, PESADO }

const ANIMACOES_COMBO: Array[StringName] = [&"ataque_leve_1", &"ataque_leve_2", &"ataque_leve_3"]
# Índices do primeiro quadro de corte e do primeiro quadro de recuperação.
const QUADROS_ATAQUE := {
	&"ataque_leve_1": Vector2i(3, 7),
	&"ataque_leve_2": Vector2i(7, 11),
	&"ataque_leve_3": Vector2i(5, 8),
	&"ataque_pesado": Vector2i(3, 5),
}
const AJUSTE_SPRITE := Vector2(25.0, -17.0)
const DURACAO_FRENAGEM := 0.18
const DURACAO_PREPARACAO_PULO := 0.083
const DURACAO_ANIMACAO_REBOTE := 0.42
const DURACAO_ATERRISSAGEM := 0.20
const DURACAO_VISUAL_MINIMA_ESQUIVA := 0.30
const RITMO_RECUPERACAO_ENCADEADA := 1.6
const RITMO_PREPARACAO_PRIMEIRO_GOLPE := 1.4
const RITMO_PREPARACAO_ENCADEADA := 1.5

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
var _tempo_animacao_esquiva: float = 0.0
var _tempo_invulneravel: float = 0.0
var _janela_toque_esquerda: float = 0.0
var _janela_toque_direita: float = 0.0
var _direcao_corrida: float = 0.0
var _correndo: bool = false
var _tempo_impulso_pulo_parede: float = 0.0
var _direcao_impulso_pulo_parede: float = 0.0
var _pulo_parede_ativo: bool = false
var _seta_parede_anterior: float = 0.0
var _tempo_animacao_rebote: float = 0.0
var _tempo_preparacao_pulo: float = 0.0
var _tempo_aterrissagem: float = 0.0
var _freando_corrida: bool = false
var _deslizando_parede: bool = false
var _normal_parede_deslize: Vector2 = Vector2.ZERO
var _direcao_olhar: float = 1.0
var _direcao_esquiva: float = 1.0
var _vida_atual: float = 0.0
var _fase_ataque: int = FaseAtaque.NENHUMA
var _tipo_ataque: int = TipoAtaque.NENHUM
var _combo_leve: int = 0
var _proximo_golpe_enfileirado: bool = false
var _animacao_ataque: StringName
var _direcao_ataque: float = 1.0
var _duracoes_golpe: Vector3
var _tempo_fase_ataque: float = 0.0
var _forma_hitbox: RectangleShape2D
var _posicao_visual_base: Vector2
var _alvos_atingidos: Array[Area2D] = []

@onready var hurtbox: Area2D = $Hurtbox
@onready var hitbox: Area2D = $Hitbox
@onready var visual: AnimatedSprite2D = $Visual

func _ready() -> void:
	_vida_atual = vida_maxima
	vida_atualizada.emit(_vida_atual, vida_maxima)
	_posicao_visual_base = visual.position
	hurtbox.area_entered.connect(_ao_entrar_na_hurtbox)
	var colisao_hitbox: CollisionShape2D = $Hitbox/CollisionShape2D
	_forma_hitbox = colisao_hitbox.shape.duplicate() as RectangleShape2D
	colisao_hitbox.shape = _forma_hitbox
	hitbox.monitoring = false
	hitbox.area_entered.connect(_ao_acertar_inimigo)
	_alinhar_folha_sprite(_direcao_olhar)
	print("Vida inicial: ", _vida_atual)


func _physics_process(delta: float) -> void:
	if _tipo_ataque == TipoAtaque.LEVE and _combo_leve < 3 and Input.is_action_just_pressed("ataque_leve"):
		_proximo_golpe_enfileirado = true
	_processar_fase_ataque(delta)
	var estava_no_chao: bool = is_on_floor()
	if estava_no_chao:
		_pulo_parede_ativo = false
		_seta_parede_anterior = 0.0
		_tempo_impulso_pulo_parede = 0.0
		_deslizando_parede = false
		_normal_parede_deslize = Vector2.ZERO
	_tempo_animacao_rebote = maxf(_tempo_animacao_rebote - delta, 0.0)
	_tempo_aterrissagem = maxf(_tempo_aterrissagem - delta, 0.0)
	_tempo_animacao_esquiva = maxf(_tempo_animacao_esquiva - delta, 0.0)

	if _tempo_invulneravel > 0.0:
		_tempo_invulneravel = maxf(_tempo_invulneravel - delta, 0.0)

	if _tempo_esquiva > 0.0:
		_correndo = false
		_freando_corrida = false
		_processar_esquiva(delta)
	else:
		_processar_controles_normais(delta)

	var estava_caindo: bool = velocity.y > 0.0
	move_and_slide()
	if not estava_no_chao and estava_caindo and is_on_floor():
		if visual.animation == &"pulo_queda" or visual.animation == &"rebote_parede":
			_tempo_aterrissagem = DURACAO_ATERRISSAGEM
	_atualizar_animacao()


func _atualizar_animacao() -> void:
	if _fase_ataque != FaseAtaque.NENHUMA:
		_atualizar_animacao_ataque()
		return

	var pode_mostrar_esquiva: bool = _tempo_esquiva > 0.0 or (is_on_floor() and _tempo_preparacao_pulo <= 0.0)
	if _tempo_animacao_esquiva > 0.0 and pode_mostrar_esquiva:
		_alinhar_folha_sprite(_direcao_esquiva)
		var duracao_visual: float = maxf(duracao_esquiva, DURACAO_VISUAL_MINIMA_ESQUIVA)
		_mostrar_progresso(&"esquiva", 1.0 - _tempo_animacao_esquiva / duracao_visual)
		return

	_alinhar_folha_sprite(_direcao_olhar)
	if _tempo_preparacao_pulo > 0.0:
		_mostrar_progresso(&"preparar_pulo", 1.0 - _tempo_preparacao_pulo / DURACAO_PREPARACAO_PULO)
		return

	if not is_on_floor():
		_atualizar_animacao_no_ar()
		return

	if _tempo_aterrissagem > 0.0:
		_mostrar_progresso(&"aterrissar", 1.0 - _tempo_aterrissagem / DURACAO_ATERRISSAGEM)
		return

	if _freando_corrida:
		if visual.animation == &"corrida":
			visual.play("frenagem", 1.5)
		if visual.animation == &"frenagem" and visual.is_playing():
			return

	if absf(velocity.x) > 1.0:
		_alinhar_folha_sprite(signf(velocity.x))
		var animacao_movimento: StringName = &"corrida" if _correndo else &"andar"
		if visual.animation != animacao_movimento or not visual.is_playing():
			visual.play(animacao_movimento)
		return

	if visual.animation != &"parado" or not visual.is_playing():
		visual.play("parado")


func _atualizar_animacao_no_ar() -> void:
	if _deslizando_parede:
		_alinhar_folha_sprite(_direcao_olhar, 6.0)
		if visual.animation != &"agarrar_parede" and visual.animation != &"deslizar_parede":
			visual.play("agarrar_parede")
		elif not visual.is_playing():
			visual.play("deslizar_parede")
	elif _tempo_animacao_rebote > 0.0:
		# O desenho começa orientado para a parede da direita e vira ao longo do rebote.
		var progresso: float = 1.0 - _tempo_animacao_rebote / DURACAO_ANIMACAO_REBOTE
		_alinhar_folha_sprite(-_direcao_impulso_pulo_parede, lerpf(12.0, 33.0, progresso))
		_mostrar_progresso(&"rebote_parede", progresso)
	elif velocity.y < 0.0:
		_mostrar_progresso(&"pulo_subida", 1.0 + velocity.y / maxf(forca_pulo, 1.0))
	else:
		_mostrar_progresso(&"pulo_queda", velocity.y / maxf(forca_pulo * 0.45, 1.0))


func _duracao_quadros(animacao: StringName, primeiro: int, limite: int) -> float:
	var total: float = 0.0
	for quadro in range(primeiro, limite):
		total += visual.sprite_frames.get_frame_duration(animacao, quadro)
	return total


func _mostrar_progresso(animacao: StringName, progresso: float, primeiro: int = 0, limite: int = -1) -> void:
	if limite < 0:
		limite = visual.sprite_frames.get_frame_count(animacao)

	if visual.animation != animacao:
		visual.animation = animacao
		visual.pause()

	var restante: float = clampf(progresso, 0.0, 0.9999) * _duracao_quadros(animacao, primeiro, limite)
	for quadro in range(primeiro, limite):
		var duracao: float = visual.sprite_frames.get_frame_duration(animacao, quadro)
		if restante < duracao or quadro == limite - 1:
			visual.set_frame_and_progress(quadro, clampf(restante / duracao, 0.0, 1.0))
			return
		restante -= duracao


func _alinhar_folha_sprite(direcao: float, ajuste_x: float = AJUSTE_SPRITE.x) -> void:
	visual.flip_h = direcao < 0.0
	var ajuste: Vector2 = Vector2(ajuste_x * direcao, AJUSTE_SPRITE.y)
	visual.position = _posicao_visual_base + ajuste * visual.scale


func _atualizar_animacao_ataque() -> void:
	_alinhar_folha_sprite(_direcao_ataque)

	var cortes: Vector2i = QUADROS_ATAQUE[_animacao_ataque]
	var primeiro: int = 0
	var limite: int = cortes.x
	match _fase_ataque:
		FaseAtaque.ATIVO:
			primeiro = cortes.x
			limite = cortes.y
		FaseAtaque.RECUPERACAO:
			primeiro = cortes.y
			limite = visual.sprite_frames.get_frame_count(_animacao_ataque)

	var duracao: float = maxf(_duracoes_golpe[_fase_ataque - 1], 0.001)
	_mostrar_progresso(_animacao_ataque, 1.0 - _tempo_fase_ataque / duracao, primeiro, limite)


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
	if _seta_parede_anterior != 0.0:
		if signf(eixo) == _seta_parede_anterior:
			eixo = 0.0
		else:
			_seta_parede_anterior = 0.0

	_correndo = eixo != 0.0 and signf(eixo) == _direcao_corrida
	_freando_corrida = (
		eixo == 0.0 and is_on_floor() and _fase_ataque == FaseAtaque.NENHUMA
		and (visual.animation == &"corrida" or visual.animation == &"frenagem")
	)
	var velocidade_atual: float = velocidade_corrida if _correndo else velocidade
	var velocidade_alvo: float = eixo * velocidade_atual
	_tempo_impulso_pulo_parede = maxf(_tempo_impulso_pulo_parede - delta, 0.0)
	if _tempo_impulso_pulo_parede > 0.0:
		velocity.x = _direcao_impulso_pulo_parede * velocidade_pulo_parede
	elif _pulo_parede_ativo:
		velocity.x = move_toward(velocity.x, velocidade_alvo, gravidade * delta)
	elif _freando_corrida:
		velocity.x = move_toward(velocity.x, 0.0, velocidade_corrida / DURACAO_FRENAGEM * delta)
	else:
		velocity.x = velocidade_alvo

	if eixo != 0.0 and _fase_ataque == FaseAtaque.NENHUMA and _tempo_animacao_rebote <= 0.0:
		_direcao_olhar = signf(eixo)

	if not is_on_floor():
		velocity.y += gravidade * delta
	else:
		velocity.y = 0.0

	if _tempo_preparacao_pulo > 0.0:
		_tempo_preparacao_pulo = maxf(_tempo_preparacao_pulo - delta, 0.0)
		if _tempo_preparacao_pulo <= 0.0:
			velocity.y = -forca_pulo
		return

	_deslizando_parede = false
	_normal_parede_deslize = Vector2.ZERO
	if not is_on_floor() and _fase_ataque == FaseAtaque.NENHUMA and _tempo_impulso_pulo_parede <= 0.0 and eixo != 0.0:
		var normal_parede: Vector2 = _obter_normal_parede_na_direcao(signf(eixo))
		if absf(normal_parede.x) >= 0.5:
			_deslizando_parede = true
			_normal_parede_deslize = normal_parede
			_direcao_olhar = signf(eixo)
			velocity.y = clampf(velocity.y, 0.0, velocidade_deslize_parede)

	var pode_esquivar: bool = _fase_ataque == FaseAtaque.NENHUMA or _fase_ataque == FaseAtaque.RECUPERACAO
	if pode_esquivar and Input.is_action_just_pressed("esquivar") and is_on_floor():
		if _fase_ataque == FaseAtaque.RECUPERACAO:
			_encerrar_ataque()
			print("Recuperação cancelada pela esquiva")

		_direcao_esquiva = _direcao_olhar
		_tempo_esquiva = duracao_esquiva
		_tempo_animacao_esquiva = maxf(duracao_esquiva, DURACAO_VISUAL_MINIMA_ESQUIVA)
		_tempo_invulneravel = duracao_esquiva
		velocity.x = _direcao_esquiva * velocidade_esquiva
		return

	if _fase_ataque == FaseAtaque.NENHUMA:
		_processar_comando_ataque()

	if _fase_ataque != FaseAtaque.NENHUMA:
		_aplicar_movimento_ataque()
		return

	if Input.is_action_just_pressed("pular"):
		if is_on_floor():
			_tempo_preparacao_pulo = DURACAO_PREPARACAO_PULO
		elif _deslizando_parede:
			_iniciar_pulo_parede(_normal_parede_deslize)
		else:
			_iniciar_pulo_parede()


func _processar_comando_ataque() -> void:
	if not is_on_floor():
		return

	if Input.is_action_just_pressed("ataque_pesado"):
		_iniciar_ataque_pesado()
	elif Input.is_action_just_pressed("ataque_leve"):
		_iniciar_combo_leve()


func _aplicar_movimento_ataque() -> void:
	velocity.x = 0.0
	if _fase_ataque != FaseAtaque.ATIVO:
		return

	var impulso: float = 95.0 if _tipo_ataque == TipoAtaque.PESADO else 75.0
	velocity.x = _direcao_ataque * impulso


func _iniciar_pulo_parede(normal_parede: Vector2 = Vector2.ZERO) -> void:
	if absf(normal_parede.x) < 0.5:
		normal_parede = _obter_normal_parede_proxima()
	if absf(normal_parede.x) < 0.5:
		return
	var direcao: float = signf(normal_parede.x)
	if _tempo_animacao_rebote > 0.0 and direcao == _direcao_impulso_pulo_parede:
		return

	_deslizando_parede = false
	_normal_parede_deslize = Vector2.ZERO
	_direcao_impulso_pulo_parede = direcao
	_direcao_olhar = _direcao_impulso_pulo_parede
	var eixo: float = Input.get_axis("mover_esquerda", "mover_direita")
	_seta_parede_anterior = signf(eixo) if signf(eixo) == -_direcao_impulso_pulo_parede else 0.0
	_tempo_impulso_pulo_parede = duracao_impulso_pulo_parede
	_tempo_animacao_rebote = DURACAO_ANIMACAO_REBOTE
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
	print("Combo leve: golpe ", _combo_leve)
	var animacao: StringName = ANIMACOES_COMBO[_combo_leve - 1]
	var fases: Vector2i = QUADROS_ATAQUE[animacao]
	var total: int = visual.sprite_frames.get_frame_count(animacao)
	var fps: float = visual.sprite_frames.get_animation_speed(animacao)
	var duracoes: Vector3 = Vector3(
		_duracao_quadros(animacao, 0, fases.x),
		_duracao_quadros(animacao, fases.x, fases.y),
		_duracao_quadros(animacao, fases.y, total)
	) / fps
	_preparar_golpe(animacao, duracoes, Vector2(60, 38), Vector2(35, 0))


func _iniciar_proximo_golpe_leve() -> void:
	_combo_leve += 1
	_proximo_golpe_enfileirado = false
	_iniciar_golpe_leve()


func _iniciar_ataque_pesado() -> void:
	_tipo_ataque = TipoAtaque.PESADO
	print("Ataque pesado iniciado")
	var duracoes: Vector3 = Vector3(duracao_inicio_pesado, duracao_ativo_pesado, duracao_recuperacao_pesado)
	_preparar_golpe(&"ataque_pesado", duracoes, Vector2(74, 46), Vector2(42, 1))


func _preparar_golpe(animacao: StringName, duracoes: Vector3, tamanho: Vector2, centro: Vector2) -> void:
	_animacao_ataque = animacao
	_duracoes_golpe = duracoes
	_direcao_ataque = _direcao_olhar
	_alvos_atingidos.clear()
	_forma_hitbox.size = tamanho
	hitbox.position = Vector2(centro.x * _direcao_ataque, centro.y)
	_mudar_fase_ataque(FaseAtaque.INICIO)


func _encerrar_ataque() -> void:
	_tipo_ataque = TipoAtaque.NENHUM
	_combo_leve = 0
	_proximo_golpe_enfileirado = false
	_mudar_fase_ataque(FaseAtaque.NENHUMA)


func _processar_fase_ataque(delta: float) -> void:
	if _fase_ataque == FaseAtaque.NENHUMA:
		return

	var ritmo: float = 1.0
	if _tipo_ataque == TipoAtaque.LEVE:
		if _fase_ataque == FaseAtaque.RECUPERACAO and _proximo_golpe_enfileirado:
			ritmo = RITMO_RECUPERACAO_ENCADEADA
		elif _fase_ataque == FaseAtaque.INICIO:
			ritmo = RITMO_PREPARACAO_PRIMEIRO_GOLPE if _combo_leve == 1 else RITMO_PREPARACAO_ENCADEADA

	var passo: float = delta * ritmo
	if ritmo > 1.0:
		# Limita o avanço a um quadro base da folha por atualização de física.
		passo = minf(passo, 1.0 / visual.sprite_frames.get_animation_speed(_animacao_ataque))

	_tempo_fase_ataque -= passo
	if _tempo_fase_ataque > 0.0:
		return

	match _fase_ataque:
		FaseAtaque.INICIO:
			_mudar_fase_ataque(FaseAtaque.ATIVO)
		FaseAtaque.ATIVO:
			_mudar_fase_ataque(FaseAtaque.RECUPERACAO)
		FaseAtaque.RECUPERACAO:
			if _proximo_golpe_enfileirado:
				_iniciar_proximo_golpe_leve()
			else:
				_encerrar_ataque()


func _mudar_fase_ataque(nova_fase: int) -> void:
	_fase_ataque = nova_fase
	_tempo_fase_ataque = 0.0
	if nova_fase != FaseAtaque.NENHUMA:
		_tempo_fase_ataque = maxf(_duracoes_golpe[nova_fase - 1], 0.001)
	hitbox.set_deferred("monitoring", nova_fase == FaseAtaque.ATIVO)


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
		var pesado: bool = _tipo_ataque == TipoAtaque.PESADO
		var dano_aplicado: float = dano_ataque_pesado if pesado else dano_ataque
		var impacto_poise: float = impacto_poise_ataque_pesado if pesado else impacto_poise_ataque
		var forca_empurrao: float = forca_empurrao_ataque_pesado if pesado else forca_empurrao_ataque
		alvo.call("receber_dano", dano_aplicado, impacto_poise, global_position, forca_empurrao)


func obter_vida_atual() -> float:
	return _vida_atual
