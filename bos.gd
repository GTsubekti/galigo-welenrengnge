extends Node3D

var player
var hp_player := 100
var daftar := []
var inti = null
var giliran := 2.0
var jeda_serang := 0.0
var getar := 0.0
var pedang := Node3D.new()
var teks := Label.new()

func _ready():
	Engine.time_scale = 1.0
	for data in [[-2, -10, -0.6], [2, -10, 0.6], [-2, -12, -1.7], [2, -12, 1.7]]:
		var akar = preload("res://akar.gd").new()
		akar.bos = self
		akar.position = Vector3(data[0], 0, data[1])
		akar.sudut = data[2]
		add_child(akar)
		daftar.append(akar)

	var bilah := MeshInstance3D.new()
	var besi := BoxMesh.new()
	besi.size = Vector3(0.1, 0.1, 1.6)
	bilah.mesh = besi
	bilah.position.z = -0.8
	pedang.add_child(bilah)
	pedang.position = Vector3(0.6, 1.1, 0)
	player.model.add_child(pedang)

	var layar := CanvasLayer.new()
	teks.position = Vector2(20, 20)
	teks.add_theme_font_size_override("font_size", 28)
	layar.add_child(teks)
	add_child(layar)
	tulis()

func hidup() -> Array:
	return daftar.filter(func(a): return a.hp > 0)

func tulis():
	if inti == null:
		teks.text = "Sawerigading: %d\nAkar tersisa: %d" % [hp_player, hidup().size()]
	elif inti.hp > 0:
		teks.text = "Sawerigading: %d\nInti Welenrengnge: %d" % [hp_player, inti.hp]
	else:
		teks.text = "Pasak telah patah.\nRetakan Alam: 35%"

func player_kena(damage):
	hp_player -= damage
	getar = 0.35
	tulis()
	if hp_player <= 0:
		get_tree().reload_current_scene.call_deferred()

func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		serang()

func serang():
	if jeda_serang > 0.0:
		return
	jeda_serang = 0.4
	pedang.rotation.y = -1.4
	var ayun := create_tween()
	ayun.tween_property(pedang, "rotation:y", 1.4, 0.15)
	ayun.tween_property(pedang, "rotation:y", 0.0, 0.2)

	var posisi: Vector3 = player.global_position
	var sasaran = null
	for a in hidup():
		if a.jarak(posisi) < 2.5 and (sasaran == null or a.jarak(posisi) < sasaran.jarak(posisi)):
			sasaran = a
	if sasaran == null:
		return
	var titik: Vector3 = sasaran.titik_dekat(posisi)
	sasaran.kena()
	tulis()
	getar = 0.15
	percik(titik, Color(1.0, 0.8, 0.3))
	percik(titik, Color(0.2, 0.4, 1.0))
	Engine.time_scale = 0.05
	await get_tree().create_timer(0.07, true, false, true).timeout
	Engine.time_scale = 1.0

func percik(titik, warna):
	var serpih := BoxMesh.new()
	serpih.size = Vector3.ONE * 0.12
	var cat := StandardMaterial3D.new()
	cat.albedo_color = warna
	cat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	serpih.material = cat
	var p := CPUParticles3D.new()
	p.emitting = false
	p.mesh = serpih
	p.amount = 15
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.5
	p.spread = 180.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 7.0
	add_child(p)
	p.global_position = titik
	p.finished.connect(p.queue_free)
	p.emitting = true

func _process(delta):
	getar = move_toward(getar, 0.0, delta)
	var kamera := get_viewport().get_camera_3d()
	kamera.h_offset = randf_range(-getar, getar)
	kamera.v_offset = randf_range(-getar, getar)

func _physics_process(delta):
	jeda_serang -= delta
	var sisa := hidup()
	if sisa.is_empty():
		if inti == null:
			inti = preload("res://inti.gd").new()
			inti.bos = self
			inti.position = Vector3(0, 1.5, -9.6)
			add_child(inti)
			daftar.append(inti)
			getar = 0.6
			tulis()
		return
	if sisa.any(func(a): return a.status != "diam"):
		return
	giliran -= delta
	if giliran <= 0.0:
		giliran = 1.0
		sisa.pick_random().serang()
