extends Node
## Omaatjes aan de stoeprand. Je kunt ze een arm geven, of hun tas pakken. Beide duren langer dan je denkt.
## Loslaten kan altijd. Teruggeven ook.
const Wereld := preload("res://scripts/nl_wereld.gd"); const Verkeer := preload("res://scripts/nl_verkeer.gd"); const Mens := preload("res://scripts/nl_mens.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_stemtekst.gd"); const Geb := preload("res://scripts/nl_gebaar.gd"); const Fighter := preload("res://scripts/fighter.gd")
const JAS := {"corrie": [Color(.28, .20, .25), 2.0, Color(.30, .28, .30)], "nel": [Color(.10, .14, .21), 1.0, Color(.26, .25, .28)], "dina": [Color(.30, .10, .06), 2.0, Color(.24, .22, .22)]}
const ZAKKEN := {"corrie": ["€ 42,15 in een envelop. Erop staat: kapper.", "Een foto van een jongen op een fiets. Achterop: 'mijn kleinzoon, altijd zo lief'.", "Haar hartpillen. Eén keer per dag, 's avonds.", "Elf zakjes suiker uit De Uitbuiter."],
	"nel": ["€ 18,60. Alles in dubbeltjes.", "Een briefje: 'Ik ben Nel. Als ik verdwaald ben, bel Peter.' Het nummer klopt niet meer.", "Een kunstgebit. Nog nat. Het is niet van haar.", "Een kassabon voor bloemen. Elke vrijdag dezelfde."],
	"dina": ["€ 65,-. Voor de collecte.", "Een bijbeltje met een kogelgat. De kogel zit er nog in.", "Haar huissleutel. Met het adres eraan, voor de zekerheid.", "Een halve boterham met kaas. De andere helft was voor de eenden."]}
var g; var spel; var oma = null; var st := ""; var t := 0.0; var klok := 0.0; var wacht := 18.0; var van := Vector2.ZERO; var naar := Vector2.ZERO; var kracht := 0.0; var stuk := 0; var praat := []; var zeg_t := 0.0; var geholpen := 0; var buit := {}; var geld := 0.0; var pil := {}; var vraag_t := 3.0; var klik_t := 0.0
func start(m, s) -> void: g = m; spel = s
func _jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func _baas() -> bool: return not g.net.aan() or g.net.is_host()
func bezig() -> bool: return st in ["arm", "trek"]
# ------------------------------------------------------------------ waar ze staat
func _plek() -> Array:
	## twee stoepranden recht tegenover elkaar in een woonstraat, allebei vrij
	var jp := _jp(); var K := Vector2i(roundi(jp.x / 60.0), floori(jp.y / 120.0))
	for i in 20:
		var k := K + Vector2i([0, 0, 0, 1, -1][randi() % 5], [0, 0, -1, 1][randi() % 4]); if not Verkeer.arm(k, 2) or not Verkeer.straat(k, 2) in ["70", "30", "nieuw"]: continue
		var z: float = randf_range(24.0, 96.0) + (k.y + .5) * 120.0; var kant := 1.0 if randf() < .5 else -1.0; var a := Vector2(k.x * 60.0 + kant * 3.15, z); var b := Vector2(k.x * 60.0 - kant * 3.55, z); var af := a.distance_to(jp)
		if af < 13.0 or af > 48.0: continue
		var goed := true
		for q in [a, b]:
			var p := Vector3(q.x, 0, q.y); if not g.wereld.vakken.has(Vector2i(roundi(q.x / 60.0), roundi(q.y / 120.0))) or g.wereld.duw_stil(p, .45).distance_to(p) > .01 or Wereld.droog(p) < g.buurt.NAT: goed = false
		for n in 7: var m := a.lerp(b, n / 6.0); var p := Vector3(m.x, 0, m.y); if g.wereld.duw_stil(p, .35).distance_to(p) > .01: goed = false
		if not goed or g.buurt.lopers.any(func(w): return w.p.distance_to(a) < 1.5): continue
		if g.cam.is_position_in_frustum(Vector3(a.x, 1, a.y)) and g.wereld.straal(g.cam.global_position, Vector3(a.x, 1.3, a.y)) > .95: continue
		return [a, b]
	return []
