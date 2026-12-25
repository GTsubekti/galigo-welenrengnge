extends CanvasLayer

var bos
var cerita
var bar_player: ProgressBar
var bar_bos: ProgressBar
var nama_player := tulisan(20, HORIZONTAL_ALIGNMENT_LEFT)
var nama_bos := tulisan(20, HORIZONTAL_ALIGNMENT_CENTER)
var judul := tulisan(34, HORIZONTAL_ALIGNMENT_CENTER)
var waktu := 0.0
var judul_tampil := false
var menang := false

func _ready():
	var ukuran := get_viewport().get_visible_rect().size
	bos.teks.visible = false

	nama_player.position = Vector2(20, 18)
	add_child(nama_player)
	bar_player = bar(Vector2(20, 52), Vector2(260, 18), Color(0.2, 0.85, 0.5))

	nama_bos.position = Vector2(0, ukuran.y - 62)
	nama_bos.size = Vector2(ukuran.x, 26)
	add_child(nama_bos)
	bar_bos = bar(Vector2(ukuran.x * 0.15, ukuran.y - 30), Vector2(ukuran.x * 0.7, 14), Color(0.9, 0.2, 0.25))

	judul.position = Vector2(0, ukuran.y * 0.3)
	judul.size = Vector2(ukuran.x, 100)
	judul.modulate.a = 0.0
	add_child(judul)

	if Engine.has_meta("gugur"):
		tampilkan("GUGUR\nPercobaan ke-%d" % (Engine.get_meta("gugur") + 1))

func _exit_tree():
	if bos.hp_player <= 0:
		Engine.set_meta("gugur", Engine.get_meta("gugur", 0) + 1)

func tulisan(besar: int, rata) -> Label:
	var l := Label.new()
	l.horizontal_alignment = rata
	l.add_theme_font_size_override("font_size", besar)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_color_override("font_color", Color(1.0, 0.92, 0.7))
	return l

func kotak(warna: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = warna
	s.border_color = Color(0.9, 0.75, 0.4)
	s.set_border_width_all(2)
	s.set_corner_radius_all(5)
	return s

func bar(posisi: Vector2, ukuran: Vector2, warna: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.position = posisi
	b.size = ukuran
	b.add_theme_stylebox_override("background", kotak(Color(0, 0, 0, 0.6)))
	b.add_theme_stylebox_override("fill", kotak(warna))
	add_child(b)
	return b

func tampilkan(isi: String):
	judul.text = isi
	var t := create_tween()
	t.tween_property(judul, "modulate:a", 1.0, 0.8)
	t.tween_interval(2.0)
	t.tween_property(judul, "modulate:a", 0.0, 1.0)

func _process(delta):
	var main: bool = cerita.tahap == "main"
	if main:
		waktu += delta
		if not judul_tampil:
			judul_tampil = true
			if not Engine.has_meta("gugur"):
				tampilkan("PENJAGA PURBA\nWELENRENGNGE")

	nama_player.text = "Sawerigading   %d / 100" % maxi(bos.hp_player, 0)
	bar_player.value = bos.hp_player

	nama_bos.visible = main
	bar_bos.visible = main
	if bos.inti == null:
		var total := 0
		for a in bos.daftar:
			total += maxi(a.hp, 0)
		nama_bos.text = "Akar Penjaga Welenrengnge"
		bar_bos.value = total / 2.4
	else:
		nama_bos.text = "INTI WELENRENGNGE"
		bar_bos.value = bos.inti.hp / 1.5

	if cerita.tahap == "akhir" and not menang:
		menang = true
		await get_tree().create_timer(7.0).timeout
		tampilkan("KEMENANGAN\nWaktu: %d detik   Gugur: %d kali" % [int(waktu), Engine.get_meta("gugur", 0)])
