extends RefCounted
## Alle nachten en alle mensen die je tegenkomt. Iedereen heeft een naam.
## Nieuwe vijand? Voeg iemand toe aan MENSEN en zet zijn id in een golf bij NACHTEN.
const MENSEN := {
	"kevin": {"naam": "Kevin", "vol": "Kevin de Wit, 28", "mesh": "kevin", "hp": 105, "snel": 2.0, "wind": .80, "lef": .75, "agr": .75, "blok": .30, "geld": 45,
		"plas": "Nee... doe normaal, man. Doe normaal...", "kots": "Gatver- hou op...", "poep": "Alsjeblieft. Niet dit.", "na1": "Ik heb een dochter-", "hulp": "...waarom doe je dit dan?", "smeek": "Genoeg. Genoeg, man... pak die telefoon en ga.", "buit": "%d euro. En een pasfoto van een meisje van een jaar of vier.", "bel": "THUIS",
		"lot": {"dood": "Zijn dochter Noor denkt dat hij in een ander land werkt.", "hulp": "Haalde die nacht het filmpje weg. Hij zei tegen niemand waarom.", "geld": "Leende geld voor een verjaardagstaart.", "gegaan": "Loopt nu altijd om.", "geslagen": "Hoort niets meer met zijn linkeroor.", "sorry": "Poetst zijn tanden elf keer per dag."}},
	"joost": {"naam": "Joost", "vol": "Joost Vermeer, 29", "mesh": "joost", "hp": 74, "snel": 2.5, "wind": .92, "lef": .25, "agr": .5, "blok": .18, "geld": 20,
		"plas": "We zaten samen in de klas, Jebbe...", "kots": "Nee nee nee-", "poep": "Waarom... waarom...", "na1": "Jebbe, alsjeblieft. We zaten samen in de klas-", "hulp": "Sorry, man. Sorry. Ik wist niet...", "smeek": "Oké, oké! Stop! Je hebt gewonnen, oké? Stop.", "buit": "%d euro. En een ov-kaart, net als die van jou.", "bel": "MAMA",
		"lot": {"dood": "Zijn moeder belt zijn nummer nog, voor de voicemail.", "hulp": "Stuurde je drie weken later een bericht. Je hebt het niet geopend.", "geld": "Liep naar huis. Vier uur.", "gegaan": "Vertelt het verhaal alsof hij wel vocht.", "geslagen": "Herkent zijn eigen straat soms niet.", "sorry": "Zegt nooit meer sorry. Tegen niemand."}},
	"dylan": {"naam": "Dylan", "vol": "Dylan Mulder, 23", "mesh": "dylan", "hp": 66, "snel": 2.8, "wind": 1.0, "lef": .2, "agr": .6, "blok": .15, "geld": 35,
		"na1": "Ik deed alleen de montage-", "smeek": "Niet mijn gezicht! Ik leef van mijn gezicht!", "bel": "ABONNEES: 214.000",
		"lot": {"dood": "Zijn laatste filmpje werd het best bekeken van allemaal.", "hulp": "Maakt nu filmpjes over planten.", "geslagen": "Kan zijn eigen ondertitels niet meer lezen."}},
	"wessel": {"naam": "Wessel", "vol": "Wessel Bos, 26", "mesh": "dylan", "stijl": {"stof": Vector3(.55, .62, 1.0), "haar": Vector3(.10, .07, .05), "stub": .3}, "hp": 82, "snel": 2.5, "wind": .95, "lef": .5, "agr": .65, "blok": .25, "geld": 30,
		"na1": "Ik kwam alleen mijn auto halen-", "bel": "LIEFJE", "lot": {"dood": "Zijn auto staat er nog. Dagkaart, verlopen.", "hulp": "Neemt sindsdien de fiets."}},
	"gert": {"naam": "Gert", "vol": "Gert Hoekstra, 41", "mesh": "gert", "stijl": {"wallen": .4}, "hp": 135, "snel": 1.75, "wind": .74, "lef": .9, "agr": .7, "blok": .28, "geld": 60,
		"na1": "Ik doe alleen mijn werk, jongen...", "hulp": "Netjes. Dat doen ze nooit.", "bel": "DE HOND (OPPAS)", "lot": {"dood": "Beveiliger. Vier euro boven minimumloon.", "hulp": "Gaf je een knik toen hij je later op straat zag.", "geslagen": "Zit thuis. De hond snapt het niet."}},
	"menno": {"naam": "Menno", "vol": "Menno Prins, 33", "mesh": "menno", "stijl": {"wallen": .4}, "hp": 98, "snel": 2.2, "wind": .88, "lef": .6, "agr": .7, "blok": .35, "geld": 55,
		"na1": "Ik heb je geld, ik heb al je geld-", "bel": "BANK", "lot": {"dood": "Had die avond voor het eerst gewonnen.", "geld": "Had die avond voor het eerst gewonnen."}},
	"stef": {"naam": "Stef", "vol": "Stef van Loon, 30", "mesh": "kevin", "stijl": {"stof": Vector3(1.6, .75, .6), "haar": Vector3(.35, .16, .07), "stub": .15}, "hp": 78, "snel": 2.7, "wind": 1.0, "lef": .4, "agr": .7, "blok": .2, "geld": 70, "na1": "Wacht, jij bent die van het filmpje-", "bel": "WERK", "lot": {"dood": "Herkende je. Dat was het laatste.", "hulp": "Vertelt iedereen dat je eigenlijk best aardig bent."}},
	"patrick": {"naam": "Patrick", "vol": "Patrick de Wit, 34", "mesh": "kevin", "stijl": {"stof": Vector3(.6, .6, .75), "haar": Vector3(.08, .06, .05), "stub": .9, "wallen": .5}, "hp": 125, "snel": 2.0, "wind": .85, "lef": 1.0, "agr": .85, "blok": .3, "geld": 25,
		"na1": "Hij was mijn broertje...", "hulp": "Dit verandert niks. ...Dit verandert niks.", "bel": "NOOR", "lot": {"dood": "Noor heeft nu niemand meer om naar te tekenen.", "hulp": "Nam zijn broer mee naar huis. Ze praten er niet over."}},
	"tim": {"naam": "Tim", "vol": "Tim Dekker, 21", "mesh": "joost", "stijl": {"stof": Vector3(.6, .8, 1.15), "haar": Vector3(.45, .30, .14), "stub": 0.0}, "hp": 70, "snel": 2.7, "wind": 1.0, "lef": .15, "agr": .5, "blok": .15, "geld": 15, "na1": "Ik wilde er alleen maar bij horen-", "smeek": "Ik ken die gasten niet eens! Alsjeblieft!", "bel": "MAMA", "lot": {"dood": "Eenentwintig. Hij wilde er alleen maar bij horen. Net als jij.", "hulp": "Wil nu maatschappelijk werker worden."}},
	"roy": {"naam": "Roy", "vol": "Roy Smits, 37", "mesh": "roy", "stijl": {"lichter": 2.1}, "hp": 112, "snel": 2.1, "wind": .9, "lef": .8, "agr": .8, "blok": .35, "geld": 40, "na1": "Doe maar. Doe dan.", "bel": "ONBEKEND NUMMER", "lot": {"dood": "Er kwam niemand om hem op te halen."}},
	"harm": {"naam": "Harm", "vol": "Harm Visser, 39", "mesh": "gert", "stijl": {"stof": Vector3(2.4, 2.6, 3.2), "stub": .15}, "hp": 130, "snel": 1.9, "wind": .85, "lef": .85, "agr": .75, "blok": .35, "geld": 80, "na1": "Hij betaalt me niet eens op tijd...", "bel": "HYPOTHEEK", "lot": {"dood": "Kreeg nog drie maanden salaris van de baas.", "hulp": "Nam ontslag. Per sms."}},
	"baas": {"naam": "Van Dongen", "vol": "Frits van Dongen, 56", "mesh": "baas", "stijl": {"wallen": .4}, "hp": 185, "snel": 2.0, "wind": .92, "lef": .8, "agr": .85, "blok": .42, "geld": 250,
		"plas": "Dit... dit komt in je dossier.", "kots": "Jebbe, hier zijn procedures voor-", "poep": "Ik was altijd eerlijk tegen je...", "na1": "Je krijgt je baan terug. Je krijgt mijn baan-", "hulp": "Waarom help je me? Ik zou jou laten liggen.", "smeek": "Stop! Wat wil je? Een vast contract? Zeg het maar!", "buit": "%d euro. En jouw personeelspas. Hij had hem bewaard.", "bel": "HR",
		"lot": {"dood": "Op kantoor stuurden ze een kaart rond. Niemand wist wat ze moesten schrijven.", "hulp": "Belde de volgende dag. Je hebt niet opgenomen. Dat voelde als winnen.", "geld": "Declareerde het.", "geslagen": "Praat nu heel langzaam. Eindelijk luistert iemand.", "gegaan": "Verhuisde naar Spanje. Kijkt daar nog steeds achterom.", "sorry": "Serveert bij de kerstborrel zelf nooit meer hapjes."}},
}
const ALG := {
	"plas": ["Nee, nee, niet doen-", "Je bent ziek, man.", "Laat me gewoon liggen..."], "kots": ["Oh god, nee-", "Het zit in mijn ogen...", "Bah- gadver-"], "poep": ["Dit gebeurt niet. Dit gebeurt niet.", "Alsjeblieft, mijn jas...", "Wat is er mis met jou?"],
	"na1": ["Wacht, wacht-"], "hulp": ["...dank je. Denk ik.", "Je bent echt gestoord, weet je dat?"], "smeek": ["Stop! Ik geef me over!", "Oké! Oké, je wint!", "Niet meer. Alsjeblieft."], "buit": ["%d euro. En een bonnetje van de bouwmarkt.", "%d euro. En een half pakje kauwgom.", "%d euro en een lootje. Geen prijs."],
	"ko": ["%s?! Shit. SHIT.", "Hij heeft %s! Hij heeft %s neer!", "%s! Sta op, man!"], "luier": ["Is dat- IS DAT POEP?!", "Het zit in mijn mond- het zit in mijn-", "Nee. Nee. Nee nee nee-"], "bel": ["MAMA", "THUIS", "SCHAT"]}
