extends SceneTree
## Botsproef in beeld: elke proef een auto, een obstakel, en foto's tijdens en na de klap.
class Nep:
	var d: Array = []; var vakken := {}; var avond := 0.0; var verkeer; var autos := {}
	func _dozen(_p): return d
	func geparkeerd(_d): return null
	func haal_weg(_r): pass
	func _bordje(_a, _b, _c, _d, _e, _f, _g): pass
	func duw_uit(p, _r): return p
	func duw_stil(p, _r): return p
	func speel(_a = 0, _b = 0, _c = 0, _d = 0): pass
	func straal(_a, _b): return 1.0
var V; var W := Nep.new(); var cam: Camera3D; var f := 0; var i := -1; var t := 0.0; var a; var b; var foto := 0; var shots := []; const DT := 1.0 / 60; var ob: MeshInstance3D; var wacht := 0; var N: Array; var S = null; var U; var K = null
func _initialize() -> void:
	seed(int(OS.get_environment("ZAAD")) if OS.get_environment("ZAAD") else 3); load("res://tests/nl_kijk.gd").toneel(self); root.get_child(root.get_child_count() - 1).position.y = -.07; V = load("res://scripts/nl_verkeer.gd").new(); root.add_child(V); V.wereld = W; V.botsen = load("res://scripts/nl_botsen.gd").new(); V.botsen.start(V); V.aantal = 0; cam = Camera3D.new(); cam.fov = 34; root.add_child(cam); V.kijk = cam; V.jebbe = Node3D.new(); V.jebbe.position = Vector3(320, 0, 61)
	V.knip_mesh = SphereMesh.new(); V.knip_mesh.radius = .04; V.knip_mesh.height = .08; V.nevel_mesh = QuadMesh.new(); V.nevel_mat = ParticleProcessMaterial.new(); V.jebbe.set_script(load("res://tests/nep_jebbe.gd"))
	for x in range(3, 8): for y in range(-1, 4): W.vakken[Vector2i(x, y)] = {"d": []}
	print("u1"); U = load("res://scripts/nl_buurt.gd").new(); U.jebbe = V.jebbe; U.wereld = W; U.verkeer = V; U.kijk = cam; root.add_child(U); U.set_process(false); print("u2")
	N = [["muur", 30], ["muur", 56], ["paal", 45], ["zijpaal", 40], ["half", 64], ["zij", 60], ["achter", 60], ["bus", 56], ["muur", 90], ["mens", 50], ["fiets", 45], ["fiets", 70], ["mens", 30], ["mens", 75]]
	if OS.get_environment("ALLEEN"): N = N.filter(func(x): return x[0] + str(x[1]) in OS.get_environment("ALLEEN").split(","))
