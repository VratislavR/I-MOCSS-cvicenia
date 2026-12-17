# CV6: Samostatná úloha

Použite nadobudnuté vedomosti a vyriešte nasledujúce úlohy. Vychádzajte zo svojich riešení
[CV2](../cv2/) a [CV3](../cv3/). Zmerajte kritické frekvencie a výsledok odprezentujte cvičiacemu.

**Teória a postup:** [teoria.md](teoria.md)

## Úlohy

### 1. Lowpass FIR filter

Vyberte najvýhodnejší zápis parametrov. Na základe nameraných hodnôt vytvorte lowpass FIR filter a implementujte ho do ESP32:

| Parameter | Hodnota |
|---|---|
| order | 48 |
| taps | 49 |
| cutoff frequency | 350 Hz |
| window | hamming |

### 2. Bandpass IIR filter

Vytvorte bandpass IIR filter a implementujte ho do ESP32:

| Parameter | Hodnota |
|---|---|
| order | 3 |
| taps | 7 (1 + 3 lowpass + 3 highpass) |
| passband | 1000 Hz – 2500 Hz |
| type | butterworth |

## Čo ukázať cvičiacemu

- nameranú vzorkovaciu frekvenciu a výpočet `Wn` pre oba filtre,
- funkčný filter na ESP32 so vstupom a výstupom na osciloskope,
- namerané kritické frekvencie a ich porovnanie s odozvou z MATLABu.
