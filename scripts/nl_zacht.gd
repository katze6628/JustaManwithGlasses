extends RefCounted
## Zacht lichaam van een auto: 5 x 3 x 9 punten met massa, verbonden door balkjes die bij een grens blijvend vervormen.
## Tijdens een klap (een paar tiende seconde) rijdt de auto niet als blok, maar beweegt elk punt zelf. Snelheidsverlies, draaien en plooien volgen daaruit.
const Auto := preload("res://scripts/nl_auto.gd")
const NX := 5; const NY := 3; const NZ := 9; const N := 135; const GX := [-1.0, -.55, 0.0, .55, 1.0]; const GZ := [-1.0, -.80, -.60, -.36, -.08, .22, .52, .78, 1.0]
static var _s := {}
var w; var S: Dictionary; var Q: PackedVector3Array; var D := PackedVector3Array(); var P := PackedVector3Array(); var V := PackedVector3Array(); var O := PackedVector3Array(); var L0: PackedFloat32Array; var F: PackedFloat32Array
var actief := false; var t := 0.0; var rust := 0.0; var vast: Array = []; var v0 := Vector2.ZERO; var oms: Array = []; var klapkracht := 0.0
static func nr(x: int, y: int, z: int) -> int: return x + NX * (y + NY * z)
static func lagen(ty: int, z: float) -> Vector2:
	## hoogte van middelste en bovenste laag op deze plek in de lengte
	var p: Array = Auto.PROF[ty]; var M: Dictionary = Auto.MAAT[ty]; var top := .62
	for i in p.size() - 2:
		if p[i + 1].x > p[i].x and z >= p[i].x and z <= p[i + 1].x: top = maxf(top, lerpf(p[i].y, p[i + 1].y, (z - p[i].x) / maxf(.001, p[i + 1].x - p[i].x)))
	if z >= M.L - .02: top = M.gord if not M.bus else 1.86
	var gord: float = M.gord; return Vector2(minf(gord, .25 + (top - .25) * .56) if top < gord + .22 else gord, top)
static func stof(ty: int) -> Dictionary:
	if _s.has(ty): return _s[ty]
	var M: Dictionary = Auto.MAAT[ty]; var q := PackedVector3Array(); var rl := PackedVector2Array(); var rz := PackedFloat32Array(); var m := PackedFloat32Array()
	for k in NZ:
		var z: float = GZ[k] * M.L; var l := lagen(ty, z); rl.append(l); rz.append(z)
		for y in NY:
			for x in NX: q.append(Vector3(GX[x] * M.W, [.25, l.x, l.y][y], z))
	var tot: float = M.massa; var som := 0.0
	for k in NZ:
		for y in NY:
			for x in NX:
				var g: float = [1.25, .8, .45][y]
				if (k == 1 or k == 2) and x > 0 and x < 4 and y < 2: g += 1.7      # motor en bak
				if y == 0 and (x == 0 or x == 4) and (k == 2 or k == 7 or k == 1): g += .9      # wielen en vering
				if y == 0 and k > 2 and k < 7: g += .45
				m.append(g); som += g
	for i in N: m[i] = som / (tot * m[i])      # inverse massa
	var a := PackedInt32Array(); var b := PackedInt32Array(); var f := PackedFloat32Array(); var sf: float = M.sf
	var segz := [88e3, 250e3, 430e3, 900e3, 1100e3, 900e3, 400e3, 130e3]; var wx := [.13, .27, .20, .27, .13]; var wy := [[.36, .46, .18], [.52, .26, .22]]
	for k in NZ:
		var cab := k >= 3 and k <= 6
		for y in NY:
			for x in NX:
				var i := nr(x, y, k)
				if k < NZ - 1: a.append(i); b.append(i + NX * NY); f.append(segz[k] * wx[x] * wy[1 if cab else 0][y] * sf)
				if x < NX - 1: a.append(i); b.append(i + 1); f.append(([15e3, 4e3, 10e3][y] * (.75 if x == 0 or x == 3 else 1.3) if cab else ([42e3, 26e3, 12e3][y] if k > 0 and k < 8 else 17e3)) * sf)
				if y < NY - 1: a.append(i); b.append(i + NX); f.append((30e3 if cab else 15e3) * (1.0 if x == 0 or x == 4 else .55) * sf)
				var dz := (17e3 if cab or k == 2 else 13e3) * sf
				if k < NZ - 1 and x < NX - 1 and y != 1: a.append(i); b.append(nr(x + 1, y, k + 1)); f.append(dz); a.append(nr(x + 1, y, k)); b.append(nr(x, y, k + 1)); f.append(dz)
				if k < NZ - 1 and y < NY - 1 and x % 2 == 0: a.append(i); b.append(nr(x, y + 1, k + 1)); f.append(dz * .8); a.append(nr(x, y + 1, k)); b.append(nr(x, y, k + 1)); f.append(dz * .8)
				if y < NY - 1 and x < NX - 1 and (k % 2 == 1 or cab): a.append(i); b.append(nr(x + 1, y + 1, k)); f.append(dz * .22); a.append(nr(x + 1, y, k)); b.append(nr(x, y + 1, k)); f.append(dz * .22)
	var l0 := PackedFloat32Array(); var ww := PackedFloat32Array()
	for i in a.size(): l0.append(q[a[i]].distance_to(q[b[i]])); ww.append(m[a[i]] + m[b[i]])
	var rand := []      # omtrek per laag, tegen de klok in vanaf linksvoor: links naar achter, achter, rechts naar voor, voor
	for y in NY:
		var r := PackedInt32Array()
		for k in NZ: r.append(nr(0, y, k))
		for x in range(1, NX): r.append(nr(x, y, NZ - 1))
		for k in range(NZ - 2, -1, -1): r.append(nr(4, y, k))
		for x in range(3, 0, -1): r.append(nr(x, y, 0))
		rand.append(r)
	_s[ty] = {"q": q, "w": m, "a": a, "b": b, "f": f, "l": l0, "ww": ww, "rand": rand, "rl": rl, "rz": rz, "W": M.W}; return _s[ty]
