extends RefCounted
## Bolle, Iesselmuden en Kampfen: een stad met bochten, hoogte, een stergracht en hofjes. Het stratenplan wordt buiten het spel gemaakt (bolle.dat);
## hier wordt het per vak van 60 x 120 meter opgebouwd, met dezelfde bouwstenen als de oude wijk. De stad ligt zes kilometer naar het oosten.
const Bw := preload("res://scripts/nl_bouw.gd"); const BB := preload("res://scripts/nl_borden_b.gd"); const PAD := "res://assets/bolle/bolle.res.dat"; const OX := 6000.0; const GRENS_X := 4500.0; const KN := 100000
const MAT := ["asfalt", "keper", "elleboog", "parkeer", "betonlicht", "gras", "fietspad", "tegel", "terras", "aarde", "wit", "water", "beton", "steenkade"]
const SOORT := ["pand", "huis70", "huis30", "huisnieuw", "loods", "portiek", "kerk", "poort", "station", "museum", "bus", "muurtoren", "klok", "dorpskerk", "brugtoren", "poort2", "kas"]
const VAST := {"kerk": Vector4(.30, .17, .12, .5), "poort": Vector4(.34, .20, .14, .3), "station": Vector4(.42, .33, .22, .4), "museum": Vector4(.5, .5, .5, .1), "bus": Vector4(.33, .19, .13, .6), "muurtoren": Vector4(.30, .18, .14, .2), "klok": Vector4(.40, .29, .19, .3), "dorpskerk": Vector4(.34, .18, .13, .8), "brugtoren": Vector4(.5, .5, .5, 0), "poort2": Vector4(.36, .21, .15, .7)}
static var B = null      # de geladen stad, of niets
static func in_(x: float) -> bool: return x > GRENS_X
static func laad():
	if B == null: B = load("res://scripts/nl_bolle.gd").new(); B._lees()
	return B
var net := {}; var obj := {}; var idx := {}; var grond := PackedByteArray(); var hx := PackedFloat32Array(); var hv: Array = []; var ras := PackedByteArray(); var rv: Array = []; var og := {}; var gr: Array = []; var klok := 0.0; var namen: Array = []
func _lees() -> void:
	var f := FileAccess.open(PAD, FileAccess.READ); var d: Array = []
	for i in 4: var n := f.get_32(); var m := f.get_32(); d.append(f.get_buffer(m).decompress(n, FileAccess.COMPRESSION_BROTLI))
	var j: Dictionary = JSON.parse_string((d[0] as PackedByteArray).get_string_from_utf8()); net = j.net; obj = j.obj; idx = j.idx; hv = j.hoog; rv = j.ras; grond = d[3]; ras = d[2]; gr = net.grens
	var b: PackedByteArray = d[1]; hx.resize(b.size() / 2); for i in hx.size(): hx[i] = b.decode_s16(i * 2) * .001
	for q in net.get("muur", []):
		var ks := "%d,%d" % [roundi(((q[0] + q[2]) * .5 + OX) / 60.0), roundi((q[1] + q[3]) * .5 / 120.0)]
		if not obj.has(ks): obj[ks] = {}
		if not obj[ks].has("w"): obj[ks]["w"] = []
		obj[ks].w.append(q)
	for k in obj:      # de stadspoort: links en rechts van de doorgang dicht
		for q in obj[k].get("h", []):
			if int(q[0]) in [7, 15]:
				if not obj[k].has("o"): obj[k]["o"] = []
				var pm := 6.75 if int(q[0]) == 7 else 7.15; for s in [-pm, pm]: obj[k].o.append([q[2] + cos(q[5]) * s, q[3] - sin(q[5]) * s, cos(q[5]), -sin(q[5]), 2.75 if int(q[0]) == 7 else 3.4, 4.7, q[4] - 1.5, q[4] + 18.0])
	for k in obj: for o in obj[k].get("o", []): _obb(o[0], o[1], o[2], o[3], o[4], o[5], -5.0, o[7], 0)      # muren lopen door tot onder de grond: niet elke vraag kent de hoogte van de terp
	for k in obj:
		for s in obj[k].get("s", []): _streep(s, .05, 1.85, 1)
		for s in obj[k].get("w", []): _streep(s, .58, 4.0, 0)
		for s in obj[k].get("k", []): _streep(s, .06, 1.05, 2)
		for s in obj[k].get("g", []): _streep(s, .22, .95, 3)
	for x in [[gr[0], -1.0, 0.0], [gr[2], 1.0, 0.0]]: _obb(x[0] + x[1] * 3.0, (gr[1] + gr[3]) * .5, 0.0, 1.0, (gr[3] - gr[1]) * .5, 3.5, -5.0, 9.0, 4)
	for x in [[gr[1], -1.0], [gr[3], 1.0]]: _obb((gr[0] + gr[2]) * .5, x[0] + x[1] * 3.0, 1.0, 0.0, (gr[2] - gr[0]) * .5, 3.5, -5.0, 9.0, 4)
	for e in net.E: if e.n != "" and not namen.has(e.n): namen.append(e.n)
	_net_klaar()
# ------------------------------------------------------------------ hoogte en ondergrond
func land(x: float, z: float) -> float:
	var u := clampf((x - hv[0]) / hv[2], 0, hv[3] - 1.001); var v := clampf((z - hv[1]) / hv[2], 0, hv[4] - 1.001); var i := int(u); var j := int(v); var a := u - i; var b := v - j; var n: int = int(hv[4]); var q := i * n + j
	return lerpf(lerpf(hx[q], hx[q + n], a), lerpf(hx[q + 1], hx[q + n + 1], a), b)
func onder(x: float, z: float) -> int:
	## 0 plein, 1 rijweg, 2 water, 4 stoep, 5 gras
	var u := int((x - rv[0]) / rv[2]); var v := int((z - rv[1]) / rv[2]); if u < 0 or v < 0 or u >= int(rv[3]) or v >= int(rv[4]): return 5
	return ras[v * int(rv[3]) + u]