func komt(p := []) -> bool:
	var l: Array = Mens.OMAS.filter(func(n): return spel.schuld.leeft(n) and not g.buurt.lopers.any(func(w): return w.mens.naam == n) and not g.buurt.slacht.any(func(s): return s.naam == n)); if l.is_empty(): return false
	var q := p if p.size() else _plek(); if q.is_empty(): return false
	var n: String = l[randi() % l.size()]; var w = g.buurt._maak_loper(n, 7700, ""); g.buurt._weg_kleding(w, JAS[n][0], JAS[n][1], JAS[n][2]); van = q[0]; naar = q[1]; w.p = van; w.dir = (naar - van).normalized(); w.vast = false; w.gang = "loop_moe"; w.v0 = .62; w.h = Wereld.hoogte(Vector3(van.x, 0, van.y)); w.punten = PackedVector2Array([van, naar]); w.i = 1; w.deel["stuurt"] = _stuur; w.deel["oma"] = true
	g.buurt.lopers.append(w); _tas(w); g.buurt._houding(w, .016); w.n.position = Vector3(van.x, w.h, van.y); oma = w; st = "staat"; t = 0.0; vraag_t = 2.0; return true
static func _tas(w) -> void:
	var n := Node3D.new(); var m := StandardMaterial3D.new(); m.albedo_color = Color(.12, .045, .025); m.roughness = .35; var go := StandardMaterial3D.new(); go.albedo_color = Color(.70, .50, .16); go.metallic = .9; go.roughness = .3
	for q in [[Vector3(0, -.30, 0), Vector3(.29, .20, .11), m], [Vector3(0, -.195, 0), Vector3(.25, .03, .09), m], [Vector3(-.09, -.12, 0), Vector3(.014, .17, .018), m], [Vector3(.09, -.12, 0), Vector3(.014, .17, .018), m], [Vector3(0, -.03, 0), Vector3(.19, .014, .018), m], [Vector3(0, -.19, .055), Vector3(.05, .035, .012), go]]:
		var x := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = q[1]; x.mesh = b; x.position = q[0]; x.material_override = q[2]; n.add_child(x)
	w.n.add_child(n); w.deel["tas"] = n
# ------------------------------------------------------------------ elk beeld
func na(dt: float) -> void:
	klok += dt; t += dt; zeg_t -= dt; klik_t -= dt; _pillen(dt)
	if oma != null and (not oma in g.buurt.lopers or not is_instance_valid(oma.n) or oma.deel.get("stuurt") != Callable(self, "_stuur")): oma = null; st = ""; wacht = randf_range(40.0, 90.0); _vrij()
	if oma == null:
		wacht -= dt
		if wacht > 0.0 or not _baas() or g.dag.uur < 8.0 or g.dag.uur > 20.5 or spel.film.bezig: return
		wacht = 9.0; if komt(): return
		return
	if st == "staat" and oma.af > 95.0: g.buurt._weg(oma); oma = null; st = ""; wacht = 12.0
func _stuur(w, dt: float) -> void:
	if w != oma: w.deel.erase("stuurt"); return
	w.klok += dt; var jp := _jp(); var j := Vector3(jp.x, 1.55, jp.y); w.deel["schrik"] = 0.0 if st != "trek" else 1.0
	match st:
		"staat":
			w.deel["let_op"] = j if w.af < 9.0 else Vector3(w.p.x + sin(w.klok * .35) * 0.0 + w.dir.x * 2.0, 1.4, w.p.y + (6.0 if fmod(w.klok, 5.0) < 2.5 else -6.0)); spel.straat.sta(w, dt, (jp - w.p) if w.af < 4.0 else naar - van)
			vraag_t -= dt
			if vraag_t <= 0.0 and w.af < 8.0 and not g.verkeer.rijdt and spel.keuzes.is_empty(): vraag_t = randf_range(13.0, 20.0); Geb.zet(w, "zwaai"); _zeg("vraag%d" % (randi() % 3)); get_tree().create_timer(2.2).timeout.connect(func(): if w == oma: Geb.weg(w))
			return
		"arm": _loopt(w, dt, jp)
		"trek": _trekt(w, dt, jp)
		"weg":
			spel.straat.sta(w, dt, jp - w.p)
			if t > 3.5: oma = null; st = ""; wacht = randf_range(50.0, 110.0); w.deel.erase("stuurt"); w.deel.erase("let_op"); w.deel["jij_na"] = spel.straat.klok + 6.0; g.buurt.aan_de_loop(w)
			return
	w.n.position = Vector3(w.p.x, w.h, w.p.y); w.n.rotation = Vector3(0, atan2(-w.dir.x, -w.dir.y), 0); g.buurt._houding(w, dt)