func _init(auto) -> void:
	w = auto; S = stof(w.t); Q = S.q; D.resize(N); P.resize(N); V.resize(N); O.resize(N); L0 = S.l.duplicate(); F = S.f.duplicate()
func wereldpunten() -> void:
	var f: Vector2 = w.fwd; var r := Vector2(-f.y, f.x); var p: Vector2 = w.pos
	for i in N: var l := Q[i] + D[i]; P[i] = Vector3(p.x + r.x * l.x - f.x * l.z, l.y, p.y + r.y * l.x - f.y * l.z)
func begin() -> void:
	if actief: return
	wereldpunten(); actief = true; t = 0; rust = 0; v0 = w.vel; klapkracht = 0; var g: float = w.gw; var p: Vector2 = w.pos
	for i in N: V[i] = Vector3(w.vel.x - (P[i].z - p.y) * g, 0, w.vel.y + (P[i].x - p.x) * g)
# ------------------------------------------------------------------ een deelstap van ongeveer 2 ms
const DUW := .030; var duw := .030; const UIT := .95
func voorspel(h: float) -> void:
	for i in N: O[i] = P[i]; P[i] += V[i] * h
func balken(h: float) -> void:
	var a: PackedInt32Array = S.a; var b: PackedInt32Array = S.b; var iw: PackedFloat32Array = S.w; var ww: PackedFloat32Array = S.ww; var h2 := h * h; var n := a.size(); var p := P; var l0 := L0; var f := F; var or0: PackedFloat32Array = S.l
	for i in n:
		var ia := a[i]; var ib := b[i]; var d := p[ib] - p[ia]; var l := d.length(); var e := l - l0[i]
		if absf(e) < .00004: continue
		var m := ww[i] * f[i] * h2; var c := clampf(e, -m, m); var o := e - c
		if absf(o) > .0025:      # voorbij de vloeigrens: blijvend
			l0[i] += o - .0025 * signf(o); var s := 1.0 - l0[i] / or0[i]
			if s > .25: f[i] = S.f[i] * (1.0 + 9.0 * (s - .25) * (s - .25) * 4.0)      # samengeperst staal wordt een blok
			if l0[i] < or0[i] * .16: l0[i] = or0[i] * .16
		d *= c / (l * ww[i] + .000001); p[ia] += d * iw[ia]; p[ib] -= d * iw[ib]
	P = p; L0 = l0; F = f
func snelheden(h: float) -> void:
	var ih := 1.0 / h; var g := Vector3(w.vel.x, 0, w.vel.y)
	for i in N:
		var v := g + ((P[i] - O[i]) * ih - g).limit_length(45.0); v.y *= .96; P[i].y += (Q[i].y - P[i].y) * (.02 if i % 15 < 5 else .0); V[i] = v
func _duw(i: int, n: Vector2, d: float, mu: float) -> void:
	## punt uit iets hards duwen, met wrijving langs het vlak
	d = minf(d, duw); var u := P[i] - O[i]; var tx := Vector2(u.x, u.z); tx -= n * tx.dot(n); var l := tx.length(); var k := minf(1.0, mu * d / l) if l > .00001 else 0.0; P[i] += Vector3(n.x * d - tx.x * k, 0, n.y * d - tx.y * k)
