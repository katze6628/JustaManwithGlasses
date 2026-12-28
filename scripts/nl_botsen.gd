extends RefCounted
## Botsingen en vrij rijden. Een auto die "los" is volgt geen rijlijn meer maar echte krachten: grip per as, gewicht, remmen, draaien.
## Kreukdiepte volgt Campbell (1974): botssnelheid = b0 + b1 x blijvende indeuking. b0 = snelheid zonder schade.
const Auto := preload("res://scripts/nl_auto.gd"); const Aandr := preload("res://scripts/nl_aandrijving.gd"); const Wereld := preload("res://scripts/nl_wereld.gd")
var V; var wereld; var nat := 0.0; var knal := Callable()      # knal(w, plek, richting, dv, tegen wat)
func start(v) -> void:
	V = v; wereld = v.wereld
	for t in Auto.NAAM.size(): _fijn(t); Zacht.stof(t)
func warm(waar: Node3D) -> void:
	## schademateriaal een keer klein in beeld, zodat de eerste botsing niet hapert
	var q := MeshInstance3D.new(); q.mesh = _fijn(0); var m := ShaderMaterial.new(); m.shader = _lak2(); q.set_surface_override_material(0, m)
	for i in range(1, 6): q.set_surface_override_material(i, _deel(Color.BLACK, .5, 0, 0))
	q.scale = Vector3.ONE * .002; q.position = Vector3(0, -.2, -1); waar.add_child(q); waar.get_tree().create_timer(2.0).timeout.connect(q.queue_free)
static func rechts(f: Vector2) -> Vector2: return Vector2(-f.y, f.x)
func maak_los(w) -> void:
	if w.los: return
	w.los = true; w.vel = w.fwd * w.v; w.gw = w.gier; w.pos = w.midden(); w.massa = w.M.massa; w.traag = w.massa * (pow(w.M.L * 2, 2) + pow(w.M.W * 2, 2)) / 12.0 * .95; w.toegang = false; w.knip = 0
# ------------------------------------------------------------------ rijden met krachten
func stap(w, dt: float) -> void:
	var stil: bool = w.vel.length() < .04 and absf(w.gw) < .02 and w.gas == 0.0
	if w.speler: Aandr.denk(w, dt, w.v); w.start_na -= dt
	if stil and w.rem > .3 and (w.stand < 2 or w.koppel < .1 or w.bak == 0 or not w.draait):
		_stationair(w, dt); w.vel = Vector2.ZERO; w.gw = 0; w.v = 0; w.a = move_toward(w.a, 0, dt * 20); w.gier = 0; return
	var n := int(ceil(dt / (.0045 if w.speler else .009))); var h := dt / n; var v0: float = w.vel.dot(w.fwd)
	for i in n: _deelstap(w, h)
	w.v = w.vel.dot(w.fwd); w.a = lerpf(w.a, clampf((w.v - v0) / dt, -14, 9), 1 - exp(-dt * 14)); w.gier = w.gw; w.stil = w.stil + dt if w.vel.length() < .15 else 0.0
func _stationair(w, dt: float) -> void:
	if not w.speler: return
	for i in 3: Aandr.stap(w, dt / 3.0, 0.0, 3000.0)
	w.om_w = 0.0
func _deelstap(w, h: float) -> void:
	var f: Vector2 = w.fwd; var r := rechts(f); var vx: float = w.vel.dot(f); var vy: float = w.vel.dot(r); var af: float = -w.M.voor; var ar: float = w.M.achter; var L := af + ar; var g := 9.81; var m: float = w.massa
	var mu := .98 - .22 * nat
	if Wereld.hoogte(Vector3(w.pos.x, 0, w.pos.y)) < -.3: mu = .42      # weiland
	var over: float = m * clampf(w.a, -9, 5) * .52 / L; var zf := maxf(500, m * g * ar / L - over); var zr := maxf(500, m * g * af / L + over)
	var Fd: float = Aandr.stap(w, h, vx, mu * zf * .97); var rem: float = w.rem * mu * m * g * .94; var hr: float = (mu * zr * .8 if w.hand else 0.0); var Fb := minf(rem + hr, m * absf(vx) / h) * signf(vx) if absf(vx) > .01 else 0.0
	var ax: float = (Fd - Fb - .42 * vx * absf(vx) - m * (.13 + w.sleep * 6.5 + .10 * absf(sin(w.stuur))) * clampf(vx * 4, -1, 1)) / m; var st: float = w.stuur + w.scheef; var ay := 0.0; var ak := 0.0
	var bf := atan2(vy + w.gw * af, maxf(absf(vx), .6)) - st * clampf(vx * 2.0, -1, 1); var br := atan2(vy - w.gw * ar, maxf(absf(vx), .6)); var kf := sqrt(maxf(.12, 1.0 - pow(clampf((absf(Fd) + rem * .6) / (mu * zf), 0, 1), 2.0))); var kr := .42 if w.hand and absf(vx) > 1.5 else sqrt(maxf(.12, 1.0 - pow(clampf(rem * .4 / (mu * zr), 0, 1), 2.0)))
	var yf := -mu * zf * sin(1.45 * atan(10.0 * bf)) * kf; var yr := -mu * zr * sin(1.45 * atan(15.0 * br)) * kr; var k := smoothstep(.8, 3.0, absf(vx) + absf(vy)); ay = (yf * cos(st) + yr) / m; ak = (af * yf * cos(st) - ar * yr) / w.traag
	if absf(vx) > 4.0 and not w.hand and w.sleep < .1:      # stabiliteitscontrole: remt een wiel af als de auto anders draait dan het stuur vraagt
		var ref: float = clampf(vx * tan(st) / (L + .0032 * vx * vx), -mu * g * .85 / absf(vx), mu * g * .85 / absf(vx)); ak += clampf((ref - w.gw) * 4.0, -4.5, 4.5)
	w.slip = maxf(absf(bf) if absf(vx) > 4 else 0.0, absf(br) if absf(vx) + absf(vy) > 4 else 0.0)
	var kin: float = vx * tan(st) / L; w.gw = lerpf(lerpf(w.gw, kin, 1 - exp(-h * 18)), w.gw + ak * h, k); var vy2 := lerpf(lerpf(vy, w.gw * ar, 1 - exp(-h * 18)), vy + (ay) * h, k)
	var nv: Vector2 = f * (vx + ax * h) + r * vy2; w.vel = nv if k > .99 or absf(vx) > .3 else nv; w.fwd = f.rotated(w.gw * h).normalized(); w.pos += w.vel * h; _na(w)
