# Samen spelen

Twee spelers in dezelfde wijk. Een van jullie host, de ander verbindt. Er is geen aparte server nodig.

## Met een kamercode

1. De een drukt op `F2` en kiest **Kamer maken**. Er verschijnt een code, bijvoorbeeld `K7RT-M2QX`.
2. De ander drukt op `F2`, vult de code in en kiest **Meedoen**.

Je hoeft geen IP-adres op te zoeken en meestal ook geen poort open te zetten. Jullie hebben wel allebei dezelfde versie nodig.

### Hoe werkt dat?

- Het spel vraagt aan een STUN-server (Google en Cloudflare) hoe je adres er van buiten uitziet.
- Via een openbare MQTT-berichtendienst (EMQX, HiveMQ of Mosquitto) wisselen de spellen hun adressen uit, versleuteld met de kamercode.
- Daarna sturen ze tegelijk pakketjes naar elkaar. De routers laten het verkeer dan door, en jullie spelen rechtstreeks met elkaar.
- De host vraagt zijn router ook om UDP-poort 24565 open te zetten (UPnP). Die gaat weer dicht als je stopt.

### Lukt het niet?

- Laat de ander eens de kamer maken.
- Gebruik thuisinternet. Een mobiele hotspot of een bedrijfsnetwerk is vaak te streng.
- Controleer de firewall. Op Debian met ufw: `sudo ufw allow 24565/udp`
- Lukt het dan nog niet, installeer dan allebei [Tailscale](https://tailscale.com/download) en verbind via **Geavanceerd** met het Tailscale-adres van de host.

## Met een IP-adres

Dit staat in het menu onder **Geavanceerd**. De host kiest **Zelf hosten** en de ander vult het IP-adres in. Op een thuisnetwerk is dat het adres dat in het menu staat. Over internet moet de host in zijn router UDP-poort 24565 doorsturen naar zijn pc.

Vanaf de opdrachtregel: `./spelen.sh --kamer`, `./spelen.sh --meedoen=CODE`, `./spelen.sh --host` of `./spelen.sh --verbind=IP-adres`

## Veiligheid

Wie met je meespeelt, kan je IP-adres zien. Deel de code dus alleen met iemand die je vertrouwt. Het spelverkeer zelf is niet versleuteld.

## Wat jullie delen

Wel: elkaar zien lopen en rijden, deuken en losse onderdelen, auto's die van hun plek zijn, dagdeel en regen (de host regelt die), bij elkaar in de auto stappen, de dienst in De Uitbuiter, de missies en de scenes.

Ook wel: voorbijgangers, fietsers en slachtoffers. Iedereen hoort bij een van jullie, en wie iets met hem doet, neemt hem over.

Nog niet: rijdend verkeer. Die auto's ziet ieder voor zich.

## Voor later: meer spelers

`--spelers=4` bij de host laat al meer mensen toe (maximaal 8). Dat is nog niet getest. De code staat in `scripts/nl_net.gd`; `PLEKKEN` is de standaard.
