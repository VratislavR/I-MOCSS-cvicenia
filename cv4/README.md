# CV4: Implementácia funkčného generátora 1

## Cieľ

- Vygenerovať na ESP32 štvorcový a pílový signál so zadanou frekvenciou.
- Pochopiť vzťah medzi periódou kroku, počtom krokov a frekvenciou signálu.

**Teória:** [teoria.md](teoria.md) · **Kód:** [cv4.ino](cv4.ino) · **Bez kitu:** [simulátor](https://vratislavr.github.io/esp32-dsp-simulator/#cv4) · Externý generátor **odpojte**, merajte len výstup GPIO25.

Funkcia `loop()` je nastavená tak, aby sa periodicky opakovala vždy po minimálne 100 µs (konštanta `PERIOD`).
Pri $N$ krokoch na jednu periódu signálu platí

$$f = \frac{1}{N \cdot T_{krok}}, \qquad T_{krok} \approx PERIOD$$

DAC má 8 bitov, výstupná hodnota `y` je preto v rozsahu 0 – 255.

## Úlohy

### 1. Štvorcový signál

Doplňte časť *Generátor* tak, aby ste vygenerovali štvorcový signál s frekvenciou:

1. 100 Hz
2. 500 Hz
3. 1 kHz
4. 10 kHz

Implementáciu overte osciloskopom. V prípade odchýlky upravte definíciu `PERIOD`, aby ste dosiahli požadovanú periódu.

| Požadovaná $f$ | `PERIOD` [µs] | Krokov na periódu | $f$ vypočítaná | $f$ nameraná |
|---|---|---|---|---|
| 100 Hz | | | | |
| 500 Hz | | | | |
| 1 kHz | | | | |
| 10 kHz | | | | |

### 2. Pílové signály

Zmeňte funkciu generátora tak, aby generovala tieto signály s frekvenciou 50 Hz:

![Tri priebehy: 1. píla nahor, 2. píla nadol, 3. trojuholník](signaly.svg)

Implementáciu overte.

## Výstupy do protokolu

- zdrojový kód premenných a generátora pre každý signál,
- vyplnená tabuľka z úlohy 1 a vysvetlenie, prečo bolo treba `PERIOD` upraviť,
- priebehy všetkých signálov z osciloskopu.
