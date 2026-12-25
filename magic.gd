extends Node3D

const ISI_MANA := 2.0
const DAMAGE_MAGIC := 60
const DAMAGE_BOLA := 8
const RADIUS_AMAN := 11.0 # sebesar lingkaran emas
const KECEPATAN_BOLA := 24.0 # makin besar makin susah
const PREDIKSI := 0.8 # 0 = bidik posisi lu, 1 = bidik arah gerak lu

var bos
var mana := 0.0
var jeda_bola := 1.0
var bola_pohon := []
var teks := Label.new()
var balok := ProgressBar.new()

func _ready():
	rakit_bessing()
	var layar := CanvasLayer.new()
	teks.position = Vector2(20, 100)
	teks.add_theme_font_size_override("font_size", 22)
	balok.position = Vector2(20, 132)
	balok.size = Vector2(260, 16)
	balok.show_percentage = false
	balok.modulate = Color(1.0, 0.8, 0.3)
	layar.add_child(teks)
	layar.add_child(balok)
	add_child(layar)

func bahan(warna: Color, nyala := 0.0, logam := 0.0) -> StandardMaterial3D:
	var b := StandardMaterial3D.new()
	b.albedo_color = warna
	b.metallic = logam
	b.roughness = 0.3
	if nyala > 0.0:
		b.emission_enabled = true
		b.emission = warna
		b.emission_energy_multiplier = nyala
	return b

func bentuk(induk, bawah: float, atas: float, panjang: float, z: float, mat) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bawah
	mesh.top_radius = atas
	mesh.height = panjang
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.position.z = z
	m.rotation.x = -PI / 2
	induk.add_child(m)
	return m

func rakit_bessing():
	for anak in bos.pedang.get_children():
		anak.visible = false
	var baja := bahan(Color(0.75, 0.82, 0.9), 0.35, 0.8)
	var emas := bahan(Color(1.0, 0.7, 0.2), 0.6, 0.7)
	var kayu := bahan(Color(0.2, 0.09, 0.04))

	var mata: MeshInstance3D = bos.pedang.get_child(0) # mata tombak
	var daun := CylinderMesh.new()
	daun.bottom_radius = 0.11
	daun.top_radius = 0.0
	daun.height = 0.6
	daun.radial_segments = 4
	mata.mesh = daun
	mata.material_override = baja
	mata.position = Vector3(0, 0, -1.95)
	mata.rotation.x = -PI / 2
	mata.scale = Vector3(1.0, 1.0, 0.25)
	mata.visible = true

	bentuk(bos.pedang, 0.035, 0.035, 2.4, -0.45, kayu)
	bentuk(bos.pedang, 0.03, 0.09, 0.2, -1.57, baja)
	for z in [-1.47, -1.38, -0.2, 0.15, 0.72]:
		bentuk(bos.pedang, 0.05, 0.05, 0.05, z, emas)
	bentuk(bos.pedang, 0.04, 0.13, 0.28, -1.28, bahan(Color(0.8, 0.05, 0.05), 0.4))

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_Q:
		lepas_magic()

func lepas_magic():
	if mana < 100.0 or bos.hidup().is_empty():
		return
	var posisi: Vector3 = bos.player.global_position
	var sasaran = null
	for a in bos.hidup():
		if sasaran == null or a.jarak(posisi) < sasaran.jarak(posisi):
			sasaran = a
	mana = 0.0

	var emas := bola(0.45, Color(1.0, 0.75, 0.2))
	var biru := bola(0.25, Color(0.2, 0.5, 1.0))
	biru.reparent(emas)
	biru.position = Vector3(0.6, 0, 0)
	emas.global_position = posisi + Vector3(0, 1.6, 0)
	var tujuan: Vector3 = sasaran.titik_dekat(posisi)
	var terbang := create_tween()
	terbang.tween_property(emas, "global_position", tujuan, 0.45)
	terbang.parallel().tween_property(emas, "rotation:y", TAU * 3.0, 0.45)
	await terbang.finished
	emas.queue_free()
	if sasaran.hp > 0:
		sasaran.hp -= DAMAGE_MAGIC - 10
		sasaran.kena()
		bos.tulis()
	bos.getar = 0.6
	for i in 4:
		bos.percik(tujuan, Color(1.0, 0.8, 0.3))
		bos.percik(tujuan, Color(0.2, 0.4, 1.0))

func bola(jari: float, warna: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = jari
	mesh.height = jari * 2.0
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = bahan(warna, 4.0)
	add_child(m)
	return m

func _physics_process(delta):
	var penuh_sebelum := mana >= 100.0
	mana = minf(mana + ISI_MANA * delta, 100.0)
	balok.value = mana
	teks.text = "DARAH GANDA SIAP! [Q]" if mana >= 100.0 else "Mana: %d / 100" % int(mana)
	if mana >= 100.0 and not penuh_sebelum:
		bos.percik(bos.player.global_position + Vector3(0, 1.5, 0), Color(1.0, 0.8, 0.3))

	var p: Vector3 = bos.player.global_position
	var sisa: Array = bos.hidup()
	jeda_bola -= delta
	if jeda_bola <= 0.0 and not sisa.is_empty() and Vector2(p.x, p.z + 10.0).length() > RADIUS_AMAN:
		jeda_bola = 1.0
		tembak()

	for b in bola_pohon.duplicate():
		b.umur += delta
		if b.umur < 0.4: # mengumpul dulu di batang
			b.node.scale = Vector3.ONE * (b.umur / 0.4)
			continue
		if b.arah == Vector3.ZERO:
			var sasar := p + Vector3(0, 1.0, 0)
			var lama := sasar.distance_to(b.node.global_position) / KECEPATAN_BOLA
			var gerak: Vector3 = bos.player.velocity
			sasar += Vector3(gerak.x, 0, gerak.z) * lama * PREDIKSI
			b.arah = (sasar - b.node.global_position).normalized()
		b.node.global_position += b.arah * KECEPATAN_BOLA * delta
		var kena: bool = b.node.global_position.distance_to(p + Vector3(0, 1.0, 0)) < 0.8 and bos.player.dodge_sisa <= 0.0
		if kena:
			bos.player_kena(DAMAGE_BOLA)
		if kena or b.umur > 4.0 or b.node.global_position.y < 0.0 or sisa.is_empty():
			b.node.queue_free()
			bola_pohon.erase(b)

func tembak():
	var node := bola(0.35, Color(0.7, 0.15, 1.0))
	node.global_position = Vector3(randf_range(-2.5, 2.5), randf_range(4.0, 6.5), -9.3)
	node.scale = Vector3.ONE * 0.05
	bola_pohon.append({"node": node, "umur": 0.0, "arah": Vector3.ZERO})
