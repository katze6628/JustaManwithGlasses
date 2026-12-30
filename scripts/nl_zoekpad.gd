extends RefCounted
## Zoekt een weg om heggen, huizen, auto's en sloten heen (A*, vakjes van een halve meter).
## Het werk wordt over beelden verdeeld: hooguit een paar tiende milliseconde per beeld.
const Wereld := preload("res://scripts/nl_wereld.gd"); const S := .5; const VER := 38.0
var U; var rij: Array = []; var nu := {}
func start(u) -> void: U = u
func vraag(w, doel: Vector2) -> void:
	## w.deel["weg"] wordt een lijst punten; lukt het niet, dan wordt w.deel["weg_mis"] gezet
	if w.deel.get("zoekt", false): return
	w.deel["zoekt"] = true; rij.append({"w": w, "naar": doel})
static func _k(p: Vector2) -> Vector2i: return Vector2i(roundi(p.x / S), roundi(p.y / S))
func _vrij(k: Vector2i) -> bool:
	var u = nu.vrij.get(k)
	if u == null:
		var p := Vector2(k) * S; var q: Vector3 = U.wereld.duw_stil(Vector3(p.x, 0, p.y), nu.br); u = absf(q.x - p.x) + absf(q.z - p.y) < .03 and Wereld.droog(Vector3(p.x, 0, p.y)) > U.NAT
		if u: for a in nu.autos: var l: Vector2 = U.verkeer._lokaal(a, p); if absf(l.x) < a.M.W + nu.br + .03 and absf(l.y) < a.M.L + nu.br + .03: u = false; break
		nu.vrij[k] = u
	return u
func _begin(p: Vector2) -> Vector2i:
	## het vakje waar hij begint. Ligt dat half in een muur, dan het dichtste vrije vakje aan zijn eigen kant van die muur
	var k := _k(p); if _vrij(k): return k
	var b := k; var bd := 9.0
	for i in range(-2, 3): for j in range(-2, 3):
		var m := k + Vector2i(i, j); var z := Vector2(m) * S; var af := z.distance_to(p); if af >= bd or not _vrij(m): continue
		var dicht := false
		for f in [.25, .5, .75]: var q := p.lerp(z, f); var u: Vector3 = U.wereld.duw_stil(Vector3(q.x, 0, q.y), .10); if Vector2(u.x, u.z).distance_to(q) > .02: dicht = true
		if not dicht: b = m; bd = af
	return b
func _erin(f: float, k: Vector2i) -> void:
	var l: Array = nu.open; var a := 0; var b := l.size()
	while a < b:
		var m := (a + b) / 2
		if l[m][0] > f: a = m + 1
		else: b = m
	l.insert(a, [f, k])
func tik(us := 350) -> void:
	if nu.is_empty():
		if rij.is_empty(): return
		var q: Dictionary = rij.pop_front(); var w = q.w
		if not w in U.lopers: return
		var d: Vector2 = q.naar - w.p; var doel: Vector2 = q.naar if d.length() < VER else w.p + d.normalized() * VER
		nu = {"br": w.deel.get("breed", .27), "w": w, "naar": doel, "vrij": {}, "open": [], "g": {}, "van": {}, "dicht": {}, "autos": U.stil_auto().filter(func(a): return a.midden().distance_to(w.p) < VER), "n": 0, "best": _k(w.p), "bd": INF}
		var k := _begin(w.p); nu.vrij[k] = true; nu.g[k] = 0.0; _erin(0.0, k); nu["echt"] = d.length() < VER
	var t0 := Time.get_ticks_usec(); var z := _k(nu.naar)
	while Time.get_ticks_usec() - t0 < us:
		if nu.open.is_empty() or nu.n > 4500: _klaar(nu.best); return
		var k: Vector2i = nu.open.pop_back()[1]
		if nu.dicht.has(k): continue
		nu.dicht[k] = true; nu.n += 1; var h := Vector2(k - z).length()
		if h < nu.bd: nu.bd = h; nu.best = k
		if h < 1.5: _klaar(k); return
		for e in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
			var m: Vector2i = k + e
			if nu.dicht.has(m) or not _vrij(m): continue
			if e.x and e.y and not (_vrij(k + Vector2i(e.x, 0)) and _vrij(k + Vector2i(0, e.y))): continue
			var st := absf(Wereld.hoogte(Vector3(m.x * S, 0, m.y * S)) - Wereld.hoogte(Vector3(k.x * S, 0, k.y * S))); var c: float = nu.g[k] + (1.414 if e.x and e.y else 1.0) + st * 2.0
			if c >= nu.g.get(m, INF): continue
			nu.g[m] = c; nu.van[m] = k; _erin(c + Vector2(m - z).length() * 1.05, m)
func _klaar(k: Vector2i) -> void:
	var w = nu.w; w.deel.erase("zoekt"); var goed: bool = nu.bd < 3.0
	if not goed and Vector2(k - _k(w.p)).length() < 4.0: w.deel["weg_mis"] = true; nu = {}; return
	var l: Array = [k]
	while nu.van.has(k): k = nu.van[k]; l.push_front(k)
	# rechttrekken: sla punten over die je in een rechte lijn kunt overslaan
	var u: Array = []; var i := 0
	while i < l.size() - 1:
		var j := mini(l.size() - 1, i + 24)
		while j > i + 1 and not _recht(l[i], l[j]): j -= 1
		u.append(Vector2(l[j]) * S); i = j
	if goed and nu.echt: u.append(nu.naar)
	else: w.deel["weg_mis"] = true
	w.deel["weg"] = u; nu = {}
func _recht(a: Vector2i, b: Vector2i) -> bool:
	var n := int(ceil(Vector2(b - a).length() * 1.5))
	for i in range(1, n): if not _vrij(Vector2i((Vector2(a).lerp(Vector2(b), float(i) / n)).round())): return false
	return true
