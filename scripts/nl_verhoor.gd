extends CanvasLayer
## Het verhoor. Geen spelletje met een score: drie vragen in een kale kamer. Samen zitten jullie elk in een eigen kamer, en wat de ander daar zegt hoor je pas van haar.
const Stem := preload("res://scripts/nl_stem.gd"); const O_ := preload("res://scripts/nl_menudelen.gd")
const WANNEER := {"steek": "de steekpartij", "dood": "het overlijden", "aanrijden": "de aanrijding"}
var g; var spel; var P; var open_ := false; var id := 0; var fase := ""; var t := 0.0; var mijn := {}; var ander := {}; var keuzes: Array = []; var doek: ColorRect; var mat: ShaderMaterial; var zin: Label; var lijst: VBoxContainer; var kop: Label; var bron: AudioStreamPlayer; var einde := {}; var licht := 0.0
func start(m, s, p) -> void:
	g = m; spel = s; P = p; layer = 40; visible = false; doek = ColorRect.new(); doek.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(doek); mat = ShaderMaterial.new(); mat.shader = preload("res://shaders/verhoor.gdshader"); doek.material = mat
	kop = O_.tekst(doek, "", 17, Color(.62, .64, .60)); kop.position = Vector2(60, 44)
	zin = O_.tekst(doek, "", 30, Color(.90, .89, .84)); zin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; zin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; zin.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lijst = VBoxContainer.new(); lijst.add_theme_constant_override("separation", 12); doek.add_child(lijst); bron = AudioStreamPlayer.new(); bron.bus = "Stemmen"; add_child(bron)
func begin(i: int) -> void:
	if open_ or not P.feiten.has(i): return
	id = i; open_ = true; visible = true; licht = 0.0; mijn = {}; einde = {}; ander = {} if ander.get("id", 0) != i else ander; kop.text = "Politiebureau, kamer 2\nBetreft: %s%s" % [WANNEER.get(P.feiten[i].s, "het voorval"), ", " + str(P.feiten[i].w).capitalize() if P.feiten[i].w != "" else ""]
	_zeg("zit", func(): _zeg("waar", _waar))
	if spel.samen(): spel.meld("praat", {"a": "zit", "id": id, "d": P.ik()})
# ------------------------------------------------------------------ wat er gezegd wordt
func _zeg(k: String, dan := Callable()) -> void:
	_leeg(); fase = k; zin.text = "\"%s\"" % Stem.VERHOOR[k]; var st = Stem.st("vh_" + k); var l := 2.5
	if st: bron.stream = st; bron.play(); l = st.get_length()
	t = l + .7; na_ = dan
var na_ := Callable()
func _leeg() -> void: keuzes = []; for c in lijst.get_children(): lijst.remove_child(c); c.queue_free()
func _vraag(l: Array) -> void:
	_leeg(); keuzes = l; fase = "keus"
	for i in l.size(): var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); lijst.add_child(h); h.add_child(O_.toetsen([str(i + 1)])); O_.tekst(h, l[i][0], 21, Color(.86, .86, .82))
func toets(k: int) -> bool:
	if not open_: return false
	if k >= KEY_1 and k < KEY_1 + keuzes.size(): var f: Callable = keuzes[k - KEY_1][1]; _leeg(); f.call()
	return true
func _maat() -> String:
	if spel.samen(): for i in g.net.spelers: if g.net.spelers[i].kar != P.ik(): return g.net.spelers[i].kar
	return ""
func _waar() -> void: _vraag([["Ik was daar.", _w.bind("daar")], ["Ik was thuis.", _w.bind("thuis")], ["Daar zeg ik niets over.", _w.bind("niets")]])
func _w(a: String) -> void:
	mijn["waar"] = a
	if a == "niets": _zeg("wie", _wie)
	else: _zeg("waar2" if a == "daar" else "waar3", func(): _zeg("wie", _wie))
func _wie() -> void:
	var l := [["Ik.", _wd.bind(P.ik())]]; var m := _maat()
	if m != "": l.append([m.capitalize() + ".", _wd.bind(m)])
	l.append(["Cor.", _wd.bind("cor")]); l.append(["Daar zeg ik niets over.", _wd.bind("niets")]); _vraag(l)
func _wd(a: String) -> void:
	mijn["wie"] = a
	if _maat() != "": spel.meld("praat", {"a": "zegt", "id": id, "wie": a, "d": P.ik()}); _zeg("wacht", func(): fase = "hiernaast"; zin.text = ""; t = 40.0 if ander.get("id", 0) == id else 3.0)
	elif a == P.ik(): _klaar(a)
	else: _zeg("solo", func(): _zeg("blijf", _blijf))
func hoort(d: Dictionary) -> void:
	## wat er in de andere kamer gebeurt
	if str(d.get("d", "")) == P.ik(): return
	if str(d.get("a")) == "zit": ander = {"id": int(d.get("id", 0))}
	elif str(d.get("wie", "")) in ["jebbe", "juan", "cor", "niets"]: ander = {"id": int(d.get("id", 0)), "wie": str(d.wie)}