static func h(p: Vector3) -> float:
	var b = B if B != null else laad(); var x := p.x - OX; var o: int = b.onder(x, p.z); if o == 2: return -1.75
	return b.land(x, p.z) + (-.07 if o == 1 else 0.0)
# ------------------------------------------------------------------ schuine muren
const C := 8.0
func _obb(x: float, z: float, ux: float, uz: float, a: float, b: float, y0: float, y1: float, wat: int) -> void:
	var o := [Vector2(x + OX, z), Vector2(ux, uz), a, b, y0, y1, wat]; var rx: float = absf(ux) * a + absf(uz) * b + 1.2; var rz: float = absf(uz) * a + absf(ux) * b + 1.2
	for i in range(floori((x + OX - rx) / C), floori((x + OX + rx) / C) + 1):
		for j in range(floori((z - rz) / C), floori((z + rz) / C) + 1): 
			var k := Vector2i(i, j)
			if og.has(k): og[k].append(o)
			else: og[k] = [o]
func _streep(s: Array, dik: float, hoog: float, wat: int) -> void:
	var a := Vector2(s[0], s[1]); var b := Vector2(s[2], s[3]); var d := b - a; var L := d.length(); if L < .05: return
	d /= L; var m := (a + b) * .5; var y := land(m.x, m.y); _obb(m.x, m.y, d.x, d.y, L * .5, dik, -5.0, y + hoog, wat)
func bij(p: Vector2) -> Array: return og.get(Vector2i(floori(p.x / C), floori(p.y / C)), [])
static func duw_een(o: Array, p: Vector3, r: float) -> Vector3:
	## uit een gedraaide rechthoek duwen: [midden, as, halve lengte, halve breedte]
	var u: Vector2 = o[1]; var d: Vector2 = Vector2(p.x, p.z) - o[0]; var a: float = d.dot(u); var b: float = d.dot(Vector2(-u.y, u.x)); var A: float = o[2]; var D: float = o[3]
	if absf(a) >= A + r or absf(b) >= D + r: return p
	if absf(a) <= A and absf(b) <= D:
		if A - absf(a) < D - absf(b): a = (A + r) * (1.0 if a >= 0 else -1.0)
		else: b = (D + r) * (1.0 if b >= 0 else -1.0)
	else:
		var ca := clampf(a, -A, A); var cb := clampf(b, -D, D); var e := Vector2(a - ca, b - cb); var l := e.length(); if l >= r or l < .0001: return p
		e *= r / l; a = ca + e.x; b = cb + e.y
	var q: Vector2 = o[0] + u * a + Vector2(-u.y, u.x) * b; return Vector3(q.x, p.y, q.y)
func duw(p: Vector3, r: float) -> Vector3:
	for ronde in 2:
		var was := p
		for o in bij(Vector2(p.x, p.z)):
			if p.y > o[5] or p.y + 1.0 < o[4]: continue
			p = duw_een(o, p, r)
		if p == was: break
	return _kant(p) if r > .15 else p      # de camera mag wel boven het water hangen
func _nat(x: float, z: float) -> float:
	## hoeveel water er rond dit punt is, vloeiend van 0 naar 1, zodat je langs de kade glijdt
	var u: float = (x - rv[0]) / rv[2] - .5; var v: float = (z - rv[1]) / rv[2] - .5; var i := floori(u); var j := floori(v); var a := u - i; var b := v - j; var br: int = int(rv[3]); if i < 1 or j < 1 or i > br - 3 or j > int(rv[4]) - 3: return 0.0
	var s := 0.0
	for y in range(-1, 3):
		var wy: float = [1.0 - b, 1.0, 1.0, b][y + 1]; var q := (j + y) * br + i
		for k in range(-1, 3): if ras[q + k] == 2: s += wy * [1.0 - a, 1.0, 1.0, a][k + 1]
	return s / 9.0
func _kant(p: Vector3) -> Vector3:
	## te voet kom je de gracht niet in
	var x := p.x - OX; if onder(x - .6, p.z - .6) != 2 and onder(x + .6, p.z - .6) != 2 and onder(x - .6, p.z + .6) != 2 and onder(x + .6, p.z + .6) != 2: return p
	for i in 5:
		var w := _nat(p.x - OX, p.z); if w < .36: return p
		var g := Vector2(_nat(p.x - OX + .1, p.z) - _nat(p.x - OX - .1, p.z), _nat(p.x - OX, p.z + .1) - _nat(p.x - OX, p.z - .1)) * 5.0; var l := g.length_squared(); if l < .01: break
		g *= minf((w - .35) / l, .8 / sqrt(l)); p.x -= g.x; p.z -= g.y
	if _nat(p.x - OX, p.z) < .4: return p
	for r in [1.0, 2.0, 3.5, 5.5, 8.0, 11.0, 15.0, 20.0, 28.0]:      # midden in het water, dan naar de dichtste kant
		for i in 16: var q: Vector2 = Vector2.from_angle(TAU * i / 16.0) * r; if _nat(p.x - OX + q.x, p.z + q.y) < .01: return Vector3(p.x + q.x, p.y, p.z + q.y)
	return p
func zicht(a: Vector3, c: Vector3) -> bool:
	## staat er geen huis tussen?
	var p := Vector2(a.x, a.z); var q := Vector2(c.x, c.z); var L := p.distance_to(q); var n := int(L / (C * .7)) + 1; var gezien := {}
	for i in n + 1:
		for o in bij(p.lerp(q, float(i) / n)):
			if o[6] != 0 or gezien.has(o): continue
			gezien[o] = 1; if _snijdt(o, p, q) >= 0.0: return false
	return true