const ALG_LOT := {"buik": ["Zijn darmen zijn gespoeld en teruggelegd. Vier uur opereren. Hij mag drie maanden niets tillen.", "Een litteken van heup tot heup. Hij lacht niet meer, dat trekt.", "De chirurg vond een stuk chips tussen de lussen. Van de straat."], "mes": ["Negentien hechtingen. Hij zegt: gevallen, in glas.", "Snijwonden op beide onderarmen. Van het afweren, schreef de arts op.", "Kijkt nu altijd eerst naar iemands handen."], "vingers": ["Vier spalken. Hij typt met zijn neus. Dat was even grappig.", "Laat glazen vallen. Zegt dat het de gladde glazen zijn.", "Kan zijn jas niet zelf dichtdoen."], "keel": ["Draagt een sjaal, ook binnen.", "Zijn stem klinkt anders. Hij belt niemand meer.", "Slaapt met het licht aan."], "arm": ["Twee platen, twaalf schroeven. Zijn vingers doen het nog, behalve de pink.", "Draagt gips tot aan zijn elleboog. Iedereen vraagt ernaar. Hij zegt: gevallen.", "Schrijft nu met links."], "dood": ["Er lagen bloemen. Na een week waren ze weg.", "Zijn stoel op het werk is al vergeven."], "hulp": ["Weet nog steeds niet wat hij van je moet denken."], "geld": ["Kon die week geen boodschappen doen."], "gegaan": ["Rende door tot hij thuis was."], "geslagen": ["Heeft moeite met trappen."], "sorry": ["Eet alleen nog yoghurt."], "": ["Lag er nog tot iemand zijn hond uitliet."]}

