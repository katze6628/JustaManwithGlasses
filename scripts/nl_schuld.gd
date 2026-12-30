extends Control
## Wat geweld kost. Wie doodgaat, komt nooit meer terug: de wijk wordt leger en stiller, en dat blijft zo na opnieuw opstarten.
## Hier houdt het spel op met grappig zijn. Geen punten, geen beloning. De slagerij is een parodie en telt niet mee.
const Stem := preload("res://scripts/nl_stem.gd"); const Vies := preload("res://scripts/nl_vies.gd"); const Wereld := preload("res://scripts/nl_wereld.gd"); const Mens := preload("res://scripts/nl_mens.gd"); const O_ := preload("res://scripts/nl_menudelen.gd"); const Slacht := preload("res://scripts/nl_slachtoffer.gd"); const Fighter := preload("res://scripts/fighter.gd")
const PAD := "user://buurt.cfg"; const BLOEMEN_NA := 150.0; const ZIEKENHUIS := 900.0      # speeltijd in seconden
const WIE := {
	"henk": {"belt": "Riet", "man": true, "naast": "vrouw", "model": "truus", "zin": "Zijn eten staat nog op tafel."},
	"truus": {"belt": "Thuiszorg", "man": false, "naast": "man", "model": "henk", "zin": "Haar poes zit voor het raam."},
	"anja": {"belt": "Lisa (dochter)", "man": false, "naast": "vrouw", "model": "truus", "zin": "Ze zou in maart oma worden."},
	"sanne": {"belt": "Mama", "man": false, "naast": "vrouw", "model": "anja", "zin": "Ze had die dag een sollicitatiegesprek."},
	"naomi": {"belt": "Zusje", "man": false, "naast": "vrouw", "model": "anja", "zin": "Haar zusje staat nog op haar te wachten."},
	"mei": {"belt": "Papa", "man": false, "naast": "man", "model": "henk", "zin": "Ze zou zondag bij haar vader eten."},
	"mehmet": {"belt": "Fatma", "man": true, "naast": "vrouw", "model": "anja", "zin": "Hij ging alleen even melk halen."},
	"daan": {"belt": "Mam", "man": true, "naast": "vrouw", "model": "anja", "zin": "Hij woonde pas drie weken op zichzelf."},
	"els": {"belt": "Oppas hond", "man": false, "naast": "vrouw", "model": "truus", "zin": "Ze kwam hier niet vandaan. Haar hond wacht in een andere straat."},
	"lotte": {"belt": "Mam", "man": false, "naast": "vrouw", "model": "anja", "zin": "Ze was alleen verdwaald."},
	"aisha": {"belt": "School", "man": false, "naast": "man", "model": "mehmet", "zin": "Haar kinderen staan op het schoolplein."},
	"kees": {"belt": "Thuis", "man": true, "naast": "vrouw", "model": "truus", "zin": "Hij was op weg naar de fysiotherapeut."},
	"winston": {"belt": "Lief", "man": true, "naast": "vrouw", "model": "naomi", "zin": "Hij had gezegd dat hij later zou zijn."},
	"gerda": {"belt": "Orgel (werk)", "man": false, "naast": "man", "model": "henk", "zin": "Het orgel staat er nog. Niemand draait."},
	"vera": {"belt": "Kroeg", "man": false, "naast": "man", "model": "sanne", "zin": "Haar scooter staat nog waar hij lag. Iemand heeft hem op slot gezet."},
	"corrie": {"belt": "Dochter", "man": false, "naast": "vrouw", "model": "anja", "zin": "Het eten stond nog op."},
	"nel": {"belt": "Peter", "man": false, "naast": "man", "model": "kees", "zin": "Ze noemde iedereen Peter."},
	"dina": {"belt": "Kerk", "man": false, "naast": "vrouw", "model": "naomi", "zin": "Ze bad voor iedereen. Ook voor jou."},
	"bram": {"belt": "Pa", "man": true, "naast": "man", "model": "henk", "zin": "Zijn vader had al gekookt."},
}
var g; var spel; var uur := 0.0; var dood := {}; var gewond := {}; var plekken := {}      # naam -> {t, p, opgebiecht}; naam -> tot wanneer; naam -> Node3D
var stil := 0.0; var grijs := 0.0; var last := 0.0; var doek_: ColorRect; var mat: ShaderMaterial; var bel = null; var gezegd := {}; var flits_t := 90.0; var straks: Array = []; var naast = null; var naast_n := ""; var praat := ""; var vuil := 0.0; var zwart := 0.0; var zwart_doel := 0.0; var tekst_l: Label; var klok := 0.0; var bloed_mouw := 0.0; var warp := 0.0
func start(m, s) -> void:
	g = m; spel = s; mouse_filter = MOUSE_FILTER_IGNORE; doek_ = ColorRect.new(); doek_.mouse_filter = MOUSE_FILTER_IGNORE; mat = ShaderMaterial.new(); mat.shader = Shader.new(); mat.shader.code = "shader_type canvas_item; uniform sampler2D beeld : hint_screen_texture, filter_linear; uniform float grijs=0.; uniform float rand=0.; uniform float zwart=0.; uniform float warp=0.; uniform float tijd=0.; void fragment(){ vec2 sv=SCREEN_UV; vec2 md=sv-.5; if(warp>.002){ sv+=warp*.0075*vec2(sin(sv.y*8.+tijd*.55),cos(sv.x*6.5+tijd*.42))*(.35+1.6*dot(md,md)*2.); sv=.5+(sv-.5)*(1.-warp*.022*(1.+sin(tijd*.9))); } vec3 c=texture(beeld,sv).rgb; if(warp>.002){ vec2 o=vec2(.0065*sin(tijd*.31),.0025*cos(tijd*.27))*warp; vec3 c2=vec3(texture(beeld,sv+o*1.3).r,texture(beeld,sv+o).g,texture(beeld,sv+o*.6).b); c=mix(c,c2,.45*warp); } float l=dot(c,vec3(.3,.59,.11)); c=mix(c,vec3(l)*vec3(.94,.97,1.),grijs*.92); vec2 q=UV-.5; c*=1.-rand*smoothstep(.12,.75,dot(q,q)*2.2); COLOR=vec4(c*(1.-zwart),1.); }"; doek_.material = mat; doek_.visible = false; add_child(doek_)
	tekst_l = O_.tekst(self, "", 24, Color(.88, .88, .86)); tekst_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; tekst_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; tekst_l.visible = false; tekst_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lees()