func _na(w) -> void: w.f = w.pos - w.fwd * w.M.voor; w.r = w.pos - w.fwd * w.M.achter; w.tan_ = w.fwd.rotated(w.stuur)
# ------------------------------------------------------------------ raken
static func vorm(w, m := 0.0) -> Dictionary:
	var lv: float = w.M.L - w.kort[0]; var la: float = w.M.L - w.kort[1]; var bl: float = w.M.W - w.kort[2]; var br: float = w.M.W - w.kort[3]; return {"c": w.midden() + w.fwd * (lv - la) * .5 + rechts(w.fwd) * (br - bl) * .5, "f": w.fwd, "r": rechts(w.fwd), "l": (lv + la) * .5 + m, "b": (bl + br) * .5 + m}
static func _hk(a: Dictionary) -> Array: return [a.c + a.f * a.l + a.r * a.b, a.c + a.f * a.l - a.r * a.b, a.c - a.f * a.l + a.r * a.b, a.c - a.f * a.l - a.r * a.b]
static func _in(a: Dictionary, p: Vector2, m := .02) -> bool: var d: Vector2 = p - a.c; return absf(d.dot(a.f)) < a.l + m and absf(d.dot(a.r)) < a.b + m
static func raak(a: Dictionary, b: Dictionary) -> Dictionary:
	## scheidingsassen; n wijst van b naar a
	var d: Vector2 = a.c - b.c; var best := 1e9; var n := Vector2.ZERO
	for x in [a.f, a.r, b.f, b.r]:
		var ra: float = a.l * absf(a.f.dot(x)) + a.b * absf(a.r.dot(x)); var rb: float = b.l * absf(b.f.dot(x)) + b.b * absf(b.r.dot(x)); var o := ra + rb - absf(d.dot(x))
		if o <= 0: return {}
		if o < best: best = o; n = x * (1.0 if d.dot(x) >= 0 else -1.0)
	var s := Vector2.ZERO; var k := 0
	for p in _hk(a): if _in(b, p): s += p; k += 1
	for p in _hk(b): if _in(a, p): s += p; k += 1
	return {"n": n, "d": best, "p": s / k if k > 0 else (a.c + b.c) * .5}
const BREED := .11
static func onder_wiel(w, q: Vector3, r: float) -> int:
	## zit dit punt onder of vlak voor een band? geeft het wiel, of -1
	for i in 4:
		if w.wiel_weg[i]: continue
		var d := Vector2(q.x, q.z) - (w.wp[i] as Vector2)
		if absf(d.dot(rechts(w.fwd))) < BREED + r * .55 and absf(d.dot(w.fwd)) < .25: return i
	return -1
func botsingen(w) -> void:
	## alle vaste dingen en andere auto's
	var A := vorm(w); var p3 := Vector3(w.pos.x, .5, w.pos.y)
	for doos in wereld._dozen(p3) + wereld._dozen(p3 + Vector3(w.fwd.x, 0, w.fwd.y) * 3.5):
		if doos.end.y < .28: continue
		var c := Vector2(doos.get_center().x, doos.get_center().z); var hx: float = doos.size.x * .5; var hz: float = doos.size.z * .5
		if c.distance_squared_to(w.pos) > pow(hx + hz + 3.4, 2): continue
		var R := raak(A, {"c": c, "f": Vector2(1, 0), "r": Vector2(0, 1), "l": hx, "b": hz})
		if R.is_empty(): continue
		var rec = wereld.geparkeerd(doos)
		if rec: V.uit_parkeervak(rec); return      # geparkeerde auto wordt een echte
		if wereld.palen.has(doos) and _paal(w, doos, R): A = vorm(w); continue
		var dun := minf(hx, hz) * 2.0
		if doos.end.y < 1.4 and dun < .6:      # heg of laag hek: erdoorheen, met weerstand
			w.vel *= .965; w.gw *= .97
			if w.vel.length() > 3.0 and randf() < .2 and knal.is_valid(): knal.call(w, Vector3(R.p.x, .5, R.p.y), Vector2.ZERO, 0.0, "heg")
			continue
		if w.zacht:
			R = _omtrek(w, c, hx, hz, doos.end.y)
			if R.is_empty(): continue
		if not (maxf(hx, hz) < .45 and _houd_buiten(w, c, minf(hx, hz))): _vast(w, R, dun < .6)
		A = vorm(w)
		if w.zacht and w.zacht.actief: return
	for q in V.wagens:
		if q == w or q.f.distance_squared_to(w.f) > 90.0: continue
		var R := raak(A, vorm(q))
		if R.is_empty(): continue
		if w.zacht or q.zacht:      # gekreukte neuzen: kijk naar de echte omtrek
			for x in [w, q]:
				if not x.zacht: maak_los(x); x.zacht = Zacht.new(x)
				if not x.zacht.actief: x.zacht.wereldpunten()
			R.d = Zacht.samen(w.zacht, q.zacht, R.n, Zacht.vooraan(w.zacht, -R.n), Zacht.vooraan(q.zacht, R.n), false)
			if R.d < .004: continue
		_samen(w, q, R); A = vorm(w)
		if w.zacht and w.zacht.actief: return
