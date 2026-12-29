extends Node3D
## Koeien in de wei. Ze grazen, liggen, en kijken je aan zolang je er staat. Verder willen ze niets.
const Stem := preload("res://scripts/nl_stem.gd"); static var vorm: Resource; static var stof: ShaderMaterial; static var alle: Array = []; static var loei_t := 12.0
static func _stof() -> ShaderMaterial:
	if stof == null: vorm = load("res://assets/nl/koe.res"); stof = ShaderMaterial.new(); stof.shader = load("res://shaders/nl_koe.gdshader")
	return stof
static func kudde(w, k: Vector2i, v: Dictionary, rechts: bool) -> void:
	var q: RandomNumberGenerator = w._rng(k, 41); _stof()
	for kant in [-1, 1]:
		var doe := q.randf() < .42; var n := q.randi_range(5, 10); var wind := q.randf() * TAU; var ligt := q.randf() * .6
		if not doe or kant > 0 and not rechts: continue
		var bezet: Array = []; if kant > 0: bezet.append(Vector2(15, 0))
		for i in n:
			var p := Vector2(kant * q.randf_range(7.5, 25.5), q.randf_range(-39.0, 39.0)); var yaw := wind + q.randfn(0.0, .75); var r := q.randf(); var s := q.randf_range(.92, 1.06); var zd := q.randf()
			if await w._adem(v): return
			if bezet.any(func(b): return b.distance_to(p) < 3.6): continue
			bezet.append(p); var h := "liggen" if r < ligt * .7 else ("grazen" if r < .78 else "staan"); var m := _een(v.n, h, Vector3(p.x, -.56 if h == "liggen" else -.46, p.y), yaw, s, zd); m.set_meta("koe", h)
			var a := absf(sin(yaw)); var b := absf(cos(yaw)); var lx := (.4 * b + 1.05 * a) * s; var lz := (.4 * a + 1.05 * b) * s; w._dicht(v, Vector3(p.x - lx, -.5, p.y - lz), Vector3(p.x + lx, 1.4 if h != "liggen" else .8, p.y + lz))
static func _een(o: Node3D, h: String, p: Vector3, yaw: float, s: float, zd: float) -> Node3D:
	var n := Node3D.new(); n.position = p; n.rotation.y = yaw; n.scale = Vector3.ONE * s; o.add_child(n)
	for l in 2:
		var m := MeshInstance3D.new(); m.mesh = vorm.get_meta("%s%d" % [h, l]); m.material_override = stof; m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; m.set_instance_shader_parameter("zaad", Vector4(zd, {"staan": 0.0, "grazen": 1.0, "liggen": 2.0}[h], 0, 0)); n.add_child(m)
		if l == 0: m.visibility_range_end = 26.0
		else: m.visibility_range_begin = 26.0; m.visibility_range_end = 330.0
	alle.append(n); return n
static func tik(p: Vector3, dt: float) -> void:
	if stof == null: return
	stof.set_shader_parameter("speler", p + Vector3(0, 1.6, 0)); loei_t -= dt
	if loei_t > 0.0: return
	loei_t = randf_range(9.0, 34.0); alle = alle.filter(func(n): return is_instance_valid(n) and n.is_inside_tree()); var l := alle.filter(func(n): return n.global_position.distance_to(p) < 75.0)
	if l.size() and p.y < 40.0: Stem.speel("koe_%d" % (randi() % 3), l.pick_random(), 1.2, -3.0)