func _zeg(k: String, hard := 0.0) -> float:
	if oma == null: return 0.0
	var n: String = oma.mens.naam; var s = Stem.st("om_%s_%s" % [k, n]); var L: float = s.get_length() if s else 2.0; Stem.speel("om_%s_%s" % [k, n], oma.n, 1.4, 2.0 + hard); if oma.af < 14.0: g.rijder.zeg("%s: \"%s\"" % [n.capitalize(), T.OMA[k]], L + .8)
	return L
# ------------------------------------------------------------------ helpen
func _arm() -> void:
	if oma == null or st != "staat": return
	g.net.mensen.neem(oma); oma.deel["stuurt"] = _stuur; Geb.weg(oma); st = "arm"; t = 0.0; praat = range(8); praat.shuffle(); zeg_t = _zeg("arm%d" % (randi() % 2)) + 1.6; kracht = 0.0; g.rijder.zeg(g.rijder.midden.text, 4.0)
func _loopt(w, dt: float, jp: Vector2) -> void:
	var ri := (naar - van).normalized(); var af := w.p.distance_to(jp) as float; var rest: float = w.p.distance_to(naar); var s := (w.p - van).dot(ri) as float
	w.deel["arm_om"] = _elleboog(w) if af < 1.5 else null      # haar hand om jouw onderarm
	if w.deel.arm_om == null: w.deel.erase("arm_om")
	var ver_: float = (jp - w.p).dot(ri); var top := .52 if af < 1.45 and ver_ > -.75 else 0.0
	if g.verkeer.rijdt or af > 7.0: _laat_los(); return
	if ver_ > 1.35 and zeg_t < 0.0: zeg_t = _zeg("snel") + 2.0
	w.v = move_toward(w.v, top, dt * 1.6); var z: Vector2 = van + ri * (s + .8); w.p = g.buurt.stap(w.p, w.p + ((z - w.p).normalized() if rest > .8 else (naar - w.p).normalized()) * w.v * dt); w.h = lerpf(w.h, Wereld.hoogte(Vector3(w.p.x, 0, w.p.y)), 1.0 - exp(-dt * 10.0)); w.dir = w.dir.slerp(ri, 1.0 - exp(-dt * 3.0)).normalized() if w.dir.dot(ri) > -.98 else w.dir.rotated(dt * 3.0)
	w.deel["buig"] = .22 + .05 * sin(w.fase * TAU * 2.0); w.deel["let_op"] = Vector3(jp.x, 1.6, jp.y) if zeg_t > .8 else Vector3(naar.x, .9, naar.y)
	if zeg_t < 0.0 and s > .4 and rest > 1.2:
		var toet_: bool = g.verkeer.wagens.any(func(a): return a.af < 14.0 and a.wacht > 2.0); zeg_t = _zeg("toet" if toet_ and not praat.has(-1) else "praat%d" % praat.pop_back() if praat.size() else "snel") + randf_range(.8, 2.0); if toet_: praat.append(-1); praat.erase(-1)
	if rest < .35: _overkant()
func _elleboog(w) -> Vector3:
	## de arm aan haar kant, net onder de elleboog
	var j = g.jebbe; var o: Vector3 = g.houder.global_position; var a: Vector3 = o + j.jp[6].lerp(j.jp[7], .25); var b: Vector3 = o + j.jp[9].lerp(j.jp[10], .25); var q := Vector3(w.p.x, 1.0, w.p.y); var e: Vector3 = a if a.distance_to(q) < b.distance_to(q) else b
	var naar_haar := Vector3(q.x - e.x, 0, q.z - e.z).normalized(); return e + naar_haar * .07 + Vector3(0, .03, 0)
