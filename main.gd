extends Node3D

const SEED_COST := 5
const CROP_PRICE := 15
const GROW_TIME := 10.0
const SHOP_POS := Vector3(8, 0, -3)
const PRADHAN_POS := Vector3(-8, 0, -3)

var money := 20
var crops := 0
var plots: Array = []
var hud
var player

func _ready() -> void:
	hud = preload("res://hud.gd").new()
	add_child(hud)
	_build_world()
	player = preload("res://player.gd").new()
	player.hud = hud
	player.position = Vector3(0, 0.1, 4)
	add_child(player)
	hud.action.connect(_on_action)
	_update_stats()
	hud.say("Namaste! Go to the brown fields and press ACTION.")

func _build_world() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 40, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("9fd3f5")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8a8a8a")
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	box(Vector3(60, 1, 60), Vector3(0, -0.5, 0), Color("6da34d"), true)
	box(Vector3(60, 0.04, 4), Vector3(0, 0.02, 0), Color("b08d62"))

	for x in [-14, -5, 5, 14]:
		_house(Vector3(x, 0, -10))
	for i in range(-25, 26, 7):
		_tree(Vector3(i, 0, -18))
		_tree(Vector3(i, 0, 20))
	# Invisible walls so the player cannot fall off
	for s in [-1, 1]:
		_wall(Vector3(1, 4, 60), Vector3(30 * s, 2, 0))
		_wall(Vector3(60, 4, 1), Vector3(0, 2, 30 * s))

	for x in 3:
		for z in 2:
			var pos := Vector3(-3 + x * 3, 0, 7 + z * 3)
			box(Vector3(2.4, 0.1, 2.4), pos + Vector3(0, 0.05, 0), Color("6b4423"))
			var crop := box(Vector3(1.4, 1, 1.4), pos + Vector3(0, 0.6, 0), Color("3f8f29"))
			crop.visible = false
			plots.append({"pos": pos, "crop": crop, "state": 0, "time": 0.0})

	# Shop
	box(Vector3(3, 1, 1), SHOP_POS + Vector3(0, 0.5, -1), Color("8d5524"), true)
	box(Vector3(3.4, 0.2, 2.4), SHOP_POS + Vector3(0, 2.6, -1.4), Color("d9480f"))
	_person(SHOP_POS + Vector3(0, 0, -2), Color("2b8a3e"), "Shopkeeper")
	_label("SHOP", SHOP_POS + Vector3(0, 3.2, -1))
	_person(PRADHAN_POS, Color("f8f9fa"), "Pradhan")

func box(size: Vector3, pos: Vector3, color: Color, solid := false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := _mesh(mesh, pos, color)
	if solid:
		_wall(size, pos)
	return node

func _mesh(mesh: PrimitiveMesh, pos: Vector3, color: Color) -> MeshInstance3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material = mat
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	add_child(node)
	return node

func _wall(size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	body.position = pos
	add_child(body)

func _house(pos: Vector3) -> void:
	box(Vector3(5, 3, 4), pos + Vector3(0, 1.5, 0), Color("e8c39e"), true)
	var roof := PrismMesh.new()
	roof.size = Vector3(5.6, 1.6, 4.6)
	_mesh(roof, pos + Vector3(0, 3.8, 0), Color("a63d2f"))
	box(Vector3(1.1, 2, 0.1), pos + Vector3(0, 1, 2.05), Color("5c3a21"))

func _tree(pos: Vector3) -> void:
	box(Vector3(0.5, 2.5, 0.5), pos + Vector3(0, 1.25, 0), Color("6f4e37"), true)
	var leaves := SphereMesh.new()
	leaves.radius = 1.6
	leaves.height = 3.2
	_mesh(leaves, pos + Vector3(0, 3.5, 0), Color("2f7d32"))

func _person(pos: Vector3, color: Color, title: String) -> void:
	var body := CapsuleMesh.new()
	body.radius = 0.35
	body.height = 1.4
	_mesh(body, pos + Vector3(0, 0.7, 0), color)
	var head := SphereMesh.new()
	head.radius = 0.25
	head.height = 0.5
	_mesh(head, pos + Vector3(0, 1.65, 0), Color("c68642"))
	_wall(Vector3(0.7, 1.8, 0.7), pos + Vector3(0, 0.9, 0))
	_label(title, pos + Vector3(0, 2.3, 0))

func _label(text: String, pos: Vector3) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 64
	label.outline_size = 12
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = pos
	add_child(label)

func _process(delta: float) -> void:
	for plot in plots:
		if plot.state == 1:
			plot.time += delta
			var growth: float = min(plot.time / GROW_TIME, 1.0)
			plot.crop.scale.y = max(growth, 0.1)
			plot.crop.position.y = 0.1 + plot.crop.scale.y * 0.5
			if growth >= 1.0:
				plot.state = 2
				plot.crop.mesh.material.albedo_color = Color("e0b020")

func _near(pos: Vector3, distance: float) -> bool:
	return Vector2(player.position.x - pos.x, player.position.z - pos.z).length() < distance

func _on_action() -> void:
	if _near(SHOP_POS, 2.5):
		if crops == 0:
			hud.say("Shopkeeper: Bring me crops to sell!")
		else:
			var earned := crops * CROP_PRICE
			money += earned
			crops = 0
			hud.say("Sold your crops for Rs %d" % earned)
	elif _near(PRADHAN_POS, 2.5):
		hud.say("Pradhan: Work hard. Our village needs you!")
	else:
		for plot in plots:
			if _near(plot.pos, 1.5):
				_use_plot(plot)
				break
	_update_stats()

func _use_plot(plot: Dictionary) -> void:
	if plot.state == 0:
		if money < SEED_COST:
			hud.say("Not enough money. Sell some crops first.")
			return
		money -= SEED_COST
		plot.state = 1
		plot.time = 0.0
		plot.crop.visible = true
		plot.crop.mesh.material.albedo_color = Color("3f8f29")
		hud.say("Seeds planted!")
	elif plot.state == 1:
		hud.say("Still growing...")
	else:
		plot.state = 0
		plot.crop.visible = false
		crops += 1
		hud.say("Harvested 1 crop. Sell it at the shop.")

func _update_stats() -> void:
	hud.stats.text = "Money: Rs %d    Crops: %d" % [money, crops]
