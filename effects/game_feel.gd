extends Node
## Autoload "GameFeel": efeitos de impacto que valem pro jogo todo.
## Qualquer script chama GameFeel.hit_stop(...) ou GameFeel.shake(...),
## sem precisar saber onde está a câmera.

## A câmera (shake_camera.gd) escuta este signal.
signal shake_requested(amount: float)

## Quão devagar o jogo fica durante o hit-stop (0 = parado de vez).
const HIT_STOP_TIME_SCALE := 0.05

var _hit_stop_until := 0.0  # em segundos reais (relógio do sistema)


func _ready() -> void:
	# ALWAYS: este nó continua rodando mesmo com o jogo pausado.
	process_mode = Node.PROCESS_MODE_ALWAYS


## Congela o jogo por `duration` segundos reais. Golpes seguidos não somam:
## vale o que terminar mais tarde.
func hit_stop(duration: float) -> void:
	if duration <= 0.0:
		return
	_hit_stop_until = maxf(_hit_stop_until, _now() + duration)
	Engine.time_scale = HIT_STOP_TIME_SCALE


func _process(_delta: float) -> void:
	# Confere no relógio de verdade (o delta aqui também está em câmera lenta).
	if Engine.time_scale < 1.0 and _now() >= _hit_stop_until:
		Engine.time_scale = 1.0


func _now() -> float:
	return Time.get_ticks_usec() / 1_000_000.0


func is_hit_stopped() -> bool:
	return Engine.time_scale < 1.0


## Tremida de tela. `amount` de 0 a 1 (0.3 = leve, 1 = terremoto).
func shake(amount: float) -> void:
	if amount > 0.0:
		shake_requested.emit(amount)
