extends CanvasLayer

var bos
var baris := [
	"PUANG SULO:\nPohon ini bukan sekadar kayu untuk kapal. Ia adalah pasak.",
	"LA BAJI':\nOpu... beri aku tiga hari. Kita cari pohon lain.",
	"SAWERIGADING:\nMenyingkir, Bissu.",
	"PUANG SULO:\nTerlambat! Penjaganya bangun!",
]
var nomor := 0
var tahap := "intro"
var teks := Label.new()

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 2
	RenderingServer.set_default_clear_color(Color(0.3, 0.3, 0.3))
	var ukuran := get_viewport().get_visible_rect().size
	teks.position = Vector2(40, ukuran.y - 160)
	teks.size = Vector2(ukuran.x - 80, 140)
	teks.autowrap_mode = TextServer.AUTOWRAP_WORD
	teks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	teks.add_theme_font_size_override("font_size", 26)
	teks.add_theme_constant_override("outline_size", 8)
	teks.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(teks)
	if Engine.has_meta("sudah_intro"):
		tahap = "main"
	else:
		get_tree().paused = true
		teks.text = baris[0] + "\n[klik]"

func _unhandled_input(event):
	var klik: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if tahap == "intro" and klik:
		get_viewport().set_input_as_handled()
		nomor += 1
		if nomor < baris.size():
			teks.text = baris[nomor] + "\n[klik]"
		else:
			teks.text = ""
			tahap = "main"
			Engine.set_meta("sudah_intro", true)
			get_tree().paused = false
	elif tahap == "tunggu" and event is InputEventKey and event.pressed and event.physical_keycode == KEY_E:
		tebas()

func _process(_delta):
	if tahap == "main" and bos.inti != null and bos.inti.hp <= 0:
		tahap = "tunggu"
		get_tree().paused = true
		bos.teks.visible = false
		teks.text = "SAWERIGADING:\nMaafkan aku... dan terima kasih.\n[tekan E untuk tebasan terakhir]"

func tebas():
	tahap = "akhir"
	teks.text = ""
	bos.inti.visible = false
	var ayun := create_tween()
	ayun.tween_property(bos.pedang, "rotation:y", -1.6, 0.6)
	ayun.tween_property(bos.pedang, "rotation:y", 1.6, 0.1)
	await ayun.finished
	await get_tree().create_timer(1.5).timeout # hening
	belah_langit()

func belah_langit():
	RenderingServer.set_default_clear_color(Color(0.05, 0.05, 0.15))
	create_tween().tween_property(bos.player.pivot, "rotation:x", 0.3, 1.0)

	var mesh := BoxMesh.new()
	mesh.size = Vector3(80, 0.5, 0.5)
	var cat := StandardMaterial3D.new()
	cat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cat.albedo_color = Color(1.0, 0.85, 0.4)
	mesh.material = cat
	var garis := MeshInstance3D.new()
	garis.mesh = mesh
	garis.scale.x = 0.01
	bos.add_child(garis)
	garis.global_position = bos.player.global_position + Vector3(0, 16, -25)
	create_tween().tween_property(garis, "scale:x", 1.0, 0.4)

	await get_tree().create_timer(1.5).timeout
	teks.text = "RETAKAN ALAM: 0% → 35%\nBABAK I SELESAI: Retaknya Akar"
