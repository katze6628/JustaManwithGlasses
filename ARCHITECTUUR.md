# Hoe de code beter in elkaar kan zitten

Gemeten op 29 december 2026: 67 bestanden, ruim 12.000 regels, 1,2 miljoen tekens. Dit plan verandert niets aan wat de speler ziet. Het zorgt dat er minder bugs ontstaan en dat ze makkelijker te vinden zijn.

**Werkwijze:** nooit alles tegelijk. Elke stap is klein, wordt vergeleken met de vorige versie en gaat pas door als alle tests slagen.

## Waar de bugs vandaan komen

| Bug | Echte oorzaak |
|---|---|
| Iemand verdwijnt na het plassen | De film en de buurt hadden allebei een eigen versie van dezelfde persoon |
| Iemand die je uit de auto trekt, kun je niet aanvallen | Na het opstaan stond hij niet in de lijst met mensen op straat. Hij was alleen een plaatje |
| Mensen lopen door je auto | Elk onderdeel had zijn eigen manier om iemand te laten lopen |
| Haperen bij hard rijden | Vier onderdelen laadden tegelijk, en wisten niets van elkaar |

Drie van de vier hebben dezelfde kern: **niet duidelijk wie de baas is over een persoon.**

## Al gedaan in 0.19.2

- Eén gedeelde tijdspot voor alles wat inlaadt (`nl_haper.gd`)
- Eén functie waarmee mensen lopen (`stap` in `nl_buurt.gd`): muren, auto's en sloten op één plek
- Een zoekraster voor botsingen, dus niet meer elk obstakel van de straat nalopen (`_vlakbij` in `nl_wereld.gd`)

## Al gedaan in 0.20.0

- Eén manier om iemand een taak te geven: `deel.stuurt` zegt wie hem bestuurt en `loop()` in `nl_ambulance.gd` brengt hem ergens heen, om alles heen. De ambulance, de bezorger en de orgelman gebruiken hetzelfde
- Eén manier om een busje ergens heen te laten rijden: `stuur_wagen()` in `nl_ambulance.gd`
- Een zoeker die een weg om heggen en huizen vindt (`nl_zoekpad.gd`), met een vast tijdbudget per beeld
- Wie klem staat wordt niet meer dwars door iets heen geduwd (`duw_veilig` in `nl_wereld.gd`)
- Nieuwe onderdelen staan elk in een eigen bestand en hebben een eigen test

## De volgende stappen, in deze volgorde

1. **Eén eigenaar per persoon.** Nu is er een losse zak met ruim dertig gegevens (`deel`) waar tien bestanden in schrijven. Dat wordt een vaste toestand: loopt, vlucht, vecht, wordt vastgehouden, speelt in een film, ligt, staat op. Eén functie draagt iemand over. Een test controleert elk beeld dat niemand dubbel bestaat of verdwijnt.
2. **Eén plek waar iemand van vorm verandert.** Lopend, fietsend, liggend en in een film zijn nu verschillende soorten. Het omzetten gebeurt op zeven plekken. Dat wordt er één, zodat naam, kleren en wonden altijd meegaan.
3. **Melden in plaats van rechtstreeks aanroepen.** Geweld, schuld, roddels, krant en letsel roepen elkaar nu direct aan. Straks meldt het ene onderdeel wat er gebeurde en luistert de rest. Dan kan een onderdeel stuk zijn zonder de rest mee te trekken.
4. **Grote bestanden opdelen.** `fighter.gd` (1375 regels), `nl_wereld.gd` en `nl_buurt.gd`. Er zijn 244 regels van meer dan 400 tekens: die worden leesbaar gemaakt zodra we er toch moeten zijn.
5. **Vaste soorten voor gegevens** in de code die elk beeld draait. Dat vangt fouten eerder en is sneller.
6. **Opslag met een versienummer**, zodat een oude opslag altijd blijft werken.

## Wat we niet doen

- Niet overstappen op Unreal
- Niet alles herschrijven. Wat werkt en getest is, blijft staan
