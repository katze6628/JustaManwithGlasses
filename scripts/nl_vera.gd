extends Node3D
## Vera. Je komt haar één keer tegen: straalbezopen op haar scooter, en dan ernaast. Haar been is doormidden en ze houdt jouw been vast.
## Helpen, losrukken of gewoon doorlopen: alles mag.
const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_stemtekst.gd"); const Mens := preload("res://scripts/nl_mens.gd"); const Wereld := preload("res://scripts/nl_wereld.gd"); const Verkeer := preload("res://scripts/nl_verkeer.gd"); const Vies := preload("res://scripts/nl_vies.gd")
var g; var spel; var st := ""; var t := 0.0; var klok := 0.0; var wacht := 240.0; var geweest := false; var L = null; var s = null; var sc: Node3D; var mo: AudioStreamPlayer3D; var wal := 0.0; var v := 8.5; var x0 := 0.0; var valz := 0.0; var zeg_t := 0.0; var plek := Vector3.ZERO; var los := false; var sv := Vector2.ZERO; var srol := 0.0; var ei := 0; var vast_t := 0.0; var been_t := 0.0; var weg_ := false; var getik := 0.0
func start(m, sp) -> void: g = m; spel = sp; wacht = randf_range(200.0, 420.0)
func _jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func _zeg(k: String, hard := 3.0) -> float:
	var bij = s if s and is_instance_valid(s) else (L.n if L else null); if bij == null: return 0.0
	var a = Stem.speel("ve_" + k, bij, .5 if s else 1.6, hard); g.rijder.zeg("Vera: \"%s\"" % T.VERA[k], 4.0); return a.stream.get_length() if a else 2.5
func _vrij_plek() -> Dictionary:
	## een recht stuk straat waar ze op je af kan komen
	var jp := _jp(); var k := Vector2i(roundi(jp.x / 60.0), floori(jp.y / 120.0)); var cx := k.x * 60.0
	if absf(jp.x - cx) > 8.5 or not Verkeer.arm(k, 2) or not Verkeer.straat(k, 2) in ["70", "30", "nieuw", "hoofd"]: return {}
	for r in ([1.0, -1.0] if g.jebbe.rotation.y > 0 else [-1.0, 1.0]):
		var x: float = cx + clampf(jp.x - cx, -.7, .7); var z0: float = jp.y - r * 46.0; var goed := true
		for i in 25: var p := Vector3(x, 0, lerpf(z0, jp.y + r * 3.0, i / 24.0)); if not g.wereld.vakken.has(Vector2i(roundi(p.x / 60.0), roundi(p.z / 120.0))) or g.wereld.duw_stil(p, .55).distance_to(p) > .01 or Wereld.hoogte(p) < g.buurt.NAT: goed = false; break
		for w in g.verkeer.wagens: if absf(w.midden().x - x) < 2.6 and (w.midden().y - z0) * r > -8.0 and (w.midden().y - jp.y) * r < 9.0: goed = false
		if not goed: continue
		var b := Vector3(x, 1.3, z0); if g.cam.is_position_in_frustum(b) and g.wereld.straal(g.cam.global_position, b) > .95: continue
		return {"x": x, "z": z0, "r": r}
	return {}
