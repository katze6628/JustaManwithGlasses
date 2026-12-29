extends Node
## Wat je iemand aandoet, duurt langer dan het gevecht. Gips, krukken, verband: je komt ze weken later nog tegen.
const Stem := preload("res://scripts/nl_stem.gd"); const Bw := preload("res://scripts/nl_bouw.gd"); const Wereld := preload("res://scripts/nl_wereld.gd")
const DAGEN := {"arm": 14, "been": 18, "hoofd": 7, "romp": 10}      # in dagen van de wijk
var g; var spel; var l := {}      # naam -> {arm|been|hoofd|romp: tot wanneer, armk, beenk: links of rechts}
func start(m, s) -> void: g = m; spel = s
static func soort(k: String) -> String:
	## welk letsel hoort bij welk herstel
	for q in ["arm", "pols", "sleutel", "vinger"]: if k.begins_with(q): return "arm"
	for q in ["been", "enkel", "dij", "knie", "bekken", "voet"]: if k.begins_with(q): return "been"
	for q in ["hoofd", "neus", "wenk", "kaak", "oogkas", "nek"]: if k.begins_with(q): return "hoofd"
	return "romp"
func let_op(s) -> void:
	## kijkt naar een slachtoffer van mij dat stil ligt en leeft
	if s.dood or s.letsel.is_empty() or not spel.schuld.WIE.has(s.naam): return
	var u := {}
	for k in s.letsel:
		if s.letsel[k].ais < 2 and not k.begins_with("vinger"): continue
		var q := soort(k); u[q] = 1
		if q in ["arm", "been"]: var c: String = str(k).right(1); u[q + "k"] = 1 if c == "1" else 0
	if u.is_empty() or s.get_meta("herstel", 0) == hash([u.get("arm"), u.get("been"), u.get("hoofd"), u.get("romp")]): return
	u["c"] = "mes" if s.steken > 0 else ("auto" if s.auto_v > 1.0 else "slaan"); u["d"] = g.karakter; u["zag"] = u.c != "auto" and randf() < .7 or u.c == "auto" and randf() < .2      # wie van achteren of door een auto geraakt wordt, weet vaak niet door wie
	s.set_meta("herstel", hash([u.get("arm"), u.get("been"), u.get("hoofd"), u.get("romp")])); spel.meld("praat", {"a": "letsel", "n": s.naam, "u": u})
var straks := {}      # net gewond, nog niet verzorgd: naam -> {u, p, t, w}
func erbij(n: String, u: Dictionary) -> void:
	## Gips komt niet uit de lucht vallen. Eerst moet er iemand zijn geweest, een ziekenhuis, een nacht. Dat gebeurt pas als jij er niet meer bij bent
	if not spel.schuld.WIE.has(n): return
	var o: Dictionary = straks[n].u if straks.has(n) else {}; o.merge(u, true); var j: Vector3 = g.jebbe.position
	straks[n] = {"u": o, "p": Vector2(j.x, j.z), "t": spel.praatjes.nu()}; spel.schuld.vuil = 1.0
func _zet(x: Dictionary, n: String, u: Dictionary) -> void:
	if not x.has(n): x[n] = {}
	for q in DAGEN: if u.has(q): x[n][q] = maxf(x[n].get(q, 0.0), spel.praatjes.nu() + DAGEN[q] * 24.0); x[n][q + "k"] = 1 if u.get(q + "k", 0) is int and int(u.get(q + "k", 0)) == 1 else 0
	if str(u.get("c", "")) in ["slaan", "auto", "mes"]: x[n]["c"] = str(u.c)
	if str(u.get("d", "")) in ["jebbe", "juan"]: x[n]["d"] = str(u.d); x[n]["zag"] = bool(u.get("zag", false)); x[n].erase("verteld")
func meteen() -> void:
	for n in straks: _zet(l, n, straks[n].u)
	straks = {}
var kijk_t := 0.0
func na(dt: float) -> void:
	kijk_t -= dt; if kijk_t > 0.0 or straks.is_empty(): return
	kijk_t = 1.0; var j := Vector2(g.jebbe.position.x, g.jebbe.position.z)
	for n in straks.keys():
		var q: Dictionary = straks[n]; var ver: bool = j.distance_to(q.p) > 110.0 or spel.praatjes.nu() - q.t > 10.0
		for w in g.buurt.lopers: if w.mens.naam == n and w.p.distance_to(j) < 75.0: ver = false
		for s in g.buurt.slacht: if s.naam == n and s.p.distance_to(j) < 110.0: ver = false
		if ver: _zet(l, n, q.u); straks.erase(n); spel.schuld.vuil = 1.0
