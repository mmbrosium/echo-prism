extends Node2D
## Rastro (smear) do golpe de espada: uma meia-lua dourada que acompanha
## a lâmina — fina onde o golpe começou, grossa onde a lâmina está.
## O player atualiza `to_angle` durante o golpe e chama fade() no fim.

@export var inner_radius := 10.0
@export var outer_radius := 37.0
@export var color := Color("#f2d95a")
@export var edge_color := Color("#fff6c2")

var from_angle := 0.0
var to_angle := 0.0:
	set(value):
		to_angle = value
		queue_redraw()

var _fade_tween: Tween


func _ready() -> void:
	# Mistura "somar": o rastro clareia o que está atrás, como luz (efeito neon).
	var glow := CanvasItemMaterial.new()
	glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = glow


func start(angle: float) -> void:
	if _fade_tween:
		_fade_tween.kill()
	from_angle = angle
	to_angle = angle
	modulate.a = 1.0
	visible = true


func fade(duration := 0.1) -> void:
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "modulate:a", 0.0, duration)
	_fade_tween.tween_callback(hide)


func _draw() -> void:
	var sweep := to_angle - from_angle
	if absf(sweep) < 0.01:
		return
	var steps := 12
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in steps + 1:
		var t := float(i) / steps
		var angle := from_angle + sweep * t
		outer.append(Vector2.from_angle(angle) * outer_radius)
		# t=0 (começo do golpe): quase sem espessura; t=1 (lâmina): grosso.
		inner.append(Vector2.from_angle(angle) * lerpf(outer_radius - 1.5, inner_radius, t))
	var shape := outer.duplicate()
	inner.reverse()
	shape.append_array(inner)
	var fill := color
	fill.a = 0.8
	draw_colored_polygon(shape, fill)
	draw_polyline(outer, edge_color, 1.0)
