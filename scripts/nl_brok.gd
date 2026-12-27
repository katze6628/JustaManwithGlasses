extends Node3D
## Los onderdeel van een auto (motorkap, bumper, portier, wiel): een hard lichaam dat valt, stuitert, schuift of wegrolt.
const Wereld := preload("res://scripts/nl_wereld.gd")
var vel := Vector3.ZERO; var om := Vector3.ZERO; var hoeken := PackedVector3Array(); var massa := 12.0; var It := Vector3.ONE; var slaap := false; var t := 0.0; var sfx; var wereld; var klonk := 0.0; var rolt := false; var _r := .3
func maak(mesh: Mesh, mid: Vector3, maat: Vector3, m: float, tf: Transform3D, v: Vector3, w: Vector3, wiel := false) -> MeshInstance3D:
	var q := MeshInstance3D.new(); q.mesh = mesh; q.position = -mid; add_child(q); transform = tf * Transform3D(Basis.IDENTITY, mid); vel = v; om = w; massa = m; rolt = wiel; _r = maxf(.12, minf(maat.x, maat.z) * .5)
	if wiel:
		for i in 12:
			for x in [-.09, .09]: hoeken.append(Vector3(x, cos(TAU * i / 12) * .312, sin(TAU * i / 12) * .312))
		It = Vector3(.62, .36, .36) * m * .098
	else:
		for i in 8: hoeken.append(Vector3(maat.x * (.5 if i & 1 else -.5), maat.y * (.5 if i & 2 else -.5), maat.z * (.5 if i & 4 else -.5)))
		It = Vector3(maat.y * maat.y + maat.z * maat.z, maat.x * maat.x + maat.z * maat.z, maat.x * maat.x + maat.y * maat.y) * m / 12.0 + Vector3.ONE * .02 * m
	return q
func tik(dt: float) -> void:
	t += dt; klonk -= dt
	if slaap: return
	var h := dt / 4.0; var stoot := 0.0
	for k in 4:
		vel.y -= 9.81 * h; var p := position + vel * h; var B := basis
		if om.length() > .001: B = (Basis(om.normalized(), om.length() * h) * B).orthonormalized()
		var g: float = Wereld.hoogte(p); var diep := 0.0; var n := 0
		for c in hoeken: if p.y + (B * c).y < g: n += 1
		if n > 0:
			for c in hoeken:
				var a := B * c; var y := p.y + a.y
				if y >= g: continue
				diep = maxf(diep, g - y); var u := vel + om.cross(a)
				if u.y > 0: continue
				var jn := -u.y * (1.22 if u.y < -1.0 else 1.0) * massa / (1.0 + massa * _inv(B, a.cross(Vector3.UP)).cross(a).y) / n; var ut := Vector3(u.x, 0, u.z); var lt := ut.length(); var J := Vector3(0, jn, 0); stoot = maxf(stoot, -u.y)
				if lt > .001: var tr := ut / lt; var kt := massa / (1.0 + massa * _inv(B, a.cross(tr)).cross(a).dot(tr)) / n; J -= tr * minf(lt * kt, (.75 if rolt else .42) * jn)
				vel += J / massa; om += _inv(B, a.cross(J))
			om *= 1.0 - h * (.25 if rolt else 1.6)
		position = p + Vector3(0, minf(diep, .02), 0); basis = B
	if wereld:
		var q: Vector3 = wereld.duw_uit(position, _r); var d := q - position; d.y = 0
		if d.length() > .002: var n := d.normalized(); vel -= n * minf(0.0, vel.dot(n)) * 1.3; position += d * .5
	if stoot > 1.2 and klonk <= 0 and sfx: klonk = .12; sfx.speel("plof" if rolt else "blik", position, clampf(-20 + stoot * 3.0, -18, -4), 1.1 if not rolt else .7)
	if t > .6 and vel.length() < .12 and om.length() < .35: slaap = true
func _inv(B: Basis, v: Vector3) -> Vector3: var l := v * B; return B * Vector3(l.x / It.x, l.y / It.y, l.z / It.z)