func _overkant() -> void:
	st = "weg"; t = -3.0; geholpen += 1; spel.stil.schrijf("oma"); oma.v = 0.0; oma.deel.erase("arm_om"); oma.deel["buig"] = .12; var i := randi() % 5; var n: String = oma.mens.naam; _zeg("over%d" % i); spel.buur.mening[n] = minf(1.0, spel.buur.mening.get(n, 0.0) + .6)
	if i == 2: geld += 5.0; _straks(4.2, "Je hebt vijf euro verdiend. Totaal: € %.2f." % geld)
	elif i == 0: _straks(4.6, "Je krijgt een pepermuntje. Het plakt aan je hand, en dan aan je zak.")
	elif i == 1:      # en dan wil ze terug
		var a := naar; naar = van; van = a; st = "staat"; t = 0.0; vraag_t = 9.0
	for w in g.buurt.lopers: if w != oma and w.af < 16.0 and spel.straat.vrij(w): Geb.zet(w, "zwaai"); spel.buur.mening[w.mens.naam] = minf(1.0, spel.buur.mening.get(w.mens.naam, 0.0) + .2); get_tree().create_timer(2.0).timeout.connect(func(): if w in g.buurt.lopers: Geb.weg(w)); return
func _straks(s: float, tekst: String) -> void: get_tree().create_timer(s).timeout.connect(func(): g.rijder.zeg(tekst, 4.0))
func _laat_los() -> void:
	## midden op straat laten staan mag. Ze blijft staan
	if oma == null: return
	oma.deel.erase("arm_om"); _zeg("los", 2.0); st = "staat"; t = 0.0; vraag_t = 8.0; van = oma.p; spel.buur.mening[oma.mens.naam] = -.2
# ------------------------------------------------------------------ beroven
func _pak() -> void:
	if oma == null or st != "staat" and st != "arm" or oma.af > 2.6: return
	g.net.mensen.neem(oma); oma.deel["stuurt"] = _stuur; Geb.weg(oma); oma.deel.erase("arm_om"); st = "trek"; t = 0.0; kracht = .12; stuk = 0; zeg_t = _zeg("tas0", 4.0); var ri: Vector2 = (_jp() - oma.p).normalized(); var p: Vector2 = oma.p + ri * .98; g.jebbe.verplaats(g.wereld.duw_stil(Vector3(p.x, 0, p.y), .28), atan2(ri.x, ri.y), .3)
	g.jebbe.wil.move = Vector3.ZERO; g.jebbe.clip = {}; g.jebbe.zet(Fighter.S.DOET); g.jebbe.speel("houdt"); spel.praatjes.zag("slaan", oma.p, oma.mens.naam); g.buurt.geweld(oma.p); spel.geweld.strijd = 6.0
func klik(knop: int) -> bool:
	if st != "trek": return false
	if knop == MOUSE_BUTTON_RIGHT: _staak(); return true
	if klik_t > 0.0: return true
	klik_t = .16; kracht += .062; g.rijder.schud = maxf(g.rijder.schud, .10); g.sfx.speel("scheur" if randf() < .2 else "zwiep1", oma.n.position + Vector3(0, 1, 0), -14, randf_range(.7, .9)); oma.deel["ruk"] = 1.0; return true
func _staak() -> void:
	var w = oma; _vrij(); st = ""; oma = null; wacht = randf_range(60.0, 120.0); w.deel.erase("stuurt"); w.deel.erase("trekt"); w.deel["buig"] = 0.0; g.rijder.zeg("Je laat los. Zij niet. Ze houdt haar tas vast alsof het een kind is.", 4.5); w.deel["schrik"] = 1.0; spel.buur.mening[w.mens.naam] = -1.0; g.buurt.aan_de_loop(w, true)
func _vrij() -> void:
	var j = g.jebbe; j.hand_w = 0.0; for i in 2: j.hand_doel[i] = Vector3.ZERO
	if j.state == Fighter.S.DOET and j.clip_name == "houdt" and spel.geweld.doek == null and spel.geweld.werk == null: j.clip = {}; j.clip_name = ""; j.zet(Fighter.S.VRIJ)
