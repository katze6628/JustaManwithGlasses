extends Control
## Ruzie om de laatste vrije parkeerplek bij de supermarkt. Cor (74) staat daar al sinds 1987.
## Uitpraten kan altijd. Wie dat niet doet, krijgt tuinkabouters en kliko's naar zijn hoofd, en kan ze teruggooien.
const Stem := preload("res://scripts/nl_stem.gd"); const Vies := preload("res://scripts/nl_vies.gd"); const Ding := preload("res://scripts/nl_ding.gd"); const Wereld := preload("res://scripts/nl_wereld.gd"); const Fighter := preload("res://scripts/fighter.gd"); const Slacht := preload("res://scripts/nl_slachtoffer.gd"); const O_ := preload("res://scripts/nl_menudelen.gd")
const PLEK := Vector3(39.4, 0, 6.6); const BEGIN := Vector2(47.5, 14.0); const SCHADE := {"kabouter": 21.0, "kliko": 40.0}
enum F { NIKS, KOMT, PRAAT, VECHT, OPGEVEN, VREDE, NEER, GEWONNEN }
var g; var spel; var dingen: Array = []; var fase := F.NIKS; var baas := 0; var cor = null; var hp := 100.0; var ik_hp := 100.0; var klok := 0.0; var ft := 0.0; var doen := "" ; var pak_t := 0.0; var pak = null; var pauze := 0.0; var naar := Vector2.ZERO; var net_t := 0.0; var gaf_op := false; var wrok := 0.0; var hand = null; var gooi_t := -1.0; var slag_t := -1.0; var los_t := 0.0; var auto = null; var stoel: Node3D; var hef := 0.0; var klaar_t := 0.0; var tel := 0
func start(m, s) -> void:
	g = m; spel = s; mouse_filter = MOUSE_FILTER_IGNORE; var i := 0
	for k in 10: var d := Ding.new(); g.add_child(d); d.maak(g, "kabouter", Vector3(34.55 + (k / 5) * .42, .42 if k < 5 else .20, 12.4 + (k % 5) * .52), PI / 2 * -1.0 + .15 * sin(k * 2.0), i); i += 1; dingen.append(d)
	for k in 4: var d := Ding.new(); g.add_child(d); d.maak(g, "kliko", Vector3(34.7, 0, 2.0 + k * .8), -PI / 2 + PI, i); i += 1; dingen.append(d)
	stoel = Node3D.new(); g.add_child(stoel); stoel.position = PLEK + Vector3(0, 0, 0); var w := Vies.stof(Color(.80, .80, .78), .5)
	for q in [[Vector3(.46, .04, .44), Vector3(0, .42, 0), Vector3.ZERO], [Vector3(.46, .46, .04), Vector3(0, .68, .22), Vector3(.2, 0, 0)]]: Vies.ding(stoel, Vies.blok(q[0]), q[1], w, q[2])
	for x in [-1, 1]: for z in [-1, 1]: Vies.ding(stoel, Vies.blok(Vector3(.035, .42, .035)), Vector3(x * .20, .21, z * .19), w)
	stoel.rotation.y = 1.2
func ik() -> int: return spel.ik()
func jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func _bij(p: Vector2, d: float) -> bool: return jp().distance_to(p) < d
func cp() -> Vector2: return cor.p if cor else Vector2.INF
func bezig() -> bool: return fase in [F.VECHT, F.OPGEVEN]
# ------------------------------------------------------------------ wat kan hier
func _pakbaar():
	var b = null; var d := 1.45
	for q in dingen + spel.kar.pins:
		if q.visible and q.st == Ding.S.STAAT and Vector2(q.position.x, q.position.z).distance_to(jp()) < d: d = Vector2(q.position.x, q.position.z).distance_to(jp()); b = q
	return b