const NACHTEN := [
	{"titel": "NACHT 1", "naam": "de steeg", "plek": 0, "golven": [["kevin", "joost"]], "pot": 0,
		"intro": ["In de steeg staan Kevin en Joost. Van vroeger, van school.\nZe hangen hier altijd. Joost filmt altijd.", "Vorige maand filmden ze je paniekaanval bij de kassa.\n214 mensen hebben het bekeken. Je zus ook.", "Je wilt alleen brood.\n\nJe buik. Je blaas. Dat licht. Die stemmen."],
		"pest": [["kevin", "Kijk nou. Hij komt terug."], ["joost", "Ga je weer huilen, Jebbe?"], ["kevin", "Vraag het nog eens. Netjes. Joost, film je?"], ["joost", "Man, zijn handen trillen helemaal."], ["kevin", "Ga naar huis, loser."], ["joost", "...Hij staat er nog steeds."]], "start": ["joost", "Wat de f- Kevin!"]},
	{"titel": "NACHT 2", "naam": "de parkeergarage", "plek": 1, "golven": [["dylan", "wessel"], ["gert"]], "pot": 30,
		"intro": ["Het filmpje heeft een vervolg.\nJouw vuist. Zijn gezicht. 41.000 weergaven.", "Dylan heeft het gemonteerd. Met muziek.\nHij wil een deel drie. Hij stuurde je een locatie."],
		"pest": [["dylan", "Daar is-ie! Ga even in het licht staan, bro."], ["wessel", "Is dit hem? Hij ziet eruit als een stagiair."], ["dylan", "Doe iets engs. Voor de intro."], ["wessel", "Hij doet niks. Hij is gewoon zielig."], ["dylan", "Zeg: ik ben een loser. Duidelijk articuleren."]], "start": ["wessel", "Dylan, dit was niet het plan!"], "tussen": ["gert", "Hé! Wat moet dat daar beneden?"]},
	{"titel": "NACHT 3", "naam": "het casino", "plek": 2, "golven": [["menno", "stef"], ["gert2", "tim"]], "pot": 60,
		"intro": ["Mensen kijken nu weg als je langsloopt.\nDat is nieuw. Dat is fijn.", "Menno van het casino zegt dat jij niet binnen mag.\n\"Losers verliezen,\" zei hij. \"Dat is slecht voor de sfeer.\""],
		"pest": [["menno", "We zijn vol."], ["stef", "Hé, jij bent toch die huilebalk?"], ["menno", "Je hebt drie seconden en geen stropdas."], ["stef", "Hij ruikt naar frituur."], ["menno", "Drie."]], "start": ["stef", "BEVEILIGING!"], "tussen": ["gert2", "Meneer. Naar buiten. Nu."]},
	{"titel": "NACHT 4", "naam": "weer de steeg", "plek": 3, "golven": [["patrick", "kevin2"], ["roy", "tim2", "dylan2"]], "pot": 80,
		"intro": ["Een briefje onder de deur, in blokletters:\nZELFDE STEEG. KOM ALLEEN.", "Je moeder heeft het gelezen.\nZe heeft het netjes teruggelegd."],
		"pest": [["patrick", "Dus jij bent hem."], ["patrick", "Weet je wat Noor vroeg? Wanneer papa's gezicht weer normaal is."], ["kevin2", "Laat maar, Pat. Hij is het niet waard."], ["patrick", "Kijk hem nou. Zo'n mannetje."]], "start": ["patrick", "EINDELIJK."], "tussen": ["roy", "Begonnen jullie zonder ons?"]},
	{"titel": "NACHT 5", "naam": "het dak", "plek": 4, "golven": [["harm", "stef2"], ["baas"]], "pot": 0,
		"intro": ["Meneer Van Dongen. Je eerste baas, en je laatste.\nHij noemde je Robert. Hij zei: \"Iedereen heeft weleens last van drukte.\"", "Hij heeft het casino gekocht. Hij staat op het dak.\nHij wil praten.", "Jij niet."],
		"pest": [["harm", "Meneer Van Dongen verwacht je."], ["harm", "Handen waar ik ze kan zien."], ["stef2", "Dat zijn die handen, Harm. Pas op."], ["harm", "Hij is een kop kleiner dan ik."]], "start": ["harm", "Meneer! Naar achteren!"], "tussen": ["baas", "Robert! Wat een verrassing. Zullen we even gaan zitten?"]},
]
static func mens(id: String, lots: Dictionary) -> Dictionary:
	## terugkerende mensen: wie dood is, wordt vervangen
	if id.begins_with("x"): return vreemde(id)
	var basis := id.rstrip("23456789"); var d: Dictionary
	if id != basis:
		if lots.get(basis, "") == "dood": basis = {"kevin": "roy", "tim": "wessel", "dylan": "stef", "stef": "menno", "gert": "harm"}.get(basis, basis)
		if lots.get(basis, "") == "dood":
			d = MENSEN["wessel"].duplicate(true); d.naam = "Iemand"; d.vol = "Iemand. Je hebt niet naar zijn naam gevraagd"; d.lot = {}; d.id = id; return d
	d = MENSEN[basis].duplicate(true); d.id = basis
	if basis == "kevin" and id != basis: d.hp = 84; d.na1 = "Alweer. Alweer jij."; d.smeek = "Ik kan dit niet nog een keer. Ik kan het niet."
	if lots.get(basis, "") in ["arm", "vingers"] and id != basis: d.gips = true; d.hp *= .85; d.na1 = "Niet mijn andere arm-"
	return d
