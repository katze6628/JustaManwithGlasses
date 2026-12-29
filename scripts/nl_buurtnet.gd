extends Node
## Dezelfde mensen bij allebei. Elke voorbijganger, fietser en elk slachtoffer hoort bij een speler (de baas); die rekent hem uit en stuurt de stand.
## Bij de ander is het een pop die dat volgt. Doe je zelf iets met zo iemand, dan word jij de baas: slaan, steken en aanrijden gaat dus zonder vertraging.
const Mens := preload("res://scripts/nl_mens.gd"); const Slacht := preload("res://scripts/nl_slachtoffer.gd"); const Fiets := preload("res://scripts/nl_fiets.gd"); const Wereld := preload("res://scripts/nl_wereld.gd")
const BEREIK := 140.0; const LF := 10      # getallen per persoon
var g; var U; var net; var klok := 0.0; var loop_t := 0.0; var lijf_t := 0.0; var teller := 0; var gezonden := {}; var pop := {}; var gehoord := {}; var hashes := {}
func start(m, n) -> void: g = m; net = n; U = m.buurt; name = "Mensen"
func aan() -> bool: return net.aan() and net.spelers.size() > 0
func ander_bij(p: Vector2, d: float) -> bool:
	if not aan(): return false
	for i in net.spelers: if net.spelers[i].klaar and net.spelers[i].p.distance_to(p) < d: return true
	return false
func leeg() -> void:
	## verbinding weg: poppen verdwijnen, eigen mensen blijven
	for n in pop.keys(): _ruim(n)
	pop = {}; gezonden = {}; gehoord = {}; hashes = {}
func opnieuw() -> void: gezonden = {}; hashes = {}      # er komt iemand bij: alles nog een keer aanmelden
func _nid() -> int: teller = (teller + 1) & 0xffff; return ((multiplayer.get_unique_id() & 0x7fff) << 16) | teller
# ------------------------------------------------------------------ baas worden
func neem(w) -> void:
	if w == null or w.baas == 0: return
	w.baas = 0
	if not aan(): return
	overgenomen.rpc(w.nid); pop.erase(w.nid); gezonden[w.nid] = w; gehoord.erase(w.nid)
	if w is Slacht: w.op_afstand = false; w.doel_P = PackedVector3Array(); w.bevries()
	elif w.get("punten") != null: route(w)
func route(w) -> void:
	## een voorbijganger zonder route: de dichtstbijzijnde stoep
	var k := Vector2i(roundi(w.p.x / 60.0), roundi(w.p.y / 120.0)); var l: Array = []
	for sx in [-1, 1]: for sz in [-1, 1]: if U.hoekpunt(k, sx, sz) != Vector2.INF: l.append_array(U._buren(k, sx, sz).filter(func(x): return not x[4]).map(func(x): return [x, sx, sz]))
	if l.is_empty(): w.punten = PackedVector2Array([w.p, w.p + w.dir * 30.0]); w.i = 1; w.k = k; w.plan = {"van": [k, 1, 1]}; return
	var b = l[0]; var d := 1e9
	for x in l: var q: Vector2 = Geometry2D.get_closest_point_to_segment(w.p, x[0][3][0], x[0][3][-1]); if q.distance_to(w.p) < d: d = q.distance_to(w.p); b = x
	w.k = b[0][0]; w.sx = b[0][1]; w.sz = b[0][2]; w.punten = b[0][3]; w.i = w.punten.size() - 1; w.plan = {"van": [k, b[1], b[2]]}
@rpc("any_peer", "call_remote", "reliable") func overgenomen(nid: int) -> void:
	var van := multiplayer.get_remote_sender_id()
	if not net.spelers.has(van): return
	var w = gezonden.get(nid, pop.get(nid))
	if not is_instance_valid(w): gezonden.erase(nid); return
	gezonden.erase(nid); w.baas = van; pop[nid] = w; gehoord[nid] = klok
	if w is Slacht:
		w.op_afstand = true; w.trek = {}; w.stijf = false; w.rol = {}
		if g.spel.geweld.werk and g.spel.geweld.werk.q == w: g.spel.geweld.stop()
	elif w.get("deel") != null:
		w.deel.erase("stuurt"); w.deel.erase("spring"); w.doel = {}
		if g.spel.geweld.doek and g.spel.geweld.doek.w == w: g.spel.geweld._doek_weg()