var proef := false      # tijdens een test niets lezen of bewaren
func lees() -> void:
	var c := ConfigFile.new(); dood = {}; gewond = {}; uur = 0.0; proef = get_tree().get_script() != null and not OS.has_environment("BUURT")
	if proef: return
	if c.load(PAD) != OK: return
	uur = maxf(0.0, float(c.get_value("tijd", "uur", 0.0))); g.dag.lees(c.get_value("tijd", "dag", [])); if spel.praatjes: spel.praatjes.neem(c.get_value("praat", "alles", {})); spel.herstel.neem(c.get_value("herstel", "alles", {}))
	for n in WIE:
		var q = c.get_value("dood", n, {}); if q is Dictionary and q.get("p") is Vector2: dood[n] = {"naast_weg": float(q.get("naast_weg", 0.0)), "t": float(q.get("t", 0.0)), "p": q.p, "opgebiecht": bool(q.get("opgebiecht", false)), "ik": bool(q.get("ik", true))}
		var w := float(c.get_value("gewond", n, 0.0)); if w > uur: gewond[n] = w
func bewaar() -> void:
	vuil = 0.0; if proef: return
	var c := ConfigFile.new(); c.set_value("tijd", "uur", uur); c.set_value("tijd", "dag", g.dag.stand()); c.set_value("praat", "alles", spel.praatjes.alles() if spel.praatjes else {}); c.set_value("herstel", "alles", spel.herstel.alles() if spel.herstel else {})
	for n in dood: c.set_value("dood", n, dood[n])
	for n in gewond: c.set_value("gewond", n, gewond[n])
	c.save(PAD)
func _exit_tree() -> void: if vuil > 0.0: bewaar()
func opnieuw() -> void:
	## alleen via het menu: een nieuwe buurt, alsof er niets gebeurd is
	if spel.psyche: spel.psyche.opnieuw()
	spel.praatjes.opnieuw(); spel.herstel.l = {}; dood = {}; gewond = {}; for n in plekken.keys(): plekken[n].queue_free()
	plekken = {}; last = 0.0; grijs = 0.0; stil = 0.0; bewaar()