static func zin(d: Dictionary, wat: String) -> String:
	if d.has(wat): return d[wat]
	var k: Array = ALG[wat]; return k[randi() % k.size()]
static func afloop(d: Dictionary, lot: String) -> String:
	var l: Dictionary = d.get("lot", {})
	if l.has(lot): return l[lot]
	var k: Array = ALG_LOT.get(lot, ALG_LOT[""]); return k[randi() % k.size()]

# ------------------------------------------------------------------ hoe het zover kwam
# t = tekst, p = hoe vol zijn hoofd zit, g = geluid, k = keuzes [tekst, wat er gebeurt, prikkels, buik, blaas]
const PROLOOG := [
	{"t": "Je heet Jebbe. Je bent 25.\n\nDrie weken geleden zei een vrouw met een rustige stem:\n\"Het is autisme.\"", "p": .05},
	{"t": "Je moest huilen. Niet omdat het erg was.\n\nOmdat iemand eindelijk kon uitleggen\nwaarom alles altijd zo hard binnenkwam.", "p": .05},
	{"t": "Twaalf jaar lang deed je alsof het lukte.\nSchool. Werk. Verjaardagen. Iedere dag je best.\n\nDaar ga je aan kapot.\nNiet aan wie je bent, maar aan nooit mogen stoppen.", "p": .10},
	{"t": "De wachtlijst voor hulp is veertien maanden.\nDe uitkering komt op de drieëntwintigste.\n\nVandaag is het de negende.", "p": .14, "g": "klok"},
	{"t": "DINSDAG, 04:10\n\nJe slaapt niet. De koelkast bromt. De buren lopen.\nJe moet plassen. Je bent net geweest.", "p": .25, "g": "koelkast", "k": [["Toch maar gaan", "Drie druppels. Je blaas gelooft je niet.", .03, 0, -.1], ["Blijven liggen", "Je telt tot vierhonderd. Dan ga je alsnog.", .05, 0, .1], ["Koptelefoon op", "Even is er niets. Alleen jij.", -.06, 0, .05]]},
	{"t": "WOENSDAG, 13:30\n\nBuikpijn. Voor de vierde keer naar de wc vandaag.\n\"PDS,\" zei de huisarts. \"Probeer eens wat minder stress.\"", "p": .34, "g": "gerommel0", "k": [["Een kruik op je buik", "Het helpt een beetje. Een beetje is veel.", -.04, -.12, 0], ["Toch boodschappen doen", "Halverwege de winkel moet je terug. Je mandje staat er nog.", .08, .08, .05], ["Je zus bellen", "Ze neemt niet op. Ze zit in een vergadering.", .02, 0, 0]]},
	{"t": "DONDERDAG, 03:55\n\nDe gedachte is er weer. Je kent hem sinds je dertiende.\nHij zegt dat het nooit meer anders wordt.\n\nHij liegt. Dat doet hij al twaalf jaar.\nJe belt niemand. Je lost het zelf op. Zo doe je dat altijd.", "p": .45, "g": "fluister", "k": [["Muziek op, hoofd onder de deken", "Elf keer hetzelfde nummer. De gedachte moet harder praten.\n\nNa een tijdje geeft hij het op.", -.14, 0, 0], ["Gamen tot het licht wordt", "Vier uur lang weet je precies wat je moet doen.", -.08, 0, .05], ["De lamp aandoen en wachten op de ochtend", "Om zes uur wordt het grijs. Je hebt het gehaald. Weer.", 0.0, 0, 0]]},
	{"t": "VRIJDAG, 21:40\n\nVier nachten niet geslapen. Boven een feestje. Buiten een brommer.\nBinnen de koelkast. In je buik messen. In je hoofd iedereen.\n\nHet brood is op. Je moet naar buiten.\nAlleen even naar de avondwinkel.", "p": .60, "g": "fluister"},
]
# ------------------------------------------------------------------ het houdt niet op
const VOOR := ["Mick", "Rico", "Jordy", "Sven", "Bram", "Daan", "Niels", "Ferry", "Kees", "Marco", "Thijs", "Leroy", "Wouter", "Boris", "Jeroen", "Ruud", "Danny", "Emre", "Olaf", "Teun"]
const ACHTER := ["de Boer", "Jansen", "Kuipers", "van Dam", "Postma", "Schouten", "Bakker", "Willems", "Brouwer", "de Groot", "Peters", "van Vliet", "Huisman", "Prins", "Verhoef"]
const WERK := [["Bezorger. Zijn laatste pakket ligt nog in de gang.", "Bracht je de week erna een pakket. Hij keek je niet aan."], ["Stukadoor. Het plafond bij zijn ouders is half af.", "Heeft het plafond van zijn ouders afgemaakt."], ["Voetbaltrainer van de F-jes. Ze verloren met 9-0.", "Leert de F-jes nu dat weglopen ook mag."], ["Had net een puppy.", "Noemde zijn puppy Jebbe. Je weet niet wat je daarmee moet."], ["Zijn vriendin was zwanger. Hij wist het nog niet.", "Werd vader. Hij is vaker thuis."], ["Spaarde voor een vloer.", "Kocht de vloer. Laminaat."], ["Zong. Goed zelfs.", "Zingt weer. Zachter."]]
const E_INTRO := ["Er komt geen einde aan.\nJe wacht er iedere nacht op.", "Je had gedacht dat het leeg zou worden, na de vorige.\nHet werd alleen stil. En toen weer hard.", "Je sliep twee uur. Je droomde dat je sliep.", "Je was vandaag negen keer op de wc.\nDe tiende keer bleef je zitten tot het donker was.", "Iemand op straat zei je naam.\nJe weet niet of het echt was.", "Het is niet moeilijk meer.\nDat is het moeilijke eraan."]
const E_PEST := ["Is dat hem?", "Kijk hem trillen.", "Zeg eens wat, gek.", "Ruik jij dat ook?", "Loop door, loser.", "Hij praat tegen zichzelf.", "Moet je plassen, jongen?", "Mooie bril.", "Kom dan. Kom dan!", "Wat staar je nou?"]
static func nacht(n: int, lots: Dictionary) -> Dictionary:
	if n <= NACHTEN.size(): return NACHTEN[n - 1]
	var r := RandomNumberGenerator.new(); r.seed = n * 7919; var plek := r.randi() % 5; var golven := []; var tel := 0
	for g in mini(2 + (n - 6) / 4, 4):
		var gr := []
		for i in r.randi_range(2, 3): gr.append("x%d_%d" % [n, tel]); tel += 1
		golven.append(gr)
	var pest := []; var zin_ := E_PEST.duplicate()
	for i in 5: var z: String = zin_[r.randi() % zin_.size()]; zin_.erase(z); pest.append([golven[0][i % golven[0].size()], z])
	return {"titel": "NACHT %d" % n, "naam": ["een steeg", "een parkeergarage", "een zaal", "een straat zonder stroom", "een dak"][plek], "plek": plek, "golven": golven, "pot": 20 + r.randi() % 60, "intro": [E_INTRO[(n - 6) % E_INTRO.size()]], "pest": pest, "start": [golven[0][0], "Pak hem!"], "tussen": [golven[1][0], ["Hier! Hij is hier!", "Dat is hem!", "Met z'n allen!"][r.randi() % 3]]}
