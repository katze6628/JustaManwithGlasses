extends Node3D
## Iemand die is aangereden. Het lichaam is slap en wordt door de vorm van de auto geraakt: bumper tegen het been, heup op de motorkap,
## hoofd tegen de voorruit, daarna de straat. Het letsel volgt uit de snelheid waarmee elk lichaamsdeel iets raakt.
## Kansen naar o.a. Otte & Haasper 2007 (scheenbeen/kuitbeen door bumpers) en AAA Foundation 2011 (ernstig letsel per snelheid).
const Botsen := preload("res://scripts/nl_botsen.gd"); const Wereld := preload("res://scripts/nl_wereld.gd"); const Bw := preload("res://scripts/nl_bouw.gd")
const NAAM := {"anja": "Anja", "sanne": "Sanne", "truus": "Truus", "naomi": "Naomi", "mei": "Mei", "henk": "Henk", "mehmet": "Mehmet", "daan": "Daan"}
const LEEFTIJD := {"anja": 52, "sanne": 26, "truus": 78, "naomi": 31, "mei": 38, "henk": 74, "mehmet": 49, "daan": 21, "els": 57, "lotte": 28, "aisha": 41, "kees": 61, "winston": 35, "bram": 29, "vera": 33, "gerda": 81, "corrie": 83, "nel": 96, "dina": 79}
var nid := 0; var baas := 0; var net_t := 0.0; var doel_P := PackedVector3Array()      # samen spelen, zie nl_buurtnet
var gil = null; var mens; var V; var sfx; var t := 0.0; var rest := 0.0; var acc := 0.0; var broos := 1.0; var letsel := {}; var iss := 0; var bewust := 1.0; var dood := false; var adem := true; var man := false; var auto_v := 0.0; var piek := {}; var wond := []; var mate := []; var vlek := []; var hulp := false; var gebeld := 0.0; var laatst := 0.0; var plas: MeshInstance3D; var plas_r := 0.0; var plas_doel := 0.0; var bot: Array = []; var kreun := 1.0; var klaar_ := false; var kracht := randf(); var naam := ""; var af := 99.0; var p := Vector2.ZERO; var nr := 0; var stem := 1.0; var meegenomen := false; var op_afstand := false; var negeer = null; var trek := {}; var bestuurder := false; var teller := {}
func maak(m, van: Transform3D, snelheid: Callable, verkeer, geluid) -> void:
	mens = m; V = verkeer; sfx = geluid; naam = m.naam; broos = {"corrie": .62, "nel": .52, "gerda": .62, "dina": .66, "truus": .70, "henk": .74, "mehmet": .92, "anja": .92}.get(naam, 1.0); man = naam in ["henk", "mehmet", "daan", "kees", "winston", "bram"]; stem = {"truus": 1.75, "henk": .62, "anja": 1.5, "sanne": 1.95, "naomi": 1.35, "mei": .58, "mehmet": .8, "daan": 1.6}.get(naam, 1.0 if man else 1.45)
	if m.get_parent(): m.get_parent().remove_child(m)
	add_child(m); m.position = Vector3.ZERO; m.rotation = Vector3.ZERO; m.afstand(1.0); m.greep(false); m.eigen_huid(); m.slap(van, snelheid); p = Vector2(m.P[0].x, m.P[0].z); position = m.uit_punten()
func tik(dt: float, jp: Vector3) -> void:
	t += dt; af = Vector2(jp.x, jp.z).distance_to(p); laatst += dt
	if op_afstand: _volg(dt); return
	if gedragen: _plas_en_bot(dt); return      # ligt op de brancard: nl_ambulance.gd legt hem neer
	if gil and is_instance_valid(gil) and (dood or bewust < .5) and t > .9: gil.volume_db -= dt * 60.0      # bewusteloos: de gil breekt af
	if stijf:
		if not klaar_: _eindoordeel()
		_ligt_vast(dt); return
	if rest >= .3 and _auto_bij(): rest = 0.0; laatst = minf(laatst, .5); klaar_ = false      # een auto komt eraan of rijdt eroverheen: het lichaam is weer vast en beweeglijk
	if rest < 1.2:
		bij = V.wagens.filter(func(q): return absf(q.f.x - p.x) < 9.0 and absf(q.f.y - p.y) < 9.0)
		acc += minf(dt, .05); var n := 0
		while acc > 1.0 / 120.0 and n < 6: acc -= 1.0 / 120.0; n += 1; _schrap(); mens.stap(_raak, .9995 if snel_ > .9 or laatst < .8 else .95); _uitglijden()
		if negeer and trek.is_empty() and t > 1.0:
			var in_ := 0
			for i in 15: if absf(V._lokaal(negeer, Vector2(mens.P[i].x, mens.P[i].z)).x) < negeer.M.W + mens.DIK[i] + .02: in_ += 1; mens.P[i] -= Vector3(-negeer.fwd.y, 0, negeer.fwd.x) * dt * .8
			if in_ == 0: negeer = null
		var snel := 0.0; snel_ = 0.0; for i in [0, 1, 2]: snel_ = maxf(snel_, mens.P[i].distance_to(mens.Q[i]) * 120.0)
		for i in 15: snel = maxf(snel, mens.P[i].distance_to(mens.Q[i]) * 120.0)
		rest = rest + dt if (snel < .32 or (laatst > 3.0 and snel < 1.6) or laatst > 5.0) and t > 1.0 else 0.0; position = mens.uit_punten(); p = Vector2(mens.P[0].x, mens.P[0].z)
		var gem := 0.0; for i in 3: gem = maxf(gem, mens.P[i].distance_to(mens.Q[i]) * 120.0)
		traag_t = traag_t + dt if gem < .55 and t > 1.0 and trek.is_empty() and negeer == null and mens.P[0].y < _grond(mens.P[0]) + .45 else 0.0
		var hoog_: float = mens.P[0].y - _grond(mens.P[0]) - mens.DIK[0] * mens.maat
		if traag_t > .15 and hoog_ > .07:      # op zijn knieen gezakt of half rechtop: een slap lijf blijft zo niet staan maar zakt opzij door
			var as_: Vector3 = mens.P[1] - mens.P[0]; var zij: Vector3 = Vector3(-as_.z, 0, as_.x).normalized(); if zij.dot(mens.P[0] - (mens.P[10] + mens.P[13]) * .5) < 0: zij = -zij
			var kr: float = 2.2 * (1.0 + traag_t * 2.0) * dt / 120.0; var boven := 0.0; var onder := 0.0      # een koppel: heupen de ene kant op, benen de andere. Zo kantelt hij, zonder als geheel weg te glijden
			for i in [0, 9, 12]: mens.Q[i] -= zij * kr; boven += mens.GEW[i]
			for i in [10, 13, 11, 14]: onder += mens.GEW[i]
			for i in [10, 13, 11, 14]: mens.Q[i] += zij * kr * boven / onder
		if traag_t > (.30 if hoog_ < .07 else 1.6): bevries()
	else:      # stil: alleen nog ademen, en wie bij is beweegt
		if not klaar_: _eindoordeel()
		if not dood and af < 60.0:
			var a := sin(t * (2.6 if bewust > .5 else 1.7)); mens.P[1].y += (a - sin((t - dt) * (2.6 if bewust > .5 else 1.7))) * .010
			if bewust > .5:
				if teller.size():      # in elkaar gedoken: armen om het hoofd, knieen naar de borst
					var uit: Vector3 = (mens.P[0] - mens.P[1]).normalized()
					for i in [5, 8]: mens.P[i] = mens.P[i].lerp(mens.P[2] + (mens.P[i] - mens.P[2]).normalized() * .15, dt * 5.0)
					for i in [10, 13]: mens.P[i] = mens.P[i].lerp(mens.P[1] + uit * .30 + (mens.P[i] - mens.P[1] - uit * .3).normalized() * .22, dt * 2.2)
				var w := (sin(t * .9) * .5 + .5) * float(teller.is_empty()); for i in [5, 8]: mens.P[i] = mens.P[i].lerp(_pijnplek() + Vector3(0, .07, 0), dt * .9 * w)
				mens.P[2] += Vector3(sin(t * 1.3), 0, cos(t * .8)) * dt * .03; for l in mens.links: _houd(l)
				kreun -= dt
				if kreun < 0: kreun = randf_range(2.2, 6.5); if af < 35.0: sfx.speel("pers%d" % (randi() % 3) if randf() < .7 else "gil%d" % (randi() % 2), mens.P[2], -12 if randf() < .8 else -6, stem)
			for i in 15: mens.Q[i] = mens.P[i]      # deze bewegingen zijn geen snelheid: anders schiet het lichaam bij de volgende klap weg over de grond
			position = mens.uit_punten()
		if bewust > .5: mens.schrikt = maxf(mens.schrikt, .75 if iss >= 9 else (.45 if iss >= 4 else .2)); mens.ogen(dt)
		else: mens.mi.set_instance_shader_parameter("uitdr", Vector4(.62, .62, 0, .30) if dood else Vector4(1, 1, 0, .18))
	_plas_en_bot(dt)