func _hiernaast() -> void:
	var a: String = ander.get("wie", "niets") if ander.get("id", 0) == id else "niets"; mijn["ander"] = a
	_zeg("z_jij" if a == P.ik() else ("z_cor" if a == "cor" else ("z_niets" if a == "niets" else "z_zelf")), func(): _klaar(mijn.wie) if mijn.wie == P.ik() else _zeg("blijf", _blijf))
func _blijf() -> void:
	var l := [["Ja.", _klaar.bind(mijn.wie)]]
	if mijn.wie != P.ik(): l.append(["Nee. Ik was het.", _klaar.bind(P.ik())])
	if mijn.wie != "niets": l.append(["Ik zeg niets meer.", _klaar.bind("niets")])
	_vraag(l)
# ------------------------------------------------------------------ hoe het afloopt
static func uitslag(ik_: String, dader: String, mijn_: String, ander_: String, getuigen: int, soort: String) -> Dictionary:
	## dagen vast en wat er in de buurt van overblijft. De waarheid telt pas als iemand haar zegt
	var lang: int = {"aanrijden": 1, "steek": 4, "dood": 14}.get(soort, 2)
	if mijn_ == ik_: return {"dagen": lang, "zin": "zelf" if dader == ik_ else "voor_ander"}
	if ander_ == ik_: return {"dagen": 2, "zin": "verklikt"}      # woord tegen woord: twee dagen, dan te weinig bewijs
	if mijn_ == "cor": return {"dagen": 0, "zin": "cor"}
	if mijn_ != "niets": return {"dagen": 0, "zin": "klikker" if dader != ik_ else "gelogen"}
	if ik_ == dader and getuigen >= 4: return {"dagen": 1, "zin": "getuigen"}
	return {"dagen": 0, "zin": "zwijgt"}
const SLOT := {"zelf": "Je hebt het gezegd.\n\n%s\n\nDe zaak loopt. Je mag het thuis afwachten.\nDe kamer ruikt nog hetzelfde.", "voor_ander": "Je hebt gezegd dat jij het was.\n\n%s\n\nZe geloofde je niet helemaal.\n%s weet wat je gedaan hebt.", "verklikt": "%s heeft je naam genoemd.\n\n%s\n\nTe weinig bewijs. Je krijgt je veters terug in een plastic zakje.",
	"cor": "Je mag gaan.\n\nOp de gang komt Cor je tegemoet, tussen twee agenten.\nHij zegt je gedag. Hij weet het nog niet.", "klikker": "Je mag gaan.\n\nDoor het raampje zie je %s zitten.\nHij kijkt net op.", "gelogen": "Je mag gaan.\n\nIn de kamer hiernaast vertellen ze %s nu wat jij gezegd hebt.", "getuigen": "Je hebt niets gezegd. De buren wel.\n\n%s\n\nZe kunnen je niet langer houden.", "zwijgt": "Je mag gaan.\n\nBuiten is het gewoon dezelfde dag.\nNiemand weet meer dan vanochtend. Behalve jij."}
func _klaar(a: String) -> void:
	mijn["eind"] = a; var f: Dictionary = P.feiten[id]; einde = uitslag(P.ik(), f.d, a, mijn.get("ander", ""), P._gelooft(P.ik(), 4).size(), f.s)
	_zeg("dank" if a == P.ik() else ("cor" if a == "cor" else ("vast" if einde.dagen > 0 else "naar")), (func(): _zeg("vast", _slot)) if a == P.ik() else _slot)
func _slot() -> void:
	_leeg(); fase = "slot"; t = 9.0; var m := _maat().capitalize() if _maat() != "" else "Iemand"; var n: int = einde.dagen; var d := "%s in een cel." % ("Een dag" if n == 1 else ["", "", "Twee dagen", "Drie dagen", "Vier dagen"][n] if n < 5 else "Veertien dagen"); var s: String = SLOT[einde.zin]
	match einde.zin:
		"zelf", "getuigen": s = s % d
		"voor_ander": s = s % [d, m]
		"verklikt": s = s % [m, d]
		"klikker", "gelogen": s = s % m
	zin.text = s; spel.meld("praat", {"a": "slot", "id": id, "d": P.ik(), "eind": mijn.eind, "dagen": n})
func na(dt: float) -> void:
	if not open_: return
	g.jebbe.wil.move = Vector3.ZERO; g.jebbe.walk = Vector3.ZERO; licht = move_toward(licht, 0.0 if fase == "slot" else 1.0, dt * .7); mat.set_shader_parameter("licht", licht); mat.set_shader_parameter("verh", doek.size.x / maxf(doek.size.y, 1.0)); var s := doek.size
	zin.position = Vector2(s.x * .16, s.y * (.30 if fase != "slot" else .22)); zin.size = Vector2(s.x * .68, s.y * (.22 if fase != "slot" else .5)); lijst.position = Vector2(s.x * .36, s.y * .60); kop.visible = fase != "slot"; t -= dt
	if fase == "hiernaast" and ander.get("id", 0) == id and ander.has("wie") and t < 37.0: _hiernaast()
	elif fase != "keus" and t <= 0.0:
		if fase == "hiernaast": _hiernaast()
		elif fase == "slot": open_ = false; visible = false; ander = {}
		elif na_.is_valid(): var c := na_; na_ = Callable(); c.call()
