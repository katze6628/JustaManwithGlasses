extends Node3D
## Een fiets met berijder. De fiets staat met zijn wielen op y = 0 van deze node; voorkant is -Z.
## Sturen draait om de echte (schuine) balhoofdas, trappers en wielen draaien, voeten en handen volgen de fiets.
const Bw := preload("res://scripts/nl_bouw.gd"); const Mens := preload("res://scripts/nl_mens.gd")
const X := Vector3.RIGHT; const Y := Vector3.UP
const WR := .348; const ACH := Vector3(0, .348, .55); const VOOR := Vector3(0, .348, -.57); const TRAP := Vector3(0, .285, .105); const KR := .17; const BASIS := 1.12
const AS_ := Vector3(0, .92718, .37459)      # balhoofdas, 68 graden
static func aspunt(y: float) -> Vector3: return Vector3(0, y, -.63 + y * .404)
static var _d = {}
static func _been() -> Vector3: return Vector3(0, .9205, .3907)      # richting van de zadelbuis, 67 graden
static func deel(n: String) -> ArrayMesh:
	if _d.has(n): return _d[n]
	var b = Bw.Bouw.new(); var O := aspunt(.66)
	match n:
		"wiel":      # om de oorsprong, as langs X
			b.ring("rubber", Vector3.ZERO, X, .3295, .0185, 30, 8); b.ring("staal", Vector3.ZERO, X, .308, .0105, 28, 5); b.rond("staal", X * -.034, X * .034, .019, .019, 10); b.rond("staal", X * -.05, X * .05, .006, .006, 6)
			for i in 18:
				var a := TAU * i / 18.0; var a2 := a + (.42 if i % 4 < 2 else -.42); b.rond("staal", Vector3((.028 if i % 2 else -.028), cos(a2) * .018, sin(a2) * .018), Vector3(0, cos(a), sin(a)) * .304, .0011, .0011, 3, false)
			b.doos("rood", Vector3(.004, .20, 0), Vector3(.006, .03, .06))      # reflector
		"frame", "frame_heer":
			var za := TRAP + _been() * .46; var bo := aspunt(.655); var bb := aspunt(.815)
			b.rond("deur", bo, bb, .019, .019, 12); b.rond("staal", bo - AS_ * .012, bo, .023, .023, 12); b.rond("staal", bb, bb + AS_ * .014, .022, .022, 12); b.rond("deur", TRAP, za, .0155, .0155, 11); b.rond("deur", TRAP, bo + AS_ * .02, .017, .017, 11); b.rond("deur", TRAP - X * .036, TRAP + X * .036, .022, .022, 12)
			if n == "frame": b.buig("deur", [bb - AS_ * .03, Vector3(0, .64, -.18), Vector3(0, .52, .02), TRAP + _been() * .20], .0145, 10)      # lage instap
			else: b.rond("deur", za - _been() * .03, bb - AS_ * .025, .0145, .0145, 11)
			for s in [-1, 1]:
				b.rond("deur", TRAP + X * s * .030, ACH + X * s * .058, .0095, .0095, 8); b.rond("deur", za - _been() * .02 + X * s * .012, ACH + X * s * .058, .0075, .0075, 8); b.rond("staal", ACH + X * s * .056, ACH + X * s * .072, .011, .011, 8)
			_spatbord(b, ACH, -.55, 1.95); b.rond("staal", ACH + X * .055, ACH + Vector3(.03, .30, .20), .0025, .0025, 4, false); b.rond("staal", ACH - X * .055, ACH + Vector3(-.03, .30, .20), .0025, .0025, 4, false)
			var m := (TRAP + ACH) * .5; var q := Basis(X, atan2(ACH.y - TRAP.y, -(ACH.z - TRAP.z)) + PI)      # kettingkast
			b.doos("zwart", m + Vector3(.052, .008, 0), Vector3(.030, .135, .40), q); b.rond("zwart", TRAP + X * .037 + Y * .002, TRAP + X * .067 + Y * .002, .094, .094, 26); b.rond("zwart", ACH + X * .037, ACH + X * .067, .062, .062, 18)
			for s in [-.062, 0.0, .062]: b.rond("staal", Vector3(s, .735, .36), Vector3(s, .735, .80), .005, .005, 6)
			b.buig("staal", [Vector3(-.062, .735, .36), Vector3(.062, .735, .36)], .005, 6); b.buig("staal", [Vector3(-.062, .735, .80), Vector3(.062, .735, .80)], .005, 6)
			for s in [-1, 1]: b.rond("staal", Vector3(s * .062, .735, .66), ACH + X * s * .064, .005, .005, 6); b.rond("staal", Vector3(s * .062, .735, .40), ACH + Vector3(s * .064, .02, 0), .004, .004, 6)
			b.doos("rood", Vector3(0, .705, .815), Vector3(.07, .038, .03)); b.rond("staal", ACH + Vector3(-.06, -.01, .0), Vector3(-.10, .07, .30), .007, .007, 7); b.doos("zwart", Vector3(0, .50, .245), Vector3(.05, .05, .10), Basis(X, .5))      # ringslot en jasbeschermer
			for s in [-1, 1]: b.doos("zwart", Vector3(s * .068, .53, .55), Vector3(.004, .30, .42))
		"voor":      # vork, stuur, lamp: ten opzichte van aspunt(.66)
			var kr := aspunt(.64) - O; var v := VOOR - O; b.rond("staal", kr, aspunt(1.03) - O, .0125, .0125, 10); b.doos("deur", kr, Vector3(.095, .03, .04), Basis(X, -.38))
			for s in [-1, 1]: b.buig("deur", [kr + X * s * .042, v + Vector3(s * .052, .16, .050), v + Vector3(s * .052, .06, .018), v + X * s * .052], .0095, 9)
			var c := aspunt(1.03) - O; b.doos("staal", c, Vector3(.034, .04, .05), Basis(X, -.38))
			for s in [-1, 1]: b.buig("staal", [c, c + Vector3(s * .10, .022, -.018), c + Vector3(s * .19, .028, .012), c + Vector3(s * .245, .024, .082), c + Vector3(s * .325, .008, .185)], .0112, 10); b.rond("rubber", c + Vector3(s * .252, .0225, .091), c + Vector3(s * .333, .0065, .195), .0165, .0165, 12); b.rond("staal", c + Vector3(s * .19, .012, .0), c + Vector3(s * .275, -.012, .10), .004, .004, 6)      # handgreep en remhendel
			b.rond("staal", c + Vector3(-.13, .035, -.012), c + Vector3(-.13, .058, -.008), .024, .018, 14); b.doos("zwart", aspunt(.90) - O + Vector3(0, 0, -.045), Vector3(.05, .05, .05)); b.rond("lamp", aspunt(.90) - O + Vector3(0, 0, -.070), aspunt(.90) - O + Vector3(0, 0, -.085), .028, .026, 16)
			_spatbord(b, v, -1.75, .55)
		"crank":      # om de trapas, rechter crank omhoog
			for s in [-1, 1]: b.rond("staal", X * s * .06, X * s * .078, .016, .016, 9); b.rond("staal", X * s * .073, Vector3(s * .080, KR * s, 0), .0105, .008, 8)
		"trapper":
			b.rond("staal", X * -.045, X * .045, .006, .006, 6)
			for z in [-.027, .027]: b.doos("rubber", Vector3(0, 0, z), Vector3(.088, .022, .022))
			b.doos("creme", Vector3(0, 0, .040), Vector3(.05, .012, .003))
		"zadel":      # bovenkant op y = 0
			b.rond("staal", _been() * -.34 + Vector3(0, -.06, 0), Vector3(0, -.05, 0), .0125, .0125, 10); b.doos("zwart", Vector3(0, -.022, .045), Vector3(.205, .044, .14)); b.rond("zwart", Vector3(-.052, -.022, .075), Vector3(.052, -.022, .075), .050, .050, 14); b.doos("zwart", Vector3(0, -.024, -.07), Vector3(.075, .040, .16)); b.rond("zwart", Vector3(0, -.024, -.15), Vector3(0, -.024, -.12), .014, .036, 10)
			for s in [-1, 1]: b.rond("staal", Vector3(s * .06, -.055, .07), Vector3(s * .06, -.10, .08), .013, .013, 8)
		"krat":      # kratje op de voordrager, ten opzichte van aspunt(.66)
			var k := Vector3(0, .185, -.335)
			for y in 3: for q in [[Vector3(0, -.09 + y * .09, -.14), Vector3(.38, .055, .012)], [Vector3(0, -.09 + y * .09, .14), Vector3(.38, .055, .012)], [Vector3(-.19, -.09 + y * .09, 0), Vector3(.012, .055, .29)], [Vector3(.19, -.09 + y * .09, 0), Vector3(.012, .055, .29)]]: b.doos("plaat", k + q[0], q[1])
			for s in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]: b.doos("plaat", k + Vector3(s.x * .186, 0, s.y * .137), Vector3(.02, .25, .02))
			b.doos("plaat", k - Y * .125, Vector3(.38, .01, .28)); b.rond("staal", k + Vector3(-.1, -.13, .13), Vector3(-.05, -.25, -.10), .006, .006, 6); b.rond("staal", k + Vector3(.1, -.13, .13), Vector3(.05, -.25, -.10), .006, .006, 6)
			b.doos("wit", k + Vector3(-.06, -.04, .02), Vector3(.17, .15, .12), Basis(Y, .3)); b.doos("deur", k + Vector3(.09, -.05, -.03), Vector3(.10, .16, .10), Basis(Y, -.4))
		"tassen":
			for s in [-1, 1]: b.doos("tas", Vector3(s * .145, .58, .585), Vector3(.13, .32, .36)); b.doos("tas", Vector3(s * .15, .735, .585), Vector3(.15, .03, .38))
			b.doos("tas", Vector3(0, .748, .585), Vector3(.18, .008, .30))
	_d[n] = b.klaar(); return _d[n]