# ------------------------------------------------------------------ sturen
func tik(dt: float) -> void:
	klok += dt
	if not aan(): if pop.size(): leeg()
	if not aan(): return
	loop_t -= dt; lijf_t -= dt
	if loop_t <= 0.0: loop_t = .1; _stuur_lopers(); _opruimen()
	if lijf_t <= 0.0: lijf_t = .066; _stuur_lijven()
	for n in pop.keys(): if klok - gehoord.get(n, klok) > (7.0 if is_instance_valid(pop[n]) and pop[n] is Node else 4.0): _ruim(n)
static func _kl(m) -> Array: var j = m.mi.get_instance_shader_parameter("jas"); var b = m.mi.get_instance_shader_parameter("broek"); return [j if j is Vector4 else Vector4(.1, .1, .1, 0), b if b is Vector4 else Vector4.ONE]
func _meld(w, d: Dictionary) -> void:
	if w.nid == 0: w.nid = _nid()
	gezonden[w.nid] = w; nieuw.rpc(w.nid, d)
func _stuur_lopers() -> void:
	var ids := PackedInt32Array(); var v := PackedFloat32Array()
	for w in U.lopers:
		if w.baas != 0 or w.vast and not w.deel.has("gw") and not w.deel.has("leven") or not ander_bij(w.p, BEREIK): continue
		if not gezonden.has(w.nid) or w.nid == 0: _meld(w, {"s": "loper", "naam": w.mens.naam, "kl": _kl(w.mens), "soort": w.soort if w.soort in ["", "hond", "paraplu"] else "", "p": w.p, "gang": w.gang, "lv": w.deel.get("leven", "")})
		var d: Dictionary = w.deel; ids.append(w.nid); v.append_array([w.p.x, w.p.y, w.dir.x, w.dir.y, w.v if w.n.visible else -9.0, d.get("schrik", 0.0) if d.get("kniel", 0.0) < .02 else -float(d.kniel), -1.0 if d.has("duwt") else d.get("buig", 0.0), d.get("buikgreep", 0.0), d.get("graai", 0.0), d.get("stoot", 0.0)])
		if d.has("gw") and hashes.get(w.nid, 0) != d.gw.klap: hashes[w.nid] = d.gw.klap; wonden.rpc(w.nid, d.gw.wond, d.gw.mate, d.get("vlek", []))
	for w in U.fietsers:
		if w.baas != 0 or not ander_bij(w.c, BEREIK): continue
		if not gezonden.has(w.nid) or w.nid == 0: _meld(w, {"s": "fietser", "naam": w.x.mens.naam, "zaad": w.zaad, "p": w.f, "f": w.fwd})
		ids.append(w.nid); v.append_array([w.f.x, w.f.y, w.fwd.x, w.fwd.y, w.v, w.leun, w.stuur, w.zit, 1.0 if w.trapt else 0.0, w.x.kijk])
	var i := 0
	while i < ids.size(): var j := mini(i + 20, ids.size()); stand.rpc(ids.slice(i, j), v.slice(i * LF, j * LF)); i = j
func _opruimen() -> void:
	## wie bij mij weg is, is bij de ander ook weg
	for n in gezonden.keys():
		var w = gezonden[n]; var er := false
		if not is_instance_valid(w): pass
		elif w is RefCounted: er = w in U.lopers or w in U.fietsers
		else: er = w in U.slacht or w in U.wrakken
		if not er: gezonden.erase(n); hashes.erase(n); weg.rpc(n)
