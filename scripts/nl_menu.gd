extends CanvasLayer
## Het menu van de open wereld (Esc). Links de hoofdstukken, rechts de instellingen, onderin uitleg bij wat je aanwijst.
## Wijzigingen in beeld gaan pas in na Toepassen; geluid hoor je meteen. Werkt met muis, toetsenbord en controller.
const I := preload("res://scripts/instellingen.gd"); const O := preload("res://scripts/nl_menudelen.gd")
var g; var W: Dictionary; var velden := {}; var open_ := false; var bezig := false; var proef: AudioStreamPlayer; var tikker: AudioStreamPlayer; var proef_t := 0.0; var terug := {}; var terug_t := 0.0; var knopen := {}
var wortel: Control; var nav: Array = []; var bladen: Array = []; var blad := 0; var uitleg: Label; var balk: Control; var zeker: Control; var zeker_t: Label; var status: Label; var gewijzigd := false; var tw: Tween
const VOORBEELD := {"Master": "deur", "Muziek": "spanning", "Omgeving": "stap0", "Voertuigen": "toeter", "Stemmen": "pers0", "Interface": "tik"}
const Kar := preload("res://scripts/karakters.gd"); const TITELS := ["Spel", "Beeld", "Geluid", "Besturing"]
func start(m) -> void:
	g = m; layer = 40; process_mode = Node.PROCESS_MODE_ALWAYS; proef = AudioStreamPlayer.new(); add_child(proef); tikker = AudioStreamPlayer.new(); tikker.volume_db = -10; tikker.bus = "Interface"; add_child(tikker); _bouw(); visible = false
func hd() -> bool: return g.get("o") != null
func open(tab := 0) -> void:
	if open_: _naar(tab); nav[tab].grab_focus(); return
	open_ = true; visible = true; W = I.D.duplicate(true); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; _naar(tab, true); _vul(); _gewijzigd(false); nav[tab].grab_focus()
	if not g.net.aan(): get_tree().paused = true      # samen spelen kun je niet stilzetten
	wortel.modulate.a = 0.0; _tween().tween_property(wortel, "modulate:a", 1.0, .16)
func dicht() -> void:
	if not open_: return
	open_ = false; visible = false; I.lees(); I.geluid(); g.env.adjustment_brightness = I.D.helder; get_tree().paused = false; if g.tour == "": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _tween() -> Tween:
	if tw: tw.kill()
	tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); return tw
func _input(e: InputEvent) -> void:
	if not open_: return
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if terug_t > 0.0: _terugdraaien()
		else: dicht()
	elif e is InputEventJoypadButton and e.pressed and terug_t <= 0.0 and e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
		get_viewport().set_input_as_handled(); _naar(posmod(blad + (1 if e.button_index == JOY_BUTTON_RIGHT_SHOULDER else -1), 4)); nav[blad].grab_focus()
func _process(d: float) -> void:
	proef_t -= d
	if not open_: return
	status.text = "%s\n%d beelden per seconde" % [RenderingServer.get_video_adapter_name(), Engine.get_frames_per_second()]
	if terug_t > 0.0:
		terug_t -= d; zeker_t.text = "Anders gaat het over %d seconden vanzelf terug." % ceili(terug_t)
		if terug_t <= 0.0: _terugdraaien()
