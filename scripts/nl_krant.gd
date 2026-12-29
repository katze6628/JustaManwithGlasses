extends CanvasLayer
## De Beïnvloeder. Onze waarheid wordt uw waarheid.
## Ligt elke ochtend om zes uur in het rek. Wie hem niet pakt, leest hem niet. Er staat in wat er gisteren gebeurde, zoals de krant dat graag had gezien.
const F_KOP := preload("res://assets/letters/playfair-display-latin-700-normal.woff2"); const F_CUR := preload("res://assets/letters/playfair-display-latin-700-italic.woff2"); const F_TXT := preload("res://assets/letters/libre-baskerville-latin-400-normal.woff2"); const F_SCH := preload("res://assets/letters/libre-baskerville-latin-400-italic.woff2"); const F_TIT := preload("res://assets/letters/unifrakturmaguntia-latin-400-normal.woff2")
const INKT := Color(.085, .08, .075); const REK := [Vector3(-4.15, 0, 44.6), Vector3(67.9, 0, 17.6)]; const DAGEN := ["zondag", "maandag", "dinsdag", "woensdag", "donderdag", "vrijdag", "zaterdag"]; const START := 1791331200      # 7 oktober
const Bw := preload("res://scripts/nl_bouw.gd")
## kop, verhaal. De kop klopt net niet met het verhaal; dat is het beleid van de redactie
const BERICHT := {
	"plas": [["Plotselinge bui treft één man", "Op een droge dag is {W} gisteren toch nat geworden. Volgens het KNMI viel er geen regen. Volgens {w} wel. {N} zeggen dat {d} erbij stond en 'opgelucht' keek. De gemeente adviseert een paraplu."], ["Waterdruk in de wijk weer op peil", "{W} kreeg gisteren onverwacht de volle laag. Een woordvoerder van het waterbedrijf zegt dat het niet van hen was. {D} zou in de buurt zijn gezien, met één hand."]],
	"fiets": [["Fiets vindt nieuwe eigenaar", "De fiets van {w} heeft gisteren van eigenaar gewisseld. Er is niet betaald. {W} ging te voet verder en noemt dat 'niet de afspraak'. {N} wijzen naar {d}. De politie heeft een formulier."], ["Wijk stapt massaal over op lopen", "{W} loopt sinds gisteren. Vrijwillig was dat niet: {d} zou op de fiets zijn weggereden. Fietsen is gezond, benadrukt de redactie."]],
	"auto": [["Autodelen slaat aan", "In de wijk werd gisteren voor het eerst een auto gedeeld zonder dat de eigenaar daarvan wist. {W} stond ineens op straat. Volgens {n} reed {d} weg 'zonder richting aan te geven'."], ["Parkeerdruk neemt af", "Er is sinds gisteren één auto minder in de wijk. {W} mist hem nu al. {D} niet, zeggen {n}."]],
	"slaan": [["Buurtgesprek loopt uit", "Een gesprek tussen {w} en {d} is gisteren met de handen gevoerd. {N} zagen het. Eén van hen belde. De anderen dachten dat er al gebeld was. {W} is aanspreekbaar, maar wil niet aangesproken worden."], ["{W} struikelt over vuist", "Een vuist lag gisteren in de weg van {w}. Van wie de vuist was, is volgens de politie nog onduidelijk. {N} noemen {d}. {W} zag hem aankomen, maar niet op tijd."]],
	"aanrijden": [["Automobilist verliest tijd", "Een automobilist liep gisteren vertraging op nadat {w} zich op de weg bevond. {W} ligt op de grond waar de vertraging begon. {N} zeggen dat {d} reed. De straat was na veertig minuten weer vrij."], ["Oversteken blijft een keuze", "{W} stak gisteren over en is daarbij geraakt. De auto liep schade op. Aan het stuur zat volgens {n} {d}. Verkeer Veilig Nederland noemt de bocht 'eigenlijk een rechte weg'."]],
	"steek": [["Keukengerei zorgt voor ophef", "Bij een voorval met een mes is gisteren iemand gewond geraakt. Het gaat om {w}. {N} zagen {d} weglopen, 'niet eens snel'. Het mes was van een goed merk. {W} heeft de nacht gehaald."], ["Politie zoekt eigenaar van mes", "Wie mist er een mes? De politie heeft er een gevonden, in de buurt van {w}. {D} wordt genoemd door {n}. De straat is schoongemaakt. Dat was om half vijf. Om vijf uur speelde er weer een radio."]],
	"dood": [["Rustige avond in de wijk", "Het was gisteren stil in de straat. {W} is overleden. Voor die tijd was het korte tijd niet stil. {N} hebben het gehoord. Drie van hen hebben de gordijnen dichtgedaan. De politie praat met {d}, of wil dat."], ["Woning komt mogelijk vrij", "In de straat komt op termijn een woning beschikbaar. {W} woonde er. Gisteren is dat opgehouden. {N} hebben {d} gezien. Er liggen bloemen. Eén bosje heeft het prijsje er nog aan."]]}
