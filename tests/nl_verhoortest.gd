extends SceneTree
## Het verhoor: brief, vragen, uitslag, tijd die verstrijkt, en wat de buurt daarna weet
var g; var P; var V; var f := 0; var stap := 0; var t := 0.0; var goed := 0; var fout := 0; var dag0 := 0
func eis(ok: bool, s: String) -> void: goed += int(ok); fout += int(not ok); print("goed  " if ok else "FOUT  ", s)
func _initialize() -> void: seed(4); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func druk(i: int) -> void: g.spel.toets(KEY_1 + i)
func maak(d: String) -> void:
	P.opnieuw(); P.oproep_t = {}; g.dag.dag = 5; g.dag.uur = 10.0; P.uur_ = int(P.nu()); P.gebeurt({"a": "feit", "s": "steek", "d": d, "w": "daan", "z": {"truus": true, "henk": true, "anja": true, "mei": true}, "id": 9}); P.feiten[9].t -= 24.0; P.vraag_t = 0.0
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; P = g.spel.praatjes; V = P.verhoor; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0
	match stap:
		0: if f > 60: g.kies_karakter("juan"); maak("juan"); P.weet.truus.clear(); P.weet.henk.clear(); stap = 1; t = 0.0
		1:
			if t < 1.0: return false
			eis(g.spel.keuzes.is_empty(), "twee buren is te weinig voor een brief"); maak("juan"); stap = 2; t = 0.0
		2: if g.spel.keuzes.size() or t > 5.0: eis(g.spel.keuzes.size() == 2, "een brief: gaan of niet gaan"); druk(1); eis(not V.open_, "niet gaan kan"); P.vraag_t = 0.0; stap = 3; t = 0.0
		3: if t > 4.0: eis(g.spel.keuzes.is_empty(), "en dan heb je een dag rust"); g.dag.vooruit(24.0); P.uur_ = int(P.nu()); P.vraag_t = 0.0; stap = 4; t = 0.0
		4: if g.spel.keuzes.size() or t > 5.0: eis(g.spel.vraag_t > 0.0, "tweede brief"); druk(0); eis(V.open_ and V.visible, "het verhoor begint"); stap = 5; t = 0.0
		5: if V.fase == "keus" or t > 20.0: eis(V.keuzes.size() == 3, "waar was u: %.1f s" % t); eis(g.spel.toets(KEY_G) and g.spel.keuzes.is_empty(), "andere toetsen doen nu niets"); druk(1); eis(V.mijn.waar == "thuis" and V.fase == "waar3", "liegen: %s" % V.zin.text); stap = 6; t = 0.0
		6: if V.fase == "keus" or t > 20.0: eis(V.keuzes.size() == 3, "alleen: ik, Cor of zwijgen (%d)" % V.keuzes.size()); druk(1); stap = 7; t = 0.0
		7: if V.fase == "keus" or t > 20.0: eis(V.keuzes.size() == 3 and V.keuzes[1][0].contains("Ik was het"), "je kunt er nog op terugkomen"); dag0 = g.dag.dag; druk(0); stap = 8; t = 0.0
		8: if V.fase == "slot" or t > 20.0: eis(V.zin.text.contains("Cor") and P.cor_weg(), "Cor krijgt de schuld"); eis(g.dag.dag == dag0, "en jij mag gaan"); stap = 9; t = 0.0
		9: if not V.open_ or t > 20.0: eis(not V.visible, "daarna ga je gewoon verder na %.1f s" % t); P.vraag_t = 0.0; stap = 10; t = 0.0
		10: if t > 2.0: eis(g.spel.keuzes.is_empty(), "de zaak is dicht, geen nieuwe brief"); maak("juan"); V.begin(9); V._wd("juan"); dag0 = g.dag.dag; stap = 11; t = 0.0
		11:
			if V.fase != "slot" and t < 30.0: return false
			eis(g.dag.dag == dag0 + 4, "bekennen: vier dagen later (%d)" % (g.dag.dag - dag0)); P.na(.01); eis(not P.bang("truus") and P.weet.truus[9].zeker, "Truus weet het zeker, maar groet weer")
			var U: Callable = V.uitslag
			eis(U.call("juan", "juan", "niets", "niets", 2, "steek").zin == "zwijgt" and U.call("juan", "juan", "niets", "niets", 5, "steek").zin == "getuigen", "samen zwijgen werkt, tenzij de buurt praat"); eis(U.call("juan", "jebbe", "niets", "juan", 1, "steek") == {"dagen": 2, "zin": "verklikt"}, "de ander noemt jou"); eis(U.call("jebbe", "juan", "juan", "niets", 1, "steek").zin == "klikker" and U.call("juan", "juan", "jebbe", "niets", 1, "steek").zin == "gelogen", "klikken en liegen zijn niet hetzelfde"); eis(U.call("jebbe", "juan", "jebbe", "niets", 1, "dood") == {"dagen": 14, "zin": "voor_ander"}, "de schuld op je nemen voor de ander")
			for z in V.SLOT: V.einde = {"dagen": 2, "zin": z}; V.mijn = {"eind": "niets"}; V.id = 9; V._slot(); eis(not V.zin.text.contains("%s"), "slottekst %s" % z)
			print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