# ------------------------------------------------------------------ opbouw
func _bouw() -> void:
	wortel = Control.new(); wortel.set_anchors_preset(Control.PRESET_FULL_RECT); wortel.theme = O.thema(); add_child(wortel)
	var waas := ColorRect.new(); waas.set_anchors_preset(Control.PRESET_FULL_RECT); waas.material = O.waas(); wortel.add_child(waas)
	# links
	var li := VBoxContainer.new(); li.anchor_bottom = 1.0; li.offset_left = 72; li.offset_right = 332; li.offset_top = 64; li.offset_bottom = -52; li.add_theme_constant_override("separation", 6); wortel.add_child(li)
	var bril := O.Bril.new(); bril.custom_minimum_size = Vector2(64, 30); li.add_child(bril); var ti := O.tekst(li, "De Man met\nde Bril", 30, O.WIT, true); ti.add_theme_constant_override("line_spacing", -4); var r0 := Control.new(); r0.custom_minimum_size.y = 34; li.add_child(r0)
	knopen["verder"] = O.Nav.new(); knopen.verder.zet("Verder spelen", true); li.add_child(knopen.verder); knopen.verder.pressed.connect(func(): _klik(); dicht()); var r1 := Control.new(); r1.custom_minimum_size.y = 14; li.add_child(r1)
	for i in 4: var k := O.Nav.new(); k.zet(TITELS[i]); li.add_child(k); nav.append(k); k.pressed.connect(func(): _klik(); _naar(i))
	var veer := Control.new(); veer.size_flags_vertical = Control.SIZE_EXPAND_FILL; li.add_child(veer); var st := O.Nav.new(); st.zet("Spel afsluiten"); li.add_child(st); st.pressed.connect(func(): get_tree().quit()); var r2 := Control.new(); r2.custom_minimum_size.y = 8; li.add_child(r2); status = O.tekst(li, "", 13, O.STIL); status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	# rechts
	for i in 4:
		var b := Control.new(); b.anchor_right = 1.0; b.anchor_bottom = 1.0; b.offset_left = 420; b.offset_right = -72; b.offset_top = 60; b.offset_bottom = -124; wortel.add_child(b); O.tekst(b, TITELS[i], 44, O.WIT, true); var s := ScrollContainer.new(); s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); s.offset_top = 78; s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.follow_focus = true; b.add_child(s)
		var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.custom_minimum_size.x = 640; v.add_theme_constant_override("separation", 0); s.add_child(v); var rm := MarginContainer.new(); bladen.append([b, v])
	uitleg = O.tekst(wortel, "", 16, O.ZACHT); uitleg.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); uitleg.offset_left = 420; uitleg.offset_right = -520; uitleg.offset_top = -100; uitleg.offset_bottom = -44; uitleg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; uitleg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	balk = HBoxContainer.new(); balk.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); balk.offset_left = -500; balk.offset_right = -72; balk.offset_top = -96; balk.offset_bottom = -48; balk.alignment = BoxContainer.ALIGNMENT_END; balk.add_theme_constant_override("separation", 10); wortel.add_child(balk)
	_knop(balk, "Standaard", _std_beeld); knopen["annuleren"] = _knop(balk, "Annuleren", _annuleer); knopen["toepassen"] = _knop(balk, "Toepassen", _toepassen, true)
	# spel
	var a: VBoxContainer = bladen[0][1]; O.kop(a, "Speler"); _keus(a, "karakter", "Karakter", Kar.ids().map(func(k): return Kar.L[k].naam), "Met wie je door de wijk loopt. Wisselt meteen, ook tijdens het samen spelen. Jebbe is 26 en thuis, Juan is 22 en kok tegen wil en dank."); O.kop(a, "Wereld"); _schuif(a, "uur", "Hoe laat het is", 0.0, 23.75, .25, func(x): return "%02d:%02d" % [int(x), roundi(fmod(x, 1.0) * 60.0)], "De tijd loopt vanzelf door: een etmaal duurt 48 minuten."); _keus(a, "weer", "Weer", ["Gaat vanzelf", "Helder", "Half bewolkt", "Grijs", "Regen"], "Regen maakt de straat nat en glad. Opdrogen duurt een paar uur."); O.kop(a, "Rijden en kijken"); _keus(a, "bak", "Versnellingsbak", ["Automaat", "Schakelen", "Schakelen met koppeling"], "Bij de automaat hoef je alleen gas te geven. Bij schakelen gaat Shift omhoog en Ctrl omlaag."); _schuif(a, "muis", "Muisgevoeligheid", .2, 3.0, .05, func(x): return "%d%%" % roundi(x * 100), "Hoe snel de camera met je muis meedraait."); O.kop(a, "Samen"); _actie(a, "Samen spelen", "Openen", func(): dicht(); g.net.open(), "Een wijk openzetten of bij iemand meedoen.")
	O.kop(a, "De buurt"); _knop(a, "Nieuwe buurt beginnen: iedereen is er weer", func(): g.spel.schuld.opnieuw(); g.spel.klant_check(); g.rijder.zeg("Een andere wijk, dezelfde straten. Jij weet nog hoe het was.", 6.0))
	# beeld
	var b: VBoxContainer = bladen[1][1]; O.kop(b, "Kwaliteit"); _keus(b, "kwal", "Stand", ["Laag", "Midden", "Hoog", "Ultra", "Aangepast"], "Zet alles hieronder in een keer goed. Midden is bedoeld voor een gewone videokaart, Ultra voor een zware."); O.kop(b, "Scherm"); _keus(b, "scherm", "Weergave", ["Venster", "Randloos", "Volledig scherm"], "Randloos wisselt het makkelijkst met andere programma's."); _keus(b, "maat", "Venstergrootte", ["1280 x 720", "1600 x 900", "1920 x 1080", "2560 x 1440", "3840 x 2160"], "Alleen van belang in een venster."); _keus(b, "vsync", "V-sync", ["Uit", "Aan", "Adaptief"], "Voorkomt scheuren in het beeld. Uit geeft de kortste reactietijd."); _keus(b, "fps", "Hoogste beeldsnelheid", ["Onbeperkt", "30", "60", "120", "144", "165", "240"], "Een grens houdt je videokaart koeler en stiller."); _schuif(b, "helder", "Helderheid", .7, 1.4, .01, func(x): return "%d%%" % roundi(x * 100), "Je ziet het verschil meteen achter dit menu.")
	if hd():
		O.kop(b, "Geavanceerd"); _schuif(b, "schaal", "Renderschaal", .5, 1.5, .01, func(x): return "%d%%" % roundi(x * 100), "Onder 100% rekent het spel kleiner en vergroot met FSR. Helpt het meest bij een laag aantal beelden."); _keus(b, "aa", "Randen gladmaken", ["Uit", "SMAA", "SMAA + MSAA 2x", "SMAA + MSAA 4x"], "MSAA maakt takken en daklijsten rustig, maar kost videogeheugen."); _keus(b, "aniso", "Textuurscherpte", ["Uit", "2x", "4x", "8x", "16x"], "Hoe scherp straat en gevels blijven als je er schuin op kijkt. Kost bijna niets."); _keus(b, "schaduw", "Schaduwen", ["Laag", "Midden", "Hoog", "Ultra"], "Scherpte en zachtheid van schaduwen."); _keus(b, "ao", "Schaduw in kieren", ["Uit", "SSAO", "SSAO + kaatslicht"], "Donkerder in hoeken en onder dingen, zodat alles echt op de grond staat."); _keus(b, "spiegel", "Spiegelingen", ["Uit", "Scherm", "Scherm en omgeving"], "Huizen en lucht in ruiten, lak en plassen."); _vink(b, "sdfgi", "Rondkaatsend licht", "Licht dat van muren en straat terugkomt (SDFGI). Het zwaarste onderdeel."); _vink(b, "mist3d", "Mist met diepte", "Lichtbundels en nevel tussen de huizen."); _schuif(b, "ver", "Zichtafstand", .6, 2.5, .1, func(x): return "x %.1f" % x, "Hoe ver kleine dingen als fietsen en containers zichtbaar blijven."); _schuif(b, "gras", "Gras tot", 15, 70, 1, func(x): return "%d m" % x, "Losse grassprieten tot deze afstand."); _schuif(b, "regen", "Regendruppels", 1000, 10000, 500, func(x): return "%d" % x, "Alleen van belang als het regent."); _actie(b, "Meten op deze videokaart", "Start", func(): dicht(); g._meet(), "Duurt ongeveer 2 minuten en laat zien wat elk effect kost.")
	# geluid
	var c: VBoxContainer = bladen[2][1]; O.kop(c, "Volume")
	for q in I.BUSSEN: _volume(c, q[0], q[1])
	_actie(c, "Alles terug naar standaard", "Herstel", _std_geluid, "Zet alle volumes terug zoals bij de eerste start.")
	# besturing
	var d: VBoxContainer = bladen[3][1]
	for bl in [["Te voet", [["Lopen", ["W", "A", "S", "D"]], ["Rennen", ["Shift"]], ["Instappen, deur opentrekken, 112", ["E", "F"]], ["Slaan of trappen bij iemand die ligt", ["Muis links", "Muis rechts"]]]], ["In de auto", [["Sturen, gas en rem", ["W", "A", "S", "D"]], ["Handrem", ["Spatie"]], ["Radio aan of uit, volgende zender", ["O", "L"]], ["Richtingaanwijzer links, rechts", ["-", "+"]], ["Toeter", ["H"]], ["Camera", ["C"]], ["Schakelen op, terug", ["Shift", "Ctrl"]], ["Vrij, achteruit", ["N", "R"]], ["Soort versnellingsbak", ["B"]], ["Vertraagd beeld", ["Z"]]]], ["Overig", [["Kaart en taxi", ["M"]], ["Vragen en doen", ["G"]], ["Scheet, inhouden is persen", ["X"]], ["Plassen, mikken met de muis", ["P"]], ["Dagdeel", ["T"]], ["Regen (te voet)", ["R"]], ["Samen spelen", ["F2"]], ["Beelden per seconde", ["F3"]], ["Volledig scherm", ["F11"]], ["Menu", ["Esc"]]]]]:
		O.kop(d, bl[0]); for q in bl[1]: var h := _rij(d, q[0], ""); h.add_child(O.toetsen(q[1]))
	O.kop(d, "Kaartgegevens"); var br := O.tekst(d, "De drie plaatsen zijn gemaakt van open gegevens: BAG, BGT en AHN (Kadaster en PDOK), NWB (Rijkswaterstaat) en 3D BAG (3DGI en TU Delft, CC BY 4.0). Bewerkt. Winkels en mensen zijn verzonnen.", 14, O.ZACHT); br.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# beeld houden?
	zeker = O.vraag("Is het beeld goed?"); wortel.add_child(zeker); zeker_t = zeker.get_meta("tekst"); var zr: HBoxContainer = zeker.get_meta("rij"); _knop(zr, "Terug", _terugdraaien); knopen["houden"] = _knop(zr, "Houden", _houden, true); zeker.visible = false