func _stuur_lijven() -> void:
	for s in U.slacht:
		if s.baas != 0 or s.nr >= 7000 and s.nr <= 7500 or not ander_bij(s.p, BEREIK): continue
		if s.nid == 0 or not gezonden.has(s.nid): _meld(s, {"s": "lijf", "naam": s.mens.naam, "kl": _kl(s.mens), "P": PackedVector3Array(s.mens.P)}); s.net_t = 0.0
		s.net_t -= .066
		if s.rest < 1.0 or s.beweegt > 0.0 or s.net_t <= 0.0: s.net_t = 1.0; lijf.rpc(s.nid, PackedVector3Array(s.mens.P), s.rest)
		var h := hash([s.wond.size(), s.mate, s.vlek.size(), snappedf(s.buik_open, .1), s.kop_af, s.vingers, s.mens.armknik, s.mens.breuk, s.letsel.size(), s.iss, s.bewust, s.dood, s.gebeld > 0.0, snappedf(s.plas_doel, .05)])
		if hashes.get(s.nid, 0) != h: hashes[s.nid] = h; staat.rpc(s.nid, {"w": s.wond, "m": s.mate, "v": s.vlek, "b": s.buik_open, "k": s.kop_af, "vi": s.vingers, "vk": s.mens.vk, "ak": s.mens.armknik, "br": s.mens.breuk, "l": s.letsel, "be": s.bewust, "d": s.dood, "g": s.gebeld, "pd": s.plas_doel, "te": s.teller, "st": s.steken, "bo": s.bot.size()})
	for k in U.wrakken:
		if k.baas != 0 or k.fiets == null or not ander_bij(Vector2(k.P[0].x, k.P[0].z), BEREIK): continue
		if k.nid == 0 or not gezonden.has(k.nid): _meld(k, {"s": "wrak", "naam": k.fiets.get_meta("naam", "daan"), "zaad": k.fiets.get_meta("zaad", 7), "P": PackedVector3Array(k.P)}); k.net_t = 0.0
		k.net_t -= .066
		if k.rest < .3 or k.net_t <= 0.0: k.net_t = 1.0; lijf.rpc(k.nid, PackedVector3Array(k.P), k.rest)