func wat() -> Array:
	if g.verkeer.rijdt or spel.film.bezig or spel.kar.mijn() or spel.kar.rit(): return []
	if hand: return ["rz_neer", "linkermuis   gooien        E   neerzetten%s" % ("        rechtermuis   opzij duiken" if bezig() else "")]
	if fase == F.VREDE and cor and _bij(cp(), 2.0): return ["rz_koffie", "E   koffie drinken met Cor"]
	if spel.praatjes.cor_weg() and _bij(Vector2(PLEK.x, PLEK.z), 1.9) and cor == null: return ["", "De plek van Cor. Hij is er niet. Jij weet waarom."]
	if fase in [F.NIKS, F.VREDE, F.GEWONNEN] and _bij(Vector2(PLEK.x, PLEK.z), 1.9) and cor == null: return ["rz_bezet", "E   de laatste vrije parkeerplek bezet houden"]
	var d = _pakbaar()
	if d and not d in spel.kar.pins: return ["rz_pak", "E   tuinkabouter oppakken"] if d.soort == "kabouter" else ["rz_pak", "E   kliko optillen"]
	return []
func doe(a: String) -> void:
	match a:
		"rz_bezet": spel.meld("ruzie", {"a": "begin"})
		"rz_pak":
			var d = _pakbaar()
			if d and not d in spel.kar.pins: spel.meld("ruzie", {"a": "pak", "i": d.id}); if d.soort == "kabouter": g.jebbe._start("oprapen")
		"rz_neer": _neer()
		"rz_koffie": g.rijder.zeg("Je drinkt koffie uit een thermosfles. Cor vertelt over 1987.\nHet duurt twee uur. Je parkeert daarna gewoon ergens anders.", 7.0); Stem.speel("film_cor_koffie", cor.n, 1.5, 2.0); spel.meld("ruzie", {"a": "weg"})
func _neer() -> void:
	if hand == null: return
	var p: Vector3 = g.wereld.duw_stil(g.jebbe.position - g.jebbe.global_basis.z * .75, .3); spel.meld("ruzie", {"a": "neer", "i": hand.id, "p": Vector3(p.x, Wereld.hoogte(p), p.z)})
func klik(knop: int) -> bool:
	var j = g.jebbe
	if knop == MOUSE_BUTTON_RIGHT and bezig() and _bij(cp(), 25.0):
		if j.kan_iets(): j._ontwijk()
		return true
	if knop != MOUSE_BUTTON_LEFT: return false
	if hand:
		if gooi_t < 0.0 and j.state in [Fighter.S.VRIJ, Fighter.S.ONTWIJK]: gooi_t = 0.0; j.yaw = lerp_angle(j.yaw, g.cy, 1.0); j.rotation.y = j.yaw; if hand.soort == "kabouter": j._start("werp")
		return true
	if cor and fase in [F.PRAAT, F.VECHT, F.OPGEVEN] and _bij(cp(), 1.9) and j.kan_iets():
		var d: Vector2 = cp() - jp(); j.draai(Vector3(d.x, 0, d.y).normalized(), 1.0); j._start("cross" if tel % 2 else "jab"); tel += 1; slag_t = .20; return true
	return false
func geworpen() -> void: if hand and hand.soort == "kabouter": _werp()      # de hand is op zijn verst
func _werp() -> void:
	if hand == null: return
	var ri: Vector3 = -g.cam.global_basis.z; var zwaar: bool = hand.soort == "kliko"; var p: Vector3 = hand.global_position; var doel: Vector3 = g.cam.global_position + ri * 9.0
	if cor and fase in [F.VECHT, F.OPGEVEN, F.PRAAT]:      # een beetje hulp bij het mikken
		var c := cor.n.position as Vector3 + Vector3(0, 1.25, 0); var a: float = ri.angle_to((c - g.cam.global_position).normalized()); if a < .20: doel = c
	var af := Vector2(doel.x - p.x, doel.z - p.z).length(); var sn := 8.0 if zwaar else 15.0; var tt := maxf(.12, af / sn); var v := Vector3((doel.x - p.x) / tt, (doel.y - p.y) / tt + 4.905 * tt, (doel.z - p.z) / tt); gooi_t = -1.0; spel.meld("ruzie", {"a": "gooi", "i": hand.id, "p": p, "v": v})