# ------------------------------------------------------------------ wie is er nog
func leeft(n: String) -> bool: return not dood.has(n) and gewond.get(n, 0.0) <= uur
func levenden() -> Array: return Mens.NAMEN.filter(leeft)
func aantal() -> float: return levenden().size() / 8.0      # hoe vol de straat nog is
static func hij(n: String, h := "Hij", z := "Ze") -> String: return h if WIE[n].man else z
# ------------------------------------------------------------------ terwijl het gebeurt
func zeg_echt(k: String, bij: Node3D, h := .5, vol := 2.0) -> float:
	var s = Stem.st("echt_" + k); if s == null: return 0.0
	if bij is Slacht: g.net.gil(bij, "echt_" + k, vol)
	Stem.speel("echt_" + k, bij, h, vol, 1.0); return s.get_length()
func smeek(q) -> void:
	## hun gewone stem, elke zin een keer
	if q.has_meta("naaste"): smeek_naaste(q); return
	if not WIE.has(q.naam) or q.bewust < .5 or q.kop_af: return
	var id: int = q.get_instance_id(); var n: int = gezegd.get(id, 0); if n >= 3: return
	gezegd[id] = n + 1; var k := "%s_smeek%d" % [q.naam, n]; zeg_echt(k, q); g.rijder.zeg("\"%s\"" % Stem.ECHT[k], 4.0); grijs = maxf(grijs, .25 + .15 * n)
func telefoon(q) -> void:
	if bel != null or not WIE.has(q.naam) or q.has_meta("gebeld_"): return
	q.set_meta("gebeld_", true); bel = {"q": q, "n": q.naam, "t": 0.0, "k": 0}
func _bel_tik(dt: float) -> void:
	if bel == null: return
	var o: float = bel.t; bel.t += dt
	if bel.t < 11.0 and int(o / 2.2) != int(bel.t / 2.2) or o == 0.0: if is_instance_valid(bel.q): g.sfx.speel("tril", bel.q.position + Vector3(0, .3, 0), 4)
	if bel.t > 15.0: bel = null
# ------------------------------------------------------------------ iemand gaat dood
func let_op(s) -> void:
	## kijkt naar elk slachtoffer dat bij mij hoort en door mij is geraakt
	if s.has_meta("naaste") and s.dood and not s.has_meta("geteld"):
		s.set_meta("geteld", true); var n: String = s.get_meta("naaste"); if dood.has(n): dood[n]["naast_weg"] = INF
		spel.praatjes.zag("dood", s.p, "naaste"); last += 1.0; if spel.psyche: spel.psyche.erbij("", 1.0)
		stil = 10.0; grijs = 1.0; g.rijder.schok = 1.0; straks.append([5.5, _overgeven]); bewaar(); return
	if s.has_meta("geteld") or s.has_meta("doek"): return
	if not WIE.has(s.naam): return
	var door_mij: bool = s.has_meta("straat") or s.has_meta("schuld") or s.steken > 0 or s.teller.size() > 0
	if not door_mij or not s.klaar_ and not s.kop_af: return
	spel.herstel.let_op(s)
	if s.dood: s.set_meta("geteld", true); spel.praatjes.zag("dood", s.p, s.naam); spel.meld("schuld", {"a": "dood", "n": s.naam, "p": s.p})
	elif s.gebeld > 0.0 and s.iss >= 9 and not s.has_meta("ziekenhuis"): s.set_meta("ziekenhuis", true); spel.meld("schuld", {"a": "gewond", "n": s.naam})
func gebeurt(d: Dictionary, wie: int) -> void:
	var n := str(d.get("n", ""))
	match str(d.get("a", "")):
		"dood":
			if not WIE.has(n) or dood.has(n) or not d.get("p") is Vector2 or not (d.p as Vector2).is_finite(): return
			dood[n] = {"t": uur, "p": d.p, "opgebiecht": false, "ik": wie == spel.ik()}; gewond.erase(n); bewaar(); _leegte(n)
			if wie == spel.ik() and spel.psyche: spel.psyche.erbij(n, 1.0)
			if wie == spel.ik(): _nasleep(n)
			else: g.rijder.zeg("Verderop valt iets stil.", 4.0); grijs = maxf(grijs, .5)
		"gewond": if WIE.has(n) and not dood.has(n): gewond[n] = uur + ZIEKENHUIS; bewaar(); if wie == spel.ik() and n != "vera" and spel.psyche: spel.psyche.erbij(n, .4)
		"bloem": if dood.has(n): dood[n]["opgebiecht"] = bool(d.get("ja", false)); bewaar()
