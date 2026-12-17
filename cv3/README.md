# CV3: Implementácia IIR filtra

## Cieľ

- Implementovať IIR filter typu bandpass vo float aritmetike.
- Overiť jeho medzné frekvencie meraním a výpočtom.

**Teória:** [teoria.md](teoria.md) · **Kód:** [cv3.ino](cv3.ino) · **MATLAB:** [navrh_iir.m](../matlab/navrh_iir.m) · **Zapojenie:** [docs/zapojenie.md](../docs/zapojenie.md) · **Bez kitu:** [simulátor](https://vratislavr.github.io/esp32-dsp-simulator/#cv3)

## Úlohy

### 1. Filter s normovaným pásmom

Vytvorte bandpass IIR filter a implementujte ho do ESP32 s float aritmetikou:

| Parameter | Hodnota |
|---|---|
| order | 3 |
| taps | 7 (1 + 3 lowpass + 3 highpass) |
| passband | 0,05 – 0,10 (normované) |
| type | butterworth |

### 2. Kritické frekvencie

Zmerajte vzorkovaciu frekvenciu a obe kritické frekvencie ([postup](../docs/meranie.md#medzná-kritická-frekvencia)).
Vypočítajte, aké kritické frekvencie mal mať filter pri nameranej $f_s$.

### 3. Filter 500 Hz – 2000 Hz

Vytvorte bandpass IIR filter pre svoju nameranú $f_s$ a implementujte ho do ESP32:

| Parameter | Hodnota |
|---|---|
| order | 3 |
| taps | 7 (1 + 3 lowpass + 3 highpass) |
| passband | 500 Hz – 2000 Hz |
| type | butterworth |

### 4. Porovnanie

Zmerajte a vypočítajte kritické frekvencie a porovnajte ich s navrhnutým filtrom.

| Úloha | $f_s$ [Hz] | $f_1$ vypočítaná [Hz] | $f_1$ nameraná [Hz] | $f_2$ vypočítaná [Hz] | $f_2$ nameraná [Hz] |
|---|---|---|---|---|---|
| 1 | | | | | |
| 3 | | | | | |

## Výstupy do protokolu

- koeficienty oboch filtrov a výpočet `Wn`,
- vyplnená tabuľka a zdôvodnenie odchýlok,
- priebehy signálov z osciloskopu v strede pásma a pri oboch kritických frekvenciách.