func _houden() -> void: terug_t = 0.0; zeker.visible = false; terug = {}; I.bewaar(); nav[1].grab_focus()
func _naar(i: int, direct := false) -> void:
	blad = i; uitleg.text = ""; balk.visible = i == 1
	for k in 4: nav[k].actief = k == i; nav[k].queue_redraw(); bladen[k][0].visible = k == i
	var b: Control = bladen[i][0]
	if direct: b.modulate.a = 1.0; b.offset_top = 60; return
	b.modulate.a = 0.0; b.offset_top = 74; var t := _tween(); t.tween_property(wortel, "modulate:a", 1.0, .1); t.tween_property(b, "modulate:a", 1.0, .18); t.tween_property(b, "offset_top", 60.0, .22)
func _gewijzigd(ja: bool) -> void:
	gewijzigd = ja; knopen.toepassen.disabled = not ja; knopen.annuleren.disabled = not ja
func _annuleer() -> void: W = I.D.duplicate(true); g.env.adjustment_brightness = W.helder; _vul(); _gewijzigd(false)
func _std_beeld() -> void:
	for k in ["scherm", "maat", "vsync", "fps", "kwal", "helder", "eigen"]: W[k] = {} if I.STANDAARD[k] is Dictionary else I.STANDAARD[k]
	_vul(); _gewijzigd(true)
