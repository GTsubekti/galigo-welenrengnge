extends Node3D

var bos
var hp := 150
var status := "diam"
var kedip := 0.0
var umur := 0.0
var cincin := []
var tanda: MeshInstance3D = null
var hitung := 0.0
var bola: MeshInstance3D
var bahan: StandardMaterial3D = bahan_polos(Color.GOLD)

func _ready():
	var mesh := SphereMesh.new()
	mesh.radius = 1.2
	mesh.height = 2.4
	bola = buat(mesh, bahan)

func bahan_polos(warna):
	var b := StandardMaterial3D.new()
	b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	b.albedo_color = warna
	return b

func buat(mesh, b):
	var m := MeshInstance3D.new()
	mesh.material = b
	m.mesh = mesh
	add_child(m)
	return m

func jarak(titik: Vector3) -> float:
	return Vector2(titik.x - global_position.x, titik.z - global_position.z).length() - 1.2

func titik_dekat(titik: Vector3) -> Vector3:
	return global_position + (titik - global_position).normalized() * 1.2

func kena():
	hp -= 10
	kedip = 0.1
	if hp <= 0:
		var pecah := create_tween()
		pecah.tween_property(self, "scale", Vector3.ONE * 0.01, 1.5)
		pecah.tween_callback(hide)

func serang():
	status = "sibuk"
	if randf() < 0.5:
		tambah_cincin(0.0)
		if hp <= 75:
			tambah_cincin(-8.0)
	else:
		var mesh := CylinderMesh.new()
		mesh.top_radius = 1.5
		mesh.bottom_radius = 1.5
		mesh.height = 0.05
		tanda = buat(mesh, bahan_polos(Color.RED))
		var p: Vector3 = bos.player.global_position
		tanda.global_position = Vector3(p.x, 0.05, p.z)
		hitung = 0.9

func tambah_cincin(mulai):
	var mesh := TorusMesh.new()
	mesh.inner_radius = 0.95
	mesh.outer_radius = 1.05
	var node = buat(mesh, bahan_polos(Color(1.0, 0.6, 0.1)))
	node.position.y = -1.2
	node.visible = false
	cincin.append({"node": node, "r": mulai, "kena": false})

func _process(delta):
	umur += delta
	kedip -= delta
	var warna := Color(1.0, 0.75, 0.2).lerp(Color(0.2, 0.4, 1.0), (sin(umur * 3.0) + 1.0) / 2.0)
	bahan.albedo_color = Color.WHITE if kedip > 0.0 else warna
	bola.scale = Vector3.ONE * (1.0 + 0.08 * sin(umur * 6.0))

func _physics_process(delta):
	if hp <= 0:
		return
	var p: Vector3 = bos.player.global_position
	var aman: bool = bos.player.dodge_sisa > 0.0
	var d := Vector2(p.x - global_position.x, p.z - global_position.z).length()

	for c in cincin.duplicate():
		c.r += 11.0 * delta
		if c.r <= 0.1:
			continue
		c.node.visible = true
		c.node.scale = Vector3(c.r, 8.0, c.r)
		if not c.kena and not aman and absf(d - c.r) < 0.6 and p.y < 0.7:
			c.kena = true
			bos.player_kena(15)
		if c.r > 25.0:
			c.node.queue_free()
			cincin.erase(c)

	if tanda != null:
		hitung -= delta
		if hitung <= 0.0:
			var t := tanda.global_position
			var mesh := BoxMesh.new()
			mesh.size = Vector3(0.8, 4.0, 0.8)
			var tiang = buat(mesh, bahan_polos(Color(0.35, 0.2, 0.1)))
			tiang.global_position = Vector3(t.x, 2.0, t.z)
			create_tween().tween_interval(0.4).finished.connect(tiang.queue_free)
			if not aman and Vector2(p.x - t.x, p.z - t.z).length() < 1.5 and p.y < 2.0:
				bos.player_kena(25)
			tanda.queue_free()
			tanda = null

	if cincin.is_empty() and tanda == null:
		status = "diam"