const NAASTE := ["Bloemen blijven liggen", "Bij de bloemen in de straat is gisteren opnieuw iets gebeurd. Het gaat om {w}. {N} zagen {d} er eerst gewoon staan praten. 'Ik dacht nog, wat aardig', zegt een van hen. De gemeente laat de bloemen liggen. Er komt een tweede bosje bij."]
const NIEUWS := [["Bankje blijft", "Na elf jaar overleg blijft het bankje staan waar het staat. Het is in 2019 weggehaald."], ["Koe kijkt", "Een koe langs de polderweg kijkt sinds maandag naar het verkeer. De boer noemt het haar goed recht."], ["Molen draait weer", "Omwonenden klaagden dat de windmolen stilstond. Zij klagen nu dat hij draait."], ["Parkiet spreekt raad toe", "De halsbandparkiet kreeg drie minuten spreektijd en gebruikte er twee. De wethouder: 'Een heldere bijdrage.'"], ["Kliko's voortaan dinsdag", "De kliko's mogen vanaf nu op maandag op dinsdag. Wie dit niet begrijpt, mag bellen op donderdag."], ["Bewoners zeer tevreden", "Honderd procent is tevreden, blijkt uit onderzoek. Er deed één bewoner mee. Zij maakte ook het formulier."], ["De Uitbuiter zoekt personeel", "Ervaring is niet nodig, een mening ook niet. Over loon valt te praten, maar niet met de baas."], ["Ganzen vliegen door", "Een groep ganzen is overgevlogen zonder te stoppen. De gemeente onderzoekt waarom."], ["Man (74) bezet record", "Een man met een campingstoel staat al 212 uur op een parkeerplek. 'Ik heb koffie', zegt hij."], ["Klok slaat dertien", "De kerkklok sloeg dinsdag dertien keer. De koster wil daar niets over zeggen, maar deed dat vrij lang."], ["Drempel verhoogd", "De verkeersdrempel is op verzoek verhoogd. Het verzoek kwam van een garage."], ["Hond uitgelaten", "Henk heeft de hond uitgelaten. Het ging goed."], ["Rotonde wordt ronder", "Voor vier ton wordt de rotonde ronder. Automobilisten merken er volgens de aannemer niets van."], ["Lichtmast brandt", "Lamp 14 doet het weer. Lamp 15 had dat al."], ["Raad stemt tegen", "De gemeenteraad heeft unaniem tegengestemd. Waartegen, komt volgende week aan de orde."], ["Slagerij weigert commentaar", "Slagerij Het Lieve Mensje wil niet zeggen wat er in de aanbieding zit. Het is wel in de aanbieding."]]
const FOUTJE := ["Gisteren schreven wij dat het bankje blijft. Dit moest zijn: de bank.", "In een bericht over Henk stond dat de hond Henk uitliet. De hond heeft gebeld.", "Bij de foto van de wethouder stond een verkeerde naam. Het was ook een verkeerde wethouder.", "Wij schreven 'dader'. Wij bedoelden 'buurman'. Beide kloppen.", "In de puzzel van zaterdag was 4 horizontaal niet op te lossen. Dat was de bedoeling.", "Anders dan wij meldden, is mevrouw De Wit niet blij met haar plaatsing in deze krant."]
const BRIEF := ["Ik lees uw krant al dertig jaar en ben het nooit met u eens. Ga zo door.  — T. de Wit", "Vroeger stond er tenminste iets in.  — Een abonnee", "Kunt u stoppen met bezorgen? Ik ben al drie jaar verhuisd.  — H.", "Bro, waarom sta ik erin?  — D.", "Uw weerbericht klopt nooit. Ik neem nu altijd het tegenovergestelde mee.  — Mehmet"]
const KLEIN := ["Te koop: trouwjurk. Eén keer gedragen, per ongeluk.", "Gevonden: linkerschoen. De eigenaar heeft waarschijnlijk de rechter.", "Gezocht: getuigen. Van wat, hoort u later.", "Te huur: kamer. Eigen deur, gedeelde muur.", "Gratis af te halen: kat. De kat is het er niet mee eens.", "Aangeboden: stilte, tussen drie en vier.", "Verloren: gehoor. Omgeving tandarts.", "Ruilen: drie kliko's tegen een goed gesprek.", "Te koop: boormachine en eenzaamheid. Ook los.", "Dame (71) zoekt heer met auto. Foto van de auto graag.", "Wie heeft dinsdag naar mij gezwaaid? Bel niet.", "Cursus nee zeggen. Vol.", "Te koop: hometrainer. Als nieuw. Helaas.", "Weggelopen: buurman. Hoeft niet terug."]
const RECLAME := [["DE UITBUITER", "Gehaktbal met friet. Al sinds vanochtend."], ["LITTLE SUPERMARKT", "Alles moet weg. U ook, om acht uur."], ["VERHUISBEDRIJF MEHMET", "Wij tillen wat u niet kunt dragen."], ["LUISTEREN", "Denk je aan zelfmoord? Praat erover. Bel 113 of 0800-0113, gratis en dag en nacht. Dit is geen grap van de redactie."]]
var g; var spel; var open_ := false; var blad: Control; var pap: ColorRect; var foto := {}; var gelezen := -1; var rekken: Array = []
func start(m, s) -> void:
	g = m; spel = s; layer = 28; visible = false; var z := ColorRect.new(); z.color = Color(0, 0, 0, .55); z.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(z); blad = Control.new(); add_child(blad)
	for p in REK: _rek(p)
