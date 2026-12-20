class_name Health
extends Node
## Componente de vida. Pendure num nó qualquer (inimigo, player, caixa...)
## e escute os signals: quem tem vida não precisa saber quem bateu.

## Avisado sempre que a vida muda (dano ou cura).
signal changed(current: int, maximum: int)
## Avisado uma vez, quando a vida chega a zero.
signal died

@export var max_health := 10

var current := 0


func _ready() -> void:
	current = max_health


func take_damage(amount: int) -> void:
	if current <= 0:
		return  # já morreu: ignora golpes extras no mesmo frame
	current = maxi(current - amount, 0)
	changed.emit(current, max_health)
	if current == 0:
		died.emit()


func reset() -> void:
	current = max_health
	changed.emit(current, max_health)


func is_dead() -> bool:
	return current <= 0