func alles() -> Dictionary: return {"dood": dood, "gewond": gewond.keys()}
func neem(d) -> void:
	## wie erbij komt, ziet dezelfde buurt
	if not d is Dictionary or not d.get("dood") is Dictionary: return
	for n in d.dood: if WIE.has(n) and not dood.has(n) and d.dood[n] is Dictionary and d.dood[n].get("p") is Vector2 and d.dood[n].p.is_finite(): dood[n] = {"t": uur - BLOEMEN_NA, "p": d.dood[n].p, "opgebiecht": false, "ik": false, "gast": true}; _leegte(n)
func _leegte(_n: String) -> void: spel.klant_check()      # er was er maar een van; _uitdunnen haalt de rest weg
func _nasleep(n: String) -> void:
	last += 1.0; stil = 16.0; grijs = 1.0; g.rijder.schok = 1.0; g.rijder.zeg("", .1); spel.geweld.strijd = 0.0; if spel.geweld.werk and spel.geweld.werk.s != "hoofd": spel.geweld.stop()
	flits_t = randf_range(70.0, 130.0)
	straks.append([5.5, _overgeven]); straks.append([11.0, func(): _mompel()]); straks.append([16.5, _naam.bind(n)])
func _overgeven() -> void:
	var j = g.jebbe
	if spel.geweld.werk: straks.append([.6, _overgeven]); return      # het komt toch wel, zodra de handen leeg zijn
	if g.verkeer.rijdt or not j.kan_iets() or spel.film.bezig or spel.fiets.rit: return
	j._start("kots"); spel.geluid_op("kots", j.position + Vector3(0, 1.4, 0), 0.0, .9); var v: Vector3 = -j.global_basis.z; var p: Vector3 = j.position + v * .55; p.y = Wereld.hoogte(p) + .015; for i in 3: Vies.groei(spel.overal.plas(p + Vector3(randf_range(-.12, .12), 0, randf_range(-.12, .12)), Vies.KOTS), randf_range(.12, .24), .4)
func _mompel() -> void:
	if not Stem.achteraf: return
	var i := randi() % 5; zeg_echt("%s_%d" % [g.karakter, i], g.jebbe, 1.6, -2.0); g.rijder.zeg("\"%s\"" % Stem.ECHT["%s_%d" % [g.karakter, i]], 4.0)
func _naam(n: String) -> void: g.rijder.zeg("%s, %d jaar.\n%s" % [n.capitalize(), Slacht.LEEFTIJD[n], WIE[n].zin], 8.0)
# ------------------------------------------------------------------ de plek
func _plek(n: String) -> Node3D:
	var o := Node3D.new(); g.add_child(o); var p: Vector2 = dood[n].p; var v: Vector3 = g.wereld.duw_stil(Vector3(p.x, 0, p.y), .3); o.position = Vector3(v.x, Wereld.hoogte(v), v.z); var r := RandomNumberGenerator.new(); r.seed = hash(n); o.rotation.y = r.randf() * TAU
	var groen := Vies.stof(Color(.10, .22, .07), .8); var kl := [Color(.85, .83, .78), Color(.62, .06, .10), Color(.80, .55, .12), Color(.55, .25, .50)]
	for b in 4:      # bosjes in folie
		var h := Node3D.new(); o.add_child(h); h.position = Vector3(r.randf_range(-.35, .35), .035, r.randf_range(-.18, .18)); h.rotation = Vector3(-PI / 2 + .16, r.randf_range(-.8, .8), 0); Vies.ding(h, Vies.buis(.075, .014, .36, 12), Vector3(0, .04, 0), Vies.stof(Color(.78, .80, .76, .35), .1))
		for i in 7: var q := Vector3(r.randf_range(-.06, .06), .20 + r.randf() * .07, r.randf_range(-.05, .05)); Vies.ding(h, Vies.buis(.002, .002, .30, 5), Vector3(q.x * .5, q.y - .15, q.z * .5), groen); Vies.ding(h, Vies.bol(.021 + r.randf() * .008, .03), q, Vies.stof(kl[(b + i % 2) % 4], .75))
	for k in 3: var kp := Vector3(-.28 + k * .27, .035, .30 + r.randf() * .06); Vies.ding(o, Vies.buis(.026, .024, .07, 12), kp, Vies.stof(Color(.55, .07, .06), .25, .5)); var li := OmniLight3D.new(); li.light_color = Color(1.0, .55, .22); li.light_energy = .35; li.omni_range = 1.6; o.add_child(li); li.position = kp + Vector3(0, .09, 0)
	var bord := Vies.ding(o, Vies.blok(Vector3(.30, .21, .006)), Vector3(.02, .36, -.30), Vies.stof(Color(.90, .89, .84), .9), Vector3(-.30, 0, 0)); Vies.ding(o, Vies.blok(Vector3(.016, .36, .012)), Vector3(.02, .18, -.31), Vies.stof(Color(.42, .31, .20), .9), Vector3.ZERO); var l := Label3D.new(); l.text = "%s\n%d jaar\n\n%s" % [n.capitalize(), Slacht.LEEFTIJD[n], hij(n, "We missen je, jongen." if n == "daan" else "We missen je.", "We missen je.")]; l.font_size = 30; l.pixel_size = .0012; l.modulate = Color(.08, .08, .09); l.outline_size = 0; l.shaded = true; l.position = Vector3(0, 0, .005); bord.add_child(l); return o
