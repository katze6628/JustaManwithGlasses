extends Node
## Mensen met een eigen leven. Acht bewoners met een huis, werk, boodschappen, een hond en een bedtijd.
## Waar iemand is, volgt alleen uit de klok: de wijk gaat door als jij er niet bent, en twee spelers zien hetzelfde.
## Alleen wie in de buurt van een speler loopt, bestaat echt als figuur. De rest is een punt op een route.
const Wereld := preload("res://scripts/nl_wereld.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const STRAAT := Vector2i(0, 0); const MIN := 120.0      # seconden per uur in de wijk
## [begin, wat, hoe lang ter plekke]. werk en winkel zijn er en terug lopen
const WIE := {
	"henk": {"huis": 0, "bord": "Henk en Riet", "slaap": [22.5, 6.7], "dag": [[7.2, "hond", 0], [10.0, "winkel", .6], [14.0, "voor", 1.4], [20.6, "hond", 0]]},
	"truus": {"huis": 1, "bord": "T. de Wit", "slaap": [21.6, 7.2], "dag": [[9.4, "winkel", .8], [12.6, "voor", .9], [15.4, "bezoek:anja", 1.3]]},
	"anja": {"huis": 3, "bord": "Anja Bakker", "slaap": [23.0, 6.8], "dag": [[7.7, "werk", 7.0], [18.4, "winkel", .5], [21.0, "voor", .3]]},
	"sanne": {"huis": 4, "bord": "Sanne", "slaap": [0.2, 7.6], "dag": [[8.3, "werk", 7.6], [19.5, "rondje", 0]]},
	"naomi": {"huis": 5, "bord": "Naomi", "slaap": [23.2, 6.4], "dag": [[6.9, "werk", 6.8], [16.4, "winkel", .4], [20.2, "bezoek:sanne", 1.6]]},
	"mei": {"huis": 6, "bord": "Mei", "slaap": [23.4, 7.3], "dag": [[8.0, "werk", 7.2], [18.9, "rondje", 0]]},
	"mehmet": {"huis": 2, "bord": "Mehmet en Fatma", "slaap": [22.6, 4.9], "dag": [[5.4, "werk", 7.4], [15.6, "winkel", .3], [18.6, "voor", .7], [21.2, "voor", .4]]},
	"daan": {"huis": 7, "bord": "Daan", "slaap": [2.2, 10.4], "dag": [[11.2, "winkel", .3], [13.2, "werk", 6.6], [22.4, "voor", .5]]}}
const SNEL := {"truus": .82, "henk": .95, "daan": 1.45}
var g; var spel; var klok := 0.0; var t := 0.0; var deuren: Array = []; var paden := {}; var borden := {}; var bel_t := 0.0; var bij := {}      # bij = wie er nu aan zijn deur staat door mijn aanbellen: naam -> tot wanneer
func start(m, s) -> void: g = m; spel = s; m.buurt.leven = self
# ------------------------------------------------------------------ plekken en routes
func _huizen() -> bool:
	## de deuren die recht op een tuinpad uitkomen, van voor naar achter in de straat
	if deuren.size(): return true
	var l: Array = g.wereld.deuren.get(STRAAT, [])
	if l.size() < 24: return false      # de straat wordt nog gebouwd
	l = l.filter(func(q): return q.recht); l.sort_custom(func(a, b): return absf(a.p.y - 24.0) < absf(b.p.y - 24.0)); deuren = l; return deuren.size() >= 8
func deur(n: String) -> Dictionary: return deuren[WIE[n].huis % deuren.size()] if deuren.size() else {"p": Vector2.ZERO, "s": Vector2.ZERO, "bel": Vector2.ZERO, "kant": 1, "recht": true, "huis": null}      # de straat staat er nog niet
static func _len(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in p.size() - 1: s += p[i].distance_to(p[i + 1])
	return s
func _naar_stoep(d: Dictionary, sz: int) -> Array:
	## van de deur naar de hoek van de straat. Als stuk route: [knooppunt, sx, sz, punten, oversteken, 0]
	var sx: int = d.kant; var kn := STRAAT + Vector2i(0, 0 if sz < 0 else -1); var h: Vector2 = g.buurt.hoekpunt(kn, sx, sz); return [kn, sx, sz, PackedVector2Array([d.p, d.s, Vector2(h.x, d.s.y), h]), false, 0.0]
func _zoek(van: Array, doel: Array) -> Array:
	## kortste weg over de stoepen. van en doel: [knooppunt, sx, sz]
	var open_ := [[0.0, van, []]]; var gezien := {}
	for i in 220:
		if open_.is_empty(): return []
		var b := 0; for q in open_.size(): if open_[q][0] < open_[b][0]: b = q
		var c: Array = open_.pop_at(b); var k := str(c[1])
		if gezien.has(k): continue
		gezien[k] = true
		if c[1] == doel: return c[2]
		for e in g.buurt._buren(c[1][0], c[1][1], c[1][2]):
			if (e[0] - STRAAT).length() > 4.0 or e[3].size() < 2 or not (e[3] as PackedVector2Array)[-1].is_finite(): continue
			open_.append([c[0] + _len(e[3]) + (14.0 if e[4] else 0.0), [e[0], e[1], e[2]], c[2] + [e]])
	return []
func _om(l: Array) -> Array:
	## dezelfde weg terug
	var u: Array = []
	for i in range(l.size() - 1, -1, -1):
		var e: Array = l[i].duplicate(); var p: PackedVector2Array = e[3].duplicate(); p.reverse(); e[3] = p; var v: Array = l[i - 1] if i > 0 else l[i]; u.append([v[0], v[1], v[2], p, e[4], 0.0])
	return u
func route(n: String, wat_: String) -> Array:
	var k := n + wat_
	if paden.has(k): return paden[k]
	var d := deur(n); var u: Array = []
	match wat_.get_slice(":", 0):
		"winkel": var a := _naar_stoep(d, -1); u = [a] + _zoek([a[0], a[1], a[2]], [Vector2i(1, 0), -1, -1]); var h: Vector2 = g.buurt.hoekpunt(Vector2i(1, 0), -1, -1); u.append([Vector2i(1, 0), -1, -1, PackedVector2Array([h, Vector2(51.7, 9.9), Vector2(36.0, 9.9), Vector2(36.0, 17.0), Vector2(33.9, 18.8)]), false, 0.0])
		"werk": var a := _naar_stoep(d, -1); u = [a] + _zoek([a[0], a[1], a[2]], [Vector2i(1, 0), 1, -1]); var h: Vector2 = g.buurt.hoekpunt(Vector2i(1, 0), 1, -1); u.append([Vector2i(1, 0), 1, -1, PackedVector2Array([h, Vector2(h.x, 17.5), Vector2(67.9, 15.0)]), false, 0.0])      # de bushalte
		"hond", "rondje":
			var a := _naar_stoep(d, -1); var heen := _zoek([a[0], a[1], a[2]], [a[0], a[1], 1]); var weg_ := _zoek([a[0], a[1], 1], [Vector2i(-1, 0) if n in ["henk", "sanne"] else Vector2i(1, 0), 1 if n in ["henk", "sanne"] else -1, 1]); u = [a] + heen + weg_; u += _om(heen + weg_); u.append([a[0], a[1], -1, _om([a])[0][3], false, 0.0])
		"bezoek":
			var e := deur(wat_.get_slice(":", 1))
			if e.kant == d.kant: u = [[STRAAT, d.kant, -1, PackedVector2Array([d.p, d.s, e.s, e.p]), false, 0.0]]
			else: u = [[STRAAT, d.kant, -1, PackedVector2Array([d.p, d.s, Vector2(d.s.x, e.s.y), e.s, e.p]), false, 0.0]]
	paden[k] = u; return u
# ------------------------------------------------------------------ waar is iedereen
func stand(n: String, uur: float, dag: int) -> Dictionary:
	## waar: thuis, loopt, weg (binnen ergens anders) of voor (bij de eigen deur). s = hoeveel meter van de route al gelopen is
	var w: Dictionary = WIE[n]; var v: float = SNEL.get(n, 1.25) * spel.herstel.traag(n)
	for i in range(w.dag.size() - 1, -1, -1):
		var q: Array = w.dag[i]; var begin: float = q[0] + (fposmod(sin(hash(n) % 97 + dag * 12.9 + i * 4.1) * 437.5, 1.0) - .5) * .34; var u := uur
		if u < 5.0 and begin > 17.0: u += 24.0      # na middernacht hoort nog bij gisteren
		var x := u - begin
		if x < 0.0: continue
		if not spel.herstel.mag(n, q[1]): break      # ligt thuis op de bank
		var id := (dag if u < 24.0 else dag - 1) * 100 + i * 4
		if q[1] == "voor":
			if x < q[2]: return {"waar": "voor", "leg": id}
			break
		var r := route(n, q[1]); var L := 0.0
		if r.is_empty(): break
		for e in r: L += _len(e[3])
		var lo := L / v / MIN * 1.12      # wat speling voor wachten bij het oversteken
		if x < lo: return {"waar": "loopt", "leg": id + 1, "r": r, "s": x * MIN * v / 1.12, "doel": q[1], "terug": false}
		if q[1] in ["hond", "rondje"]: break
		if x < lo + q[2]: return {"waar": "weg", "leg": id + 2, "doel": q[1]}
		if x < lo * 2.0 + q[2]: return {"waar": "loopt", "leg": id + 3, "r": _om(r), "s": (x - lo - q[2]) * MIN * v / 1.12, "doel": q[1], "terug": true}
		break
	return {"waar": "thuis", "leg": 0}
func nu(n: String) -> Dictionary: return stand(n, g.dag.uur, g.dag.dag)
func slaapt(n: String) -> bool: var s: Array = WIE[n].slaap; var u: float = g.dag.uur; return (u >= s[0] or u < s[1]) if s[0] > s[1] else (u >= s[0] and u < s[1])
func thuis(n: String) -> bool: return spel.schuld.leeft(n) and nu(n).waar == "thuis"
func vrij(n: String) -> bool:
	## mag er een voorbijganger met dit gezicht rondlopen? Alleen als de echte ergens anders is
	return not deuren.is_empty() and nu(n).waar == "weg" and not nu(n).doel.begins_with("bezoek")
func figuur(n: String):
	for w in g.buurt.lopers: if w.deel.get("leven") == n: return w
	return null
static func drukte(u: float) -> float:
	## hoe vol het op straat is: leeg in de nacht, spits om acht uur en half zes
	var p := [[0, .10], [4.5, .08], [6.0, .35], [7.5, 1.25], [9.0, 1.1], [10.0, 1.0], [15.5, 1.0], [16.8, 1.3], [18.2, 1.2], [19.5, .7], [21.5, .45], [23.0, .22], [24.0, .10]]
	for i in p.size() - 1: if u <= p[i + 1][0]: return lerpf(p[i][1], p[i + 1][1], (u - p[i][0]) / (p[i + 1][0] - p[i][0]))
	return .1
# ------------------------------------------------------------------ elk beeld
func na(dt: float) -> void:
	klok += dt; bel_t -= dt; t -= dt
	if t > 0.0: return
	t = .5; g.verkeer.druk = drukte(g.dag.uur); g.buurt.druk = g.verkeer.druk * (1.0 - .3 * g.dag.nat)
	if not _huizen(): return
	for n in WIE: _een(n)
	_huisjes()
func _ik_ben(p: Vector2) -> bool:
	## wie dit figuur neerzet: de dichtstbijzijnde speler. Zo komt niemand dubbel
	var mij: float = p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z))
	if not g.net.aan(): return true
	for i in g.net.spelers:
		var q = g.net.spelers[i]; if not q.klaar: continue
		var d: float = q.p.distance_to(p); if d < mij - 6.0 or absf(d - mij) <= 6.0 and i < spel.ik(): return false
	return true
