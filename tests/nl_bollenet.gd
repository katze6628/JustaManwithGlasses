extends SceneTree
## Loopt alle rijstroken, kruisingen en stoepen van Bolle na: staat er nergens een huis, boom, lantaarn, muurtje of geparkeerde auto in de weg?
var in_ := Rect2(); var lijst: Array = []; var nu_: Array = []; var S; var pl := {}; var fout := {}; var n := {}; var rw := {}
func zet(p: Vector2, r: float, w: String) -> void:
	var k := Vector2i(floori(p.x / 8), floori(p.y / 8))
	if not pl.has(k): pl[k] = []
	pl[k].append([p, r, w])
func raak(p: Vector2, r: float, y := 0.0) -> String:
	for o in S.bij(p): 
		if o[6] == 4 or o[4] > y + 1.2 or o[5] < y: continue
		var u: Vector2 = o[1]; var d: Vector2 = p - o[0]; var a: float = absf(d.dot(u)) - o[2]; var b: float = absf(d.dot(Vector2(-u.y, u.x))) - o[3]; if Vector2(maxf(a, 0), maxf(b, 0)).length() < r: return ["huis", "schutting", "muurtje", "heg"][o[6]]
	var k := Vector2i(floori(p.x / 8), floori(p.y / 8))
	for i in range(-1, 2):
		for j in range(-1, 2):
			for q in pl.get(k + Vector2i(i, j), []): if p.distance_to(q[0]) < r + q[1]: return q[2]
	return ""
func meld(s: String, w: String, p: Vector2, wat: String) -> void:
	lijst.append([s.get_slice(" ", 0), w, snappedf(p.x - 6000.0, .1), snappedf(p.y, .1), nu_]); var k := s + " tegen " + w; fout[k] = fout.get(k, 0) + 1
	if fout[k] <= 2: print("FOUT  %s op %s  %s" % [k, (p - Vector2(6000, 0)).snapped(Vector2.ONE * .1), wat])
func _process(_d: float) -> bool:
	S = load("res://scripts/nl_bolle.gd").laad(); var V = load("res://scripts/nl_verkeer.gd")
	var gebied := OS.get_environment("GEBIED"); var gr := Rect2(-9e5, -9e5, 9e6, 9e6) if gebied == "" else Rect2(float(gebied.split(",")[0]), float(gebied.split(",")[1]), float(gebied.split(",")[2]), float(gebied.split(",")[3])); in_ = gr
	for k in S.idx:
		if not gr.grow(100).has_point(Vector2(k.x * 60.0 - 6000.0, k.y * 120.0)): continue
		var b_: PackedByteArray = S._deel(k, 1); var ob: Dictionary = JSON.parse_string(b_.slice(8, 8 + b_.decode_u32(0)).get_string_from_utf8())
		for a in ob.get("a", []): for i in [-1.3, 0.0, 1.3]: zet(Vector2(a[0] + 6000 + sin(a[2]) * i, a[1] + cos(a[2]) * i), .85, "geparkeerde auto")
		for a in ob.get("b", []): zet(Vector2(a[0] + 6000, a[1]), .16, "boom")
		for a in ob.get("wz", []) + ob.get("kom", []): zet(Vector2(a[0] + 6000, a[1]), .1, "bord")
		for a in ob.get("l", []): zet(Vector2(a[0] + 6000, a[1]), .08, "lantaarn")
	var km := 0.0
	for i in S.arm_.size():
		var k = S.id(i); if not in_.has_point(S.plek_[i] - Vector2(6000, 0)): continue
		for d in S.arm_[i].size():
			if not S.arm(k, d): continue
			var b: Dictionary = S.baan(k, d, V); km += b.L; var T = S.tak[S.arm_[i][d][0]]; nu_ = [S.arm_[i][d][0]]; _pad(b, "baan " + T.k, T.n)
			for e in S.arm_[i].size(): if e != d and S.arm(k, e) and S.lane(S.arm_[i][d][0], 1 - S.arm_[i][d][1]).size(): nu_ = [S.arm_[i][d][0], S.arm_[i][e][0]]; var K: Dictionary = S.kruising(k, (d + 2) % 4, e, V); _pad(K, "kruising " + T.k, "%s naar %s" % [T.n, S.tak[S.arm_[i][e][0]].n])
	for i in S.pad_.size():
		if not in_.has_point(S._pd(i, 0) - Vector2(6000, 0)): continue
		var q: PackedVector2Array = S.stoep_pad(i, 0)
		for j in (q.size() - 1) * 4:
			var p := q[j / 4].lerp(q[j / 4 + 1], (j % 4) / 4.0); n["stoep"] = n.get("stoep", 0) + 1; var w := raak(p, .22)
			if w != "": meld("stoep", w, p, str(i))
			elif S.onder(p.x - 6000, p.y) in [1, 2]: rw[i] = rw.get(i, 0) + 1
	for i in rw: if rw[i] > 16: meld("stoep", "rijweg/water", S._pd(i, 0), "%d punten" % rw[i])
	print("stoep over de rijweg: ", rw.size(), " stukken")
	var fl := FileAccess.open("/tmp/bollenet.json", FileAccess.WRITE); fl.store_string(JSON.stringify(lijst)); fl.close(); print("KLAAR  %.1f km rijstrook, punten %s, fouten %s" % [km / 1000, n, fout]); quit(1 if fout.size() else 0); return true
func _pad(b: Dictionary, s: String, naam: String) -> void:
	var al := {}; var B_ = S.get_script(); var y := 60.0 if b.get("dek", false) else -60.0
	for i in b.p.size():
		var y2: float = B_.h(Vector3(b.p[i].x, y + (1.0 if i else 0.0), b.p[i].y)); if i and absf(y2 - y) > .16 + b.st * .32 and not al.has("sprong"): al["sprong"] = 1; meld(s, "hoogtesprong", b.p[i], "%.2f naar %.2f  %s" % [y, y2, naam])
		y = y2
		n["weg"] = n.get("weg", 0) + 1; var p: Vector2 = b.p[i]; var t: Vector2 = (b.p[mini(i + 1, b.p.size() - 1)] - b.p[maxi(i - 1, 0)]).normalized(); var z := Vector2(-t.y, t.x)
		for e in [-.92, 0.0, .92]:
			var w := raak(p + z * e, .06, y); if w != "" and not al.has(w): al[w] = 1; meld(s, w, p, naam)
		var o: int = S.onder(p.x - 6000, p.y)
		if o in [2, 5]: al[o] = al.get(o, 0) + 1
		if i == b.p.size() - 1 and al.get(5, 0) > b.p.size() * .3 and al[5] > 4: meld(s, "veel gras", p, naam)
		if o in [2, 5] and al[o] == 4: meld(s, "water" if o == 2 else "gras", p, naam)
