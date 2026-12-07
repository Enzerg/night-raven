extends Node2D

@onready var vekor: Node = $Vekor
@onready var controles: Label = $TutorialHUD/Instrucoes
@onready var fundo_clear: ColorRect = $TutorialHUD/FundoClear
@onready var texto_clear: Label = $TutorialHUD/CenarioClear

var _tutorial_concluido: bool = false


func _ready() -> void:
	vekor.connect("vida_atualizada", Callable(self, "_ao_atualizar_vida_vekor"))


func _ao_atualizar_vida_vekor(vida_atual: float, _vida_maxima: float) -> void:
	if vida_atual > 0.0 or _tutorial_concluido:
		return

	_tutorial_concluido = true
	controles.hide()
	fundo_clear.show()
	texto_clear.show()
	print("Tutorial concluído: CENARIO CLEAR")
