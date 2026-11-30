extends StaticBody2D

@export var	 vida_maxima: float = 30.0

var vida_atual: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	vida_atual = vida_maxima
	print("Boneco de treino pronto. PV:", vida_atual)

func receber_dano(dano: float) -> void:
	vida_atual = maxf(vida_atual - dano, 0.0)
	print("Boneco recebeu " , dano, " de dano. PV restantes:", vida_atual)
