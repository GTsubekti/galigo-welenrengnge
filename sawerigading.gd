extends Node3D

var bos
var tubuh := Node3D.new()
var kaki := []
var lengan := []
var jubah := []
var fase := 0.0
var umur := 0.0

var kulit := bahan(Color(0.65, 0.42, 0.28))
var baju := bahan(Color(0.08, 0.12, 0.35))
var sarung := bahan(Color(0.55, 0.05, 0.1))
var emas := bahan(Color(1.0, 0.7, 0.2), 0.8)
var hitam := bahan(Color(0.03, 0.02, 0.03))
var merah := bahan(Color(0.7, 0.1, 0.08), 0.25)

func _ready():
	var model = bos.player.model
	for anak in model.get_children():
		if anak is MeshInstance3D:
			anak.visible = false
	model.add_child(tubuh)

	for sisi in [-1.0, 1.0]:
		var pinggul := sendi(tubuh, Vector3(sisi * 0.15, 0.95, 0))
		batang(pinggul, Vector3.ZERO, Vector3(0, -0.45, 0), 0.13, 0.1, hitam)
		batang(pinggul, Vector3(0, -0.45, 0), Vector3(0, -0.88, 0), 0.1, 0.07, kulit)
		kotak(pinggul, Vector3(0.16, 0.08, 0.28), Vector3(0, -0.9, -0.06), emas)
		kaki.append(pinggul)

	batang(tubuh, Vector3(0, 0.55, 0), Vector3(0, 1.05, 0), 0.36, 0.25, sarung)
	for y in [0.6, 0.72, 0.9]:
		var r := lerpf(0.36, 0.25, (y - 0.55) / 0.5) + 0.01
		batang(tubuh, Vector3(0, y, 0), Vector3(0, y + 0.025, 0), r, r, emas)
	batang(tubuh, Vector3(0, 1.02, 0), Vector3(0, 1.6, 0), 0.22, 0.33, baju)
	batang(tubuh, Vector3(0, 1.0, 0), Vector3(0, 1.1, 0), 0.27, 0.27, emas)
	batang(tubuh, Vector3(0, 1.55, 0), Vector3(0, 1.62, 0), 0.34, 0.2, emas)
	kotak(tubuh, Vector3(0.1, 0.4, 0.04), Vector3(0, 1.32, -0.29), emas)

	bulat(tubuh, 0.2, Vector3(0, 1.82, 0), kulit)
	bulat(tubuh, 0.21, Vector3(0, 1.88, 0.05), hitam)
	for x in [-0.07, 0.07]:
		bulat(tubuh, 0.025, Vector3(x, 1.83, -0.19), hitam)
	batang(tubuh, Vector3(0, 1.91, 0), Vector3(0, 2.01, 0), 0.215, 0.19, merah)
	batang(tubuh, Vector3(0, 1.91, 0), Vector3(0, 1.94, 0), 0.225, 0.225, emas)
	batang(tubuh, Vector3(0.05, 1.98, -0.12), Vector3(0.2, 2.3, -0.08), 0.09, 0.0, merah)

	for sisi in [-1.0, 1.0]:
		var bahu := sendi(tubuh, Vector3(sisi * 0.34, 1.52, 0))
		bulat(bahu, 0.13, Vector3.ZERO, emas)
		var siku := Vector3(sisi * 0.14, -0.22, 0.02)
		var tangan := Vector3(sisi * 0.26, -0.42, 0)
		batang(bahu, Vector3.ZERO, siku, 0.1, 0.08, baju)
		batang(bahu, siku, tangan, 0.075, 0.06, kulit)
		bulat(bahu, 0.08, tangan, kulit)
		lengan.append(bahu)

	var induk := sendi(tubuh, Vector3(0, 1.58, 0.25))
	for i in 4:
		kotak(induk, Vector3(0.55 + i * 0.09, 0.3, 0.03), Vector3(0, -0.15, 0), merah)
		kotak(induk, Vector3(0.55 + i * 0.09, 0.025, 0.04), Vector3(0, -0.28, 0), emas)
		jubah.append(induk)
		if i < 3:
			induk = sendi(induk, Vector3(0, -0.29, 0))

	batang(bos.pedang, Vector3(0, 0, 0.18), Vector3(0, 0, -0.05), 0.04, 0.04, emas)
	kotak(bos.pedang, Vector3(0.34, 0.07, 0.06), Vector3(0, 0, -0.08), emas)

	var lampu := OmniLight3D.new()
	lampu.position = Vector3(0.5, 2.2, 1.0)
	lampu.light_color = Color(1.0, 0.75, 0.5)
	lampu.omni_range = 3.5
	tubuh.add_child(lampu)

func bahan(warna: Color, nyala := 0.0) -> StandardMaterial3D:
	var b := StandardMaterial3D.new()
	b.albedo_color = warna
	if nyala > 0.0:
		b.emission_enabled = true
		b.emission = warna
		b.emission_energy_multiplier = nyala
	return b

func sendi(induk, posisi: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = posisi
	induk.add_child(n)
	return n

func pasang(induk, mesh, posisi: Vector3, b) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = b
	m.position = posisi
	induk.add_child(m)
	return m

func batang(induk, a: Vector3, b: Vector3, r1: float, r2: float, mat):
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = r1
	mesh.top_radius = r2
	mesh.height = a.distance_to(b)
	mesh.radial_segments = 10
	pasang(induk, mesh, (a + b) / 2.0, mat).quaternion = Quaternion(Vector3.UP, (b - a).normalized())

func bulat(induk, r: float, posisi: Vector3, mat):
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2.0
	pasang(induk, mesh, posisi, mat)

func kotak(induk, ukuran: Vector3, posisi: Vector3, mat):
	var mesh := BoxMesh.new()
	mesh.size = ukuran
	pasang(induk, mesh, posisi, mat)

func _process(delta):
	umur += delta
	var p = bos.player
	var laju := Vector2(p.velocity.x, p.velocity.z).length()
	var kuat := clampf(laju / 8.0, 0.0, 1.0)
	fase += delta * laju * 1.8
	var ayun := sin(fase) * kuat
	var di_udara: bool = not p.is_on_floor()

	kaki[0].rotation.x = 0.7 if di_udara else ayun * 0.9
	kaki[1].rotation.x = -0.3 if di_udara else -ayun * 0.9
	lengan[0].rotation.x = -ayun * 0.8
	lengan[1].rotation.y = bos.pedang.rotation.y * 0.6
	tubuh.rotation.x = -0.55 if p.dodge_sisa > 0.0 else -kuat * 0.15
	tubuh.position.y = absf(cos(fase)) * 0.06 * kuat + sin(umur * 2.0) * 0.012

	for i in jubah.size():
		var kibar := sin(umur * 6.0 - i) * (0.03 + kuat * 0.1)
		jubah[i].rotation.x = -(0.08 + kuat * 0.3) + kibar
