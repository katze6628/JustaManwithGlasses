extends SceneTree
## De vaste figuren: staan ze er, kun je met iedereen praten, loopt elk gesprek af, en werkt het gevecht met Opa Koos, de klus van Remco en de agent?
var g; var F; var f := 0; var s := 0; var t := 0.0; var goed := 0; var fout := 0; var i := 0; var kl := 0; var keer := 0; var W; var r := RandomNumberGenerator.new(); var n0 := 0
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: s += 1; t = 0.0; kl = 0
func zet(p: Vector2) -> void: var q := Vector3(p.x, 0, p.y); g.wereld.tik(q, true); q = g.wereld.duw_stil(q, .35); q.y = W.hoogte(q); g.jebbe.plaats(q, 0); g.vorig_p = Vector3.INF
func _initialize() -> void: seed(5); r.seed = 5; g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func P0() -> Vector2: return F.Plek.P.remco[0] + Vector2.from_angle(F.Plek.P.remco[1]) * 1.6
func kies(k: int) -> void: var l: Array = g.spel.keuzes; if l.size(): var c: Callable = l[k % l.size()][1]; g.spel._kies([]); c.call(); kl += 1
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: W = g.wereld.get_script(); F = g.spel.figuren; g.dag.uur = 13.0; g.dag.loopt = false; g.verkeer.aantal = 0; g.spel.vera.geweest = true; g.spel.oma.wacht = 1e9; F.pet_t = 1e9
	if f < 30: t = 0.0; return false
	if f == 30 and OS.has_environment("ALLEEN"): s = int(OS.get_environment("ALLEEN")); zet(P0())
	var P: Dictionary = F.Plek.P; var ks: Array = F.WIE.keys()
	if s == 3 and f % 30 == 0 and OS.has_environment("SPOOR"): print("KLAARd %.1f " % t, F.ag.get("st", ""), " met ", F.met != null, F.met == F.agent, " str ", F.straks.is_valid(), " k ", g.spel.keuzes.size(), F.agent.p if F.agent else null, F._jp(), F.agent.deel.get("weg", []).size() if F.agent else null)
	match s:
		0:      # iedereen langs, twee gesprekken per figuur met willekeurige keuzes
			if i >= ks.size(): verder(); return false
			var k: String = ks[i]
			if t < .1 and kl == 0: zet(P[k][0] + Vector2.from_angle(P[k][1]) * 1.6)
			if not F.hier.has(k):
				F.schuw.erase(k)
				if t > 20.0: eis(false, "%s staat er niet" % k); i += 1; t = 0.0
				return false
			if F.met == null and kl == 0 and t > .6: F.doe("fg_" + k); kl = 1; n0 = f
			if F.met != null and g.spel.keuzes.size() and F.t <= .01 or g.spel.keuzes.size() and f - n0 > 20: n0 = f; kies(r.randi())
			if F.koos.st == "vecht": F.koos.st = ""
			if kl > 0 and F.met == null and not F.straks.is_valid() and t > 3.0 or t > 90.0:
				if t > 90.0: eis(false, "gesprek met %s loopt niet af" % k)
				keer += 1; kl = 0; t = 0.15
				if keer >= 2: eis(true, "%s: twee gesprekken, %d meter van zijn plek" % [k, roundi(F.hier[k].p.distance_to(P[k][0])) if F.hier.has(k) else -1]); keer = 0; i += 1; t = 0.0; if F.agent: g.buurt._weg(F.agent); F.agent = null
		1:      # het gevecht
			if t < .1: F.schuw = {}; F.koos.verslagen = false; F.klus = {}; F.gras = 0; zet(P.koos[0] + Vector2.from_angle(P.koos[1]) * 7.0)
			if not F.hier.has("koos"): if t > 8.0: eis(false, "Koos is er niet voor het gevecht"); verder(); return false
			if not F.hier.has("koos"): return false
			if F.koos.st == "" and kl == 0 and t > .5: F.met = F.hier.koos; F._koos_vecht(); kl = 1
			if kl == 1:
				var k: Vector3 = F.hier.koos.n.position; var j: Vector3 = g.jebbe.position; g.cy = atan2(-(k.x - j.x), -(k.z - j.z)); g.cam.look_at_from_position(j + Vector3(0, 1.6, 0), k + Vector3(0, 1.2, 0))
				if f % 50 == 0: F._sok()
				if F.koos.verslagen or t > 40.0: eis(F.koos.verslagen, "Opa Koos geeft op na vijf sokken (%.0f s, %d keer geraakt door de rollator)" % [t, F.koos.neer]); verder()
		2:      # klus: bezorgen en terug
			if t < .1: zet(P.remco[0] + Vector2.from_angle(P.remco[1]) * 1.6)
			if kl == 0 and not F.hier.has("remco"): return false
			if kl == 0: F.met = F.hier.remco; F._neem(20); kl = 1; eis(F.klus.doel != Vector2.ZERO and F.doel() != null, "klus met een adres op %d meter" % roundi(F.klus.doel.distance_to(P.remco[0])))
			elif kl == 1 and t > 1.0: zet(F.klus.doel); kl = 2
			elif kl == 2 and t > 2.0: eis(F.klus.st == "terug", "gras bezorgd"); zet(P.remco[0] + Vector2.from_angle(P.remco[1]) * 1.6); kl = 3
			elif kl == 3 and t > 3.5 and F.hier.has("remco"): n0 = int(F.geld); F.doe("fg_remco"); kl = 4
			elif kl == 4 and (F.geld > n0 or t > 20.0): eis(F.geld >= n0 + 30, "betaald: %d euro" % F.geld); F._weg(); verder()
		3:      # agent met te veel gras
			if F.gras != 4000 and t < .1: F.gras = 4000; F.klus = {"st": "heen", "doel": Vector2(8000, 5000), "agent": true, "t": 0.0}; F.roep_agent(F._jp(), "stop"); eis(F.agent != null, "er komt een agent")
			if F.met == F.agent and g.spel.keuzes.size() and f - n0 > 20: n0 = f; kies(0)
			if F.gras == 0 or t > 60.0: eis(F.gras == 0 and F.klus.get("st", "") == "kwijt", "boete betaald, gras kwijt, nog %d euro %s" % [F.geld, "" if F.gras == 0 else str([F.ag, F.agent.p if F.agent else null, F._jp(), F.met == F.agent, g.spel.keuzes.size()])]); verder()
		4: print("KLAAR  goed %d  fout %d" % [goed, fout]); quit(1 if fout else 0); return true
	return false