static func _snijdt(o: Array, p: Vector2, q: Vector2) -> float:
	## waar op de lijn (0..1) hij het blok raakt, of -1
	var u: Vector2 = o[1]; var w := Vector2(-u.y, u.x); var a := Vector2((p - o[0]).dot(u), (p - o[0]).dot(w)); var d := Vector2((q - p).dot(u), (q - p).dot(w)); var t0 := 0.0; var t1 := 1.0
	for i in 2:
		var m: float = o[2 + i]
		if absf(d[i]) < .00001:
			if absf(a[i]) > m: return -1.0
		else:
			var x: float = (-m - a[i]) / d[i]; var y: float = (m - a[i]) / d[i]; t0 = maxf(t0, minf(x, y)); t1 = minf(t1, maxf(x, y)); if t0 > t1: return -1.0
	return t0
func straal(a: Vector3, b: Vector3) -> float:
	var p := Vector2(a.x, a.z); var q := Vector2(b.x, b.z); var f := 1.0; var n := int(p.distance_to(q) / (C * .7)) + 1
	for i in n + 1:
		for o in bij(p.lerp(q, float(i) / n)): var t := _snijdt([o[0], o[1], o[2] + .16, o[3] + .16], p, q); if t >= 0.0 and t < f: var y := lerpf(a.y, b.y, t); if y < o[5] and y > o[4]: f = t
	return f
# ------------------------------------------------------------------ een vak bouwen
func heeft(k: Vector2i) -> bool: return idx.has("%d,%d" % [k.x, k.y])
func vak(w, k: Vector2i, v: Dictionary) -> void:
	var s := "%d,%d" % [k.x, k.y]; if not idx.has(s): return
	BB.start(w, namen); w.rij.append([k, _grond.bind(w, k, v, s)]); var o: Dictionary = obj.get(s, {})
	w.rij.append([k, _huizen.bind(w, k, v, o)]); w.rij.append([k, _spul.bind(w, k, v, o)]); w.rij.append([k, w._mm_klaar.bind(k, v)])
func _grond(w, k: Vector2i, v: Dictionary, s: String) -> void:
	var p: int = int(idx[s][0]); var n := grond.decode_u16(p); p += 2; var me := ArrayMesh.new(); var i0 := 0
	for q in n:
		if await w._adem(v): return
		var m: String = MAT[grond.decode_u16(p)]; var nv := grond.decode_u32(p + 2); var ni := grond.decode_u32(p + 6); p += 10; var V := PackedVector3Array(); V.resize(nv); var N := PackedVector3Array(); N.resize(nv); var U := PackedVector2Array(); U.resize(nv); var T := PackedFloat32Array(); T.resize(nv * 4); var pn := p + nv * 6
		for i in nv:
			var a := p + i * 6; V[i] = Vector3(grond.decode_s16(a) * .002, grond.decode_s16(a + 2) * .001, grond.decode_s16(a + 4) * .002); a = pn + i * 3; N[i] = Vector3(grond.decode_s8(a), grond.decode_s8(a + 1), grond.decode_s8(a + 2)).normalized(); U[i] = Vector2(.5, .5); T[i * 4] = 1.0; T[i * 4 + 3] = 1.0
			if i % 700 == 699 and await w._adem(v): return
		p = pn + nv * 3; var I := PackedInt32Array(); var groot := nv >= 65536; var stap := 4 if groot else 2
		I.resize(ni); for i in range(0, ni, 3): I[i] = grond.decode_u32(p + i * 4) if groot else grond.decode_u16(p + i * 2); I[i + 1] = grond.decode_u32(p + i * 4 + 4) if groot else grond.decode_u16(p + i * 2 + 2); I[i + 2] = grond.decode_u32(p + i * 4 + 8) if groot else grond.decode_u16(p + i * 2 + 4)
		p += ni * stap; if nv == 0 or ni == 0: continue
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[0] = V; ar[1] = N; ar[Mesh.ARRAY_TEX_UV] = U; ar[Mesh.ARRAY_TEX_UV2] = U; ar[Mesh.ARRAY_TANGENT] = T; ar[Mesh.ARRAY_INDEX] = I; me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); me.surface_set_material(i0, Bw.mat(m)); i0 += 1
	if await w._adem(v): return
	var gm = w._i(v.n, me, Vector3.ZERO, 0); gm.name = "grond"; gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