func heeft(n: String, q: String) -> bool: return l.has(n) and l[n].get(q, 0.0) > spel.praatjes.nu()
func gewond(n: String) -> bool: return l.has(n) and DAGEN.keys().any(func(q): return heeft(n, q))
func thuis(n: String) -> bool:
	## werken gaat niet met gips, en met krukken blijft ook het avondrondje uit
	return heeft(n, "arm") or heeft(n, "been") or heeft(n, "romp")
func mag(n: String, wat: String) -> bool:
	if not gewond(n): return true
	if wat == "werk": return not thuis(n)
	if wat in ["rondje", "hond"]: return not heeft(n, "been")
	return true
func traag(n: String) -> float: return .46 if heeft(n, "been") else (.72 if heeft(n, "romp") else 1.0)
func erg(n: String) -> String:
	for q in ["been", "arm", "hoofd", "romp"]: if heeft(n, q): return q
	return ""
func zegt(n: String, bij_: Node3D) -> bool:
	var q := erg(n); if q == "" or not Stem.achteraf: return false
	var k := "%s_%s" % [n, q]; Stem.speel("he_" + k, bij_, 1.5, 1.0); var st = Stem.st("he_" + k); g.rijder.zeg("%s: \"%s\"" % [n.capitalize(), Stem.HERSTEL[k]], (st.get_length() if st else 3.0) + 2.0); spel.schuld.grijs = maxf(spel.schuld.grijs, .35); return true
func alles() -> Dictionary:
	var x := l.duplicate(true); for n in straks: _zet(x, n, straks[n].u)
	return x
func neem(d) -> void:
	l = {}; straks = {}
	if not d is Dictionary: return
	for n in d:
		if not spel.schuld.WIE.has(n) or not d[n] is Dictionary: continue
		l[n] = {}; for q in DAGEN: if d[n].get(q) is float and is_finite(d[n][q]): l[n][q] = d[n][q]; l[n][q + "k"] = int(d[n].get(q + "k", 0) == 1)
		if str(d[n].get("c", "")) in ["slaan", "auto", "mes"]: l[n]["c"] = str(d[n].c)
		if str(d[n].get("d", "")) in ["jebbe", "juan"]: l[n]["d"] = str(d[n].d); l[n]["zag"] = d[n].get("zag", false) == true
		if d[n].get("verteld") is float: l[n]["verteld"] = d[n].verteld
# ------------------------------------------------------------------ hoe het eruitziet
static var _st := {}
static func _stof(n: String) -> StandardMaterial3D:
	if not _st.has(n):
		var m := StandardMaterial3D.new(); m.albedo_color = {"gips": Color(.74, .72, .66), "doek": Color(.62, .60, .54), "alu": Color(.55, .57, .60), "rubber": Color(.05, .05, .05), "greep": Color(.10, .13, .20)}[n]; m.roughness = {"gips": .95, "doek": .98, "alu": .32, "rubber": .8, "greep": .55}[n]; m.metallic = .85 if n == "alu" else 0.0
		if n in ["gips", "doek"]:      # gaas: fijne windingen
			var t := NoiseTexture2D.new(); t.width = 256; t.height = 256; t.seamless = true; t.as_normal_map = true; t.bump_strength = 3.0; var f := FastNoiseLite.new(); f.frequency = .06; f.fractal_octaves = 4; t.noise = f; m.normal_enabled = true; m.normal_texture = t; m.normal_scale = .7; m.uv1_scale = Vector3(3, 5, 1)
		_st[n] = m
	return _st[n]