func _paal(w, doos: AABB, R: Dictionary) -> bool:
	## lichte palen breken bij de voet af; de auto houdt er een deuk aan over en verliest snelheid
	var P: Dictionary = wereld.palen[doos]; var u := _snel(w, R.p); var vn := -u.dot(R.n)
	if vn < P.breek or P.L > 3.5: return false      # te zacht, of een lantaarnpaal: die loopt via het zachte lichaam
	var ri: Vector2 = (u.normalized() - R.n * .6).normalized(); wereld.val_om(doos, ri, vn); w.vel -= u.normalized() * minf(P.dv, vn * .3); var l: Vector2 = V._lokaal(w, R.p); deuk(w, Vector3(l.x, .55, l.y), Vector3(0, .0, .05 + vn * .006) if absf(l.y) > w.M.L * .7 and l.y < 0 else Vector3(-signf(l.x) * .05, 0, 0), .28); verf(w); _knal_nu(w, R.p, R.n, 1.2 + vn * .15); return true
func _in_auto(w, c: Vector2, r: float) -> Dictionary:
	## hoe diep zit een boom of dikke paal al in de auto, gemeten vanaf de kant waar hij binnenkwam
	var k := Vector2i(roundi(c.x * 4), roundi(c.y * 4)); var er := rechts(w.fwd); var ef: Vector2 = w.fwd; var W: float = w.M.W + r; var L: float = w.M.L + r; var d: Vector2 = c - w.midden(); var x: float = d.dot(er); var z: float = d.dot(ef)
	if absf(x) > W or absf(z) > L:
		if w.vastp.has(k) and absf(x) < W and absf(z) < L + 6.0 and signf(z) * w.vastp[k].y > 0.0 and w.vastp[k].y != 0.0: pass      # er in een beeld dwars doorheen geschoten: nog steeds tegenhouden
		else: w.vastp.erase(k); return {}
	if not w.vastp.has(k):
		var dx: float = (W - absf(x)) / maxf(absf(w.vel.dot(er)), .3); var dz: float = (L - absf(z)) / maxf(absf(w.vel.dot(ef)), .3); w.vastp[k] = Vector2(-signf(x), 0) if dx < dz else Vector2(0, -signf(z))
	var kant: Vector2 = w.vastp[k]; return {"n": er * kant.x + ef * kant.y, "d": W + x * kant.x if kant.x != 0 else L + z * kant.y, "mag": .50 if kant.x != 0 else .92}
func _houd_buiten(w, c: Vector2, r: float) -> bool:
	## een boom geeft niet mee: verder dan de kreukelzone komt de auto er nooit in
	var q := _in_auto(w, c, r)
	if q.is_empty() or q.d <= q.mag: return false
	w.pos += q.n * (q.d - q.mag); var vn: float = w.vel.dot(q.n)
	if vn < 0: w.vel -= q.n * vn; w.gw *= .5
	_na(w); return true
func _rem_zacht(w, o: Dictionary, dt: float) -> void:
	## tijdens de klap: is de neus op, dan loopt het motorblok tegen de stam en remt de hele auto mee
	var q := _in_auto(w, o.c, o.r)
	if q.is_empty() or q.d < .12: return
	var z = w.zacht; var vn: float = -w.vel.dot(q.n); var over: float = q.mag - q.d; var dv := 0.0
	if vn > 0: dv = vn if over <= .01 else minf(vn, vn * vn / (2.0 * over) * dt)
	var N := Vector3(q.n.x, 0, q.n.y); var sch := N * maxf(0.0, -over)
	for i in 135: z.P[i] += sch; z.V[i] += N * minf(dv, maxf(0.0, -z.V[i].dot(N)))
	w.pos += q.n * maxf(0.0, -over); w.vel += q.n * dv
func _omtrek(w, c: Vector2, hx: float, hz: float, h: float) -> Dictionary:
	var z = w.zacht; z.wereldpunten(); z.O = z.P.duplicate(); var rond := maxf(hx, hz) < .45; var pt := [c] if rond else [c + Vector2(hx, hz), c + Vector2(-hx, hz), c + Vector2(hx, -hz), c + Vector2(-hx, -hz)]
	z.tegen_vast({"rond": rond, "c": c, "hx": hx, "hz": hz, "h": h, "punten": pt, "r": maxf(hx, hz) if rond else .015}); var best := .003; var u := {}
	for i in 135:
		var d := Vector2(z.P[i].x - z.O[i].x, z.P[i].z - z.O[i].z); var l := d.length()
		if l > best: best = l; u = {"n": d / l, "d": l, "p": Vector2(z.O[i].x, z.O[i].z)}
	return u
static func _snel(w, p: Vector2) -> Vector2: var a: Vector2 = p - w.pos; return w.vel + rechts(a) * w.gw
func _vast(w, R: Dictionary, paal: bool) -> void:
	var n: Vector2 = R.n; var a: Vector2 = R.p - w.pos; var u := _snel(w, R.p); var vn := u.dot(n)
	if vn < -DREMPEL:      # hard genoeg om te vervormen: vanaf hier rekent het zachte lichaam
		w.pos -= w.vel * minf(R.d / -vn, .035); _na(w); zacht(w); _knal_nu(w, R.p, n, -vn); return
	w.pos += n * (minf(R.d, .02) if w.zacht else R.d); _na(w)
	if vn >= 0: return
	var rn: float = rechts(a).dot(n); var e := .14; var j: float = -(1 + e) * vn / (1.0 / w.massa + rn * rn / w.traag); var t := rechts(n); var vt := u.dot(t); var rt: float = rechts(a).dot(t); var jt: float = clampf(-vt / (1.0 / w.massa + rt * rt / w.traag), -.45 * j, .45 * j); var J: Vector2 = n * j + t * jt
	w.vel += J / w.massa; w.gw += (a.x * J.y - a.y * J.x) / w.traag; w.geduwd = true; tik_(w, R.p, n, j / w.massa)