func _trekt(w, dt: float, jp: Vector2) -> void:
	var j = g.jebbe
	if j.ligt() or g.verkeer.rijdt or w.af > 3.0 or j.clip_name != "houdt": _staak(); return
	if j.wil.move.length() > .5 and t > 1.0: _staak(); return
	spel.geweld.strijd = 6.0; var ruk: float = w.deel.get("ruk", 0.0); w.deel["ruk"] = move_toward(ruk, 0.0, dt * 4.0); kracht = maxf(.02, kracht - dt * .07); var ri: Vector2 = (jp - w.p).normalized()
	# ze gaat mee met elke ruk, en zet zich dan weer schrap
	var schuif: Vector2 = ri * ruk * .55 * dt; w.p = g.buurt.stap(w.p, w.p + schuif); var jd: Vector2 = w.p + ri * .98; var jn: Vector3 = g.wereld.duw_stil(Vector3(jd.x, 0, jd.y), .28); j.position.x = jn.x; j.position.z = jn.z; g.vorig_p = j.position; j.yaw = atan2(ri.x, ri.y); j.rotation.y = j.yaw; w.v = ruk * .5
	w.h = Wereld.hoogte(Vector3(w.p.x, 0, w.p.y)); w.dir = w.dir.slerp(ri, 1.0 - exp(-dt * 8.0)).normalized() if w.dir.dot(ri) > -.98 else ri; w.deel["buig"] = .25 + ruk * .5 + .12 * sin(w.klok * 9.0) * kracht; w.deel["let_op"] = Vector3(jp.x, 1.6, jp.y)
	var m := Vector3(w.p.x, w.h, w.p.y) + Vector3(ri.x, 0, ri.y) * (.46 + .10 * ruk) + Vector3(0, .92 + .04 * sin(w.klok * 11.0), 0); w.deel["trekt"] = m; var hv := Vector3(0, g.houder.position.y, 0); var zij := Vector3(-ri.y, 0, ri.x); j.hand_w = move_toward(j.hand_w, 1.0, dt * 5.0); for i in 2: j.hand_doel[i] = m + zij * (.09 if i else -.09) + Vector3(ri.x, 0, ri.y) * .05 - hv
	if zeg_t < 0.0: zeg_t = _zeg("tas%d" % ([1, 3, 4][randi() % 3] if stuk < 2 else 2), 4.0) + .6
	if stuk == 0 and kracht > .36: stuk = 1; g.sfx.speel("krak", w.n.position + Vector3(0, 1.3, 0), 2, .9); g.rijder.schud = .4; g.rijder.zeg("Haar schouder schiet uit de kom. Ze houdt vast.", 3.5); zeg_t = 1.6
	elif stuk == 1 and kracht > .66: stuk = 2; g.sfx.speel("knap0", m, 5, .85); g.sfx.speel("breek", m, 0, 1.0); g.rijder.schud = .6; g.rijder.zeg("Haar pols knapt als droog brood. De hand hangt scheef, maar de vingers zijn nog dicht.", 4.5); _zeg("tas2", 6.0); zeg_t = 3.0; spel.overal.spat(m, spel.geweld.BLOED, 12, .9, .004)
	elif stuk == 2 and kracht > .98: _valt(w, ri)
func _valt(w, ri: Vector2) -> void:
	var n: String = w.mens.naam; _vrij(); st = ""; oma = null; wacht = randf_range(120.0, 220.0); if w.deel.has("tas") and is_instance_valid(w.deel.tas): w.deel.tas.queue_free(); w.deel.erase("tas")
	var s = g.buurt.omver(w, null, Vector3(ri.x, .1, ri.y) * 1.9); s.set_meta("straat", true); s.set_meta("oma", true); s.breek_arm(1); s._zet("sleutel1", 2, "Schouder rechts", "uit de kom getrokken", "tas", 4.0); s._zet("heup", 3, "Heup", "dijbeenhals gebroken: het been ligt korter en gedraaid", "val op de stoep", 4.0); s._iss()
	s._vlek(Vector4(s.mens.J[7].x, s.mens.J[7].y, s.mens.J[7].z, .06)); g.sfx.speel("krak", s.mens.P[0] + Vector3(0, .2, 0), 5, .7); g.rijder.schud = .8; buit[n] = ZAKKEN[n].duplicate(); g.rijder.zeg("De tas komt los en zij komt mee. Haar heup raakt de stoeprand. Je hoort het.\nG  haar zakken, haar ring, of alles teruggeven          E  112", 8.0)