static func _spatbord(b, w: Vector3, a0: float, a1: float) -> void:
	var n := 14
	for i in n:
		var a := lerpf(a0, a1, i / float(n)); var c := lerpf(a0, a1, (i + 1.0) / n); var q0 := w + Vector3(0, cos(a), sin(a)) * .372; var q1 := w + Vector3(0, cos(c), sin(c)) * .372; var nn := Vector3(0, cos((a + c) * .5), sin((a + c) * .5))
		for s in [-1, 1]:
			var e0: Vector3 = q0 + X * s * .025 - Vector3(0, cos(a), sin(a)) * .012; var e1: Vector3 = q1 + X * s * .025 - Vector3(0, cos(c), sin(c)) * .012; b.vlak("deur", q0, q1, e1, e0, (nn + X * s * .45).normalized()); b.vlak("zwart", e0, e1, q1, q0, -(nn + X * s * .45).normalized())
# ------------------------------------------------------------------ stand van zaken, van buiten te zetten
var mens: Node3D; var stuur := 0.0; var trap := 0.0; var wiel := 0.0; var hel := 0.0; var zit := 1.0; var werk := 1.0; var kijk := 0.0; var knik := 0.0; var wijs := [0.0, 0.0]; var telefoon := 0.0; var rechtop := 10.0; var slinger := 0.0; var klok := randf() * 9.0; var spat := 0.0
var zadel_y := .92; var heer := false; var _voor: Node3D; var _w := []; var _crank: Node3D; var _tr := []; var lamp: SpotLight3D; var achterlicht: MeshInstance3D; var telnode: MeshInstance3D; var grijp := [Vector3.ZERO, Vector3.ZERO]; var delen := []
func maak(n: String, zaad: int) -> void:
	var r := RandomNumberGenerator.new(); r.seed = zaad; mens = Mens.new(); add_child(mens)
	var jassen := [Color(.045, .06, .10), Color(.03, .03, .033), Color(.20, .035, .035), Color(.09, .11, .07), Color(.34, .28, .19), Color(.42, .27, .03), Color(.10, .17, .22), Color(.16, .15, .15), Color(.24, .10, .16)]
	mens.maak(n, jassen[r.randi() % jassen.size()], float(r.randi() % 3 if n != "truus" else 2), [Color(1, 1, 1), Color(.45, .45, .5), Color(.30, .30, .32), Color(.7, .75, .85)][r.randi() % 4]); heer = n in ["daan", "mehmet"]; rechtop = {"truus": 5.0, "henk": 6.0, "daan": 17.0, "sanne": 12.0}.get(n, 9.0) + r.randf_range(-2, 3)
	var lak: Color = [Color(.018, .018, .020), Color(.018, .018, .020), Color(.05, .09, .16), Color(.16, .03, .03), Color(.09, .15, .13), Color(.45, .45, .44)][r.randi() % 6]
	_zad(); _mi("frame_heer" if heer else "frame", self, Vector3.ZERO, lak); _mi("zadel", self, TRAP + _been() * ((zadel_y - TRAP.y) / _been().y), lak)
	_voor = Node3D.new(); _voor.position = aspunt(.66); add_child(_voor); _mi("voor", _voor, Vector3.ZERO, lak); _w = [_mi("wiel", self, ACH, lak), _mi("wiel", _voor, VOOR - aspunt(.66), lak)]; _crank = _mi("crank", self, TRAP, lak); _tr = [_mi("trapper", self, TRAP, lak), _mi("trapper", self, TRAP, lak)]
	if r.randf() < .32: _mi("krat", _voor, Vector3.ZERO, [Color(.04, .22, .10), Color(.03, .03, .03), Color(.05, .10, .28), Color(.45, .05, .04)][r.randi() % 4])
	if r.randf() < .38: _mi("tassen", self, Vector3.ZERO, lak)
	lamp = SpotLight3D.new(); lamp.position = aspunt(.90) - aspunt(.66) + Vector3(0, 0, -.10); lamp.rotation.x = -.16; lamp.spot_range = 13; lamp.spot_angle = 26; lamp.light_color = Color(1, .95, .85); lamp.light_energy = 0; lamp.visible = false; _voor.add_child(lamp)
	achterlicht = MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(.060, .03, .006); achterlicht.mesh = bm; achterlicht.material_override = load("res://scripts/nl_auto.gd").mat("remlicht"); achterlicht.position = Vector3(0, .705, .832); add_child(achterlicht)
	telnode = MeshInstance3D.new(); var tm := BoxMesh.new(); tm.size = Vector3(.072, .15, .009); telnode.mesh = tm; telnode.material_override = Bw.mat("zwart"); telnode.visible = false; add_child(telnode)