func _plekken_tik() -> void:
	var ik: Vector3 = g.jebbe.position
	for n in dood:
		var p := Vector3(dood[n].p.x, 0, dood[n].p.y); var af := Vector2(ik.x - p.x, ik.z - p.z).length()
		if not plekken.has(n) and uur - dood[n].t > BLOEMEN_NA and af < 120.0 and (af > 30.0 or not g.cam.is_position_in_frustum(p + Vector3(0, .4, 0))): plekken[n] = _plek(n)
		elif plekken.has(n) and af > 160.0: plekken[n].queue_free(); plekken.erase(n); _naast_weg(n)
	# soms staat er iemand
	if naast == null:
		for n in plekken:
			var af: float = plekken[n].position.distance_to(ik)
			if af > 26.0 and af < 90.0 and fmod(uur + absi(hash(n)) % 400, 480.0) < 240.0 and uur > dood[n].get("naast_weg", 0.0): _zet_naast(n); break
	elif naast.position.distance_to(ik) > 130.0: _naast_weg(naast_n)
func _zet_naast(n: String) -> void:
	naast = Vies.Figurant.new(); g.add_child(naast); naast_n = n; praat = ""; naast.start(WIE[n].model, Color(.035, .035, .042), 2.0, Color(.12, .12, .14)); naast.tafel = false; var o: Node3D = plekken[n]; var a: Vector3 = g.wereld.duw_stil(o.position + Vector3(.2, 0, 1.1), .3); naast.position = Vector3(a.x, Wereld.hoogte(a), a.z); var r: Vector3 = o.position - naast.position; naast.rotation.y = atan2(-r.x, -r.z); naast.knik = -26.0
func _naast_weg(n: String) -> void: if naast and naast_n == n: naast.queue_free(); naast = null; naast_n = ""; praat = ""
func bij_naast() -> bool: return naast != null and naast.position.distance_to(g.jebbe.position) < 2.4 and not g.verkeer.rijdt
func wat() -> Array:
	if zwart_doel > 0.0: return ["", ""]
	if bij_naast() and praat == "": return ["sd_praat", "E   erbij gaan staan"]
	if bij_naast() and praat == "klaar" and stil < 6.0: return ["sd_nog", "E   nog iets zeggen"]
	for n in plekken: if plekken[n].position.distance_to(g.jebbe.position) < 1.6 and not g.verkeer.rijdt and not bij_naast(): return ["sd_kijk", "E   kijken"]
	return []
func doe(k: String) -> void:
	match k:
		"sd_nog": spel._kies([["Zo. En nu bent u aan de beurt.", beurt], ["Weggaan", func(): pass]], "", 20.0)
		"sd_kijk":
			for n in plekken: if plekken[n].position.distance_to(g.jebbe.position) < 1.6: _naam(n); grijs = maxf(grijs, .7); straks.append([3.5, _hoor.bind(n)]); return
		"sd_praat":
			praat = "vraag"; var n := naast_n; var w: String = WIE[n].naast; naast.knik = 0.0; naast.kijk = 0.0; var t := zeg_echt("%s_%s" % [w, hij(n, "hem", "haar")], naast, 1.5); g.rijder.zeg("\"Kende u %s?\"" % hij(n, "hem", "haar"), 4.0); straks.append([t + .8, _keuze.bind(n)])