const KLP := [Color(.33, .150, .095), Color(.25, .12, .085), Color(.36, .29, .20), Color(.44, .40, .33), Color(.20, .13, .11), Color(.44, .20, .13), Color(.50, .47, .41), Color(.36, .25, .17)]
func _huizen(w, k: Vector2i, v: Dictionary, o: Dictionary) -> void:
	var m := Vector3(k.x * 60.0 - OX, 0, k.y * 120.0); v["c"] = []
	for q in o.get("h", []):
		if await w._adem(v): return
		var s: String = SOORT[int(q[0])]; var i := int(q[1]); var p := Vector3(q[2], q[4], q[3]) - m; var yaw: float = q[5]; var kl := int(q[6]); var r := RandomNumberGenerator.new(); r.seed = kl * 31 + i; var rs := RandomNumberGenerator.new(); rs.seed = kl
		match s:
			"huis70", "huis30", "huisnieuw":
				var W_ = w.get_script(); var st: Color = {"huis70": W_.STEEN, "huis30": W_.STEEN30, "huisnieuw": W_.STEENN}[s][rs.randi() % (6 if s == "huis70" else 3)]; var pn: Color = {"huis70": W_.PAN[rs.randi() % 3], "huis30": W_.PAN[3 if rs.randf() < .7 else 1], "huisnieuw": W_.PAN[2]}[s]; var de: Color = W_.DEUR[r.randi() % W_.DEUR.size()]
				w._z(v, "%s:%d" % [s, r.randi() % 4], p, yaw, {"steen": Vector4(st.r, st.g, st.b, rs.randf()), "verf_i": w._kl(de), "ruit_i": Vector4(r.randf(), 0, 0, 0), "pan_i": w._kl(pn)})
				if r.randf() < .45: var f := Basis(Vector3.UP, yaw); w._z(v, "kliko", _op(p + f * Vector3(1.2 + r.randf() * .4, 0, .55), m), yaw + r.randf_range(-.12, .12), {"verf_i": w._kl([Color(.13, .135, .14), Color(.045, .17, .07), Color(.035, .11, .28)][r.randi() % 3])}, 70.0)
			"pand":
				var st: Color = KLP[r.randi() % KLP.size()]; var W_ = w.get_script(); var de: Color = W_.DEUR[r.randi() % W_.DEUR.size()]; var br: float = q[8]; var vr := r.randi() % 6
				var x = w._z(v, "pand%d:%d" % [roundi(br * 10.0), vr], p, yaw, {"steen": Vector4(st.r, st.g, st.b, r.randf()), "verf_i": w._kl(de), "ruit_i": Vector4(r.randf(), 0, 0, 0), "pan_i": w._kl(W_.PAN[[0, 1, 3, 1][r.randi() % 4]])}); x.visibility_range_end = 0.0
				if vr in [1, 2, 4]: w._bordje(v, BB.winkel(r.randi()), p + Basis(Vector3.UP, yaw) * Vector3(br * .5, 3.39, .148), yaw, Vector2(minf(br - .6, 4.16), .52), false, 120.0, BB.mat)
			"loods": var c: Color = [Color(.42, .44, .45), Color(.16, .24, .33), Color(.55, .54, .50), Color(.25, .30, .27)][r.randi() % 4]; w._z(v, "loods", p, yaw, {"steen": Vector4(.28, .20, .16, .2), "verf_i": w._kl(c), "ruit_i": Vector4(r.randf(), 0, 0, 0)}); w._bordje(v, w.Borden.vak("winkel", 6 + r.randi() % 2), p + Basis(Vector3.UP, yaw) * Vector3(12, 5.55, .14), yaw, Vector2(6.6, .82), true, 160.0)
			"portiek": var st: Color = w.STEEN[[2, 4, 0, 1][rs.randi() % 4]]; var pl: Color = [Color(.20, .28, .32), Color(.52, .40, .20), Color(.60, .59, .55)][rs.randi() % 3]; w._z(v, "portiek:%d" % (r.randi() % 3), p, yaw, {"steen": Vector4(st.r, st.g, st.b, .6), "verf_i": w._kl(pl), "ruit_i": Vector4(r.randf(), 0, 0, 0)})
			"kas": w._z(v, "kas:%d" % (kl % 3), p, yaw, {}, 420.0)
			_: pass      # kerk, poort en station staan er altijd, zie bakens()
	for q in o.get("o", []): _blok(w, v, q[0], q[1], q[2], q[3], q[4], q[5], q[7])
	for q in o.get("s", []): _blok_lijn(w, v, q, .05, 1.85)
	for q in o.get("k", []): _blok_lijn(w, v, q, .12, 1.05)
	for q in o.get("w", []): _blok_lijn(w, v, q, .58, 4.0)
	for q in o.get("g", []): _blok_lijn(w, v, q, .22, .95)
	w.raster.clear(); w.raster_b.clear()
func _op(p: Vector3, m: Vector3) -> Vector3: p.y = land(p.x + m.x, p.z + m.z); return p
func _blok(w, v: Dictionary, x: float, z: float, ux: float, uz: float, a: float, b: float, y1: float) -> void:
	## voor auto's: een doos om het schuine ding heen, met in wereld.schuin hoe het echt staat
	var rx: float = absf(ux) * a + absf(uz) * b; var rz: float = absf(uz) * a + absf(ux) * b; var d := AABB(Vector3(x + OX - rx, -5.0, z - rz), Vector3(rx * 2.0, y1 + 5.0, rz * 2.0)); v.c.append(d); w.schuin[d] = [Vector2(x + OX, z), Vector2(ux, uz), a, b]
func _blok_lijn(w, v: Dictionary, s: Array, dik: float, hoog: float) -> void:
	var a := Vector2(s[0], s[1]); var d := Vector2(s[2], s[3]) - a; var L := d.length(); if L < .05: return
	d /= L; var m := a + d * L * .5; _blok(w, v, m.x, m.y, d.x, d.y, L * .5, dik, land(m.x, m.y) + hoog)
func _spul(w, k: Vector2i, v: Dictionary, o: Dictionary) -> void:
	var m := Vector3(k.x * 60.0 - OX, 0, k.y * 120.0); var q = w._rng(k, 5)
	for a in o.get("l", []):
		if await w._adem(v): return
		w._lamp(v, _op(Vector3(a[0], 0, a[1]) - m, m), a[3] > .5, a[2])
	for a in o.get("b", []):
		if await w._adem(v): return
		w._boompje(v, _op(Vector3(a[0], 0, a[1]) - m, m) - Vector3(0, .05, 0), q, a[2])
	for a in o.get("a", []):
		if await w._adem(v): return
		var p := Vector3(a[0], 0, a[1]) - m; p.y = land(a[0], a[1]) - .07; w._auto(v, p, a[2], q)
	for a in o.get("n", []):
		var p := _op(Vector3(a[0], 0, a[1]) - m, m); w._z(v, "paal", p, a[2]); var bv: Rect2 = BB.straat(a[3]); var f := Basis(Vector3.UP, a[2])
		for e in [1.0, -1.0]: w._bordje(v, bv, p + Vector3(0, 2.62, 0) + f * Vector3(0, 0, .04 * e), a[2] + (0.0 if e > 0 else PI), Vector2(1.04, .13), false, 70.0, BB.mat)
	_randen(w, k, v, m)
	for a in o.get("s", []): _rij(w, v, a, m, "schutting", 1.84)
	for a in o.get("g", []): _rij(w, v, a, m, ["heg:0", "beuk:0", "heg:2"][int(a[4])], .5)
	if await w._adem(v): return
	if o.has("k"): _leuning(w, v, o.k, m)
	if await w._adem(v): return
	for i in 1500:      # gras, waar gras ligt
		var x: float = q.randf_range(-30, 30); var z: float = q.randf_range(-60, 60)
		if onder(x + m.x, z + m.z) == 5: w._mm(v, "gras:%d" % (i % 3), Transform3D(Basis(Vector3.UP, q.randf() * TAU).scaled(Vector3.ONE * q.randf_range(.8, 1.5)), Vector3(x, land(x + m.x, z + m.z) + .01, z)))
		if i % 300 == 299 and await w._adem(v): return
	if await w._adem(v): return
	_spoor(w, k, v, m)
