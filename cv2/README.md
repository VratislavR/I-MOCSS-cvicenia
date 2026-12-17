# CV2: Implementácia FIR filtra

## Cieľ

- Implementovať FIR filter vyššieho rádu s tromi zápismi koeficientov.
- Zistiť, ako zápis koeficientov ovplyvní vzorkovaciu frekvenciu.
- Porovnať nameranú frekvenčnú odozvu s návrhom.

**Teória:** [teoria.md](teoria.md) · **Kód:** [cv2.ino](cv2.ino) · **MATLAB:** [navrh_fir.m](../matlab/navrh_fir.m) · **Zapojenie:** [docs/zapojenie.md](../docs/zapojenie.md) · **Bez kitu:** [simulátor](https://vratislavr.github.io/esp32-dsp-simulator/#cv2)

## Úlohy

### 1. Návrh filtra

V MATLABe vytvorte lowpass FIR filter:

| Parameter | Hodnota |
|---|---|
| order | 50 |
| taps | 51 |
| cutoff | 0,05 (normovaná) |
| window | hamming |

### 2. Tri zápisy koeficientov

Koeficienty vložte do premennej `b[TAPS]`. Zápis sa prepína konštantou `VARIANT`:

| `VARIANT` | Zápis | Úprava koeficientov |
|---|---|---|
| 1 | floating point | žiadna |
| 2 | fixed point, 1000000 | vynásobiť 10<sup>6</sup> a zaokrúhliť |
| 3 | fixed point, 1048576 | vynásobiť 1024<sup>2</sup> a zaokrúhliť |

Pre každý variant zmerajte vzorkovaciu frekvenciu systému a medznú frekvenciu filtra ([postup](../docs/meranie.md)).

| Variant | $T_s$ [µs] | $f_s$ [Hz] | $f_c$ nameraná [Hz] | $f_c$ z `freqz` [Hz] |
|---|---|---|---|---|
| 1 | | | | |
| 2 | | | | |
| 3 | | | | |

Porovnajte vzorkovacie frekvencie a zhodnoťte, prečo sú rozdielne.

### 3. Filter s medznou frekvenciou 150 Hz

Vyberte najvýhodnejší zápis parametrov. Na základe nameranej $f_s$ vytvorte lowpass FIR filter a implementujte ho do ESP32:

| Parameter | Hodnota |
|---|---|
| order | 50 |
| taps | 51 |
| cutoff frequency | 150 Hz |
| window | hamming |

### 4. Frekvenčná odozva

Zmerajte frekvenčnú odozvu filtra z úlohy 3, vytvorte graf a porovnajte ju s odozvou z MATLABu.

| $f$ [Hz] | $U_{pp,vst}$ [V] | $U_{pp,výst}$ [V] | $A$ | $A_{dB}$ | $A_{dB}$ z MATLABu |
|---|---|---|---|---|---|
| | | | | | |

## Výstupy do protokolu

- tabuľka z úlohy 2 a zdôvodnenie rozdielov,
- výpočet `Wn` a zdôvodnenie výberu zápisu pre úlohu 3,
- graf nameranej a navrhnutej frekvenčnej odozvy,
- priebehy signálov z osciloskopu v priepustnom pásme a pri medznej frekvencii.
