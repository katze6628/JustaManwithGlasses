extends Node
## Wat er te doen is in de open wereld: werken bij De Uitbuiter, de parkieten van Ruby, en samen iemand onderplassen. Plus het vraagmenu (G), de telefoon en de opdracht op het scherm.
## Bij samen spelen gaan alle gebeurtenissen naar beide kanten (gebeurt), en de filmscenes ook.
const Vies := preload("res://scripts/nl_vies.gd"); const Pl := preload("res://scripts/nl_plekken.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const Kar := preload("res://scripts/karakters.gd"); const O_ := preload("res://scripts/nl_menudelen.gd"); const Kaart := preload("res://scripts/nl_kaart.gd"); const Film := preload("res://scripts/nl_film.gd")
const PAD := "user://missies.cfg"; const OPDR := ["schijt", "pis", "kots"]; const OPDR_T := {"schijt": "Schijt in het eten", "pis": "Pis in het glas", "kots": "Kots de klant onder"}; const FILMS := ["schijt", "pis", "kots", "nat", "braden", "pot", "choco", "slacht"]
var g; var vies: Node3D; var film; var kaart; var klant; var gast; var knecht; var bezoek; var ruby; var vogels: Array = []; var piet; var aanwezig := false; var klok := 0.0
# restaurant: 0 dicht, 1 klant zit, 2 bord vast, 3 opdracht binnen, 4 gewoon serveren
const KLANTEN := {"henk": Color(.16, .20, .13), "anja": Color(.52, .14, .22), "mehmet": Color(.12, .16, .24), "naomi": Color(.62, .42, .10), "daan": Color(.10, .28, .22), "mei": Color(.30, .30, .33)}; var klant_n := "henk"
var dienst := 0; var opdracht := ""; var wacht := 0.0; var beurt := 0; var fooi := 0; var bord; var kok := 0      # kok = wie er dienst heeft (netwerknummer, 0 = niemand)
# missie: 0 nog niet begonnen, 1 vangen, 2 naar de barbecue, 3 opgegeten, 4 vrijgelaten
var missie := 0; var vangst := 0; var uitkomst := ""; var ruby_t := 0.0; var ruby_kijkt := false; var afgeleid := 0.0; var betrapt := 0.0
# pietje: 0 op haar schouder, 1 in iemands hand, 2 bruin in iemands hand, 3 weggevlogen
var piet_s := 0; var piet_van := 0; var piet_t := 0.0
var paneel: PanelContainer; var p_kop: Label; var p_tekst: Label; var gsm: PanelContainer; var gsm_wie: Label; var gsm_t: Label; var gsm_tijd := 0.0; var lijst: PanelContainer; var l_box: VBoxContainer; var keuzes: Array = []; var vraag_t := 0.0; var gevraagd := {}; var stand_naar := {}
var aap; var navi; var licht; var schepen; var borden; var uitb; var pers; var stil; var race; var binnen; var zaken; var leven; var praatjes; var herstel; var verhaal; var klap; var rontgen; var straat; var buur; var los; var ambu; var duiven; var pakket; var orgel; var radio; var oma; var sloop; var vera; var psyche; var lading; var batterij; var krant; const Scheet := preload("res://scripts/nl_scheet.gd"); var scheet; const Plas := preload("res://scripts/nl_plas.gd"); var plassen; const Slager := preload("res://scripts/nl_slager.gd"); var slager; const KarS := preload("res://scripts/nl_kar.gd"); var kar; const Ruzie := preload("res://scripts/nl_ruzie.gd"); var ruzie; const Conditie := preload("res://scripts/nl_conditie.gd"); var conditie; const Geweld := preload("res://scripts/nl_geweld.gd"); var geweld; const Fietsroof := preload("res://scripts/nl_fietsroof.gd"); var fiets; const Sloot := preload("res://scripts/nl_sloot.gd"); var sloot; const Schuld := preload("res://scripts/nl_schuld.gd"); var schuld; var figuren; var trein; var overal      # overal: viezigheid die buiten het bedrijventerrein ook zichtbaar is
func start(m) -> void:
	g = m; name = "spel"; vies = Vies.new(); g.add_child(vies); stil = preload("res://scripts/nl_stil.gd").new(); stil.name = "stil"; add_child(stil); stil.start(m, self); leven = preload("res://scripts/nl_leven.gd").new(); leven.name = "leven"; add_child(leven); leven.start(m, self); herstel = preload("res://scripts/nl_herstel.gd").new(); herstel.name = "herstel"; add_child(herstel); herstel.start(m, self); verhaal = preload("res://scripts/nl_verhaal.gd").new(); verhaal.name = "verhaal"; add_child(verhaal); verhaal.start(m, self); klap = preload("res://scripts/nl_klap.gd").new(); klap.name = "klap"; add_child(klap); klap.start(m, self); rontgen = preload("res://scripts/nl_rontgen.gd").new(); rontgen.name = "rontgen"; add_child(rontgen); rontgen.start(m, self); straat = preload("res://scripts/nl_straat.gd").new(); straat.name = "straat"; add_child(straat); straat.start(m, self); buur = preload("res://scripts/nl_buur.gd").new(); buur.name = "buur"; add_child(buur); buur.start(m, self); los = preload("res://scripts/nl_los.gd").new(); los.name = "los"; add_child(los); los.start(m, self); aap = preload("res://scripts/nl_aap.gd").new(); aap.name = "aap"; add_child(aap); aap.start(m, self); ambu = preload("res://scripts/nl_ambulance.gd").new(); ambu.name = "ambu"; add_child(ambu); ambu.start(m, self); duiven = preload("res://scripts/nl_vogels.gd").new(); duiven.name = "duiven"; add_child(duiven); figuren = preload("res://scripts/nl_figuren.gd").new(); figuren.name = "figuren"; add_child(figuren); figuren.start(m, self); race = preload("res://scripts/nl_race.gd").new(); race.name = "race"; add_child(race); race.start(m, self); binnen = preload("res://scripts/nl_binnen.gd").new(); binnen.name = "binnen"; add_child(binnen); binnen.start(m, self); zaken = preload("res://scripts/nl_zaken.gd").new(); zaken.name = "zaken"; add_child(zaken); zaken.start(m, self); trein = preload("res://scripts/nl_trein.gd").new(); trein.name = "trein"; add_child(trein); trein.start(m, self); g.verkeer.trein = trein; duiven.start(m, self); pakket = preload("res://scripts/nl_pakket.gd").new(); pakket.name = "pakket"; add_child(pakket); pakket.start(m, self); orgel = preload("res://scripts/nl_orgel.gd").new(); orgel.name = "orgel"; add_child(orgel); orgel.start(m, self); radio = preload("res://scripts/nl_radio.gd").new(); radio.name = "radio"; add_child(radio); radio.start(m, self); oma = preload("res://scripts/nl_oma.gd").new(); oma.name = "oma"; add_child(oma); oma.start(m, self); sloop = preload("res://scripts/nl_sloperij.gd").new(); sloop.name = "sloop"; add_child(sloop); sloop.start(m, self); vera = preload("res://scripts/nl_vera.gd").new(); vera.name = "vera"; add_child(vera); vera.start(m, self); lading = preload("res://scripts/nl_lading.gd").new(); lading.name = "lading"; add_child(lading); lading.start(m, self); batterij = preload("res://scripts/nl_batterij.gd").new(); batterij.name = "batterij"; add_child(batterij); batterij.start(m, self); praatjes = preload("res://scripts/nl_praatjes.gd").new(); praatjes.name = "praatjes"; add_child(praatjes); praatjes.start(m, self); krant = preload("res://scripts/nl_krant.gd").new(); krant.name = "krant"; add_child(krant); krant.start(m, self); overal = Vies.new(); g.add_child(overal); film = Film.new(); add_child(film); film.start(g, self); _hud(); var c := CanvasLayer.new(); c.layer = 7; add_child(c); kaart = Kaart.new(); c.add_child(kaart); kaart.start(g); scheet = Scheet.new(); c.add_child(scheet); scheet.start(g, self); plassen = Plas.new(); c.add_child(plassen); plassen.start(g, self); slager = Slager.new(); add_child(slager); slager.start(g, self); kar = KarS.new(); add_child(kar); kar.start(g, self); ruzie = Ruzie.new(); ruzie.name = "ruzie"; c.add_child(ruzie); c.name = "beeld"; ruzie.start(g, self); conditie = Conditie.new(); c.add_child(conditie); conditie.start(g, self); fiets = Fietsroof.new(); add_child(fiets); fiets.start(g, self); sloot = Sloot.new(); add_child(sloot); sloot.start(g, self); geweld = Geweld.new(); c.add_child(geweld); geweld.start(g, self); schuld = Schuld.new(); c.add_child(schuld); c.move_child(schuld, 0); schuld.start(g, self); psyche = preload("res://scripts/nl_psychose.gd").new(); psyche.name = "psyche"; schuld.get_parent().add_child(psyche); psyche.start(m, self); g.buurt.schuld = schuld
	klant = _figuur("henk", Color(.16, .20, .13), Pl.KLANT, 0.0); klant.zit = 1.0; gast = _figuur("truus", Color(.24, .10, .16), Pl.GAST, 0.0); gast.zit = 1.0; knecht = _figuur("juan", Color(.2, .2, .2), Pl.KNECHT, PI / 2); bezoek = _figuur("jebbe", Color(.2, .2, .2), Pl.HOEK, 0.0); bezoek.zit = 1.0; bezoek.telefoon = 1.0; ruby = _figuur("sanne", Color(.62, .16, .30), Pl.RUBY, PI / 2); ruby.naam = "ruby"
	uitb = preload("res://scripts/nl_uitbuiter.gd").new(); uitb.name = "uitbuiter"; add_child(uitb); uitb.start(m, self); uitb.barman = _figuur("kees", Color(.02, .02, .025), Pl.UO + Vector3(23.5, 0, 10.2), PI / 2); uitb.barman.naam = "barman"
	for q in [["mehmet", Color(.10, .13, .20), Vector3(19.37, 0, .18), PI / 2], ["anja", Color(.28, .10, .12), Vector3(17.73, 0, 1.01), -PI / 2], ["bram", Color(.14, .16, .10), Vector3(18.0, 0, -12.66), PI]]: var x_ = _figuur(q[0], q[1], Pl.UO + q[2], q[3]); x_.zit = 1.0; uitb.gasten.append(x_)
	pers = preload("res://scripts/nl_personeel.gd").new(); pers.name = "personeel"; add_child(pers); pers.start(m, self); schepen = preload("res://scripts/nl_schepen.gd").new(); schepen.name = "schepen"; add_child(schepen); schepen.start(m, self); borden = preload("res://scripts/nl_verkeersbord.gd").new(); add_child(borden); borden.start(m); licht = preload("res://scripts/nl_stoplicht.gd").new(); licht.name = "stoplicht"; add_child(licht); licht.start(m, self); navi = preload("res://scripts/nl_navi.gd").new(); navi.name = "navi"; navi.kaart = kaart; kaart.get_parent().add_child(navi); navi.start(m, self)
	for i in 5:
		var v = Vies.Vogel.new(); vies.add_child(v); vogels.append({"n": v, "p": Vector3.ZERO, "naar": _stok(i), "t": randf() * 4.0, "weg": false}); vogels[i].p = vogels[i].naar
	piet = Vies.Vogel.new(); vies.add_child(piet); vies.visible = false; var cf := ConfigFile.new()
	if cf.load(PAD) == OK: uitkomst = str(cf.get_value("missie", "parkieten", ""))
func _figuur(n: String, jas: Color, p: Vector3, yaw: float): var f = Vies.Figurant.new(); vies.add_child(f); f.start(n, jas, 0.0, Color.WHITE if n in ["jebbe", "juan"] else Color(.42, .42, .47)); f.position = p; f.rotation.y = yaw; f.set_meta("plek", [p, yaw]); return f
func _bewaar() -> void: var cf := ConfigFile.new(); cf.set_value("missie", "parkieten", uitkomst); cf.save(PAD)
static func _stok(i: int) -> Vector3: var a := Pl.VOLIERE.position; var k := i % 4; return a + Vector3(1.0 + k * 1.3, 1.17 + (k % 2) * .5, randf_range(.5, 3.6))
# ------------------------------------------------------------------ netwerk
func ik() -> int: return multiplayer.get_unique_id() if g.net.aan() else 1
func samen() -> bool: return g.net.aan() and g.net.spelers.size() > 0
func maat():      # de dichtstbijzijnde andere speler
	var b = null; var d := 1e9; var p := Vector2(g.jebbe.position.x, g.jebbe.position.z)
	if samen(): for i in g.net.spelers: var s = g.net.spelers[i]; if s.klaar and s.p.distance_to(p) < d: d = s.p.distance_to(p); b = s
	return b
func _met(k: String):      # is er een andere speler met dit karakter?
	if samen(): for i in g.net.spelers: if g.net.spelers[i].kar == k: return g.net.spelers[i]
	return null
func meld(wat: String, d := {}) -> void:
	_gebeurt(wat, d, ik())
	if samen(): gebeurt.rpc(wat, d)
@rpc("any_peer", "call_remote", "reliable") func gebeurt(wat: String, d: Dictionary) -> void:
	var i := multiplayer.get_remote_sender_id()
	if g.net.spelers.has(i): _gebeurt(wat, d, i)
@rpc("any_peer", "call_remote", "reliable") func alles(d: Dictionary) -> void:
	if not g.net.spelers.has(multiplayer.get_remote_sender_id()): return
	dienst = clampi(int(d.get("dienst", 0)), 0, 4); kok = int(d.get("kok", 0)); opdracht = str(d.get("opdracht", "")) if str(d.get("opdracht", "")) in OPDR else ""; nieuwe_klant(str(d.get("klant", "henk"))); schuld.neem(d.get("schuld")); praatjes.neem(d.get("praat")); herstel.neem(d.get("herstel")); missie = clampi(int(d.get("missie", 0)), 0, 4); vangst = clampi(int(d.get("vangst", 0)), 0, 3); piet_s = clampi(int(d.get("piet", 0)), 0, 3); piet_van = int(d.get("van", 0)); slager.neem(d.get("slager")); var w = d.get("weg", [])
	if w is Array: for i in vogels.size(): vogels[i].weg = i in w
func _gebeurt(wat: String, d: Dictionary, wie: int) -> void:
	match wat:
		"dienst": schoon(); nieuwe_klant(str(d.get("k", "henk"))); dienst = 1; kok = wie; opdracht = ""; Stem.speel("film_%s_bestel" % klant_n, klant, 1.2); _zegbij(Pl.TAFEL, 14.0, "De klant: \"" + Stem.FILM[klant_n].bestel + "\"", 6.0)
		"bord": dienst = 2; kok = wie; wacht = 0.0
		"opdracht":
			var o := str(d.get("o", ""))
			if not o in OPDR or not dienst in [2, 3]: return
			dienst = 3; opdracht = o
			if kok == ik(): app("Jebbe", OPDR_T[o] + ".  Doe het.\n\n1  Doen      2  Weigeren"); g.sfx.speel("tril", g.jebbe.position, 0)
		"weiger": dienst = 4; opdracht = ""; _roep(wie == ik(), "film_juan_nee", g.jebbe)
		"serveer": dienst = 0; kok = 0; fooi += 5; klant.hap = 1.0; get_tree().create_timer(3.0).timeout.connect(func(): klant.hap = 0.0); _zegbij(Pl.TAFEL, 14.0, "De klant eet. Er gebeurt niets. Hij is tevreden en geeft 5 euro fooi.", 5.0)
		"film": _film(str(d.get("n", "")), d, wie)
		"vang":
			var i := int(d.get("i", -1))
			if i < 0 or i >= vogels.size() or vogels[i].weg: return
			vogels[i].weg = true; vangst = mini(3, vangst + 1); vies.veren(vogels[i].n.global_position, Color(1, .82, .08), 16); Stem.speel("vogel_krijs", vogels[i].n, 0.0)
			if vangst >= 3: missie = 2; g.rijder.zeg("Drie parkieten onder je jas. Ze kwetteren door je borstzak heen.", 4.0)
		"missie":
			missie = clampi(int(d.get("m", 0)), 0, 4)
			if missie == 1:      # opnieuw beginnen: bij iedereen alle vogels terug in de kooi
				vangst = 0
				for v in vogels: v.weg = false; v.erase("vrij"); v.naar = _stok(randi() % 4); v.p = v.naar
		"betrapt":
			vangst = maxi(0, vangst - 1); Stem.speel("film_ruby_af", ruby, 1.5, 4.0); ruby.wijs = 1.0; betrapt = 3.0; ruby_kijkt = true; ruby_t = 4.0
			for v in vogels: if v.weg: v.weg = false; break
		"vrij": missie = 4; uitkomst = "vrijgelaten"; _bewaar(); g.rijder.zeg("Je doet je jas open. Drie gele streepjes, recht omhoog.\nRuby zal het nooit weten. Jij wel.", 7.0); _los()
		"piet": piet_s = clampi(int(d.get("s", 0)), 0, 3); piet_van = wie; piet_t = 0.0; _roep(piet_s == 1, "film_ruby_hee", ruby)
		"app": if g.karakter == "juan": app("Jebbe", str(d.get("t", "")).left(200))
		"taxi": pass
		"scheet": scheet.gebeurt(d, wie)
		"plas": plassen.gebeurt(d, wie)
		"praat": praatjes.gebeurt(d)
		"pak": pakket.gebeurt(d, wie)
		"sloop": sloop.gebeurt(d, wie)
		"batterij": batterij.gebeurt(wie)
		"straat": straat.gebeurt(d, wie); if str(d.get("a", "")) == "om": los.gebeurt(d, wie); duiven.schrik(Vector2(d.p.x, d.p.z) if d.get("p") is Vector3 else Vector2.INF, 14.0)
		"schuld": schuld.gebeurt(d, wie)
		"slager": slager.gebeurt(d, wie)
		"kar": kar.gebeurt(d, wie)
		"ruzie": ruzie.gebeurt(d, wie)
		"figuur": figuren.gebeurt(d, wie)
		"stil": stil.gebeurt(d)
		"trein": if wie != ik(): trein.gebeurt(d)
func _film(n: String, d: Dictionary, wie: int) -> void:
	if not n in FILMS or not d.get("kar") is Array or d.kar.is_empty() or d.kar.size() > 2: return
	for k in d.kar: if not Kar.L.has(k): return
	if n == "nat":
		if not str(d.get("wie", "")) in Stem.Z or not d.get("p") is Vector2 or not d.get("dir") is Vector2 or not d.get("kl") is Array or d.kl.size() != 3 or not d.kl[0] is Color or not d.kl[2] is Color: return
		d.kl[1] = float(d.kl[1])
	var plek: Vector3 = Vector3(d.p.x, 0, d.p.y) if n == "nat" else {"braden": Pl.BBQ, "pot": Pl.DIXI, "choco": Pl.RUBY, "slacht": Slager.Sl.STROOM}.get(n, Pl.TAFEL)
	if n == "slacht" and (not Slager._goed(d) or not str(d.get("wijze", "")) in ["stroom", "heilig"]): return
	if n == "slacht": slager.geslacht(d)
	if n in OPDR: schoon(); dienst = 0; kok = 0
	var echt = null      # de echte persoon wacht buiten beeld op zijn plek tot de scene klaar is
	if n == "nat":
		for w in g.buurt.lopers: if w.mens.naam == d.wie and w.p.distance_to(d.p) < 5.0 and (echt == null or w.p.distance_to(d.p) < echt.p.distance_to(d.p)): echt = w
	var na := func(): _na_nat(echt, d, wie); _na_film(n, d, wie)
	if film.bezig or g.verkeer.rijdt or not _dichtbij(plek, 70.0) or g.jebbe.ligt(): na.call(); return
	if kaart.groot: kaart.open(false)
	if echt: echt.deel["film"] = true; echt.n.visible = false
	_kies([]); gsm_tijd = 0.0; film.speel(n, d, na)
func _na_nat(w, d: Dictionary, wie: int) -> void:
	if w == null or not w in g.buurt.lopers or not is_instance_valid(w.n): return
	w.deel.erase("film"); w.deel["nat_t"] = leven.klok + 12.0; w.n.visible = true; film._natmaken(w)
	if w.baas == 0: w.p = d.p; w.dir = d.dir.normalized() if d.dir.length() > .1 else w.dir; w.v = 0.0; w.h = g.Wereld.hoogte(Vector3(w.p.x, 0, w.p.y)); w.stop_t = maxf(w.stop_t, 2.5); w.n.position = Vector3(w.p.x, w.h, w.p.y); w.deel["schrik"] = 1.0
	if wie == ik(): var c := Vector2(g.jebbe.position.x, g.jebbe.position.z); scheet._straks(.1, w.n, "film_%s_nat" % w.mens.naam) if d.get("kort", false) else null; get_tree().create_timer(2.5, false).timeout.connect(func(): if w in g.buurt.lopers and is_instance_valid(w.n): scheet._vlucht(w, c, 1))
func _na_film(n: String, d: Dictionary, wie: int) -> void:
	match n:
		"braden": missie = 3; uitkomst = "opgegeten"; _bewaar(); g.rijder.zeg("Missie voltooid: de parkieten van Ruby. Je hebt drie veren tussen je tanden.", 7.0)
		"pot": piet_s = 2; piet_van = wie; piet_t = 0.0; _zegbij(Pl.DIXI, 6.0, "De parkiet is nu bruin. Breng hem terug naar Ruby.", 5.0)
		"choco": piet_s = 3; piet_t = 0.0
		"slacht": pass
		"nat":
			var w = d.get("w")
			if wie == ik() and w != null and is_instance_valid(w) and is_instance_valid(w.n): w.v0 = maxf(w.v0, 1.9); w.deel["schrik"] = 1.0; w.vast = w.vast and w.soort != ""
		_: beurt += 1; _zegbij(Pl.TAFEL, 30.0, "De Uitbuiter is vanavond gesloten. Begin een nieuwe dienst om te dweilen.", 6.0)
func _zegbij(p: Vector3, d: float, t: String, tijd: float) -> void: if _dichtbij(p, d): g.rijder.zeg(t, tijd)
func _roep(ja: bool, n: String, bij: Node3D, vol := 2.0) -> void: if ja: Stem.speel(n, bij, 1.5, vol)
func _los() -> void:
	for v in vogels: if v.weg: v.weg = false; v.vrij = true; v.p = Pl.BBQ + Vector3(randf() * .4, 1.3, randf() * .4)
func _volgende_klant() -> String:
	## nooit twee keer dezelfde achter elkaar
	var l: Array = KLANTEN.keys().filter(func(k): return k != klant_n and schuld.leeft(k)); return l[randi() % l.size()] if l.size() else (klant_n if schuld.leeft(klant_n) else "")
func klant_check() -> void:
	## een lege stoel bij het raam
	klant.visible = schuld.leeft(klant_n); gast.visible = schuld.leeft("truus")
func nieuwe_klant(n: String) -> void:
	if n == klant_n or not KLANTEN.has(n): return
	var oud = klant; klant_n = n; klant = _figuur(n, KLANTEN[n], Pl.KLANT, 0.0); klant.zit = 1.0; oud.queue_free(); klant.visible = schuld == null or schuld.leeft(n)
func schoon() -> void:
	for n in vies.get_children(): if n is MeshInstance3D and n.has_meta("lang"): n.queue_free()
	klant.kots = 0.0; klant.buig = 0.0; gast.kots = 0.0; klant.rotation.y = 0.0
# ------------------------------------------------------------------ elk beeld
func _dichtbij(p: Vector3, d: float) -> bool: return Vector2(g.jebbe.position.x - p.x, g.jebbe.position.z - p.z).length() < d
func na(dt: float) -> void:
	conditie.na(dt); fiets.na(dt); sloot.na(dt); geweld.na(dt); schuld.na(dt); leven.na(dt); herstel.na(dt); verhaal.na(dt); klap.na(dt); rontgen.na(dt); straat.na(dt); buur.na(dt); los.na(dt); ambu.na(dt); duiven.na(dt); pakket.na(dt); orgel.na(dt); radio.na(dt); oma.na(dt); sloop.na(dt); vera.na(dt); lading.na(dt); batterij.na(dt); psyche.na(dt); praatjes.na(dt); krant.na(dt); uitb.na(dt); pers.na(dt); schepen.na(dt); borden.na(dt); licht.na(dt); navi.na(dt); klok += dt; aanwezig = g.wereld.vakken.has(Pl.VAK) and _dichtbij(Pl.O, 130.0) or uitb.binnen(); vies.visible = aanwezig or film.bezig; var cp: Vector3 = g.cam.global_position
	if samen() and g.net.is_host(): for i in g.net.spelers: if not stand_naar.has(i): stand_naar[i] = 1; alles.rpc_id(i, {"praat": praatjes.alles(), "herstel": herstel.alles(), "dag": g.dag.stand(), "schuld": schuld.alles(), "klant": klant_n, "dienst": dienst, "kok": kok, "opdracht": opdracht, "missie": missie, "vangst": vangst, "piet": piet_s, "van": piet_van, "slager": slager.alles(), "weg": range(vogels.size()).filter(func(q): return vogels[q].weg)})
	if vies.visible:
		knecht.visible = g.karakter != "juan" and _met("juan") == null and not (film.bezig and film.naam in OPDR); bezoek.visible = g.karakter != "jebbe" and _met("jebbe") == null
		for f in [klant, gast, knecht, bezoek, ruby]: if f.visible: f.tik(dt, cp)
		_vogels(dt); _ruby(dt)
		if bord == null: bord = Vies.bord(vies, Vector3.ZERO)
		var h = _hand(kok) if dienst in [2, 3, 4] else null; bord.visible = h != null and not film.bezig
		if h != null: bord.global_position = h + Vector3(0, .02, 0)
	if g.net.aan() and kok != 0 and kok != ik() and not g.net.spelers.has(kok): dienst = 0; kok = 0
	if dienst == 2 and kok == ik() and not film.bezig:      # zonder echte Jebbe komt het bericht vanzelf
		wacht += dt
		if wacht > (1.6 if _met("jebbe") == null else 14.0): meld("opdracht", {"o": OPDR[beurt % 3]})
	figuren.na(dt); figuren.laat(dt); stil.na(dt); race.na(dt); binnen.na(dt); zaken.na(dt); trein.na(dt); film.na(dt); scheet.na(dt); plassen.na(dt); aap.na(dt); slager.na(dt); kar.na(dt); ruzie.na(dt); _toon(dt)
func _hand(id: int):
	## waar is de rechterhand van deze speler nu
	if id == ik(): return (g.houder.global_position + (g.jebbe.jp[10] + g.jebbe.jp[7]) * .5 + g.jebbe.global_basis * Vector3(0, .06, -.22)) if g.jebbe.visible else null
	var s = g.net.spelers.get(id); return s.lijf.n.global_transform * ((s.lijf.mens.loc[10] + s.lijf.mens.loc[7]) * .5 * s.lijf.mens.maat + Vector3(0, .06, -.22)) if s and s.lijf.n.visible else null
func _vogels(dt: float) -> void:
	var jp: Vector3 = g.jebbe.position
	for v in vogels:
		var n: Vies.Vogel = v.n; n.visible = not v.weg
		if v.weg: continue
		v.t -= dt; n.tik(dt)
		if v.get("vrij", false):
			v.p += Vector3(sin(klok * 2 + v.t) * 1.2, 2.2, -2.5) * dt; n.vliegt = 1.0; n.position = v.p
			if v.p.y > 40: v.vrij = false; v.naar = _stok(0); v.p = v.naar
			continue
		var bang: bool = Vector2(jp.x - v.p.x, jp.z - v.p.z).length() < 1.15 and v.p.distance_to(v.naar) < .05 and v.t < 3.2
		if v.t < 0 or bang: v.naar = _stok(randi() % 4); v.t = randf_range(4.0, 8.0) + (1.0 if bang else 0.0); _roep(randf() < .5, "vogel_tjilp", n, -8.0)
		var d: Vector3 = v.naar - v.p; var af := d.length()
		if af > .03: v.p += d.normalized() * minf(af, dt * (1.1 + af * .8)); n.vliegt = lerpf(n.vliegt, 1.0, dt * 14); n.rotation.y = lerp_angle(n.rotation.y, atan2(-d.x, -d.z), dt * 9); n.position = v.p + Vector3(0, sin(minf(1, af) * PI) * .10, 0)
		else: n.vliegt = lerpf(n.vliegt, 0.0, dt * 9); n.position = v.p
	piet_t += dt; piet.visible = piet_s < 3 and not (film.bezig and film.naam in ["pot", "choco"]); piet.tik(dt); piet.verf(1.0 if piet_s == 2 else 0.0)
	if piet_s == 0: piet.vliegt = 0.0; piet.global_position = ruby.global_transform * (ruby.mens.schouder(1) + Vector3(-.03, .045, .01)); piet.rotation.y = ruby.rotation.y
	elif piet_s in [1, 2]:
		var h = _hand(piet_van); piet.vliegt = 1.0 if fmod(klok, 2.3) < .5 else 0.0
		if h != null: piet.global_position = h
		else: piet.visible = false
		if samen() and piet_van != ik() and not g.net.spelers.has(piet_van) or not samen() and piet_van != ik(): piet_s = 0
	elif piet_t > 45.0: piet_s = 0
func _ruby(dt: float) -> void:
	if film.bezig and film.naam in ["choco", "braden"]: return
	ruby_t -= dt; betrapt -= dt; afgeleid -= dt; ruby.wijs = 1.0 if betrapt > 0 else 0.0; var m = maat(); var praat: bool = afgeleid > 0
	if ruby_t <= 0.0: ruby_kijkt = not ruby_kijkt; ruby_t = 4.0 if ruby_kijkt else randf_range(8.0, 12.0); _roep(ruby_kijkt and randf() < .6 and not praat and _dichtbij(Pl.RUBY, 30.0), "film_ruby_kwetter", ruby)
	var naar: Vector3 = Pl.VOLIERE.get_center() if ruby_kijkt and not praat else (g.jebbe.position if praat and _dichtbij(Pl.RUBY, 5.0) else (Vector3(m.p.x, 0, m.p.y) if praat and m else Pl.RUBY + Vector3(1.5, 0, 3.0))); var d: Vector3 = naar - ruby.position; ruby.rotation.y = lerp_angle(ruby.rotation.y, atan2(-d.x, -d.z), 1 - exp(-dt * 3.0)); ruby.buig = 0.0 if ruby_kijkt or praat else .45 + .15 * sin(klok * 1.5)
	if ruby_kijkt and not praat and betrapt <= 0 and missie == 1 and ruby_t < 3.0 and in_kooi(g.jebbe.position) and not g.verkeer.rijdt: meld("betrapt"); g.rijder.zeg("Ruby ziet je! Je laat er van schrik eentje los.\nWacht tot ze weer bij haar plantjes bezig is, of laat iemand haar afleiden.", 5.0)
static func in_kooi(p: Vector3) -> bool: return Pl.VOLIERE.grow(.1).has_point(Vector3(p.x, 1, p.z))
# ------------------------------------------------------------------ E
func _wat() -> Array:
	var sl: Array = slager.wat()
	if sl.size(): return sl
	for q in [lading.wat(), batterij.wat(), vera.wat(), oma.wat(), sloop.wat(), geweld.wat(), schuld.wat(), fiets.wat(), kar.wat(), ruzie.wat(), krant.wat(), verhaal.wat(), straat.wat(), los.wat(), pakket.wat(), orgel.wat(), figuren.wat(), stil.wat(), uitb.wat(), pers.wat(), zaken.wat(), binnen.wat(), leven.wat()]: if q.size(): return q
	## [wat, uitleg] van wat er met E kan, op deze plek
	if film.bezig or g.verkeer.rijdt: return []
	if not aanwezig: return buur.wat()
	var juan: bool = g.karakter == "juan"
	if juan and kok in [0, ik()]:
		if dienst == 0 and (_dichtbij(Pl.LUIK, 1.5) or _dichtbij(Pl.KNECHT, 1.5)): return ["dienst", "E   dienst beginnen bij De Uitbuiter"]
		if dienst == 1 and _dichtbij(Pl.KNECHT, 1.6): return ["bord", "E   gehaktbal met friet pakken"]
		if dienst == 1 and _dichtbij(Pl.TAFEL, 14.0): return ["", "Haal het eten in de keuken, achter het luik"]
		if dienst == 4 and _dichtbij(Pl.TAFEL, 1.7): return ["serveer", "E   bord neerzetten"]
		if dienst == 4 and _dichtbij(Pl.TAFEL, 14.0): return ["", "Breng het bord naar de klant bij het raam"]
	elif not juan and knecht.visible and (_dichtbij(Pl.LUIK, 1.6) or _dichtbij(Pl.KNECHT, 1.6)): return ["knecht", "E   Juan een opdracht geven"]
	if piet_van == ik() and piet_s in [1, 2]:
		if piet_s == 1 and _dichtbij(Pl.DIXI + Vector3(0, 0, .5), 1.5): return ["pot", "E   parkiet in de volle wc-pot dopen"]
		if _dichtbij(Pl.RUBY, 2.0): return ["choco", "E   chocoladevogel teruggeven"] if piet_s == 2 else ["pietterug", "E   Pietje teruggeven"]
	if _dichtbij(Pl.RUBY, 1.9):
		if missie == 1 and samen(): return ["afleiden", "E   Ruby afleiden"]
		if piet_s == 0: return ["pakpiet", "E   Pietje van haar schouder pakken"]
	if in_kooi(g.jebbe.position):
		if missie == 1: return ["vang", "E   parkiet grijpen"] if _vogel() >= 0 else ["", "Kom dichter bij een parkiet"]
		if _mag_missie(): return ["begin", "E   missie beginnen: de parkieten van Ruby"]
	if _mag_missie() and _dichtbij(Pl.POORT, 2.2): return ["begin", "E   missie beginnen: de parkieten van Ruby"]
	if missie == 2 and _dichtbij(Pl.BBQ, 1.9): return ["bbq", "E   de parkieten braden      G   vrijlaten"]
	return buur.wat()
func _vogel() -> int:
	var b := -1; var d := 1.35; var jp: Vector3 = g.jebbe.position
	for i in vogels.size():
		var v: Dictionary = vogels[i]
		if not v.weg and not v.get("vrij", false) and Vector2(v.p.x - jp.x, v.p.z - jp.z).length() < d: d = Vector2(v.p.x - jp.x, v.p.z - jp.z).length(); b = i
	return b
func hint() -> String:
	var q := _wat()
	if q.size(): return q[1]
	var w = _wie()
	return "G   vragen en doen" if w != null else ""
func e() -> bool:
	if film.bezig: return true
	if binnen.pin_e(): return true
	var q := _wat()
	if q.is_empty() or q[0] == "": return false
	if str(q[0]).begins_with("sl_"): slager.doe(q[0]); return true
	if str(q[0]).begins_with("sd_"): schuld.doe(q[0]); return true
	if q[0] == "krant": krant.lees(); return true
	if str(q[0]).begins_with("sz_"): straat.doe(q[0]); return true
	if str(q[0]).begins_with("ba_"): batterij.doe(q[0]); return true
	if str(q[0]).begins_with("la_"): lading.doe(q[0]); return true
	if str(q[0]).begins_with("ve_"): vera.doe(q[0]); return true
	if str(q[0]).begins_with("sp_"): sloop.doe(q[0]); return true
	if str(q[0]).begins_with("om_"): oma.doe(q[0]); return true
	if q[0] == "or_geef": orgel.doe(q[0]); return true
	if q[0] == "pk_pak": pakket.doe(q[0]); return true
	if q[0] in ["lo_op", "lo_pak", "lo_bak"]: los.doe(q[0]); return true
	if q[0] in ["bu_praat", "bu_aai"]: buur.doe(q[0]); return true
	if str(q[0]).begins_with("vh_"): verhaal.doe(q[0]); return true
	if str(q[0]).begins_with("lv_"): leven.doe(q[0]); return true
	if str(q[0]).begins_with("gw_"): geweld.doe(q[0]); return true
	if str(q[0]).begins_with("fd_"): fiets.doe(q[0]); return true
	if str(q[0]).begins_with("kar_"): kar.doe(q[0]); return true
	if str(q[0]).begins_with("rz_"): ruzie.doe(q[0]); return true
	if str(q[0]).begins_with("fg_"): figuren.doe(q[0]); return true
	if str(q[0]).begins_with("ts_"): stil.doe(q[0]); return true
	if str(q[0]).begins_with("bi_"): binnen.doe(q[0]); return true
	if str(q[0]).begins_with("ub_"): uitb.doe(q[0]); return true
	if str(q[0]).begins_with("pe_"): pers.doe(q[0]); return true
	if str(q[0]).begins_with("zk_"): zaken.doe(q[0]); return true
	match q[0]:
		"dienst" when _volgende_klant() == "": g.rijder.zeg("Je dekt de tafel. Er komt niemand meer.", 6.0)
		"dienst": meld("dienst", {"k": _volgende_klant()}); Stem.speel("film_juan_dienst", g.jebbe, 1.6)
		"bord": meld("bord")
		"serveer": meld("serveer")
		"knecht": _kies(OPDR.map(func(o): return [OPDR_T[o], meld.bind("film", {"n": o, "kar": ["juan"]})]) + [["Laat maar", func(): pass]], "Wat moet Juan doen?")
		"begin":
			meld("missie", {"m": 1}); g.rijder.zeg("De parkieten van Ruby: steel drie parkieten van Ruby.\nPas op als ze omkijkt.", 6.0)
		"vang": g.jebbe._start("oprapen"); meld("vang", {"i": _vogel()})
		"afleiden": afgeleid = 12.0; _leid(); Stem.speel("film_ruby_hoi", ruby, 1.5, 2.0); g.rijder.zeg("Ruby: \"" + Stem.FILM.ruby.hoi + "\"\nZe is twaalf seconden afgeleid.", 6.0)
		"bbq": _braad()
		"pakpiet": meld("piet", {"s": 1}); g.rijder.zeg("Je hebt Pietje. Hij is geel en boos.\nIn de blauwe wc naast de volière heeft Juan net gezeten.", 6.0)
		"pietterug": meld("piet", {"s": 0})
		"pot": meld("film", {"n": "pot", "kar": [g.karakter]})
		"choco": meld("film", {"n": "choco", "kar": [g.karakter]})
	return true
func _leid() -> void: if samen(): leid_af.rpc()
@rpc("any_peer", "call_remote", "reliable") func leid_af() -> void: if g.net.spelers.has(multiplayer.get_remote_sender_id()): afgeleid = 12.0; g.rijder.zeg("Ruby is afgeleid. Nu!", 3.0)
func _braad() -> void:
	var m = maat(); var k: Array = [g.karakter]
	if m and m.p.distance_to(Vector2(Pl.BBQ.x, Pl.BBQ.z)) < 12.0: k.append(m.kar)
	meld("film", {"n": "braden", "kar": k})
# ------------------------------------------------------------------ vragen en doen (G)
func _wie():
	## de voorbijganger die het dichtst bij staat
	if g.verkeer.rijdt or film.bezig or g.jebbe.ligt(): return null
	var b = null; var d := 3.0; var p := Vector2(g.jebbe.position.x, g.jebbe.position.z); var eigen: Array = g.net.spelers.values().map(func(s): return s.lijf)
	for w in g.buurt.lopers: if w.n.visible and not w in eigen and Stem.Z.has(w.mens.naam) and w.p.distance_to(p) < d: d = w.p.distance_to(p); b = w
	return b
func menu_open() -> void:
	if g.verkeer.rijdt: g.rijder.zeg("Stap eerst uit.", 1.5); return
	var l := []; var w = _wie(); var m = maat()
	slager.menu(l); kar.menu(l); oma.menu(l); geweld.menu(l); fiets.menu(l); psyche.menu(l); lading.menu(l)
	if missie == 2 and _dichtbij(Pl.BBQ, 2.4): l.append(["De parkieten vrijlaten", func(): meld("vrij")]); l.append(["De parkieten braden", _braad])
	if w:
		var nm: String = w.mens.naam.capitalize()
		if not samen(): l.append(["%s onderpissen" % nm, func(): _nat(w, [g.karakter])])
		elif m and m.p.distance_to(w.p) < 14.0: l.append(["Vraag %s: samen %s onderpissen?" % [m.naam, nm], func(): _vraag(w, m)])
		else: l.append(["%s is te ver weg om samen %s onder te pissen" % [m.naam if m else "De ander", nm], func(): pass])
	if g.karakter == "jebbe" and _met("juan") != null:
		for o in OPDR: l.append(["App Juan: " + OPDR_T[o].to_lower(), stuur.bind(o)])
	if l.is_empty(): g.rijder.zeg("Er is hier niemand om iets mee te doen. Ga naast iemand staan.", 2.5); return
	l.append(["Niets", func(): pass]); _kies(l, "Vragen en doen")
func stuur(o: String) -> void:
	if dienst == 2 and kok != 0 and kok != ik(): meld("opdracht", {"o": o}); g.rijder.zeg("Verstuurd: \"%s\"" % OPDR_T[o], 3.0)
	else: g.rijder.zeg("Juan heeft nu geen bord vast. Hij moet eerst dienst hebben.", 3.0)
func _nat(w, kar: Array) -> void:
	if not is_instance_valid(w.n): return
	g.net.mensen.neem(w)
	meld("film", {"n": "nat", "kar": kar, "wie": w.mens.naam, "p": w.p, "dir": w.dir, "kl": w.n.get_meta("kleding"), "hsv": w.deel.get("hsw", [])})
	if film.bezig: film.m.d["w"] = w; w.n.visible = false
func _vraag(w, m) -> void: gevraagd = {"w": w, "aan": m.id, "t": 15.0}; vraag.rpc_id(m.id, w.mens.naam); g.rijder.zeg("Je vraagt het aan %s ..." % m.naam, 4.0)
@rpc("any_peer", "call_remote", "reliable") func vraag(wie: String) -> void:
	var i := multiplayer.get_remote_sender_id()
	if not g.net.spelers.has(i) or not Stem.Z.has(wie): return
	if film.bezig or g.verkeer.rijdt or keuzes.size(): antwoord.rpc_id(i, false); return
	g.sfx.speel("tril", g.jebbe.position, -4); _kies([["Ja", func(): antwoord.rpc_id(i, true)], ["Nee", func(): antwoord.rpc_id(i, false)]], "%s vraagt: samen %s onderpissen?" % [g.net.spelers[i].naam, wie.capitalize()], 14.0, func(): antwoord.rpc_id(i, false))
@rpc("any_peer", "call_remote", "reliable") func antwoord(ja: bool) -> void:
	var i := multiplayer.get_remote_sender_id()
	if gevraagd.is_empty() or gevraagd.aan != i or not g.net.spelers.has(i): return
	var s = g.net.spelers[i]; var w = gevraagd.w; gevraagd = {}
	if not ja: g.rijder.zeg("%s wil niet. Dan gebeurt het niet." % s.naam, 3.0); return
	if w in g.buurt.lopers and _dichtbij(Vector3(w.p.x, 0, w.p.y), 9.0): _nat(w, [g.karakter, s.kar])
	else: g.rijder.zeg("Die is al weggelopen.", 2.5)
var na_tijd := Callable()
func _kies(l: Array, kop := "", tijd := 20.0, anders := Callable()) -> void:
	keuzes = l; vraag_t = tijd; na_tijd = anders; lijst.visible = l.size() > 0
	for c in l_box.get_children(): c.queue_free()
	if l.is_empty(): return
	O_.tekst(l_box, kop, 20, O_.ACC, true)
	for i in l.size(): var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); l_box.add_child(h); h.add_child(O_.toetsen([str(i + 1)])); O_.tekst(h, l[i][0], 19)