func tegen_vast(x: Dictionary) -> void:
	## muur of blok: punten eruit; paal of hoek: het lijnstuk van de omtrek ertegenaan
	var iw: PackedFloat32Array = S.w
	var ux: Vector2 = x.get("u", Vector2(1, 0)); var uz := Vector2(-ux.y, ux.x)
	for y in NY:
		var r: PackedInt32Array = S.rand[y]; var n := r.size()
		if not x.rond:
			for i in r:
				if P[i].y > x.h: continue
				var ax: float = P[i].x - x.c.x; var az: float = P[i].z - x.c.y; var dx := ax * ux.x + az * ux.y; var dz := ax * uz.x + az * uz.y; var ox: float = x.hx - absf(dx); var oz: float = x.hz - absf(dz)
				if ox <= 0 or oz <= 0: continue
				if ox < oz: _duw(i, ux * signf(dx), ox, .5)
				else: _duw(i, uz * signf(dz), oz, .5)
		for c in x.punten:
			var best := .32; var bi := -1; var bu := 0.0; var bn := Vector2.ZERO
			for j in n:
				var A := P[r[j]]; var B := P[r[(j + 1) % n]]; var ex := B.x - A.x; var ez := B.z - A.z; var l2 := ex * ex + ez * ez
				if l2 < .0001 or minf(A.y, B.y) > x.h: continue
				var u: float = ((c.x - A.x) * ex + (c.y - A.z) * ez) / l2
				if u < 0 or u > 1: continue
				var il := 1.0 / sqrt(l2); var nx := -ez * il; var nz := ex * il; var s: float = (c.x - A.x) * nx + (c.y - A.z) * nz; var d: float = x.r - s
				if d > 0 and d < best: best = d; bi = j; bu = u; bn = Vector2(-nx, -nz)
			if bi >= 0:
				var ia := r[bi]; var ib := r[(bi + 1) % n]; var wa := (1 - bu) * iw[ia]; var wb := bu * iw[ib]; var som := (1 - bu) * wa + bu * wb; _duw(ia, bn, minf(best, best * wa / som), .4); _duw(ib, bn, minf(best, best * wb / som), .4)
static func vooraan(z, n: Vector2) -> Array:
	## lijnstukken van de omtrek die naar richting n kijken, per laag
	var u := []
	for y in NY:
		var r: PackedInt32Array = z.S.rand[y]; var k := r.size(); var l := PackedInt32Array()
		for j in k:
			var A: Vector3 = z.P[r[j]]; var B: Vector3 = z.P[r[(j + 1) % k]]; var e := Vector2(B.x - A.x, B.z - A.z)
			if Vector2(-e.y, e.x).dot(n) > .25 * e.length(): l.append(r[j]); l.append(r[(j + 1) % k])
		u.append(l)
	return u
static func samen(a, b, n: Vector2, la: Array, lb: Array, echt := true) -> float:
	## twee gekreukte fronten tegen elkaar; n wijst van b naar a. Geeft de grootste overlap
	var tx := Vector2(-n.y, n.x); var diepst := 0.0
	for y in NY:
		for ronde in 2:
			var p = a if ronde == 0 else b; var q = b if ronde == 0 else a; var lp: PackedInt32Array = la[y] if ronde == 0 else lb[y]; var lq: PackedInt32Array = lb[y] if ronde == 0 else la[y]; var ri := 1.0 if ronde == 0 else -1.0; var vorige := -1
			for m in lp.size():
				var i := lp[m]
				if i == vorige: continue
				vorige = i; var pt: float = p.P[i].x * tx.x + p.P[i].z * tx.y; var pd: float = (p.P[i].x * n.x + p.P[i].z * n.y) * ri; var best := 0.0; var bj := -1; var bu := 0.0
				for j in range(0, lq.size(), 2):
					var A: Vector3 = q.P[lq[j]]; var B: Vector3 = q.P[lq[j + 1]]; var t0 := A.x * tx.x + A.z * tx.y; var t1 := B.x * tx.x + B.z * tx.y
					if (pt - t0) * (pt - t1) > 0 or absf(t1 - t0) < .001: continue
					var u := (pt - t0) / (t1 - t0); var qd := lerpf(A.x * n.x + A.z * n.y, B.x * n.x + B.z * n.y, u) * ri; var pen := qd - pd
					if pen > best and pen < 1.1: best = pen; bj = j; bu = u
				if bj < 0: continue
				diepst = maxf(diepst, best)
				if not echt: continue
				var ia := lq[bj]; var ib := lq[bj + 1]; var wp: float = p.S.w[i]; var wa: float = (1 - bu) * q.S.w[ia]; var wb: float = bu * q.S.w[ib]; var som: float = wp + (1 - bu) * wa + bu * wb; var l := minf(best, maxf(a.duw, b.duw)) / som
				p._duw(i, n * ri, l * wp, .25); q._duw(ia, -n * ri, l * wa, .25); q._duw(ib, -n * ri, l * wb, .25)
	return diepst