func _keuze(n: String) -> void:
	if not bij_naast() or naast_n != n: praat = ""; return
	zeg_echt("naast_" + n, naast, 1.5); g.rijder.zeg("\"%s\"" % Stem.ECHT["naast_" + n], 7.0); var l := [["Gecondoleerd.", _antw.bind(n, "dank")], ["Nee.", _antw.bind(n, "nee")]]
	if dood[n].ik: l.append(["Ik was het.", _biecht.bind(n)])
	l.append(["Zo. En nu bent u aan de beurt.", beurt]); l.append(["Niets zeggen", _antw.bind(n, "")]); spel._kies(l, "", 40.0, _antw.bind(n, ""))
func _antw(n: String, k: String) -> void:
	praat = "klaar"; if naast == null: return
	naast.knik = -26.0; if k == "": return
	var z := "%s_%s" % [WIE[n].naast, k]; zeg_echt(z, naast, 1.5); g.rijder.zeg("\"%s\"" % Stem.ECHT[z], 5.0); if dood[n].ik: grijs = 1.0; stil = 6.0; straks.append([5.0, _mompel])
func _biecht(n: String) -> void:
	praat = "klaar"; if naast == null: return
	stil = 12.0; grijs = 1.0; naast.schrik = .5; naast.kijk = 0.0; g.rijder.zeg("", .1); straks.append([4.5, _waarom.bind(n)])
func _waarom(n: String) -> void:
	if naast == null: return
	var z := "%s_waarom" % WIE[n].naast; zeg_echt(z, naast, 1.5); g.rijder.zeg("\"Waarom?\"", 5.0); spel._kies([["Ik weet het niet.", _na_waarom.bind(n, false)], ["De politie bellen", _na_waarom.bind(n, true)], ["Zo. En nu bent u aan de beurt.", beurt]], "", 40.0, _na_waarom.bind(n, false))
func beurt() -> void:
	## de speler kiest ervoor. Eerst zie je wat dat voor de ander is, daarna is het een gewoon mens op straat: je kunt slaan, stoppen, of 112 bellen
	if naast == null or spel.film.bezig or not is_instance_valid(naast): return
	spel._kies([]); praat = "beurt"; straks = straks.filter(func(q): return not q[1].get_method() in ["_waarom", "_keuze"]); stil = 0.0; var n := naast_n
	spel.film.speel("beurt", {"f": naast, "kar": g.karakter, "wie": WIE[n].naast, "o": plekken[n].position}, _los_op_straat.bind(n))
func _los_op_straat(n: String) -> void:
	if naast == null or not is_instance_valid(naast): return
	var w = g.buurt._maak_loper(naast.naam, 7, ""); g.buurt._weg_kleding(w, Color(.035, .035, .042), 2.0, Color(.12, .12, .14)); var p: Vector3 = naast.position; w.p = Vector2(p.x, p.z); w.h = p.y; var r: Vector2 = Vector2(g.jebbe.position.x, g.jebbe.position.z) - w.p; w.dir = r.normalized() if r.length() > .05 else Vector2(0, 1); w.vast = false; w.deel["naaste"] = n; w.deel["nat_t"] = 1e9
	g.buurt.lopers.append(w); g.buurt._houding(w, .016); w.n.position = p; w.n.rotation.y = atan2(-w.dir.x, -w.dir.y); dood[n]["naast_weg"] = uur + 1800.0; _naast_weg(n); g.wereld.speler = g.jebbe.position
	g.buurt.aan_de_loop(w)
	var d: Dictionary = spel.geweld._deel(w); d["moed"] = 0.0; d.st = "duizel"; d.t = 1.6; w.deel["stuurt"] = spel.geweld._stuur; w.deel["schrik"] = 1.0; spel.geweld.strijd = 8.0