func _std_geluid() -> void:
	for q in I.BUSSEN: W.geluid[q[0]] = q[2]; W.stil[q[0]] = false
	_geluid_nu(""); _vul()
func _knop(o: Node, t: String, f: Callable, vol := false) -> Button:
	var k := O.knop(t, vol); k.pressed.connect(func(): _klik(); f.call()); o.add_child(k); return k
func _rij(o: Node, t: String, u: String) -> O.Rij: var h := O.Rij.new(); h.zet(t); h.wijs.connect(func(): uitleg.text = u); o.add_child(h); return h
func _keus(o: Node, k: String, t: String, l: Array, u: String) -> void: var x := O.Keuze.new(); x.zet(l); _rij(o, t, u).erbij(x); velden[k] = x; x.item_selected.connect(func(_i): _klik(); _veranderd(k))
func _vink(o: Node, k: String, t: String, u: String) -> void: var x := O.Schakel.new(); _rij(o, t, u).erbij(x); velden[k] = x; x.toggled.connect(func(_b): _klik(); _veranderd(k))
func _schuif(o: Node, k: String, t: String, a: float, b: float, s: float, toon: Callable, u: String) -> void:
	var h := _rij(o, t, u); var x := O.schuif(a, b, s); h.erbij(x); var l := O.waarde(h); velden[k] = x; x.value_changed.connect(func(v): l.text = toon.call(v); _veranderd(k))