func _samen(w, q, R: Dictionary) -> void:
	maak_los(q); var n: Vector2 = R.n; var ma: float = w.massa; var mb: float = q.massa; var a: Vector2 = R.p - w.pos; var b: Vector2 = R.p - q.pos; var u := _snel(w, R.p) - _snel(q, R.p); var vn := u.dot(n)
	for x in [w, q]: if not x.speler and x.bestuurd: x.geschrokken = true
	if vn < -DREMPEL:
		var tr := minf(R.d / -vn, .035); w.pos -= w.vel * tr; q.pos -= q.vel * tr; _na(w); _na(q); zacht(w); zacht(q); paren[_sleutel(w, q)] = {"a": w, "b": q, "n": n, "t": 0.0}; _knal_nu(w, R.p, n, -vn * mb / (ma + mb)); _knal_nu(q, R.p, -n, -vn * ma / (ma + mb), w != null and w.speler); return
	var d: float = minf(R.d, .02) if w.zacht or q.zacht else R.d; w.pos += n * d * mb / (ma + mb); q.pos -= n * d * ma / (ma + mb); _na(w); _na(q)
	if vn >= 0: return
	var ra: float = rechts(a).dot(n); var rb: float = rechts(b).dot(n); var e := .22; var j: float = -(1 + e) * vn / (1 / ma + 1 / mb + ra * ra / w.traag + rb * rb / q.traag); var t := rechts(n); var jt: float = clampf(-u.dot(t) * minf(ma, mb) * .4, -.4 * j, .4 * j); var J: Vector2 = n * j + t * jt
	w.vel += J / ma; q.vel -= J / mb; w.gw += (a.x * J.y - a.y * J.x) / w.traag; q.gw -= (b.x * J.y - b.y * J.x) / q.traag; tik_(w, R.p, n, j / ma)
func tik_(w, p: Vector2, n: Vector2, dv: float) -> void:
	if dv > .5 and knal.is_valid(): knal.call(w, Vector3(p.x, .6, p.y), n, dv, "auto")
func _knal_nu(w, p: Vector2, n: Vector2, dv: float, stil := false) -> void:
	w.klap = maxf(w.klap, dv)
	if knal.is_valid() and not stil: knal.call(w, Vector3(p.x, .6, p.y), n, dv, "auto")
# ------------------------------------------------------------------ het zachte lichaam
const DREMPEL := 2.2; const Zacht := preload("res://scripts/nl_zacht.gd"); const Brok := preload("res://scripts/nl_brok.gd")
var zachte: Array = []; var paren := {}; var brokken: Array = []; var sfx; var rest_t := 0.0
static func _sleutel(a, b) -> int: return mini(a.id, b.id) * 100003 + maxi(a.id, b.id)
func zacht(w) -> void:
	maak_los(w)
	if not w.zacht: w.zacht = Zacht.new(w)
	if not w.zacht.actief: w.zacht.begin(); zachte.append(w)
	else: w.zacht.t = minf(w.zacht.t, .1)
func _rondom(w) -> Array:
	var u := []
	for doos in wereld._dozen(Vector3(w.pos.x, .5, w.pos.y)) + wereld._dozen(Vector3(w.pos.x + w.vel.x * .1, .5, w.pos.y + w.vel.y * .1)):
		if doos.end.y < .28 or wereld.geparkeerd(doos): continue
		var c := Vector2(doos.get_center().x, doos.get_center().z); var hx: float = doos.size.x * .5; var hz: float = doos.size.z * .5; var dun := minf(hx, hz) * 2.0
		if absf(c.x - w.pos.x) > hx + 3.6 or absf(c.y - w.pos.y) > hz + 3.6 or (doos.end.y < 1.4 and dun < .6): continue
		if u.any(func(q): return q.c == c): continue
		var rond := maxf(hx, hz) < .45; var pt := [c] if rond else []
		if not rond:
			for i in 4: var h := c + Vector2(hx * (1 if i & 1 else -1), hz * (1 if i & 2 else -1)); if h.distance_to(w.pos) < 3.4: pt.append(h)
		u.append({"rond": rond, "c": c, "hx": hx, "hz": hz, "h": doos.end.y, "punten": pt, "r": maxf(hx, hz) if rond else .015, "doos": doos if wereld.palen.has(doos) else null, "tot": 1e9})
		if wereld.palen.has(doos):
			var P: Dictionary = wereld.palen[doos]; var sn: float = w.zacht.v0.length()
			if sn > P.breek: u[-1].tot = maxf(w.zacht.t, clampf(.30 / sn, .008, .06))      # na zo'n 30 cm indrukken breekt de voet af
	return u
