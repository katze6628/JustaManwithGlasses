extends SceneTree
## De vijf zaken: naar binnen, praten, alles een keer doen, en weer naar buiten
var g; var Z; var B; var F; var f := 0; var i := 0; var st := 0; var t := 0.0; var goed := 0; var fout := 0; var K := ["klacht", "woede", "opslag", "kip", "dummy"]; var g0 := 0.0
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func zet(p: Vector2) -> void: var q := Vector3(p.x, 0, p.y); g.wereld.tik(q, true); q = g.wereld.duw_stil(q, .3); q.y = g.Wereld.hoogte(q); g.jebbe.plaats(q, 0); g.vorig_p = Vector3.INF
func kies(k: String) -> bool:
	for q in g.spel.keuzes: if str(q[0]).begins_with(k): var c: Callable = q[1]; g.spel._kies([]); c.call(); return true
	return false
func naar(k: String): for q in B.dingen: if q.k == k: return q
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: Z = g.spel.zaken; B = g.spel.binnen; F = g.spel.figuren; g.dag.uur = 13.0; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.spel.vera.geweest = true; g.spel.oma.wacht = 1e9; F.pet_t = 1e9; F.geld = 100.0
	if f < 40: t = 0.0; return false
	if i >= K.size(): print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	var k: String = K[i]
	match st:
		0: zet(F.plek(k)); st = 1; t = 0.0
		1:
			if t < 1.5: return false
			eis(Z.wat().size() == 2 and F.ding.has("gevel_" + k), "%s: deur en gevelbord" % k); g.spel.e(); st = 2; t = 0.0
		2:
			if t < 3.5: return false
			eis(B.st == "in" and B.bew != null, "binnen, en er staat iemand"); _muren(); Z.ding(naar("zk_balie")); eis(g.spel.keuzes.size() >= 2, "%d keuzes aan de balie" % g.spel.keuzes.size()); g0 = F.geld; st = 3; t = 0.0
			eis(kies({"klacht": "Een klacht kopen", "woede": "Tien euro", "opslag": "Nee", "kip": "Een les", "dummy": "Hoe"}[k]), "gekozen")
		3:
			if k == "kip" and B.pin.visible and absf(B.pin.x - B.pin.doel) < .02: B.pin_e()
			if t < 9.0: return false
			match k:
				"klacht": eis(Z.klachten.size() == 1 and F.geld == g0 - 5.0, "je hebt een klacht"); Z._balie(); kies("Een klacht inleveren")
				"woede": eis(Z.huur, "je mag"); for q in B.dingen: if q.k == "zk_stuk": Z.ding(q)
				"opslag": for q in B.dingen: if q.k == "zk_box": Z.ding(q)
				"kip": eis(Z.haan_dag == g.dag.dag, "geslaagd voor kip"); Z.slag(g.jebbe.position)
				"dummy": Z._dummy(); kies("Gaan zitten")
			st = 4; t = 0.0
		4:
			if t < 9.0: return false
			match k:
				"klacht": eis(F.geld == g0 - 3.0 and Z.klachten.is_empty(), "en ingeleverd")
				"woede": eis(Z.kapot_nog == 0 and g.spel.keuzes.size() == 3, "alles kapot, lucht dat op?"); kies("Nee")
				"opslag": eis(F.geld == g0 + 15.0, "box zeven was van jou")
				"dummy": eis(F.geld == g0 + 30.0 and B.st == "in", "dertig euro")
			g.spel._kies([]); B.eruit(); st = 5; t = 0.0
		5:
			if t < 2.0: return false
			var hy: float = g.Wereld.hoogte(g.jebbe.position); eis(absf(g.jebbe.position.y - hy) < .15 and absf(g.jebbe.gy - hy) < .15, "met je voeten op de grond")
			for m in g.find_children("*", "Skeleton3D", true, false):
				var q: Vector3 = m.global_position; if m.is_visible_in_tree() and q.distance_to(g.jebbe.position) < 25.0 and absf(q.y - g.Wereld.hoogte(q)) > .6: print("FOUT zwevend  ", k, " ", q - g.jebbe.position, " ", m.get_path())
			eis(B.st == "" and Vector2(g.jebbe.position.x, g.jebbe.position.z).distance_to(F.plek(k)) < 2.5 and B.zaak == "", "weer buiten"); i += 1; st = 0
	return false

func _muren() -> void:
	var o: Vector3 = B.O; var mis := ""
	for r in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		for e in [-.6, -.1, .4, .8]:
			var ha := Vector2(B.W, B.D) * .5; var u: Vector3 = o + Vector3(absf(r.y) * ha.x * e, 0, absf(r.x) * ha.y * e)
			for k_ in 160: u = g.wereld.duw_uit(u + Vector3(r.x, 0, r.y) * .06, .3)
			if absf(u.x - o.x) > ha.x - .15 or absf(u.z - o.z) > ha.y - .15: mis += " %s %.1f->%s" % [r, e, Vector2(u.x - o.x, u.z - o.z)]
	eis(mis == "", "muren" + mis)