func _plas_en_bot(dt: float) -> void:
	if plas_doel > 0 and rest > .2:
		plas_r = move_toward(plas_r, plas_doel, dt * .012)
		if not plas: _maak_plas()
		var bron: Vector3 = mens.P[1] if kop_af else (mens.P[0].lerp(mens.P[1], .2) if letsel.has("buik") else mens.P[2]); plas_p = bron if plas_p == Vector3.INF else plas_p.lerp(bron, .02); plas.position = Vector3(plas_p.x, _grond(plas_p) + .008, plas_p.z) - position; (plas.material_override as ShaderMaterial).set_shader_parameter("groot", .6 / maxf(plas_r, .02) * .62); (plas.material_override as ShaderMaterial).set_shader_parameter("oud", smoothstep(60.0, 420.0, t))
	for q in sliert:
		if q.scale.y < .98: q.scale.y = minf(1.0, q.scale.y + dt * .45)
	for b in bot: if is_instance_valid(b[0]): b[0].transform = Transform3D(mens.B[12 + b[1] * 3], mens.breukpunt(b[1]) + mens.B[12 + b[1] * 3] * Vector3(0, -.03, -.035))
func _volg(dt: float) -> void:
	## dit lijf wordt bij de andere speler uitgerekend
	if doel_P.size() != 15: return
	var k := 1 - exp(-dt * 16.0)
	for i in 15: mens.P[i] = mens.P[i].lerp(doel_P[i], k); mens.Q[i] = mens.P[i]
	position = mens.uit_punten(); p = Vector2(mens.P[0].x, mens.P[0].z); _plas_en_bot(dt)
	if bewust > .5: mens.schrikt = maxf(mens.schrikt, .75 if iss >= 9 else (.45 if iss >= 4 else .2)); mens.ogen(dt)
	else: mens.mi.set_instance_shader_parameter("uitdr", Vector4(.62, .62, 0, .30) if dood else Vector4(1, 1, 0, .18))
var lig_t := 0.0; var rem_v := -1.0      # zo snel mag een lijf dat op straat ligt hooguit nog bewegen
func _uitglijden() -> void:
	## Wie op straat ligt, raakt alleen snelheid kwijt. Zonder deze grens kon een dubbelgevouwen lijf zichzelf aan de gang houden en meters wegglijden
	var gr := _grond(mens.P[0]); var hoog := maxf(maxf(mens.P[0].y, mens.P[1].y), mens.P[2].y) - gr
	if hoog > .55 or trek.size() or negeer: rem_v = -1.0; lig_t = 0.0; return
	if hoog > .32 and rem_v < 0.0: return
	lig_t += 1.0 / 120.0; if lig_t < .16: return      # eerst helemaal neerkomen, ook het hoofd
	if rem_v < 0.0:      # komt net neer: vanaf nu remt hij af zoals kleding over straat
		var v := Vector3.ZERO; for i in 15: v += (mens.P[i] - mens.Q[i]) * mens.GEW[i]
		rem_v = v.length() * 120.0 / 1.022 + 1.6
	rem_v = maxf(.10, rem_v - 4.2 / 120.0); var mx := rem_v / 120.0
	for i in 15: var d: Vector3 = mens.P[i] - mens.Q[i]; var l := d.length(); if l > mx: mens.Q[i] = mens.P[i] - d * (mx / l)
func _houd(l: Array) -> void:
	var d: Vector3 = mens.P[l[1]] - mens.P[l[0]]; var L := d.length(); if L > .0001: d *= (L - l[2]) / L * .5; mens.P[l[0]] += d; mens.P[l[1]] -= d
func _grond(q: Vector3) -> float: return Wereld.hoogte(Vector3(q.x, q.y + .8, q.z))
func _auto_bij() -> bool:
	for w in V.wagens:
		if (w.vel.length() if w.los else w.v) < .25 or w.midden().distance_squared_to(p) > 30.0: continue
		for i in 15: var l: Vector2 = V._lokaal(w, Vector2(mens.P[i].x, mens.P[i].z)); if absf(l.x) < w.M.W + .25 and absf(l.y) < w.M.L + .45: return true
	return false
var bij: Array = []      # alleen de auto's in de buurt; een keer per beeld uitgezocht
func _band(i: int, q: Vector3, r: float) -> Vector3:
	## een band of de bodem van een auto op dit punt. Rijdt het wiel eroverheen, dan ligt dit deel klem onder het gewicht
	for w in bij:
		if absf(w.f.x - q.x) > 6.0 or absf(w.f.y - q.z) > 6.0: continue
		var g := _grond(q); var sn: float = w.vel.length() if w.los else w.v; var k: int = Botsen.onder_wiel(w, q, r)
		if k >= 0 and q.y < g + .45:
			var d: float = (Vector2(q.x, q.z) - (w.wp[k] as Vector2)).dot(w.fwd) * signf(w.v if w.v != 0 else 1.0)
			q.y = minf(q.y, g + r * .62)
			if sn > .1: _overreden(i, w, k, sn)
			if d > .16 and sn < 3.0 and i in [0, 1]: var dv: Vector2 = w.fwd * signf(w.v) * .004; q.x += dv.x; q.z += dv.y      # langzaam: het wiel duwt eerst
			mens.Q[i] = q      # klem: geen zijwaartse beweging
		elif sn > .3:      # tussen de wielen: de bodemplaat sleept mee aan wat te hoog ligt
			var l: Vector2 = V._lokaal(w, Vector2(q.x, q.z)); var vrij: float = g + (.19 if w.t != 3 else .24)
			if absf(l.x) < w.M.W - .08 and absf(l.y) < w.M.L - .1 and q.y < g + .55 and q.y + r > vrij:
				q.y = maxf(g + r * .55, minf(q.y, vrij - r * .5)); var va: Vector2 = w.vel if w.los else w.fwd * w.v; var vq: Vector3 = (q - mens.Q[i]) * 120.0; mens.Q[i] = q - vq.lerp(Vector3(va.x, vq.y, va.y), .055) / 120.0
				if sn > 2.0 and randf() < .02: _schaaf(i, sn)
	return q
