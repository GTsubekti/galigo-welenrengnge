extends Node3D

const EMAS := Color(1.0, 0.75, 0.2)
const BIRU := Color(0.2, 0.5, 1.0)

var cahaya_emas := nyala(EMAS, 3.0)
var cahaya_biru := nyala(BIRU, 3.0)
var lingkaran := Node3D.new()
var umur := 0.0

func _ready():
	RenderingServer.set_default_clear_color.call_deferred(Color(0.03, 0.04, 0.11))

	for anak in get_parent().get_children():
		if anak is DirectionalLight3D:
			anak.light_color = Color(0.5, 0.65, 1.0)
		elif anak is StaticBody3D and anak.position.y < 0.0:
			anak.get_child(0).mesh.material.albedo_color = Color(0.06, 0.12, 0.13)
		for cucu in anak.get_children():
			if cucu is WorldEnvironment:
				cucu.environment.ambient_light_color = Color(0.25, 0.3, 0.55)
				cucu.environment.fog_light_color = Color(0.08, 0.1, 0.24)
				cucu.environment.fog_density = 0.012
				cucu.environment.glow_intensity = 1.2

	var bulan := SphereMesh.new()
	bulan.radius = 7.0
	bulan.height = 14.0
	var pucat := nyala(Color(0.8, 0.85, 1.0), 1.2)
	pucat.disable_fog = true
	pasang(self, bulan, Vector3(-22, 26, -75), pucat)

	for i in 9:
		urat(TAU * i / 9.0, cahaya_emas if i % 2 == 0 else cahaya_biru)

	var pilar := CylinderMesh.new()
	pilar.top_radius = 3.0
	pilar.bottom_radius = 3.0
	pilar.height = 60.0
	var kabut := nyala(Color(0.5, 0.7, 1.0, 0.06), 1.0)
	kabut.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	kabut.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	kabut.cull_mode = BaseMaterial3D.CULL_DISABLED
	pasang(self, pilar, Vector3(0, 30, -12), kabut)

	lingkaran.position = Vector3(0, 0.03, -10)
	add_child(lingkaran)
	var cincin := TorusMesh.new()
	cincin.inner_radius = 10.9
	cincin.outer_radius = 11.0
	pasang(lingkaran, cincin, Vector3.ZERO, cahaya_emas).scale.y = 0.1
	for i in 32:
		var a := TAU * i / 32.0
		for j in 3:
			var goresan := BoxMesh.new()
			goresan.size = Vector3(0.08, 0.02, randf_range(0.3, 0.7))
			var posisi := Vector3(sin(a) * 10.2 + randf_range(-0.3, 0.3), 0, cos(a) * 10.2 + randf_range(-0.3, 0.3))
			pasang(lingkaran, goresan, posisi, cahaya_biru).rotation.y = a + randf_range(-1.0, 1.0)

	var lampu := OmniLight3D.new()
	lampu.position = Vector3(0, 4, -8)
	lampu.light_color = EMAS
	lampu.light_energy = 2.0
	lampu.omni_range = 16.0
	add_child(lampu)

	var daun := BoxMesh.new()
	daun.size = Vector3(0.15, 0.02, 0.1)
	daun.material = nyala(EMAS, 2.0)
	var gugur := CPUParticles3D.new()
	gugur.mesh = daun
	gugur.amount = 120
	gugur.lifetime = 12.0
	gugur.preprocess = 12.0
	gugur.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	gugur.emission_box_extents = Vector3(14, 1, 14)
	gugur.position = Vector3(0, 11, -6)
	gugur.gravity = Vector3(0, -0.15, 0)
	gugur.spread = 180.0
	gugur.initial_velocity_max = 0.6
	gugur.angle_max = 360.0
	add_child(gugur)

func nyala(warna: Color, kuat: float) -> StandardMaterial3D:
	var b := StandardMaterial3D.new()
	b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	b.albedo_color = warna
	b.emission_enabled = true
	b.emission = Color(warna, 1.0)
	b.emission_energy_multiplier = kuat
	return b

func pasang(induk, mesh, posisi, b) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = b
	m.position = posisi
	induk.add_child(m)
	return m

func urat(a: float, b):
	var lama := Vector3.ZERO
	for i in 16:
		var y := 0.3 + i * 0.75
		a += randf_range(-0.15, 0.15)
		var r := lerpf(2.2, 1.4, y / 14.0) + 0.04
		var baru := Vector3(sin(a) * r, y, -12 + cos(a) * r)
		if i > 0:
			var garis := BoxMesh.new()
			garis.size = Vector3(0.09, 0.09, lama.distance_to(baru))
			pasang(self, garis, Vector3.ZERO, b).look_at_from_position((lama + baru) / 2.0, baru, Vector3.RIGHT)
		lama = baru

func _process(delta):
	umur += delta
	lingkaran.rotation.y += 0.0
	cahaya_emas.emission_energy_multiplier = 2.0 + sin(umur * 2.0)
	cahaya_biru.emission_energy_multiplier = 2.0 - sin(umur * 2.0)
