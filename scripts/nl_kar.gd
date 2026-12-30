extends Node
## Winkelwagens: duwen, iemand erin zetten, zelf erin gaan zitten, en van de dijk af. Plus de tien kliko's die onderaan als kegels staan.
const Bw := preload("res://scripts/nl_bouw.gd"); const Wereld := preload("res://scripts/nl_wereld.gd"); const Vies := preload("res://scripts/nl_vies.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const Dijk := preload("res://scripts/nl_dijk.gd"); const Ding := preload("res://scripts/nl_ding.gd"); const Slacht := preload("res://scripts/nl_slachtoffer.gd"); const Pl := preload("res://scripts/nl_plekken.gd"); const Kar := preload("res://scripts/karakters.gd")
const PLEK := [Vector3(35.4, 0, 17.6), Vector3(35.4, 0, 18.5), Vector3(35.4, 0, 19.4), Vector3(299.1, 0, -23), Vector3(300.9, 0, -23)]
const ZIT := .20      # hoeveel hoger dan een stoel je in de bak zit
class Wagen:
	var id := 0; var n: Node3D; var p := Vector2.ZERO; var v := Vector2.ZERO; var yaw := 0.0; var gier := 0.0; var st := "stil"; var van := 0; var wie = null; var fig = null; var h := 0.0; var hv := 0.0; var kantel := 0.0; var gerold := 0.0; var top := 0.0; var klank: AudioStreamPlayer3D; var thuis_t := 0.0; var geraakt := {}; var net_t := 0.0; var naar := Vector2.INF; var pins := 0; var whee := false
var g; var spel; var karren: Array = []; var pins: Array = []; var klok := 0.0; var pin_t := 0.0; var strikes := 0; var stuur := Callable(); static var _mesh: ArrayMesh
func start(m, s) -> void:
	g = m; spel = s; name = "kar"
	for i in PLEK.size(): var w := Wagen.new(); w.id = i; w.n = Node3D.new(); g.add_child(w.n); var q := MeshInstance3D.new(); q.mesh = bouw(); w.n.add_child(q); w.klank = AudioStreamPlayer3D.new(); w.klank.stream = Stem.st("karlus"); w.klank.bus = "Voertuigen"; w.klank.unit_size = 4.0; w.klank.max_distance = 50.0; w.n.add_child(w.klank); karren.append(w); _thuis(w)
	var i := 0
	for r in 4: for k in r + 1: var d := Ding.new(); g.add_child(d); d.maak(g, "kliko", Vector3(300 + (k - r * .5) * .92, 0, 34.6 + r * .92), PI, i); i += 1; pins.append(d)
func _thuis(w) -> void:
	if w.fig: w.fig.queue_free(); w.fig = null
	w.p = Vector2(PLEK[w.id].x, PLEK[w.id].z); w.v = Vector2.ZERO; w.st = "stil"; w.wie = null; w.yaw = PI / 2 if w.id < 3 else PI; w.kantel = 0.0; w.van = 0; w.h = Wereld.hoogte(PLEK[w.id]); w.thuis_t = 0.0; w.pins = 0; w.top = 0.0; w.naar = Vector2.INF
static func bouw() -> ArrayMesh:
	if _mesh: return _mesh
	Pl._stof(); var b := Bw.Bouw.new(); var s := .27; var a := [Vector3(-s, .98, .42), Vector3(s, .98, .42), Vector3(s * .82, .90, -.46), Vector3(-s * .82, .90, -.46)]; var o := [Vector3(-s * .86, .56, .30), Vector3(s * .86, .56, .30), Vector3(s * .66, .50, -.40), Vector3(-s * .66, .50, -.40)]
	for i in 4:
		var j := (i + 1) % 4; b.rond("staal", a[i], a[j], .009, .009, 7); b.rond("staal", o[i], o[j], .008, .008, 7); b.rond("staal", a[i], o[i], .008, .008, 7)
		for k in range(1, 9): var f := k / 9.0; b.rond("staal", (a[i] as Vector3).lerp(a[j], f), (o[i] as Vector3).lerp(o[j], f), .0032, .0032, 5, false)
		for k in range(1, 4): var f := k / 4.0; b.rond("staal", (a[i] as Vector3).lerp(o[i], f), (a[j] as Vector3).lerp(o[j], f), .0036, .0036, 5, false)
	for k in range(1, 8): var f := k / 8.0; b.rond("staal", (o[0] as Vector3).lerp(o[1], f), (o[3] as Vector3).lerp(o[2], f), .0034, .0034, 5, false); b.rond("staal", (o[0] as Vector3).lerp(o[3], f), (o[1] as Vector3).lerp(o[2], f), .0034, .0034, 5, false)
	b.rond("rood", Vector3(-s, 1.02, .52), Vector3(s, 1.02, .52), .016, .016, 10)
	for x in [-1, 1]:
		b.rond("staal", Vector3(x * s, .98, .42), Vector3(x * s, 1.02, .52), .010, .010, 7); b.rond("staal", Vector3(x * s * .9, .15, .34), Vector3(x * s, .98, .42), .012, .012, 8); b.rond("staal", Vector3(x * s * .9, .15, .34), Vector3(x * s * .72, .15, -.42), .012, .012, 8); b.rond("staal", Vector3(x * s * .72, .15, -.42), o[2 if x > 0 else 3], .010, .010, 7)
		for z in [.34, -.42]: var wx: float = x * s * (.9 if z > 0 else .72); b.doos("staal", Vector3(wx, .125, z), Vector3(.05, .05, .04)); b.rond("rubber", Vector3(wx - .014, .062, z + .015), Vector3(wx + .014, .062, z + .015), .062, .062, 16)
	b.doos("rood", Vector3(0, .90, .455), Vector3(.34, .16, .012), Basis(Vector3.RIGHT, -.2)); _mesh = b.klaar(); return _mesh
# ------------------------------------------------------------------ wat kan hier
func mijn():      # de kar die ik duw
	for w in karren: if w.st == "duw" and w.van == spel.ik(): return w
	return null
func rit():      # de kar waar ik zelf in zit
	for w in karren: if w.wie is Dictionary and w.wie.get("speler", 0) == spel.ik(): return w
	return null
func _voor(w) -> Vector2: return Vector2(-sin(w.yaw), -cos(w.yaw))
func _naast():
	var b = null; var d := 1.35; var p := Vector2(g.jebbe.position.x, g.jebbe.position.z)
	for w in karren: if w.st in ["stil", "om"] and w.v.length() < 1.0 and w.p.distance_to(p) < d: d = w.p.distance_to(p); b = w
	return b
func _prooi(w):
	var b = null; var d := 1.7; var p: Vector2 = w.p + _voor(w) * .5; var eigen: Array = g.net.spelers.values().map(func(s): return s.lijf)
	for q in g.buurt.lopers: if q.n.visible and not q in eigen and Stem.Z.has(q.mens.naam) and q.p.distance_to(p) < d: d = q.p.distance_to(p); b = q
	return b
func wat() -> Array:
	if g.verkeer.rijdt or spel.film.bezig: return []
	var r = rit()
	if r: return ["kar_uit", "A D   sturen, een beetje        E   eruit springen"]
	var w = mijn()
	if w:
		var q = _prooi(w) if w.wie == null else null
		if q: return ["kar_in", "E   %s in de winkelwagen zetten" % q.mens.naam.capitalize()]
		return ["kar_los", "linkermuis   wegduwen        E   loslaten%s" % ("" if w.wie == null else "        G   %s eruit laten" % w.wie.naam.capitalize())]
	w = _naast()
	if w == null: return []
	if w.st == "om": return ["kar_recht", "E   winkelwagen overeind zetten"]
	return ["kar_pak", "E   winkelwagen"]
func doe(a: String) -> void:
	match a:
		"kar_pak":
			var w = _naast()
			if w == null: return
			if w.wie: _pak(w); return
			spel._kies([["Duwen", _pak.bind(w)], ["Zelf erin gaan zitten", _zit.bind(w)], ["Niets", func(): pass]], "Winkelwagen. Je hebt geen muntje nodig.")
		"kar_recht": var w = _naast(); if w: spel.meld("kar", {"a": "recht", "i": w.id})
		"kar_los": _laatlos(0.0)
		"kar_in": var w = mijn(); if w: _erin(w, _prooi(w))
		"kar_uit": var w = rit(); if w: spel.meld("kar", {"a": "eruit", "i": w.id, "v": Vector3(w.v.x, 1.6, w.v.y) * (1.0 if w.v.length() > 2.5 else 0.0), "p": w.p, "y": w.yaw, "zacht": false})
func menu(l: Array) -> void:
	var w = mijn()
	if w == null: w = _naast()
	if w and w.wie is Dictionary and not w.wie.has("speler"): l.append(["%s uit de winkelwagen laten" % w.wie.naam.capitalize(), _laat_vrij.bind(w)])
func _laat_vrij(w) -> void:
	if w.wie == null: return
	var q := {"wie": w.wie.naam, "kl": w.wie.kl}; var p := Vector3(w.p.x, 0, w.p.y); spel.meld("kar", {"a": "vrij", "i": w.id}); spel.slager._terug(q, p); g.rijder.zeg("%s klimt eruit en loopt weg. Zonder muntje." % q.wie.capitalize(), 4.0)
func klik(knop: int) -> bool:
	if mijn() == null: return rit() != null
	if knop == MOUSE_BUTTON_LEFT: _laatlos(4.2);
	return true
func _pak(w) -> void: if w.st == "stil" and rit() == null and mijn() == null: spel.meld("kar", {"a": "duw", "i": w.id})
func _laatlos(extra: float) -> void:
	var w = mijn()
	if w == null: return
	g.jebbe.hand_w = 0.0; g.jebbe.hand_doel[0] = Vector3.ZERO; g.jebbe.hand_doel[1] = Vector3.ZERO; var v: Vector2 = w.v + _voor(w) * extra
	if extra > 0.0: g.sfx.speel("zwiep1", g.jebbe.position + Vector3(0, 1, 0), -4)
	spel.meld("kar", {"a": "los", "i": w.id, "p": w.p, "v": v, "y": w.yaw}); if w.wie and extra > 0.0 and randf() < .7: spel.scheet._straks(.2, g.jebbe, "film_%s_kar" % g.karakter)
func _erin(w, q) -> void:
	if q == null or w.wie != null: return
	g.net.mensen.neem(q)
	var d := {"a": "erin", "i": w.id, "naam": q.mens.naam, "kl": q.n.get_meta("kleding")}; q.n.queue_free(); g.buurt.lopers.erase(q); g.buurt.geweld(w.p); spel.meld("kar", d)
func _zit(w) -> void: if w.st == "stil" and w.wie == null: spel.meld("kar", {"a": "erin", "i": w.id, "naam": g.karakter, "kl": [Color.WHITE, 0.0, Color.WHITE], "speler": true})
# ------------------------------------------------------------------ gebeurtenissen, bij iedereen
static func _v2(q, r: float) -> Vector2: return q.limit_length(r) if q is Vector2 and q.is_finite() else Vector2.ZERO
func gebeurt(d: Dictionary, wie: int) -> void:
	var a := str(d.get("a", ""))
	if a == "kegels":
		for p in pins: p.terug()
		return
	var i := int(d.get("i", -1))
	if a == "kegel":
		if i >= 0 and i < pins.size() and pins[i].st == Ding.S.STAAT and d.get("v") is Vector3: pins[i].omver((d.v as Vector3).limit_length(14)); spel.geluid_op("klikoval", pins[i].position, 2.0)
		return
	if i < 0 or i >= karren.size(): return
	var w = karren[i]; var ik_: bool = wie == spel.ik()
	match a:
		"duw": if w.st == "stil": w.st = "duw"; w.van = wie; w.v = Vector2.ZERO
		"recht": w.st = "stil"; w.kantel = 0.0; w.v = Vector2.ZERO; g.sfx.speel("metaal", w.n.position, -4)
		"los":
			if w.van != wie: return
			w.st = "los"; w.p = d.p if d.get("p") is Vector2 and (d.p as Vector2).distance_to(w.p) < 6.0 else w.p; w.v = _v2(d.get("v"), 12.0); w.yaw = float(d.get("y", w.yaw)); w.top = 0.0; w.pins = 0; w.gerold = 0.0; w.geraakt = {}; w.whee = false
		"erin":
			var n := str(d.get("naam", "")); var kl = d.get("kl")
			if w.wie != null or not kl is Array or kl.size() != 3 or not kl[0] is Color or not kl[2] is Color or not (Stem.Z.has(n) or Kar.L.has(n)): return
			w.wie = {"naam": n, "kl": kl}; var f := Vies.Figurant.new(); w.n.add_child(f); f.start(n, kl[0], float(kl[1]), kl[2]); f.tafel = false; f.zit = 1.0; f._h["zit"] = 1.0; f.position = Vector3(0, ZIT, .02); w.fig = f; g.sfx.speel("metaal", w.n.position, -2, .8); w.van = wie
			if bool(d.get("speler", false)): w.wie["speler"] = wie; w.st = "los"; w.v = Vector2.ZERO; w.top = 0.0; w.pins = 0; w.gerold = 0.0; w.whee = false; w.geraakt = {}
			else: Stem.speel("film_%s_vang" % n, f, 1.2, 2.0); f.schrik = 1.0
		"vrij":
			if w.fig: w.fig.queue_free(); w.fig = null
			w.wie = null
		"eruit": _eruit(w, d, ik_)
		"om": w.st = "om"; w.v = _v2(d.get("v"), 14.0) * .35; w.p = d.p if d.get("p") is Vector2 and (d.p as Vector2).distance_to(w.p) < 8.0 else w.p; spel.geluid_op("karlus", w.n.position, 6.0, 1.3); g.sfx.speel("blik", w.n.position, 0, 1.3)
func _eruit(w, d: Dictionary, _ik: bool) -> void:
	if w.wie == null: return
	var q: Dictionary = w.wie; var v: Vector3 = d.v if d.get("v") is Vector3 and (d.v as Vector3).is_finite() else Vector3.ZERO; v = v.limit_length(16.0); var zacht: bool = bool(d.get("zacht", false)); var f = w.fig; w.wie = null; w.fig = null; if w.st == "los" and v.length() < .1: w.st = "stil"
	if q.has("speler"):
		if q.speler == spel.ik():
			var j = g.jebbe; var p: Vector3 = g.wereld.duw_stil(Vector3(w.p.x, 0, w.p.y) + Vector3(cos(w.yaw), 0, -sin(w.yaw)) * (.75 if v.length() < .1 else .0), .3); j.visible = true; j.plaats(p, w.yaw); g.vorig_p = Vector3.INF; g.houder.position.y = Wereld.hoogte(p); g.h = Wereld.hoogte(p)
			if v.length() > 2.0: j.tick(.016); j.last_v = v; j.stijf_kans = 0.0; j.val(Vector3(v.x, clampf(v.y, 0, 3.5), v.z), Vector3(v.x, 0, v.z).normalized() * 1.2); g.lig_t = 2.4 + v.length() * .14; g.rijder.schud = .5; g.sfx.speel("dreun1", p + Vector3(0, .6, 0), 0)
		f.queue_free(); return
	if v.length() < 1.0: f.queue_free(); return
	var s := Slacht.new(); g.buurt.add_child(s); s.nr = 7000 + w.id; var tf: Transform3D = f.global_transform; var m = f.mens; f.remove_child(m); s.maak(m, tf, func(_p): return v, g.verkeer, g.sfx); s.auto_v = v.length(); if zacht: s.broos = 2.6
	g.buurt.slacht.append(s); s.gil = Stem.speel("roep_" + s.naam, s, .8, 3.0); f.queue_free()
# ------------------------------------------------------------------ elk beeld
@rpc("any_peer", "call_remote", "unreliable_ordered") func stand(i: int, p: Vector2, v: Vector2, yaw: float) -> void:
	if i < 0 or i >= karren.size() or not p.is_finite() or not v.is_finite() or not is_finite(yaw): return
	var w = karren[i]
	if w.van == multiplayer.get_remote_sender_id() and w.st in ["duw", "los"]: w.naar = p; w.v = v.limit_length(20.0); w.yaw = lerp_angle(w.yaw, yaw, .5)
func na(dt: float) -> void:
	klok += dt
	for w in karren: _tik(w, dt)
	for p in pins: if p.visible or p.st == Ding.S.STAAT: p.visible = _bij(Vector2(300, 36), 200.0) and p.st != Ding.S.STUK; if p.visible: p.tik(dt)
	if pins.any(func(p): return p.position.distance_to(p.thuis) > .3) and spel.slager.baas():
		pin_t += dt
		if pin_t > 25.0: pin_t = 0.0; spel.meld("kar", {"a": "kegels"})
	else: pin_t = 0.0
func _leeg(w) -> void:
	if w.fig: w.fig.queue_free()
	w.fig = null; w.wie = null
func _bij(p: Vector2, d: float) -> bool: return Vector2(g.jebbe.position.x, g.jebbe.position.z).distance_to(p) < d
func _hh(p: Vector2) -> float: return Wereld.hoogte(Vector3(p.x, 0, p.y))
func _tik(w, dt: float) -> void:
	var ver: bool = not _bij(w.p, 260.0); w.n.visible = not ver; var ik_: bool = w.van == spel.ik(); var j = g.jebbe
	if w.van != 0 and not ik_ and w.st in ["duw", "los"] and (not spel.samen() or not g.net.spelers.has(w.van)): w.st = "stil"; w.van = 0; _leeg(w)
	match w.st:
		"duw":
			if ik_:
				if g.verkeer.rijdt or j.ligt() or spel.film.bezig: _laatlos(0.0); return
				w.yaw = lerp_angle(w.yaw, j.yaw, 1 - exp(-dt * 9.0)); var doel := Vector2(j.position.x, j.position.z) + Vector2(-sin(w.yaw), -cos(w.yaw)) * .92; var u: Vector3 = g.wereld.duw_stil(Vector3(doel.x, 0, doel.y), .34); var np := Vector2(u.x, u.z); var te: Vector2 = np - doel
				if te.length() > .02: j.position += Vector3(te.x, 0, te.y).limit_length(.12); g.vorig_p = j.position
				w.v = w.v.lerp((np - w.p) / maxf(dt, .001), .35).limit_length(8.0); w.p = np; var T := Transform3D(Basis(Vector3.UP, w.yaw), Vector3(w.p.x, _hh(w.p) - g.houder.position.y, w.p.y)); j.hand_doel[0] = T * Vector3(-.17, 1.04, .53); j.hand_doel[1] = T * Vector3(.17, 1.04, .53); j.hand_w = move_toward(j.hand_w, 1.0, dt * 5.0);
			else: _volg(w, dt)
		"los":
			if ik_: _rol(w, dt)
			else: _volg(w, dt)
		"om": w.p += w.v * dt; w.v *= exp(-dt * 2.6); w.kantel = move_toward(w.kantel, 1.0, dt * 3.5)
	if ik_ and spel.samen() and w.st in ["duw", "los"]: w.net_t -= dt; if w.net_t <= 0.0: w.net_t = .066; stand.rpc(w.id, w.p, w.v, w.yaw)
	# van zijn plek en niemand in de buurt: na een tijd terug
	w.thuis_t = w.thuis_t + dt if w.st in ["stil", "om"] and w.p.distance_to(Vector2(PLEK[w.id].x, PLEK[w.id].z)) > 1.0 and not _bij(w.p, 45.0) and w.wie == null else 0.0
	if w.thuis_t > 30.0: _thuis(w)
	var gr := _hh(w.p)
	if w.h > gr + .02 or w.hv > 0.0:
		w.hv -= 9.81 * dt; w.h += w.hv * dt
		if w.h <= gr: w.h = gr; w.hv = 0.0
	else: w.hv = clampf((gr - w.h) / maxf(dt, .001), 0.0, 2.2) if w.v.length() > 5.0 else 0.0; w.h = gr
	var vv := Vector2(-sin(w.yaw), -cos(w.yaw)); var hel := atan2(_hh(w.p + vv * .45) - _hh(w.p - vv * .45), .9); hel = clampf(hel, -.35, .35); var s: float = w.v.length(); var ril := sin(klok * 61.0) * .006 * minf(s * .35, 1.6)
	w.n.position = Vector3(w.p.x, w.h + maxf(0.0, ril), w.p.y); w.n.basis = Basis(Vector3.UP, w.yaw) * Basis(Vector3.RIGHT, hel) * Basis(Vector3.BACK, ril * 1.4 + w.kantel * PI * .5); if w.kantel > 0.0: w.n.position += Vector3(0, .27 * w.kantel, 0)
	if w.fig:
		w.fig.kijk = sin(klok * 3.0) * 16.0; w.fig.schrik = 1.0 if s > 2.4 else .25; w.fig.knik = -4.0; w.fig.tik(dt, g.cam.global_position)
	var vol := linear_to_db(clampf(s / 7.0, .0001, 1.4)) if s > .15 and not ver and w.st != "om" else -80.0
	if vol > -45.0 and not w.klank.playing: w.klank.play()
	w.klank.volume_db = vol; w.klank.pitch_scale = clampf(.75 + s * .06, .7, 1.7); if vol <= -45.0 and w.klank.playing: w.klank.stop()
	if w == rit():      # ik zit erin: camera gaat mee
		j.visible = false; j.wil.move = Vector3.ZERO; j.position = Vector3(w.p.x, g.wereld.grond(Vector3(w.p.x, 0, w.p.y)), w.p.y); j.yaw = w.yaw; j.rotation.y = w.yaw; j.walk = Vector3.ZERO; j.vel = Vector3.ZERO; g.vorig_p = Vector3.INF; g.h = w.h; g.houder.position.y = w.h; g.rijder.schud = maxf(g.rijder.schud, minf(.10, s * .008))
func _volg(w, dt: float) -> void:
	w.p += w.v * dt
	if w.naar != Vector2.INF: w.naar += w.v * dt; w.p = w.p.lerp(w.naar, 1 - exp(-dt * 10.0))
func _rol(w, dt: float) -> void:
	## vrij rollen: de helling trekt, de wieltjes remmen een beetje, en rechtuit rijden kan een winkelwagen niet
	var e := .30; var gr := Vector2(_hh(w.p + Vector2(e, 0)) - _hh(w.p - Vector2(e, 0)), _hh(w.p + Vector2(0, e)) - _hh(w.p - Vector2(0, e))) / (2.0 * e); if gr.length() > .8: gr = Vector2.ZERO      # een stoeprand is geen helling
	var s: float = w.v.length(); w.v -= gr * 9.81 * .92 * dt; s = w.v.length(); var rem := (.16 + .0075 * s * s) * dt; w.v = w.v.normalized() * maxf(0.0, s - rem) if s > .001 else Vector2.ZERO; w.gerold += s * dt; w.top = maxf(w.top, s)
	var ikzelf: bool = w == rit(); var st := 0.0
	if ikzelf: st = stuur.call() if stuur.is_valid() else float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
	if s > .4: w.v = w.v.rotated((st * .34 + sin(klok * 2.3 + w.id) * .035 * minf(s * .2, 1.0)) * dt); var yd := atan2(-w.v.x, -w.v.y); w.yaw = lerp_angle(w.yaw, yd + sin(klok * 9.0) * .02 * minf(s * .2, 1.0), 1 - exp(-dt * 4.0))
	elif ikzelf and s < .25 and gr.length() < .02 and not stuur.is_valid() and Input.is_physical_key_pressed(KEY_W): w.v += _voor(w) * 2.2      # afzetten
	var np: Vector2 = w.p + w.v * dt; var u: Vector3 = g.wereld.duw_stil(Vector3(np.x, 0, np.y), .36); var te := Vector2(u.x, u.z) - np; w.p = Vector2(u.x, u.z)
	if w.wie and s > 6.0 and not w.whee: w.whee = true; Stem.speel(("film_%s_whee" % g.karakter) if ikzelf else ("roep_" + str(w.wie.naam)), w.n, 1.2, 3.0)
	if te.length() > .002:
		var n := te.normalized(); var k: float = -w.v.dot(n)
		if k > 0.0: w.v += n * k * 1.25
		if k > 2.6: _klap(w, n, k); return
	for q in g.verkeer.wagens:
		if q.midden().distance_squared_to(w.p) > 30.0: continue
		var l: Vector2 = g.verkeer._lokaal(q, w.p); if absf(l.x) < q.M.W + .3 and absf(l.y) < q.M.L + .35: var n: Vector2 = (w.p - q.midden()).normalized(); g.sfx.speel("blik", w.n.position, 2); _klap(w, n, maxf(3.0, s)); w.p += n * .3; return
	for p in pins:
		if p.st == Ding.S.STAAT and p.position.distance_to(p.thuis) < .4 and Vector2(p.position.x, p.position.z).distance_to(w.p) < .66 and s > 1.2:
			var r: Vector2 = (Vector2(p.position.x, p.position.z) - w.p).normalized(); var v3 := Vector3(w.v.x * .8 + r.x * 2.2, clampf(s * .28, .4, 3.0), w.v.y * .8 + r.y * 2.2); w.v *= .90; w.pins += 1; spel.meld("kar", {"a": "kegel", "i": p.id, "v": v3}); _ketting(p, v3)
	for q in g.buurt.lopers.duplicate():
		if s > 2.8 and q.n.visible and not q in g.net.spelers.values().map(func(x): return x.lijf) and q.p.distance_to(w.p) < .62: omver(q, Vector3(w.v.x * .9, 1.6, w.v.y * .9)); w.v *= .72
	if Dijk.HOOP.distance_to(Vector3(w.p.x, 0, w.p.y)) < 1.75 and s > .5:      # in de mest
		spel.overal.spat(Dijk.HOOP + Vector3(0, .8, 0), Vies.STRONT, 160, 4.5, .012); g.sfx.speel("splat", w.n.position, 8, .7); g.sfx.speel("poep", w.n.position, 2, .6); var zat = w.wie; _klap(w, Vector2(0, -1), maxf(s, 2.7), true); _score(w, zat); w.v = Vector2.ZERO; w.p += Vector2(0, -.4); return
	if s < .08 and gr.length() < .012:
		if w.pins > 0 or w.top > 6.0: _score(w, w.wie)
		if w.wie is Dictionary and w.wie.has("speler"): w.v = Vector2.ZERO; w.pins = 0; w.top = 0.0
		else: w.st = "stil"; w.v = Vector2.ZERO; w.van = 0 if w.wie == null else w.van
func _ketting(p, v3: Vector3) -> void:
	## een vallende kliko neemt zijn buren mee
	for q in pins:
		if q == p or q.st != Ding.S.STAAT or q.position.distance_to(q.thuis) > .4: continue
		var d: Vector3 = q.position - p.position; d.y = 0
		if d.length() < 1.25 and d.normalized().dot(Vector3(v3.x, 0, v3.z).normalized()) > .35 and randf() < clampf(v3.length() * .11, .2, .9): var id: int = q.id; var v4 := (d.normalized() * v3.length() * .62 + Vector3(0, 1.0, 0)); spel.scheet.straks.append([.12 + randf() * .1, _val_om.bind(id, v4)])
func _val_om(i: int, v: Vector3) -> void:
	if pins[i].st == Ding.S.STAAT and pins[i].position.distance_to(pins[i].thuis) < .4: spel.meld("kar", {"a": "kegel", "i": i, "v": v}); _ketting(pins[i], v)
func omver(q, v: Vector3) -> void:
	## voorbijganger geraakt door een kar of een vliegend voorwerp
	var s := Slacht.new(); g.buurt.add_child(s); s.nr = q.id; s.maak(q.mens, q.n.transform, func(_p): return v, g.verkeer, g.sfx); s.auto_v = v.length(); if q.hond: var h = q.hond; q.n.remove_child(h); s.add_child(h); s.set_meta("hond", h)
	q.n.queue_free(); g.buurt.lopers.erase(q); g.buurt.slacht.append(s); s.gil = Stem.speel("roep_" + s.naam, s, .8, 2.0); g.sfx.speel("dreun1", q.n.position + Vector3(0, .8, 0), 0)
func _klap(w, n: Vector2, k: float, zacht := false) -> void:
	## botsing: wat erin zit vliegt door, de kar valt om
	if w.wie:
		var v: Vector2 = (w.v if w.v.length() > k * .6 else -n * k) if zacht else -n * k * .95 + w.v * .15
		spel.meld("kar", {"a": "eruit", "i": w.id, "v": Vector3(v.x, 1.4 + k * .16, v.y), "zacht": zacht})
	spel.meld("kar", {"a": "om", "i": w.id, "v": w.v, "p": w.p})
func _score(w, zat) -> void:
	await get_tree().create_timer(1.2, true, false, true).timeout
	var om: int = pins.filter(func(p): return p.position.distance_to(p.thuis) > .3 or absf(p.basis.y.y) < .8).size(); var t := "%d km/u, %d meter gerold" % [roundi(w.top * 3.6), roundi(w.gerold)]
	if w.gerold < 12.0: return
	if om > 0: t += "\n" + ("STRIKE! Alle tien de kliko's." if om >= 10 else "%d van de 10 kliko's om" % om); strikes += 1 if om >= 10 else 0
	if zat is Dictionary and not zat.has("speler"): t += "\n%s wil er nog een keer in." % zat.naam.capitalize() if om >= 10 else "\n%s geeft de rit 1 ster." % zat.naam.capitalize()
	g.rijder.zeg(t, 7.0)
