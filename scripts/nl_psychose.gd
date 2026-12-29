extends Control
## Te veel op je geweten en te weinig slaap. Na genoeg slachtoffers gaat je hoofd dingen zien en horen die er niet zijn.
## Het geweld was er eerst; de psychose komt ervan, niet andersom. De stemmen geven nooit een opdracht, jij houdt altijd zelf de besturing,
## en er is een uitweg: hulp zoeken (G). Beelden veranderen langzaam, er flitst niets.
const Vies := preload("res://scripts/nl_vies.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_stemtekst.gd"); const Mens := preload("res://scripts/nl_mens.gd"); const Wereld := preload("res://scripts/nl_wereld.gd"); const O_ := preload("res://scripts/nl_menudelen.gd")
const PAD := "user://psyche.cfg"; const BEGIN := 2.5; const VER := [23.0, 15.0, 9.0, 5.0]
const PRAAT := ["Wij weten het.", "Waarom kijk je zo naar ons?", "Je hebt nog iets op je mouw.", "Hij ligt er nog. Ga maar kijken.", "We doen gewoon alsof. Goed zo?", "Jij bent hier al geweest.", "Ze hebben ons alles verteld.", "Niet omkijken.", "Dat is hem. Dat is hem."]
var g; var spel; var score := 0.0; var wie: Array = []; var bezig := 0.0; var env := 0.0; var wacht := 40.0; var keren := 0; var klok := 0.0; var fl_t := 0.0; var beelden: Array = []; var hart: AudioStreamPlayer; var ruis: AudioStreamPlayer; var regel: Label; var regel_t := 0.0; var gezegd := false; var weg_t := 0.0
func start(m, s) -> void:
	g = m; spel = s; mouse_filter = MOUSE_FILTER_IGNORE; set_anchors_preset(PRESET_FULL_RECT)
	for n in ["hart", "fluister"]: var p := AudioStreamPlayer.new(); p.stream = g.sfx.st.get(n); p.volume_db = -80; p.bus = "Omgeving"; add_child(p); if n == "hart": hart = p
	ruis = get_child(1); regel = O_.tekst(self, "", 21, Color(.80, .80, .78)); regel.visible = false
	if spel.schuld.proef: return
	var c := ConfigFile.new(); if c.load(PAD) == OK: score = clampf(float(c.get_value("psyche", "score", 0.0)), 0.0, 12.0); wie = Array(c.get_value("psyche", "wie", [])).filter(func(n): return n is String and n in Mens.IEDEREEN)
func _bewaar() -> void:
	if spel.schuld.proef: return
	var c := ConfigFile.new(); c.set_value("psyche", "score", score); c.set_value("psyche", "wie", wie); c.save(PAD)
func ernst() -> float: return clampf((score - BEGIN) / 5.0, 0.0, 1.0)
func erbij(n: String, hoeveel: float) -> void:
	score = minf(12.0, score + hoeveel); if n in Mens.IEDEREEN and not n in wie: wie.append(n)
	if score > BEGIN: wacht = minf(wacht, randf_range(25.0, 50.0))
	_bewaar()
func opnieuw() -> void: score = 0.0; wie = []; keren = 0; _klaar(); _bewaar()
func _klaar() -> void:
	bezig = 0.0
	for b in beelden: if is_instance_valid(b.n): b.n.queue_free()
	beelden = []
# ------------------------------------------------------------------ elk beeld
func na(dt: float) -> void:
	klok += dt; score = maxf(0.0, score - dt * .0008); var L := ernst(); var rust: bool = spel.film.bezig or spel.schuld.zwart_doel > 0.0 or g.menu.open_ or spel.schuld.stil > 0.0
	if score <= BEGIN and bezig <= 0.0 and env <= .001: _stil(); return
	if bezig > 0.0:
		bezig -= dt; if bezig <= 0.0 or score <= BEGIN:
			bezig = 0.0; for b in beelden: b.weg = maxf(b.weg, 0.0)
			keren += 1; wacht = lerpf(130.0, 50.0, L) * randf_range(.7, 1.3); _na_afloop()
	elif not rust: wacht -= dt; if wacht <= 0.0: begin()
	var doel := lerpf(.45, 1.0, L) if bezig > 0.0 and not rust else 0.0; env = move_toward(env, doel, dt * (.12 if doel > env else .20))
	_geluid(); spel.schuld.warp = env * (.55 if g.verkeer.rijdt else 1.0); spel.schuld.grijs = maxf(spel.schuld.grijs, env * .45)
	regel_t -= dt; regel.modulate.a = clampf(minf(regel_t, 2.6 - regel_t) * 1.4, 0, 1) * .55; regel.visible = regel_t > 0.0 and not rust
	for b in beelden.duplicate(): _beeld(b, dt)
	if env < .15 or rust or bezig <= 0.0: return
	fl_t -= dt; if fl_t <= 0.0: fl_t = randf_range(3.0, 7.5) / (.6 + L); _fluister()
	_kijkers(dt)
	if not g.verkeer.rijdt and beelden.size() < 1 + int(L * 4.0) and weg_t < klok: _nieuw()