func _ongezien(p: Vector2) -> bool: return p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z)) > 55.0 or not g.cam.is_position_in_frustum(Vector3(p.x, 1.0, p.y)) or g.wereld.straal(g.cam.global_position, Vector3(p.x, 1.4, p.y)) < .95
func _een(n: String) -> void:
	var w = figuur(n); var l: Array = g.buurt.lopers.filter(func(q): return q.deel.get("leven") == n)
	if l.size() > 1:      # net samen gaan spelen: allebei hadden we hem al. Die van de laagste speler blijft
		var laagst: int = l.map(func(q): return q.baas if q.baas != 0 else spel.ik()).min()
		for q in l: if q.baas == 0 and laagst != spel.ik(): g.buurt._weg(q)
		return
	if not spel.schuld.leeft(n):
		if w and w.baas == 0 and _ongezien(w.p): g.buurt._weg(w)
		return
	var s := nu(n)
	if w:
		if w.baas == 0 and w.deel.get("thuis", false):      # onderweg naar huis na een klap of schrik
			if w.deel.get("aan", false): _binnen(w)
			return
		if w.baas != 0 or w.deel.has("stuurt") or w.deel.has("gw") or w.deel.has("film") or w.deel.get("nat_t", 0.0) > klok: return      # iemand is met hem bezig
		if w.deel.has("bezoek_t"):      # staat aan de deur omdat er gebeld is
			if klok > w.deel.bezoek_t: _binnen(w)
			return
		if s.waar == "voor":
			if not w.vast: return
		elif w.vast and not w.deel.get("aan", false): _binnen(w); return      # klaar met buiten staan
		if w.deel.get("aan", false):
			if s.waar == "loopt" and w.deel.leg != s.leg: w.deel["aan"] = false; w.vast = false; _zet_route(w, s, true)
			elif w.deel.deur or _ongezien(w.p): _binnen(w)
		return
	if g.buurt.slacht.any(func(q): return q.naam == n) or s.waar in ["thuis", "weg"]: return
	var p: Vector2; var d := deur(n)
	if s.waar == "voor": p = d.p + (d.s - d.p).normalized() * .9
	else:
		var x := _op(s); p = x[1]
		if x[0] < 0: return
	var af: float = p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z)); var bij_deur: bool = false
	if not _ongezien(p):      # je kijkt ernaar: dan komt hij zijn eigen voordeur uit, en anders wacht hij tot je wegkijkt
		if s.waar == "voor" or s.s > 3.5 or p.distance_to(d.p) > 4.5: return
		p = d.p + (d.s - d.p).normalized() * .05; bij_deur = true
	if af > 105.0 or not g.wereld.vakken.has(Vector2i(roundi(p.x / 60.0), roundi(p.y / 120.0))) or not _ik_ben(p) or not bij_deur and not _ongezien(p) or af < 1.2: return
	_maak(n, s, p)