func komt() -> bool:
	if geweest or L != null: return false
	var q := _vrij_plek(); if q.is_empty(): return false
	geweest = true; st = "rijdt"; t = 0.0; x0 = q.x; ei = int(q.r); valz = _jp().y - q.r * 6.5; v = 8.5; L = g.buurt._maak_loper("vera", 8812, ""); g.buurt._weg_kleding(L, Color(.42, .05, .13), 0.0, Color(.20, .24, .34)); L.vast = false; L.p = Vector2(q.x, q.z); L.dir = Vector2(0, q.r); L.h = Wereld.hoogte(Vector3(q.x, 0, q.z)); L.punten = PackedVector2Array([L.p, L.p + L.dir * 60.0]); L.i = 1; L.deel["stuurt"] = _rijdt; g.buurt.lopers.append(L)
	sc = Node3D.new(); add_child(sc); var m := MeshInstance3D.new(); m.mesh = load("res://assets/slager/scooter.res"); var mt := StandardMaterial3D.new(); mt.vertex_color_use_as_albedo = true; mt.vertex_color_is_srgb = true; mt.roughness = .27; mt.metallic_specular = .6; mt.clearcoat_enabled = true; mt.clearcoat = .6; m.material_override = mt; m.visibility_range_end = 140.0; sc.add_child(m)
	var la := SpotLight3D.new(); la.position = Vector3(0, 1.0, -.54); la.spot_range = 16.0; la.spot_angle = 26.0; la.light_energy = 3.0 if g.dag.uur < 7.5 or g.dag.uur > 18.0 else .4; la.light_color = Color(1, .92, .75); la.name = "lamp"; sc.add_child(la)
	mo = AudioStreamPlayer3D.new(); mo.stream = load("res://assets/geluid/scooter.res"); mo.unit_size = 7.0; mo.max_distance = 90.0; mo.bus = "Effecten" if AudioServer.get_bus_index("Effecten") >= 0 else "Master"; sc.add_child(mo); mo.play(); _rijdt(L, 0.0); return true
func _rijdt(w, dt: float) -> void:
	if w != L or st != "rijdt": w.deel.erase("stuurt"); return
	w.klok += dt; t += dt; var rest: float = (valz - w.p.y) * ei; var dronk := 1.0 + clampf(1.0 - rest / 18.0, 0.0, 1.0) * 1.1
	var zx := x0 + (sin(t * 1.55) * .62 + sin(t * 3.7) * .16) * minf(1.0, rest / 6.0 + .35); var dx: float = zx - w.p.x; w.p.y += v * ei * dt; w.p.x = zx; w.dir = w.dir.lerp(Vector2(clampf(dx / maxf(dt, .001) / v, -.35, .35), ei).normalized(), 1.0 - exp(-dt * 8.0)).normalized(); w.v = v; w.h = Wereld.hoogte(Vector3(w.p.x, 0, w.p.y))
	wal = lerpf(wal, clampf(-dx * 26.0 * ei, -.30, .30) * dronk + sin(t * 9.0) * .10 * (dronk - 1.0), 1.0 - exp(-dt * 7.0)); var tf := Transform3D(Basis(Vector3.UP, atan2(-w.dir.x, -w.dir.y)) * Basis(Vector3.BACK, wal), Vector3(w.p.x, w.h + absf(sin(t * 23.0)) * .004, w.p.y)); w.n.transform = tf; sc.global_transform = w.n.global_transform; mo.pitch_scale = .95 + .10 * sin(t * 1.3) + .25 * (dronk - 1.0)
	_houding(w.mens, dt)
	if rest < 34.0 and getik < 1.0: getik = 1.0; _zeg("zing", 5.0)
	if rest <= 0.0: _valt()
func _houding(m, dt: float) -> void:
	## op de scooter: voeten op de plank, handen aan het stuur, hoofd ergens anders
	var z := sin(t * 1.9); m.romp(Vector3(.02 * z, .875, .27), Vector3(-4, 0, 0), Vector3(-6, 4 * z, 5 * z), Vector3(-8, 3 * z, 4 * z), Vector3(4 + 10 * sin(t * 1.1), 26.0 * sin(t * .9), 12 * z)); m.mond = maxf(m.mond, Stem.mond(L.n)); m.ogen(maxf(dt, .001))
	for i in 2:
		var sd := -1.0 if i == 0 else 1.0; m.been(i, Vector3(sd * .115, .415, -.19), Vector3(sd * .25, .5, -1), Basis(Vector3.UP, -sd * .12)); m.arm(i, Vector3(sd * .275, 1.075, -.325), Vector3(sd * .9, -1, .4), Mens.handstand(i, Vector3(-sd * .15, -.35, -1), Vector3(0, -1, .3)))
	m.klaar()
