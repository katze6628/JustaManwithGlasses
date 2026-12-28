extends SceneTree
## Klanten, conditie, onderpis-zinnen, missieslot, en de rekenkant van de kamercode. Het verbinden zelf is apart getest met twee nagebouwde huizen.
var g; var f := 0; var goed := 0; var fout := 0
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func _initialize() -> void: g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 5: return false
	if f == 5:
		var S = g.spel; var Stem = S.Stem; var P = S.Pl; var gezien := {}; var vorig := ""; var dubbel := false
		for i in 60:
			var k: String = S._volgende_klant(); dubbel = dubbel or k == vorig; vorig = k; gezien[k] = 1; S.meld("dienst", {"k": k})
			if S.klant.naam != k or S.klant_n != k: eis(false, "klant klopt niet: " + k)
		eis(gezien.size() == 6 and not dubbel, "zes klanten, nooit twee keer dezelfde achter elkaar"); S.meld("dienst", {"k": "bestaat_niet"}); eis(S.klant_n == vorig, "onbekende klant wordt genegeerd")
		var mist := []
		for k in S.KLANTEN: for z in ["bestel", "kaneel", "bal", "sap", "bio", "waarom", "rekening", "nat", "stink"]: if Stem.st("film_%s_%s" % [k, z]) == null or not Stem.FILM[k].has(z): mist.append(k + "_" + z)
		for k in ["juan", "jebbe"]: for i in 7: if Stem.st("film_%s_pis%d" % [k, i]) == null: mist.append(k + str(i))
		eis(mist.is_empty(), "alle stemmen en teksten bestaan %s" % [mist]); S.dienst = 0; S.kok = 0
		S.uitkomst = ""; S.missie = 0; eis(S._mag_missie(), "missie van Ruby kan beginnen"); S.uitkomst = "opgegeten"; S.missie = 3; eis(not S._mag_missie(), "daarna niet meer"); S.missie = 0; eis(not S._mag_missie() and S.doel() == null, "ook niet na opnieuw opstarten")
		var C = S.conditie; C.fit = {"jebbe": 0.0, "juan": 0.0}; g.karakter = "jebbe"; C.lucht = 1.0; C.op = false; var n1 := 0
		while C.mag(true, .05): n1 += 1
		eis(absf(n1 * .05 - 9.0) < 1.5 and not C.mag(true, .05), "ongetraind rennen: %.0f s, dan buiten adem" % (n1 * .05)); var r := 0
		while C.op: C.mag(false, .05); r += 1
		eis(r * .05 < 8.0 and C.mag(true, .05), "na %.0f s weer rennen" % (r * .05))
		for i in 60: for q in 400: C.mag(q < 200, .05)
		C.lucht = 1.0; C.op = false; var n2 := 0
		while C.mag(true, .05): n2 += 1
		eis(n2 > n1 * 2, "getraind rennen: %.0f s" % (n2 * .05)); C.bewaar(); var was: float = C.fit.jebbe; C.fit.jebbe = 0.0; var c := ConfigFile.new(); c.load(C.PAD); eis(absf(float(c.get_value("conditie", "jebbe")) - was) < .001, "conditie wordt bewaard"); C.fit = {"jebbe": 0.0, "juan": 0.0}; C.bewaar()
		eis(g.RENNEN.jebbe * .72 < 3.8 * .92 and g.RENNEN.juan < g.RENNEN.jebbe, "rennen is langzamer dan elke fietser")
		var K = g.net.kamer; eis(K.nette_code(" abcd-2345 ") == "ABCD2345" and K.nieuwe_code().length() == 8, "code mag met streepje en kleine letters"); K._sleutels("ABCD2345"); var b: PackedByteArray = K._dicht({"x": "é", "n": 3}); eis(K._openen(b).get("x") == "é", "bericht heen en terug"); b[20] ^= 1; eis(K._openen(b).is_empty(), "geknoeid bericht geweigerd"); b[20] ^= 1; K._sleutels("ABCD2346"); eis(K._openen(b).is_empty(), "andere code kan het niet lezen")
		eis(K._openen(PackedByteArray([1, 2, 3])).is_empty() and K._deel("onzin").is_empty() and K._deel("1.2.3.4:80").is_empty() and K._deel("[2a02::1]:5000") == ["2a02::1", 5000], "onzin van buiten doet niks"); eis(not K.doe_mee("abc") and not K.bezig(), "te korte code")
		K.stop(); K.code = ""; print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