# ------------------------------------------------------------------ als ze ligt
func menu(l: Array) -> void:
	var s = g.roof._slachtoffer(); if s == null or not s.naam in Mens.OMAS or not spel.geweld._vrij(): return
	if buit.has(s.naam) and buit[s.naam].size(): l.push_front(["De tas doorzoeken", _zoek.bind(s)])
	elif not buit.has(s.naam): l.push_front(["Haar tas pakken", func(): buit[s.naam] = ZAKKEN[s.naam].duplicate(); g.rijder.zeg("Ze ligt erbovenop. Je moet haar optillen om hem te pakken.", 3.5)])
	if not s.has_meta("ring") and not s.kop_af: l.append(["Haar trouwring afpakken", func(): Stem.speel("om_ring_" + s.naam, s, .5, 4.0) if s.bewust > .5 else null; spel.geweld.begin(s, "ring", 0)])
	if s.get_meta("gepakt", 0) > 0 or buit.has(s.naam): l.append(["Alles teruggeven", _terug.bind(s)])
func _zoek(s) -> void:
	if not is_instance_valid(s) or not buit.has(s.naam) or buit[s.naam].is_empty(): return
	var x: String = buit[s.naam].pop_front(); s.set_meta("gepakt", s.get_meta("gepakt", 0) + 1); g.sfx.speel("scheur", g.jebbe.position + Vector3(0, 1, 0), -12, 1.3); if g.jebbe.M.CLIPS.has("oprapen"): g.jebbe._start("oprapen")
	if x.begins_with("€"): var b := x.substr(2).get_slice(" ", 0).trim_suffix(".").replace(",", ".").replace("-", "").to_float(); geld += b; s.set_meta("geld", b)
	if x.begins_with("Haar hartpillen"): pil[s] = 26.0
	g.rijder.zeg(x + ("\nIn totaal heb je € %.2f." % geld if x.begins_with("€") else ""), 6.0)
func _terug(s) -> void:
	if not is_instance_valid(s): return
	geld = maxf(0.0, geld - s.get_meta("geld", 0.0)); s.set_meta("gepakt", 0); s.set_meta("geld", 0.0); buit.erase(s.naam); pil.erase(s); spel.buur.mening[s.naam] = maxf(-.4, spel.buur.mening.get(s.naam, 0.0)); if s.bewust > .5: Stem.speel("om_terug_" + s.naam, s, .5, 3.0); g.rijder.zeg("%s: \"%s\"\nZe pakt je hand. Ze denkt dat je iemand anders bent.      E  112 bellen" % [s.naam.capitalize(), T.OMA.terug], 7.0)
	else: g.rijder.zeg("Je legt alles terug op haar jas. Ze merkt het niet.      E  112 bellen", 5.0)
func _pillen(dt: float) -> void:
	for s in pil.keys():
		if not is_instance_valid(s) or not s in g.buurt.slacht or s.dood or s.gebeld > 0.0: pil.erase(s); continue
		pil[s] -= dt
		if pil[s] <= 0.0: pil.erase(s); s.bewust = .2; s._zet("borst", 4, "Hart", "hartritme op hol, zonder medicijnen", "geen pillen", 0.0); if s.af < 14.0: g.rijder.zeg("Ze heeft haar hand op haar borst. Dan niet meer.", 5.0)
# ------------------------------------------------------------------ E
func wat() -> Array:
	if st == "arm": return ["om_los", "E   loslaten"]
	if st == "trek": return ["", "linkermuis  trekken   %s         rechtermuis  loslaten" % "|".repeat(clampi(int(kracht * 24.0), 0, 24))]
	if oma == null or st != "staat" or oma.af > 2.0 or spel.keuzes.size() or not g.jebbe.kan_iets() or g.verkeer.rijdt or spel.geweld.mes_uit: return []
	return ["om_praat", "E   %s aanspreken" % oma.mens.naam.capitalize()]
func doe(k: String) -> void:
	if k == "om_los": _laat_los(); return
	if oma == null: return
	var n: String = oma.mens.naam
	if spel.buur.mening.get(n, 0.0) < -.7 or spel.praatjes.weet.has(n) and spel.praatjes.bang(n): _zeg("bang", 2.0)
	else: _zeg("vraag%d" % (randi() % 3))
	vraag_t = 25.0; spel._kies([["Een arm geven", _arm], ["Haar tas pakken", _pak], ["Doorlopen", func(): pass]], "", 20.0)