func _valt() -> void:
	## het voorwiel klapt om, de scooter gaat onderuit en zij gaat rechtdoor
	var jp := _jp(); var naar: Vector2 = (jp - L.p); naar = naar.normalized() if naar.length() > .3 else L.dir; var r3 := Vector3(naar.x, 0, naar.y); var sc_p: Vector2 = L.p; sv = L.dir * v * .92; srol = 0.0; st = "ligt"; t = 0.0; L.deel.erase("stuurt"); L.v = 0.0
	s = g.buurt.omver(L, null, Vector3(L.dir.x, 0, L.dir.y) * v * .26 + r3 * clampf(jp.distance_to(sc_p) * .55, 1.4, 3.0) + Vector3(0, 1.1, 0)); L = null; s.set_meta("straat", true); s.set_meta("vera", true); s._breek(0, true, 7.0); s.letsel["been0"].door = "scooter op het been"; s._schaaf(1, 5.0) if s.has_method("_schaaf") else null; s._iss()
	g.sfx.speel("glij", sc.global_position, 4, .9); g.sfx.speel("metaal", sc.global_position, 3, .9); g.sfx.speel("krak", s.mens.P[10], 6, .7); g.rijder.schud = maxf(g.rijder.schud, .5); mo.stop(); zeg_t = 1.9; plek = Vector3.INF
func _scooter(dt: float) -> void:
	if sc == null or not is_instance_valid(sc): return
	srol = move_toward(srol, 1.0, dt * 2.6); var u := srol * srol; var vv := sv.length(); if vv > .05: sv = sv.normalized() * maxf(0.0, vv - dt * 5.6)
	var p := sc.global_position; var n := Vector3(p.x + sv.x * dt, 0, p.z + sv.y * dt)
	if s and is_instance_valid(s) and srol > .25:      # hij schuift van haar af, niet door haar heen
		var as_ := Vector3(sc.global_basis.z.x, 0, sc.global_basis.z.z).normalized()
		for i in [0, 1, 2, 4, 5, 7, 8, 10, 11, 13, 14]:
			var q: Vector3 = s.mens.P[i]; q.y = 0; var bij: Vector3 = n + as_ * clampf((q - n).dot(as_), -.80, .80); var w := bij - q; var rr := .52 if i < 3 else .40
			if w.length() < rr: n += (w.normalized() if w.length() > .02 else as_.cross(Vector3.UP)) * minf(rr - w.length(), dt * 2.2)
	var d: Vector3 = g.wereld.duw_stil(n, .35)
	if d.distance_to(n) > .02 and vv > .6: sv = sv.bounce(Vector2(d.x - n.x, d.z - n.z).normalized()) * .35; g.sfx.speel("metaal", p, 2, .8)
	if vv > .5 and u > .8 and fmod(klok, .05) < dt: spel.overal.spat(p + Vector3(0, .05, 0), Color(1, .62, .20), 5, 1.6, .004)
	var y := sc.rotation.y + dt * vv * .32; sc.global_transform = Transform3D(Basis(Vector3.UP, y) * Basis(Vector3.BACK, lerpf(wal, 1.44, u)), Vector3(d.x, Wereld.hoogte(d) + .20 * u, d.z))
	if g.jebbe.visible and not g.verkeer.rijdt and st != "":      # je loopt er niet doorheen
		var l: Vector3 = sc.global_transform.affine_inverse() * (g.jebbe.position + Vector3(0, .2, 0)); var f: Vector3 = Vector3(sc.global_basis.z.x, 0, sc.global_basis.z.z).normalized(); var o: Vector3 = g.jebbe.position - sc.global_position; o.y = 0; var la := clampf(o.dot(f), -.75, .75); var zy: Vector3 = o - f * la + sc.global_basis.y * -.45 * Vector3(1, 0, 1)
		if zy.length() < .58 and zy.length() > .01: var nw: Vector3 = g.jebbe.position + zy.normalized() * (.58 - zy.length()); g.jebbe.position.x = nw.x; g.jebbe.position.z = nw.z
