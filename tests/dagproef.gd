extends RefCounted
## Zet een verzonnen gisteren klaar om de dagscene te bekijken: --bot=kijk --dag=dood|buik|weg|arm [--nacht=N]
static func zet(T, wat: String) -> void:
	T.opslaan = false; if T.D.is_empty(): T.nieuw()
	T.D.dagtest = 1; var n: int = maxi(1, T.D.nacht); T.D.nacht = n + 1; T.begin = "dag"
	T.D.gisteren = {"nacht": n, "plek": [0, 1, 2, 3, 4][(n - 1) % 5], "weg": wat == "weg", "klappen": 0 if wat == "weg" else 9, "tanden": 2, "verneder": 0, "gered": 1 if wat == "buik" else 0, "mesneer": 0, "messchop": 0, "mensen": []}
	if wat != "weg": T.D.gisteren.mensen = [{"naam": "Kevin", "vol": "Kevin Bakker, 27", "lot": wat, "open": wat == "buik", "x": -1.2, "z": 1.4, "bloed": .14, "mesh": "kevin", "stijl": {}}, {"naam": "Joost", "vol": "Joost Prins, 24", "lot": "gegaan", "open": false, "x": 1, "z": -3, "bloed": 0.0, "mesh": "joost", "stijl": {}}]
