extends SceneTree
## Slagerij Het Lieve Mensje helemaal doorgespeeld met twee spelers. H = Juan (host), G = Jebbe.
const PAD := "res://scenes/open_wereld.tscn"
var H; var G; var f := 0; var stap := 0; var t := 0.0; var fout := 0; var goed := 0; var w = null; var m := {}; var Sl
func _initialize() -> void:
	seed(4)
	for n in ["H", "G"]: var k := Node.new(); k.name = n; root.add_child(k); set_multiplayer(MultiplayerAPI.create_default_interface(), "/root/" + n)
	H = _wereld("H"); G = _wereld("G")
func _wereld(n: String): var s = load(PAD).instantiate(); s.name = "W"; root.get_node(n).add_child(s); return s
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func zet(g, p: Vector3) -> void: g.spel.reis(p); g.jebbe.plaats(p, 0); g.vorig_p = Vector3.INF
func verder() -> void: stap += 1; t = 0.0
func hint(wat: String) -> void: var h: String = H.spel.hint(); eis(h.contains(wat), "hint '%s'  (%s)" % [wat, h.left(70)])
func kies(tekst: String) -> bool:
	for i in H.spel.keuzes.size(): if H.spel.keuzes[i][0].contains(tekst): H.spel.toets(KEY_1 + i); return true
	print("   geen keuze '", tekst, "' in ", H.spel.keuzes.map(func(q): return q[0])); return false