static func editie(uur: float, dag: int) -> int: return dag if uur >= 6.0 else dag - 1
static func datum(d: int) -> String: var x := Time.get_datetime_dict_from_unix_time(START + d * 86400); return "%s %d %s" % [DAGEN[x.weekday], x.day, ["januari", "februari", "maart", "april", "mei", "juni", "juli", "augustus", "september", "oktober", "november", "december"][x.month - 1]]
# ------------------------------------------------------------------ het rek
func _rek(p: Vector3) -> void:
	var n := Node3D.new(); n.position = p; n.rotation.y = PI / 2 if p.x < 0 else -PI / 2; g.wereld.add_child(n); rekken.append(n); var b := Bw.Bouw.new()
	b.doos("antraciet", Vector3(0, .60, 0), Vector3(.46, .96, .38)); b.doos("antraciet", Vector3(0, 1.10, -.01), Vector3(.50, .035, .43)); b.doos("wit", Vector3(0, .84, .192), Vector3(.40, .34, .012)); b.doos("zink", Vector3(0, .62, .200), Vector3(.40, .016, .03)); b.doos("zink", Vector3(0, .66, .215), Vector3(.14, .02, .02))
	for x in [-.19, .19]: for z in [-.15, .15]: b.rond("zwart", Vector3(x, 0, z), Vector3(x, .14, z), .017, .017, 8)
	var q := MeshInstance3D.new(); q.mesh = b.klaar(); n.add_child(q)
	var v := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(.36, .30); v.mesh = pm; v.position = Vector3(0, 1.124, 0); n.add_child(v); var sm := StandardMaterial3D.new(); sm.albedo_color = Color(.62, .60, .54); sm.roughness = .95; v.material_override = sm
	for z in 2: var l := Label3D.new(); l.text = "De Beïnvloeder"; l.font = F_TIT; l.font_size = 64; l.pixel_size = .0009 if z == 0 else .00072; l.modulate = INKT; l.outline_size = 0; l.shaded = true; l.position = Vector3(0, .90, .201) if z == 0 else Vector3(0, 1.127, -.08); l.rotation.x = 0.0 if z == 0 else -PI / 2; l.visibility_range_end = 25.0; n.add_child(l)
	var l2 := Label3D.new(); l2.text = "Onze waarheid wordt uw waarheid."; l2.font = F_SCH; l2.font_size = 40; l2.pixel_size = .0006; l2.modulate = INKT; l2.outline_size = 0; l2.shaded = true; l2.position = Vector3(0, .80, .201); l2.visibility_range_end = 12.0; n.add_child(l2)
