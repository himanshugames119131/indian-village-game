extends CharacterBody3D

const SPEED := 5.0

var hud
var model := Node3D.new()
var pivot := Node3D.new()
var arm := SpringArm3D.new()

func _ready() -> void:
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.8
	col.shape = shape
	col.position.y = 0.9
	add_child(col)

	add_child(model)
	_part(Vector3(0.6, 0.8, 0.35), Vector3(0, 1.1, 0), Color("1c7ed6"))   # kurta
	_part(Vector3(0.2, 0.7, 0.25), Vector3(-0.17, 0.35, 0), Color("eeeeee")) # legs
	_part(Vector3(0.2, 0.7, 0.25), Vector3(0.17, 0.35, 0), Color("eeeeee"))
	_part(Vector3(0.4, 0.4, 0.4), Vector3(0, 1.72, 0), Color("c68642"))   # head
	_part(Vector3(0.44, 0.14, 0.44), Vector3(0, 1.97, 0), Color("222222")) # hair

	pivot.position.y = 1.6
	add_child(pivot)
	arm.spring_length = 6.0
	arm.rotation.x = -0.35
	arm.add_excluded_object(get_rid())
	pivot.add_child(arm)
	var camera := Camera3D.new()
	camera.current = true
	arm.add_child(camera)
	hud.look.connect(_on_look)

func _part(size: Vector3, pos: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material = mat
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	model.add_child(node)

func _on_look(relative: Vector2) -> void:
	pivot.rotation.y -= relative.x * 0.005
	arm.rotation.x = clamp(arm.rotation.x - relative.y * 0.004, -1.2, 0.1)

func _physics_process(delta: float) -> void:
	var input: Vector2 = hud.move
	# Keyboard controls for testing on a computer
	if Input.is_physical_key_pressed(KEY_W): input.y -= 1
	if Input.is_physical_key_pressed(KEY_S): input.y += 1
	if Input.is_physical_key_pressed(KEY_A): input.x -= 1
	if Input.is_physical_key_pressed(KEY_D): input.x += 1
	input = input.limit_length(1.0)

	var direction := Vector3(input.x, 0, input.y).rotated(Vector3.UP, pivot.rotation.y)
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	if direction.length() > 0.1:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-direction.x, -direction.z), 10.0 * delta)
	move_and_slide()
