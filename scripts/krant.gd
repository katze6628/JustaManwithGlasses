extends RefCounted
## De Wijkbode: een gratis krantje dat er elke avond weer net naast zit. Alles hierin is verzonnen.
static func _kies(a: Array, z: int) -> String: return a[z % a.size()]
static func _naam(m: Dictionary) -> String:
	var v := String(m.vol).get_slice(".", 0); var d := v.split(", "); return "%s (%s)" % [d[0], d[1]] if d.size() > 1 and d[1].is_valid_int() else d[0]
static func erg(g: Dictionary) -> int:
	if g.is_empty() or g.get("weg", false): return 0
	var d: int = g.mensen.filter(func(m): return m.lot == "dood").size(); return clampi(d + (1 if g.mensen.any(func(m): return m.get("open", false)) else 0) + (1 if g.mensen.size() > 0 and g.get("klappen", 0) > 0 else 0), 0, 4)
static func signalement(g: Dictionary) -> Array:
	var e := erg(g); var z: int = g.nacht
	return [["Man met bril.\nLiep weg. Niemand gewond.\nDat vinden wij verdacht.", "Man met bril, 1.72 m.\nOf 1.90 m. Droeg iets.", "Man met bril, minstens 2 meter.\nRook volgens getuigen \"naar boos\".", "Man met bril en slagtanden.\nBreed. Heel breed.", "Man met bril. Mogelijk meerdere\nmannen. Mogelijk geen man."][e], ["Tekening: wijkagent Henk, avondcursus potlood (les 2 van 10).", "Tekening gemaakt op basis van drie getuigen die het oneens waren.", "Lijkt hij op uw buurman? Dan is het uw buurman niet.", "Tip? Bel het politiebureau. Tussen 9 en 5. Niet op woensdag."][z % 4]]