func _overreden(i: int, w, k: int, sn: float) -> void:
	## ruim driehonderd kilo per wiel. Wat dat doet hangt af van welk deel eronder komt, en nauwelijks van de snelheid
	if t - float(over_t.get(i, -9.0)) < .8: return
	over_t[i] = t; laatst = 0.0; klaar_ = false; var kant := 0 if (i in [3, 4, 5, 9, 10, 11]) else 1; var zijde: String = ["links", "rechts"][kant]; var bl := .35
	if sfx: sfx.speel("dreun%d" % (randi() % 3), mens.P[i], -3, .62); if not i in [5, 8, 11, 14]: sfx.speel("knap%d" % (randi() % 2), mens.P[i], -3, .8)
	match i:
		2: _wond(Vector3(.062, 1.66, -.04), .040, 1.0, 1.3, 1.5); _wond(Vector3(-.055, 1.63, -.07), .034, 1.0, 1.2, 1.4); _zet("hoofd", 6 if kracht > .15 else 5, "Hoofd", "verbrijzelde schedel, niet te overleven" if kracht > .15 else "schedel op meer plaatsen gebroken", "wiel", sn); plas_doel = maxf(plas_doel, .52); bl = 1.0
		0: _zet("bekken", 5, "Bekken", "verbrijzeld, slagaders in het bekken gescheurd", "wiel", sn); plas_doel = maxf(plas_doel, .20)
		1, 3, 6: _zet("borst", 5, "Borstkas", "ingedrukt, ribben aan beide kanten los, longen doorboord", "wiel", sn); _wond(Vector3(.0, 1.585, -.105), .020, .3, 0.0, 1.3); plas_doel = maxf(plas_doel, .16); bl = .5      # bloed uit de mond
		9, 12: _zet("dij%d" % kant, 3, "Dijbeen " + zijde, "verbrijzeld", "wiel", sn); bl = .4
		10, 13:
			if not letsel.has("been%d" % kant): _breek(kant, true, sn); letsel["been%d" % kant].door = "wiel"
			plas_doel = maxf(plas_doel, .24); bl = .8
		11, 14: _zet("enkel%d" % kant, 3, "Voet " + zijde, "verbrijzeld in de schoen", "wiel", sn)
		_: _zet("arm%d" % kant, 3, "Onderarm " + zijde, "verbrijzeld, huid losgetrokken van het vlees", "wiel", sn); bl = .7; var a_: Vector3 = mens.J[6 + kant * 3].lerp(mens.J[7 + kant * 3], .5); _vlek(Vector4(a_.x, a_.y, a_.z, .07))
	w.wbloed[k] = maxf(w.wbloed[k], bl)
	if w.speler and gevoeld.is_valid(): gevoeld.call(self, i, sn)
var over_t := {}; static var gevoeld := Callable()
func _schrap() -> void:
	## wie bij bewustzijn is, vangt zichzelf op: de nek spant na een tiende seconde, de armen komen na een kwart. Ouderen zijn trager en zwakker
	if bewust < .5 or dood or t < .10 or snel_ < .5 or trek.size() or teller.size(): return
	var val: Vector3 = (mens.P[1] - mens.Q[1]) * 120.0; val.y = 0.0; var arm := smoothstep(.16, .30, t * lerpf(.6, 1.0, clampf((broos - .7) / .3, 0, 1)))
	mens.schrap(val.normalized() if val.length() > .3 else Vector3.ZERO, arm * broos, broos * smoothstep(.08, .16, t))
const WRIJF := .56      # kleding en huid over droog asfalt. Met het stuiteren en rollen erbij remt een lijf zo met ongeveer twee derde van zijn gewicht, zoals gemeten
func _raak(i: int, q: Vector3, r: float, _it: int) -> Vector3:
	var vq: Vector3 = (q - mens.Q[i]) * 120.0
	if trek.has(i): q += ((trek[i] as Vector3) - q).limit_length(.022); mens.Q[i] = q - vq.limit_length(2.2) * .9 / 120.0
	if negeer:      # nog half in de auto: over de drempel, onder het dak door
		var l2: Vector2 = V._lokaal(negeer, Vector2(q.x, q.z)); var binnen: bool = absf(l2.x) < negeer.M.W + .04
		if binnen: q.y = clampf(q.y, negeer.y + (.52 if i in [0, 9, 12] else .34) + r * .3, negeer.y + negeer.M.dak)
	for w in bij:
		if w == negeer: continue
		if absf(w.f.x - q.x) > 6.0 or absf(w.f.y - q.z) > 6.0: continue
		var c := Botsen.punt(w, q, r)
		if c.is_empty(): continue
		var m2: Vector2 = Botsen._snel(w, Vector2(q.x, q.z)) if w.los else w.fwd * w.v; var va := Vector3(m2.x, 0, m2.y); var rel := vq - va; var vn: float = -rel.dot(c.n); var diep: float = minf(c.d, .16); q += c.n * diep; var tv: Vector3 = rel - c.n * rel.dot(c.n)
		mens.Q[i] = q - (va + tv * (1.0 - minf(1.0, .40 * diep * 120.0 / maxf(tv.length(), .001))) + c.n * maxf(0.0, vn * .06)) / 120.0
		if vn > 2.0: _klap(i, vn, c.vlak, w, c.l)
	if not negeer and _it == 5: q = _band(i, q, r)
	var g := _grond(q)
	if q.y < g + r * .5 or (q.y < g + r and not over_t.has(i)):
		var vn := -vq.y; var hoog: float = g + r * (.62 if over_t.has(i) else 1.0); var drukt := maxf(0.0, hoog - q.y); q.y = hoog; var gl := Vector3(vq.x, 0, vq.z); var wr := minf(1.0, (WRIJF - .14 * V.botsen.nat) * drukt * 120.0 / maxf(gl.length(), .001)); mens.Q[i] = Vector3(q.x, q.y, q.z) - (gl * (1.0 - wr) + Vector3(0, maxf(0, vn * .12), 0)) / 120.0
		if vn > 1.8: _klap(i, vn, "straat", null, Vector3.ZERO)
		if gl.length() > 3.0: _schaaf(i, gl.length())
	var s: Vector3 = V.wereld.duw_stil(q, r * .8)
	if s != q:
		var n := (s - q).normalized(); var vn := -vq.dot(n); q = s; mens.Q[i] = q - (vq - n * vq.dot(n)) * .7 / 120.0
		if vn > 2.5: _klap(i, vn, "muur", null, Vector3.ZERO)
	return q
