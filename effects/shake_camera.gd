extends Camera2D
## Câmera que treme. Usa a ideia de "trauma": cada impacto soma trauma
## (até 1), que vai baixando com o tempo. A tremida é trauma² — impactos
## pequenos quase não tremem, grandes tremem bastante.

@export var max_offset := 7.0  # px na tela interna (640x360)
@export var decay := 2.2  # trauma perdido por segundo
@export var noise_speed := 60.0

var _trauma := 0.0
var _time := 0.0
var _noise := FastNoiseLite.new()


func _ready() -> void:
	_noise.seed = randi()
	_noise.frequency = 0.5
	GameFeel.shake_requested.connect(add_trauma)


func add_trauma(amount: float) -> void:
	_trauma = minf(_trauma + amount, 1.0)


func _process(delta: float) -> void:
	# Durante o hit-stop o delta fica minúsculo; dividindo pelo time_scale
	# a tremida anda em tempo real e continua visível no "congelado".
	var real_delta := delta / maxf(Engine.time_scale, 0.001)
	_time += real_delta
	_trauma = maxf(_trauma - decay * real_delta, 0.0)
	var power := _trauma * _trauma
	offset = Vector2(
		_noise.get_noise_2d(_time * noise_speed, 0.0),
		_noise.get_noise_2d(0.0, _time * noise_speed)
	) * max_offset * power