func smeek_naaste(q) -> void:
	var id: int = q.get_instance_id(); var i: int = gezegd.get(id, 0); if i >= 2 or q.bewust < .5: return
	gezegd[id] = i + 1; var k := "beurt_%s_%d" % [WIE[q.get_meta("naaste")].naast, i]; zeg_echt(k, q); g.rijder.zeg("\"%s\"" % Stem.ECHT[k], 4.0); grijs = maxf(grijs, .4)
func _na_waarom(n: String, politie: bool) -> void:
	dood[n]["opgebiecht"] = true; bewaar()
	if not politie:
		if naast: naast.schrik = 0.0; naast.knik = -26.0; var z := "%s_ga" % WIE[n].naast; zeg_echt(z, naast, 1.5); g.rijder.zeg("\"Gaat u maar weg.\"", 5.0)
		return
	spel.praatjes.politie_weet(); zwart_doel = 1.0; tekst_l.text = "Je vertelt alles.\n\nDe agent schrijft het op zonder je aan te kijken. Het duurt drie uur.\nAan het eind vraagt %s hoe %s heette.\n\n%s.\n\n%s\n\n\nHet maakt niemand levend." % ["ze", hij(n, "hij", "ze"), n.capitalize(), WIE[n].zin]; g.jebbe.wil.move = Vector3.ZERO; last = maxf(0.0, last - 1.0); straks.append([13.0, _licht_aan])
func _licht_aan() -> void: zwart_doel = 0.0; uur += 600.0; _naast_weg(naast_n)
func _hoor(n: String) -> void:
	if not Stem.achteraf: return
	## je hoort het nog een keer
	var k := "%s_smeek%d" % [n, randi() % 3]; zeg_echt(k, g.jebbe, 1.7, -9.0); g.rijder.zeg("\"%s\"" % Stem.ECHT[k], 3.5)
# ------------------------------------------------------------------ de buurt
func rouw(naam: String, bij: Node3D) -> bool:
	## in plaats van een grap. Geeft waar als er iets gezegd is
	if dood.is_empty() or not WIE.has(naam): return false
	if not Stem.achteraf: return randf() < .7      # na een dode maakt niemand nog een grap; ze zeggen gewoon niets
	if randf() > .45 + .14 * dood.size(): return false
	var l: Array = dood.keys().filter(func(q): return q != naam); if l.is_empty(): return false
	var k: String = "%s_gehoord_%s" % [naam, l.pick_random()] if randf() < .6 else "%s_stil" % naam
	if spel.geweld.bebloed > .4 and spel.geweld.mes_uit: k = "%s_jij" % naam
	if not Stem.ECHT.has(k): return false      # niet iedereen heeft elke zin
	zeg_echt(k, bij, 1.6, 0.0); var lb := Label3D.new(); lb.text = Stem.ECHT[k]; lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED; lb.pixel_size = .0019; lb.font_size = 40; lb.outline_size = 12; lb.width = 620; lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; lb.modulate = Color(.80, .82, .85); bij.add_child(lb); lb.position.y = 2.1; get_tree().create_timer(4.5).timeout.connect(Vies._op.bind(lb.get_instance_id())); return true