# ------------------------------------------------------------------ van klap naar letsel
static func _kans(v: float, a: float, b: float) -> float: return smoothstep(a, b, v)
func _klap(i: int, v: float, vlak: String, w, l: Vector3) -> void:
	var k := "%d%s" % [i, vlak]
	if v <= piek.get(k, 0.0) + .6: return
	var eerst: bool = not piek.has(k); piek[k] = v; laatst = 0.0; var u := v / broos; var kant := 0 if (i in [3, 4, 5, 9, 10, 11]) else 1; var zijde := ["links", "rechts"][kant] as String
	if eerst and v > 3.0 and sfx: sfx.speel("dreun%d" % (randi() % 3), mens.P[i], clampf(-14 + v * 1.3, -12, 1), .9); if w and v > 4.0: sfx.speel("blik", mens.P[i], clampf(-16 + v * 1.4, -14, 2))
	match i:
		10, 11, 13, 14:
			if vlak in ["bumper", "kaprand"] and randf() < _kans(u, 5.5, 12.5): _breek(kant, u > 10.5 and randf() < _kans(u, 9.5, 17.0), v)
			elif u > 6.5 and vlak != "straat": _zet("knie" + str(kant), 2, "Knie " + zijde, "banden gescheurd, instabiel", vlak, v)
			elif vlak == "straat" and u > 6.5: _zet("enkel" + str(kant), 2, "Enkel " + zijde, "gebroken bij het neerkomen", vlak, v)
		0, 9, 12:
			if randf() < _kans(u, 7.0, 14.0): _zet("bekken", 3 if u < 11 else 4, "Bekken", "ringbreuk%s" % (", inwendige bloeding" if u > 11 else ""), vlak, v)
			elif u > 9.0 and i != 0: _zet("dij" + str(kant), 3, "Dijbeen " + zijde, "gebroken schacht", vlak, v)
			elif u > 3.5: _zet("heup", 1, "Heup", "diepe bloeduitstorting", vlak, v)
		1, 3, 6:
			if u > 8.5 and i == 1: _zet("borst", 4 if u > 12 else 3, "Borstkas", "ribben gebroken, %s" % ("klaplong en gekneusde long" if u > 11 else "gekneusde long"), vlak, v); _zet("nek", 3 if u > 13 else 1, "Nek", "wervel gebroken" if u > 13 else "verrekt", vlak, v)
			elif u > 5.5 and i == 1: _zet("borst", 2, "Borstkas", "twee tot drie ribben gebroken", vlak, v)
			elif u > 4.2 and i != 1: _zet("sleutel" + str(kant), 2, "Sleutelbeen " + zijde, "gebroken", vlak, v)
		5, 8, 4, 7:
			if u > 5.0: _zet("pols" + str(kant), 2, "Pols " + zijde, "gebroken, opgevangen met de hand" if vlak == "straat" else "gebroken", vlak, v)
		2:
			if vlak in ["voorruit", "kaprand", "motorkap", "dak"] and v > 3.5 and w:
				if vlak == "voorruit" and v > 5.0: V.botsen.ruitbloed(w, l, clampf(.03 + v * .006, .05, .16))
				if vlak == "voorruit" and sfx: sfx.speel("ruit", mens.P[2], clampf(-10 + v, -8, 2))
				if vlak == "voorruit": V.botsen.ster(w, l, clampf(.16 + v * .035, .2, .65))
				else: V.botsen.deuk(w, l, Vector3(0, -.03 - v * .004, .02), .24)
				V.botsen.verf(w)
			_hoofd(u, vlak, v)
	if w and i in [0, 9, 12, 1, 3, 6] and v > 4.0 and vlak in ["motorkap", "kaprand", "voorruit"]:
		V.botsen.deuk(w, l, Vector3(0, -.02 - v * .005, .012), .34); if vlak == "voorruit": V.botsen.ster(w, l, .45)
		V.botsen.verf(w)
	if w and i in [10, 11, 13, 14] and v > 6.0 and vlak == "bumper": V.botsen.deuk(w, l, Vector3(0, 0, .012 + v * .0025), .22); if absf(l.x) > w.M.W * .55 and v > 7: w.licht_kapot[0 if l.x < 0 else 1] = true
func _hoofd(u: float, vlak: String, v: float) -> void:
	var b: Vector3 = mens.J[4]; var zij := signf(randf() - .5); var pl := Vector3(zij * .052, 1.665, -.062)
	if u > 3.2:
		_wond(pl, .020 + minf(v, 14) * .0012, 1.0, clampf((u - 3.0) * .22, .2, 1.3), clampf(u * .12, .3, 1.5)); plas_doel = maxf(plas_doel, clampf((u - 3.5) * .045, 0, .34))
	if u > 12.5 and randf() < _kans(u, 11.5, 17.0): _zet("hoofd", 5, "Hoofd", "schedelbasisbreuk, zware hersenbloeding", vlak, v)
	elif u > 8.0: _zet("hoofd", 4, "Hoofd", "schedelbreuk met bloeding onder het schedeldak", vlak, v)
	elif u > 5.5: _zet("hoofd", 3, "Hoofd", "hersenkneuzing, bewusteloos geraakt", vlak, v)
	elif u > 3.4: _zet("hoofd", 2, "Hoofd", "zware hersenschudding, gapende hoofdwond", vlak, v)
	if b == Vector3.ZERO: return
func _breek(k: int, open: bool, v: float) -> void:
	var n := "been%d" % k
	if letsel.has(n): return
	_zet(n, 3 if open else 2, "Onderbeen " + (["links", "rechts"][k] as String), ("open breuk van scheenbeen en kuitbeen, bot door de huid" if open else "scheenbeen en kuitbeen gebroken, met wigvormig stuk"), "bumper", v); mens.breek_been(k, randf_range(.75, 1.25) if open else randf_range(.35, .65)); var j: PackedVector3Array = mens.J; var pl: Vector3 = j[12 + k * 3].lerp(j[13 + k * 3], .43)
	_vlek(Vector4(pl.x, pl.y, pl.z - .02, .115 if open else .045)); if sfx: sfx.speel("knap%d" % (randi() % 2), mens.P[10 + k * 3], 0)
	if open:
		var x := MeshInstance3D.new(); x.mesh = _botmesh(); mens.skel.add_child(x) if false else add_child(x); bot.append([x, k])
static var _bm: ArrayMesh
static func _botmesh() -> ArrayMesh:
	if not _bm:
		var b = Bw.Bouw.new(); b.rond("creme", Vector3(0, .07, .012), Vector3(0, -.006, -.030), .0125, .0115, 9, false); b.rond("rood", Vector3(0, .01, -.021), Vector3(0, -.004, -.029), .0085, .0085, 8)
		for q in [[-.006, -.030, .004], [.007, -.022, .003], [.001, -.036, .004]]: b.rond("creme", Vector3(q[0], .004, -.026), Vector3(q[0] * 1.2, q[1] * .7, -.040), q[2], .0008, 5)
		_bm = b.klaar()
	return _bm
func _zet(n: String, ais: int, deel: String, wat: String, vlak: String, v: float) -> void:
	if letsel.has(n) and letsel[n].ais >= ais: return
	var door: String = {"bumper": "bumper", "kaprand": "rand van de motorkap", "motorkap": "motorkap", "voorruit": "voorruit", "dak": "dak", "straat": "klap op de straat", "muur": "muur of paal", "wiel": "overreden door een wiel", "zij": "zijkant van de auto", "grond": "vuistslag", "schop": "trap", "stamp": "stamp met de hak", "mes": "mes", "handen": "met blote handen", "achterkant": "achterkant van de auto"}.get(vlak, vlak); letsel[n] = {"ais": ais, "deel": deel, "wat": wat, "door": door, "v": v}; _iss()
	if ais >= 3 and n.begins_with("hoofd"): bewust = 0.0
func _iss() -> void:
	## Injury Severity Score: de drie zwaarst getroffen gebieden, gekwadrateerd en opgeteld
	var g := {}; for k in letsel: var r := "hoofd" if k in ["hoofd", "nek", "neus", "wenk", "kaak", "oogkas"] else ("hoofd" if k == "hals" else "buik" if k in ["milt", "buik", "rug"] else "borst" if k in ["borst"] else ("been" if k.begins_with("been") or k.begins_with("dij") or k.begins_with("knie") or k.begins_with("enkel") or k in ["bekken", "heup"] else "arm")); g[r] = maxi(g.get(r, 0), letsel[k].ais)
	var l: Array = g.values(); l.sort(); l.reverse(); iss = 0
	for i in mini(3, l.size()): iss += l[i] * l[i]
	if l.size() and l[0] >= 6: iss = 75
func _schaaf(i: int, v: float) -> void:
	if vlek.size() >= 8 or randf() > .02 * v: return
	var j: PackedVector3Array = mens.J; var q: Vector3 = [j[0] + Vector3(.13, .02, 0), j[2] + Vector3(0, .1, .11), Vector3.ZERO, j[5], j[6], j[7], j[8], j[9], j[10], j[11] + Vector3(-.06, -.05, 0), j[12] + Vector3(0, 0, -.05), j[13], j[14] + Vector3(.06, -.05, 0), j[15] + Vector3(0, 0, -.05), j[16]][i]
	if i == 2: _wond(Vector3(.045 if randf() < .5 else -.045, 1.60, -.070), .024, .7, .25, .35); return
	_vlek(Vector4(q.x, q.y, q.z, -.075)); if not letsel.has("schaaf"): _zet("schaaf", 1, "Huid", "schaafwonden, straatvuil in de huid", "straat", v)