func _randen(w, k: Vector2i, v: Dictionary, m: Vector3) -> void:
	## plaatsnaamborden, wegwijzers en de stadsmuur
	for q in net.get("wijzer", []):      # wegwijzers naar Bolle, Kampfen en Iesselmuden
		if roundi((q[0] + OX) / 60.0) != k.x or roundi(q[1] / 120.0) != k.y: continue
		var p := _op(Vector3(q[0], 0, q[1]) - m, m); var b = Bw.Bouw.new(); b.rond("staal", p, p + Vector3(0, 3.25, 0), .045, .045, 10); b.doos("beton", p + Vector3(0, .05, 0), Vector3(.35, .14, .35)); w._i(v.n, b.klaar(), Vector3.ZERO, 0, {}, 170.0); var y := 3.05
		for x in q[2]: var f := Basis(Vector3.UP, x[1]); var c := p + Vector3(0, y, 0) + f.x * .92; w._bordje(v, BB.wijzer(int(x[0]), false), c + f.z * .05, x[1], Vector2(1.95, .244), false, 170.0, BB.mat); w._bordje(v, BB.wijzer(int(x[0]), true), c - f.z * .05, x[1] + PI, Vector2(1.95, .244), false, 170.0, BB.mat); y -= .28
		w._dicht(v, p - Vector3(.06, 0, .06), p + Vector3(.06, 3, .06))
	var mu = null      # de resten van de stadsmuur
	for q in net.get("muur", []):
		if roundi(((q[0] + q[2]) * .5 + OX) / 60.0) != k.x or roundi((q[1] + q[3]) * .5 / 120.0) != k.y: continue
		if mu == null: mu = Bw.Bouw.new()
		var a := _op(Vector3(q[0], 0, q[1]) - m, m); var c := _op(Vector3(q[2], 0, q[3]) - m, m); var y := minf(a.y, c.y); a.y = y; c.y = y; var d := c - a; var L := d.length(); d /= L; var f := Basis(d, Vector3.UP, d.cross(Vector3.UP)); var hg := 4.6 - 1.7 * absf(sin(q[0] * .37)); mu.doos("steen", (a + c) * .5 + Vector3(0, hg * .5 - .8, 0), Vector3(L + .12, hg + 1.6, 1.15), f); mu.doos("betonlicht", (a + c) * .5 + Vector3(0, hg + .05, 0), Vector3(L + .16, .12, 1.3), f)
		if hg > 4.0: for i in 5: mu.doos("steen", a + d * L * (i + .5) / 5.0 + Vector3(0, hg + .5, 0) + f.z * .35, Vector3(L * .11, .9, .4), f)
	if mu: w._i(v.n, mu.klaar(), Vector3.ZERO, 0, {"steen": Vector4(.29, .17, .13, .4)})
	for q in net.get("kom", []): if roundi((q[0] + OX) / 60.0) == k.x and roundi(q[1] / 120.0) == k.y: w._kom(v, _op(Vector3(q[0], 0, q[1]) - m, m), q[2], q[3], q[4])
func _rij(w, v: Dictionary, s: Array, m: Vector3, n: String, maat: float) -> void:
	var a := Vector3(s[0], 0, s[1]) - m; var b := Vector3(s[2], 0, s[3]) - m; var L := a.distance_to(b); var c := maxi(1, int(round(L / maat))); var d := (b - a) / L
	for i in c: var p := _op(a + d * L * i / c, m); w._mm(v, n, Transform3D(Basis(d * (L / c / maat), Vector3.UP, d.cross(Vector3.UP)), p))
func _leuning(w, v: Dictionary, l: Array, m: Vector3) -> void:
	var b = Bw.Bouw.new()
	for s in l:
		var a := _op(Vector3(s[0], 0, s[1]) - m, m); var c := _op(Vector3(s[2], 0, s[3]) - m, m); var d := c - a; var L := d.length(); if L < .05: continue
		b.doos("steen", (a + c) * .5 + Vector3(0, .42, 0), Vector3(L + .10, .84, .24), Basis(d / L, Vector3.UP, (d / L).cross(Vector3.UP).normalized())); b.doos("betonlicht", (a + c) * .5 + Vector3(0, .89, 0), Vector3(L + .14, .10, .36), Basis(d / L, Vector3.UP, (d / L).cross(Vector3.UP).normalized()))
	w._i(v.n, b.klaar(), Vector3.ZERO, 0, {"steen": Vector4(.30, .17, .12, .3)})