# ------------------------------------------------------------------ gebeurtenissen, bij iedereen
func _ding(i: int): return dingen[i] if i >= 0 and i < dingen.size() else null
func gebeurt(d: Dictionary, wie: int) -> void:
	var a := str(d.get("a", "")); var q = _ding(int(d.get("i", -1))); var mij: bool = wie == ik()
	match a:
		"begin":
			if cor or fase in [F.KOMT, F.PRAAT, F.VECHT, F.OPGEVEN]: return
			baas = wie; _maak_cor(); fase = F.KOMT; ft = 0.0; hp = 100.0; ik_hp = 100.0; gaf_op = false; klaar_t = 0.0; spel.geluid_op("toeter", Vector3(BEGIN.x, 1, BEGIN.y), 2.0)
		"fase":
			if wie != baas: return
			var f := clampi(int(d.get("f", 0)), 0, 7); fase = f as F; ft = 0.0
			if d.has("hp"): hp = clampf(float(d.hp), 0, 100)
			var z := str(d.get("z", "")); if z != "" and Stem.FILM.cor.has(z): _cor_zegt(z)
			if fase == F.NEER: _neergaan(d.get("v"))
			if fase == F.GEWONNEN: _zeg_bij("Cor heeft gewonnen. De plek is van hem. Weer.", 5.0)
		"pak":
			if q and q.st == Ding.S.STAAT:
				q.st = Ding.S.HAND; q.wie = wie; q.m.position.y = -q.half(); q.visible = true
				if mij and str(d.get("c", "")) == "": hand = q; gooi_t = -1.0
				elif str(d.get("c", "")) == "cor": pak = q
		"neer":
			if q and q.st == Ding.S.HAND: q.st = Ding.S.STAAT; q.m.position.y = 0.0; q.position = d.p if d.get("p") is Vector3 and (d.p as Vector3).is_finite() else q.position; q.rotation = Vector3(0, q.rotation.y, 0); g.sfx.speel("blok", q.position, -8)
			if hand == q: _hand_los()
		"gooi":
			if q == null or not d.get("p") is Vector3 or not d.get("v") is Vector3 or not (d.v as Vector3).is_finite(): return
			q.gooi(d.p, (d.v as Vector3).limit_length(22.0), 0 if bool(d.get("cor", false)) else wie); g.sfx.speel("zwiep%d" % (randi() % 3), q.position, 0, .8)
			if hand == q: _hand_los()
			if pak == q: pak = null
		"cor_raak": if baas == ik(): _cor_geraakt(clampf(float(d.get("k", 10)), 0, 80), d.v if d.get("v") is Vector3 else Vector3.ZERO)
		"stuk": if q: q.breek()
		"weg": _ruim()
		"terug": for x in dingen: if x.st != Ding.S.HAND: x.terug()
func _hand_los() -> void: hand = null; gooi_t = -1.0; hef = 0.0; g.jebbe.hand_w = 0.0; g.jebbe.hand_doel[0] = Vector3.ZERO; g.jebbe.hand_doel[1] = Vector3.ZERO
func _zeg_bij(t: String, d: float) -> void: if _bij(Vector2(PLEK.x, PLEK.z), 40.0): g.rijder.zeg(t, d)
func _cor_zegt(z: String) -> void: if cor: Stem.speel("film_cor_" + z, cor.n, 1.6, 4.0); spel.scheet._tekst(cor.n, "film_cor_" + z)
func _maak_cor() -> void:
	cor = g.buurt._maak_loper("henk", 21, ""); cor.vast = true; cor.p = BEGIN; cor.dir = Vector2(-1, 0); cor.gang = "loop"; cor.n.position = Vector3(cor.p.x, 0, cor.p.y); var at := BoneAttachment3D.new(); at.bone_name = "head"; cor.mens.skel.add_child(at); Vies.ding(at, Vies.bol(.105), Vector3(0, .205, .012), Vies.stof(Color(.10, .085, .06), .9), Vector3(-.08, 0, 0), Vector3(1.02, .42, 1.12)); Vies.ding(at, Vies.bol(.06), Vector3(0, .185, -.115), Vies.stof(Color(.10, .085, .06), .9), Vector3.ZERO, Vector3(1.2, .16, .9))      # pet