func _actie(o: Node, t: String, kn: String, f: Callable, u: String) -> void: var h := _rij(o, t, u); var k := O.knop(kn); k.pressed.connect(func(): _klik(); f.call()); h.erbij(k)
func _volume(o: Node, b: String, t: String) -> void:
	var h := _rij(o, t, "Je hoort een voorbeeld terwijl je schuift. Klik op het luidsprekertje voor stil."); var m := O.Stil.new(); h.erbij(m); var x := O.schuif(0, 100, 1); h.erbij(x); var l := O.waarde(h); velden["v_" + b] = x; velden["m_" + b] = m
	x.value_changed.connect(func(v): _vol_nu(b, v, l)); m.toggled.connect(func(s): _stil_nu(b, s))
func _vol_nu(b: String, v: float, l: Label) -> void:
	l.text = "%d%%" % v
	if not bezig: W.geluid[b] = int(v); _geluid_nu(b)
func _stil_nu(b: String, s: bool) -> void:
	if not bezig: W.stil[b] = s; _geluid_nu(b)
# ------------------------------------------------------------------ waarden heen en weer
const MATEN := [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]; const FPS := [0, 30, 60, 120, 144, 165, 240]
const LOS := ["schaal", "aa", "aniso", "schaduw", "ao", "spiegel", "sdfgi", "mist3d", "ver", "gras", "regen"]
func _uit_o(o: Dictionary) -> Dictionary: return {"schaal": o.schaal, "aa": 0 if not o.smaa and o.msaa == 0 else mini(o.msaa + 1, 3), "aniso": o.aniso, "schaduw": o.schaduw, "ao": 0 if not o.ssao else (2 if o.ssil else 1), "spiegel": 0 if not o.ssr else (2 if o.probe else 1), "sdfgi": o.sdfgi, "mist3d": o.mist3d, "ver": o.ver, "gras": o.gras, "regen": o.regen}
func _naar_o() -> Dictionary:
	var f := velden; var aa: int = f.aa.selected; return {"schaal": f.schaal.value, "smaa": aa > 0, "msaa": maxi(0, aa - 1), "aniso": f.aniso.selected, "schaduw": f.schaduw.selected, "ssao": f.ao.selected > 0, "ssil": f.ao.selected == 2, "ssr": f.spiegel.selected > 0, "probe": f.spiegel.selected == 2, "sdfgi": f.sdfgi.button_pressed, "mist3d": f.mist3d.button_pressed, "ver": f.ver.value, "gras": f.gras.value, "regen": int(f.regen.value)}