static func artikel(g: Dictionary) -> Dictionary:
	var z: int = g.nacht; var P: Array = ["in de steeg achter de snackbar", "in parkeergarage P-3", "in het casino", "in de donkere steeg", "op het dak van het casino"]; var waar: String = P[g.plek]; var u := {"kop": "", "sub": "", "tekst": "", "kort": [], "erg": erg(g)}
	var dood: Array = g.mensen.filter(func(m): return m.lot == "dood"); var open: Array = g.mensen.filter(func(m): return m.get("open", false) and m.lot != "dood"); var sneden: Array = g.mensen.filter(func(m): return m.lot == "mes"); var arm: Array = g.mensen.filter(func(m): return m.lot == "arm"); var ving: Array = g.mensen.filter(func(m): return m.lot == "vingers"); var keel: Array = g.mensen.filter(func(m): return m.lot == "keel")
	var gered: int = g.get("gered", 0); var al := []
	if g.get("weg", false):
		u.kop = _kies(["Niets gebeurd %s" % waar, "Man loopt weg van ruzie, buurt verbijsterd", "Rustige nacht: redactie weet niet wat ze moet schrijven"], z); u.sub = "Getuigen: \"Hij draaide zich gewoon om.\""
		al = ["Een man met een bril heeft gisteravond %s besloten om niet te vechten. Hij draaide zich om en liep naar huis." % waar, "Een groep jongens lachte hem na. \"Maar na een minuut wisten we eigenlijk niet meer waarom,\" zegt een van hen.", "Er vielen geen gewonden. De spoedeisende hulp meldt dat de koffie warm bleef. De wijkagent noemt het \"het beste nieuws van dit jaar, en niemand gaat het lezen\"."]
	elif dood.size() > 0:
		u.kop = ("%d doden" % dood.size() if dood.size() > 1 else "%s dood gevonden" % dood[0].naam) + " " + waar; u.sub = _kies(["Politie zoekt man met bril", "\"Hij had nog een bericht openstaan\"", "Buurt legt bloemen, gemeente legt zand"], z)
		var n: Array = dood.map(func(m): return _naam(m)); al.append("%s %s gisteravond dood gevonden %s. Een hondenuitlater vond %s kort na middernacht. De hond wilde niet verder." % [" en ".join(n), "zijn" if n.size() > 1 else "is", waar, "hen" if n.size() > 1 else "hem"])
		al.append(_kies(["\"Hij was geen lieverd,\" zegt een buurvrouw. \"Maar hij droeg wel altijd mijn boodschappen naar boven.\"", "Zijn moeder heeft de lamp in de gang aangelaten. \"Hij komt altijd laat,\" zegt ze.", "Collega's hebben zijn stoel aan de kant gezet. Maandag begint er iemand anders."], z))
	elif open.size() > 0:
		u.kop = "Steekpartij %s: darmen buiten de buik" % waar; u.sub = "%s overleeft, chirurg: \"Alles zat er nog\"" % open[0].naam
		al = ["%s is gisteravond met een opengesneden buik naar het ziekenhuis gebracht. Zijn darmen lagen deels buiten zijn lichaam. Hij was bij kennis en vroeg steeds van wie ze waren." % _naam(open[0]), "Artsen hebben zijn darmen gespoeld, meter voor meter nagekeken en teruggelegd. \"Mensen denken dat je dan meteen dood bent,\" zegt de dienstdoende chirurg. \"Meestal niet. Je hebt vooral heel veel tijd om na te denken.\""]
	elif arm.size() + ving.size() + keel.size() + sneden.size() > 0:
		if arm.size() > 0: u.kop = "Botbreuk hoorbaar tot op de derde verdieping"; u.sub = "\"Ik dacht dat er een stoel stukging\""; al.append("%s heeft een open breuk van beide botten in zijn onderarm. Hij krijgt twee platen en twaalf schroeven. Een bewoonster hoorde de knak door dubbel glas heen." % _naam(arm[0]))
		elif sneden.size() > 0: u.kop = "Steekpartij %s: slachtoffer vol sneden" % waar; u.sub = "\"Die armen hield hij omhoog. Dat was zijn redding\""; al.append("%s is behandeld aan snijwonden, vooral aan zijn onderarmen. Volgens het ziekenhuis kreeg hij die doordat hij zich verweerde." % _naam(sneden[0]))
		elif ving.size() > 0: u.kop = "Vingers één voor één gebroken"; u.sub = "Dader nam er volgens getuigen \"de tijd voor\""; al.append("%s kan voorlopig niet typen, knopen of zwaaien. Een getuige zag dat de dader na iedere vinger even wachtte. \"Alsof hij het zelf ook niet wist.\"" % _naam(ving[0]))
		else: u.kop = "Man bijna gewurgd, dader laat los"; u.sub = "\"Hij keek naar zijn eigen handen\""; al.append("%s is met een gekneusde keel naar huis gestuurd. Hij praat hees en zegt alleen dat het ineens ophield." % _naam(keel[0]))
	elif g.get("verneder", 0) > 0: u.kop = "Smeerboel %s: gemeente stuurt hogedrukspuit" % waar; u.sub = "\"Het was geen hond\""; al.append("Reinigingsdienst Schoon & Zoon trof vanochtend %s sporen aan die niet van een dier waren. Medewerkers kregen de rest van de dag vrij en een mok thee." % waar)
	elif g.get("klappen", 0) > 0: u.kop = _kies(["Vechtpartij %s" % waar, "Knokpartij: niemand heeft iets gezien, iedereen heeft het gefilmd", "Weer ruzie %s" % waar], z); u.sub = "Aantal tanden op straat: %d" % maxi(g.get("tanden", 0), 0); al.append("Gisteravond is %s gevochten. Er vielen blauwe plekken, en ook een paar stiltes. Aangifte is niet gedaan. Dat doen ze daar nooit." % waar)
	else: u.kop = "Ruzie %s loopt met een sisser af" % waar; u.sub = "Niemand aangehouden"; al.append("Er werd geschreeuwd. Daarna niet meer.")
	if not g.get("weg", false):
		if dood.size() > 0 and open.size() > 0: al.append("%s werd met een open buik gevonden. Hij leeft." % open[0].naam)
		if gered > 0: al.append("Een onbekende belde 112 en drukte zijn jas op de wond tot de ambulance er was. Daarna was hij weg. De politie zou hem graag bedanken. En daarna aanhouden.")
		elif g.get("mesneer", 0) > 0: al.append("Er lag een mes op de grond. Volgens een getuige had iemand het vast, en legde hij het weer neer. \"Dat zie je nooit,\" zegt ze.")
		elif g.get("messchop", 0) > 0: al.append("Onder een auto werd een keukenmes gevonden, weggeschopt voordat iemand het kon gebruiken.")
		if g.get("verneder", 0) > 0 and u.kop.find("Smeerboel") < 0: al.append("Op de plek is ook ontlasting aangetroffen. Het onderzoek daarnaar is \"met tegenzin\" gestart.")
		al.append(["De dader is volgens getuigen een man met een bril. In deze wijk wonen er elfhonderd.", "Een woordvoerder noemt de dader \"verward\". Gevraagd wat dat betekent, zegt hij dat hij het moet opzoeken.", "De politie sluit niets uit. \"Ook niet dat we het gewoon nooit weten.\""][z % 3])
	u.tekst = "\n\n".join(al)
	var kort := ["TANDARTS WIM\nGratis gebitscontrole. Wij kopen ook in. Geen vragen, contant geld.", "WEER\nRegen. Morgen ook. Overmorgen iets anders: natte regen.", "GEVONDEN\nEén volle luier, achter de garage. Eigenaar mag hem houden.", "OPROEP\nWie heeft de foto's van mijn zoon van de lantaarnpaal gehaald? Er zat plakband bij.", "SNACKBAR\nNieuwe eigenaar gezocht. Oude eigenaar ook.", "CURSUS\nTekenen voor agenten. Nog acht plaatsen vrij. Dringend.", "WACHTLIJST\nDe wachtlijst voor hulp is nu vijftien maanden. De wethouder noemt dat \"een getal\"."]
	u.kort = [kort[z % 7], kort[(z * 3 + 1) % 7] if kort[(z * 3 + 1) % 7] != kort[z % 7] else kort[(z + 4) % 7], kort[6] if z % 3 == 0 and z % 7 != 6 else kort[1 if z % 7 != 1 else 5]]
	return u