func auto(x: float, z: float, yaw: float, v: float, ty: int, k: Color): var w = V.uit_parkeervak({"p": Vector3(x, 0, z), "yaw": yaw, "t": ty, "c": k, "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()}); w.vel = w.fwd * v; w.v = v; w.bestuurd = v > 0; return w
func blok(c: Vector2, m: Vector3) -> void:
	W.d = [AABB(Vector3(c.x - m.x / 2, 0, c.y - m.z / 2), m)]; ob = MeshInstance3D.new(); var q := BoxMesh.new(); q.size = m; ob.mesh = q
	if m.x < .5: var cy := CylinderMesh.new(); cy.top_radius = m.x / 2; cy.bottom_radius = m.x / 2; cy.height = m.y; ob.mesh = cy
	var mt := StandardMaterial3D.new(); mt.albedo_color = Color(.45, .42, .38); ob.material_override = mt; ob.position = Vector3(c.x, m.y / 2, c.y); root.add_child(ob)
func begin() -> void:
	i += 1; t = 0
	for w in V.wagens.duplicate(): V._weg(w)
	for q in V.botsen.brokken: q.queue_free()
	V.botsen.brokken.clear(); W.d = []; b = null; if S: S.queue_free(); S = null
	if K: K.queue_free(); K = null
	if true: if ob: ob.queue_free(); ob = null
	if i >= N.size(): return
	var n: String = N[i][0]; var v: float = N[i][1] / 3.6; var e := -PI / 2; var rood := Color(.32, .035, .035); var bl := Color(.045, .09, .20)
	match n:
		"muur": blok(Vector2(324, 61.6), Vector3(2, 1.6, 6)); a = auto(320.5, 61.6, e, v, 0, rood)
		"paal": blok(Vector2(324, 61.45), Vector3(.32, 3, .32)); a = auto(320.5, 61.6, e, v, 1, bl)
		"zijpaal": blok(Vector2(324, 61.6), Vector3(.32, 3, .32)); a = auto(322.3, 61.4, 0.0, 0, 0, rood); a.vel = Vector2(v, 0)
		"half": a = auto(320.5, 61.2, e, v * .5, 0, rood); b = auto(326.0, 62.0, -e, v * .5, 1, Color(.62, .62, .60))
		"zij": a = auto(320.5, 61.6, e, v, 1, bl); b = auto(324.4, 61.9, 0.0, 0, 0, rood)
		"achter": a = auto(320, 61.6, e, v, 0, rood); b = auto(325, 61.7, e, 0, 1, Color(.16, .165, .17))
		"mens", "fiets":
			a = auto(320.5, 61.6, e, v, 0, Color(.42, .43, .44)); a.bestuurd = true; var nm: String = ["truus", "sanne", "daan", "mei"][foto % 4]; S = load("res://scripts/nl_slachtoffer.gd").new(); root.add_child(S); var eig := Vector3(0, 0, -1.2 if n == "mens" else -4.0)
			if n == "mens": var m = load("res://scripts/nl_mens.gd").new(); print("m1"); var w = U._maak_loper(nm, 3, ""); print("m2"); w.p = Vector2(323.6, 61.7); w.dir = Vector2(0, -1); U._houding(w, .016); m = w.mens; print("m3"); S.maak(m, Transform3D(Basis.IDENTITY, Vector3(323.6, 0, 61.7)), func(_p): return eig, V, W)
			else:
				var x = load("res://scripts/nl_fiets.gd").new(); root.add_child(x); x.maak(nm, 5); x.position = Vector3(324.2, 0, 61.9); x.trap = 1.0; x.zet(true); var tf: Transform3D = x.transform; S.maak(x.mens, tf, func(_p): return eig, V, W); K = load("res://scripts/nl_slachtoffer.gd").Wrak.new(); root.remove_child(x); root.add_child(K); K.add_child(x); x.lamp.visible = false; x.telnode.visible = false; K.maak(x, tf, eig, V, W)
			S.auto_v = v; print("m4")
		"bus": blok(Vector2(324, 61.6), Vector3(2, 1.6, 6)); a = auto(320.5, 61.6, e, v, 2, Color(.62, .62, .6))
func _process(_d: float) -> bool:
	f += 1
	if f < 3: return false
	if i < 0: begin()
	if wacht > 0:
		wacht -= 1
		if wacht == 0:
			root.get_texture().get_image().save_png("/tmp/kf/%02d.png" % foto); foto += 1
			if t > (2.4 if not S else 24.9): begin()
		return false
	if i >= N.size(): return true
	var klaar := false
	var tijden: Array = [.22, 2.45] if not S else [8.0, 25.0]
	if S and t > .3: a.bestuurd = false
	while not klaar:
		V.tik(DT); t += DT
		if S: S.tik(DT, Vector3(320, 0, 61))
		if K: K.tik(DT)
		for q in tijden: if t - DT < q and t >= q: klaar = true
		if t > tijden[-1]: klaar = true
	var p := Vector3(a.pos.x, .7, a.pos.y); if b: p = (p + Vector3(b.pos.x, .7, b.pos.y)) * .5
	var hoek: Vector3 = Vector3(2.6, 2.3, 5.2) if N[i][0] in ["muur", "bus"] else (Vector3(3.6, 2.4, 5.0) if not b else Vector3(1.0, 3.4, 7.0))
	if S:
		p = S.mens.P[0].lerp(Vector3(a.pos.x, .7, a.pos.y), .4) if t < 1 else S.mens.P[0].lerp(S.mens.P[2], .3); hoek = Vector3(1.4, 2.1, 1.5) if t < 9 else Vector3(-.4, 1.5, -1.3)
		if t > 1: print(S.rapport().replace("\n", " ; "))
	if N[i][0] == "zij": hoek = Vector3(-4.5, 2.6, 4.5); if t > 1: p = Vector3(b.pos.x, .7, b.pos.y)
	cam.position = p + hoek * (1.15 if t < 1 else .95); cam.look_at(p); if t > 1: print(N[i], " kort ", a.kort.map(func(x): return snappedf(x, .01)), " weg ", a.weg, " wielen ", a.wiel_weg, " brok ", V.botsen.brokken.map(func(q): return [snappedf(q.position.y, .01), q.slaap, snappedf(q.vel.length(), .1)]))
	wacht = 3; return false