func _spoor(w, k: Vector2i, v: Dictionary, m: Vector3) -> void:
	## rails op de dijk, en een betonnen viaduct waar een weg eronderdoor gaat
	var sp: Array = net.spoor; var b = null; const Y := 4.25
	for i in sp.size() - 1:
		var c := Vector2((sp[i][0] + sp[i + 1][0]) * .5, (sp[i][1] + sp[i + 1][1]) * .5); if roundi((c.x + OX) / 60.0) != k.x or roundi(c.y / 120.0) != k.y: continue
		if b == null: b = Bw.Bouw.new()
		var a := Vector3(sp[i][0], Y, sp[i][1]) - m; var e := Vector3(sp[i + 1][0], Y, sp[i + 1][1]) - m; var d := (e - a); var L := d.length(); d /= L; var z := d.cross(Vector3.UP).normalized(); var bs := Basis(d, Vector3.UP, z); var mid := (a + e) * .5; var open_ := land(c.x, c.y) < 3.7
		b.doos("beton", mid + Vector3(0, -.12, 0), Vector3(L + .02, .28, 4.6), bs)
		if open_:
			b.doos("beton", mid + Vector3(0, -.55, 0), Vector3(L + .02, .75, 5.4), bs)
			for s in [-1.0, 1.0]: b.doos("betonlicht", mid + z * s * 2.65 + Vector3(0, .35, 0), Vector3(L + .02, .9, .16), bs)
		for s in [-1.0, 1.0]: b.doos("staal", mid + z * s * .75 + Vector3(0, .13, 0), Vector3(L + .02, .14, .07), bs)
		for j in 3: b.doos("betonlicht", a + d * L * (j + .5) / 3.0 + Vector3(0, .03, 0), Vector3(.24, .08, 2.5), bs)
	for g in net.gat:
		if roundi((g[0] + OX) / 60.0) != k.x or roundi(g[1] / 120.0) != k.y: continue
		pass
	if b: w._i(v.n, b.klaar(), Vector3.ZERO, 0)
# ------------------------------------------------------------------ uit de verte
func ver(k: Vector2i, Verte) -> Dictionary:
	var d := {}; var o: Dictionary = obj.get("%d,%d" % [k.x, k.y], {}); if o.is_empty(): return d
	for q in o.get("h", []):
		if int(q[1]) != 0 and int(q[0]) != 0: continue
		var s := int(q[0]); var p := Vector3(q[2] + OX, q[4], q[3]); var yaw: float = q[5]; var r := RandomNumberGenerator.new(); r.seed = int(q[6])
		var n := 1
		if s in [1, 2, 3, 5, 4]: for x in o.h: if x[6] == q[6] and x[0] == q[0] and x[5] == q[5]: n = maxi(n, int(x[1]) + 1)
		var br: float = q[8] * n if q.size() > 8 else 12.0; var hg: float = [1.45, 1.0, .96, 1.04, 1.0, 1.45][mini(s, 5)]; var dp: float = [10.5, 8.8, 8.6, 10.0, 14.0, 9.7][mini(s, 5)]; var X := Basis(Vector3.UP, yaw) * Vector3.RIGHT; var st: Color = KLP[r.randi() % KLP.size()] if s == 0 else [Color(.33, .2, .14), Color(.36, .255, .165), Color(.28, .15, .10)][r.randi() % 3]
		if s == 16: Verte._in(d, "loods", p + X * 32.0, yaw + PI * .5, Vector3(1.4, .5, 1.3), Color(.44, .50, .50), Color(.45, .5, .5, r.randf())); continue
		if s >= 6: continue
		if s == 4: Verte._in(d, "loods", p + X * br, yaw + PI * .5, Vector3(1, 1, br / 24.0), Color(.40, .42, .44), Color(.2, .2, .2, r.randf())); continue
		Verte._in(d, "rij", p, yaw + PI * .5, Vector3(dp / 9.0, hg, br / 43.2), Color(st.r, st.g, st.b, 1.0), Color(.12, .10, .095, r.randf()))
	for q in o.get("b", []): Verte._in(d, "boom", Vector3(q[0] + OX, land(q[0], q[1]), q[1]), q[0], Vector3.ONE * q[2] * 1.15, Color.WHITE, Color(0, 0, 0, 0))
	return d
static func bakens(w) -> Node3D:
	## kerk, stadspoort en station: van heel ver te zien, dus altijd aanwezig
	var b = laad(); var n := Node3D.new()
	for k in b.obj:
		for q in b.obj[k].get("h", []):
			if int(q[0]) < 6 or int(q[0]) == 16: continue
			var s: String = SOORT[int(q[0])]; var x = w._i(n, Bw.stuk(s), Vector3(q[2] + OX, q[4], q[3]), q[5], {"steen": VAST[s], "verf_i": w._kl(Color(.05, .10, .08)), "pan_i": w._kl(Color(.11, .115, .13)), "ruit_i": Vector4(.4, 0, 0, 0)}); x.visibility_range_end = 0.0
	return n
