extends RefCounted
## Motor, koppeling, versnellingsbak en aangedreven voorwielen.
## Standen van de bak: 0 automaat, 1 schakelen zonder koppeling, 2 schakelen met koppeling (kan afslaan).
const EIND := 4.1; const VER := {-1: -3.4, 0: 0.0, 1: 3.6, 2: 2.05, 3: 1.38, 4: 1.03, 5: .82}; const IE := .17; const IW := 1.9; const Auto := preload("res://scripts/nl_auto.gd"); const RAD := 9.5493
static func trek(t: int, rpm: float) -> float:
	## koppel bij vol gas
	var p := [[0, .35], [800, .60], [1500, .82], [2500, .96], [3500, 1.0], [4500, .97], [5500, .86], [6200, .70], [6500, 0.0], [9000, 0.0]] if t != 2 else [[0, .4], [900, .62], [1500, .95], [2000, 1.0], [2800, .98], [3600, .82], [4300, .60], [4700, 0.0], [9000, 0.0]]
	for i in p.size() - 1: if rpm <= p[i + 1][0]: return Auto.MAAT[t].nm * lerpf(p[i][1], p[i + 1][1], (rpm - p[i][0]) / float(p[i + 1][0] - p[i][0]))
	return 0.0
static func maxtoer(t: int) -> float: return 6300.0 if t != 2 else 4500.0
static func toer_bij(v: float, gang: int, R := .315) -> float: return absf(v) / R * absf(VER[gang]) * EIND * RAD
static func kies(w, gang: int, duur := .30) -> void:
	if gang == w.bak and w.naar == gang: return
	w.naar = gang; w.wisselt = duur
static func denk(w, dt: float, v: float) -> void:
	## wisselen, en bij de automaat ook kiezen
	w.sinds += dt; w.net_op -= dt
	if w.wisselt > 0:
		w.wisselt -= dt; w.bak = 0
		if w.wisselt <= 0: w.bak = w.naar; w.sinds = 0.0
		return
	if w.stand == 0 and w.bak >= 1:
		# de bak kijkt naar de motor zelf, net als een echte automaat. Alleen als de wielen bij het wegrijden doorslaan telt de snelheid van de auto mee, anders zit je op gras meteen in zijn vijf
		var k := 1.0 if w.t != 2 else .72; var R: float = w.M.R; var weg_: float = toer_bij(v, w.bak, R); var g: float = w.gas; var rpm: float = maxf(weg_, w.toeren) if weg_ > 1500.0 * k else weg_
		var op := lerpf(2150, 5350, pow(g, 1.4)) * k; var hoger: float = toer_bij(v, mini(w.bak + 1, 5), R); w.rood_t = w.rood_t + dt if w.toeren > 5500 * k else 0.0
		if w.bak < 5 and ((rpm > op and w.sinds > .45) or (w.rood_t > .12 and w.sinds > .15 and hoger > 750 * k)): kies(w, w.bak + 1, lerpf(.30, .16, g)); w.rood_t = 0.0; w.net_op = 1.6
		elif w.bak > 1 and w.sinds > .7 and w.spin < .5 and (weg_ < lerpf(1150, 2300, g) * k * (.75 if w.net_op > 0 else 1.0) or (g > .92 and w.net_op <= 0.0 and toer_bij(v, w.bak - 1, R) < 4300 * k)): kies(w, w.bak - 1, .24)
static func stap(w, h: float, vx: float, fmax: float) -> float:
	## geeft de kracht van de voorwielen op de weg
	var R: float = w.M.R
	if not w.speler: w.om_w = vx / R; w.om_e = move_toward(w.om_e, 0.0, h * 200); return 0.0
	var rpm: float = w.om_e * RAD; var gas: float = w.gas if w.draait and w.wisselt <= 0 else 0.0; var wr := 9.0 + rpm * .0065 if w.om_e > .5 else 0.0; var Te: float = -wr
	if w.draait:
		Te = lerpf(-wr, trek(w.t, rpm) * w.motor, gas)
		if w.stand == 0: Te = lerpf(Te, -wr, smoothstep(5750.0, 5950.0, rpm / (1.0 if w.t != 2 else .72)))      # de automaat laat de motor nooit in het rode gebied komen
		if w.stand == 2 and w.spin > .5 and gas > 0: Te = lerpf(Te, -wr, clampf((w.spin - .5) * .55, 0, .9))      # tractiecontrole
		if rpm < 880: Te = maxf(Te, clampf((880 - rpm) * .32, 0, 62) - wr * .3)
	var r: float = VER[w.bak] * EIND; var cap: float = 0.0; var om_g: float = w.om_w * r
	if w.bak != 0:
		var tm: float = w.M.nm
		if w.stand < 2:      # koppelomvormer / automatische koppeling
			cap = 1.9 * tm if om_g * RAD > 1150 else tm * 1.5 * clampf((rpm - 860) / 1300.0, .045 if w.stand == 0 else 0.0, 1.0)
			if w.stand == 1 and rpm < 700: cap = 0.0
			if r != 0.0: cap = minf(cap, maxf(fmax, 800.0) * R / absf(r) * (1.03 if w.spin < .6 else .80))      # tractiecontrole: nooit meer koppel naar de wielen dan de weg aankan, zonder de motor te smoren
			if rpm - absf(om_g) * RAD > 1500.0: Te = minf(Te, cap * .85)      # de omvormer laat de motor niet doorgieren
		else: cap = 1.9 * tm * pow(w.koppel, 1.7)
	var Td := 0.0; var sl: float = w.om_e - om_g; var iw := IW
	if w.vastk and (cap < absf(Te) or w.bak == 0): w.vastk = false
	if w.vastk: iw = IW + IE * r * r; Td = Te * r
	elif cap > 0.0:
		var Tc := cap * signf(sl); var ne: float = w.om_e + (Te - Tc) / IE * h
		if (ne - om_g) * sl <= 0 and cap > absf(Te): w.vastk = true; ne = om_g; w.om_e = ne
		else: w.om_e = ne
		Td = Tc * r
	else: w.om_e += Te / IE * h
	Td *= .92 if Td * vx > 0 else 1.0
	# aangedreven wielen: grip tot een grens, daarna doorslippen
	var u: float = w.om_w * R - vx; var C := fmax * 11.0 / maxf(absf(vx), 2.5); var k: float = h * C * (R * R / iw + 1.0 / w.massa); var u1: float = (u + h * Td * R / iw) / (1.0 + k); var F: float = C * u1
	if absf(F) > fmax: F = signf(F) * fmax * .94; u1 = u + h * (Td * R / iw - F * R * R / iw)
	w.om_w = (u1 + vx) / R; w.spin = absf(u1) if absf(F) > fmax * .9 else 0.0
	if w.vastk: w.om_e = w.om_w * r
	w.om_e = clampf(w.om_e, 0.0, 900.0); w.toeren = w.om_e * RAD
	if w.draait and w.toeren < (430.0 if w.t != 2 else 380.0) and w.start_na <= 0.0:
		if w.stand == 2: w.draait = false; w.afslag = true; w.vastk = false
		else: w.om_e = 700.0 / RAD; w.vastk = false
	return F