func _vlek(q: Vector4) -> void:
	for o in vlek: if Vector3(o.x, o.y, o.z).distance_to(Vector3(q.x, q.y, q.z)) < .05: return
	if vlek.size() < 8: vlek.append(q); mens.vlekken(vlek)
func _wond(pl: Vector3, r: float, bl: float, sn: float, bd: float) -> void:
	for i in wond.size(): if Vector3(wond[i].x, wond[i].y, wond[i].z).distance_to(pl) < .03: mate[i] = Vector4(maxf(mate[i].x, bl), maxf(mate[i].y, sn), maxf(mate[i].z, bd), .10); mens.huidletsel(wond, mate); return
	if wond.size() < 8: wond.append(Vector4(pl.x, pl.y, pl.z, r)); mate.append(Vector4(bl, sn, bd, .10)); mens.huidletsel(wond, mate)
func klop(i: int, v: float, soort: String, ri: Vector3) -> Dictionary:
	## een klap, trap of stamp op iemand die ligt. Het letsel bouwt per lichaamsdeel op
	var g_ := "hoofd" if i == 2 else ("romp" if i in [0, 1] else ("arm%d" % (0 if i < 6 else 1) if i in [4, 5, 7, 8] else "been%d" % (0 if i < 12 else 1))); var zw := {"grond": 1.0, "schop": 1.6, "stamp": 2.0}[soort] as float / broos; teller[g_] = teller.get(g_, 0.0) + zw; var c: float = teller[g_]; var u := {"bloed": 0.0}; klaar_ = false; if stijf and soort != "schop": schok(i, .05)
	elif stijf: ontdooi()
	if not stijf: rest = 0.0; laatst = 0.0; rem_v = -1.0
	var kant := 0 if (i in [3, 4, 5, 9, 10, 11]) else 1; var zijde := ["links", "rechts"][kant] as String
	if not stijf:
		mens.Q[i] -= ri * v * .30 / 120.0; for b in 15: if b != i: mens.Q[b] -= ri * v * .035 / 120.0
	if sfx: sfx.speel("dreun%d" % (randi() % 3), mens.P[i], -4 if soort != "grond" else -7, .95 if i != 2 else 1.1)
	var kn := func(n_: int): if sfx: sfx.speel("knap%d" % (n_ % 2), mens.P[i], -2)
	match g_:
		"hoofd":
			var z := 1.0 if randf() < .5 else -1.0; plas_doel = maxf(plas_doel, minf(.42, c * .035)); u.bloed = clampf(.2 + c * .08, 0, 1)
			if c < 1.4: _wond(Vector3(.004, 1.612, -.112), .026, .9, .2, 1.0); _zet("neus", 1, "Neus", "gebroken, bloedt achter in de keel", soort, v); kn.call(0)
			elif c < 3.0: _wond(Vector3(.036 * z, 1.664, -.083), .022, 1.0, 1.0, 1.2); _zet("wenk", 1, "Wenkbrauw", "gescheurd tot op het bot", soort, v)
			elif c < 4.6: _wond(Vector3(.010, 1.576, -.100), .026, .8, 1.1, 1.4); _zet("kaak", 2, "Onderkaak", "op twee plaatsen gebroken, tanden eruit", soort, v); u.tand = true; kn.call(1); u.tekst = "Er tikt iets op de stenen. Een kies."
			elif c < 6.5: _wond(Vector3(.040 * z, 1.632, -.080), .034, 1.0, .5, .8); _zet("oogkas", 2, "Oogkas", "ingedrukt, oog zit dicht en kijkt niet meer mee", soort, v); kn.call(0)
			elif c < 9.0: _hoofd_ais(3, "hersenkneuzing, bewusteloos", soort, v); bewust = 0.0; u.tekst = "Het verzet houdt op. De ademhaling snurkt."
			elif c < 13.0: _hoofd_ais(4, "schedelbreuk met bloeding onder het schedeldak, middengezicht los", soort, v); bewust = 0.0; _wond(Vector3(.070 * z, 1.662, -.035), .030, 1.0, 1.2, 1.3); u.tand = true; kn.call(1)
			else: _hoofd_ais(5, "verbrijzelde aangezichtsschedel, hersenzwelling", soort, v); bewust = 0.0; kn.call(0); u.tekst = "Er beweegt niets meer. Jij bent de enige die nog geluid maakt."
		"romp":
			if c < 1.8: _zet("borst", 1, "Borstkas", "gekneusde ribben", soort, v)
			elif c < 4.5: _zet("borst", 2, "Borstkas", "drie ribben gebroken, ademen steekt", soort, v); kn.call(0)
			elif c < 8.0: _zet("borst", 3, "Borstkas", "vier of meer ribben gebroken, klaplong", soort, v); kn.call(1); u.tekst = "Bij elke ademhaling piept het."
			else: _zet("milt", 4, "Buik", "gescheurde milt, bloeding in de buikholte", soort, v); u.tekst = "Het gezicht wordt grauw. Dit zit van binnen."
		"been0", "been1":
			if soort == "stamp" and c > 3.0 and not letsel.has("been%d" % kant): _breek(kant, c > 5.0 or randf() < .35, v); letsel["been%d" % kant].door = "stamp met de hak"; u.bloed = .5; u.tekst = "Je voelt het door je zool heen breken."
			elif not letsel.has("been%d" % kant): _zet("knie%d" % kant, 1, "Been " + zijde, "diepe spierkneuzing", soort, v)
		_:
			if i in [5, 8] and soort == "stamp": _zet("pols%d" % kant, 2, "Hand " + zijde, "drie middenhandsbeentjes en twee vingers gebroken", soort, v); kn.call(0)
			elif c > 2.5: _zet("arm%d" % kant, 2, "Onderarm " + zijde, "ellepijp gebroken bij het afweren", soort, v); kn.call(1)
			else: _zet("arm%d" % kant, 1, "Onderarm " + zijde, "bloeduitstortingen van het afweren", soort, v)
	return u
# ------------------------------------------------------------------ mes en blote handen
var plas_p := Vector3.INF; var kop_af := false; var buik_open := 0.0; var gat = null; var sliert: Array = []; var steken := 0; var vingers := [0, 0]
const Mv := preload("res://scripts/nl_vies.gd")
static func _vlees(n: String) -> Mesh: return load("res://assets/slager/%s.res" % n)
static var _vm: StandardMaterial3D
static func vleesstof() -> StandardMaterial3D:
	if not _vm: _vm = StandardMaterial3D.new(); _vm.vertex_color_use_as_albedo = true; _vm.roughness = .11; _vm.metallic_specular = .7; _vm.albedo_color = Color(.56, .27, .25)
	return _vm
static func buik_z(n: String) -> float:
	## hoe ver steekt de buik van dit model naar voren
	if not _bz.has(n):
		var z := 0.0; var me: ArrayMesh = mens_mesh(n)
		for i in me.get_surface_count(): for p_ in me.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]: if absf(p_.x) < .05 and absf(p_.y - 1.05) < .06: z = minf(z, p_.z)
		_bz[n] = z
	return _bz[n]