func wat() -> Array:
	for p in REK: if p.distance_to(g.jebbe.position) < 1.35 and not g.verkeer.rijdt: return ["krant", "E   krant pakken"]
	return []
# ------------------------------------------------------------------ foto van een buurtbewoner: jouw eigen blik, op dat moment
func kiek(id: int) -> void:
	if DisplayServer.get_name() == "headless" or foto.size() > 12: return
	await RenderingServer.frame_post_draw
	var i := g.get_viewport().get_texture().get_image() as Image; if i == null: return
	var w := i.get_width(); var h := i.get_height(); var bw := int(h * .74 * 540.0 / 310.0); i = i.get_region(Rect2i((w - bw) / 2, int(h * .10), bw, int(h * .74))); i.resize(540, 310, Image.INTERPOLATE_BILINEAR); foto[id] = ImageTexture.create_from_image(i)
# ------------------------------------------------------------------ de redactie
static func _k(a: Variant, b: Variant = 0) -> int: return absi(hash([a, b, "krant"]))
func _wie(id: int) -> Array:
	## [wie de buurt noemt, hoeveel buren]. De krant volgt de meeste stemmen, niet de waarheid
	var P = spel.praatjes; var st := {}; var n := 0
	for b in P.weet: if P.weet[b].has(id): n += 1; var d: String = P.weet[b][id].d; st[d] = st.get(d, 0) + (1 if d != "iemand" else 0)
	var best := "iemand"; for d in ["cor", "daan", "jebbe", "juan", "mehmet"]: if st.get(d, 0) > st.get(best, 0): best = d
	return [best, n]
