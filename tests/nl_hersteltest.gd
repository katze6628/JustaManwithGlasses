extends SceneTree
## Letsel blijft: gips, krukken en verband, thuisblijven van het werk, langzamer lopen, en na weken weer beter
var g; var H; var L; var P; var f := 0; var stap := 0; var t := 0.0; var goed := 0; var fout := 0; var w; var m := {}
func eis(ok: bool, s: String) -> void: goed += int(ok); fout += int(not ok); print("goed  " if ok else "FOUT  ", s)
func _initialize() -> void: load("res://scripts/nl_stem.gd").achteraf = true; seed(4); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; H = g.spel.herstel; L = g.spel.leven; P = g.spel.praatjes; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0
	match stap:
		0:
			if f < 60: return false
			g.dag.dag = 2; g.dag.uur = 11.0; P.uur_ = int(P.nu()); eis(L.stand("anja", 11.0, 2).waar == "weg", "Anja is op haar werk")
			for z in [["arm0", "arm"], ["pols1", "arm"], ["enkel0", "been"], ["dij1", "been"], ["kaak", "hoofd"], ["milt", "romp"], ["borst", "romp"], ["vinger0", "arm"]]: if H.soort(z[0]) != z[1]: eis(false, z[0])
			var q := g.jebbe.position + Vector3(2.5, 0, 0) as Vector3; w = g.buurt._maak_loper("anja", 5, ""); w.p = Vector2(q.x, q.z); w.vast = true; g.buurt.lopers.append(w); g.buurt._houding(w, .016); w.n.position = q; var s = g.buurt.omver(w, null, Vector3(1, 0, 0)); s.breek_arm(1); s._zet("been0", 2, "Onderbeen links", "gebroken", "bumper", 5.0); s.set_meta("schuld", true); m.s = s; s.bewust = 1.0; stap = 1; t = 0.0
		1:
			if not m.s.klaar_ and t < 14.0: return false
			g.spel.schuld.let_op(m.s); eis(not H.heeft("anja", "arm"), "gips komt pas als je er niet bij bent"); H.meteen(); print(m.s.dood, " ", m.s.klaar_, " ", m.s.letsel.keys()); eis(H.heeft("anja", "arm") and H.heeft("anja", "been") and int(H.l.anja.armk) == 1 and int(H.l.anja.beenk) == 0, "gebroken arm rechts en been links onthouden: %s" % [H.l]); eis(L.stand("anja", 11.0, 2).waar == "thuis" and L.stand("anja", 18.7, 2).waar != "thuis", "ze werkt niet, maar moet wel boodschappen doen"); eis(H.traag("anja") < .5, "op krukken half zo snel")
			g.buurt._slacht_weg(m.s) if g.buurt.has_method("_slacht_weg") else null; for z in g.buurt.slacht.duplicate(): g.buurt.slacht.erase(z); z.queue_free()
			H.erbij("henk", {"hoofd": 1}); H.erbij("mei", {"romp": 1}); H.erbij("piet", {"arm": 1}); H.erbij("truus", {"arm": 1, "armk": 0}); H.meteen(); eis(not H.l.has("piet"), "alleen bewoners"); m.l = []
			for n in ["anja", "henk", "mei", "truus"]: var x = L._maak(n, {"waar": "voor", "leg": 1}, Vector2(-5.5, 28.0 + m.l.size() * 2)); x.dir = Vector2(1, 0); x.deel["bezoek_t"] = L.klok + 999.0; m.l.append(x)
			g.jebbe.plaats(Vector3(-3, 0, 31), 0.0); stap = 2; t = 0.0
		2:
			if t < .6: return false
			for i in 4: g.buurt._houding(m.l[i], .016)
			eis(m.l[0].deel.hsn.has("arm") and m.l[0].deel.hsn.has("kruk0") and m.l[0].deel.hsn.has("voet"), "gips, mitella en krukken"); eis(m.l[1].deel.hsn.has("hoofd") and m.l[2].deel.hsw == ["romp0"], "verband om het hoofd, hand op de ribben")
			var a = m.l[3]; var tr: Transform3D = a.deel.hsn.arm.transform; eis(tr.origin.distance_to(a.mens.loc[6] * a.mens.maat) < .01 and tr.origin.is_finite() and (tr * Vector3(0, .245, 0)).distance_to(a.mens.loc[7] * a.mens.maat) < .02, "het gips loopt van elleboog tot pols")
			var k: Transform3D = m.l[0].deel.hsn.kruk1.transform; eis(absf((k * Vector3(0, -.80, 0)).y) < .06, "de kruk staat op de grond: %.3f" % (k * Vector3(0, -.80, 0)).y)
			P.opnieuw(); eis(H.zegt("anja", m.l[0].n) and g.rijder.midden.text.contains("Twaalf treden"), g.rijder.midden.text); var c: Dictionary = H.alles().duplicate(true); H.neem(c); eis(str(H.alles()) == str(c), "de gast en het opslagbestand krijgen hetzelfde"); H.neem({"henk": 3, "x": {}}); H.neem("zz"); eis(H.l.is_empty(), "onzin telt niet"); H.neem(c)
			g.dag.dag += 15; for i in 4: m.l[i].deel.erase("hsv"); g.buurt._houding(m.l[i], .016)
			eis(not H.heeft("anja", "arm") and H.heeft("anja", "been") and not m.l[0].deel.hsn.has("arm") and m.l[1].deel.hsn.is_empty(), "na twee weken: gips van de arm af, krukken nog niet"); g.dag.dag += 5; eis(not H.gewond("anja") and L.stand("anja", 11.0, 2).waar == "weg", "daarna werkt ze weer"); print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