func _ruim() -> void:
	if cor: cor.n.queue_free(); cor = null
	fase = F.NIKS; pak = null
func _neergaan(v) -> void:
	if cor == null: return
	var v3: Vector3 = v if v is Vector3 and (v as Vector3).is_finite() else Vector3(0, 1, 0); var s := Slacht.new(); g.buurt.add_child(s); s.nr = 7500; s.maak(cor.mens, cor.n.transform, func(_p): return v3.limit_length(8.0), g.verkeer, g.sfx); s.broos = 1.15; cor.n.queue_free(); cor = null; g.buurt.slacht.append(s); Stem.speel("film_cor_au", s, .6, 3.0); s.plas_doel = .10; pak = null
	_zeg_bij("Cor ligt. De parkeerplek is van jou.\nE bij Cor belt 112. Dat zou netjes zijn.", 7.0)
# ------------------------------------------------------------------ Cor denkt (bij wie het begon)
func _fase(f: F, z := "", v := Vector3.ZERO) -> void: spel.meld("ruzie", {"a": "fase", "f": int(f), "z": z, "hp": hp, "v": v})
func _cor_geraakt(k: float, v: Vector3) -> void:
	if cor == null or fase in [F.VREDE, F.NEER, F.GEWONNEN]: return
	hp -= k; wrok = .55; cor.deel["schrik"] = 1.0; naar = Vector2(v.x, v.z).limit_length(5.0); g.sfx.speel("dreun%d" % (randi() % 3), cor.n.position + Vector3(0, 1.2, 0), 2); spel.geluid_stem("pers%d" % (randi() % 3), cor.n)
	if pak: spel.meld("ruzie", {"a": "neer", "i": pak.id, "p": Vector3(pak.position.x, 0, pak.position.z)}); pak = null; doen = ""
	if hp <= 0.0: _fase(F.NEER, "", Vector3(v.x * .35, 1.2, v.z * .35))
	elif hp <= 34.0 and not gaf_op: gaf_op = true; _fase(F.OPGEVEN, "op"); _opgeven_menu()
	elif fase in [F.KOMT, F.PRAAT, F.OPGEVEN]: _fase(F.VECHT, "stoel" if fase != F.OPGEVEN else ""); spel._kies([])
func _opgeven_menu() -> void: spel._kies([["Laat maar, Cor. Hou je plek.", _vrede], ["Doorgaan", func(): spel.meld("ruzie", {"a": "fase", "f": int(F.VECHT), "hp": hp, "z": "kaart"})]], "Cor steekt zijn handen op.", 14.0, _vrede)
func _vrede() -> void: _fase(F.VREDE, "koffie")
func _praat() -> void:
	_fase(F.PRAAT, "hee"); spel._kies([["\"Sorry meneer. Ik sta al weg.\"", func(): Stem.speel("film_%s_weg" % g.karakter, g.jebbe, 1.6, 1.0); _vrede()], ["\"Er staat geen naam op.\"", func(): Stem.speel("film_%s_plek" % g.karakter, g.jebbe, 1.6, 1.0); spel.scheet.straks.append([2.6, func(): if fase == F.PRAAT: _fase(F.VECHT, "stoel")])], ["Niets zeggen en een kabouter zoeken", func(): _fase(F.VECHT, "kaart")]], "Een oudere man met een pet loopt rood aan.", 16.0, func(): if fase == F.PRAAT: _fase(F.VECHT, "stoel"))