func zacht_tik(dt: float) -> void:
	for b in brokken.duplicate():
		b.tik(dt)
		if b.t > 90.0 or brokken.size() > 30: brokken.erase(b); b.queue_free()
	if zachte.is_empty(): return
	# nieuwe partners: andere auto's en geparkeerde auto's die nu geraakt worden
	for w in zachte.duplicate():
		var A := vorm(w, .12)
		for doos in wereld._dozen(Vector3(w.pos.x, .5, w.pos.y)):
			var rec = wereld.geparkeerd(doos)
			if rec and not raak(A, {"c": Vector2(doos.get_center().x, doos.get_center().z), "f": Vector2(1, 0), "r": Vector2(0, 1), "l": doos.size.x * .5, "b": doos.size.z * .5}).is_empty(): V.uit_parkeervak(rec)
		for q in V.wagens:
			if q == w or paren.has(_sleutel(w, q)) or q.midden().distance_squared_to(w.pos) > 40.0: continue
			var R := raak(A, vorm(q, .12))
			if R.is_empty(): continue
			maak_los(q)
			if (_snel(w, R.p) - _snel(q, R.p)).dot(R.n) < -DREMPEL: zacht(q); paren[_sleutel(w, q)] = {"a": w, "b": q, "n": R.n, "t": 0.0}
	for w in zachte: w.zacht.vast = _rondom(w)
	for k in paren: var x: Dictionary = paren[k]; x.la = Zacht.vooraan(x.a.zacht, -x.n); x.lb = Zacht.vooraan(x.b.zacht, x.n)
	var n := clampi(ceili(dt / .0021), 1, 16); var h := dt / n
	for w in zachte: w.zacht.duw = maxf(Zacht.DUW, maxf(w.vel.length(), w.zacht.v0.length()) * h * 1.3)      # tegenduwen moet het afgelegde stukje kunnen bijhouden, anders zak je door een paal heen
	for i in n:
		for w in zachte: w.zacht.voorspel(h); w.zacht.balken(h)
		for w in zachte:
			for o in w.zacht.vast: if w.zacht.t + i * h < o.tot: w.zacht.tegen_vast(o)
		for k in paren: var x: Dictionary = paren[k]; if x.a.zacht.actief and x.b.zacht.actief: Zacht.samen(x.a.zacht, x.b.zacht, x.n, x.la, x.lb)
		for w in zachte: w.zacht.snelheden(h)
	for w in zachte:
		for o in w.zacht.vast: if o.doos != null and w.zacht.t + dt >= o.tot and wereld.palen.has(o.doos): wereld.val_om(o.doos, w.zacht.v0.normalized() if w.zacht.v0.length() > .1 else w.fwd, w.zacht.v0.length())
	for w in zachte.duplicate():
		var z = w.zacht; var oud: Vector2 = w.fwd; var op: Vector2 = w.pos; var oD: PackedVector3Array = z.D.duplicate(); z.pas()
		if not (w.pos.is_finite() and w.vel.is_finite() and w.fwd.is_finite() and z.D[0].is_finite()) or w.pos.distance_to(op) > 1.0 + 75.0 * dt:      # vangnet: nooit een auto kwijtraken
			push_warning("botsing hersteld"); w.pos = op; w.fwd = oud; w.vel = Vector2.ZERO; w.gw = 0.0; z.D = oD; z.v0 = Vector2.ZERO; _klaar(w); continue
		for o in z.vast: if o.rond and o.tot > 1e8: _rem_zacht(w, o, dt)
		z.t += dt; _na(w); w.v = w.vel.dot(w.fwd); w.gier = w.gw; w.a = clampf((w.v - w.a_v) / dt, -90, 40); w.a_v = w.v; z.demp(.10 if z.t < .15 else .35); beeld(w)
		if (z.t > .09 and z.rust < .45) or z.t > .55: _klaar(w)
	for k in paren.keys():
		paren[k].t += dt
		if not (paren[k].a.zacht.actief and paren[k].b.zacht.actief): paren.erase(k)
func _klaar(w) -> void:
	var z = w.zacht; z.actief = false; zachte.erase(w); w.a = clampf(w.a, -9, 5); w.klap = maxf(w.klap, (w.vel - z.v0).length()); gevolgen(w); beeld(w)
func gevolgen(w) -> void:
	## wat is er stuk, afgelezen uit de vervorming
	var z = w.zacht; var D: PackedVector3Array = z.D; var hard: float = (w.vel - z.v0).length()
	for i in 4:
		var u := 0.0
		if i < 2: u = maxf(0, z.gem(0 if i == 0 else 8, 0, 1, 0, 4).z * (1 if i == 0 else -1))
		else: u = maxf(0, maxf(z.gem(4, 0, 1, 0 if i == 2 else 4, 0 if i == 2 else 4).x, z.gem(5, 0, 1, 0 if i == 2 else 4, 0 if i == 2 else 4).x) if i == 2 else -minf(z.gem(4, 0, 1, 4, 4).x, z.gem(5, 0, 1, 4, 4).x))
		w.kort[i] = clampf(u, 0, .9 if i < 2 else .5)
	var diepst := 0.0
	for x in range(1, 4): diepst = maxf(diepst, D[Zacht.nr(x, 1, 0)].z)
	if diepst > .16: w.stoom = true
	w.klep = maxf(w.klep, clampf((z.gem(0, 1, 2, 1, 3).z - z.gem(2, 1, 2, 1, 3).z - .06) * .75, 0, .42)); w.motor = minf(w.motor, clampf(1.0 - maxf(0, w.kort[0] - .20) * 3.2 - maxf(0, z.gem(2, 0, 1, 1, 3).z - .05) * 3.0, 0, 1)); w.draait = w.draait and hard < 7.0      # bij een harde klap gaat de brandstof dicht
	if D[Zacht.nr(0, 1, 0)].length() > .09: w.licht_kapot[0] = true
	if D[Zacht.nr(4, 1, 0)].length() > .09: w.licht_kapot[1] = true
	# voorruit: vervorming van de stijlen
	var rk: float = (D[Zacht.nr(1, 2, 3)] - D[Zacht.nr(3, 2, 3)]).length() + (z.gem(3, 2, 2, 0, 4) - z.gem(3, 0, 0, 0, 4)).length() + z.gem(2, 1, 2, 0, 4).z * .4
	if rk > .07 or hard > 11.0:
		for i in 1 + int(rk > .12): ster(w, Vector3(randf_range(-.4, .4), w.M.gord + .24, w.M.kap + .24 * w.M.raamhel), clampf(.45 + rk * 2.0, .4, 1.1))
	var weg_ := []
	for s in 2:
		var x := 0 if s == 0 else 4; var in_ := maxf(absf(D[Zacht.nr(x, 1, 4)].x - D[Zacht.nr(x, 0, 6)].x), maxf(absf(D[Zacht.nr(x, 1, 4)].x), absf(D[Zacht.nr(x, 1, 5)].x)))
		if in_ > .09 and w.ruit[s] < .5: w.ruit[s] = 1.0; weg_.append(Vector3(-.8 + 1.6 * s, 1.1, 0))
		if in_ > .20 and randf() < .55: los_deel(w, 4 + s)
	if w.kort[1] > .20 and w.ruit[2] < .5: w.ruit[2] = 1.0; weg_.append(Vector3(0, 1.1, w.M.L - .5))
	for p in weg_: if scherven.is_valid(): scherven.call(w, p)
	# wat eraf breekt
	if w.kort[0] > .12 and randf() < .35 + w.kort[0]: los_deel(w, 2)
	if w.kort[1] > .12 and randf() < .35 + w.kort[1]: los_deel(w, 3)
	if w.kort[0] > .42 and hard > 11.0 and randf() < .6: los_deel(w, 1)
	var sch := 0.0
	for i in 4:
		var q := Auto.wielplek(w.t, i); var u: Vector3 = z.bij(q); w.wieluit[i] = u; var l := Vector2(u.x, u.z).length()
		if i < 2: sch += clampf(-u.x * .45 + u.z * .22 * (1 if i == 0 else -1), -.10, .10)
		if l > .30 and not w.wiel_weg[i] and randf() < (l - .22) * 2.5: wiel_af(w, i)
	w.scheef = clampf(sch, -.16, .16); w.sleep = 0.0
	for i in 4: w.sleep += .22 if w.wiel_weg[i] else clampf((Vector2(w.wieluit[i].x, w.wieluit[i].z).length() - .14) * 1.2, 0, .24)
	verf(w)
