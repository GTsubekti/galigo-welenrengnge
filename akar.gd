extends Node3D

const PANJANG := 9.0
const AYUN := 1.2
const JENDELA_PARRY := 0.25

var bos
var sudut := 0.0
var hp := 60
var status := "diam"
var jenis := "sapu"
var waktu := 0.0
var arah := 1.0
var sasaran := 0.0
var sudah_kena := false
var kedip := 0.0
var parry_sisa := 0.0
var parry_jeda := 0.0
var bahan := StandardMaterial3D.new()

func _ready():
	rotation.y = sudut
	var batang := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.8, 0.8, PANJANG)
	mesh.material = bahan
	batang.mesh = mesh
	batang.position = Vector3(0, 0.5, PANJANG / 2)
	add_child(batang)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_F and parry_jeda <= 0.0:
			parry_sisa = JENDELA_PARRY
			parry_jeda = 0.6

func serang():
	status = "ancang"
	waktu = 0.0
	sudah_kena = false
	jenis = "sapu" if randf() < 0.5 else "hantam"
	arah = 1.0 if randf() < 0.5 else -1.0
	var d: Vector3 = bos.player.global_position - global_position
	sasaran = atan2(d.x, d.z)

func ganti(baru):
	status = baru
	waktu = 0.0

func jarak(titik: Vector3) -> float:
	var p := to_local(titik)
	return Vector2(p.x, p.z - clampf(p.z, 0.0, PANJANG)).length()

func titik_dekat(titik: Vector3) -> Vector3:
	return to_global(Vector3(0, 0.8, clampf(to_local(titik).z, 0.0, PANJANG)))

func kena():
	hp -= 20 if status == "tersangkut" else 10
	kedip = 0.1
	if hp <= 0:
		var patah := create_tween()
		patah.tween_property(self, "scale", Vector3.ONE * 0.01, 0.8)
		patah.tween_callback(hide)

func _process(delta):
	kedip -= delta
	var warna := Color(0.35, 0.2, 0.1)
	if status == "ancang":
		warna = Color(1.0, 0.8, 0.0) if jenis == "sapu" else Color(0.7, 0.2, 0.9)
	elif status == "sapu" or status == "hantam":
		warna = Color(0.8, 0.1, 0.1)
	elif status == "tersangkut":
		warna = Color(0.2, 0.6, 1.0)
	bahan.albedo_color = Color.WHITE if kedip > 0.0 else warna

func _physics_process(delta):
	parry_sisa -= delta
	parry_jeda -= delta
	if hp <= 0:
		return
	waktu += delta

	if status == "diam":
		rotation.x = lerp_angle(rotation.x, 0.0, 5.0 * delta)
		rotation.y = lerp_angle(rotation.y, sudut, 5.0 * delta)
	elif status == "ancang":
		if jenis == "sapu":
			rotation.y = lerp_angle(rotation.y, sudut - AYUN * arah, 8.0 * delta)
		else:
			rotation.y = lerp_angle(rotation.y, sasaran, 8.0 * delta)
			rotation.x = lerp_angle(rotation.x, -0.9, 6.0 * delta)
		if waktu > 0.9:
			ganti(jenis)
	elif status == "sapu":
		rotation.y = sudut + arah * lerpf(-AYUN, AYUN, minf(waktu / 0.5, 1.0))
		var p := to_local(bos.player.global_position)
		if not sudah_kena and bos.player.dodge_sisa <= 0.0 and absf(p.x) < 0.9 and p.z > 0.0 and p.z < PANJANG and p.y < 0.9:
			sudah_kena = true
			bos.player_kena(20)
		if waktu > 0.5:
			ganti("diam")
	elif status == "hantam":
		rotation.x = lerpf(-0.9, 0.0, minf(waktu / 0.15, 1.0))
		if waktu >= 0.15:
			benturan()
	elif status == "tersangkut":
		if waktu > 2.0:
			ganti("diam")

func benturan():
	bos.getar = 0.3
	var posisi: Vector3 = bos.player.global_position
	if jarak(posisi) < 1.3 and bos.player.dodge_sisa <= 0.0:
		if parry_sisa > 0.0:
			bos.percik(titik_dekat(posisi), Color.WHITE)
			ganti("tersangkut")
			return
		bos.player_kena(25)
	ganti("diam")