static func vreemde(id: String) -> Dictionary:
	## iedere vreemde krijgt een naam, een gezicht en een leven
	var r := RandomNumberGenerator.new(); r.seed = hash(id); var n := int(id.trim_prefix("x").get_slice("_", 0)); var zwaar := r.randf(); var w: Array = WERK[r.randi() % WERK.size()]; var naam: String = VOOR[r.randi() % VOOR.size()]
	var haar := [Vector3(.07, .055, .05), Vector3(.17, .11, .065), Vector3(.45, .30, .14), Vector3(.35, .16, .07), Vector3(.62, .61, .60)]; var d := {"naam": naam, "vol": "%s %s, %d" % [naam, ACHTER[r.randi() % ACHTER.size()], r.randi_range(19, 47)], "lef": r.randf_range(.2, .9), "agr": r.randf_range(.55, .85), "blok": r.randf_range(.15, .4), "geld": r.randi_range(5, 70), "lot": {"dood": w[0], "hulp": w[1]}, "id": id}
	d.mesh = ["dylan", "joost", "kevin", "menno", "roy", "gert"][clampi(int(zwaar * 6), 0, 5)]; d.hp = lerpf(66, 128, zwaar) * minf(1.5, 1.0 + .03 * (n - 5)); d.snel = lerpf(2.8, 1.9, zwaar); d.wind = lerpf(1.0, .82, zwaar)
	d.stijl = {"stof": Vector3(r.randf_range(.5, 1.7), r.randf_range(.5, 1.7), r.randf_range(.5, 1.7)), "haar": haar[r.randi() % 5], "stub": r.randf() * .8, "wallen": r.randf() * .5, "lichter": 2.1 if d.mesh == "roy" else 1.0}; return d