func _op(s: Dictionary) -> Array:
	## [stuk, plek, punt] waar iemand na s meter is
	var r: float = s.s
	for i in s.r.size():
		var p: PackedVector2Array = s.r[i][3]
		for j in p.size() - 1:
			var l := p[j].distance_to(p[j + 1])
			if r <= l: return [i, p[j].lerp(p[j + 1], r / maxf(l, .01)), j + 1]
			r -= l
	return [-1, Vector2.ZERO, 0]
func _maak(n: String, s: Dictionary, p: Vector2):
	var soort := ""
	if s.waar == "voor": soort = "rook" if n in ["mehmet", "daan"] else "armen"
	elif s.get("doel", "") == "hond": soort = "hond"
	elif s.get("doel", "") == "winkel" and s.get("terug", false): soort = "tas"
	elif g.dag.nat > .5: soort = "paraplu"
	var w = g.buurt._maak_loper(n, hash(n) % 9999, soort); w.p = p; w.v0 = SNEL.get(n, 1.25) * spel.herstel.traag(n); w.deel["leven"] = n; w.h = Wereld.hoogte(Vector3(p.x, 0, p.y)); var d := deur(n)
	if s.waar == "voor":
		w.vast = true; w.dir = (d.s - d.p).normalized().rotated(randf_range(-.4, .4)); w.deel["leg"] = s.leg
		if soort == "rook": g.buurt.sigaret(w)
	else:
		_zet_route(w, s, false); w.v = w.v0; w.loop = 1.0
		if s.s < 3.5: g.sfx.speel("deur", Vector3(p.x, 1.2, p.y), -7, .75)
	g.buurt.lopers.append(w); g.buurt._houding(w, .016); w.n.position = Vector3(p.x, w.h, p.y); w.n.rotation.y = atan2(-w.dir.x, -w.dir.y); return w