func na(dt: float) -> void:
	klok += dt
	if st == "": _wacht(dt); return
	if st == "rijdt":
		if L == null or not L in g.buurt.lopers or not is_instance_valid(L.n): _klaar()
		return
	t += dt; zeg_t -= dt; _scooter(dt)
	if s == null or not is_instance_valid(s) or not s in g.buurt.slacht: _laat(); s = null; if sc and _jp().distance_to(Vector2(sc.position.x, sc.position.z)) > 110.0: _klaar()
	if s == null: return
	var af: float = _jp().distance_to(Vector2(s.mens.P[0].x, s.mens.P[0].z)); var wakker: bool = s.bewust > .5 and not s.dood
	match st:
		"ligt":
			if wakker and zeg_t < 0.0 and af < 30.0: zeg_t = _zeg(["been", "ho", "help", "been2"][mini(int(getik) - 1, 3)] if getik < 5.0 else ["help", "zat"][randi() % 2], 7.0) + (.5 if getik < 3.0 else randf_range(3.0, 7.0)); getik += 1.0
			if wakker and not los and s.gebeld <= 0.0 and t > 2.2 and af < 1.45 and g.jebbe.kan_iets() and not g.verkeer.rijdt and spel.keuzes.is_empty(): _grijpt()
			elif los and not weg_ and af > 6.0 and s.gebeld <= 0.0 and wakker: weg_ = true; _zeg("weg", 7.0); zeg_t = 6.0
			elif af > 9.0 and t > 8.0 and not weg_ and s.gebeld <= 0.0 and wakker: weg_ = true; _zeg("weg", 7.0); zeg_t = 6.0
		"vast": _houdt(dt, af, wakker)
		"help": _helpt(dt, af, wakker)
func _wacht(dt: float) -> void:
	if geweest: return
	wacht -= dt; if wacht > 0.0: return
	wacht = 2.5; if g.verkeer.rijdt or spel.film.bezig or g.jebbe.ligt() or not g.jebbe.kan_iets() or spel.keuzes.size() or spel.geweld.strijd > 0.0 or not spel.schuld.leeft("vera"): return
	if g.net.aan():
		if not g.net.is_host(): return
		for q in g.net.spelers.values(): if (q.p as Vector2).distance_to(_jp()) < 90.0: return
	komt()
func _enkel() -> Vector3:
	var a: Vector3 = g.jebbe.position; a.y = g.houder.global_position.y; var h: Vector3 = s.mens.P[8]; var r := (h - a); r.y = 0.0; return a + r.normalized() * .07 + Vector3(0, .17, 0)
func _grijpt() -> void:
	st = "vast"; t = 0.0; vast_t = 0.0; plek = g.jebbe.position; g.sfx.speel("blok", plek, -4, .8); zeg_t = _zeg("been" if getik < 2.0 else "los", 7.0) + 1.0; getik = maxf(getik, 2.0)
	spel._kies([["Haar helpen", _help], ["Je losrukken", _ruk]], "Vera heeft je been vast.", 25.0, func(): _los("Haar hand glijdt van je schoen."))
func _reik(dt: float) -> void:
	## haar hand om jouw enkel; de rest van haar arm gaat mee
	s.rest = 0.0; if s.has_method("ontdooi"): s.ontdooi()
	var i := 0 if (s.mens.P[5] as Vector3).distance_to(g.jebbe.position) < (s.mens.P[8] as Vector3).distance_to(g.jebbe.position) else 1; var d := _enkel(); var h: int = 5 + i * 3; s.mens.P[h] = (s.mens.P[h] as Vector3).move_toward(d, dt * 3.0)
func _houdt(dt: float, af: float, wakker: bool) -> void:
	if not wakker or g.jebbe.ligt() or g.verkeer.rijdt or af > 3.2: _los(""); return
	_reik(dt); var j: Vector3 = g.jebbe.position; var o := j - plek; o.y = 0
	if o.length() > .16: j = plek + o.normalized() * .16; g.jebbe.position.x = j.x; g.jebbe.position.z = j.z; vast_t += dt
	if zeg_t < 0.0: zeg_t = _zeg(["los", "been2", "help", "zat"][randi() % 4], 6.0) + randf_range(1.0, 2.5)
	if vast_t > 3.5: _ruk()      # blijven lopen is ook losrukken
func _ruk() -> void:
	if st != "vast": return
	g.sfx.speel("glij", g.jebbe.position, -6, 1.3); _los("Je trekt je been los. Ze heeft je veter nog."); los = true
