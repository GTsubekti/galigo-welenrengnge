extends Node3D

const WARNA := [Color(0.1, 0.9, 0.8), Color(0.25, 0.4, 1.0), Color(0.65, 0.25, 1.0), Color(1.0, 0.35, 0.7), Color(1.0, 0.75, 0.25)]

var daun := [[], [], [], [], []]
var kayu := bahan(Color(0.2, 0.13, 0.2), 0.0)
var kayu_hutan := bahan(Color(0.09, 0.08, 0.16), 0.0)

func _ready():
	for anak in get_parent().get_children():
		if anak.get_script() == preload("res://suasana.gd"):
			for m in anak.get_children():
				if m is MeshInstance3D and m.position.y > 0.0:
					m.visible = false
	pohon_dunia()
	for i in 55:
		var a := TAU * i / 55.0 + randf_range(-0.05, 0.05)
		var jauh := randf_range(23.0, 45.0)
		pohon_hutan(Vector3(sin(a) * jauh, 0, cos(a) * jauh), [0, 1, 2, 2, 3].pick_random())
	for i in 5:
		tanam_daun(i)

func bahan(warna: Color, nyala: float) -> StandardMaterial3D:
	var b := StandardMaterial3D.new()
	b.albedo_color = warna
	if nyala > 0.0:
		b.emission_enabled = true
		b.emission = warna
		b.emission_energy_multiplier = nyala
	return b

func dahan(a: Vector3, b: Vector3, r1: float, r2: float, mat):
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = r1
	mesh.top_radius = r2
	mesh.height = a.distance_to(b) * 1.08
	mesh.radial_segments = 10
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.position = (a + b) / 2.0
	m.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	add_child(m)

func pohon_dunia():
	var pusat := Vector3(0, 0, -12)
	dahan(pusat, pusat + Vector3(0, 14, 0), 2.1, 1.35, kayu)
	for s in 7: # batang pilin dan akar
		var lama := Vector3.ZERO
		for i in 18:
			var t := i / 17.0
			var sudut := TAU * s / 7.0 + t * 3.5
			var r := lerpf(2.2, 1.5, t) + pow(1.0 - t, 6.0) * 3.5
			var baru := pusat + Vector3(sin(sudut) * r, t * 13.0, cos(sudut) * r)
			if i > 0:
				dahan(lama, baru, lerpf(0.55, 0.2, t), lerpf(0.52, 0.18, t), kayu)
			lama = baru
	for i in 11: # cabang besar
		var a := TAU * i / 11.0
		var pangkal := pusat + Vector3(0, randf_range(8.0, 13.0), 0)
		var siku := pangkal + Vector3(sin(a) * 4.0, randf_range(1.5, 3.0), cos(a) * 4.0)
		var ujung := siku + Vector3(sin(a + 0.4) * 4.0, randf_range(-0.5, 2.0), cos(a + 0.4) * 4.0)
		dahan(pangkal, siku, 0.6, 0.35, kayu)
		dahan(siku, ujung, 0.35, 0.08, kayu)
		var warna: int = [0, 0, 1, 4].pick_random()
		rimbun(ujung, 2.6, 300, warna)
		rimbun(siku + Vector3(0, 1.5, 0), 2.0, 180, warna)
		for j in 4:
			sulur(siku.lerp(ujung, j / 3.0), randf_range(2.0, 6.0), warna)
	rimbun(pusat + Vector3(0, 16, 0), 4.5, 600, 0)

func pohon_hutan(dasar: Vector3, warna: int):
	var tinggi := randf_range(7.0, 13.0)
	var tengah := dasar + Vector3(randf_range(-1.5, 1.5), tinggi * 0.5, randf_range(-1.5, 1.5))
	var puncak := dasar + Vector3(randf_range(-1.0, 1.0), tinggi, randf_range(-1.0, 1.0))
	dahan(dasar, tengah, 0.7, 0.35, kayu_hutan)
	dahan(tengah, puncak, 0.35, 0.1, kayu_hutan)
	rimbun(puncak, randf_range(2.0, 3.2), 140, warna)
	for i in 3:
		sulur(puncak + Vector3(randf_range(-2, 2), -0.5, randf_range(-2, 2)), randf_range(1.5, 4.0), warna)

func rimbun(pusat: Vector3, jari: float, jumlah: int, warna: int):
	for i in jumlah:
		var arah := Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized()
		var geser := arah * jari * sqrt(randf())
		geser.y *= 0.5
		var putar := Basis.from_euler(Vector3(randf() * TAU, randf() * TAU, randf() * TAU))
		daun[warna].append(Transform3D(putar, pusat + geser))

func sulur(atas: Vector3, panjang: float, warna: int):
	var bawah := atas - Vector3(0, panjang, 0)
	dahan(bawah, atas, 0.015, 0.02, kayu_hutan)
	var n := int(panjang * 4)
	for i in n:
		daun[warna].append(Transform3D(Basis(), atas.lerp(bawah, float(i) / n)))

func tanam_daun(i: int):
	var mesh := SphereMesh.new()
	mesh.radius = 0.09
	mesh.height = 0.42
	mesh.radial_segments = 4
	mesh.rings = 1
	mesh.material = bahan(WARNA[i] * 0.6, 1.1)
	var banyak := MultiMesh.new()
	banyak.transform_format = MultiMesh.TRANSFORM_3D
	banyak.mesh = mesh
	banyak.instance_count = daun[i].size()
	for n in daun[i].size():
		banyak.set_instance_transform(n, daun[i][n])
	var m := MultiMeshInstance3D.new()
	m.multimesh = banyak
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
