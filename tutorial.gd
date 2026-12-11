extends Node2D

@onready var vekor: Node = $Vekor
@onready var jogador: CharacterBody2D = $Player
@onready var zona_dica_pulo_parede: Area2D = $ZonaDicaPuloParede
@onready var controles: Label = $TutorialHUD/Instrucoes
@onready var dica_pulo_parede: Label = $TutorialHUD/DicaPuloParede
@onready var fundo_clear: ColorRect = $TutorialHUD/FundoClear
@onready var texto_clear: Label = $TutorialHUD/CenarioClear

var _tutorial_concluido: bool = false


func _ready() -> void:
	vekor.connect("vida_atualizada", Callable(self, "_ao_atualizar_vida_vekor"))
	zona_dica_pulo_parede.body_entered.connect(_ao_entrar_na_zona_pulo_parede)
	zona_dica_pulo_parede.body_exited.connect(_ao_sair_da_zona_pulo_parede)


func _ao_entrar_na_zona_pulo_parede(corpo: Node2D) -> void:
	if corpo == jogador and not _tutorial_concluido:
		dica_pulo_parede.show()


func _ao_sair_da_zona_pulo_parede(corpo: Node2D) -> void:
	if corpo == jogador:
		dica_pulo_parede.hide()


func _ao_atualizar_vida_vekor(vida_atual: float, _vida_maxima: float) -> void:
	if vida_atual > 0.0 or _tutorial_concluido:
		return

	_tutorial_concluido = true
	controles.hide()
	dica_pulo_parede.hide()
	fundo_clear.show()
	texto_clear.show()
	print("Tutorial concluído: CENARIO CLEAR")