func _doelwit() -> Array:
	## de dichtstbijzijnde speler: [plek, snelheid]
	var b := [jp(), Vector2(g.jebbe.last_v.x, g.jebbe.last_v.z)]; var d := cp().distance_to(b[0])
	for i in g.net.spelers: var s = g.net.spelers[i]; if s.klaar and cp().distance_to(s.p) < d and s.p.distance_to(Vector2(PLEK.x, PLEK.z)) < 30.0: d = cp().distance_to(s.p); b = [s.p, Vector2.ZERO]
	return b
func _denk(dt: float) -> void:
	ft += dt; wrok = maxf(0.0, wrok - dt); pauze -= dt; var w := _doelwit(); var d: Vector2 = w[0] - cp(); var af := d.length(); var loop := Vector2.ZERO; var sn := 0.0
	if wrok > 0.0: loop = naar * wrok; sn = -1.0; cor.p = _schuif(cor.p, loop * dt); naar = naar * exp(-dt * 4.0); cor.v = 0.0; return
	match fase:
		F.KOMT:
			if af > 2.3: loop = d.normalized(); sn = 1.9
			if af <= 2.4: _praat()
			if not _bij(cp(), 45.0) or ft > 40.0: spel.meld("ruzie", {"a": "weg"}); return
		F.PRAAT, F.OPGEVEN, F.VREDE: cor.dir = cor.dir.lerp(d.normalized(), 1 - exp(-dt * 6)).normalized()
		F.GEWONNEN:
			var t := Vector2(PLEK.x + .2, PLEK.z + .7) - cp(); if t.length() > .3: loop = t.normalized(); sn = 1.2
		F.VECHT:
			if af > 38.0: _fase(F.GEWONNEN, "win"); return      # weglopen mag gewoon
			if pak: 
				cor.dir = cor.dir.lerp(d.normalized(), 1 - exp(-dt * 9)).normalized(); pak_t += dt; var tr := .95 if pak.soort == "kabouter" else 1.35
				if af > 9.0 and pak_t < 3.0: loop = d.normalized(); sn = 1.6 if pak.soort == "kabouter" else 1.0; pak_t = minf(pak_t, tr - .45)
				if pak_t > tr: _cor_gooit(w, af)
			elif pauze <= 0.0:
				var b = null; var bd := 1e9
				for q in dingen: if q.st == Ding.S.STAAT and q.visible: var qd: float = Vector2(q.position.x, q.position.z).distance_to(cp()) + (3.5 if q.soort == "kliko" and randf() < .9 else 0.0) + clampf(3.0 - Vector2(q.position.x, q.position.z).distance_to(w[0]), 0, 3); if qd < bd: bd = qd; b = q
				if b and bd < 26.0:
					var t: Vector2 = Vector2(b.position.x, b.position.z) - cp()
					if t.length() < .95:
						spel.meld("ruzie", {"a": "pak", "i": b.id, "c": "cor"}); pak_t = 0.0
						if b.soort == "kliko" or randf() < .55: _cor_roept("kliko" if b.soort == "kliko" else ("gooi" if randf() < .5 else "gooi2"))
					else: loop = t.normalized(); sn = 2.9
				elif af > 1.4: loop = d.normalized(); sn = 2.4
			if af < 1.15 and pak == null and pauze < .6: pauze = 1.5; g.sfx.speel("klap%d" % (randi() % 3), cor.n.position + Vector3(0, 1.3, 0), 0); if w[0] == jp(): _raak_mij(9.0, Vector3(d.x, 0, d.y).normalized() * 2.0, "Een pets met de vlakke hand. Van 1987 kracht.")
	if sn > 0.0: cor.dir = cor.dir.lerp(loop, 1 - exp(-dt * 7)).normalized(); cor.p = _schuif(cor.p, cor.dir * sn * dt)
	cor.v = lerpf(cor.v, maxf(sn, 0.0), 1 - exp(-dt * 8))
