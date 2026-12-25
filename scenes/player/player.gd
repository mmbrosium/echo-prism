extends CharacterBody2D
## O personagem: anda em 8 direções, dá dash, mira no mouse,
## golpeia com a espada (botão direito) e atira (botão esquerdo).

const BULLET_SCENE := preload("res://scenes/bullet/bullet.tscn")

@export_group("Movimento")
@export var speed := 140.0

@export_group("Dash")
@export var dash_speed := 420.0
@export var dash_duration := 0.14
@export var dash_cooldown := 0.4

@export_group("Espada")
@export var sword_damage := 3
@export var sword_knockback := 260.0
@export var sword_cooldown := 0.3
## Quanto tempo o golpe fica "ligado" (e a lâmina varrendo o arco).
@export var sword_active_time := 0.12
## Abertura do arco do golpe, em graus.
@export var sword_arc := 120.0
## Congelada no acerto (hit-stop), em segundos.
@export var sword_hit_stop := 0.07
## Tremida de tela no acerto, de 0 a 1.
@export var sword_shake := 0.35

@export_group("Tiro")
@export var bullet_damage := 1
@export var bullet_speed := 360.0
@export var shoot_cooldown := 0.2
@export var bullet_shake := 0.12

var _dash_time_left := 0.0
var _dash_cooldown_left := 0.0
var _dash_direction := Vector2.RIGHT
var _last_move_direction := Vector2.RIGHT
var _afterimage_time_left := 0.0

var _sword_cooldown_left := 0.0
var _swinging := false
var _shoot_cooldown_left := 0.0

@onready var _body: Polygon2D = $Body
@onready var _shoulder: Node2D = $Shoulder
@onready var _blade: Node2D = $Shoulder/Blade
@onready var _blade_hitbox: Hitbox = $Shoulder/Blade/Hitbox
@onready var _trail: Node2D = $Shoulder/SlashTrail


func _ready() -> void:
	_blade.visible = false
	_blade_hitbox.damage = sword_damage
	_blade_hitbox.knockback = sword_knockback
	_blade_hitbox.hit_stop = sword_hit_stop
	_blade_hitbox.shake = sword_shake
	_trail.visible = false
	_blade_hitbox.set_active(false)


func _physics_process(delta: float) -> void:
	_tick_cooldowns(delta)

	var input_direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_direction != Vector2.ZERO:
		_last_move_direction = input_direction

	if Input.is_action_just_pressed("dash"):
		dash()

	if is_dashing():
		velocity = _dash_direction * dash_speed
		_spawn_afterimages(delta)
	else:
		velocity = input_direction * speed
	move_and_slide()

	var mouse := get_global_mouse_position()
	if not _swinging:
		_shoulder.look_at(mouse)
	if Input.is_action_pressed("shoot"):
		shoot(mouse)
	if Input.is_action_just_pressed("melee"):
		swing(mouse)


func _tick_cooldowns(delta: float) -> void:
	_dash_time_left = maxf(_dash_time_left - delta, 0.0)
	_dash_cooldown_left = maxf(_dash_cooldown_left - delta, 0.0)
	_sword_cooldown_left = maxf(_sword_cooldown_left - delta, 0.0)
	_shoot_cooldown_left = maxf(_shoot_cooldown_left - delta, 0.0)


# --- Dash --------------------------------------------------------------------

func is_dashing() -> bool:
	return _dash_time_left > 0.0


func dash() -> void:
	if is_dashing() or _dash_cooldown_left > 0.0:
		return
	_dash_direction = _last_move_direction.normalized()
	_dash_time_left = dash_duration
	_dash_cooldown_left = dash_duration + dash_cooldown
	_afterimage_time_left = 0.0


## Rastro do dash: cópias do corpo que vão sumindo.
func _spawn_afterimages(delta: float) -> void:
	_afterimage_time_left -= delta
	if _afterimage_time_left > 0.0:
		return
	_afterimage_time_left = 0.03
	var ghost := _body.duplicate() as Polygon2D
	get_parent().add_child(ghost)
	ghost.global_position = global_position
	ghost.z_index = z_index - 1
	ghost.modulate.a = 0.5
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.2)
	tween.tween_callback(ghost.queue_free)


# --- Espada ------------------------------------------------------------------

## Golpe em arco na direção de `target` (posição global).
func swing(target: Vector2) -> void:
	if _swinging or _sword_cooldown_left > 0.0:
		return
	_sword_cooldown_left = sword_cooldown
	_swinging = true
	_shoulder.look_at(target)

	var half_arc := deg_to_rad(sword_arc) / 2.0
	_blade.rotation = -half_arc
	_blade.visible = true
	_blade_hitbox.set_active(true)
	_trail.start(-half_arc)

	var tween := create_tween()
	tween.tween_method(_set_blade_angle, -half_arc, half_arc, sword_active_time) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(_end_swing)


## Chamado a cada frame do golpe: gira a lâmina e estica o rastro atrás dela.
func _set_blade_angle(angle: float) -> void:
	_blade.rotation = angle
	_trail.to_angle = angle


func _end_swing() -> void:
	_blade.visible = false
	_blade_hitbox.set_active(false)
	_trail.fade()
	_swinging = false


# --- Tiro --------------------------------------------------------------------

## Atira uma bala em direção a `target` (posição global).
func shoot(target: Vector2) -> void:
	if _shoot_cooldown_left > 0.0:
		return
	_shoot_cooldown_left = shoot_cooldown

	var direction := (target - _shoulder.global_position).normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	var bullet := BULLET_SCENE.instantiate()
	bullet.direction = direction
	bullet.speed = bullet_speed
	bullet.damage = bullet_damage
	bullet.shake = bullet_shake
	# A bala vai pro mundo (irmã do player), senão andaria junto com ele.
	get_parent().add_child(bullet)
	bullet.global_position = _shoulder.global_position + direction * 14.0
