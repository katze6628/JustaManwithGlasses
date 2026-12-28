extends RefCounted
## Fijner vertakte winterboom op dezelfde plek en met dezelfde stam als de oude; ongeveer evenveel driehoeken
const Bw := preload("res://scripts/nl_bouw.gd")
static func maak(v: int) -> ArrayMesh:
	var b := Bw.Bouw.new(); var r := RandomNumberGenerator.new(); r.seed = 910 + v; var H := 7.6 + v * .5; var R := .125 + .015 * v; var p := Vector3(0, -.1, 0); var punten: Array = [p]; var stap := 9
	for i in stap: p += Vector3(r.randf_range(-.07, .07) * (1.0 if i > 1 else .3), H / stap, r.randf_range(-.07, .07) * (1.0 if i > 1 else .3)); punten.append(p)
	for i in stap: b.rond("bast", punten[i], punten[i + 1], _dik(R, float(i) / stap), _dik(R, float(i + 1) / stap), 11 if i < 4 else 7, false, Color(.05 * i, 0, 0))
	var n := 17; var h0 := r.randf() * TAU
	for i in n:
		var f := lerpf(.30, .97, pow(float(i) / (n - 1), .9)); var a := h0 + i * 2.39996 + r.randf_range(-.3, .3); var q := _op(punten, f); var steil := lerpf(.62, 1.25, f); var d := Vector3(cos(a), steil, sin(a)).normalized(); _tak(b, r, q, d, lerpf(3.0, .9, smoothstep(.35, 1.0, f)) * r.randf_range(.85, 1.12) * (.75 if f < .36 else 1.0), _dik(R, f) * .55, 2)
	return b.klaar()
static func _dik(R: float, f: float) -> float: return maxf(.006, R * (1.0 - .88 * pow(f, .85)))
static func _op(p: Array, f: float) -> Vector3: var x := f * (p.size() - 1); var i := mini(int(x), p.size() - 2); return (p[i] as Vector3).lerp(p[i + 1], x - i)
static func _tak(b, r: RandomNumberGenerator, a: Vector3, d: Vector3, l: float, s: float, n: int) -> void:
	var st: int = [2, 3, 5][n]; var p := a; var pt: Array = [a]; var zij: int = [3, 4, 5][n]; var kl := Color([1.0, .8, .45][n], 0, 0); s = maxf(s, [.0032, .005, .010][n])
	for i in st:
		d = (d + Vector3(r.randf_range(-.13, .13), r.randf_range(-.05, .17), r.randf_range(-.13, .13))).normalized(); var q := p + d * l / st; b.rond("bast", p, q, s * (1 - .7 * float(i) / st), s * (1 - .7 * float(i + 1) / st), zij, false, kl); p = q; pt.append(p)
	if n == 0: return
	var k: int = [0, 5, 8][n]; var w := r.randf() * TAU
	for i in k:
		var f := lerpf(.22, 1.0, (i + r.randf_range(.1, .9)) / k); var q := _op(pt, f); var x := d.cross(Vector3(.3, .2, .9)).normalized(); var y := d.cross(x); var u := w + i * 2.4 + r.randf_range(-.4, .4); var sp := r.randf_range(.45, .95); var e := (d * cos(sp) + (x * cos(u) + y * sin(u)) * sin(sp) + Vector3(0, .15, 0)).normalized(); _tak(b, r, q, e, l * lerpf(.52, .28, f) * r.randf_range(.8, 1.2), s * (1 - .65 * f) * .6, n - 1)