func _los(tekst: String) -> void:
	if st != "vast": return
	if spel.keuzes.size(): spel._kies([])
	st = "ligt"; t = 3.0; los = true; zeg_t = 2.0; if tekst != "": g.rijder.zeg(tekst, 3.5)
func _laat() -> void:
	if st in ["vast", "help"]: if spel.keuzes.size() and st == "vast": spel._kies([])
	if st == "help": _overeind()
	st = "ligt"
func _overeind() -> void:
	var j = g.jebbe; j.hand_w = 0.0; for i in 2: j.hand_doel[i] = Vector3.ZERO
	if j.clip_name == "breekarm": j.clip = {}; j.clip_name = ""; j.zet(j.S.VRIJ)
func _help() -> void:
	if s == null or st != "vast": return
	st = "help"; t = 0.0; been_t = 0.0; var m: Vector3 = (s.mens.P[10] as Vector3).lerp(s.mens.P[11], .5); m.y = 0; var p := g.jebbe.position as Vector3; var bs := -INF
	for i in 16:      # naast haar gaan zitten waar niets van haar en niets van de scooter ligt
		var q: Vector3 = m + Vector3(.66, 0, 0).rotated(Vector3.UP, i * TAU / 16.0); var w: Vector3 = g.wereld.duw_stil(q, .28); w.y = 0; var sc_ := -w.distance_to(q) * 6.0 - w.distance_to(g.jebbe.position) * .12
		for k in 15: var z: Vector3 = s.mens.P[k]; z.y = 0; sc_ -= maxf(0.0, .52 - z.distance_to(w)) * 3.0
		if is_instance_valid(sc): var as_ := Vector3(sc.global_basis.z.x, 0, sc.global_basis.z.z).normalized(); var c := sc.global_position; c.y = 0; sc_ -= maxf(0.0, .75 - (c + as_ * clampf((w - c).dot(as_), -.8, .8)).distance_to(w)) * 3.0
		if sc_ > bs: bs = sc_; p = w
	g.jebbe.verplaats(p, atan2(p.x - m.x, p.z - m.z), .4); g.jebbe.wil.move = Vector3.ZERO; g.jebbe.clip = {}; g.jebbe.zet(g.jebbe.S.DOET); g.jebbe.speel("breekarm")
	if s.gebeld <= 0.0: g.net.mensen.neem(s); s.gebeld = .1; s.hulp = true
	spel.buur.mening["vera"] = 1.0; zeg_t = 2.4; g.rijder.zeg("\"112, wie wilt u spreken?\"  Je klemt de telefoon onder je kin en houdt haar been stil.", 5.0)
func _helpt(dt: float, af: float, wakker: bool) -> void:
	var j = g.jebbe
	if j.ligt() or af > 3.0 or j.clip_name != "breekarm" or s.meegenomen or spel.ambu.r != null and spel.ambu.r.st in ["til", "terug", "in"]: _laat(); los = true; return
	if j.wil.move.length() > .5 and t > 1.2: _laat(); los = true; g.rijder.zeg("Je laat haar been los. Ze zegt niets. Dat is erger.", 4.0) if wakker else null; return
	been_t += dt; var kn: Vector3 = s.mens.P[10]; var en: Vector3 = s.mens.P[11]; j.hand_w = move_toward(j.hand_w, 1.0, dt * 2.5); var hv := Vector3(0, g.houder.position.y, 0); for i in 2: j.hand_doel[i] = kn.lerp(en, .22 if i else .80) + Vector3(0, .06, 0) - hv
	if zeg_t < 0.0 and wakker: var k: String = ["stil", "bel", "dank", "zat"][mini(int(getik - 2.0), 3)] if getik < 6.0 else ["zat", "stil"][randi() % 2]; getik += 1.0; zeg_t = _zeg(k, 5.0) + randf_range(2.5, 6.0)
func _klaar() -> void:
	if is_instance_valid(sc): sc.queue_free()
	sc = null; L = null; s = null; st = ""; mo = null
func wat() -> Array:
	if st == "help": return ["ve_los", "E   haar been loslaten"]
	return []
func doe(_k: String) -> void: if st == "help": _laat(); los = true
