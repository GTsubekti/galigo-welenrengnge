extends Node3D

const RUAS := 14

var bos
var data := {}
var umur := 0.0
var hp_lama := 100
var cincin_inti: Node3D = null
var kilat := ColorRect.new()

func _ready():
	for a in bos.daftar:
		a.get_child(0).visible = false
		var kayu := bahan(Color(0.25, 0.14, 0.08), 0.0)
		var urat := bahan(Color.GOLD, 2.5)
		var ruas := []
		for i in RUAS:
			var r := lerpf(0.6, 0.08, float(i) / RUAS)
			var m := silinder(a, r, r * 0.85, 0.75, kayu)
			var garis := BoxMesh.new()
			garis.size = Vector3(0.07, 0.7, 0.07)
			pasang(m, garis, urat).position.z = -r
			if i % 3 == 1:
				var duri := silinder(m, r * 0.35, 0.0, 0.8, kayu)
				duri.position = Vector3(r if i % 2 == 0 else -r, 0, -r * 0.5)
				duri.rotation.z = -0.9 if i % 2 == 0 else 0.9
			ruas.append(m)
		data[a] = {"ruas": ruas, "kayu": kayu, "urat": urat, "status": "diam"}

	var layar := CanvasLayer.new()
	kilat.color = Color(1, 1, 1, 0)
	kilat.size = get_viewport().get_visible_rect().size
	kilat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layar.add_child(kilat)
	add_child(layar)
	bos.pedang.get_child(0).material_override = bahan(Color(0.7, 0.85, 1.0), 3.0)

func bahan(warna: Color, nyala: float) -> StandardMaterial3D:
	var b := StandardMaterial3D.new()
	b.albedo_color = warna
	if nyala > 0.0:
		b.emission_enabled = true
		b.emission = warna
		b.emission_energy_multiplier = nyala
	return b

func pasang(induk, mesh, b) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = b
	induk.add_child(m)
	return m

func silinder(induk, bawah, atas, tinggi, b) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bawah
	mesh.top_radius = atas
	mesh.height = tinggi
	return pasang(induk, mesh, b)

func titik(i: int, liar: float) -> Vector3:
	var t := float(i) / RUAS
	var x := sin(umur * 3.0 - i * 0.7) * liar * t
	var y := 0.5 + absf(sin(umur * 2.0 - i * 0.5)) * liar * t
	return Vector3(x, y, t * 9.0)

func _process(delta):
	umur += delta
	for a in data:
		var d: Dictionary = data[a]
		var liar := 0.6 if a.status == "diam" else 0.15
		for i in RUAS:
			var awal := titik(i, liar)
			var akhir := titik(i + 1, liar)
			var m: MeshInstance3D = d.ruas[i]
			m.position = (awal + akhir) / 2.0
			m.quaternion = Quaternion(Vector3.UP, (akhir - awal).normalized())

		var warna := Color(1.0, 0.7, 0.15)
		if a.status == "ancang":
			warna = Color(1.0, 0.95, 0.1) if a.jenis == "sapu" else Color(0.7, 0.15, 1.0)
		elif a.status == "sapu" or a.status == "hantam":
			warna = Color(1.0, 0.1, 0.05)
		elif a.status == "tersangkut":
			warna = Color(0.1, 0.6, 1.0)
		d.urat.albedo_color = warna
		d.urat.emission = warna
		d.kayu.albedo_color = Color.WHITE if a.kedip > 0.0 else Color(0.25, 0.14, 0.08)

		if d.status == "hantam" and a.status != "hantam":
			ledakan(a)
			if a.status == "tersangkut":
				parry()
		d.status = a.status

	if bos.hp_player < hp_lama:
		kedipkan(Color(1, 0, 0, 0.4))
	hp_lama = bos.hp_player
	jejak_pedang()
	hias_inti(delta)

func ledakan(a):
	bos.getar = 0.4
	for jauh in [3.0, 5.5, 8.0]:
		var p := CPUParticles3D.new()
		var batu := BoxMesh.new()
		batu.size = Vector3.ONE * 0.2
		batu.material = bahan(Color(0.5, 0.35, 0.2), 0.6)
		p.mesh = batu
		p.amount = 25
		p.one_shot = true
		p.explosiveness = 1.0
		p.direction = Vector3.UP
		p.spread = 60.0
		p.initial_velocity_min = 3.0
		p.initial_velocity_max = 8.0
		add_child(p)
		p.global_position = a.to_global(Vector3(0, 0.1, jauh))
		p.finished.connect(p.queue_free)

func parry():
	kedipkan(Color(1, 1, 1, 0.7))
	Engine.time_scale = 0.25
	await get_tree().create_timer(0.5, true, false, true).timeout
	Engine.time_scale = 1.0

func kedipkan(warna: Color):
	kilat.color = warna
	create_tween().tween_property(kilat, "color:a", 0.0, 0.3)

func jejak_pedang():
	if absf(bos.pedang.rotation.y) < 0.1:
		return
	var bilah: MeshInstance3D = bos.pedang.get_child(0)
	var b := bahan(Color(0.4, 0.7, 1.0, 0.6), 2.0)
	b.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var bayang := pasang(self, bilah.mesh, b)
	bayang.global_transform = bilah.global_transform
	create_tween().tween_property(b, "albedo_color:a", 0.0, 0.15).finished.connect(bayang.queue_free)

func hias_inti(delta):
	if bos.inti == null:
		return
	if cincin_inti == null:
		cincin_inti = Node3D.new()
		bos.inti.add_child(cincin_inti)
		for i in 2:
			var cincin := TorusMesh.new()
			cincin.inner_radius = 1.8
			cincin.outer_radius = 1.9
			pasang(cincin_inti, cincin, bahan(Color.GOLD, 3.0)).rotation.x = 1.0 - i * 2.0
	cincin_inti.rotation.y += delta * 2.0