# ------------------------------------------------------------------ ontvangen
func _van_wie() -> int: var i := multiplayer.get_remote_sender_id(); return i if net.spelers.has(i) else 0
static func _v2(x: float, y: float) -> Vector2: return Vector2(x, y) if is_finite(x) and is_finite(y) and absf(x) < 1e5 and absf(y) < 1e5 else Vector2.INF
static func _punten(q, n: int) -> bool: return q is PackedVector3Array and q.size() == n and Array(q).all(func(p): return p.is_finite() and p.length() < 1e5)
@rpc("any_peer", "call_remote", "reliable") func nieuw(nid: int, d: Dictionary) -> void:
	var van := _van_wie()
	if van == 0 or pop.has(nid) or gezonden.has(nid) or pop.size() > 90: return
	var n := str(d.get("naam", ""))
	if not n in Mens.IEDEREEN and not n in ["jebbe", "juan"]: return
	var kl = d.get("kl"); if not (kl is Array and kl.size() == 2 and kl[0] is Vector4 and kl[1] is Vector4): kl = [Vector4(.1, .1, .1, 0), Vector4.ONE]
	var w = null
	match str(d.get("s", "")):
		"loper":
			if not d.get("p") is Vector2 or not d.p.is_finite(): return
			w = U._maak_loper(n, nid, str(d.get("soort", "")) if str(d.get("soort", "")) in ["", "hond", "paraplu"] else ""); w.p = d.p; if d.get("lv") == n: w.deel["leven"] = n
			w.h = Wereld.hoogte(Vector3(w.p.x, 0, w.p.y)); w.gang = "loop_moe" if str(d.get("gang", "")) == "loop_moe" else "loop"; w.n.set_meta("kleding", [Color(kl[0].x, kl[0].y, kl[0].z), kl[0].w, Color(kl[1].x, kl[1].y, kl[1].z)])
			for m in [w.mens.mi, w.mens.ver_]: m.set_instance_shader_parameter("jas", kl[0]); m.set_instance_shader_parameter("broek", kl[1])
			U.lopers.append(w); U._houding(w, .016); w.n.position = Vector3(w.p.x, w.h, w.p.y)
		"fietser":
			if not d.get("p") is Vector2 or not d.p.is_finite() or not d.get("f") is Vector2 or not d.f.is_finite() or d.f.length() < .5: return
			w = U.maak_fietser(n, int(d.get("zaad", 1))); w.f = d.p; w.fwd = d.f.normalized(); w.r = w.f - w.fwd * Fiets.BASIS; w.c = (w.f + w.r) * .5; w.hf = Wereld.hoogte(Vector3(w.f.x, 0, w.f.y)); w.hr = w.hf; U.fietsers.append(w); U._zet_fiets(w, .016)
		"lijf":
			if not _punten(d.get("P"), 15): return
			w = Slacht.new(); U.add_child(w); var m := Mens.new(); U.add_child(m); m.maak(n, Color(kl[0].x, kl[0].y, kl[0].z), kl[0].w, Color(kl[1].x, kl[1].y, kl[1].z)); m.romp(m.J[0] * m.maat, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)
			for i in 2: m.arm(i, m.schouder(i) + Vector3(0, -.5, 0), Vector3(0, 0, 1)); m.been(i, m.heupkop(i) + Vector3(0, -.8, 0), Vector3(0, 0, -1), Basis())
			m.klaar(); w.maak(m, Transform3D(Basis(), d.P[0] - Vector3(0, .9, 0)), func(_p): return Vector3.ZERO, g.verkeer, g.sfx); w.op_afstand = true; w.nr = 9000; w.doel_P = d.P; for i in 15: w.mens.P[i] = d.P[i]; w.mens.Q[i] = d.P[i]
			w.position = w.mens.uit_punten(); w.p = Vector2(d.P[0].x, d.P[0].z); w.t = .1; U.slacht.append(w); g.sfx.speel("dreun1", d.P[0], -4); U.Stem.speel("roep_" + n, w, .8, -2.0) if n in Mens.IEDEREEN else null
		"wrak":
			if not _punten(d.get("P"), 5): return
			var x := Fiets.new(); w = Slacht.Wrak.new(); U.add_child(w); w.add_child(x); x.maak(n, int(d.get("zaad", 7))); x.set_meta("naam", n); x.set_meta("zaad", int(d.get("zaad", 7))); var fm = x.mens; x.remove_child(fm); fm.queue_free(); x.mens = null; x.lamp.visible = false; w.maak(x, Transform3D(Basis(), d.P[4]), Vector3.ZERO, g.verkeer, g.sfx); for i in 5: w.P[i] = d.P[i]; w.Q[i] = d.P[i]
			U.wrakken.append(w)
	if w == null: return
	w.nid = nid; w.baas = van; pop[nid] = w; gehoord[nid] = klok
@rpc("any_peer", "call_remote", "unreliable_ordered") func stand(ids: PackedInt32Array, v: PackedFloat32Array) -> void:
	var van := _van_wie()
	if van == 0 or v.size() != ids.size() * LF: return
	for i in ids.size():
		var w = pop.get(ids[i])
		if w == null or w is Node or w.baas != van: continue
		var o := i * LF; var p := _v2(v[o], v[o + 1]); var d := _v2(v[o + 2], v[o + 3])
		if p == Vector2.INF or d == Vector2.INF or d.length() < .1: continue
		gehoord[ids[i]] = klok; w.doel = {"p": p, "d": d.normalized(), "v": clampf(v[o + 4], -9.0, 14.0), "x": v.slice(o + 5, o + LF)}
@rpc("any_peer", "call_remote", "reliable") func wonden(nid: int, wo: Array, ma: Array, vl: Array) -> void:
	var w = pop.get(nid)
	if w == null or w.baas != _van_wie() or w.get("deel") == null: return
	w.mens.eigen_huid(); if _v4(wo) and _v4(ma): w.mens.huidletsel(wo, ma)
	if _v4(vl): w.mens.vlekken(vl.slice(0, 8))
	g.sfx.speel("klap%d" % (randi() % 3), w.n.position + Vector3(0, 1.4, 0), -2)
