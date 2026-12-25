extends Node3D

const JUMLAH_RUMPUT := 30000 # kecilkan kalau patah-patah
const JUMLAH_BUNGA := 1800

const SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 bawah : source_color;
uniform vec3 atas : source_color;
uniform float nyala = 0.1;
varying float tinggi;

void vertex() {
	tinggi = UV.y;
	vec3 dunia = MODEL_MATRIX[3].xyz;
	float angin = sin(TIME * 1.8 + dunia.x * 0.35 + dunia.z * 0.25);
	VERTEX.x += angin * 0.18 * UV.y * UV.y;
}

void fragment() {
	ALBEDO = mix(bawah, atas, tinggi);
	EMISSION = atas * nyala * tinggi;
	NORMAL = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	ROUGHNESS = 1.0;
}
"""

func _ready():
	sebar(helai(), bahan(Color(0.01, 0.05, 0.06), Color(0.12, 0.5, 0.4), 0.12), JUMLAH_RUMPUT, 0.45)
	sebar(bunga(), bahan(Color(0.8, 0.85, 1.0), Color(0.85, 0.9, 1.0), 0.7), JUMLAH_BUNGA, 1.0)
	sebar(bunga(), bahan(Color(0.5, 0.2, 0.9), Color(0.6, 0.3, 1.0), 0.9), JUMLAH_BUNGA / 3, 1.0)

func bahan(bawah: Color, atas: Color, nyala: float) -> ShaderMaterial:
	var s := Shader.new()
	s.code = SHADER
	var b := ShaderMaterial.new()
	b.shader = s
	b.set_shader_parameter("bawah", bawah)
	b.set_shader_parameter("atas", atas)
	b.set_shader_parameter("nyala", nyala)
	return b

func titik(st: SurfaceTool, v: Vector3, t: float):
	st.set_uv(Vector2(0, t))
	st.set_normal(Vector3.UP)
	st.add_vertex(v)

func helai() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		var a := TAU * i / 6.0 + randf()
		var luar := Vector3(sin(a), 0, cos(a))
		var samping := Vector3(luar.z, 0, -luar.x) * 0.035
		var pangkal := luar * randf_range(0.02, 0.2)
		var ujung := pangkal + luar * randf_range(0.1, 0.35) + Vector3(0, randf_range(0.6, 1.0), 0)
		titik(st, pangkal - samping, 0.0)
		titik(st, pangkal + samping, 0.0)
		titik(st, ujung, 1.0)
	return st.commit()

func bunga() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var a := TAU * i / 5.0
		titik(st, Vector3(0, 0.75, 0), 0.8)
		titik(st, Vector3(sin(a - 0.45) * 0.11, 0.8, cos(a - 0.45) * 0.11), 1.0)
		titik(st, Vector3(sin(a + 0.45) * 0.11, 0.8, cos(a + 0.45) * 0.11), 1.0)
	return st.commit()

func sebar(mesh: ArrayMesh, mat: ShaderMaterial, jumlah: int, skala: float):
	var daftar := []
	while daftar.size() < jumlah:
		var x := randf_range(-30.0, 30.0)
		var z := randf_range(-36.0, 28.0)
		if Vector2(x, z + 12.0).length() < 4.5:
			continue # jangan tumbuh di batang pohon
		var arena := Vector2(x, z + 4.0).length() < 17.0
		if arena and randf() < 0.6:
			continue
		var h := randf_range(0.18, 0.28) if arena else randf_range(0.5, 1.0)
		var y := 0.0 if absf(x) < 20.0 and absf(z) < 20.0 else -0.1
		var lebar := skala if skala < 1.0 else 1.0
		var basis := Basis(Vector3.UP, randf() * TAU).scaled(Vector3(lebar * 1.8 if skala < 1.0 else 1.0, h, lebar * 1.8 if skala < 1.0 else 1.0))
		daftar.append(Transform3D(basis, Vector3(x, y, z)))

	var banyak := MultiMesh.new()
	banyak.transform_format = MultiMesh.TRANSFORM_3D
	banyak.mesh = mesh
	banyak.instance_count = daftar.size()
	for i in daftar.size():
		banyak.set_instance_transform(i, daftar[i])
	var m := MultiMeshInstance3D.new()
	m.multimesh = banyak
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