func _zet_route(w, s: Dictionary, vooraan: bool) -> void:
	var x := [0, w.p, 1] if vooraan else _op(s); var r: Array = s.r.duplicate(); var e: Array = r[x[0]]; w.deel["leg"] = s.leg; w.deel["route"] = r.slice(x[0] + 1); w.k = e[0]; w.sx = e[1]; w.sz = e[2]; w.punten = e[3]; w.i = x[2]; w.over = false; w.plan = {"van": [e[0], e[1], e[2]]}; w.dir = (w.punten[w.i] - w.p).normalized() if w.punten[w.i].distance_to(w.p) > .05 else w.dir
	w.deel["deur"] = s.terug or s.doel in ["winkel", "hond", "rondje"] or s.doel.begins_with("bezoek")      # komt uit bij een deur; anders de bus
func verder(w) -> bool:
	## van nl_buurt: dit stuk stoep is op. Geeft waar als hier al besloten is wat er volgt
	if not w.deel.has("route"): return false
	if w.deel.route.is_empty(): w.deel["aan"] = true; w.vast = true; w.v = 0.0; w.i = w.punten.size() - 1; return true
	var e: Array = w.deel.route.pop_front(); w.plan = {"van": [w.k, w.sx, w.sz]}; w.k = e[0]; w.sx = e[1]; w.sz = e[2]; w.punten = e[3]; w.i = 1; w.over = e[4]; w.stop_t = 0.0; return true