static func _v4(l) -> bool: return l is Array and l.size() <= 16 and l.all(func(q): return q is Vector4 and q.is_finite())
@rpc("any_peer", "call_remote", "unreliable_ordered") func lijf(nid: int, P: PackedVector3Array, rust: float) -> void:
	var w = pop.get(nid)
	if w == null or not w is Node or w.baas != _van_wie(): return
	gehoord[nid] = klok
	if w is Slacht:
		if _punten(P, 15): w.doel_P = P; w.rest = clampf(rust, 0, 2); w.klaar_ = w.klaar_ or rust > .9
		return
	if _punten(P, 5):
		for i in 5: w.P[i] = P[i]; w.Q[i] = P[i]
	w.rest = clampf(rust, 0, 2); w._toon()
@rpc("any_peer", "call_remote", "reliable") func staat(nid: int, d: Dictionary) -> void:
	var s = pop.get(nid)
	if s == null or not s is Slacht or s.baas != _van_wie(): return
	var m = s.mens
	if _v4(d.get("w")) and _v4(d.get("m")) and d.w.size() == d.m.size(): s.wond = d.w.duplicate(); s.mate = d.m.duplicate(); m.huidletsel(s.wond, s.mate)
	if _v4(d.get("v")): s.vlek = d.v.slice(0, 8); m.vlekken(s.vlek)
	var l = d.get("l"); if l is Dictionary and l.size() < 40 and l.values().all(func(q): return q is Dictionary and q.has("ais") and q.has("deel") and q.has("wat") and q.has("door") and q.has("v")): s.letsel = l.duplicate(true); s._iss()
	s.bewust = clampf(float(d.get("be", 1.0)), 0, 1); s.dood = bool(d.get("d", false)); s.gebeld = float(d.get("g", 0.0)); s.plas_doel = clampf(float(d.get("pd", 0.0)), 0, .7); s.steken = int(d.get("st", 0)); if d.get("te") is Dictionary: s.teller = d.te.duplicate()
	var br = d.get("br"); if br is Array and br.size() == 2: for k in 2: if br[k] is Vector3 and br[k] != Vector3.ZERO and m.breuk[k] == Vector3.ZERO: m.breek_been(k, clampf(br[k].x, 0, 1.6)); g.sfx.speel("knap0", m.P[0], 0)
	var ak = d.get("ak"); if ak is Array and ak.size() == 2: for k in 2: if ak[k] is Vector3 and ak[k] != Vector3.ZERO and m.armknik[k] == Vector3.ZERO: m.breek_arm(k, clampf(ak[k].x, 0, 1.6)); g.sfx.speel("knap0", m.P[0], 3, .75)
	var vk = d.get("vk"); if vk is Array and vk.size() == 2: for k in 2: for f in 4: if vk[k] is Vector4 and vk[k][f] > 0.0 and m.vk[k][f] == 0.0: m.breek_vinger(k, f, clampf(vk[k][f], 0, 2.0)); s.vingers[k] += 1; g.sfx.speel("knap1", m.P[0], 2, 1.3)
	var b := clampf(float(d.get("b", 0.0)), 0, 1); if b > s.buik_open: var oud: float = s.bewust; var le: Dictionary = s.letsel; s.snijd_buik(b); s.bewust = oud; s.letsel = le
	if bool(d.get("k", false)) and not s.kop_af: g.spel.geweld._kop_af(s, m.P[1].lerp(m.P[2], .35), false)
@rpc("any_peer", "call_remote", "reliable") func weg(nid: int) -> void: if _van_wie() != 0 and pop.has(nid) and pop[nid].baas == multiplayer.get_remote_sender_id(): _ruim(nid)
@rpc("any_peer", "call_remote", "reliable") func haal(nid: int) -> void:
	## de ander pakt deze (gevallen) fiets
	if _van_wie() == 0 or not gezonden.has(nid): return
	var w = gezonden[nid]; gezonden.erase(nid)
	if is_instance_valid(w) and w in U.wrakken: U.wrakken.erase(w); w.queue_free()
