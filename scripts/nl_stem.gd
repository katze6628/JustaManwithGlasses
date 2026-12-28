extends RefCounted
## Stemmen van de buurt. Iedereen heeft een eigen idiote stem (assets/geluid/stem, zelf gemaakt) en eigen gedachten.
const Z := {
	"truus": ["Mijn poes heeft gisteren rijexamen gedaan!", "Vroeger hadden wij helemaal geen dinsdag.", "Ruikt u dat ook? Dat ben ik.", "Ik heb zo een afspraak met een bloemkool.", "Niet op de lijntjes lopen, die zijn van mij!"],
	"henk": ["De gemeente heeft mijn schaduw meegenomen.", "Vroeger was deze straat vierkant.", "Ik wacht op de bus. Al sinds maart.", "Weet u hoe laat het gisteren was?", "Ik heb die lantaarnpaal nog gekend toen hij klein was."],
	"anja": ["Nee ik bel je terug, ik sta net in de soep!", "Drie voor de prijs van vier, dat laat ik toch niet liggen!", "Wie heeft er aan mijn heg gelikt?", "Ik ben niet boos, ik ben een rotonde!", "Heeft u een bonnetje van dat gezicht?"],
	"sanne": ["Mijn horoscoop zegt dat ik een kliko ben.", "Ik eet alleen nog dingen met een dak.", "Heb jij een zak erwten voor mijn emoties?", "Sorry, ik praat niet met rechtdoor.", "Ik heb net mijn wenkbrauwen uitgelaten."],
	"naomi": ["Ik heb deze jas geleend van de maandag.", "Doe maar gewoon, ik ben hier als lantaarnpaal.", "Er woont een duif in mijn agenda.", "Mijn oma parkeert harder.", "Volgens mij is jouw schaduw te laat."],
	"mei": ["Ik ben vandaag al drie keer linksaf geweest.", "Deze klinkers zeggen niks terug.", "Mijn kaas heeft mij verlaten.", "Niet schrikken, ik loop hier gewoon.", "Wie wil er een tweedehands zondag?"],
	"mehmet": ["Wie de paal verplaatst, verplaatst de wereld.", "Ik heb een koelkast, maar zij heeft mij niet.", "Dit is geen regen. Dit is overleg.", "De snackbar weet wat ik bedoel.", "Op een dag ben jij ook een stoeptegel."],
	"daan": ["Bro, die boom kijkt al de hele dag naar mij.", "Mijn fiets is vegetarisch.", "Ik heb een acht voor zwijgen.", "Mijn moeder is een spreadsheet.", "Ik ben eigenlijk een podcast."],
}
## vaste zinnen in filmscenes: film_<wie>_<id>
const FILM := {
	"cor": {"hee": "Hé! Dat is mijn plek! Al sinds negentienzevenentachtig!", "stoel": "Er stond een stoeltje!", "kaart": "Ik heb een invalidenkaart! Van mijn hond!", "gooi": "Pak aan! Deze heet Gerard!", "gooi2": "Vang! Dit is de zus van Gerard!", "stuk": "Niet Willem! Willem is een erfstuk!", "kliko": "Donderdag is groen!", "op": "Goed, goed! Zet hem daar maar neer!", "koffie": "Zie je wel. Met praten kom je er ook.", "win": "En nou wegwezen! Dit is betaald parkeren!", "au": "Mijn heup! Mijn nieuwe heup!"},
	"schaap": {"a": "Is dit met keurmerk?", "b": "Ik neem wat de rest neemt.", "c": "Mag ik eerst even ruiken?"},
	"eend": {"a": "Een oog. Om even naar te kijken.", "b": "Heeft u ook iets voor op brood?", "c": "Kwak. Pardon."},
	"varken": {"a": "Doe mij maar een oortje voor onderweg.", "b": "Er zit toch geen ham in?", "c": "Mijn dochter is vegetariër. Zij krijgt alleen een teen."},
	"koe": {"a": "Een halve kilo mens, graag.", "b": "Is hij wel buiten geweest?", "c": "Vroeger at ik gras. Vroeger was ik dom."},
	"juan": {"plek": "Er staat geen naam op.", "weg": "Sorry meneer. Ik sta al weg.", "kar": "Zitten blijven. Dit is een achtbaan.", "whee": "Ik heb hier spijt van!", "slacht": "Het is niks persoonlijks. Het is de markt.", "heilig": "In naam van het Heilige Pizzapiraatje.", "klant": "Mag het een onsje meer zijn?", "scheet": "Zo. Van het huis.", "ruik": "Jezus Jebbe. Ben je dood van binnen?", "oeps": "O. Dat was geen scheet.", "smakelijk": "Eet smakelijk. Speciaaltje van de chef.", "zit": "Zo. Dat zit erin.", "persen": "Hou je vast, gehaktbal.", "pis": "Appelsap van het huis.", "sorry": "Sorry meneer. Dat was de soep.", "kip": "Smaakt naar kip.", "choco": "Zo, nu heb je een chocoladevogel.", "plas": "Even de plantjes water geven.", "nee": "Nee joh. Gewoon normaal doen.", "dienst": "Welkom bij De Uitbuiter.", "boer": "Boer. Lekker mals.", "brand": "Mooi bruin moeten ze worden."},
	"jebbe": {"plek": "Er staat geen naam op.", "weg": "Sorry meneer. Ik sta al weg.", "kar": "Zitten blijven. Dit is een achtbaan.", "whee": "Ik heb hier spijt van!", "slacht": "Het is niks persoonlijks. Het is de markt.", "heilig": "In naam van het Heilige Pizzapiraatje.", "klant": "Mag het een onsje meer zijn?", "scheet": "Pardon. Dat was de stoel.", "ruik": "Juan! Doe een raam open!", "oeps": "O nee. Er kwam iets mee.", "plas": "Sorry. Het moest eruit.", "kip": "Het is bijna kip.", "choco": "Zo, nu heb je een chocoladevogel.", "lach": "Ha. Ha. Ha. Vijf sterren.", "boer": "Boer. Pardon.", "brand": "Mooi bruin moeten ze worden.", "smakelijk": "Eet smakelijk."},
	"ruby": {"stink": "Getver! Zijn dat mijn parkieten?", "kwetter": "Kwetteren jullie lekker, schatjes?", "af": "Blijf van mijn parkieten af!", "pietje": "Pietje? Karel? Ans? Waar zijn jullie?", "hee": "Hee! Mijn Pietje! Geef terug!", "choco": "Dat is geen chocola!", "hoi": "Ze zijn zo geel, hè. Als kleine citroentjes."},
	"henk": {"vang": "Is dit de bus?", "stink": "Is er iemand overleden?", "kaneel": "Hmm. Apart. Zit hier kaneel in?", "bal": "Dit is geen gehaktbal.", "sap": "Lekker warm, dat sap.", "bio": "Is dit troebel, of is dit van u?", "rekening": "Mag ik de rekening?", "waarom": "Ik had de soep niet besteld.", "bestel": "Een gehaktbal met friet. En een glas appelsap.", "nat": "Wat krijgen we nou? Warm water?"},
	"truus": {"vang": "Blijf van mijn tas af!", "stink": "Dat ruikt naar mijn eerste man!", "goor": "Ik zei toch dat we thuis moesten eten!", "nat": "Het regent van onderen!"},
	"anja": {"vang": "Ik bel de consumentenbond!", "stink": "Wie heeft hier een ei begraven?", "nat": "Hallo! Dat was een nieuwe jas!"},
	"sanne": {"vang": "Ik ben vegan! Ik smaak nergens naar!", "stink": "Mijn neus wil naar huis!", "nat": "Mijn schoenen huilen!"},
	"naomi": {"vang": "Dit stond ook al niet in mijn agenda!", "stink": "Ik proef het. Ik proef het!", "nat": "Dit staat niet in mijn agenda!"},
	"mei": {"vang": "Zet me terug! Ik was aan het wandelen!", "stink": "Dat was een zesde versnelling.", "nat": "Zeg, ik ben geen wc!"},
	"mehmet": {"vang": "De mens is geen koopwaar!", "stink": "De wind heeft gesproken.", "nat": "Een mens is geen boom!"},
	"daan": {"vang": "Bro, ik heb zo een tandarts!", "stink": "Bro. Dat is een misdrijf.", "nat": "Bro! Serieus?"},
}
static var _s := {}; static var laatst := {}
static func st(n: String): 
	if not _s.has(n): var p := "res://assets/geluid/stem/%s.res" % n; _s[n] = load(p) if ResourceLoader.exists(p) else null
	return _s[n]