func gelijk() -> bool: var a = H.spel.slager; var b = G.spel.slager; return a.geld == b.geld and a.vrd == b.vrd and a.up.keys() == b.up.keys() and a.hok.size() == b.hok.size() and a.order == b.order and a.stijl == b.stijl
func _stil() -> Array: return [0.0, 0.0, true]
func _ja() -> bool: return true
func _process(d: float) -> bool:
	if not H.is_node_ready() or not G.is_node_ready(): return false
	f += 1; t += d; var S = H.spel.slager; var T = G.spel.slager
	if f == 5:
		Sl = S.Sl
		for x in [H, G]: x.verkeer.aantal = 0; x.buurt.aantal_f = 0; x.spel.slager.geld = 0; x.spel.slager.up = {}; x.spel.slager.hok = []; x.spel.slager.gezegend = 0; for k in x.spel.slager.vrd: x.spel.slager.vrd[k] = 0
		H.kies_karakter("juan"); G.kies_karakter("jebbe"); H.net.host()
	if f == 8: G.net.verbind("127.0.0.1")
	if f < 12: return false
	match stap:
		0:
			if H.net.spelers.size() and G.net.spelers.size() and H.spel._met("jebbe"): zet(H, Sl.SLEUTEL); zet(G, Sl.BALIE + Vector3(-2.6, 0, 3)); verder()
			elif f > 3000: print("FOUT geen verbinding"); return true
		1: if t > 1.0: eis(H.jebbe.position.distance_to(Sl.SLEUTEL) < .5, "bij de sleutels kun je staan"); hint("busje pakken"); H.spel.e(); eis(S._wagen_ok() and S.wagen.n.has_node("reclame"), "busje met reclame"); verder()
		2:
			if t < .5: return false
			if not m.has("uit"): m.uit = 1; t = 0.0; eis(S._wagen_ok(), "het busje blijft staan terwijl je binnen bent"); zet(H, Sl.SDEUR); return false
			H.rijder.instappen(S.wagen); H.rijder.invoer = _stil; verder()
		3: if t > 2.0: eis(H.verkeer.rijdt == S.wagen, "je kunt erin rijden"); H.rijder.uitstappen(); verder()
		4: if t > 1.0: eis(H.verkeer.rijdt == null, "en uitstappen"); H.verkeer._weg(S.wagen); zet(H, Vector3(-3.5, 0, 33)); verder()
		5: # iemand ophalen
			for q in H.buurt.lopers: if not q.vast and q.n.visible and H.spel.Stem.Z.has(q.mens.naam) and not q in H.net.spelers.values().map(func(x): return x.lijf): w = q; break
			if w == null: return t > 20.0 and _uit()
			w.v0 = 0.0; w.v = 0.0; m.wie = w.mens.naam; S.wagen = H.verkeer.uit_parkeervak({"p": Vector3(w.p.x + 5, 0, w.p.y), "yaw": 0.0, "t": 2, "c": Color(.8, .8, .8), "k": 2, "nodes": [], "v": {"d": []}, "box": AABB()}); zet(H, Vector3(w.p.x + 1.1, 0, w.p.y)); verder()
		6: if t > .4: hint("in het busje trekken"); m.n = H.buurt.lopers.size(); H.spel.geweld.vast = _ja; H.spel.e(); verder()
		7: if t > 14.0 or S.lading.size() and t > 1.6: eis(S.lading.size() == 1 and S.lading[0].wie == m.wie and not w in H.buurt.lopers, "%s ligt in het busje" % m.wie); H.jebbe.plaats(Vector3(S.wagen.pos.x + 1.6, 0, S.wagen.pos.y), 0); H.vorig_p = Vector3.INF; H.spel.menu_open(); eis(kies("loslaten"), "loslaten kan"); verder()
		8: if t > .3: eis(S.lading.is_empty() and H.buurt.lopers.any(func(q): return q.mens.naam == m.wie and q.v0 > 2.0), "en dan rent hij weg"); verder()
		9: # uitladen
			H.verkeer._weg(S.wagen); zet(H, Sl.SLEUTEL); S._bus(); S.lading = [{"wie": "henk", "kl": [Color(.3, .28, .2), 0.0, Color(.4, .4, .4)]}]; zet(H, Vector3(Sl.SDEUR.x, 0, Sl.SDEUR.z)); verder()
		10: if t > .5: hint("uitladen"); H.spel.e(); verder()
		11: if t > .5: eis(S.hok.size() == 1 and T.hok.size() == 1 and S.lading.is_empty(), "henk staat in de scharrelruimte, bij allebei"); zet(H, Sl.STROOM + Vector3(.1, 0, -1.2)); zet(G, Sl.STROOM + Vector3(1.4, 0, -2.4)); verder()
		12: if t > .5: eis(S.stal.size() == 1 and T.stal.size() == 1, "en is te zien"); hint("volgende: Henk"); H.spel.e(); eis(H.spel.keuzes.size() == 4, "keuze: slachten, onverdoofd, loslaten of niet"); eis(kies("Toch even niet"), "niets doen kan"); verder()
		13: if t > .5: eis(S.hok.size() == 1 and not H.spel.film.bezig, "dan gebeurt er niets"); H.spel.e(); eis(kies("Henk loslaten"), "loslaten"); verder()
		14: if t > .5: eis(S.hok.is_empty() and T.hok.is_empty(), "vrij, bij allebei"); H.spel.meld("slager", {"a": "uitladen", "l": [{"wie": "henk", "kl": [Color(.3, .28, .2), 0.0, Color(.4, .4, .4)]}]}); verder()
		15: if t > .5: H.spel.e(); eis(kies("Stroomstoot"), "slachten"); verder()
		16: if t > .5: eis(H.spel.film.bezig and G.spel.film.bezig and H.spel.film.A.size() == 2, "scene bij allebei, samen in beeld"); verder()
		17:
			if not H.spel.film.bezig and not G.spel.film.bezig: eis(S.vrd.arm + S.vrd.oog + S.vrd.been >= 4 and S.hok.is_empty() and gelijk(), "opbrengst in de toonbank, bij allebei gelijk"); eis(S.bak.get_child_count() > 10, "en te zien"); S.kl_t = 0.0; zet(H, Sl.BALIE); verder()
			elif t > 60.0: eis(false, "scene loopt vast"); return _uit()
		18:
			if S.klanten.size() and S.klanten[0].klaar: eis(T.klanten.size() and T.klanten[0].id == S.klanten[0].id, "klant aan de balie: %s wil %s" % [S.klanten[0].dier, S.klanten[0].wil]); hint("verkopen"); m.g = S.geld; H.spel.e(); verder()
			elif t > 30.0: eis(false, "geen klant"); return _uit()
		19: if t > .5: eis(S.geld > m.g and gelijk(), "geld verdiend: %d" % S.geld); zet(H, Vector3(-3.5, 0, 33)); zet(G, Vector3(-3.5, 0, 36)); zet(H, Sl.O + Vector3(12, 0, -20)); m.g = S.geld; verder()
		20:
			if S.geld > m.g: eis(true, "ze rekenen ook zelf af als er niemand is"); verder()
			elif t > 60.0: eis(false, "zelf afrekenen"); verder()
		21: # upgrades
			zet(H, Sl.KANTOOR + Vector3(.2, 0, 0)); H.spel.toets(KEY_G); verder()
		22:
			if t > .5: hint("computer"); H.spel.e(); m.u = S.up.size(); kies("Slachtmachine"); eis(S.up.size() == m.u, "zonder geld geen machine"); for x in [H, G]: x.spel.slager.geld = 5000
			if t > .5: verder()
		23:
			for q in ["Gehaktmolen", "Heilig", "Vleesmarkt", "Grotere", "slachtmachine"]: H.spel._kies([]); S._pc(); eis(kies(q), "kopen: " + q)
			verder()
		24: if t > .5: eis(S.up.size() == 5 and T.up.size() == 5 and gelijk() and S.geld == 5000 - 300 - 350 - 400 - 450 - 900, "alles gekocht en afgerekend"); eis(S.machine != null and S.molen != null and S.altaar != null and S.ruimte() == 4, "en neergezet"); S.vrd.arm = 2; T.vrd.arm = 2; zet(H, Sl.MOLEN + Vector3(0, 0, 1.2)); verder()
		25: if t > .5: hint("molen"); m.gh = S.vrd.gehakt; H.spel.e(); verder()
		26: if t > .5: eis(S.vrd.gehakt == m.gh + 2 and S.vrd.arm == 1 and gelijk(), "arm wordt gehakt"); zet(H, Sl.KANTOOR + Vector3(.2, 0, 0)); H.spel._kies([]); S._markt(); eis(H.spel.keuzes.size() == 4, "drie rare bestellingen"); H.spel._kies([]); H.spel.meld("slager", {"a": "order", "i": 3}); verder()
		27:
			if t > .3: eis(S.stijl == "disco" and T.stijl == "disco" and not S._compleet(), "bestelling: eerst nog slachten in discolicht"); for i in 3: H.spel.meld("slager", {"a": "uitladen", "l": [{"wie": ["henk", "anja", "daan"][i], "kl": [Color(.3, .28, .2), 0.0, Color(.4, .4, .4)]}]})
			if t > .3: zet(H, Sl.STROOM + Vector3(.1, 0, -1.2)); verder()
		28: if t > .5: H.spel.e(); eis(kies("Heilig"), "heilig slachten"); verder()
		29:
			if t > 1.0 and not H.spel.film.bezig and not G.spel.film.bezig: eis(S.gezegend > 5 and S.stijl == "" and S.hok.size() == 2 and gelijk(), "gezegend vlees, disco gelukt"); eis(S.prijs("arm") == 68, "en duurder"); m.g = S.geld; zet(H, Sl.KANTOOR + Vector3(.2, 0, 0)); S._pc(); eis(kies("Bestelling versturen"), "versturen"); verder()
			elif t > 60.0: eis(false, "heilige scene loopt vast"); return _uit()
		30: if t > .3: eis(S.geld >= m.g + 420 and S.order == -1 and gelijk(), "betaald door een anonieme gans"); zet(H, Sl.STROOM + Vector3(.1, 0, -1.2)); H.spel._kies([]); H.spel.e(); eis(kies("slachtmachine"), "in de machine"); m.b = S.vrd.been; verder()
		31: if t > 12.0: eis(S.vrd.been >= m.b - 1 and S.hok.size() < 2 and S.mach_t <= 0.0 and gelijk(), "mens erin, stukjes eruit"); m.h = S.hok.size(); zet(H, Sl.BALIE); zet(G, Sl.BALIE + Vector3(-2.6, 0, 3)); verder()
		32:
			if S.hok.is_empty(): eis(true, "de machine gaat vanzelf door als je er niet bij staat"); verder()
			elif t > 40.0: eis(false, "automatisch slachten"); verder()
		33: if t > 12.0: S.bewaar(); var cf := ConfigFile.new(); eis(cf.load("user://slagerij.cfg") == OK and int(cf.get_value("zaak", "geld", -1)) == S.geld and cf.get_value("zaak", "upgrades", []).size() == 5, "wordt bewaard"); eis(gelijk(), "beide spelers tot het eind gelijk"); return _uit()
	return false
func _uit() -> bool: DirAccess.remove_absolute(ProjectSettings.globalize_path("user://slagerij.cfg")); print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
