extends "res://scripts/fighter.gd"
## Kevin en Joost. Ze wachten hun beurt af, twijfelen, worden moe en krijgen spijt.
var def: Dictionary = {}; var id := ""; var golf := 0; var hier := true     # hier = al in beeld (golf begonnen)
var lef := .6            # kans om door te vechten als het misgaat
var agressie := .6
var blokkans := .25
var lot := ""            # wat de speler met hem deed: hulp, geld, gegaan, dood
var geld := 0
var klappen_na := 0
var denk_t := 0.0
var plan := "cirkel"
var kant := 1.0
var geduld := 1.0
var weg := false
var lag := 0.0

func denk(dt: float, sp: Node3D, beurt: bool) -> void:
	target = sp; look_point = sp.hoofd(); wil.move = Vector3.ZERO; wil.blok = false
	if weg:
		wil.move = (Vector3(-.6, 0, 18) - position).normalized() * .62; in_gevecht = false; look_point = Vector3.ZERO
		if position.z > 15.4: visible = false
		return
	if uitgeschakeld or not hier: return
	if state == S.NEER:
		lag += dt
		if lag > 1.7 and hp > 0: lag = 0; sta_op()
		return
	lag = 0.0
	if state == S.SMEEKT:
		var a := position - sp.position; a.y = 0
		if a.length() < 2.3: wil.move = a.normalized() * .5
		return
	if not in_gevecht: return
	var d := sp.position - position; d.y = 0; var L := d.length(); d = d.normalized()
	denk_t -= dt; geduld -= dt
	if state == S.VAST: 
		worstel += dt * randf_range(.6, 1.3)
		if worstel > 1.9 + .8 * moe(): breek_los()
		return
	if state == S.GRIJPT:
		if st > .5 and randf() < dt * 1.5:
			if randf() < .6: wil.licht = true
			else: wil.zwaar = true
		return
	if state != S.VRIJ: return
	# iets van de grond pakken: het mes, of een plank als jij het mes hebt
	var gr: Vector3 = Vector3.INF
	if game.mes.wil == self and game.mes.ligt and not game.mes.weg: gr = game.mes.n.position
	elif sp.mes and plank == 0 and not mes and game.plank_vrij and lef > .5 and position.distance_to(game.plank_n.position) < 5.0 and garde != M.BUIKVAST: gr = game.plank_n.position
	if gr != Vector3.INF and L > 1.0:
		var w := gr - position; w.y = 0
		if w.length() < .85: draai(w, .9); _start("oprapen")
		else: wil.move = w.normalized()
		return
	var bang: bool = sp.mes and not mes
	# reageren op wat de speler doet
	var komt: bool = sp.state == S.AANVAL and sp.clip_t < sp.clip.get("raak", 0) and L < 1.9
	if komt and reactie != sp.clip_from:
		reactie = sp.clip_from
		var zwaar: bool = sp.clip.get("zwaar", false)
		var q := randf()
		if bang and sp.clip.has("mes") and q < .20 + blokkans * .9 * (1 - .5 * moe()) and garde != M.BUIKVAST: wil.ontwijk = true; wil.move = -d; return
		if q < blokkans * (1.5 if zwaar else .8) * (1 - .5 * moe()): blok_duur = .55
		elif zwaar and q < blokkans * 2.1: wil.ontwijk = true; wil.move = -d; return
	blok_duur -= dt
	if blok_duur > 0: wil.blok = true; return
	if sp.ligt():
		wil.move = -d * .5 if L < 2.2 else Vector3.ZERO; return
	if denk_t <= 0:
		denk_t = randf_range(.5, 1.3); kant = -kant if randf() < .35 else kant
		plan = "aanval" if beurt and randf() < agressie * (1.0 - .6 * moe()) else "cirkel"
	var zij := Vector3(-d.z, 0, d.x) * kant
	if bang:      # tegen een mes: afstand, cirkelen, wachten tot je mist of je rug laat zien
		var open: bool = sp.state in [S.GERAAKT, S.VAST] or sp.state == S.AANVAL and sp.clip_hit or (-Basis(Vector3.UP, sp.yaw).z).angle_to(-d) > 1.7 or sp.moe() > .7
		if open and L < 2.6 and garde != M.BUIKVAST: plan = "aanval"; geduld = minf(geduld, .05)
		elif plan == "aanval" and randf() > lef * .5: plan = "cirkel"
	# vastgelopen achter een tafel, auto of pilaar? loop eromheen
	vast_t = vast_t + dt if L > 1.3 and wilde > .4 and last_v.length() < .35 else maxf(0, vast_t - dt)
	if vast_t > .35: om_t = 1.1; vast_t = 0.0; om_kant = -om_kant if randf() < .35 else om_kant
	om_t -= dt
	if om_t > 0: wil.move = (Vector3(-d.z, 0, d.x) * om_kant + d * .25).normalized(); wilde = 1.0; return
	if plan == "aanval" and beurt:
		if L > 1.12: wil.move = d * (1.0 if L > 1.8 else .8)
		elif geduld <= 0:
			var q := randf()
			if combo_t < .5 and combo > 0 and combo < 3 and q < .72: wil.licht = true
			elif mes: 
				if q < .55: wil.licht = true
				else: wil.zwaar = true; wil.move = d if q < .8 else Vector3.ZERO
			elif bang and q < .45: wil.grijp = true
			elif sp.wil.blok and q < .40: wil.grijp = true
			elif q < .56: wil.licht = true
			elif q < .90: wil.zwaar = true
			else: wil.grijp = true
			geduld = randf_range(.05, .25) if wil.licht else randf_range(.8, 1.7)
			if wil.zwaar: plan = "cirkel"
	else:
		var afstand := (2.0 if beurt else 2.9) + (.55 if bang else 0.0)
		wil.move = zij * .45 + d * clampf((L - afstand) * .9, -.8, .8)
	wilde = wil.move.length() if (L > 2.6 or plan == "aanval") else 0.0
var reactie: Array = []
var blok_duur := 0.0
var vast_t := 0.0; var om_t := 0.0; var om_kant := 1.0; var wilde := 0.0