func pak_wrak(k) -> void:
	if k.baas != 0 and aan(): haal.rpc_id(k.baas, k.nid); pop.erase(k.nid)
func _ruim(nid: int) -> void:
	var w = pop.get(nid); pop.erase(nid); gehoord.erase(nid)
	if not is_instance_valid(w): return
	if w is RefCounted:
		if w in U.lopers or w in U.fietsers: U._weg(w)
	else:
		U.slacht.erase(w); U.wrakken.erase(w); w.queue_free()
# ------------------------------------------------------------------ poppen bewegen
func loper(w, dt: float) -> void:
	w.klok += dt; w.deel.erase("wacht")
	if w.doel.is_empty(): U._houding(w, dt); return
	var d: Dictionary = w.doel; w.n.visible = d.v > -8.0; var v: float = maxf(0.0, d.v); d.p += d.d * v * dt; w.p = d.p if w.p.distance_to(d.p) > 4.0 else w.p.lerp(d.p, 1 - exp(-dt * 9.0)); w.v = lerpf(w.v, v, 1 - exp(-dt * 8.0)); w.dir = w.dir.slerp(d.d, 1 - exp(-dt * 9.0)).normalized() if w.dir.dot(d.d) > -.99 else d.d; w.h = lerpf(w.h, Wereld.hoogte(Vector3(w.p.x, 0, w.p.y)), 1 - exp(-dt * 12)); var nm := ["schrik", "buig", "buikgreep", "graai", "stoot"]
	if d.x[0] < -.01 or w.deel.has("kniel"): w.deel["kniel"] = lerpf(w.deel.get("kniel", 0.0), clampf(-d.x[0], 0, 1), 1 - exp(-dt * 12.0)); if w.deel.kniel < .02: w.deel.erase("kniel")      # hulpverlener op de knieen
	if d.x[1] < -.5: w.deel["duwt"] = 1.0
	else: w.deel.erase("duwt")
	for i in 5: if d.x[i] > .01 or w.deel.has(nm[i]): w.deel[nm[i]] = lerpf(w.deel.get(nm[i], 0.0), clampf(d.x[i], 0, 1.2), 1 - exp(-dt * 14.0))
	w.dt_ += dt; var n: int = U._zuinig(w.af, Vector3(w.p.x, 1, w.p.y)); w.n.position = Vector3(w.p.x, w.h, w.p.y); w.n.rotation.y = atan2(-w.dir.x, -w.dir.y); if (U.teller + w.teller) % n == 0: U._houding(w, w.dt_); w.dt_ = 0.0
func fietser(w, dt: float) -> void:
	w.klok += dt
	if w.doel.is_empty(): return
	var d: Dictionary = w.doel; var v: float = maxf(0.0, d.v); d.p += d.d * v * dt; w.f = d.p if w.f.distance_to(d.p) > 5.0 else w.f.lerp(d.p, 1 - exp(-dt * 8.0)); w.fwd = w.fwd.slerp(d.d, 1 - exp(-dt * 8.0)).normalized() if w.fwd.dot(d.d) > -.99 else d.d; w.r = w.f - w.fwd * Fiets.BASIS; w.c = (w.f + w.r) * .5; w.v = lerpf(w.v, v, 1 - exp(-dt * 6.0)); w.stil = 0.0
	w.leun = lerpf(w.leun, clampf(d.x[0], -.6, .6), 1 - exp(-dt * 8.0)); w.stuur = lerpf(w.stuur, clampf(d.x[1], -.8, .8), 1 - exp(-dt * 8.0)); w.zit = lerpf(w.zit, clampf(d.x[2], 0, 1), 1 - exp(-dt * 6.0)); w.trapt = d.x[3] > .5; var x = w.x; x.wiel = fposmod(x.wiel + w.v * dt / Fiets.WR, TAU); x.kijk = lerpf(x.kijk, clampf(d.x[4], -70, 70), 1 - exp(-dt * 4.0)); x.werk = .9 if w.trapt else 0.0
	if w.trapt: x.trap = fposmod(x.trap + w.v * dt / 4.9 * TAU, TAU)