func inhoud(ed: int) -> Dictionary:
	## alles wat er in de krant van dag ed staat. Rekent alleen met wat iedereen al weet, dus samen lezen jullie hetzelfde
	var P = spel.praatjes; var l: Array = []
	for id in P.feiten: var t: float = P.feiten[id].t; if t >= (ed - 1) * 24.0 + 6.0 and t < ed * 24.0 + 6.0: l.append(id)
	l.sort_custom(func(a, b): return P.ERNST[P.feiten[a].s] * 1e10 - a > P.ERNST[P.feiten[b].s] * 1e10 - b); var u := {"stuk": [], "kort": [], "rouw": []}
	for id in l.slice(0, 2):
		var f: Dictionary = P.feiten[id]; var x := _wie(id); var B: Array = NAASTE if f.w == "naaste" and f.s in ["dood", "steek"] else BERICHT[f.s][_k(id) % BERICHT[f.s].size()]; var naam: String = "een nabestaande" if f.w == "naaste" else (str(f.w).capitalize() if f.w != "" else "een bewoner"); var dd: String = {"jebbe": "een jongeman met een bril", "juan": "een kok", "cor": "C. (74), bekend van een parkeerplek,", "daan": "D., die er nog maar net woont,", "mehmet": "M., een verhuizer,", "iemand": "iemand"}[x[0]]
		var nn: String = ["Buren", "Een buur", "Twee buren", "Drie buren", "Vier buren"][mini(x[1], 4)] if x[1] < 5 else "De hele straat"; var v := {"w": naam, "W": naam.left(1).to_upper() + naam.substr(1), "d": dd, "D": dd.left(1).to_upper() + dd.substr(1), "N": nn if x[1] != 1 else "Buren", "n": (nn if x[1] != 1 else "Buren").to_lower()}
		u.stuk.append({"id": id, "kop": B[0].format(v), "tekst": B[1].format(v).replace(",.", ".").replace(",,", ",")})
	for n in spel.schuld.dood: var t0 := -1.0; for id in P.feiten: if P.feiten[id].s == "dood" and P.feiten[id].w == n: t0 = P.feiten[id].t
	for id in P.feiten:
		var f: Dictionary = P.feiten[id]; var na_: float = ed * 24.0 + 6.0 - f.t
		if f.s == "dood" and spel.schuld.WIE.has(f.w) and na_ > 24.0 and na_ < 72.0: u.rouw.append([str(f.w).capitalize(), spel.schuld.WIE[f.w].zin])
		if f.s in ["slaan", "steek", "aanrijden"] and na_ > 48.0 and na_ < 96.0 and spel.herstel.gewond(f.w): u.kort.append(["{0} knapt op".format([str(f.w).capitalize()]), "Het gaat beter met {0}. Dat zegt de krant. {0} zegt: 'Nee.'".format([str(f.w).capitalize()])])
	if spel.praatjes.cor_weg(): u.kort.append(["Parkeerplek vrij", "Na 212 uur is er een parkeerplek vrijgekomen. De vorige gebruiker zit vast. Zijn koffie was nog warm."])
	var n_ := range(NIEUWS.size()); var q := RandomNumberGenerator.new(); q.seed = _k(ed)
	for i in range(n_.size() - 1, 0, -1): var j := q.randi() % (i + 1); var t: int = n_[i]; n_[i] = n_[j]; n_[j] = t
	var i := 0
	if u.stuk.is_empty(): var z: Array = NIEUWS[n_[0]]; i = 1; u.stuk.append({"id": 0, "kop": z[0], "tekst": z[1] + " " + ["De redactie blijft dit volgen.", "Meer hierover morgen, of niet.", "Een woordvoerder was er, maar zei niets."][q.randi() % 3]})
	while u.kort.size() < 4 - int(u.stuk.size() > 1): u.kort.append(NIEUWS[n_[i]]); i += 1
	u["fout"] = FOUTJE[q.randi() % FOUTJE.size()]; u["brief"] = BRIEF[q.randi() % BRIEF.size()]; u["reclame"] = RECLAME[3] if P.feiten.size() and q.randf() < .5 else RECLAME[q.randi() % RECLAME.size()]
	var kl := range(KLEIN.size()); u["klein"] = []
	while u.klein.size() < 7: u.klein.append(KLEIN[kl.pop_at(q.randi() % kl.size())])
	var nat: bool = _regen(ed); u["weer"] = "Het blijft droog. Zet de stoelen maar buiten." if nat else "Regen, de hele dag. Blijf binnen."; u["nat"] = nat; return u      # de krant zit er altijd naast
func _regen(ed: int) -> bool:
	var D = g.dag; var a := [D.dag, D.uur, D.weer]; D.weer = -1; D.dag = ed; var n := 0
	for h in [9.0, 12.0, 15.0, 18.0]: D.uur = h; n += int(D.doel().y > .4)
	D.dag = a[0]; D.uur = a[1]; D.weer = a[2]; return n >= 1