# ------------------------------------------------------------------ elk beeld
func na(dt: float) -> void:
	klok += dt; uur += dt; vuil += dt; if vuil > 30.0: bewaar()
	position = Vector2.ZERO; size = get_viewport_rect().size; doek_.size = size
	for s in g.buurt.slacht: if s.baas == 0: let_op(s)
	_bel_tik(dt); if int(klok) != int(klok - dt): _plekken_tik(); _uitdunnen()
	for q in straks: q[0] -= dt
	while straks.any(func(q): return q[0] <= 0.0):
		for i in straks.size(): if straks[i][0] <= 0.0: var f: Callable = straks[i][1]; straks.remove_at(i); f.call(); break
	stil = maxf(0.0, stil - dt); if stil > 0.0: g.rijder.schok = maxf(g.rijder.schok, .8); g.jebbe.snelheid = minf(g.jebbe.snelheid, 1.5)
	# de kleur komt terug, maar niet helemaal
	var bodem := clampf(dood.size() * .055, 0.0, .45); grijs = move_toward(grijs, bodem, dt * (.03 if stil <= 0.0 else 0.0)); zwart = move_toward(zwart, zwart_doel, dt * .9)
	if dood.values().any(func(q): return q.ik) and stil <= 0.0 and not spel.film.bezig and zwart <= 0.0 and Stem.achteraf:
		flits_t -= dt
		if flits_t <= 0.0: flits_t = randf_range(150.0, 330.0) / (1.0 + last * .25); var l: Array = dood.keys().filter(func(n): return dood[n].ik); grijs = maxf(grijs, .8); g.rijder.schok = maxf(g.rijder.schok, .55); _hoor(l.pick_random())
	if naast: naast.tik(dt, g.cam.global_position); if naast_n != "" and bij_naast() and praat == "vraag": var r: Vector3 = g.jebbe.position - naast.position; naast.rotation.y = lerp_angle(naast.rotation.y, atan2(-r.x, -r.z), 1 - exp(-dt * 3.0))
	if zwart_doel > 0.0: g.jebbe.wil.move = Vector3.ZERO; g.jebbe.walk = Vector3.ZERO
	var aan: bool = (grijs > .01 or zwart > 0.0 or warp > .002) and not spel.film.bezig and not g.menu.open_; doek_.visible = aan
	if aan: mat.set_shader_parameter("warp", warp); mat.set_shader_parameter("tijd", fmod(klok, 3600.0)); mat.set_shader_parameter("grijs", grijs); mat.set_shader_parameter("rand", clampf(grijs - .3, 0, 1) * .8); mat.set_shader_parameter("zwart", zwart)
	tekst_l.visible = zwart > .95; tekst_l.position = Vector2(size.x * .2, 0); tekst_l.size = Vector2(size.x * .6, size.y); queue_redraw()
func _uitdunnen() -> void:
	## dubbelgangers van wie dood is of in het ziekenhuis ligt, verdwijnen zodra niemand kijkt
	for l in [g.buurt.lopers, g.buurt.fietsers]:
		for w in l.duplicate():
			var lp: bool = w.get("punten") != null; var nm: String = w.mens.naam if lp else w.x.mens.naam; if w.baas != 0 or not WIE.has(nm) or leeft(nm) or lp and (w.vast and w.soort == "" or w.deel.has("gw")): continue
			var p: Vector2 = w.p if lp else w.c; var af := p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z))
			if (af > 12.0 and not g.cam.is_position_in_frustum(Vector3(p.x, 1, p.y)) or af > 60.0) and not g.net.mensen.ander_bij(p, 50.0): g.buurt._weg(w)
func _draw() -> void:
	if bel == null or spel.film.bezig: return
	var a := clampf(bel.t * 3.0, 0, 1) * clampf((15.0 - bel.t) * 1.5, 0, 1); var b := Vector2(250, 330); var tr := (sin(klok * 70.0) * 2.0 if bel.t < 11.0 and fmod(bel.t, 2.2) < .9 else 0.0); var p := Vector2(size.x - b.x - 56 + tr, size.y - b.y - 130); var naam_: String = WIE[bel.n].belt
	draw_style_box(O_.vlak(Color(.02, .02, .025, .96 * a), 26, Color(.16, .16, .17, a), 4), Rect2(p, b)); var f: Font = O_.letter(true); var f2: Font = O_.letter(false)
	if bel.t < 11.0: draw_circle(p + Vector2(b.x * .5, 104), 40, Color(.30, .33, .38, a)); draw_string(f, p + Vector2(0, 118), naam_.left(1), HORIZONTAL_ALIGNMENT_CENTER, b.x, 38, Color(1, 1, 1, a)); draw_string(f, p + Vector2(0, 184), naam_, HORIZONTAL_ALIGNMENT_CENTER, b.x, 24, Color(1, 1, 1, a)); draw_string(f2, p + Vector2(0, 212), "belt ...", HORIZONTAL_ALIGNMENT_CENTER, b.x, 17, Color(.8, .8, .8, a)); draw_circle(p + Vector2(70, 278), 25, Color(.75, .14, .12, a)); draw_circle(p + Vector2(b.x - 70, 278), 25, Color(.16, .62, .25, a))
	else: draw_string(f2, p + Vector2(0, 150), "1 gemiste oproep", HORIZONTAL_ALIGNMENT_CENTER, b.x, 18, Color(.85, .85, .85, a)); draw_string(f, p + Vector2(0, 184), naam_, HORIZONTAL_ALIGNMENT_CENTER, b.x, 24, Color(1, 1, 1, a))
