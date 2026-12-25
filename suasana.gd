extends Node3D

const SENJA := Color(0.16, 0.19, 0.2)

func _ready():
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.3, 0.4, 0.45)
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_bloom = 0.1
	env.glow_hdr_threshold = 0.9
	env.fog_enabled = true
	env.fog_light_color = Color(0.2, 0.3, 0.27)
	env.fog_density = 0.02
	env.fog_sky_affect = 0.3
	var dunia := WorldEnvironment.new()
	dunia.environment = env
	add_child(dunia)
	RenderingServer.set_default_clear_color.call_deferred(SENJA)

	for anak in get_parent().get_children():
		if anak is DirectionalLight3D:
			anak.light_color = Color(1.0, 0.65, 0.4)
			anak.rotation_degrees = Vector3(-25, -40, 0)
		elif anak is StaticBody3D and anak.position.y > 1.0:
			anak.get_child(0).visible = false # sembunyikan balok lama

	var kayu := Color(0.22, 0.13, 0.08)
	var daun := Color(0.07, 0.2, 0.12)
	silinder(Vector3(0, 7, -12), 2.2, 1.4, 14.0, kayu)
	for i in 8:
		var a := TAU * i / 8.0
		var akar := silinder(Vector3(sin(a) * 2.3, 0.5, -12 + cos(a) * 2.3), 0.6, 0.15, 3.0, kayu)
		akar.rotation = Vector3(-1.2, a, 0)
	for i in 7:
		bola(Vector3(randf_range(-5, 5), randf_range(12, 16), -12 + randf_range(-3, 3)), randf_range(2.5, 4.0), daun)

	silinder(Vector3(0, -0.6, 0), 80.0, 80.0, 1.0, Color(0.08, 0.13, 0.08))
	for i in 90:
		var sudut := randf() * TAU
		var jauh := randf_range(24.0, 50.0)
		var x := sin(sudut) * jauh
		var z := cos(sudut) * jauh
		var tinggi := randf_range(7.0, 14.0)
		silinder(Vector3(x, tinggi / 2, z), 0.6, 0.35, tinggi, kayu)
		bola(Vector3(x, tinggi, z), randf_range(2.0, 3.5), daun)

	kunang(Color(1.0, 0.8, 0.3))
	kunang(Color(0.3, 0.6, 1.0))

func bahan(warna):
	var b := StandardMaterial3D.new()
	b.albedo_color = warna
	return b

func pasang(mesh, posisi, warna):
	var m := MeshInstance3D.new()
	mesh.material = bahan(warna)
	m.mesh = mesh
	m.position = posisi
	add_child(m)
	return m

func silinder(posisi, bawah, atas, tinggi, warna) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bawah
	mesh.top_radius = atas
	mesh.height = tinggi
	return pasang(mesh, posisi, warna)

func bola(posisi, jari, warna):
	var mesh := SphereMesh.new()
	mesh.radius = jari
	mesh.height = jari * 1.5
	pasang(mesh, posisi, warna)

func kunang(warna):
	var titik := SphereMesh.new()
	titik.radius = 0.04
	titik.height = 0.08
	var b: StandardMaterial3D = bahan(warna)
	b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	titik.material = b
	var p := CPUParticles3D.new()
	p.mesh = titik
	p.amount = 60
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(18, 2, 18)
	p.position.y = 2.5
	p.gravity = Vector3.ZERO
	p.spread = 180.0
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.5
	add_child(p)
