extends Control
## Conditie: van rennen raak je buiten adem. Hoe vaker je rent, hoe langer je het volhoudt. Per karakter bewaard.
const O_ := preload("res://scripts/nl_menudelen.gd"); const PAD := "user://conditie.cfg"
const KORT := {"jebbe": 9.0, "juan": 6.0}; const LANG := {"jebbe": 50.0, "juan": 40.0}      # seconden rennen: ongetraind en topfit
const TRAIN := 600.0      # zoveel seconden rennen brengt je op 63 procent van het verschil
var g; var spel; var fit := {"jebbe": 0.0, "juan": 0.0}; var lucht := 1.0; var op := false; var vuil := 0.0; var hijg: AudioStreamPlayer; var toon := 0.0; var gemeld := {}
func start(m, s) -> void:
	g = m; spel = s; mouse_filter = MOUSE_FILTER_IGNORE; var c := ConfigFile.new()
	if c.load(PAD) == OK: for k in fit: fit[k] = clampf(float(c.get_value("conditie", k, 0.0)), 0.0, 1.0)
	hijg = AudioStreamPlayer.new(); hijg.stream = g.sfx.st["adem"]; hijg.bus = "Omgeving"; add_child(hijg)
func bewaar() -> void: var c := ConfigFile.new(); for k in fit: c.set_value("conditie", k, fit[k]); c.save(PAD); vuil = 0.0
func _exit_tree() -> void: if vuil > 0.0: bewaar()
func duur() -> float: var k: String = g.karakter; return lerpf(KORT[k], LANG[k], fit[k])
func mag(wil: bool, dt: float) -> bool:
	## wil je rennen, en kan dat nog?
	var rent := wil and not op
	if rent:
		var k: String = g.karakter; var voor := int(fit[k] * 10.0); lucht = maxf(0.0, lucht - dt / duur()); fit[k] = minf(1.0, fit[k] + (1.0 - fit[k]) * dt / TRAIN); vuil += dt
		if int(fit[k] * 10.0) > voor: g.rijder.zeg("Je conditie wordt beter. Je houdt het nu %d seconden vol." % roundi(duur()), 3.0)
		if lucht <= 0.0:
			op = true
			if klok_zeg <= 0.0: klok_zeg = 25.0; g.rijder.zeg("Je bent buiten adem.", 2.0)
	else:
		lucht = minf(1.0, lucht + dt / lerpf(14.0, 7.0, fit[g.karakter]))
		if lucht > .35: op = false
		if vuil > 8.0: bewaar()
	return rent
var klok_zeg := 0.0
func na(dt: float) -> void:
	klok_zeg -= dt; position = Vector2.ZERO; size = get_viewport_rect().size; toon = move_toward(toon, 1.0 if lucht < .985 and not g.verkeer.rijdt and not spel.film.bezig and not spel.kaart.groot else 0.0, dt * 3.0)
	if g.verkeer.rijdt or spel.film.bezig: lucht = minf(1.0, lucht + dt / 10.0); op = op and lucht < .35
	var v := clampf(inverse_lerp(.55, .05, lucht), 0, 1)
	if v > 0.0:
		hijg.volume_db = lerpf(-26.0, -6.0, v); hijg.pitch_scale = lerpf(1.0, 1.35, v) * (.82 if g.karakter == "juan" else 1.0)
		if not hijg.playing: hijg.play()
	elif hijg.playing: hijg.stop()
	queue_redraw()
func _draw() -> void:
	if toon <= 0.0: return
	var b := 160.0; var p := Vector2(size.x * .5 - b * .5, size.y - 196); draw_style_box(O_.vlak(Color(0, 0, 0, .5 * toon), 6), Rect2(p - Vector2(4, 4), Vector2(b + 8, 15))); draw_rect(Rect2(p, Vector2(b * lucht, 7)), Color(.85, .30, .22, toon) if op else Color(.42, .74, .90, toon))
