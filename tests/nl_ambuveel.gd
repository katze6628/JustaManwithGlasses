extends SceneTree
## Zeven slachtoffers bij elkaar: een ambulance neemt er vijf mee, daarna komt er pas een tweede
var g; var f := 0; var t := 0.0; var l: Array = []; var ritten := 0; var was = null; var tegelijk := 0; var mee := []; var goed := 0; var fout := 0
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func _initialize() -> void: seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var A = g.spel.ambu
	if f == 4: g.dag.uur = 14.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen(); g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.verkeer.aantal = 6; g.spel.oma.wacht = 1e9; g.spel.vera.geweest = true; g.jebbe.plaats(Vector3(-5, 0, 30), 0); g.vorig_p = Vector3.INF; g.wereld.tik(g.jebbe.position, true)
	if f == 40:
		var i := 0
		for n in ["henk", "anja", "els", "kees", "mei", "daan", "lotte"]: var p := Vector2(-3.8 - (i % 2) * .8, 14 + i * 3.4); var L = g.buurt._maak_loper(n, 5, ""); L.p = p; L.h = g.Wereld.hoogte(Vector3(p.x, 0, p.y)); L.n.position = Vector3(p.x, L.h, p.y); g.buurt.lopers.append(L); g.buurt._houding(L, .016); var s = g.buurt.omver(L, null, Vector3(.4, .3, .3)); s.gebeld = .1; s.set_meta("getest", true); l.append(s); i += 1
	if f < 42: return false
	var z: int = g.verkeer.wagens.filter(func(w): return w.lijf.get_node_or_null("zwaai") != null and w.spoed).size(); tegelijk = maxi(tegelijk, z)
	if A.r != null and was != A.r.w: was = A.r.w; ritten += 1; print("rit ", ritten, " op ", snappedf(t, 1.0))
	if A.r != null and A.r.st == "weg" and mee.size() < ritten: mee.append(A.r.get("n", 0)); print("weg met ", mee[-1], " op ", snappedf(t, 1.0))
	if mee.size() == 1 and not has_meta("een"): set_meta("een", true); eis(mee[0] == 5, "de eerste neemt er vijf mee (%d)" % mee[0])
	if mee.size() >= 2 or t > 900.0: eis(ritten == 2 and mee.size() == 2 and mee[1] == 2, "de tweede neemt de rest (%s)" % [mee]); eis(tegelijk <= 1, "nooit twee tegelijk"); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
