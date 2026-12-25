extends CharacterBody3D

const JALAN := 5.0
const LARI := 8.0
const LOMPAT := 8.0
const GRAVITASI := 20.0
const DODGE_SPEED := 14.0
const DODGE_TIME := 0.25
const DODGE_COOLDOWN := 0.6
const SENS := 0.003

var pivot := Node3D.new()
var model := Node3D.new()
var dodge_sisa := 0.0
var cooldown := 0.0
var dodge_arah := Vector3.ZERO
var mau_dodge := false
var mau_lompat := false

func _ready():
	var col := CollisionShape3D.new()
	col.shape = CapsuleShape3D.new()
	col.position.y = 1.0
	add_child(col)

	add_child(model)
	var badan := MeshInstance3D.new()
	badan.mesh = CapsuleMesh.new()
	badan.position.y = 1.0
	model.add_child(badan)
	var hidung := MeshInstance3D.new() # penanda arah hadap
	hidung.mesh = BoxMesh.new()
	hidung.scale = Vector3(0.2, 0.2, 0.5)
	hidung.position = Vector3(0, 1.4, -0.6)
	model.add_child(hidung)

	pivot.position.y = 1.6
	pivot.rotation.x = -0.3
	add_child(pivot)
	var lengan := SpringArm3D.new()
	lengan.spring_length = 5.0
	lengan.add_excluded_object(get_rid())
	pivot.add_child(lengan)
	lengan.add_child(Camera3D.new())
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		pivot.rotation.y -= event.relative.x * SENS
		pivot.rotation.x = clamp(pivot.rotation.x - event.relative.y * SENS, -1.2, 0.3)
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if event.button_index == MOUSE_BUTTON_RIGHT:
			mau_dodge = true
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.physical_keycode == KEY_SPACE:
			mau_lompat = true

func _physics_process(delta):
	var x := float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	var z := float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	var arah := Vector3(x, 0, z).rotated(Vector3.UP, pivot.rotation.y).normalized()

	cooldown -= delta
	if mau_dodge and cooldown <= 0.0:
		dodge_arah = arah if arah != Vector3.ZERO else -model.global_transform.basis.z
		dodge_sisa = DODGE_TIME
		cooldown = DODGE_COOLDOWN
	mau_dodge = false

	var gerak := arah * (LARI if Input.is_physical_key_pressed(KEY_SHIFT) else JALAN)
	if dodge_sisa > 0.0:
		dodge_sisa -= delta
		gerak = dodge_arah * DODGE_SPEED
	velocity.x = gerak.x
	velocity.z = gerak.z
	velocity.y -= GRAVITASI * delta
	if mau_lompat and is_on_floor():
		velocity.y = LOMPAT
	mau_lompat = false

	if arah != Vector3.ZERO:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-arah.x, -arah.z), 12.0 * delta)
	move_and_slide()