static var _bz := {}
static func mens_mesh(n: String) -> ArrayMesh: return load("res://assets/mens/buurt_%s.res" % n)
func _aan(bot_: int, mesh: String, p_: Vector3, r := Vector3.ZERO, s := Vector3.ONE) -> MeshInstance3D:
	var at := BoneAttachment3D.new(); at.bone_name = mens.F.BONES[bot_]; mens.skel.add_child(at); return Mv.ding(at, _vlees(mesh), p_ - mens.J[bot_], vleesstof(), r, s)
func steek(i: int) -> Dictionary:
	## een messteek in wat er het dichtst bij het midden van het beeld ligt
	steken += 1; var u := {"bloed": .7}
	if stijf: klaar_ = false; schok(i, .035)
	else: rest = 0.0; laatst = 0.0; klaar_ = false
	var kant := 0 if (i in [3, 4, 5, 9, 10, 11]) else 1; var zijde: String = ["links", "rechts"][kant]; var x := randf_range(-.07, .07)
	if sfx: sfx.speel("snij%d" % (randi() % 2), mens.P[i], 2, randf_range(.85, 1.1)); sfx.speel("splat", mens.P[i], -7, 1.2)
	match i:
		2: _wond(Vector3(signf(x) * randf_range(.02, .05), randf_range(1.58, 1.67), -.085), .020, .3, 1.5, 1.5); _zet("hoofd", 3 if steken < 3 else 5, "Gezicht", "steekwond door de wang tot in de mond" if steken < 3 else "steekwond door de oogkas tot in de hersenen", "mes", 8.0); plas_doel = maxf(plas_doel, .30); u.tekst = ""
		0: _vlek(Vector4(x, 1.02 + randf_range(-.05, .06), buik_z(naam), .09)); _zet("buik", 3 if steken < 3 else 4, "Buik", "steekwond, darm geraakt" if steken < 3 else "meerdere steekwonden, lever en darmen geraakt", "mes", 8.0); plas_doel = maxf(plas_doel, minf(.50, .16 + steken * .06)); u.tekst = "Het is warm aan je hand." if steken == 1 else ""
		1, 3, 6: _vlek(Vector4(x * 1.3, 1.30 + randf_range(-.05, .06), -.13, .09)); _zet("borst", 4 if steken < 3 else 5, "Borstkas", "steekwond tussen de ribben, long klapt in" if steken < 3 else "steekwonden in long en hart", "mes", 8.0); plas_doel = maxf(plas_doel, minf(.50, .20 + steken * .06)); u.tekst = "Er borrelt schuim uit de wond." if steken == 1 else ""
		4, 5, 7, 8: var a_: Vector3 = mens.J[6 + kant * 3].lerp(mens.J[7 + kant * 3], .4); _vlek(Vector4(a_.x, a_.y, a_.z, .06)); _zet("arm%d" % kant, 2, "Onderarm " + zijde, "diepe snee van het afweren, pees door", "mes", 7.0); plas_doel = maxf(plas_doel, .12)
		_: var b_: Vector3 = mens.J[11 + kant * 3].lerp(mens.J[12 + kant * 3], .5); _vlek(Vector4(b_.x, b_.y, b_.z - .06, .09)); _zet("dij%d" % kant, 3, "Bovenbeen " + zijde, "steekwond, slagader geraakt", "mes", 8.0); plas_doel = maxf(plas_doel, .42); u.tekst = "Het bloed komt met stoten. Dat is de slagader."
	if steken >= 5: bewust = 0.0
	return u
func breek_arm(k: int) -> void:
	klaar_ = false; schok(4 + k * 3, .05); mens.breek_arm(k, randf_range(.9, 1.3)); _zet("arm%d" % k, 3, "Onderarm " + (["links", "rechts"][k] as String), "spaakbeen en ellepijp dwars doormidden, hand hangt scheef", "handen", 5.0); var a_: Vector3 = mens.J[6 + k * 3].lerp(mens.J[7 + k * 3], .5); _vlek(Vector4(a_.x, a_.y, a_.z, .045))
	if sfx: sfx.speel("knap0", mens.P[5 + k * 3], 5, .75); sfx.speel("breek", mens.P[5 + k * 3], 1, .9)
func breek_vinger(k: int, f: int) -> void:
	klaar_ = false; schok(5 + k * 3, .03); mens.breek_vinger(k, f, randf_range(1.45, 1.95)); vingers[k] += 1; _zet("vinger%d" % k, 1, "Hand " + (["links", "rechts"][k] as String), ["", "een vinger", "twee vingers", "drie vingers", "vier vingers"][vingers[k]] + " achterover gebroken", "handen", 4.0)
	letsel["vinger%d" % k].wat = ["", "een vinger", "twee vingers", "drie vingers", "vier vingers"][vingers[k]] + " achterover gebroken"
	if sfx: sfx.speel("knap%d" % (f % 2), mens.P[5 + k * 3], 4, 1.35)
func op_rug() -> float: return (mens.B[2] * Vector3(0, 0, -1)).y      # 1 = borst recht omhoog
# Wie eenmaal ligt, ligt vast. Zou het lijf steeds opnieuw worden doorgerekend, dan kruipt het over straat: de gewrichten blijven elkaar duwen.
# Alleen een trap of een auto maakt het weer los.
var stijf := false; var gedragen := false; var rustP: Array[Vector3] = []; var stuip := {}; var beweegt := 0.0; var traag_t := 0.0; var rol := {}
func bevries() -> void:

	stijf = true; rustP = mens.P.duplicate(); stuip = {}; for i in 15: mens.Q[i] = mens.P[i]
	leunt = _naast_auto(); rest = 1.3
	if not klaar_: _eindoordeel()
var leunt := false; var snel_ := 0.0
func _naast_auto() -> bool:
	if rustP[0].y < _grond(rustP[0]) + .20 and rustP[2].y < _grond(rustP[2]) + .30: return false
	return V.wagens.any(func(w): return range(15).any(func(i): var l: Vector2 = V._lokaal(w, Vector2(mens.P[i].x, mens.P[i].z)); return absf(l.x) < w.M.W + .16 and absf(l.y) < w.M.L + .16))
func ontdooi() -> void:
	if not stijf: return
	stijf = false; traag_t = 0.0; rest = 0.0; laatst = 0.0; klaar_ = false; rem_v = -1.0; for i in 15: mens.Q[i] = mens.P[i]
func schok(i: int, kracht: float) -> void:
	## een lijf dat vastligt schokt alleen even op
	beweegt = .6
	for k in 15: var af_: float = mens.P[k].distance_to(mens.P[i]); stuip[k] = (stuip.get(k, Vector3.ZERO) as Vector3) + Vector3(randf_range(-.4, .4), randf_range(.5, 1.0), randf_range(-.4, .4)) * kracht * exp(-af_ * 3.5)