# ------------------------------------------------------------------ de opmaak: 900 x 1240
func _t(t: String, f: Font, n: int, r: Rect2, uit := HORIZONTAL_ALIGNMENT_LEFT, tussen := 0) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", n); l.add_theme_color_override("font_color", INKT); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.horizontal_alignment = uit; l.add_theme_constant_override("line_spacing", tussen); l.position = r.position; l.size = r.size; l.clip_text = false; blad.add_child(l); return l
func _lijn(x: float, y: float, b: float, d := 1.5) -> void: var c := ColorRect.new(); c.color = Color(INKT, .85); c.position = Vector2(x, y); c.size = Vector2(b, maxf(d, 2.0)); blad.add_child(c)
static func hoog(t: String, f: Font, n: int, b: float, tussen := 0) -> float: var r := f.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, b, n); return r.y + tussen * (r.y / maxf(f.get_height(n), 1.0) - 1.0)
func maak(ed: int) -> void:
	for c in blad.get_children(): blad.remove_child(c); c.queue_free()
	blad.size = Vector2(900, 1240); pap = ColorRect.new(); pap.size = blad.size; var pm := ShaderMaterial.new(); pm.shader = load("res://shaders/krantpapier.gdshader"); pap.material = pm; blad.add_child(pap); var u := inhoud(ed); var S: Dictionary = u.stuk[0]
	_t("Jaargang 41", F_TXT, 13, Rect2(34, 22, 200, 20)); _t(datum(ed).left(1).to_upper() + datum(ed).substr(1), F_TXT, 13, Rect2(250, 22, 400, 20), HORIZONTAL_ALIGNMENT_CENTER); _t("€ 2,40, of gewoon meenemen", F_TXT, 13, Rect2(600, 22, 266, 20), HORIZONTAL_ALIGNMENT_RIGHT); _lijn(34, 46, 832)
	_t("De Beïnvloeder", F_TIT, 88, Rect2(0, 54, 900, 100), HORIZONTAL_ALIGNMENT_CENTER); _t("Onze waarheid wordt uw waarheid.", F_SCH, 17, Rect2(0, 152, 900, 24), HORIZONTAL_ALIGNMENT_CENTER); _lijn(34, 184, 832, 3.0); _lijn(34, 189, 832, 1.0)
	var kn := 54; while hoog(S.kop, F_KOP, kn, 560) > 150.0 and kn > 34: kn -= 2
	var kh := hoog(S.kop, F_KOP, kn, 560); _t(S.kop, F_KOP, kn, Rect2(34, 198, 560, kh), HORIZONTAL_ALIGNMENT_LEFT, -4); var y := 198.0 + kh + 10.0
	var tr := TextureRect.new(); var eigen: bool = foto.has(S.id); tr.texture = foto[S.id] if eigen else load("res://assets/krant/%s.png" % (["straat", "avond", "ochtend"][_k(S.id) % 3] if S.id != 0 else ("koe" if S.kop.contains("Koe") else ("molen" if S.kop.contains("Molen") else ["ochtend", "straat", "koe"][_k(ed) % 3])))); tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tr.position = Vector2(34, y); tr.size = Vector2(560, 321); var fm := ShaderMaterial.new(); fm.shader = load("res://shaders/krantfoto.gdshader"); tr.material = fm; blad.add_child(tr); y += 327
	_t("Foto: een buurtbewoner die net langsliep." if eigen else ["Archieffoto. Zo zag het er eerder ook al uit.", "Foto: niet van gisteren.", "De plek, of een plek die erop lijkt."][_k(ed, 3) % 3], F_SCH, 13, Rect2(34, y, 560, 20)); y += 30
	var z: String = S.tekst; var zinnen := z.split(". "); var half := z.length() / 2; var a := ""; var b := ""      # in twee kolommen, op een punt gebroken
	for q in zinnen.size(): var d := zinnen[q] + (". " if q < zinnen.size() - 1 else ""); if a.length() < half and b == "": a += d
	b = z.substr(a.length()); _t(a.strip_edges(), F_TXT, 18, Rect2(34, y, 270, 10), 0, 6); _t(b, F_TXT, 18, Rect2(324, y, 270, 10), 0, 6); y += maxf(hoog(a, F_TXT, 18, 270, 6), hoog(b, F_TXT, 18, 270, 6)) + 18.0
	if u.stuk.size() > 1: _lijn(34, y, 560); var s2: Dictionary = u.stuk[1]; var h2 := hoog(s2.kop, F_KOP, 27, 560); _t(s2.kop, F_KOP, 27, Rect2(34, y + 8, 560, h2)); _t(s2.tekst, F_TXT, 15, Rect2(34, y + 14 + h2, 560, 10), 0, 4); y += 24 + h2 + hoog(s2.tekst, F_TXT, 15, 560, 4)
	for r in u.rouw.slice(0, 1): var bx := ReferenceRect.new(); bx.editor_only = false; bx.border_color = INKT; bx.border_width = 4; bx.position = Vector2(94, y + 6); bx.size = Vector2(440, 128); blad.add_child(bx); _t(r[0], F_KOP, 30, Rect2(94, y + 14, 440, 40), HORIZONTAL_ALIGNMENT_CENTER); _t(r[1], F_SCH, 15, Rect2(114, y + 58, 400, 60), HORIZONTAL_ALIGNMENT_CENTER, 3); y += 146
	var x := 624.0; var yr := 200.0; var vl := ColorRect.new(); vl.color = Color(INKT, .6); vl.position = Vector2(608, 200); vl.size = Vector2(1, 1000); blad.add_child(vl)
	for q in u.kort.slice(0, 4): var h := hoog(q[0], F_KOP, 23, 242); _t(q[0], F_KOP, 23, Rect2(x, yr, 242, h)); yr += h + 5; h = hoog(q[1], F_TXT, 14, 242, 4); _t(q[1], F_TXT, 14, Rect2(x, yr, 242, h), 0, 4); yr += h + 15; _lijn(x, yr, 242, 1); yr += 9
	_t("Het weer", F_CUR, 20, Rect2(x, yr, 242, 26)); yr += 30; _t(u.weer, F_TXT, 14, Rect2(x, yr, 242, 60), 0, 4); yr += hoog(u.weer, F_TXT, 14, 242, 4) + 14; _lijn(x, yr, 242, 1); yr += 9
	_t("Rectificatie", F_CUR, 20, Rect2(x, yr, 242, 26)); yr += 30; _t(u.fout, F_SCH, 14, Rect2(x, yr, 242, 100), 0, 4)
	yr += hoog(u.fout, F_SCH, 14, 242, 4) + 14; _lijn(x, yr, 242, 1); yr += 9; _t("Kleintjes", F_CUR, 20, Rect2(x, yr, 242, 26)); yr += 30
	for q in u.klein: var hk := hoog(q, F_TXT, 13, 242, 3); if yr + hk < 1206.0: _t(q, F_TXT, 13, Rect2(x, yr, 242, hk), 0, 3); yr += hk + 9
	y = maxf(y + 4, 930.0)
	if y < 1090.0: _lijn(34, y, 560); _t("Ingezonden", F_CUR, 20, Rect2(34, y + 8, 300, 26)); _t(u.brief, F_SCH, 16, Rect2(34, y + 40, 560, 60), 0, 4)
	var rb := ReferenceRect.new(); rb.editor_only = false; rb.border_color = INKT; rb.border_width = 2; rb.position = Vector2(34, 1118); rb.size = Vector2(560, 92); blad.add_child(rb); _t(u.reclame[0], F_KOP, 25, Rect2(34, 1124, 560, 34), HORIZONTAL_ALIGNMENT_CENTER); _t(u.reclame[1], F_TXT, 14, Rect2(54, 1160, 520, 44), HORIZONTAL_ALIGNMENT_CENTER, 3)
func lees() -> void:
	var ed := editie(g.dag.uur, g.dag.dag); maak(ed); gelezen = ed; open_ = true; visible = true; g.sfx.speel("krant", g.jebbe.position + Vector3(0, 1.2, 0), -4)
func dicht() -> void: open_ = false; visible = false; g.sfx.speel("krant", g.jebbe.position + Vector3(0, 1.2, 0), -9, 1.15)
func toets(k: int) -> bool:
	if not open_: return false
	if k in [KEY_E, KEY_ESCAPE, KEY_SPACE, KEY_ENTER, KEY_G]: dicht()
	return true
func na(_dt: float) -> void:
	if not open_: return
	g.jebbe.wil.move = Vector3.ZERO; g.jebbe.walk = Vector3.ZERO; var s := get_viewport().get_visible_rect().size; var k := minf(s.y * .97 / 1240.0, s.x * .95 / 900.0); blad.scale = Vector2(k, k); blad.position = (s - Vector2(900, 1240) * k) * .5; blad.pivot_offset = Vector2.ZERO