func _cor_roept(z: String) -> void: spel.meld("ruzie", {"a": "fase", "f": int(fase), "z": z, "hp": hp})
func _schuif(p: Vector2, d: Vector2) -> Vector2: var q: Vector3 = g.wereld.duw_uit(Vector3(p.x + d.x, 0, p.y + d.y), .3); return Vector2(q.x, q.z)
func _cor_gooit(w: Array, af: float) -> void:
	var p: Vector3 = pak.global_position; var zwaar: bool = pak.soort == "kliko"; var sn := 7.5 if zwaar else 11.5; var tt := maxf(.15, af / sn); var doel: Vector2 = w[0] + (w[1] as Vector2) * tt * .75 + Vector2(randf_range(-.55, .55), randf_range(-.55, .55)); var h := 1.05 if zwaar else 1.3
	spel.meld("ruzie", {"a": "gooi", "i": pak.id, "p": p, "v": Vector3((doel.x - p.x) / tt, (h - p.y) / tt + 4.905 * tt, (doel.y - p.z) / tt), "cor": true}); pak = null; pauze = randf_range(.9, 1.8)
# ------------------------------------------------------------------ geraakt worden
func _raak_mij(k: float, v: Vector3, t := "") -> void:
	var j = g.jebbe
	if j.ligt() or j.state == Fighter.S.ONTWIJK or g.verkeer.rijdt or spel.film.bezig: return
	ik_hp -= k; g.rijder.schud = maxf(g.rijder.schud, k * .016); g.sfx.speel("dreun%d" % (randi() % 3), j.position + Vector3(0, 1.3, 0), 3); g.sfx.speel("pers%d" % (randi() % 3), j.position + Vector3(0, 1.5, 0), -4); if t != "": g.rijder.zeg(t, 2.5)
	if k > 30.0 or ik_hp <= 0.0:
		if hand: _neer()
		j.stijf_kans = 0.0; j.val(Vector3(v.x, .6, v.z).limit_length(5.0) * .8, v.normalized() * 1.4); g.lig_t = 2.2 if ik_hp > 0 else 4.0
		if ik_hp <= 0.0 and fase == F.VECHT and cor:
			ik_hp = 40.0
			if baas == ik(): _fase(F.GEWONNEN, "win")
			else: spel.meld("ruzie", {"a": "cor_raak", "k": 0.0})
	else: j.vel += Vector3(v.x, 0, v.z).limit_length(3.0)
# ------------------------------------------------------------------ elk beeld
@rpc("any_peer", "call_remote", "unreliable_ordered") func stand(p: Vector2, d: Vector2, v: float, h: float) -> void:
	if cor == null or baas != multiplayer.get_remote_sender_id() or not p.is_finite() or not d.is_finite() or d.length() < .1: return
	naar = p; cor.dir = d.normalized(); cor.v = clampf(v, 0, 5); hp = clampf(h, 0, 100)