func _ligt_vast(dt: float) -> void:
	if not leunt and rol.is_empty() and trek.is_empty(): _zak(dt)
	rest = 1.3; beweegt = maxf(0.0, beweegt - dt)
	if _auto_bij(): ontdooi(); return
	if leunt and not _naast_auto(): leunt = false; ontdooi(); return      # de auto waar hij tegenaan lag, is weg
	if rol.size(): _rol_tik(dt)
	var adem_ := (sin(t * (2.6 if bewust > .5 else 1.7)) * .5 + .5) * .012 if not dood else 0.0
	for k in stuip.keys(): stuip[k] = (stuip[k] as Vector3) * exp(-dt * 9.0); if stuip[k].length() < .0008: stuip.erase(k)
	for i in 15: mens.P[i] = rustP[i] + (stuip.get(i, Vector3.ZERO) as Vector3)
	mens.P[1].y += adem_
	if bewust > .5 and trek.is_empty() and rol.is_empty():      # kronkelen van de pijn, op de plaats
		beweegt = maxf(beweegt, .1); mens.P[2] += Vector3(sin(t * 1.3), 0, cos(t * .8)) * .012; for i in [5, 8]: mens.P[i] += Vector3(sin(t * 1.1 + i), 0, cos(t * .9 + i)) * .018
		kreun -= dt
		if kreun < 0: kreun = randf_range(2.2, 6.5); if af < 35.0: sfx.speel("pers%d" % (randi() % 3), mens.P[2], -12, stem)
	for k in 2:      # een arm die wordt vastgehouden, komt mee; de schouder blijft liggen
		var a := 3 + k * 3
		if trek.has(a + 2) or trek.has(a + 1):
			beweegt = .3; var e: Vector3 = trek.get(a + 2, rustP[a + 2]); rustP[a + 2] = rustP[a + 2].lerp(e, 1 - exp(-dt * 9.0)); rustP[a + 1] = rustP[a + 1].lerp(trek.get(a + 1, rustP[a].lerp(rustP[a + 2], .5) + Vector3(0, .04, 0)), 1 - exp(-dt * 9.0)); var l1: float = mens._rest(a).distance_to(mens._rest(a + 1)) * mens.maat; var l2: float = mens._rest(a + 1).distance_to(mens._rest(a + 2)) * mens.maat
			for n in 4: rustP[a + 1] = rustP[a] + (rustP[a + 1] - rustP[a]).normalized() * l1; rustP[a + 2] = rustP[a + 1] + (rustP[a + 2] - rustP[a + 1]).normalized() * l2
		else:      # losgelaten: terug op straat
			for q in [a + 1, a + 2]: var gr: float = _grond(rustP[q]) + mens.DIK[q] * mens.maat; if rustP[q].y > gr + .10: rustP[q].y = move_toward(rustP[q].y, gr, dt * 1.6); beweegt = .2
	position = mens.uit_punten(); p = Vector2(mens.P[0].x, mens.P[0].z)
	if bewust > .5: mens.schrikt = maxf(mens.schrikt, .75 if iss >= 9 else (.45 if iss >= 4 else .2)); mens.ogen(dt)
	else: mens.mi.set_instance_shader_parameter("uitdr", Vector4(.62, .62, 0, .30) if dood else Vector4(1, 1, 0, .18))
	_plas_en_bot(dt)
func _zak(dt: float) -> void:
	## wie half overeind tot stilstand kwam, zakt alsnog rustig plat. De plek waar het hoofd ligt verandert niet
	var te_hoog := 0.0
	for i in [0, 1, 3, 6, 9, 10, 12, 13]: te_hoog = maxf(te_hoog, rustP[i].y - _grond(rustP[i]) - mens.DIK[i] * mens.maat - (.09 if i in [3, 6, 9, 12] else .05))
	if te_hoog <= 0.0: return
	beweegt = .3; var d := minf(te_hoog, dt * .55)
	for i in 15: rustP[i].y = maxf(rustP[i].y - d * clampf((rustP[i].y - _grond(rustP[i])) / (te_hoog + .1), 0, 1), _grond(rustP[i]) + mens.DIK[i] * mens.maat)
	for n in 6:
		for l in mens.links:
			var v: Vector3 = rustP[l[1]] - rustP[l[0]]; var L := v.length(); if L < .0001: continue
			v *= (L - l[2]) / L * .5; v.y *= .2; rustP[l[0]] += v; rustP[l[1]] -= v
func rol_begin() -> void:
	## op zijn rug draaien: een vaste beweging om de lengteas, met de heup op de grond
	if not stijf: bevries()
	if op_rug() > .55 or rol.size(): return
	rol = {"van": rustP.duplicate(), "u": 0.0, "k": 1.0 if (mens.B[2] * Vector3(1, 0, 0)).y > 0.0 else -1.0, "h": acos(clampf(op_rug(), -1, 1))}
func _rol_tik(dt: float) -> void:
	rol.u = minf(1.0, rol.u + dt / .95); beweegt = .3; var u: float = rol.u * rol.u * (3.0 - 2.0 * rol.u); var van: Array = rol.van; var a: Vector3 = van[0]; var as_: Vector3 = (van[1] - van[0]).normalized()
	for i in 15:
		var q: Vector3 = a + (van[i] - a).rotated(as_, rol.h * rol.k * u); var gr: float = _grond(q) + mens.DIK[i] * mens.maat; q.y = maxf(q.y, gr)
		if i > 2: q.y = lerpf(q.y, gr, smoothstep(.55, 1.0, u))      # armen en benen vallen neer
		rustP[i] = q
	for n in 10:      # lengtes van de botten kloppend maken, zonder de romp te verplaatsen
		for l in mens.links:
			var d: Vector3 = rustP[l[1]] - rustP[l[0]]; var L := d.length(); if L < .0001: continue
			d *= (L - l[2]) / L; if l[0] in [0, 1]: rustP[l[1]] -= d
			else: rustP[l[0]] += d * .5; rustP[l[1]] -= d * .5
		for i in 15: rustP[i].y = maxf(rustP[i].y, _grond(rustP[i]) + mens.DIK[i] * mens.maat)
	if rol.u >= 1.0: rol = {}
func snijd_buik(v: float) -> void:
	## v loopt van 0 naar 1: eerst de snee, dan wijkt de wond, dan komt de inhoud
	buik_open = maxf(buik_open, v); var z := buik_z(naam)
	if gat == null and v > .04: gat = _aan(1, "buikopen", Vector3(0, 1.03, z + .010)); _vlek(Vector4(0, 1.0, z, .14)); _vlek(Vector4(.07, .95, z, .11)); _vlek(Vector4(-.08, 1.06, z, .10)); _zet("buik", 4, "Buik", "van heup tot heup opengesneden", "mes", 5.0)
	if gat: var w := smoothstep(.25, .9, v); gat.scale = Vector3(clampf(v * 1.6, .12, 1.25), lerpf(.10, 1.05, w), lerpf(.25, 1.0, w))
	plas_doel = maxf(plas_doel, v * .55)
	if v >= 1.0 and sliert.is_empty():
		for q in [[Vector3(.045, 1.02, z + .002), Vector3(-.35, .1, .5), .92], [Vector3(-.05, .99, z), Vector3(-.2, -.2, -.6), 1.0]]: sliert.append(_aan(1, "darmen", q[0], q[1], Vector3.ONE * q[2] * Vector3(1, .05, 1)))
		_zet("buik", 5, "Buik", "opengesneden, darmen liggen buiten het lichaam", "mes", 5.0); klaar_ = false; bewust = .3
func onthoofd() -> void:
	if kop_af: return
	kop_af = true; bewust = 0.0; dood = true; klaar_ = false; schok(1, .03); mens.kap(false); _aan(3, "nekstomp", Vector3(0, mens.KAP - .004, .010), Vector3(-.18, 0, 0), Vector3.ONE * 1.06); _zet("hals", 6, "Hals", "hoofd van de romp gescheiden", "mes", 5.0); plas_doel = maxf(plas_doel, .60); _vlek(Vector4(0, 1.46, -.09, .13)); _vlek(Vector4(0, 1.44, .09, .12))
func _hoofd_ais(a: int, wat: String, soort: String, v: float) -> void: _zet("hoofd", a, "Hoofd", wat, soort, v)
func _pijnplek() -> Vector3:
	for k in 2: if letsel.has("been%d" % k): return mens.P[10 + k * 3].lerp(mens.P[9 + k * 3], .35)
	return mens.P[0].lerp(mens.P[1], .3) if letsel.has("borst") or letsel.has("bekken") else mens.P[1]
