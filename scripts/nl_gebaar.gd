extends RefCounted
## Handen en hoofd van mensen op straat: praten, zwaaien, bellen, op de telefoon kijken, schuilen, vegen.
const Mens := preload("res://scripts/nl_mens.gd"); const Stem := preload("res://scripts/nl_stem.gd")
static func zet(w, wat: String) -> void: w.deel["geb"] = wat
static func weg(w) -> void: w.deel["geb"] = ""
static func tik(w, dt: float) -> void:
	var wil: String = w.deel.get("geb", ""); var nu: String = w.deel.get("geb_nu", ""); var k: float = w.deel.get("geb_k", 0.0)
	if wil != nu and k > 0.0: k = maxf(0.0, k - dt * 3.6)
	elif wil != nu: w.deel["geb_nu"] = wil; nu = wil
	elif nu != "": k = minf(1.0, k + dt * 2.8)
	w.deel["geb_k"] = k; var tel: bool = nu in ["bel", "app"] and k > .35 and w.af < 30.0
	if tel and not w.deel.has("tel"):
		var x := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.072, .150, .008); x.mesh = b; var m := StandardMaterial3D.new(); m.albedo_color = Color(.02, .02, .025); m.roughness = .15; x.material_override = m; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w.n.add_child(x); w.deel["tel"] = x
	if w.deel.has("tel") and is_instance_valid(w.deel.tel): w.deel.tel.visible = tel
static func na(w) -> void:
	if w.deel.has("bakje") and is_instance_valid(w.deel.bakje): w.deel.bakje.position = w.mens.loc[10] * w.mens.maat + w.mens.B[10] * Vector3(-.02, -.075, -.02) * w.mens.maat; w.deel.bakje.visible = w.af < 40.0
	## na de houding: wat hij vasthoudt op zijn plek leggen
	var m = w.mens; var ma: float = m.maat
	if w.deel.has("tel") and is_instance_valid(w.deel.tel) and w.deel.tel.visible: w.deel.tel.transform = Transform3D(m.B[10] * Basis(Vector3.RIGHT, .1), m.loc[10] * ma + m.B[10] * Vector3(-.012, -.085, -.035) * ma)
	if w.deel.has("bezem") and is_instance_valid(w.deel.bezem):
		var a: Vector3 = m.loc[7] * ma; var b: Vector3 = m.loc[10] * ma; var y := (a - b).normalized(); if y.y < 0.0: y = -y
		var x := y.cross(Vector3(0, 0, -1)).normalized(); w.deel.bezem.transform = Transform3D(Basis(x, y, x.cross(y)), (a + b) * .5 + Vector3(0, -.04, -.03))
static func hoofd(w) -> Vector3:
	var k: float = w.deel.get("geb_k", 0.0)
	match w.deel.get("geb_nu", ""):
		"praat": return Vector3(sin(w.klok * 2.3) * 3.0, sin(w.klok * 1.3) * 5.0, sin(w.klok * 1.9) * 2.5) * k
		"luister": return Vector3(-6.0 * pow(maxf(0.0, sin(w.klok * 2.1)), 6.0), 0, 4.0 * sin(w.klok * .5)) * k
		"app": return Vector3(-24.0 * k, 0, 0)
		"bel": return Vector3(-4.0, 0, -6.0) * k
		"schuil": return Vector3(-16.0 * k, 0, 0)
		"veeg": return Vector3(-18.0 * k, 0, 0)
		"horloge": return Vector3(-22.0 * k, 9.0 * k, 0)
		"knik": return Vector3(-9.0 * absf(sin(w.klok * 5.5)), 0, 0) * k
		"nee": return Vector3(0, sin(w.klok * 7.0) * 14.0, 0) * k
	return Vector3.ZERO
