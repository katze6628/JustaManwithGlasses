extends SceneTree
## Loopt alle rijstroken, kruisingen en stoepen van Bolle na: staat er nergens een huis, boom, lantaarn, muurtje of geparkeerde auto in de weg?
var S; var pl := {}; var fout := {}; var n := {}; var rw := {}
func zet(p: Vector2, r: float, w: String) -> void:
	var k := Vector2i(floori(p.x / 8), floori(p.y / 8))
	if not pl.has(k): pl[k] = []
	pl[k].append([p, r, w])
func raak(p: Vector2, r: float) -> String:
	for o in S.bij(p): 
		if o[6] == 4: continue
		var u: Vector2 = o[1]; var d: Vector2 = p - o[0]; var a: float = absf(d.dot(u)) - o[2]; var b: float = absf(d.dot(Vector2(-u.y, u.x))) - o[3]; if Vector2(maxf(a, 0), maxf(b, 0)).length() < r: return ["huis", "schutting", "muurtje", "heg"][o[6]]
	var k := Vector2i(floori(p.x / 8), floori(p.y / 8))
	for i in range(-1, 2):
		for j in range(-1, 2):
			for q in pl.get(k + Vector2i(i, j), []): if p.distance_to(q[0]) < r + q[1]: return q[2]
	return ""
func meld(s: String, w: String, p: Vector2, wat: String) -> void:
	var k := s + " tegen " + w; fout[k] = fout.get(k, 0) + 1
	if fout[k] <= 4: print("FOUT  %s op %s  %s" % [k, (p - Vector2(6000, 0)).snapped(Vector2.ONE * .1), wat])
func _process(_d: float) -> bool:
	S = load("res://scripts/nl_bolle.gd").laad(); var V = load("res://scripts/nl_verkeer.gd")
	for k in S.obj:
		for a in S.obj[k].get("a", []): for i in [-1.3, 0.0, 1.3]: zet(Vector2(a[0] + 6000 + sin(a[2]) * i, a[1] + cos(a[2]) * i), .85, "geparkeerde auto")
		for a in S.obj[k].get("b", []): zet(Vector2(a[0] + 6000, a[1]), .16, "boom")
		for a in S.obj[k].get("l", []): zet(Vector2(a[0] + 6000, a[1]), .08, "lantaarn")
	var km := 0.0
	for i in S.arm_.size():
		var k = S.id(i)
		for d in S.arm_[i].size():
			var b: Dictionary = S.baan(k, d, V); km += b.L; var T = S.tak[S.arm_[i][d][0]]; _pad(b, "baan " + T.k, T.n)
			for e in S.arm_[i].size(): if e != d or S.arm_[i].size() == 1: var K: Dictionary = S.kruising(k, (d + 2) % 4, e, V); _pad(K, "kruising " + T.k, "%s naar %s" % [T.n, S.tak[S.arm_[i][e][0]].n])
	for i in S.net.pad.size():
		var q: PackedVector2Array = S.stoep_pad(i, 0)
		for j in (q.size() - 1) * 4:
			var p := q[j / 4].lerp(q[j / 4 + 1], (j % 4) / 4.0); n["stoep"] = n.get("stoep", 0) + 1; var w := raak(p, .22)
			if w != "": meld("stoep", w, p, str(i))
			elif S.onder(p.x - 6000, p.y) in [1, 2]: rw[i] = rw.get(i, 0) + 1
	for i in rw: if rw[i] > 16: meld("stoep", "rijweg/water", S._pd(i, 0), "%d punten" % rw[i])
	print("stoep over de rijweg, punten per stuk: ", rw)
	print("KLAAR  %.1f km rijstrook, punten %s, fouten %s" % [km / 1000, n, fout]); quit(1 if fout.size() else 0); return true
func _pad(b: Dictionary, s: String, naam: String) -> void:
	var al := {}
	for i in b.p.size():
		n["weg"] = n.get("weg", 0) + 1; var p: Vector2 = b.p[i]; var t: Vector2 = (b.p[mini(i + 1, b.p.size() - 1)] - b.p[maxi(i - 1, 0)]).normalized(); var z := Vector2(-t.y, t.x)
		for e in [-.92, 0.0, .92]:
			var w := raak(p + z * e, .06); if w != "" and not al.has(w): al[w] = 1; meld(s, w, p, naam)
		var o: int = S.onder(p.x - 6000, p.y)
		if o in [2, 5]: al[o] = al.get(o, 0) + 1
		if o in [2, 5] and al[o] == 4: meld(s, "water" if o == 2 else "gras", p, naam)
