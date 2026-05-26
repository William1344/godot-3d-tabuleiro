extends AnimatableBody3D

@export var angulo_maximo := deg_to_rad(12.0)
@export var velocidade_inclinacao := 1.5
@export var velocidade_retorno := 1.2
@export var y_minimo := -2.0
@export var bolinha_path: NodePath

var _bolinha: RigidBody3D
var _terminado := false
var _rot_x := 0.0
var _rot_z := 0.0


func _ready() -> void:
	sync_to_physics = true
	_bolinha = get_node_or_null(bolinha_path) as RigidBody3D
	_rot_x = rotation.x
	_rot_z = rotation.z


func _physics_process(delta: float) -> void:
	if _terminado:
		return

	var alvo_x := 0.0
	var alvo_z := 0.0

	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		alvo_x = -angulo_maximo
	elif Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		alvo_x = angulo_maximo

	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		alvo_z = angulo_maximo
	elif Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		alvo_z = -angulo_maximo

	var vel_x := velocidade_inclinacao if absf(alvo_x) > 0.0 else velocidade_retorno
	var vel_z := velocidade_inclinacao if absf(alvo_z) > 0.0 else velocidade_retorno

	_rot_x = move_toward(_rot_x, alvo_x, vel_x * delta)
	_rot_z = move_toward(_rot_z, alvo_z, vel_z * delta)

	rotation = Vector3(_rot_x, 0.0, _rot_z)

	if _bolinha and _bolinha.global_position.y < y_minimo:
		_perdeu()


func _perdeu() -> void:
	_terminado = true
	print("Você perdeu! A bolinha caiu.")
	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()


func _on_buraco_body_entered(body: Node3D) -> void:
	if _terminado:
		return
	if body.name == "Bolinha":
		_terminado = true
		print("Você venceu! Alvo atingido.")
		await get_tree().create_timer(1.0).timeout
		get_tree().reload_current_scene()