var scherven := Callable()
func deel_mesh(t: int, s: Array) -> ArrayMesh:
	var k := "deel%d%s" % [t, s]
	if not Auto._c.has(k):
		var m := ArrayMesh.new(); var b: ArrayMesh = _fijn(t)
		for i in s: m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.surface_get_arrays(i))
		Auto._c[k] = m
	return Auto._c[k]
static func _fijn(t: int) -> ArrayMesh:
	var k := "fijn%d" % t
	if not Auto._c.has(k): Auto._c[k] = load("res://assets/nl/deuk_%s.res" % Auto.NAAM[t])
	return Auto._c[k]
func los_deel(w, d: int) -> void:
	## een deel van de carrosserie laat los en vliegt verder met de snelheid van dat moment
	if (w.weg >> d) & 1: return
	verf(w); w.weg |= 1 << d; var M: Dictionary = w.M; var bus: bool = w.t == 2; var h: float = w.M.gord - .07
	var mid: Vector3; var maat: Vector3; var kg := 9.0; var duwen := Vector3.ZERO; var sl := [0]
	match d:
		1: mid = Vector3(0, M.gord - .06, -M.L + .55); maat = Vector3(1.30, .10, .95); kg = 16; duwen = Vector3(0, 3.2, 1.2)
		2: mid = Vector3(0, .44, -M.L + .16); maat = Vector3(1.66, .30, .32); kg = 6; duwen = Vector3(randf_range(-1.5, 1.5), 1.2, -1.6)
		3: mid = Vector3(0, .44, M.L - .14); maat = Vector3(1.66, .30, .26); kg = 6; duwen = Vector3(randf_range(-1.5, 1.5), 1.0, 1.8)
		4, 5, 6, 7:
			var s := -1.0 if d % 2 == 0 else 1.0; var z0: float = M.deur[0]; var z1: float = M.deur[1]; var z2: float = M.deur[2]; mid = Vector3(s * (M.W - .06), h, (z0 + z1) * .5 if d < 6 else (z1 + z2) * .5); maat = Vector3(.16, 1.0, z1 - z0); kg = 22; duwen = Vector3(s * 1.6, .8, 0); sl = [0, 1, 2]
		8: mid = Vector3(0, .85, M.L - .15); maat = Vector3(1.1, .6, .16); kg = 15; duwen = Vector3(0, 1.8, 1.5)
	var u: Vector3 = w.zacht.bij(mid) if w.zacht else Vector3.ZERO; var b = Brok.new(); V.add_child(b); b.sfx = sfx; b.wereld = wereld; var tf: Transform3D = w.lijf.global_transform; var vv: Vector2 = _snel(w, w.pos + rechts(w.fwd) * mid.x - w.fwd * mid.z); var q: MeshInstance3D = b.maak(deel_mesh(w.t, sl), mid + u, maat, kg, tf, Vector3(vv.x, 0, vv.y) + tf.basis * duwen, tf.basis * Vector3(randf_range(-3, 3), randf_range(-2, 2), randf_range(-3, 3)))
	for i in sl.size():
		var m: ShaderMaterial = w.mats[sl[i]].duplicate(); m.set_shader_parameter("deel", d); m.set_shader_parameter("weg", 0); m.set_shader_parameter("klep", 0.0); q.set_surface_override_material(i, m)
	q.set_instance_shader_parameter("lak", Vector4(w.kleur.r, w.kleur.g, w.kleur.b, w.t)); q.custom_aabb = AABB(Vector3(-3, -1, -4), Vector3(6, 4, 8)); brokken.append(b)
