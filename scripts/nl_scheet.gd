extends Control
## Scheten (X). Tikken is een kleintje, inhouden is persen: hoe langer, hoe groter. Te lang persen is een gok.
## Iedereen in de wolk reageert: weglopen, iets roepen, kokhalzen. Ook in De Uitbuiter, bij Ruby en in de auto.
const Vies := preload("res://scripts/nl_vies.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const Pl := preload("res://scripts/nl_plekken.gd"); const Fighter := preload("res://scripts/fighter.gd"); const O_ := preload("res://scripts/nl_menudelen.gd")
const STRAAL := [1.8, 3.2, 5.5, 9.0]; const VOL := .35; const ROOD := 2.1; const MAX := 3.0
var g; var spel; var vast := Callable(); var pers := -1.0; var rust := 0.0; var klok := 0.0; var groen := 0.0; var waas: ColorRect; var straks: Array = []; var zieken: Array = []; var laatste := {}
func start(m, s) -> void:
	g = m; spel = s; mouse_filter = MOUSE_FILTER_IGNORE; waas = ColorRect.new(); waas.color = Color(.42, .50, .12, 0); waas.mouse_filter = MOUSE_FILTER_IGNORE; add_child(waas)
func kan() -> bool: return rust <= 0.0 and pers < 0.0 and not spel.plassen.bezig and not spel.film.bezig and not spel.kaart.groot and not g.jebbe.ligt() and not (g.roof and g.roof.bezig)
func druk() -> void:
	if kan(): pers = 0.0
func _los() -> void:
	## toets losgelaten: hoe lang is er geperst
	var k := 0 if pers < VOL else (1 if pers < 1.1 else (2 if pers < ROOD else 3)); var mis: bool = k == 3 and randf() < lerpf(.30, .85, (pers - ROOD) / (MAX - ROOD)); pers = -1.0; rust = [.7, 1.1, 2.0, 4.0][k]; laat(k, mis)
func laat(k: int, mis := false) -> void: spel.meld("scheet", {"k": k, "z": randi() % 2, "mis": mis})
func na(dt: float) -> void:
	klok += dt; rust -= dt; position = Vector2.ZERO; size = get_viewport_rect().size
	if pers >= 0.0:
		var in_: bool = vast.call() if vast.is_valid() else Input.is_physical_key_pressed(KEY_X)
		if spel.film.bezig or g.jebbe.ligt(): pers = -1.0
		else:
			pers += dt
			if pers > VOL and not g.verkeer.rijdt: _houding("pers")
			if pers > VOL and pers - dt <= VOL: g.sfx.speel("pers%d" % (randi() % 3), g.jebbe.position + Vector3(0, 1.5, 0), -8, .9)
			if not in_ or pers >= MAX: _los()
	elif g.jebbe.clip_name in ["pers", "scheet"] and g.jebbe.state == Fighter.S.DOET and (g.jebbe.clip_name == "pers" or g.jebbe.clip_t > .75): g.jebbe.clip = {}; g.jebbe.clip_name = ""; g.jebbe.zet(Fighter.S.VRIJ)
	for q in straks: q[0] -= dt
	while straks.any(func(q): return q[0] <= 0.0):
		for i in straks.size(): if straks[i][0] <= 0.0: var f: Callable = straks[i][1]; straks.remove_at(i); f.call(); break
	_ziek(dt); groen = maxf(0.0, groen - dt * .16); waas.size = size; waas.color.a = clampf(groen, 0, 1) * (.20 + .05 * sin(klok * 2.3)); queue_redraw()
func _houding(n: String) -> void:
	var j = g.jebbe
	if j.clip_name == n and j.state == Fighter.S.DOET: return
	if j.state in [Fighter.S.VRIJ, Fighter.S.DOET]: j.clip = {}; j.zet(Fighter.S.DOET); j.speel(n)
func _draw() -> void:
	if pers < .12: return
	var b := 260.0; var p := Vector2(size.x * .5 - b * .5, size.y - 150); var x := clampf(pers / MAX, 0, 1); var tr := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * maxf(0.0, pers - 1.1) * 1.6; p += tr
	draw_style_box(O_.vlak(Color(0, 0, 0, .6), 7), Rect2(p - Vector2(5, 5), Vector2(b + 10, 22))); draw_rect(Rect2(p.x + b * ROOD / MAX, p.y, b * (1 - ROOD / MAX), 12), Color(.45, .08, .05, .8)); draw_rect(Rect2(p, Vector2(b * x, 12)), Color(.60, .72, .22) if pers < ROOD else Color(.42, .22, .08)); draw_string(O_.letter(true), p + Vector2(0, -14), "Persen" if pers < ROOD else "Dit is een risico", HORIZONTAL_ALIGNMENT_CENTER, b, 17, O_.WIT)
# ------------------------------------------------------------------ iedereen ziet, hoort en ruikt hetzelfde
func gebeurt(d: Dictionary, wie: int) -> void:
	var k := clampi(int(d.get("k", 0)), 0, 3); var z := clampi(int(d.get("z", 0)), 0, 1); var mis: bool = bool(d.get("mis", false)) and k == 3; var ik_: bool = wie == spel.ik(); var s = null if ik_ else g.net.spelers.get(wie)
	if not ik_:      # een ander kan dit niet eindeloos spammen
		if s == null or klok - float(laatste.get(wie, -9.0)) < .5: return
		laatste[wie] = klok
	var kar: String = g.karakter if ik_ else s.kar; var w = (g.rijder.auto if g.rijder.auto else g.rijder.mee) if ik_ else (s.auto if s.auto else s.mee)
	if w != null and (not is_instance_valid(w.n)): w = null
	var p: Vector3 = Vector3(w.pos.x, 0, w.pos.y) if w else (g.jebbe.position if ik_ else Vector3(s.p.x, 0, s.p.y)); var af := Vector2(p.x - g.jebbe.position.x, p.z - g.jebbe.position.z).length()
	if af > 90.0: return
	var bij: Node3D = w.n if w else (g.jebbe if ik_ else s.lijf.n); var h := .8; var geluid: int = [0, 2, 3 + z, 5][k] if k else z
	if k == 1: geluid = 1 + z
	Stem.speel("scheet_%d" % geluid, bij, h, [-9.0, -4.0, 1.0, 4.0][k])
	var rug: Vector3 = Vector3.ZERO if w else (g.jebbe.global_basis.z if ik_ else s.lijf.n.global_basis.z)
	if w: _wolk(w.n, Vector3(0, .95, .2), k, 5.0 + k * 3.0)
	else:
		_wolk(spel.vies.get_parent(), spel.vies.get_parent().to_local(p + Vector3(0, g.wereld.hoogte(p) + .85, 0) + rug * .25), k, 3.0 + k * 2.0)
		if ik_ and k >= 1 and not g.verkeer.rijdt: _houding("scheet")
	var samen_in: bool = w != null and (w == g.rijder.auto or w == g.rijder.mee)
	if samen_in or not w and af < STRAAL[k] * .6: groen = maxf(groen, ([.0, .35, .8, 1.2] if samen_in else [.0, .0, .45, .9])[k])
	if samen_in and k >= 2: g.rijder.schud = maxf(g.rijder.schud, .10 * k)
	if mis: _ongeluk(p, rug, bij if not w else null, ik_, s)
	# wie het liet: een droge opmerking. Is er een andere speler bij, dan reageert die
	var ander := ""; var ander_n: Node3D = null
	if ik_:
		for i in g.net.spelers: var q = g.net.spelers[i]; if q.klaar and (w != null and (q.auto == w or q.mee == w) or w == null and not q.auto and not q.mee and q.p.distance_to(Vector2(p.x, p.z)) < STRAAL[k]): ander = q.kar; ander_n = q.auto.n if q.auto else (q.mee.n if q.mee else q.lijf.n)
	elif samen_in or not w and not g.verkeer.rijdt and af < STRAAL[k]: ander = g.karakter; ander_n = w.n if w else g.jebbe
	var len_: float = [.5, .9, 1.9, 3.5][k]
	if mis: _straks(len_ + .3, bij, "film_%s_oeps" % kar)
	elif k >= 1 and randf() < .6 or k == 3: _straks(len_ + .2, bij, "film_%s_scheet" % kar)
	if ander != "" and k >= 1 and ander != kar: _straks(len_ + 3.4, ander_n, "film_%s_ruik" % ander)
	_buurt(p, k, len_ if k < 2 else len_ * .6, w != null)
	if not w: _figuren(p, k, len_ * .7)
func _straks(t: float, bij: Node3D, zin: String, vol := 0.0) -> void: var id := bij.get_instance_id(); straks.append([t, func(): _zeg(id, zin, vol)])
func _zeg(id: int, zin: String, vol: float) -> void:
	var n = instance_from_id(id)
	if n is Node3D and n.is_inside_tree(): Stem.speel(zin, n, 1.6, vol); _tekst(n, zin)
func _tekst(n: Node3D, zin: String) -> void:
	var a := zin.split("_"); var t: String = Stem.FILM.get(a[1], {}).get(a[2], "") if a.size() == 3 else ""
	if t == "": return
	var l := Label3D.new(); l.text = t; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.pixel_size = .0021; l.font_size = 44; l.outline_size = 14; l.width = 620; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.modulate = Color(1, .97, .88); n.add_child(l); l.position.y = 2.1; var tw := l.create_tween(); tw.tween_interval(3.2); tw.tween_property(l, "modulate:a", 0.0, .4); tw.parallel().tween_property(l, "outline_modulate:a", 0.0, .4); tw.tween_callback(l.queue_free)
func _wolk(o: Node3D, p: Vector3, k: int, duur: float) -> void:
	if k == 0: return
	var d := Vies.damp(o, p, Color(.52, .56, .16, [.0, .12, .20, .27][k]), [0, 16, 34, 60][k], [.0, .22, .35, .5][k]); d.lifetime = [1, 1.6, 2.6, 3.6][k]; var m: ParticleProcessMaterial = d.process_material; m.spread = 70; m.scale_min = 1.5 + k; m.scale_max = 3.0 + k * 2.2; m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = .06 + .10 * k; d.visibility_aabb = AABB(Vector3(-6, -3, -6), Vector3(12, 9, 12)); var id := d.get_instance_id()
	straks.append([duur, func(): _uit(id)]); straks.append([duur + 4.0, func(): Vies._op(id)])
func _uit(id: int) -> void:
	var d := instance_from_id(id) as GPUParticles3D
	if d: d.emitting = false
func _ongeluk(p: Vector3, rug: Vector3, bij, ik_: bool, s) -> void:
	var gr := p + Vector3(0, g.wereld.hoogte(p), 0); spel.overal.spat(gr + Vector3(0, .8, 0) + rug * .2, Vies.STRONT, 50, 1.6, .005)
	if bij == null: return
	var pl: MeshInstance3D = spel.overal.plas(gr + rug * .30 + Vector3(0, .004, 0), Color(.17, .085, .03)); pl.visible = true; Vies.groei(pl, .30, .34); var id := pl.get_instance_id(); straks.append([60.0, func(): Vies._op(id)])
	# een bruine plek op de broek, tot die is opgedroogd
	var sk: Skeleton3D = g.jebbe.skel if ik_ else s.lijf.mens.skel; var at := BoneAttachment3D.new(); at.bone_name = Fighter.BONES[0]; sk.add_child(at); var de := Vies.smeer(at, Vector3(0, -.07, .16), Vector3(0, 0, -1), .26, 1, 1); de.modulate.a = 1.0; de.size.y = .22; var ia := at.get_instance_id(); straks.append([90.0, func(): Vies._op(ia)])
# ------------------------------------------------------------------ de omgeving
func _buurt(p: Vector3, k: int, t0: float, in_auto: bool) -> void:
	var c := Vector2(p.x, p.z); var R: float = STRAAL[k] * (.35 if in_auto else 1.0); var eigen: Array = g.net.spelers.values().map(func(s): return s.lijf); var l := []
	for w in g.buurt.lopers: if not w in eigen and w.n.visible and w.p.distance_to(c) < R and not w.deel.has("kijkt") and not w.deel.has("ziek"): l.append(w)
	l.sort_custom(func(a, b): return a.p.distance_to(c) < b.p.distance_to(c)); var n := 0
	for w in l:
		var af: float = w.p.distance_to(c); var ww = w; var ziek: bool = k >= 2 and n == 0 and af < 3.6; var zegt := n < 2 and k >= 1; straks.append([t0 + af * .22 + n * .25, func(): _ruikt(ww, c, k, ziek)]); _straks(t0 + af * .22 + n * 2.6 + (2.8 if ziek else .5), w.n, "film_%s_stink" % w.mens.naam) if zegt else null; n += 1
	if k >= 2: for w in g.buurt.fietsers: if w.c.distance_to(c) < R and n < 2: _straks(t0 + .4, w.x, "film_%s_stink" % w.x.mens.naam); n += 1
func _ruikt(w, c: Vector2, k: int, ziek: bool) -> void:
	if not w in g.buurt.lopers or not is_instance_valid(w.n): return
	g.net.mensen.neem(w); w.deel["schrik"] = 1.0
	if k == 0: return
	if ziek: w.deel["ziek"] = 1.0; zieken.append({"w": w, "t": 0.0, "v0": w.v0, "c": c, "plas": 0, "geluid": false}); w.v0 = 0.0; w.v = 0.0; return
	_vlucht(w, c, k)
func _vlucht(w, c: Vector2, k: int) -> void:
	g.net.mensen.neem(w); var weg: Vector2 = (w.p - c).normalized() if w.p.distance_to(c) > .1 else -w.dir; w.deel["spring"] = [weg, .75]
	if w.vast: return
	var o: float = w.v0; w.v0 = maxf(o * 1.35, 2.0); straks.append([5.0 + k * 2.0, func(): _rustig(w, o)])
func _rustig(w, o: float) -> void: if w in g.buurt.lopers: w.v0 = o
func _ziek(dt: float) -> void:
	for q in zieken.duplicate():
		var w = q.w; q.t += dt
		if not w in g.buurt.lopers or not is_instance_valid(w.n): zieken.erase(q); continue
		w.deel["buig"] = smoothstep(0.0, .7, q.t) * (1.0 - smoothstep(3.0, 3.7, q.t)); var m = w.mens; var mond: Vector3 = w.n.global_transform * (m.loc[4] * m.maat + m.B[4] * Vector3(0, .045, -.11) * m.maat)
		if q.t > .9 and not q.geluid: q.geluid = true; g.sfx.speel("kots", mond, 2, randf_range(.9, 1.1))
		if q.t > 1.0 and q.t < 2.5 and int(q.t * 9.0) != int((q.t - dt) * 9.0): spel.overal.spat(mond, Vies.KOTS, 9, .8, .005)
		if q.t > 1.3 and q.plas == 0: var pl: MeshInstance3D = spel.overal.plas(Vector3(mond.x, w.h + .012, mond.z), Vies.KOTS); Vies.groei(pl, .26, .3); q.plas = pl.get_instance_id(); var id: int = q.plas; straks.append([60.0, func(): Vies._op(id)])
		if q.t > 3.8: w.v0 = q.v0; w.deel.erase("buig"); w.deel.erase("ziek"); zieken.erase(q); _vlucht(w, q.c, 2)
func _figuren(p: Vector3, k: int, t0: float) -> void:
	if not spel.aanwezig: return
	for q in [[spel.klant, spel.klant_n], [spel.gast, "truus"], [spel.ruby, "ruby"], [spel.knecht, "juan"], [spel.bezoek, "jebbe"]]:
		var f = q[0]; var af: float = Vector2(f.position.x - p.x, f.position.z - p.z).length()
		if not f.visible or af > STRAAL[k]: continue
		var n: String = q[1]; var ff = f; straks.append([t0 + af * .2, func(): _schrikt(ff, n, k, af)])
		if k >= 1: _straks(t0 + af * .2 + .6, f, "film_%s_%s" % [n, "ruik" if n in ["juan", "jebbe"] else "stink"])
func _schrikt(f, n: String, k: int, af: float) -> void:
	if spel.film.bezig: return
	f.schrik = 1.0; straks.append([1.6, func(): f.schrik = 0.0])
	if n == "ruby" and k >= 1: spel.afgeleid = maxf(spel.afgeleid, 5.0 + k * 2.5); g.rijder.zeg("Ruby let even niet op haar parkieten.", 3.0) if spel.missie == 1 else null
	if k >= 2 and af < 3.6 and (n == spel.klant_n or n == "truus"):
		straks.append([1.8, func(): _braakt(f)])
func _braakt(f) -> void:
	if spel.film.bezig: return
	f.kots = 1.0; g.sfx.speel("kots", f.mond(), 3, 1.0); for i in 8: straks.append([.25 + i * .15, func(): spel.overal.spat(f.mond(), Vies.KOTS, 9, 1.0, .005)])
	straks.append([.8, func(): Vies.groei(spel.vies.plas(f.global_position + f.global_basis * Vector3(0, .015, -.55), Vies.KOTS), .3, .34)]); straks.append([1.9, func(): f.kots = 0.0])