func _verlopen() -> void:
	var a := na_tijd; _kies([])
	if a.is_valid(): a.call()
func toets(k: int) -> bool:
	if praatjes.verhoor.toets(k) or krant.toets(k): return true
	if film.toets(k): return true
	if film.bezig: return false
	if g.menu.open_: return false
	if kaart.toets(k): return true
	if keuzes.size():
		if k >= KEY_1 and k < KEY_1 + keuzes.size(): var f: Callable = keuzes[k - KEY_1][1]; _kies([]); f.call(); return true
		if k == KEY_G or k == KEY_ESCAPE: _verlopen(); return true
	if dienst == 3 and kok == ik() and k in [KEY_1, KEY_2] and not g.verkeer.rijdt:
		gsm_tijd = 0.0
		if k == KEY_1: meld("film", {"n": opdracht, "kar": ["juan"]})
		else: meld("weiger")
		return true
	if k == KEY_G: menu_open(); return true
	if k == KEY_K: geweld.toets_k(); return true
	if k == KEY_X: scheet.druk(); return true
	if k == KEY_P: plassen.druk(); return true
	if k == KEY_Q: return aap.gooi()
	return false
func geluid_op(n: String, p: Vector3, vol := 0.0, toon := 1.0) -> void: var q := AudioStreamPlayer3D.new(); q.stream = Stem.st(n) if Stem.st(n) else load("res://assets/geluid/%s.res" % n); q.bus = "Omgeving"; q.unit_size = 6.0; q.max_distance = 80.0; q.volume_db = vol; q.pitch_scale = toon * randf_range(.92, 1.08); overal.add_child(q); q.position = p; q.finished.connect(q.queue_free); q.play()
func geluid_stem(n: String, bij: Node3D) -> void: g.sfx.speel(n, bij.global_position + Vector3(0, 1.5, 0), -4, .62)
func klik(knop: int) -> bool: return figuren.klik(knop) or oma.klik(knop) or los.klik(knop) or kar.klik(knop) or ruzie.klik(knop) or fiets.rit != null or geweld.klik(knop) or knop == MOUSE_BUTTON_RIGHT and g.roof._slachtoffer() == null and not geweld.mes_uit and not g.jebbe.ligt() and g.jebbe.kan_iets() and (los.trap() or orgel.trap())
func reis(p: Vector3) -> bool:
	if kar.rit() or fiets.rit or geweld.werk or geweld.doek or film.bezig or g.verkeer.rijdt or g.jebbe.ligt(): g.rijder.zeg("Dat kan nu niet. Stap eerst uit.", 2.0); return false
	g.wereld.tik(p, true); g.jebbe.plaats(g.wereld.duw_stil(Vector3(p.x, 0, p.z), .35), g.jebbe.yaw); g.vorig_p = Vector3.INF; g.cpos = g.jebbe.position + Vector3(0, 1.45, 0); return true
