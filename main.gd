extends Node3D

func _ready():
	benda(BoxMesh.new(), BoxShape3D.new(), Vector3(40, 1, 40), Vector3(0, -0.5, 0), Color(0.2, 0.3, 0.15))
	benda(BoxMesh.new(), BoxShape3D.new(), Vector3(4, 12, 4), Vector3(0, 6, -12), Color(0.3, 0.18, 0.1))

	var matahari := DirectionalLight3D.new()
	matahari.rotation_degrees = Vector3(-50, -30, 0)
	matahari.shadow_enabled = true
	add_child(matahari)

	var player = preload("res://player.gd").new()
	player.position = Vector3(0, 0, 8)
	add_child(player)

	var bos = preload("res://bos.gd").new()
	bos.player = player
	add_child(bos)

	var cerita = preload("res://cerita.gd").new()
	cerita.bos = bos
	add_child(cerita)

	add_child(preload("res://suasana.gd").new())
	add_child(preload("res://gaib.gd").new())

	var hidup = preload("res://hidup.gd").new()
	hidup.bos = bos
	add_child(hidup)

	add_child(preload("res://pohon.gd").new())

	var sawe = preload("res://sawerigading.gd").new()
	sawe.bos = bos
	add_child(sawe)

	add_child(preload("res://rumput.gd").new())

	var magic = preload("res://magic.gd").new()
	magic.bos = bos
	add_child(magic)

	var suara = preload("res://suara.gd").new()
	suara.bos = bos
	suara.magic = magic
	suara.cerita = cerita
	add_child(suara)

	var ui = preload("res://ui.gd").new()
	ui.bos = bos
	ui.cerita = cerita
	add_child(ui)

func benda(mesh, shape, ukuran, posisi, warna):
	var badan := StaticBody3D.new()
	badan.position = posisi
	mesh.size = ukuran
	shape.size = ukuran
	var bahan := StandardMaterial3D.new()
	bahan.albedo_color = warna
	mesh.material = bahan
	var tampilan := MeshInstance3D.new()
	tampilan.mesh = mesh
	var tabrakan := CollisionShape3D.new()
	tabrakan.shape = shape
	badan.add_child(tampilan)
	badan.add_child(tabrakan)
	add_child(badan)