# ------------------------------------------------------------------ terug naar auto: stand uit de kooi, rest is vervorming
func pas() -> void:
	var c := Vector2.ZERO; var cq := Vector2.ZERO; var n := 0; var ids := PackedInt32Array()
	for k in range(3, 7):
		for y in 2:
			for x in NX: ids.append(nr(x, y, k))
	for i in ids: c += Vector2(P[i].x, P[i].z); cq += Vector2(Q[i].x, Q[i].z); n += 1
	c /= n; cq /= n; var sc := 0.0; var ss := 0.0; var f: Vector2 = w.fwd; var r := Vector2(-f.y, f.x)
	for i in ids: var u := Vector2(P[i].x, P[i].z) - c; var q := Vector2(Q[i].x, Q[i].z) - cq; var g := r * q.x - f * q.y; sc += g.dot(u); ss += g.cross(u)
	f = f.rotated(atan2(ss, sc)).normalized(); r = Vector2(-f.y, f.x); w.fwd = f; w.pos = c - (r * cq.x - f * cq.y)
	var im: PackedFloat32Array = S.w; var M := 0.0; var pv := Vector2.ZERO; var pc := Vector2.ZERO
	for i in N: var m := 1.0 / im[i]; M += m; pv += Vector2(V[i].x, V[i].z) * m; pc += Vector2(P[i].x, P[i].z) * m
	pv /= M; pc /= M; var Lz := 0.0; var Iz := 0.0; var ke := 0.0
	for i in N: var m := 1.0 / im[i]; var a := Vector2(P[i].x, P[i].z) - pc; var v := Vector2(V[i].x, V[i].z) - pv; Lz += m * a.cross(v); Iz += m * a.length_squared()
	var gw := clampf(Lz / Iz, -9.0, 9.0); w.gw = gw; w.vel = pv + Vector2(-(w.pos - pc).y, (w.pos - pc).x) * gw
	for i in N:
		var u := Vector2(P[i].x - w.pos.x, P[i].z - w.pos.y); D[i] = Vector3(u.dot(r), P[i].y, -u.dot(f)) - Q[i]
		if D[i].length() > UIT: D[i] = D[i].normalized() * UIT; var l := Q[i] + D[i]; P[i] = Vector3(w.pos.x + r.x * l.x - f.x * l.z, l.y, w.pos.y + r.y * l.x - f.y * l.z)      # verder dan dit rekt plaatstaal niet
		var a := Vector2(P[i].x, P[i].z) - pc; ke += (Vector2(V[i].x, V[i].z) - pv - Vector2(-a.y, a.x) * gw).length_squared() / N
	rust = sqrt(ke)
func bij(v: Vector3) -> Vector3:
	## verplaatsing op een willekeurige plek in de auto
	var W: float = S.W; var x := clampf(v.x / W, -1, 1); var ix := 0
	while ix < 3 and x > GX[ix + 1]: ix += 1
	var fx: float = (x - GX[ix]) / (GX[ix + 1] - GX[ix]); var rz: PackedFloat32Array = S.rz; var k := 0
	while k < 7 and v.z > rz[k + 1]: k += 1
	var fz := clampf((v.z - rz[k]) / (rz[k + 1] - rz[k]), 0, 1); var l: Vector2 = S.rl[k].lerp(S.rl[k + 1], fz); var iy := 0 if v.y < l.x else 1; var fy := clampf((v.y - .25) / (l.x - .25), 0, 1) if iy == 0 else clampf((v.y - l.x) / (l.y - l.x), 0, 1); var u := Vector3.ZERO
	for q in 8: var ax := q & 1; var ay := (q >> 1) & 1; var az := (q >> 2) & 1; u += D[nr(ix + ax, iy + ay, k + az)] * ((fx if ax else 1 - fx) * (fy if ay else 1 - fy) * (fz if az else 1 - fz))
	return u
func gem(k: int, y0: int, y1: int, x0: int, x1: int) -> Vector3:
	var u := Vector3.ZERO; var n := 0
	for y in range(y0, y1 + 1): for x in range(x0, x1 + 1): u += D[nr(x, y, k)]; n += 1
	return u / n
func demp(k: float) -> void:
	## het naveren sterft uit, de beweging van het geheel blijft
	var c: Vector2 = w.pos; var g: float = w.gw; var u: Vector2 = w.vel
	for i in N: var q := Vector3(u.x - (P[i].z - c.y) * g, 0, u.y + (P[i].x - c.x) * g); V[i] = V[i].lerp(q, k)