static func _buis(ringen: Array, k := 14) -> ArrayMesh:
	## buis langs y uit ringen [y, straal x, straal z, midden x, midden z]
	var p := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array()
	for j in ringen.size():
		var r: Array = ringen[j]
		for i in k + 1: var a := TAU * i / k; p.append(Vector3(cos(a) * r[1] + r[3], r[0], sin(a) * r[2] + r[4])); n.append(Vector3(cos(a) / maxf(r[1], .001), 0, sin(a) / maxf(r[2], .001)).normalized()); u.append(Vector2(float(i) / k, float(j) / ringen.size()))
	for j in ringen.size() - 1:
		for i in k: var a := j * (k + 1) + i; var b := a + k + 1; ix.append_array([a, a + 1, b, a + 1, b + 1, b])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[0] = p; arr[1] = n; arr[Mesh.ARRAY_TEX_UV] = u; arr[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m
static func _mi(o: Node3D, m: Mesh, s: String) -> MeshInstance3D: var x := MeshInstance3D.new(); x.mesh = m; var st := _stof(s); x.material_override = st; o.add_child(x); return x
static func _staaf(o: Node3D, a: Vector3, b: Vector3, r: float, s: String) -> MeshInstance3D:
	var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = a.distance_to(b); c.radial_segments = 10; c.rings = 1; var x := _mi(o, c, s); x.position = (a + b) * .5; var d := (b - a).normalized(); x.basis = Basis(Quaternion(Vector3.UP, d)) if absf(d.y) < .999 else Basis.IDENTITY; return x
func kleed(w) -> void:
	## hangt aan wat er op dit moment mis is, en haalt weg wat genezen is
	## Verandert er iets terwijl jij kijkt, dan wacht dat tot hij uit beeld is
	var n: String = w.mens.naam; var nu_ := []; for q in DAGEN: if heeft(n, q): nu_.append(q + str(l[n].get(q + "k", 0)))
	if w.deel.has("hsv") and w.af < 70.0: nu_ = w.deel.hsv
	else: w.deel["hsv"] = nu_
	var h := hash(nu_); if w.deel.get("hs", 0) == h: return
	w.deel["hs"] = h; for q in w.deel.get("hsn", {}).values(): if is_instance_valid(q): q.queue_free()
	_hang(w, nu_)
func _hang(w, nu_: Array) -> void:
	var d := {}; w.deel["hsn"] = d; w.deel["hsw"] = nu_; if nu_.is_empty(): return
	var n: String = w.mens.naam
	for q in nu_:
		var k := int(q.right(1)); var o := Node3D.new(); w.n.add_child(o)
		match q.left(-1):
			"arm":
				d["arm"] = o; _mi(o, _buis([[-.012, .052, .050, 0, 0], [0.0, .054, .052, 0, 0], [.08, .053, .050, 0, 0], [.17, .046, .042, 0, 0], [.235, .040, .034, 0, 0], [.275, .046, .032, 0, 0], [.315, .050, .031, 0, 0], [.318, .044, .025, 0, 0]]), "gips")
				var b := Node3D.new(); w.n.add_child(b); d["band"] = b; for i in 8: _mi(b, BoxMesh.new(), "doek")
				_mi(b, _buis([[.0, .062, .060, 0, 0], [.10, .066, .064, 0, 0], [.19, .058, .056, 0, 0], [.20, .052, .050, 0, 0]]), "doek")
			"been":
				d["been"] = o; _mi(o, _buis([[.07, .068, .072, 0, 0], [.075, .072, .076, 0, 0], [.16, .073, .078, 0, .006], [.30, .062, .066, 0, .004], [.40, .056, .062, 0, 0], [.445, .060, .070, 0, 0]]), "gips"); var v := Node3D.new(); w.n.add_child(v); d["voet"] = v
				var vm := _mi(v, _buis([[-.075, .050, .044, 0, 0], [-.03, .054, .050, 0, 0], [.06, .054, .042, 0, .004], [.13, .053, .034, 0, .010], [.15, .048, .028, 0, .012]]), "gips"); vm.rotation.x = -PI / 2; vm.position = Vector3(0, -.040, 0)
				for i in 2:
					var c := Node3D.new(); w.n.add_child(c); d["kruk%d" % i] = c      # elleboogkruk; de greep is het nulpunt
					_staaf(c, Vector3(0, -.76, .035), Vector3(0, .02, .035), .0105, "alu"); _staaf(c, Vector3(0, .02, .035), Vector3(0, .235, .085), .0095, "alu"); _staaf(c, Vector3(0, 0, .045), Vector3(0, 0, -.095), .017, "greep"); _staaf(c, Vector3(0, -.80, .035), Vector3(0, -.75, .035), .018, "rubber")
					var bm := _mi(c, _buis([[-.022, .050, .046, 0, 0], [.022, .052, .048, 0, 0]], 12), "greep"); bm.position = Vector3(0, .24, .055); (bm.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
			"hoofd":
				d["hoofd"] = o; _mi(o, _buis([[-.026, .0905, .1085, 0, 0], [-.012, .0935, .1115, 0, 0], [.012, .0930, .1105, 0, 0], [.026, .0885, .1060, 0, 0]], 24), "doek")
				w.mens.eigen_huid(); var z := -1.0 if hash(n) % 2 else 1.0; w.mens.huidletsel([Vector4(z * .033, 1.655, -.088, .026), Vector4(z * .050, 1.628, -.070, .020)], [Vector4(1.4, 0, 0, .10), Vector4(1.0, .22, 0, .10)])
		if o.get_child_count() == 0: o.queue_free()
class Lap:
	## hetzelfde gips op een lijf dat ligt, of op iemand in een filmpje
	var mens; var n: Node3D; var deel := {}; var af := 0.0; var los := false
func lap(o: Node3D, mens, lijst: Array, los := false) -> Lap:
	var x := Lap.new(); x.mens = mens; x.n = o; x.los = los; x.deel["hsw"] = []; x.deel["hsn"] = {}
	var u := lijst.filter(func(q): return q is String and DAGEN.has(q.left(-1)) and q.right(1) in ["0", "1"]); if u.size() and u.size() < 5: _hang(x, u)
	return x
func leg(x: Lap) -> void:
	## elk beeld: het gips volgt het lijf. Wie valt laat zijn krukken los, en een mitella houdt dan niets meer tegen
	plaats(x); var d: Dictionary = x.deel.hsn
	if d.has("band"): d.band.visible = d.band.visible and not x.los
	for i in 2: if d.has("kruk%d" % i): d["kruk%d" % i].visible = d["kruk%d" % i].visible and not x.los and x.mens.loc[7 + i * 3].y < 1.15
func val(w, s) -> void:
	## van iemand die loopt naar iemand die ligt: het gips blijft zitten, de krukken kletteren op straat
	if not w.deel.has("hsw") or w.deel.hsw.is_empty(): return
	s.set_meta("hsv", w.deel.hsw.duplicate()); s.set_meta("lap", lap(s, s.mens, w.deel.hsw, true))
	if w.deel.hsn.has("kruk0"):
		for i in 2:
			var c = w.deel.hsn["kruk%d" % i]; if not is_instance_valid(c): continue
			var T: Transform3D = c.global_transform.orthonormalized(); c.get_parent().remove_child(c); s.get_parent().add_child(c); c.global_transform = T; c.visible = true
			var h := randf() * TAU; var e := T.origin + Vector3(cos(h), 0, sin(h)) * randf_range(.5, 1.0); e.y = Wereld.hoogte(e) + .05; var ligt := Transform3D(Basis(Vector3.UP, h) * Basis(Vector3.RIGHT, PI / 2), e)
			var tw: Tween = c.create_tween(); tw.tween_property(c, "global_transform", ligt, .55).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); tw.tween_interval(150.0); tw.tween_callback(c.queue_free); g.sfx.speel("tik", e, -2, .7)
			var kr: Array = s.get_meta("krukken", []); kr.append(c); s.set_meta("krukken", kr)
func _process(_dt: float) -> void:
	if g == null: return
	for s in g.buurt.slacht: if s.has_meta("lap") and is_instance_valid(s.mens): var x: Lap = s.get_meta("lap"); x.af = s.af; leg(x)
static func kant(w, q: String) -> int:
	for x in w.deel.hsw: if x.left(-1) == q: return int(x.right(1))
	return 0
func houding(w, i: int, h: Vector3, e: float) -> Array:
	## [plek van de hand, elleboog, stand] of leeg. Wordt voor elke arm gevraagd voordat hij gezet wordt
	var m = w.mens; var ma: float = m.maat; var s := -1.0 if i == 0 else 1.0; var d: Dictionary = w.deel.hsn
	if d.has("been"):
		var f: float = sin(w.fase * TAU) * e; var p := Vector3(s * .29, .83, -.10 - f * .16) * ma; return [p, Vector3(s * .5, -.3, 1.0), m.handstand(i, Vector3(-s * .08, -.88, -.46), Vector3(-s, 0, 0))]
	if d.has("arm") and i == kant(w, "arm"): return [m.loc[1] * ma + m.B[2] * Vector3(-s * .035, .10, -.235) * ma, Vector3(s * 1.0, -1.0, .15), m.handstand(i, Vector3(-s, .16, -.10), Vector3(0, 0, 1))]
	if w.deel.hsw.has("romp0") and i == 0 and not d.has("arm") and w.soort in ["", "armen"]: return [m.loc[1] * ma + m.B[1] * Vector3(.05, -.02, -.19) * ma, Vector3(s, -.4, .2), m.handstand(i, Vector3(-s, .15, 0), Vector3(0, 0, 1))]
	return []
static func _as_(d: Vector3, z: Vector3) -> Basis: var y := d.normalized(); var x := y.cross(z).normalized(); return Basis(x, y, x.cross(y))
func plaats(w) -> void:
	## na de houding: gips en krukken op het lijf leggen
	var m = w.mens; var ma: float = m.maat; var d: Dictionary = w.deel.hsn; var dicht: bool = w.af < 45.0
	for q in d.values(): if is_instance_valid(q): q.visible = dicht
	if not dicht: return
	if d.has("arm"):
		var k := kant(w, "arm"); var a: Vector3 = m.loc[6 + k * 3] * ma; var b: Vector3 = m.loc[7 + k * 3] * ma; d.arm.transform = Transform3D(_as_(b - a, m.B[2] * Vector3(0, 0, 1)).scaled_local(Vector3(ma, a.distance_to(b) / .245, ma)), a)
		var c: Node3D = d.band; c.position = Vector3.ZERO; var nek: Vector3 = (m.loc[3] if m.loc[3] != Vector3.ZERO else m.loc[2]) * ma; var s := -1.0 if k == 0 else 1.0; var mid := a.lerp(b, .62); c.get_child(8).transform = Transform3D(d.arm.transform.basis, a.lerp(b, .22))
		for j in 2:      # twee banden van de doek over de borst naar de nek
			var x_: float = s * (.095 if j else -.02); var o_: Vector3 = m.loc[2] * ma; var R: Basis = m.B[2]; var pt := [mid + (b - a).normalized() * (.06 if j else -.10) * -s * s + R * Vector3(0, -.03, -.052) * ma, o_ + R * Vector3(lerpf(x_, 0.0, .1), .03, -.205) * ma, o_ + R * Vector3(x_ * .95, .115, -.168) * ma, o_ + R * Vector3(x_ + (s * -.03 if j else s * -.045), .200, -.140) * ma, o_ + R * Vector3((s * .075) if j else (-s * .082), .264, -.050) * ma]
			for q in 4: var x: MeshInstance3D = c.get_child(j * 4 + q); var van: Vector3 = pt[q]; var naar: Vector3 = pt[q + 1]; var y := naar - van; x.transform = Transform3D(_as_(y, R * Vector3(0, .3, -1)).scaled_local(Vector3(.048 - .004 * q, y.length() + .012, .008)), (van + naar) * .5)
	if d.has("been"):
		var k := kant(w, "been"); var a: Vector3 = m.loc[12 + k * 3] * ma; var b: Vector3 = m.loc[13 + k * 3] * ma; d.been.transform = Transform3D(_as_(b - a, m.B[12 + k * 3] * Vector3(0, 0, 1)).scaled_local(Vector3(ma, a.distance_to(b) / .43, ma)), a); d.voet.transform = Transform3D(m.B[13 + k * 3].scaled(Vector3.ONE * ma), b)
		for i in 2: var h: Vector3 = m.loc[7 + i * 3] * ma; var s := -1.0 if i == 0 else 1.0; var gr := h + Vector3(0, -.055, -.055) * ma; var voet := Vector3(gr.x + s * .06, .0, gr.z * .55 + .02); var y := (gr - voet); d["kruk%d" % i].transform = Transform3D(_as_(y, Vector3(0, 0, 1)).scaled_local(Vector3(1, y.length() / .80, 1)), gr)
	if d.has("hoofd"): var c: Vector3 = m.loc[4] * ma + m.B[4] * (Vector3(0, 1.676, -.004) - m.J[4]) * ma; d.hoofd.transform = Transform3D((m.B[4] * Basis(Vector3.RIGHT, .16)).scaled_local(Vector3.ONE * ma), c)
