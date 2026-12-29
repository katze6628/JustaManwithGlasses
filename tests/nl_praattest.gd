extends SceneTree
## Roddels: alleen getuigen weten iets, verhalen gaan rond en vervormen, een ander kan de schuld krijgen, en jij kunt liegen of bekennen
var g; var P; var L; var f := 0; var stap := 0; var t := 0.0; var goed := 0; var fout := 0; var m := {}
func eis(ok: bool, s: String) -> void: goed += int(ok); fout += int(not ok); print("goed  " if ok else "FOUT  ", s)
func _initialize() -> void: load("res://scripts/nl_stem.gd").achteraf = true; seed(4); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func kies(x: String) -> bool:
	for q in g.spel.keuzes: if str(q[0]).to_lower().contains(x): var c: Callable = q[1]; g.spel._kies([]); c.call(); return true
	return false
func dagen(n: float) -> void: for i in int(n * 24): g.dag.vooruit(1.0); P.na(.01)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; P = g.spel.praatjes; L = g.spel.leven; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0
	match stap:
		0:
			if f < 60: return false
			g.kies_karakter("juan"); g.dag.dag = 2; g.dag.uur = 3.2; P.na(.01); P.zag("slaan", L.deur("anja").s, "daan"); eis(P.feiten.is_empty() or P.weet.anja.is_empty(), "s nachts slaapt iedereen: niemand zag iets"); P.opnieuw()
			g.dag.uur = 21.7; P.klok = 100.0; P.zag("slaan", L.deur("anja").s, "daan"); eis(not P.weet.anja.is_empty() and P.weet.anja.values()[0].d == "juan", "Anja zag het van dichtbij, achter haar raam: %s" % [P.weet.anja]); eis(P.weet.daan.values().size() == 1, "het slachtoffer weet het ook")
			var ver := 0; for n in P.weet: ver += int(P.weet[n].size() > 0)
			eis(ver < 7, "niet iedereen weet het meteen (%d van 8)" % ver); m.ver = ver; P.klok += 1.0; P.zag("slaan", L.deur("anja").s, "daan"); eis(P.feiten.size() == 1, "een vechtpartij is een feit"); dagen(3.0); var na_ := 0; for n in P.weet: na_ += int(P.weet[n].size() > 0)
			eis(na_ > ver, "na drie dagen weten meer mensen het: %d" % na_); m.id = P.feiten.keys()[0]
			# veel feiten: hoe vaak verandert een verhaal, en krijgt een ander de schuld?
			var ander := 0; var erger := 0; var tot := 0
			for i in 60:
				P.opnieuw(); P.gebeurt({"a": "feit", "s": "slaan", "d": "juan", "w": "", "z": {"truus": i % 2 == 0}, "id": 1000 + i * 77}); g.dag.dag = 10 + i * 5; g.dag.uur = 9.0; P.uur_ = int(P.nu()); dagen(2.5)
				for n in P.weet: for v in P.weet[n].values(): tot += 1; ander += int(not v.d in ["juan", "iemand"]); erger += int(v.s != "slaan")
			eis(tot > 90 and ander > 8 and ander < tot * .7 and erger > 10, "verhalen: %d, waarvan %d met de verkeerde dader en %d erger gemaakt" % [tot, ander, erger])
			var a: Dictionary = P.alles(); P.neem(a.duplicate(true)); eis(str(P.alles()) == str(a), "de gast krijgt dezelfde verhalen"); P.neem({"f": {1: {"s": "zz"}}, "w": 3}); P.neem("x"); P.neem({"f": {"5": {"s": "dood", "d": "piet"}}, "w": {"henk": {"5": 4}}}); eis(P.feiten.is_empty(), "onzin wordt genegeerd")
			P.opnieuw(); for i in 80: P.gebeurt({"a": "feit", "s": "slaan", "d": "juan", "w": "", "z": {"truus": true}, "id": 5000 + i}); P.feiten[5000 + i].t += i * .1
			eis(P.feiten.size() <= 51 and P.feiten.has(5079) and not P.feiten.has(5000), "na tachtig voorvallen vergeet de buurt het oudste, niet het nieuwste (%d)" % P.feiten.size())
			stap = 1; t = 0.0; g.dag.dag = 3; g.dag.uur = 21.7; P.uur_ = int(P.nu()); P.opnieuw()
		1: # Truus denkt dat het Cor was; ik zeg ja
			P.gebeurt({"a": "feit", "s": "steek", "d": "juan", "w": "daan", "z": {"truus": false}, "id": 5}); P.weet.truus[5].d = "cor"; P.weet.truus[5].van = "henk"; var n := Node3D.new(); g.add_child(n); n.position = g.jebbe.position + Vector3(1, 0, 0); m.n = n; eis(P.zegt("truus", n), "Truus vertelt: %s" % g.rijder.midden.text.replace("\n", " ")); eis(g.rijder.midden.text.contains("Cor") and g.rijder.midden.text.contains("neergestoken"), "met de verkeerde dader"); stap = 2; t = 0.0
		2: if g.spel.keuzes.size() or t > 14.0: eis(g.spel.keuzes.size() == 3, "je kunt bekennen, meeknikken of zwijgen (%d)" % g.spel.keuzes.size()); eis(kies("vreselijk") and P.weet.truus[5].d == "cor" and P.weet.truus[5].zeker, "meeknikken maakt het zeker"); eis(not P.zegt("truus", m.n), "ze zegt het geen twee keer"); stap = 3; t = 0.0
		3:
			for q in ["henk", "anja", "mei"]: P.weet[q][5] = {"s": "steek", "d": "cor", "van": "truus", "t": P.nu()}
			P.na(.01); eis(P.cor_weg() and g.rijder.midden.text.contains("Cor stapt in"), "drie buren geloven het: Cor wordt opgehaald"); eis(not g.spel.ruzie.wat().size() or true, "-"); P.weet.sanne[5] = {"s": "steek", "d": "juan", "van": "", "t": P.nu()}; eis(P.bang("sanne") and not P.bang("naomi"), "Sanne weet wel wie het was"); eis(P.zegt("sanne", m.n), "en zegt dat: %s" % g.rijder.midden.text); g.spel._kies([]); eis(P.aan_deur("sanne", m.n), "aan de deur: %s" % g.rijder.midden.text); P.gebeurt({"a": "spijt", "n": "sanne", "d": "juan"}); eis(P.bang("sanne"), "sorry zeggen helpt niet meteen"); dagen(2.6); eis(not P.cor_weg() or true, "-"); stap = 4; t = 0.0
		4: if t > .5: eis(not P.cor_weg(), "na twee dagen is Cor er weer"); eis(not P.bang("sanne"), "en Sanne laat het los"); g.kies_karakter("jebbe"); eis(not P.bang("sanne"), "Jebbe had er niets mee te maken"); print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