func _mag_missie() -> bool: return missie == 0 and uitkomst == ""      # deze missie doe je maar een keer
func doel():
	## waar moet je heen voor de missie
	if race.doel() != null: return race.doel()
	if figuren.doel() != null: return figuren.doel()
	match missie:
		0: return null      # geen pijl naar iets wat niet hoeft
		1: return Pl.VOLIERE.get_center() * Vector3(1, 0, 1)
		2: return Pl.BBQ
	return null
# ------------------------------------------------------------------ op het scherm
var hud: CanvasLayer
func _hud() -> void:
	var c := CanvasLayer.new(); hud = c; c.layer = 9; add_child(c); paneel = PanelContainer.new(); paneel.add_theme_stylebox_override("panel", O_.vlak(Color(.03, .036, .046, .66), 10, Color(0, 0, 0, 0), 0, Vector2(20, 14))); paneel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); paneel.offset_left = -400; paneel.offset_right = -24; paneel.offset_top = 24; c.add_child(paneel); var v := VBoxContainer.new(); paneel.add_child(v); p_kop = O_.tekst(v, "", 19, O_.ACC, true); p_tekst = O_.tekst(v, "", 16, O_.WIT); p_tekst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; p_tekst.custom_minimum_size.x = 330
	gsm = PanelContainer.new(); gsm.add_theme_stylebox_override("panel", O_.vlak(Color(.93, .94, .92, .97), 22, Color(.03, .03, .035), 7, Vector2(20, 18))); gsm.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); gsm.grow_vertical = Control.GROW_DIRECTION_BEGIN; gsm.offset_left = -390; gsm.offset_right = -40; gsm.offset_bottom = -150; gsm.offset_top = -150; var c2 := CanvasLayer.new(); c2.layer = 31; add_child(c2); c2.add_child(gsm); v = VBoxContainer.new(); gsm.add_child(v); gsm_wie = O_.tekst(v, "", 16, Color(.06, .36, .28), true); gsm_t = O_.tekst(v, "", 18, Color(.07, .07, .08)); gsm_t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; gsm_t.custom_minimum_size.x = 300; gsm.visible = false
	lijst = PanelContainer.new(); lijst.add_theme_stylebox_override("panel", O_.vlak(Color(.03, .036, .046, .88), 12, Color(1, 1, 1, .08), 1, Vector2(26, 20))); lijst.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT); lijst.grow_vertical = Control.GROW_DIRECTION_BOTH; lijst.offset_left = 60; c.add_child(lijst); l_box = VBoxContainer.new(); l_box.add_theme_constant_override("separation", 10); lijst.add_child(l_box); lijst.visible = false
