extends RefCounted
## Een houding als pakketje: de heup en zeventien draaiingen. Zo zie je bij de ander precies wat hij doet, wat het ook is.
const N := 17; const LEN := 6 + N * 6
static func pak(j) -> PackedByteArray:
	## j = de speler (fighter.gd)
	var b := PackedByteArray(); b.resize(LEN); var h: Vector3 = j.to_l(j.jp[0]); for a in 3: b.encode_s16(a * 2, clampi(int(h[a] * 8000.0), -32767, 32767))
	for i in N:
		var q: Quaternion = (j.B[i] as Basis).get_rotation_quaternion(); if q.w < 0.0: q = -q
		b.encode_s16(6 + i * 6, int(clampf(q.x, -1, 1) * 32767.0)); b.encode_s16(8 + i * 6, int(clampf(q.y, -1, 1) * 32767.0)); b.encode_s16(10 + i * 6, int(clampf(q.z, -1, 1) * 32767.0))
	return b
static func goed(b: PackedByteArray) -> bool: return b.size() == LEN
static func neem(m, b: PackedByteArray, u: float) -> void:
	## m = een Mens. u = hoeveel van de weg ernaartoe in dit beeld
	var h := Vector3(b.decode_s16(0), b.decode_s16(2), b.decode_s16(4)) / 8000.0; m.heup = (m.heup as Vector3).lerp(h, u) if m.heup.distance_to(h) < .8 else h
	for i in N:
		var x := b.decode_s16(6 + i * 6) / 32767.0; var y := b.decode_s16(8 + i * 6) / 32767.0; var z := b.decode_s16(10 + i * 6) / 32767.0; var q := Quaternion(x, y, z, sqrt(maxf(0.0, 1.0 - x * x - y * y - z * z))).normalized()
		m.B[i] = Basis((m.B[i] as Basis).get_rotation_quaternion().slerp(q, u))
	m.loc[0] = m.heup
	for i in range(1, N): var p: int = m.F.PARENT[i]; m.loc[i] = m.loc[p] + m.B[p] * (m.J[i] - m.J[p])
	m.klaar()