static func ondergrond() -> MeshInstance3D:
	## het hele land in een keer, grof, net onder het echte: zo zie je de stad en de polder van ver
	var b = laad(); const S := 10.0; var nx := int((b.gr[2] - b.gr[0]) / S) + 1; var nz := int((b.gr[3] - b.gr[1]) / S) + 1; var V := PackedVector3Array(); var K := PackedColorArray(); var I := PackedInt32Array(); var N := PackedVector3Array()
	var kl := {0: Color(.17, .10, .08), 1: Color(.10, .10, .105), 2: Color(.055, .075, .085), 3: Color(.20, .09, .07), 4: Color(.26, .26, .25), 5: Color(.085, .115, .038)}
	for i in nx:
		for j in nz:
			var x: float = b.gr[0] + i * S; var z: float = b.gr[1] + j * S; var o: int = b.onder(x, z); var nat := o == 2; for q in [[S, 0], [-S, 0], [0, S], [0, -S], [S, S], [-S, S], [S, -S], [-S, -S]]: nat = nat or b.onder(x + q[0], z + q[1]) == 2 or b.onder(x + q[0] * .5, z + q[1] * .5) == 2
			V.append(Vector3(x + OX, (b.land(x, z) - .45) if not nat else -1.6, z)); K.append(kl.get(o, kl[5])); N.append(Vector3.UP)
	for i in nx - 1: for j in nz - 1: var a := i * nz + j; I.append_array([a, a + nz, a + 1, a + 1, a + nz, a + nz + 1])
	for q in [[-3000.0, -3000.0, 3000.0, b.gr[1]], [-3000.0, b.gr[3], 3000.0, 3000.0], [-3000.0, b.gr[1], b.gr[0], b.gr[3]], [b.gr[2], b.gr[1], 3000.0, b.gr[3]]]:      # weiland tot aan de horizon
		var a := V.size(); for p in [[0, 1], [2, 1], [0, 3], [2, 3]]: V.append(Vector3(q[p[0]] + OX, -.45, q[p[1]])); K.append(Color(.095, .125, .042)); N.append(Vector3.UP)
		I.append_array([a, a + 1, a + 2, a + 2, a + 1, a + 3])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[0] = V; ar[1] = N; ar[Mesh.ARRAY_COLOR] = K; ar[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); var s := StandardMaterial3D.new(); s.vertex_color_use_as_albedo = true; s.roughness = .95; s.cull_mode = BaseMaterial3D.CULL_DISABLED; m.surface_set_material(0, s)
	var x := MeshInstance3D.new(); x.mesh = m; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; return x
# ------------------------------------------------------------------ verkeer: knooppunten en takken
var keer_: Array = []; var arm_: Array = []; var tak: Array = []; var zone_: Array = []; var plek_: Array = []; var paden := {}
func _net_klaar() -> void:
	for p in net.kn: arm_.append([]); plek_.append(Vector2(p[0] + OX, p[1]))
	for e in net.E:
		var q := PackedVector2Array(); for p in e.p: q.append(Vector2(p[0] + OX, p[1]))
		var i := tak.size(); tak.append({"a": int(e.a), "b": int(e.b), "k": e.k, "p": q, "K": net.K[e.k], "n": e.n, "m": q[q.size() / 2]}); arm_[int(e.a)].append([i, 0]); arm_[int(e.b)].append([i, 1])
	for i in arm_.size():
		arm_[i].sort_custom(func(x, y): return _uit(x).angle() < _uit(y).angle()); var br := 0.0; for x in arm_[i]: br = maxf(br, tak[x[0]].K[0] * .5)
		zone_.append(br + 5.6 if arm_[i].size() > 1 else 8.4); keer_.append(plek_[i]); assert(arm_[i].size() <= 4)
	for q in net.keer: var i := int(q[0]); keer_[i] = Vector2(q[1] + OX, q[2]); zone_[i] = 8.6 + (13.0 if int(q[3]) == 1 else 0.0)
func _uit(x: Array) -> Vector2: var q: PackedVector2Array = tak[x[0]].p; return (q[mini(4, q.size() - 1)] - q[0]) if x[1] == 0 else (q[maxi(0, q.size() - 5)] - q[q.size() - 1])
static func id(i: int) -> Vector2i: return Vector2i(KN + i, 0)
func plek(k: Vector2i) -> Vector2: return plek_[k.x - KN]
func arm(k: Vector2i, d: int) -> bool: return d < arm_[k.x - KN].size()
func buur(k: Vector2i, d: int) -> Vector2i: var x: Array = arm_[k.x - KN][d]; return id(tak[x[0]].b if x[1] == 0 else tak[x[0]].a)
func straat(k: Vector2i, d: int) -> String: return tak[arm_[k.x - KN][d][0]].k
func baan(k: Vector2i, d: int, V) -> Dictionary:
	var key := Vector4i(k.x, k.y, d, -1); if paden.has(key): return paden[key]
	var i := k.x - KN; var x: Array = arm_[i][d]; var T: Dictionary = tak[x[0]]; var q: PackedVector2Array = T.p.duplicate(); if x[1] == 1: q.reverse()
	var j: int = T.b if x[1] == 0 else T.a; var L := 0.0; for n in range(1, q.size()): L += q[n].distance_to(q[n - 1])
	var z0: float = zone_[i]; var z1: float = zone_[j]; if z0 + z1 > L * .8: var f: float = L * .8 / (z0 + z1); z0 *= f; z1 *= f
	var o: float = T.K[0] * .25; var u := PackedVector2Array(); var s := 0.0
	for n in q.size():
		if n: s += q[n].distance_to(q[n - 1])
		if s < z0 or s > L - z1: continue
		var t := (q[mini(n + 1, q.size() - 1)] - q[maxi(n - 1, 0)]).normalized(); u.append(q[n] + Vector2(-t.y, t.x) * o)
	if u.size() < 2: var t := (q[-1] - q[0]).normalized(); var a := q[0].lerp(q[-1], z0 / L); var b := q[0].lerp(q[-1], 1.0 - z1 / L); u = PackedVector2Array([a + Vector2(-t.y, t.x) * o, b + Vector2(-t.y, t.x) * o])
	var r: Dictionary = V._pad(u, T.K[5]); var da := 0; for n in arm_[j].size(): if arm_[j][n][0] == x[0] and arm_[j][n][1] == 1 - x[1]: da = n
	r.merge({"van": k, "naar": id(j), "d": d, "da": (da + 2) % 4, "knoop": false, "st_": T.k, "stop": 99.0}); paden[key] = r; return r