func na(dt: float) -> void:
	klok += dt; position = Vector2.ZERO; size = get_viewport_rect().size; var hier := _bij(Vector2(PLEK.x, PLEK.z), 110.0); stoel.visible = hier and fase in [F.NIKS, F.KOMT, F.PRAAT, F.VREDE]
	ik_hp = minf(100.0, ik_hp + dt * (2.0 if bezig() or spel.geweld and spel.geweld.strijd > 0.0 else 12.0)); if gooi_t >= 0.0: gooi_t += dt
	if slag_t > 0.0:
		slag_t -= dt
		if slag_t <= 0.0 and cor and _bij(cp(), 1.55): var d: Vector2 = (cp() - jp()).normalized(); spel.meld("ruzie", {"a": "cor_raak", "k": 11.0, "v": Vector3(d.x, 0, d.y) * 3.0})
	for q in dingen: q.visible = (hier or q == hand) and q.st != Ding.S.STUK; if hier or q == hand: _ding_tik(q, dt)
	if hand: _draag(dt)
	if cor: _cor_tik(dt)
	elif fase in [F.NEER]: klaar_t += dt; if klaar_t > 45.0 and spel.slager.baas(): klaar_t = 0.0; spel.meld("ruzie", {"a": "weg"})
	# opruimen als iedereen weg is
	if spel.slager.baas() and not bezig() and hand == null and dingen.any(func(q): return q.st == Ding.S.STUK or q.st == Ding.S.STAAT and q.position.distance_to(q.thuis) > .5):
		los_t += dt
		if los_t > 40.0 and not _bij(Vector2(PLEK.x, PLEK.z), 30.0): los_t = 0.0; spel.meld("ruzie", {"a": "terug"})
	queue_redraw()
func _cor_tik(dt: float) -> void:
	if baas == ik():
		_denk(dt)
		if cor == null: return
		if fase in [F.VREDE, F.GEWONNEN] and not _bij(cp(), 40.0): spel.meld("ruzie", {"a": "weg"}); return
		if spel.samen(): net_t -= dt; if net_t <= 0.0: net_t = .066; stand.rpc(cor.p, cor.dir, cor.v, hp)
	else:
		if not g.net.spelers.has(baas): _ruim(); return
		cor.p += cor.dir * cor.v * dt; if naar != Vector2.ZERO: naar += cor.dir * cor.v * dt; cor.p = cor.p.lerp(naar, 1 - exp(-dt * 9.0))
	var k := 0.0
	if pak: k = 1.0
	cor.deel["hef"] = move_toward(cor.deel.get("hef", 0.0), k, dt * 3.2); cor.deel["hef2"] = pak != null and pak.soort == "kliko"
	cor.klok += dt; cor.af = cp().distance_to(jp()); cor.deel["let_op"] = g.jebbe.position + Vector3(0, 1.6, 0); g.buurt._houding(cor, dt); cor.n.position = Vector3(cor.p.x, Wereld.hoogte(Vector3(cor.p.x, 0, cor.p.y)), cor.p.y); cor.n.rotation.y = atan2(-cor.dir.x, -cor.dir.y)
	if fase == F.OPGEVEN: cor.deel["schrik"] = 1.0
	if pak:
		var m = cor.mens; var a: Vector3 = cor.n.transform * (m.loc[10] * m.maat); var b: Vector3 = cor.n.transform * (m.loc[7] * m.maat); pak.position = a + Vector3(0, .06, 0) if pak.soort == "kabouter" else (a + b) * .5 + Vector3(0, .30, 0); pak.rotation = Vector3(0, cor.n.rotation.y + PI, 0) if pak.soort == "kabouter" else Vector3(PI / 2, cor.n.rotation.y, 0)
