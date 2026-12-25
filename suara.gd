extends Node

const LAJU := 22050
const VOLUME_MUSIK := -10.0

var bos
var magic
var cerita
var sfx := {}
var musik := AudioStreamPlayer.new()
var hp_lama := {}
var status_lama := {}
var player_lama := 100
var jeda_lama := 0.0
var mana_lama := 0.0
var bola_lama := 0
var sudah_tamat := false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	daftar("tebas", 0.2, func(t): return randf_range(-1, 1) * sin(PI * t / 0.2) * 0.25)
	daftar("kena", 0.25, func(t): return sin(TAU * 110 * t) * exp(-t * 18) + randf_range(-1, 1) * exp(-t * 40) * 0.6)
	daftar("sapu", 0.5, func(t): return (randf_range(-1, 1) * 0.3 + sin(TAU * 70 * t) * 0.4) * sin(PI * t / 0.5))
	daftar("hantam", 0.7, func(t): return sin(TAU * (65 - 30 * t) * t) * exp(-t * 5) + randf_range(-1, 1) * exp(-t * 12) * 0.4)
	daftar("parry", 0.7, func(t): return (sin(TAU * 1320 * t) + sin(TAU * 1975 * t) * 0.6) * exp(-t * 7) * 0.45)
	daftar("sakit", 0.3, func(t): return signf(sin(TAU * (180 - 200 * t) * t)) * exp(-t * 10) * 0.35)
	daftar("bola", 0.35, func(t): return sin(TAU * (800 - 700 * t) * t) * exp(-t * 7) * 0.35)
	daftar("siap", 0.8, func(t): return sin(TAU * [523, 659, 784, 1047][mini(int(t * 8), 3)] * t) * exp(-t * 2.5) * 0.3)
	daftar("magic", 1.2, func(t): return (sin(TAU * (150 + 500 * t) * t) + sin(TAU * (303 + 900 * t) * t) * 0.5 + randf_range(-0.3, 0.3)) * exp(-t * 2.5) * 0.6)
	daftar("belah", 3.0, func(t): return (sin(TAU * 42 * t) * 0.8 + randf_range(-1, 1) * exp(-t * 2) * 0.6 + sin(TAU * 880 * t) * 0.15) * exp(-t * 0.9))

	var lagu := buat("lagu", 4.8, lagu_bos)
	lagu.loop_mode = AudioStreamWAV.LOOP_FORWARD
	lagu.loop_end = int(4.8 * LAJU)
	musik.stream = lagu
	musik.volume_db = VOLUME_MUSIK
	add_child(musik)
	musik.play()

func lagu_bos(t: float) -> float:
	var ketuk := fmod(t, 0.6)
	var nomor := int(t / 0.6)
	var gendang := sin(TAU * (90 - 120 * ketuk) * ketuk) * exp(-ketuk * 12) * 0.6
	var sela := fmod(t + 0.3, 0.6)
	var tepak := randf_range(-1, 1) * exp(-sela * 45) * 0.15
	var nada: float = [294.0, 349.0, 440.0, 392.0, 349.0, 440.0, 523.0, 392.0][nomor % 8]
	var petik := (sin(TAU * nada * t) + sin(TAU * nada * 2 * t) * 0.3) * exp(-ketuk * 6) * 0.22
	var dengung := (sin(TAU * 73.33 * t) + sin(TAU * 110 * t) * 0.5) * 0.12
	return gendang + tepak + petik + dengung

func buat(nama: String, durasi: float, rumus: Callable) -> AudioStreamWAV:
	if Engine.has_meta(nama):
		return Engine.get_meta(nama)
	var n := int(durasi * LAJU)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var nilai: float = rumus.call(float(i) / LAJU)
		data.encode_s16(i * 2, int(clampf(nilai, -1.0, 1.0) * 32000))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = LAJU
	wav.data = data
	Engine.set_meta(nama, wav)
	return wav

func daftar(nama: String, durasi: float, rumus: Callable):
	var p := AudioStreamPlayer.new()
	p.stream = buat(nama, durasi, rumus)
	p.max_polyphony = 3
	add_child(p)
	sfx[nama] = p

func bunyi(nama: String):
	sfx[nama].play()

func _process(_delta):
	if bos.jeda_serang > jeda_lama + 0.2:
		bunyi("tebas")
	jeda_lama = bos.jeda_serang

	for a in bos.daftar:
		if a.hp < hp_lama.get(a, a.hp):
			bunyi("kena")
		hp_lama[a] = a.hp
		var lama: String = status_lama.get(a, "diam")
		if a.status != lama:
			if a.status == "sapu" or a.status == "sibuk":
				bunyi("sapu")
			if lama == "hantam":
				bunyi("hantam")
			if a.status == "tersangkut":
				bunyi("parry")
		status_lama[a] = a.status

	if bos.hp_player < player_lama:
		bunyi("sakit")
	player_lama = bos.hp_player

	if magic.mana >= 100.0 and mana_lama < 100.0:
		bunyi("siap")
	if magic.mana < 10.0 and mana_lama >= 100.0:
		bunyi("magic")
	mana_lama = magic.mana
	if magic.bola_pohon.size() > bola_lama:
		bunyi("bola")
	bola_lama = magic.bola_pohon.size()

	if bos.inti != null and bos.inti.hp > 0:
		musik.pitch_scale = 1.25
	elif bos.inti != null:
		musik.stop()
	if cerita.tahap == "akhir" and not sudah_tamat:
		sudah_tamat = true
		await get_tree().create_timer(2.2).timeout # hening
		bunyi("belah")