func bijkomen(w) -> void:
	## het gevaar is voorbij. Een buurtbewoner gaat naar huis, een voorbijganger zoekt de stoep weer op. Nooit dwars door een heg
	w.deel.erase("weg"); w.deel.erase("weg_mis"); w.deel.erase("om")
	if w.deel.has("leven") and deuren.size() and deur(w.deel.leven).p.distance_to(w.p) < 160.0: naar_huis(w)
	else: g.buurt.aan_de_loop(w)
func naar_huis(w) -> void:
	var d := deur(w.deel.leven); w.vast = false; w.deel["route"] = []; w.deel["deur"] = true; w.deel["aan"] = false; w.deel["thuis"] = true; w.punten = PackedVector2Array([w.p, d.s, d.p]); w.i = 1; w.over = false; w.plan = {"van": [STRAAT, d.kant, -1]}; w.k = STRAAT; w.sx = d.kant; w.sz = -1; g.buurt.zoek.vraag(w, d.s)
func _binnen(w) -> void:
	if w.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z)) < 40.0: g.sfx.speel("deur", Vector3(w.p.x, 1.2, w.p.y), -6, .7)
	g.buurt._weg(w)
# ------------------------------------------------------------------ licht achter de ramen, naambordjes, aanbellen
func _huisjes() -> void:
	for n in WIE:
		var d := deur(n)
		if not is_instance_valid(d.huis): deuren = []; for b in borden.values(): if is_instance_valid(b): b.queue_free()
		if deuren.is_empty(): borden = {}; return      # straat uit beeld: straks opnieuw
		var aan := 1.0 if spel.schuld.leeft(n) and not slaapt(n) and (thuis(n) or n in ["henk", "mehmet"]) else 0.0      # Riet en Fatma zijn er ook nog
		if spel.schuld.dood.has(n): aan = 0.0
		var r: Vector4 = d.huis.get_instance_shader_parameter("ruit_i"); if r.y < .5 or r.z != aan: d.huis.set_instance_shader_parameter("ruit_i", Vector4(r.x, 1.0, aan, 0))
		if not borden.has(n) or not is_instance_valid(borden[n]):
			var l := Label3D.new(); l.text = WIE[n].bord; l.font = preload("res://scripts/nl_menudelen.gd").letter(true); l.font_size = 26; l.pixel_size = .0011; l.modulate = Color(.05, .05, .05); l.outline_modulate = Color(.78, .77, .72); l.outline_size = 16; l.shaded = true; l.visibility_range_end = 9.0; l.position = Vector3(d.bel.x, 1.32, d.bel.y); l.rotation.y = -d.kant * PI / 2.0; g.add_child(l); borden[n] = l
func _bij_deur() -> String:
	if deuren.is_empty() or g.verkeer.rijdt: return ""
	var p := Vector2(g.jebbe.position.x, g.jebbe.position.z)
	for n in WIE: if deur(n).p.distance_to(p) < 1.25: return n
	return ""