func _mi(n: String, o: Node3D, p: Vector3, lak: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = deel(n); m.position = p; o.add_child(m); m.set_instance_shader_parameter("verf_i", Vector4(lak.r, lak.g, lak.b, 0)); m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; delen.append(m); return m
func _zad() -> void:
	## zadel op de hoogte waarbij het been onderin bijna gestrekt is, zoals het hoort
	var a := .70; var c := 1.12
	for i in 24:
		zadel_y = (a + c) * .5; var h := _heupkop0(); var e := _enkel(1, PI); var L := Vector2(h.y - e.y, h.z - e.z).length()
		if L > .955 * .825 * mens.maat: c = zadel_y
		else: a = zadel_y
func _zadelpunt() -> Vector3: return TRAP + _been() * ((zadel_y - TRAP.y) / _been().y)
func _heupkop0() -> Vector3: return _zadelpunt() + Vector3(0, .078 * mens.maat, -.012)
static func trapper(k: int, a: float) -> Vector3:      # k 0 links, 1 rechts; a = 0: rechts boven
	var s := 1.0 if k == 1 else -1.0; return TRAP + Vector3(s * .122, cos(a) * KR * s, -sin(a) * KR * s)
static func hak(k: int, a: float) -> float:      # hoever de hiel omhoog staat, in radialen: laag bij het duwen, hoog bij het ophalen
	return .24 + .22 * cos(a + (0.0 if k == 1 else PI) - 3.75)
func _enkel(k: int, a: float) -> Vector3:
	var u: float = mens.maat; return trapper(k, a) + Vector3(0, .012, 0) - Basis(X, -hak(k, a)) * Vector3(0, -.085, -.112) * u
func zet(vol := true) -> void:
	## houding uitrekenen. vol = false: alleen fiets, voor heel ver weg
	rotation.z = 0
	_voor.basis = Basis(AS_, stuur); _w[0].rotation.x = -wiel; _w[1].rotation.x = -wiel; _crank.rotation.x = -trap
	for k in 2: _tr[k].position = trapper(k, trap); _tr[k].rotation.x = -hak(k, trap) * .8
	if not vol: return
	var m: float = mens.maat; var st := sin(trap); var c2 := cos(trap); var af := 1.0 - zit; var z0 := _heupkop0(); var sta := Vector3(-.045, minf(.905 * m, zadel_y - .03) , .10); var hk := z0.lerp(sta, af); hk.x += st * .006 * werk * zit; hk.y += absf(c2) * .004 * werk
	var lean := (rechtop + absf(stuur) * 9.0) * (1.0 - af * .6) + 3.0 * maxf(0, werk - 1.0); var bek := Vector3(-lean * .55, st * 2.4 * werk * zit, c2 * 2.0 * werk * zit); var b0 := Mens.eu(bek); var hp := hk + b0 * Vector3(0, .04, 0) * m
	var zw := Vector3(sin(klok * 1.1), sin(klok * .73), sin(klok * .9)); var rug := Vector3(-lean * .25 + zw.x * .5, -st * 1.6 * werk * zit, -c2 * 1.4 * werk * zit + slinger); var borst := Vector3(-lean * .45 + sin(klok * 1.9) * .6, -st * 1.4 * werk * zit + rad_to_deg(stuur) * .55, -c2 * .9 * werk * zit - rad_to_deg(hel) * .25)
	mens.romp(hp, bek, rug, borst, Vector3(-6.0 - knik + zw.x * .8, kijk + zw.y * 1.5, -rad_to_deg(hel) * .55 + zw.z * .6))
	# benen
	for i in 2:
		var s := -1.0 if i == 0 else 1.0; var h := hak(i, trap); var e := _enkel(i, trap); var vb := Basis(Vector3.UP, -s * .07) * Basis(X, -h); var po := Vector3(s * .16, .3, -1)
		if i == 0 and af > 0.0:      # linkervoet aan de grond
			var hl := tan(hel); var g := Vector3(-.20 * m - .03, 0, -.02); var grond := Vector3(g.x, -g.x * hl, g.z) + Vector3(0, .085 * m, 0) + Vector3(0, sin(af * PI) * .05, 0); var w := smoothstep(0.0, .85, af); e = e.lerp(grond, w); e.x -= sin(w * PI) * .05; vb = Basis(vb.get_rotation_quaternion().slerp((Basis(Vector3.BACK, hel * -1.0) * Basis(Vector3.UP, .22)).get_rotation_quaternion(), w)); po = po.lerp(Vector3(-.25, .1, -1), w)
		mens.been(i, e, po, vb)
	# armen
	var bv: Basis = _voor.basis; var c := aspunt(1.03) - aspunt(.66); var los_ := false; telnode.visible = telefoon > .5
	for i in 2:
		var s := -1.0 if i == 0 else 1.0; var g0 := _voor.position + bv * (c + Vector3(s * .252, .0225, .091)); var g1 := _voor.position + bv * (c + Vector3(s * .333, .0065, .195)); var as2 := (g1 - g0).normalized(); var p := Vector3(0, -.95, .22); p = (p - as2 * p.dot(as2)).normalized(); var on: Vector3 = (g0 - mens.schouder(i) - Vector3(s * .12, -.10, 0)).normalized(); var dv: Vector3 = (on - as2 * on.dot(as2)).normalized(); p = (p + (as2.cross(dv) if i == 0 else dv.cross(as2)) * 1.4).normalized(); var d := p.cross(as2) if i == 0 else as2.cross(p); var pols := (g0 + g1) * .5 - (d * .076 + p * .036) * m; var hb := Mens.handstand(i, d, p); var po := Vector3(s * .75, -.75, .35)
		var u: float = wijs[i]
		if u > 0.0:      # hand uitsteken
			var sh: Vector3 = mens.schouder(i); var w := smoothstep(0, 1, u); var ziel := sh + Vector3(s * .53, -.01 + sin(klok * 2.3) * .012, -.06) * m; pols = pols.lerp(ziel, w) + Vector3(s * .10, 0, .05) * sin(w * PI); hb = Basis(hb.get_rotation_quaternion().slerp(Mens.handstand(i, Vector3(s, -.04, -.1), Vector3(0, -.35, -1)).get_rotation_quaternion(), w)); po = po.lerp(Vector3(0, -1, .3), w); los_ = los_ or w > .35
		if i == 1 and telefoon > 0.0:
			var w := smoothstep(0, 1, telefoon); var ziel := hk + Vector3(.10, .335 * m, -.31); var hd := Mens.handstand(1, Vector3(-.35, .62, -.70), Vector3(-.25, .55, .80)); pols = pols.lerp(ziel, w); hb = Basis(hb.get_rotation_quaternion().slerp(hd.get_rotation_quaternion(), w)); po = po.lerp(Vector3(.6, -1, .3), w); telnode.transform = Transform3D(Basis(X, -.75) * Basis(Vector3.UP, .1), ziel + Vector3(-.045, .085, -.045)); los_ = los_ or w > .35
		mens.arm(i, pols, po, hb); grijp[i] = pols
	mens.greep(not los_); mens.klaar()