func wiel_af(w, i: int) -> void:
	w.wiel_weg[i] = true; w.wiel[i].visible = false; var b = Brok.new(); V.add_child(b); b.sfx = sfx; b.wereld = wereld; var tf: Transform3D = w.wiel[i].global_transform; var p := Auto.wielplek(w.t, i); var vv: Vector2 = _snel(w, w.pos + rechts(w.fwd) * p.x - w.fwd * p.z); var zij := rechts(w.fwd) * signf(p.x) * randf_range(1.0, 2.5); var as_: Vector3 = tf.basis.x.normalized(); var v3 := Vector3(vv.x + zij.x, 1.2, vv.y + zij.y); b.maak(Auto.wiel(0, w.t), Vector3.ZERO, Vector3(.2, .63, .63), 17.0, tf.orthonormalized(), v3, Vector3.UP.cross(v3) / w.M.R + Vector3(randf(), randf(), randf())); brokken.append(b)
func deuk(w, p: Vector3, k: Vector3, r: float) -> void:
	## op bijna dezelfde plek: de bestaande deuk wordt dieper
	for i in w.dp.size():
		if Vector3(w.dp[i].x, w.dp[i].y, w.dp[i].z).distance_to(p) < .30 and w.dk[i].length() > .02:
			var s := Vector3(w.dk[i].x, w.dk[i].y, w.dk[i].z) + k; s = s.limit_length(.95); w.dk[i] = Vector4(s.x, s.y, s.z, 0); w.dp[i].w = maxf(w.dp[i].w, r); return
	if w.dp.size() >= 12:
		var j := 0
		for i in 12: if w.dk[i].length() < w.dk[j].length(): j = i
		w.dp.remove_at(j); w.dk.remove_at(j)
	w.dp.append(Vector4(p.x, p.y, p.z, r)); w.dk.append(Vector4(k.x, k.y, k.z, 0))
func ster(w, p: Vector3, r: float) -> void:
	if w.sterren.size() < 5: w.sterren.append(Vector4(p.x, p.y, p.z, r))
	else: w.sterren[randi() % 5] = Vector4(p.x, p.y, p.z, r)
func ruitbloed(w, p: Vector3, r: float) -> void:
	if w.bloed.size() < 4: w.bloed.append(Vector4(p.x, p.y, p.z, r))
	else: w.bloed[randi() % 4] = Vector4(p.x, p.y, p.z, r)
static func verschuif(w, p: Vector3) -> Vector3:
	## waar zit dit punt van de auto na alle klappen
	var u := p
	if w.zacht: u += w.zacht.bij(p)
	for i in w.dp.size():
		var d: float = p.distance_to(Vector3(w.dp[i].x, w.dp[i].y, w.dp[i].z)) / w.dp[i].w
		if d < 1.0: u += Vector3(w.dk[i].x, w.dk[i].y, w.dk[i].z) * pow(1 - d * d, 2.0)
	return u
func verf(w) -> void:
	## schade naar het beeld: alle onderdelen krijgen hun eigen vervormbare materiaal
	if not w.romp: return
	if w.mats.is_empty():
		var lak := ShaderMaterial.new(); lak.shader = _lak2(); lak.render_priority = -1 if modus == 1 else 0; var gl := ShaderMaterial.new(); gl.shader = load("res://shaders/nl_autoruit.gdshader"); var on := _deel(Color(.022, .022, .023), .58, 0, 0); var kop := _deel(Color(.8, .82, .84), .1, .2, 0, Color(1, .96, .90), .8); w.rood = _deel(Color(.36, .010, .012), .06, 0, 3, Color(1, .035, .015), .55); var ch := _deel(Color(.72, .73, .74), .16, 1.0, 0); var bi := _deel(Color.WHITE, .75, 0, 2); w.mats = [lak, gl, on, kop, w.rood, bi, ch]; w.remn.material_override = w.rood
		w.romp.mesh = _fijn(w.t); w.hi = true; if modus == 1: schaduw_erbij(w, w.romp)
		var rl: PackedVector2Array = Zacht.stof(w.t).rl; var rz: PackedFloat32Array = Zacht.stof(w.t).rz; var leeg := PackedVector3Array(); leeg.resize(135)
		for i in 6: w.romp.set_surface_override_material(i, [lak, gl, on, ch, kop, bi][i])
		for m in w.mats + w.schaduwen: m.set_shader_parameter("rl", rl); m.set_shader_parameter("rz", rz); m.set_shader_parameter("rw", w.M.W); m.set_shader_parameter("rk", leeg); if m != lak: m.set_shader_parameter("model", float(w.t))
	var a := PackedVector4Array(w.dp); var b := PackedVector4Array(w.dk); a.resize(12); b.resize(12)
	for m in w.mats + w.schaduwen: m.set_shader_parameter("dp", a); m.set_shader_parameter("dk", b); m.set_shader_parameter("deuk_n", w.dp.size()); m.set_shader_parameter("klep", w.klep if not (w.weg >> 1) & 1 else 0.0); m.set_shader_parameter("weg", w.weg)
	var s := PackedVector4Array(w.sterren); s.resize(5); w.mats[1].set_shader_parameter("ster", s); var bb := PackedVector4Array(w.bloed); bb.resize(4); w.mats[1].set_shader_parameter("bloed", bb); var rw_ := Vector4(w.ruit[0], w.ruit[1], w.ruit[2], 0); w.mats[0].set_shader_parameter("ruitweg", rw_); w.mats[1].set_shader_parameter("ruitweg", rw_); w.mats[3].set_shader_parameter("gloed_e", 0.0 if w.licht_kapot[0] and w.licht_kapot[1] else .8); beeld(w)
func beeld(w) -> void:
	if not w.romp: return
	if w.mats.is_empty(): verf(w); return
	if w.zacht: for m in w.mats + w.schaduwen: m.set_shader_parameter("rk", w.zacht.D)
	for q in w.lijf.get_children():
		if q.has_meta("plek"):
			var p: Vector3 = q.get_meta("plek"); q.position = verschuif(w, p); q.visible = not ((w.weg >> (2 if p.z < 0 else 3)) & 1)