func wat() -> Array:
	if bel_t > 0.0 or not g.jebbe.kan_iets(): return []
	var n := _bij_deur(); return [] if n == "" or figuur(n) != null and figuur(n).p.distance_to(deur(n).p) < 3.0 else ["lv_bel", "E   aanbellen bij %s" % WIE[n].bord]
func doe(_k: String) -> void:
	var n := _bij_deur(); if n == "": return
	bel_t = 6.0; var d := deur(n); var dp := Vector3(d.p.x, 1.2, d.p.y); g.sfx.speel("bel_deur", dp, -2); var S = spel.schuld; var naam: String = WIE[n].bord
	if S.dood.has(n):
		_straks(3.0, func(): g.rijder.zeg("Niemand doet open. Achter het glas ligt post op de mat." if absi(int(S.uur)) % 2 == 0 else "Binnen gaat een telefoon over. Niemand neemt op.", 6.0)); S.grijs = maxf(S.grijs, .6); return
	if not S.leeft(n): _straks(3.0, func(): g.rijder.zeg("Niemand thuis. De buurvrouw zegt dat %s in het ziekenhuis ligt." % n.capitalize(), 6.0)); return
	if nu(n).waar != "thuis" or figuur(n) != null: _straks(3.5, func(): g.rijder.zeg("Niemand doet open.", 4.0)); return
	if slaapt(n):
		_straks(4.0, func(): zeg(n, "nacht", d)); return
	if spel.praatjes.bang(n): _straks(3.0, func(): var o := Node3D.new(); g.add_child(o); o.position = Vector3(d.p.x, 0, d.p.y); get_tree().create_timer(8.0).timeout.connect(o.queue_free); spel.praatjes.aan_deur(n, o)); return
	_straks(randf_range(2.0, 4.5), func(): _open(n))
func _open(n: String) -> void:
	if nu(n).waar != "thuis" or figuur(n) != null or not spel.schuld.leeft(n): return
	var d := deur(n); var w = _maak(n, {"waar": "voor", "leg": -1}, d.p + (d.s - d.p).normalized() * .05); w.deel["bezoek_t"] = klok + 14.0; w.dir = (Vector2(g.jebbe.position.x, g.jebbe.position.z) - w.p).normalized(); g.sfx.speel("deur", Vector3(d.p.x, 1.2, d.p.y), -5, .8); g.buurt.praat_t = 12.0
	if not spel.praatjes.zegt(n, w.n) and not spel.herstel.zegt(n, w.n): zeg(n, "deur", d, w.n)
func zeg(n: String, k: String, d: Dictionary, bij_ = null) -> void:
	var s := "lv_%s_%s" % [n, k]; var l: float = 3.0; var st = Stem.st(s)
	if st:
		if bij_ == null: var o := Node3D.new(); g.add_child(o); o.position = Vector3(d.p.x, 0, d.p.y); get_tree().create_timer(st.get_length() + 1.0).timeout.connect(o.queue_free); bij_ = o
		var q_ = Stem.speel(s, bij_, 1.5, 1.0 if k != "nacht" else 2.0); if k == "nacht" and q_: q_.set_meta("binnen", true); q_.bus = "Stemmen dof"
		l = st.get_length()
	g.rijder.zeg("%s: \"%s\"" % [n.capitalize(), Stem.LEVEN.get("%s_%s" % [n, k], "")], l + 2.0)
var gegroet := {}      # naam -> dag
func groet(n: String, bij_) -> bool:
	## een keer per dag, als je iemand tegenkomt die je niets hebt gedaan
	if gegroet.get(n, -1) == g.dag.dag or n in spel.schuld.gewond or spel.geweld.mes_uit: return false
	gegroet[n] = g.dag.dag
	if spel.herstel.zegt(n, bij_): return true
	var fw = figuur(n); if fw and not fw.deel.has("stuurt") and fw.deel.get("geb", "") == "": spel.straat.Geb.zet(fw, "zwaai"); _straks(1.7, func(): if is_instance_valid(fw.n) and fw.deel.get("geb", "") == "zwaai": spel.straat.Geb.weg(fw))
	zeg(n, "hoi", deur(n), bij_); return true
func _straks(s: float, f: Callable) -> void: get_tree().create_timer(s, false).timeout.connect(f)