func _eindoordeel() -> void:
	klaar_ = true; if letsel.is_empty(): _zet("blauw", 1, "Lichaam", "blauwe plekken en schrik", "straat", 2.0)
	var h: int = letsel.get("hoofd", {"ais": 0}).ais; var kd := clampf(1.0 / (1.0 + exp(-(iss - 38.0 + (8.0 if broos < .8 else 0.0)) / 7.0)), 0, .97); dood = (kracht < kd and iss >= 16) or iss >= 75 or dood; adem = not dood
	if dood: bewust = 0.0
	elif h >= 3: bewust = 0.0
	if h == 2 and teller.is_empty(): bewust = 1.0
func rapport() -> String:
	var u := "%s, %d jaar\n" % [NAAM.get(naam, naam), LEEFTIJD.get(naam, 40)]; u += ("Geen ademhaling, geen pols" if dood else ("Bewusteloos, ademt" if bewust < .5 else "Bij bewustzijn, veel pijn" if iss > 4 else "Bij bewustzijn")) + "\n\n"; var l: Array = letsel.values(); l.sort_custom(func(a, b): return a.ais > b.ais)
	for q in l: u += "%s: %s\n     %s\n" % [q.deel, q.wat, q.door + ("" if q.door in ["vuistslag", "trap", "stamp met de hak", "mes", "met blote handen"] else ", %d km/u" % roundi(q.v * 3.6))]
	return u + ("\nBotssnelheid %d km/u     " % roundi(auto_v * 3.6) if auto_v > .5 else "\n") + "Letselscore (ISS) %d van 75" % iss
func _maak_plas() -> void:
	plas = MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(1.2, 1.2); plas.mesh = q; plas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := ShaderMaterial.new(); m.shader = load("res://shaders/bloed.gdshader"); m.set_shader_parameter("zaad", randf() * 40.0); m.render_priority = 1; plas.material_override = m; add_child(plas)
# ------------------------------------------------------------------ de fiets zelf
class Wrak extends Node3D:
	var nid := 0; var baas := 0; var net_t := 0.0
	var P: Array[Vector3] = []; var Q: Array[Vector3] = []; var L := []; var V; var rest := 0.0; var acc := 0.0; var rust: Array[Vector3] = [Vector3(0, .348, -.57), Vector3(0, .348, .55), Vector3(-.28, 1.02, -.12), Vector3(.28, 1.02, -.12), Vector3(0, .90, .36)]; const RR := [.34, .34, .05, .05, .06]; var fiets; var sfx; var t := 0.0; var krom := 0.0
	func maak(x, van: Transform3D, v: Vector3, verkeer, geluid) -> void:
		fiets = x; V = verkeer; sfx = geluid
		for i in 5: P.append(van * rust[i]); Q.append(P[i] - v / 120.0)
		for i in 5: for j in range(i + 1, 5): L.append([i, j, rust[i].distance_to(rust[j])])
	func tik(dt: float) -> void:
		t += dt
		if rest > .3: for w in V.wagens: if (w.vel.length() if w.los else w.v) > .25 and w.midden().distance_squared_to(Vector2(P[0].x, P[0].z)) < 14.0: rest = 0.0
		if rest > 1.0: return
		acc += minf(dt, .05)
		while acc > 1.0 / 120.0: acc -= 1.0 / 120.0; _stap()
		var s := 0.0; for i in 5: s = maxf(s, P[i].distance_to(Q[i]) * 120.0)
		rest = rest + dt if s < .25 else 0.0; _toon()
	func _stap() -> void:
		for i in 5: var v := ((P[i] - Q[i]) * .996).limit_length(.27); Q[i] = P[i]; P[i] += v + Vector3(0, -9.81 / 14400.0, 0)
		for it in 6:
			for l in L: var d := P[l[1]] - P[l[0]]; var n := d.length(); d *= (n - l[2]) / maxf(n, .001) * .5; P[l[0]] += d; P[l[1]] -= d
			if it % 3 == 2: for i in 5: _raak(i)
	func _raak(i: int) -> void:
		var q := P[i]; var vq := (q - Q[i]) * 120.0; var n_ := (P[3] - P[2]).normalized(); var r: float = RR[i] if i > 1 else maxf(.03, .34 * sqrt(maxf(0.0, 1.0 - n_.y * n_.y)))      # wiel dat plat ligt is dun
		for w in V.wagens:
			if absf(w.f.x - q.x) > 6.0 or absf(w.f.y - q.z) > 6.0: continue
			var c := Botsen.punt(w, q, minf(r, .16))
			if c.is_empty(): continue
			var m2: Vector2 = Botsen._snel(w, Vector2(q.x, q.z)) if w.los else w.fwd * w.v; var va := Vector3(m2.x, 0, m2.y); var rel := vq - va; q += c.n * minf(c.d, .14); Q[i] = q - (va + (rel - c.n * rel.dot(c.n)) * .8) / 120.0
			if -rel.dot(c.n) > 4.0 and i < 2: krom = maxf(krom, minf(.6, -rel.dot(c.n) * .03)); if t < .3 or randf() < .02: sfx.speel("blik", q, -4)
		var g := Wereld.hoogte(Vector3(q.x, q.y + .8, q.z))
		for w in V.wagens:      # wiel eroverheen, of klem onder de bodem
			if absf(w.f.x - q.x) > 6.0 or absf(w.f.y - q.z) > 6.0: continue
			var sn: float = w.vel.length() if w.los else w.v
			if Botsen.onder_wiel(w, q, .12) >= 0 and q.y < g + .5:
				q.y = minf(q.y, g + .05); Q[i] = q
				if sn > .3 and krom < .85: krom = minf(.85, krom + .06); if randf() < .25: sfx.speel("metaal", q, -6, .8)
			elif sn > .3:
				var l: Vector2 = V._lokaal(w, Vector2(q.x, q.z))
				if absf(l.x) < w.M.W - .06 and absf(l.y) < w.M.L - .08 and q.y < g + .7:
					if q.y > g + .16: q.y = g + .16
					var va: Vector2 = w.vel if w.los else w.fwd * w.v; Q[i] = Q[i].lerp(q - Vector3(va.x, 0, va.y) / 120.0, .10)
					if randf() < .004 * sn: sfx.speel("metaal", q, -14, .7)
		var ws: Vector3 = V.wereld.duw_stil(q, r * .8)      # muren, palen en geparkeerde auto's houden ook een fiets tegen
		if ws != q: var nn := (ws - q).normalized(); var v2 := (q - Q[i]) * 120.0; q = ws; Q[i] = q - (v2 - nn * minf(0.0, v2.dot(nn)) * 1.2) * .7 / 120.0
		if q.y < g + r:
			q.y = g + r; var gl := Vector3(vq.x, 0, vq.z); Q[i] = q - (gl * (1.0 - minf(1.0, .11 / maxf(gl.length(), .02))) + Vector3(0, maxf(0, -vq.y * .2), 0)) / 120.0
			if vq.y < -2.0 and sfx and randf() < .4: sfx.speel("metaal", q, clampf(-18 - vq.y * 2, -16, -4), 1.3)
		P[i] = q
	func _toon() -> void:
		var z := (P[1] - P[0]).normalized(); var x := (P[3] - P[2]); x = (x - z * x.dot(z)).normalized(); var y := z.cross(x); var b := Basis(x, y, z); var o := (P[0] + P[1] + P[2] + P[3] + P[4]) / 5.0 - b * ((rust[0] + rust[1] + rust[2] + rust[3] + rust[4]) / 5.0); fiets.transform = Transform3D(b, o)
		if krom > 0: fiets._w[1].rotation.z = krom * .7; fiets._w[0].rotation.z = krom * .4; fiets._w[1].scale = Vector3(1, 1.0 - krom * .35, 1); fiets._voor.basis = Basis(Vector3(0, .927, .375), krom * 1.2)