# Godot tekent vaste dingen eerst als diepte en daarna in kleur, met de eis dat de diepte exact gelijk is (COMPARE_OP_EQUAL). Rekent een videokaart de vervorming
# in die twee rondes een haar verschillend uit, dan valt elke pixel weg en is de auto "verdwenen". modus 1 tekent beschadigde auto's in een ronde, met eigen diepte.
# nl_schadetest.gd kijkt bij het starten welke manier op deze videokaart klopt. modus 2 = noodoplossing: geen vervorming in beeld, wel een zichtbare auto
static var modus := 0; static var _lak2s := {}; static var _deels := {}
static func _om(code: String, m: int) -> String:
	if m == 0: return code
	if m == 2: return code.replace("deuk_n>0||klep>0.||rw>0.", "false").replace("kreuk_=deukn(VERTEX,nn,soort==2?0.:.4);", "kreuk_=0.;")
	var i := code.rfind("}"); return code.substr(0, i).replace("cull_disabled", "cull_disabled, depth_draw_always") + " ALPHA=1.0; }\n"
static func _lak2(m := modus) -> Shader:
	if not _lak2s.has(m): var s := Shader.new(); s.code = _om((load("res://shaders/nl_lak.gdshader") as Shader).code.replace("shader_type spatial;", "shader_type spatial; render_mode cull_disabled;"), m); _lak2s[m] = s
	return _lak2s[m]
static var _weg_m: ShaderMaterial
static func _onzichtbaar() -> ShaderMaterial:
	if not _weg_m: _weg_m = ShaderMaterial.new(); _weg_m.shader = Shader.new(); _weg_m.shader.code = "shader_type spatial; render_mode shadows_disabled; void vertex(){ VERTEX=vec3(0.); }"
	return _weg_m
static func _deel_s(m := modus) -> Shader:
	if m == 0: return load("res://shaders/nl_deel.gdshader")
	if not _deels.has(m): var s := Shader.new(); s.code = _om((load("res://shaders/nl_deel.gdshader") as Shader).code, m); _deels[m] = s
	return _deels[m]
func schaduw_erbij(w, bij: MeshInstance3D) -> void:
	## in modus 1 geeft de auto zelf geen schaduw; dit onzichtbare lijf met dezelfde vervorming doet dat
	var q := MeshInstance3D.new(); q.mesh = deel_mesh(w.t, [0]); q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; q.custom_aabb = AABB(Vector3(-3, -1, -4), Vector3(6, 4, 8)); bij.add_child(q); var m := ShaderMaterial.new(); m.shader = _lak2(0); q.set_surface_override_material(0, m); q.set_instance_shader_parameter("lak", Vector4(.3, .3, .3, w.t)); w.schaduwen.append(m)
static func _deel(k: Color, r: float, m: float, s: int, g := Color.BLACK, e := 0.0) -> ShaderMaterial:
	var x := ShaderMaterial.new(); x.shader = _deel_s(); x.render_priority = -1 if modus == 1 else 0; x.set_shader_parameter("kleur", k); x.set_shader_parameter("ruw", r); x.set_shader_parameter("metaal", m); x.set_shader_parameter("soort", s); x.set_shader_parameter("gloed", g); x.set_shader_parameter("gloed_e", e); return x
# ------------------------------------------------------------------ een lichaamspunt tegen de vorm van een auto
static func punt(w, p: Vector3, r: float) -> Dictionary:
	## p in wereld (y vanaf de weg). Geeft de duwrichting, diepte en het geraakte vlak. Vorm = zijaanzicht van de auto, uitgetrokken over de breedte
	var q: Vector2 = Vector2(p.x, p.z) - w.pos; var x: float = q.dot(rechts(w.fwd)); var z: float = -q.dot(w.fwd); var y: float = p.y - w.y; var W: float = w.M.W - maxf(0.0, y - .95) * (.30 if w.t != 2 else .08)
	if absf(x) > W + r or z < -w.M.L - r or z > w.M.L + r or y > w.M.h + r: return {}
	var P: Array = Auto.PROF[w.t]; var bi := false; var best := 1e9; var nn := Vector2.ZERO; var vl := 0; var nb := P.size()
	for i in nb:
		var a: Vector2 = P[i]; var b: Vector2 = P[(i + 1) % nb]
		if (a.y > y) != (b.y > y) and z < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x: bi = not bi
		if i == nb - 1: continue      # onderkant
		var ab := b - a; var t := clampf((Vector2(z, y) - a).dot(ab) / ab.length_squared(), 0, 1); var d := Vector2(z, y).distance_to(a + ab * t)
		if d < best: best = d; nn = Vector2(-ab.y, ab.x).normalized(); vl = i
	var diep := best + r if bi else r - best
	if diep <= 0: return {}
	var zij := W + r - absf(x); var n := Vector3.ZERO
	if zij < diep and zij > 0:
		var s := signf(x); var rr := rechts(w.fwd); return {"n": Vector3(rr.x * s, 0, rr.y * s), "d": zij, "vlak": "zij", "l": Vector3(x, y, z)}
	n = Vector3(-w.fwd.x * nn.x, nn.y, -w.fwd.y * nn.x); var y0: float = (P[vl].y + P[(vl + 1) % nb].y) * .5; var z0: float = (P[vl].x + P[(vl + 1) % nb].x) * .5
	var naam := "bumper" if z0 < -w.M.L + .25 and y0 < .72 else ("kaprand" if z0 < -w.M.L + .5 and w.t != 2 else ("motorkap" if z0 < w.M.voor + .35 else ("voorruit" if z0 < -.15 else ("dak" if y0 > 1.25 else "achterkant")))); return {"n": n, "d": diep, "vlak": naam, "l": Vector3(x, y, z)}
func vergeet(w) -> void:
	zachte.erase(w)
	for k in paren.keys(): if paren[k].a == w or paren[k].b == w: paren.erase(k)