func app(wie: String, t: String) -> void: gsm_wie.text = wie + "   nu"; gsm_t.text = t; gsm_tijd = 7.0; gsm.visible = true; gsm.reset_size()
func _toon(dt: float) -> void:
	gsm_tijd -= dt; gsm.visible = (gsm_tijd > 0 or dienst == 3 and kok == ik() and not film.bezig) and g.tour == "" and not g.menu.open_ and not kaart.groot; gsm.modulate.a = clampf(gsm_tijd * 3.0, 0, 1) if not (dienst == 3 and kok == ik()) else 1.0
	if keuzes.size():
		vraag_t -= dt
		if vraag_t <= 0: _verlopen()
	if gevraagd.size():
		gevraagd.t -= dt
		if gevraagd.t <= 0: gevraagd = {}
	var k := ""; var t := ""
	match missie:
		1: k = "De parkieten van Ruby"; t = "Vang drie parkieten in de volière: %d van 3.%s" % [vangst, "\nRUBY KIJKT!" if ruby_kijkt and afgeleid <= 0 else ("\nRuby is afgeleid." if afgeleid > 0 else "\nRuby is met haar plantjes bezig.")]
		2: k = "De parkieten van Ruby"; t = "Breng ze naar de barbecue achter de oude Uitbuiter. Braden, of toch vrijlaten."
	if dienst > 0 and kok == ik(): k = "Dienst bij De Uitbuiter"; t = ["", "Haal het eten in de keuken.", "Je telefoon trilt zo.", "Bericht van Jebbe:  1 doen,  2 weigeren.", "Breng het bord naar de klant."][dienst]
	var sp: Array = slager.paneel()
	if sp.size() and (dienst == 0 or kok != ik()): k = sp[0]; t = sp[1]
	paneel.visible = k != "" and not film.bezig and g.tour == "" and not g.menu.open_; p_kop.text = k; p_tekst.text = t
	if paneel.visible: paneel.reset_size()
