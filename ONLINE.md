# Samen spelen

Twee spelers in dezelfde wijk. Een van jullie host, de ander verbindt. Er is geen aparte server nodig.

## Hosten

1. Start `./spelen.sh`, druk op `F2`, kies **Zelf hosten**. Of direct: `./spelen.sh --host`
2. Zit de ander op hetzelfde thuisnetwerk? Geef het adres dat in het menu staat (bijvoorbeeld 192.168.1.20). Klaar.
3. Zit de ander ergens anders? Stuur in je router deze poort door:
   - protocol: **UDP** (niet TCP)
   - poort buiten en binnen: **24565**
   - naar: het adres van jouw pc dat in het menu staat
4. Geef de ander je openbare IP-adres. Dat zie je in je router of op een "wat is mijn IP"-site.

Gebruik je een firewall op Debian, open dan ook daar UDP 24565. Met ufw: `sudo ufw allow 24565/udp`

## Verbinden

`F2`, IP-adres invullen, **Verbinden**. Of: `./spelen.sh --verbind=IP-adres` (andere poort: `--verbind=IP-adres:poort`)

Lukt het niet, controleer dan:
- hebben jullie allebei dezelfde versie?
- staat het doorsturen op UDP en naar de goede pc?
- soms geeft een provider je geen eigen openbaar adres (CG-NAT). Dan werkt port forwarding niet en kun je bij de provider om een openbaar IPv4-adres vragen.

Deel je IP-adres alleen met iemand die je vertrouwt, en zet het doorsturen uit als je het niet gebruikt. De verbinding is niet versleuteld en er is geen wachtwoord.

## Wat jullie delen

Wel: elkaar zien lopen en rijden, deuken en losse onderdelen, auto's die van hun plek zijn, dagdeel en regen (de host regelt die), bij elkaar in de auto stappen, de dienst in De Uitbuiter, de missies en de scenes.

Nog niet: rijdend verkeer, fietsers, buurtbewoners en slachtoffers. Die ziet ieder voor zich.

## Voor later: meer spelers

`--spelers=4` bij de host laat al meer mensen toe (maximaal 8). Dat is nog niet getest. De code staat in `scripts/nl_net.gd`; `PLEKKEN` is de standaard.