func _stil() -> void: if hart.playing: hart.stop(); ruis.stop(); spel.schuld.warp = 0.0
func _geluid() -> void:
	if env > .01 and not hart.playing: hart.play(); ruis.play()
	hart.volume_db = linear_to_db(maxf(.0001, env * .75)); hart.pitch_scale = 1.0 + env * .35; ruis.volume_db = linear_to_db(maxf(.0001, env * .40)); ruis.pitch_scale = .82 + .1 * sin(klok * .3)
func begin() -> void: bezig = lerpf(24.0, 52.0, ernst()); fl_t = 2.0; weg_t = klok + 2.0
func _fluister(k := "") -> void:
	## van opzij of van achteren, dicht bij je oor
	var n := Node3D.new(); g.add_child(n); var b: Basis = g.cam.global_basis; var z := 1.0 if randf() < .5 else -1.0; n.global_position = g.cam.global_position + b.x * z * randf_range(.5, 1.4) + b.z * randf_range(0.0, 1.2)
	var i := k if k != "" else str(randi() % 12); var p := AudioStreamPlayer3D.new(); p.stream = Stem.st("fl_" + i); if p.stream == null: n.queue_free(); p.free(); return
	p.unit_size = 2.0; p.volume_db = lerpf(-12.0, -2.0, env); p.bus = "Stemmen"; n.add_child(p); p.play(); p.finished.connect(n.queue_free)
	var v := get_viewport_rect().size; regel.text = T.FLUISTER[i]; regel.position = Vector2(v.x * (.68 if z > 0 else .12), v.y * randf_range(.30, .62)); regel_t = 2.6
func _kijkers(_dt: float) -> void:
	## iedereen lijkt naar je te kijken
	var j: Vector3 = g.jebbe.position + Vector3(0, 1.6, 0)
	for w in g.buurt.lopers: if w.af < 15.0 and not w.vast and not w.deel.has("stuurt"): w.deel["let_op"] = j
# ------------------------------------------------------------------ wie er staat, en er niet is
func _vrij(p: Vector3) -> bool: return g.wereld.duw_stil(p, .3).distance_to(p) < .02 and Wereld.hoogte(p) > -.35 and not g.verkeer.wagens.any(func(a): return absf(g.verkeer._lokaal(a, Vector2(p.x, p.z)).x) < a.M.W + .4 and absf(g.verkeer._lokaal(a, Vector2(p.x, p.z)).y) < a.M.L + .4)
func _plek(d: float) -> Vector3:
	var c: Vector3 = g.jebbe.position; var v: Vector3 = -g.cam.global_basis.z; v.y = 0; v = v.normalized()
	for i in 14:
		var p: Vector3 = c + v.rotated(Vector3.UP, randf_range(-.62, .62) * (1.0 + i * .12)) * d * randf_range(.9, 1.1); p.y = 0
		if _vrij(p) and not beelden.any(func(b): return b.n.position.distance_to(p) < 1.4): p.y = Wereld.hoogte(p); if g.wereld.straal(c + Vector3(0, 1.6, 0), p + Vector3(0, 1.4, 0)) > .92: return p
	return Vector3.INF
func _nieuw() -> void:
	weg_t = klok + randf_range(2.0, 5.0); if wie.is_empty(): return
	var p := _plek(VER[0] * randf_range(.8, 1.15)); if p == Vector3.INF or g.cam.is_position_in_frustum(p + Vector3(0, 1.2, 0)) and beelden.is_empty() and randf() < .5: return
	var l: Array = wie.filter(func(n): return not beelden.any(func(b): return b.naam == n)); if l.is_empty(): l = wie
	var n: String = l[randi() % l.size()]; var f = Vies.Figurant.new(); g.add_child(f); f.start(n, [Color(.10, .11, .12), Color(.18, .15, .12), Color(.08, .10, .15)][absi(hash(n)) % 3], float(absi(hash(n)) % 3), Color(.3, .3, .33)); f.tafel = false; f.knik = -8.0; f.position = p
	f.mens.eigen_huid(); f.mens.huidletsel([Vector4(.030, 1.690, -.092, .040), Vector4(-.028, 1.628, -.098, .034)], [Vector4(1, .8, .5, .3), Vector4(1, .6, .3, .2)]); f.mens.vlekken([Vector4(.05, 1.28, -.10, .13), Vector4(-.06, 1.08, -.10, .10)])
	beelden.append({"n": f, "naam": n, "stap": 0, "zien": 0.0, "uit": 0.0, "weg": -1.0, "t": 0.0}); _tik(beelden[-1], .016)