func _vul() -> void:
	bezig = true; var f := velden; f.uur.value = snappedf(g.dag.uur, .25); f.karakter.selected = maxi(0, Kar.ids().find(g.karakter)); f.weer.selected = g.dag.weer + 1; f.muis.value = W.muis; f.bak.selected = g.rijder.bakstand; f.scherm.selected = W.scherm; f.maat.selected = maxi(0, MATEN.find(W.maat)); f.vsync.selected = W.vsync; f.fps.selected = maxi(0, FPS.find(W.fps)); f.helder.value = W.helder; f.kwal.selected = W.kwal
	for x in f.values(): if x is HSlider: x.value_changed.emit(x.value)
	if hd(): _vul_los(W.eigen if W.kwal == 4 and W.eigen.size() else g.STANDEN[mini(W.kwal, 3)])
	else: f.kwal.set_item_disabled(4, true)
	for q in I.BUSSEN: f["v_" + q[0]].value = W.geluid[q[0]]; f["v_" + q[0]].value_changed.emit(W.geluid[q[0]]); f["m_" + q[0]].button_pressed = W.stil[q[0]]
	bezig = false
func _vul_los(o: Dictionary) -> void:
	var u := _uit_o(o)
	for k in LOS:
		var x = velden[k]
		if x is O.Keuze: x.selected = u[k]
		elif x is O.Schakel: x.set_pressed_no_signal(u[k]); x.queue_redraw()
		else: x.value = u[k]
func _veranderd(k: String) -> void:
	if bezig: return
	var f := velden
	if not k in ["karakter", "uur", "weer", "muis", "bak"]: _gewijzigd(true)
	match k:
		"karakter":
			if g.kies_karakter(Kar.ids()[f.karakter.selected]): W.karakter = g.karakter; I.D.karakter = g.karakter; I.bewaar(); uitleg.text = Kar.L[g.karakter].over
			else: f.karakter.selected = Kar.ids().find(g.karakter); uitleg.text = "Dat kan nu even niet."
		"uur": if not g.net.aan() or g.net.is_host(): g.dag.uur = f.uur.value; g.dag.spoel = 0.0
		"weer": if not g.net.aan() or g.net.is_host(): g.dag.weer = f.weer.selected - 1
		"muis": W.muis = f.muis.value; I.D.muis = W.muis; I.bewaar()
		"bak": g.rijder.kies_bak(f.bak.selected)
		"scherm": W.scherm = f.scherm.selected
		"maat": W.maat = MATEN[f.maat.selected]
		"vsync": W.vsync = f.vsync.selected
		"fps": W.fps = FPS[f.fps.selected]
		"helder": W.helder = f.helder.value; g.env.adjustment_brightness = W.helder
		"kwal":
			W.kwal = f.kwal.selected
			if hd() and W.kwal < 4: bezig = true; _vul_los(g.STANDEN[W.kwal]); bezig = false
			elif hd(): W.eigen = _naar_o()
		_: if k in LOS: W.kwal = 4; f.kwal.selected = 4; W.eigen = _naar_o()
func _toepassen() -> void:
	var o := I.D; _gewijzigd(false); terug = o.duplicate(true); var ander: bool = o.scherm != W.scherm or (W.scherm == 0 and o.maat != W.maat); I.D = W.duplicate(true); I.scherm(); I.beeld(g); g.env.adjustment_brightness = I.D.helder
	if ander: terug_t = 12.0; zeker.visible = true; knopen.houden.grab_focus()      # nieuwe weergave: pas houden als je hem echt ziet
	else: I.bewaar()
func _terugdraaien() -> void:
	if terug.is_empty(): return
	terug_t = 0.0; zeker.visible = false; nav[1].grab_focus(); I.D = terug.duplicate(true); terug = {}; W = I.D.duplicate(true); I.scherm(); I.beeld(g); I.bewaar(); _vul()
func _geluid_nu(b: String) -> void:
	I.D.geluid = W.geluid.duplicate(); I.D.stil = W.stil.duplicate(); I.geluid(); I.bewaar()
	if b != "" and proef_t <= 0.0: proef_t = .35; proef.bus = b; proef.stream = g.sfx.st.get(VOORBEELD[b]) if g.sfx.st.has(VOORBEELD[b]) else load("res://assets/geluid/%s.res" % VOORBEELD[b]); proef.play(); get_tree().create_timer(1.2, true).timeout.connect(func(): if proef_t < -.8: proef.stop())
func _klik() -> void:
	if g.sfx.st.has("tik"): tikker.stream = g.sfx.st.tik; tikker.play()