static func pagina(ouder: Node, g: Dictionary, foto: Texture2D) -> Control:
	## de krant als pagina op het scherm
	var a := artikel(g); var ser := SystemFont.new(); ser.font_names = ["Noto Serif", "DejaVu Serif", "Liberation Serif", "Times New Roman", "Georgia"]; var vet := SystemFont.new(); vet.font_names = ser.font_names; vet.font_weight = 800
	var p := Panel.new(); var st := StyleBoxFlat.new(); st.bg_color = Color(.89, .87, .80); st.shadow_size = 26; st.shadow_color = Color(0, 0, 0, .7); p.add_theme_stylebox_override("panel", st); p.size = Vector2(1000, 660); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; ouder.add_child(p)
	var ink := Color(.09, .085, .08)
	var l := func(t: String, x: float, y: float, w: float, h: float, gr: int, f: Font, k := ink, mid := false) -> Label:
		var q := Label.new(); q.text = t; q.add_theme_font_override("font", f); q.add_theme_font_size_override("font_size", gr); q.add_theme_color_override("font_color", k); q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; q.add_theme_constant_override("line_spacing", 1); q.clip_text = false
		if mid: q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p.add_child(q); q.position = Vector2(x, y); q.size = Vector2(w, h); return q
	var lijn := func(x: float, y: float, w: float, h: float) -> void: var c := ColorRect.new(); c.color = ink; c.position = Vector2(x, y); c.size = Vector2(w, h); p.add_child(c)
	l.call("De Wijkbode", 30, 8, 940, 60, 46, vet, ink, true); lijn.call(30, 70, 940, 2); lijn.call(30, 92, 940, 1)
	l.call("Gratis, en dat merk je", 30, 71, 300, 20, 13, ser); l.call("Avondeditie, dag %d" % g.nacht, 350, 71, 300, 20, 13, ser, ink, true); var o: Label = l.call("Oplage: teveel", 670, 71, 300, 20, 13, ser); o.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.call(a.kop, 30, 100, 690, 90, 34 if String(a.kop).length() < 42 else 28, vet); l.call(a.sub, 30, 186, 690, 28, 18, ser, Color(.28, .26, .24))
	var f := TextureRect.new(); f.position = Vector2(30, 222); f.size = Vector2(336, 206); f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; f.clip_contents = true; f.texture = foto; var m := ShaderMaterial.new(); m.shader = load("res://shaders/krantfoto.gdshader"); f.material = m; p.add_child(f)
	l.call("De plek, vanmiddag. Foto: stagiair", 30, 430, 336, 20, 12, ser, Color(.3, .28, .26))
	# twee kolommen: links onder de foto, rechts ernaast
	var alin: PackedStringArray = String(a.tekst).split("\n\n"); var links: String = alin[0]; var rechts := "\n\n".join(alin.slice(1)); l.call(links, 30, 456, 336, 190, 16, ser); l.call(rechts, 384, 222, 336, 420, 16, ser)
	lijn.call(738, 104, 1, 536); var tk: Control = load("res://scripts/tekening.gd").new()
	if not g.get("weg", false) or g.nacht > 1:
		tk.erg = a.erg; tk.zaad = g.nacht; tk.alleen_kop = true; tk.size = Vector2(190, 196); tk.position = Vector2(768, 104); p.add_child(tk); l.call("Zo ziet hij er niet uit, zegt de politie.", 752, 304, 222, 40, 13, ser, Color(.3, .28, .26), true)
	var y := 352.0
	for q in a.kort: lijn.call(752, y, 222, 1); l.call(String(q).get_slice("\n", 0), 752, y + 4, 222, 18, 14, vet); l.call(String(q).get_slice("\n", 1), 752, y + 22, 222, 66, 13, ser); y += 96
	return p