func kruising(k: Vector2i, d: int, e: int, V) -> Dictionary:
	## d = hoe hij binnenkomt (arm + 2), e = de arm waar hij uitgaat
	var key := Vector4i(k.x, k.y, d, e); if paden.has(key): return paden[key]
	var i := k.x - KN; var ai := (d + 2) % 4; var x: Array = arm_[i][ai]; var T: Dictionary = tak[x[0]]; var bk := buur(k, ai); var bd := 0; for n in arm_[bk.x - KN].size(): if arm_[bk.x - KN][n][0] == x[0] and arm_[bk.x - KN][n][1] == 1 - x[1]: bd = n
	var A := baan(bk, bd, V); var U := baan(k, e, V); var p0: Vector2 = A.p[A.p.size() - 1]; var t0: Vector2 = (p0 - A.p[A.p.size() - 2]).normalized(); var p1: Vector2 = U.p[0]; var t1: Vector2 = (U.p[1] - p1).normalized(); var pt := PackedVector2Array([p0])
	if ai == e:      # hofje: om het perkje heen
		var c: Vector2 = keer_[i]; var R := 5.4; var a0 := (p0 - c).angle() - .25; var a1 := (p1 - c).angle() + .25; var sw := fposmod(a0 - a1, TAU); if sw < PI: sw += TAU if sw < .5 else 0.0
		for n in 25: pt.append(c + Vector2.from_angle(a0 - sw * n / 24.0) * R)
	else:
		var l := p0.distance_to(p1) * (.36 + .10 * (1.0 - absf(t0.dot(t1)))); for n in range(1, 24): pt.append(p0.bezier_interpolate(p0 + t0 * l, p1 - t1 * l, p1, n / 24.0))
	pt.append(p1); var mx := 0.0; var h: float = T.K[6]; for a in arm_[i]: mx = maxf(mx, tak[a[0]].K[6])
	var links := t0.angle_to(t1) < -.4; var r: Dictionary = V._pad(pt, minf(T.K[5], tak[arm_[i][e][0]].K[5])); r.merge({"stop": .5, "van": k, "naar": k, "d": d, "e": e, "knoop": true, "ring": false, "rang": h * 2.0 + (0.0 if links else 1.0)}); paden[key] = r; return r
func keuze(l: Dictionary, r: RandomNumberGenerator) -> int:
	var k: Vector2i = l.naar; var n: int = arm_[k.x - KN].size(); var t: int = (int(l.da) + 2) % 4; if n == 1: return 0
	var som := 0.0; var g: Array = []; for e in n: var x: float = 0.0 if e == t else [.25, .8, 1.6, 2.4, 3.0][int(tak[arm_[k.x - KN][e][0]].K[6])]; g.append(x); som += x
	var q := r.randf() * som; for e in n: q -= g[e]; if q <= 0.0 and g[e] > 0.0: return e
	return (t + 1) % n
var dicht_: Array = []; var dicht_t := -9.0
func dichtbij(p: Vector2, nu: float) -> Array:
	if absf(nu - dicht_t) > 2.0 or dicht_.is_empty(): dicht_t = nu; dicht_ = range(tak.size()).filter(func(i): return tak[i].m.distance_to(p) < 260.0)
	return dicht_
func lane(i: int, om: int) -> Array:
	var n: int = tak[i].a if om == 0 else tak[i].b; for d in arm_[n].size(): if arm_[n][d][0] == i and arm_[n][d][1] == om: return [id(n), d]
	return []
func voor(k: Vector2i, d: int) -> Array:
	## uit welke straten kun je deze straat inrijden
	var u := []; var n := k.x - KN; for e in arm_[n].size(): if e != d: var x: Array = arm_[n][e]; u.append(lane(x[0], 1 - x[1]))
	return u
func strook(p: Vector2, nu: float, r: RandomNumberGenerator) -> Array:
	## een willekeurige rijstrook in de buurt: [knooppunt, arm]
	var l := dichtbij(p, nu); if l.is_empty(): return []
	var i: int = l[r.randi() % l.size()]; var om := r.randi() % 2; var T: Dictionary = tak[i]; var n: int = T.a if om == 0 else T.b
	for d in arm_[n].size(): if arm_[n][d][0] == i and arm_[n][d][1] == om: return [id(n), d]
	return []
# ------------------------------------------------------------------ lopen
func _pd(i: int, z: int) -> Vector2: var q: Array = net.pad[i]; var p: Array = q[0] if z == 0 else q[q.size() - 1]; return Vector2(p[0] + OX, p[1])
func stoep(p: Vector2, r: RandomNumberGenerator) -> Array:
	## een stuk stoep in de buurt: [nummer, richting]
	var l: Array = []; for i in net.pad.size(): var d := minf(_pd(i, 0).distance_to(p), _pd(i, 1).distance_to(p)); if d < 130.0: l.append(i)
	return [] if l.is_empty() else [l[r.randi() % l.size()], r.randi() % 2]
func stoep_pad(i: int, om: int) -> PackedVector2Array:
	var u := PackedVector2Array(); for q in net.pad[i]: u.append(Vector2(q[0] + OX, q[1]))
	if om == 1: u.reverse()
	return u
func stoep_verder(i: int, om: int, r: RandomNumberGenerator, vrij: Callable) -> Array:
	## aan het eind: de hoek om, oversteken als het kan, of omkeren
	var einde := 1 if om == 0 else 0; var l: Array = net.link[i][einde]; var a: Array = []; var p := _pd(i, einde)
	for q in l: if int(q[2]) == 0 or r.randf() < .5 and vrij.call(p, _pd(int(q[0]), int(q[1]))): a.append(q)
	if a.is_empty(): return [i, 1 - om]
	var q: Array = a[r.randi() % a.size()]; return [int(q[0]), 0 if int(q[1]) == 0 else 1]
func dichtste_stoep(p: Vector2, minst := 0.0) -> Array:
	var b := INF; var u := []
	for i in net.pad.size():
		if _pd(i, 0).distance_to(p) > 160.0 and _pd(i, 1).distance_to(p) > 160.0: continue
		var l: Array = net.pad[i]; for j in l.size(): var d := Vector2(l[j][0] + OX, l[j][1]).distance_to(p); if d < b and d >= minst: b = d; u = [i, j]
	return u