func _ding_tik(q, dt: float) -> void:
	if q.st == Ding.S.HAND:
		if q != hand and q != pak and g.net.spelers.has(q.wie): var s = g.net.spelers[q.wie]; var m = s.lijf.mens; q.position = s.lijf.n.transform * (m.loc[10] * m.maat) + Vector3(0, .1, 0)
		elif q != hand and q != pak: q.terug()
		return
	q.tik(dt)
	if q.st != Ding.S.VRIJ or not q.gegooid or q.v.length() < 3.0: return
	var p2 := Vector2(q.position.x, q.position.z); var kr: float = SCHADE[q.soort] * clampf(q.v.length() / 11.0, .4, 1.35)
	if cor and q.wie == ik() and not q.geraakt.has("cor") and cp().distance_to(p2) < .36 + q.breed() and q.position.y < 1.95: q.geraakt["cor"] = 1; spel.meld("ruzie", {"a": "cor_raak", "k": kr * (1.4 if q.soort == "kabouter" and q.position.y > 1.42 else 1.0), "v": q.v}); _afketsen(q)
	elif q.wie != ik() and not q.geraakt.has("ik") and jp().distance_to(p2) < .32 + q.breed() and q.position.y < 1.9 and not g.verkeer.rijdt:
		q.geraakt["ik"] = 1
		if g.jebbe.state != Fighter.S.ONTWIJK: _raak_mij(kr, q.v, "Een tuinkabouter, vol op je voorhoofd." if q.soort == "kabouter" and q.position.y > 1.4 else ("Je ligt onder een kliko." if q.soort == "kliko" else "")); _afketsen(q)
	elif q.wie == ik():
		for w in g.buurt.lopers: if w.p.distance_to(p2) < .32 + q.breed() and w.n.visible and not w in g.net.spelers.values().map(func(x): return x.lijf) and q.position.y < 1.9: spel.kar.omver(w, Vector3(q.v.x, 0, q.v.z).limit_length(6.0) * (.7 if q.soort == "kliko" else .45) + Vector3(0, .8, 0)); _afketsen(q); return
func _afketsen(q) -> void:
	if q.soort == "kabouter":
		if q.id == 3 and cor: _cor_zegt("stuk")      # Willem
		q.breek()
	else: q.v = Vector3(q.v.x * -.12, 1.0, q.v.z * -.12); q.gegooid = false; spel.geluid_op("klikoval", q.position, 4.0)
func _draag(dt: float) -> void:
	var j = g.jebbe; var zwaar: bool = hand.soort == "kliko"
	if j.ligt() or g.verkeer.rijdt or spel.film.bezig: _neer(); return
	var b := Basis(Vector3.UP, j.yaw); var o := Vector3(j.position.x, g.houder.position.y, j.position.z)
	if zwaar:
		hef = move_toward(hef, 1.0, dt * 1.7); j.snelheid = minf(j.snelheid, 1.5); var c := o + b * Vector3(0, lerpf(.95, 1.95, hef), -.42 + .30 * hef); var hl := Vector3(0, g.houder.position.y, 0); j.hand_doel[0] = c - hl + b * Vector3(-.30, -.12, 0); j.hand_doel[1] = c - hl + b * Vector3(.30, -.12, 0); j.hand_w = move_toward(j.hand_w, 1.0, dt * 4.0); hand.position = c + b * Vector3(0, .22, 0) + (b * Vector3(0, .15, -.35) * smoothstep(0, .28, gooi_t) if gooi_t >= 0 else Vector3.ZERO); hand.rotation = Vector3(PI / 2, j.yaw, 0)
		if gooi_t > .28: _werp()
	else:
		hand.position = g.houder.global_position + j.jp[10] + j.global_basis * Vector3(.02, .02, -.05); hand.rotation = Vector3(0, j.yaw + PI, 0)
		if gooi_t > .75: _werp()      # vangnet, normaal gooit de beweging zelf
func _draw() -> void:
	if not bezig() or not _bij(Vector2(PLEK.x, PLEK.z), 50.0) or spel.film.bezig or g.menu.open_: return
	for q in [["Cor (74)", hp, Color(.72, .10, .08), Vector2(size.x * .5 - 190, 26), 380.0], [spel.Kar.L[g.karakter].naam, ik_hp, Color(.55, .70, .25), Vector2(size.x * .5 - 100, size.y - 150), 200.0]]:
		draw_style_box(O_.vlak(Color(0, 0, 0, .6), 7), Rect2(q[3] - Vector2(5, 5), Vector2(q[4] + 10, 22))); draw_rect(Rect2(q[3], Vector2(q[4] * clampf(q[1] / 100.0, 0, 1), 12)), q[2]); draw_string(O_.letter(true), q[3] + Vector2(0, 38), q[0], HORIZONTAL_ALIGNMENT_CENTER, q[4], 17, O_.WIT)