func _tik(b: Dictionary, dt: float) -> void: var r: Vector3 = g.jebbe.position - b.n.position; b.n.rotation.y = atan2(-r.x, -r.z); b.n.tik(dt, g.cam.global_position)
func _beeld(b: Dictionary, dt: float) -> void:
	## hij staat stil zolang je kijkt. Kijk je weg, dan staat hij dichterbij
	if not is_instance_valid(b.n): beelden.erase(b); return
	b.t += dt; _tik(b, dt); var af: float = b.n.position.distance_to(g.jebbe.position)
	if b.weg >= 0.0:
		b.weg += dt * 2.6; for q in b.n.find_children("*", "GeometryInstance3D", true, false): q.transparency = clampf(b.weg, 0, 1)
		if b.weg >= 1.0: b.n.queue_free(); beelden.erase(b); weg_t = klok + randf_range(2.0, 6.0)
		return
	var ziet: bool = g.cam.is_position_in_frustum(b.n.position + Vector3(0, 1.3, 0))
	if ziet: b.zien += dt; b.uit = 0.0
	else: b.uit += dt
	if af < 2.6 or af > 60.0 or b.t > 45.0 or g.verkeer.rijdt: b.weg = 0.0; if af < 4.0: _fluister("3"); return
	if b.uit > .55 and (b.zien > .8 or b.uit > 6.0):
		b.stap += 1; b.zien = 0.0; b.uit = 0.0
		if b.stap >= VER.size(): b.n.queue_free(); beelden.erase(b); weg_t = klok + 5.0; _fluister("2"); return
		var p := _plek(VER[b.stap]); if p != Vector3.INF and not g.cam.is_position_in_frustum(p + Vector3(0, 1.3, 0)) or p != Vector3.INF and b.stap < 3: b.n.position = p; _tik(b, .016)
# ------------------------------------------------------------------ wat anderen zeggen
func hoor(s: String) -> String:
	## tijdens zo'n aanval versta je soms iets anders dan er gezegd wordt
	if env < .3 or randf() > .30 + .25 * ernst(): return s
	var i := s.find(": \""); if i < 2 or i > 14 or not s.ends_with("\"") or s.contains("\n") or s.begins_with("Ambulance") or s.begins_with("Vera") or spel.keuzes.size(): return s
	return s.left(i) + ": \"%s\"" % PRAAT[randi() % PRAAT.size()]
# ------------------------------------------------------------------ en hulp
func _na_afloop() -> void:
	if score <= BEGIN: return
	if ernst() >= .98 and keren >= 3: _crisis(); return
	g.rijder.zeg("Het is stil. Voor nu.\n%sG  hulp zoeken" % ("Je hebt al dagen niet geslapen.          " if not gezegd else ""), 7.0); gezegd = true
func menu(l: Array) -> void: if score > BEGIN and spel.schuld.zwart_doel <= 0.0: l.append(["Hulp zoeken: de huisartsenpost bellen", hulp])
func hulp() -> void: _zwart("Je vertelt wat je hoort. De arts vraagt door en blijft rustig.", 1.2)
func _crisis() -> void: _zwart("Je zit op de stoep en je weet niet meer hoe lang al.\nIemand heeft de crisisdienst gebeld. Twee mensen komen naast je zitten.", 2.2)
func _zwart(kop: String, over: float) -> void:
	var s = spel.schuld; _klaar(); env = 0.0; regel_t = 0.0; score = minf(score, over); keren = 0; s.zwart_doel = 1.0; s.tekst_l.text = kop + "\n\nHet heet een psychose. Het kan iedereen overkomen.\nDe meeste mensen die het hebben, doen nooit iemand kwaad.\nBij jou was dat er eerder dan de stemmen.\n\nJe krijgt medicijnen, een bed, en iemand die blijft zitten.\n\n\nNegen dagen later is het stil in je hoofd.\nDe namen weet je nog."
	g.jebbe.wil.move = Vector3.ZERO; s.straks.append([17.0, s._licht_aan]); _bewaar()