static func hand(w, i: int, h: Vector3, pl: Vector3, hb, mond: Vector3) -> Array:
	var k: float = smoothstep(0.0, 1.0, w.deel.get("geb_k", 0.0)); var m = w.mens; var ma: float = m.maat; var s := -1.0 if i == 0 else 1.0; var sc: Vector3 = m.schouder(i); var t: float = w.klok; var d := h; var p := pl; var b = hb
	match w.deel.get("geb_nu", ""):
		"praat":
			var fel: float = clampf(Stem.mond(w.n) * 1.6, 0.0, 1.0); var arm: float = 1.0 if (int(t * .23) + w.id) % 2 == i or fel > .8 else .35
			d = sc + Vector3(-s * .03 + sin(t * 2.6 + i * 2.0) * .07, -.33 + sin(t * 3.7 + i * 1.3) * .07 * (.4 + fel), -.27 + cos(t * 2.9 + i) * .05) * ma; k *= clampf(arm * (.35 + .9 * fel), 0.0, 1.0); p = Vector3(s * .8, -.9, .3); b = Mens.handstand(i, Vector3(-s * .35, .35, -.8), Vector3(-s * .6, .7, 0)) if k > .5 else hb
		"luister": if i == (w.id % 2) and w.id % 3 == 0: d = mond + m.B[4] * Vector3(s * .02, -.075, -.125) * ma; p = Vector3(s * .5, -1, .2); b = Mens.handstand(i, Vector3(-s * .5, .8, .0), Vector3(0, .2, 1)) if k > .5 else hb
		"bak": if i == 1: d = sc + Vector3(-.06 + sin(t * 13.0) * .018, -.27 + absf(sin(t * 13.0)) * .02, -.40) * ma; p = Vector3(.8, -.8, .2); b = Mens.handstand(1, Vector3(-.6, .0, -.8), Vector3(-.8, .0, .6)) if k > .4 else hb
		"zwaai": if i == 1: d = sc + Vector3(.12 + sin(t * 10.0) * .06, .27, -.16) * ma; p = Vector3(.9, -.7, .1); b = Mens.handstand(1, Vector3(sin(t * 10.0) * .35, 1, -.05), Vector3(0, .05, -1)) if k > .4 else hb
		"bel": if i == 1: d = mond + m.B[4] * Vector3(.115, .035, -.045) * ma; p = Vector3(.8, -.8, .2); b = Mens.handstand(1, Vector3(-.15, .95, .15), Vector3(-1, 0, 0)) if k > .5 else hb
		"app": if i == 1: d = m.loc[2] * ma + m.B[2] * Vector3(.055, .04, -.31) * ma; p = Vector3(.8, -1, .2); b = Mens.handstand(1, Vector3(-.35, .65, -.65), Vector3(-.1, .7, .7)) if k > .5 else hb
		"schuil": d = mond + Vector3(s * .10, .26, -.02) * ma; p = Vector3(s, .1, .1); b = Mens.handstand(i, Vector3(-s * .8, .2, -.3), Vector3(0, -1, 0)) if k > .5 else hb
		"veeg": var z := sin(t * 2.4); d = m.loc[1] * ma + Vector3((.16 if i == 1 else -.04) + z * .10, (-.02 if i == 1 else .26), -.30 - .06 * absf(z)) * ma; p = Vector3(s, -.5, .3); b = Mens.handstand(i, Vector3(-s * .7, -.1, -.6), Vector3(0, .5, 1)) if k > .5 else hb
		"horloge": if i == 0: d = sc + Vector3(.10, -.20, -.30) * ma; p = Vector3(-.9, -.6, .2); b = Mens.handstand(0, Vector3(.9, .1, -.25), Vector3(0, -.75, -.6)) if k > .5 else hb
		"wijs": if i == 1: d = sc + Vector3(.02, .02, -.55) * ma; p = Vector3(.6, -1, .2); b = Mens.handstand(1, Vector3(0, .05, -1), Vector3(-1, 0, 0)) if k > .5 else hb
	return [h.lerp(d, k), p if k > .3 else pl, b]
static func bezem(w) -> void:
	var n := Node3D.new(); var st := StandardMaterial3D.new(); st.albedo_color = Color(.55, .40, .22); st.roughness = .7; var bo := StandardMaterial3D.new(); bo.albedo_color = Color(.28, .17, .08); bo.roughness = .95
	for q in [[CylinderMesh.new(), Vector3(0, .02, 0), st], [BoxMesh.new(), Vector3(0, -.78, 0), st], [BoxMesh.new(), Vector3(0, -.84, 0), bo]]:
		var x := MeshInstance3D.new(); x.mesh = q[0]; x.position = q[1]; x.material_override = q[2]; n.add_child(x)
	(n.get_child(0).mesh as CylinderMesh).top_radius = .012; (n.get_child(0).mesh as CylinderMesh).bottom_radius = .012; (n.get_child(0).mesh as CylinderMesh).height = 1.55; (n.get_child(1).mesh as BoxMesh).size = Vector3(.34, .04, .06); (n.get_child(2).mesh as BoxMesh).size = Vector3(.36, .10, .05); w.n.add_child(n); w.deel["bezem"] = n
static func tas(w) -> void:
	## boodschappentas: hangt aan de linkerhand en zwaait een beetje na
	var n := Node3D.new(); var st := StandardMaterial3D.new(); st.albedo_color = [Color(.70, .70, .66), Color(.10, .22, .42), Color(.12, .30, .16)][w.id % 3]; st.roughness = .55
	for q in [[Vector3(0, -.36, 0), Vector3(.30, .30, .15)], [Vector3(-.09, -.12, .03), Vector3(.012, .24, .012)], [Vector3(.09, -.12, .03), Vector3(.012, .24, .012)], [Vector3(0, -.005, .03), Vector3(.19, .014, .014)]]:
		var x := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = q[1]; x.mesh = b; x.position = q[0]; x.material_override = st; n.add_child(x)
	var gr := StandardMaterial3D.new(); gr.albedo_color = Color(.14, .33, .06); gr.roughness = .8; for i in 3: var x := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .018; c.bottom_radius = .010; c.height = .26; c.radial_segments = 8; x.mesh = c; x.position = Vector3(-.06 + i * .05, -.17, -.02); x.rotation = Vector3(.12, 0, .2 - i * .18); x.material_override = gr; n.add_child(x)      # prei
	w.n.add_child(n); w.deel["tas"] = n
static func tas_mee(w) -> void:
	var n = w.deel.get("tas"); if n == null or not is_instance_valid(n): return
	if w.deel.has("trekt"): n.position = w.n.transform.affine_inverse() * (w.deel.trekt as Vector3) + Vector3(0, .05, 0); n.rotation = Vector3(0, 0, sin(w.klok * 11.0) * .12); return
	if w.deel.has("oma"):      # de tas hangt aan de arm die ze niet om de jouwe heeft
		var h := 7; if w.deel.get("arm_om") != null and (w.n.transform.affine_inverse() * (w.deel.arm_om as Vector3)).x < 0.0: h = 10
		n.position = w.mens.loc[h] * w.mens.maat + Vector3(0, -.03, -.01); n.rotation = Vector3(sin(w.fase * TAU) * .08 * w.loop, PI / 2, 0); return
	var m = w.mens; n.position = m.loc[7] * m.maat + m.B[7] * Vector3(0, -.085, -.02) * m.maat; n.rotation = Vector3(sin(w.fase * TAU) * .10 * w.loop, PI / 2, sin(w.fase * TAU * 2.0) * .04 * w.loop); n.visible = w.af < 60.0
