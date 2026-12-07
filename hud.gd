extends CanvasLayer

@onready var barra_vida_jogador: ProgressBar = $BarraVidaJogador
@onready var barra_vida_vekor: ProgressBar = $BarraVidaVekor
@onready var barra_poise_vekor: ProgressBar = $BarraPoiseVekor
@onready var texto_vida_jogador: Label = $TextoVidaJogador
@onready var texto_vida_vekor: Label = $TextoVidaVekor
@onready var texto_poise_vekor: Label = $TextoPoiseVekor

var _jogador: Node
var _vekor: Node


func _ready() -> void:
	_jogador = get_node("../Player")
	_vekor = get_node("../Vekor")

	_jogador.connect("vida_atualizada", Callable(self, "_atualizar_vida_jogador"))
	_vekor.connect("vida_atualizada", Callable(self, "_atualizar_vida_vekor"))
	_vekor.connect("poise_atualizado", Callable(self, "_atualizar_poise_vekor"))

	_atualizar_vida_jogador(_jogador.call("obter_vida_atual"), _jogador.get("vida_maxima"))
	_atualizar_vida_vekor(_vekor.call("obter_vida_atual"), _vekor.get("vida_maxima"))
	_atualizar_poise_vekor(_vekor.call("obter_poise_atual"), _vekor.get("poise_maximo"))


func _atualizar_vida_jogador(atual: float, maxima: float) -> void:
	barra_vida_jogador.max_value = maxima
	barra_vida_jogador.value = atual
	texto_vida_jogador.text = "VIDA: %d / %d" % [roundi(atual), roundi(maxima)]


func _atualizar_vida_vekor(atual: float, maxima: float) -> void:
	barra_vida_vekor.max_value = maxima
	barra_vida_vekor.value = atual
	texto_vida_vekor.text = "VEKOR: %d / %d" % [roundi(atual), roundi(maxima)]


func _atualizar_poise_vekor(atual: float, maximo: float) -> void:
	barra_poise_vekor.max_value = maximo
	barra_poise_vekor.value = atual
	texto_poise_vekor.text = "POISE: %d / %d" % [roundi(atual), roundi(maximo)]