static func speel(n: String, bij: Node3D, h := 1.6, vol := 0.0, toon := 1.0) -> AudioStreamPlayer3D:
	var s = st(n)
	if s == null: return null
	var q := AudioStreamPlayer3D.new(); q.stream = s; q.unit_size = 5.5; q.max_db = 2.0; q.max_distance = 60.0; q.volume_db = vol; q.pitch_scale = toon * randf_range(.96, 1.04); q.bus = "Stemmen"; bij.add_child(q); q.position.y = h; q.finished.connect(q.queue_free); q.play(); return q
static func praat(naam: String, bij: Node3D, h: float) -> bool:
	## een willekeurige zin, niet twee keer dezelfde achter elkaar, met de tekst even boven het hoofd
	if not Z.has(naam): return false
	var i: int = randi() % (Z[naam].size() - 1); if i >= laatst.get(naam, 99): i += 1
	laatst[naam] = i; var q := speel("praat_%s_%d" % [naam, i], bij, h)
	if q == null: return false
	var l := Label3D.new(); l.text = Z[naam][i]; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.pixel_size = .0021; l.font_size = 44; l.outline_size = 14; l.width = 620; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.modulate = Color(1, .97, .88); bij.add_child(l); l.position.y = h + .50; var t := l.create_tween(); t.tween_interval(q.stream.get_length() + .8); t.tween_property(l, "modulate:a", 0.0, .4); t.parallel().tween_property(l, "outline_modulate:a", 0.0, .4); t.tween_callback(l.queue_free); return true
