# Návrh filtrov v MATLABe

Skripty sú v priečinku [matlab](../matlab/). Nastavte ho v MATLABe ako aktuálny priečinok.

| Skript | Použitie |
|---|---|
| [navrh_fir.m](../matlab/navrh_fir.m) | lowpass FIR filter (CV1, CV2, CV6) |
| [navrh_iir.m](../matlab/navrh_iir.m) | bandpass IIR filter (CV3, CV6) |
| [export_c.m](../matlab/export_c.m) | výpis vektora ako poľa v jazyku C |
| [grafy_teoria.m](../matlab/grafy_teoria.m) | obrázky a príklady z teórie k cvičeniam |

## Rovnica filtra

$$y[n] = \sum_{i=0}^{P} b_i x[n-i] - \sum_{j=1}^{Q} a_j y[n-j]$$

Platí pre $a_0 = 1$, čo funkcia `butter` zaručuje. FIR filter má len prvú sumu, IIR filter obe.

## Normovaná frekvencia

Funkcie `fir1` a `butter` používajú frekvenciu normovanú k polovici vzorkovacej frekvencie (Nyquistova frekvencia):

$$W_n = \frac{f_c}{f_s/2}, \qquad 0 < W_n < 1$$

Filter preto „nepozná“ Hz. Ak sa zmení vzorkovacia frekvencia, posunie sa aj skutočná medzná frekvencia.
Pred návrhom filtra zadaného v Hz musíte zmerať $f_s$ svojho programu.

## FIR filter

```matlab
b = fir1(N, Wn, type);
```

| Typ | `Wn` | `type` | Počet koeficientov `b` |
|---|---|---|---|
| dolný, horný priepust | číslo | `'low'`, `'high'` | N + 1 |
| pásmový priepust, pásmová zádrž | `[w1 w2]` | `'bandpass'`, `'stop'` | N + 1 |

Bez ďalšieho parametra použije `fir1` Hammingovo okno.

> [!IMPORTANT]
> Vo `fir1` je `Wn` frekvencia, pri ktorej má filter zisk približne **0,5 (−6 dB)**, nie 0,707 (−3 dB).
> Frekvencia poklesu o 3 dB je preto nižšia než `Wn`. Pri nízkom ráde filtra neplatí presne ani hodnota 0,5.
> Vždy porovnávajte meranie s priebehom z `freqz`, nie len s číslom `Wn`.

## IIR filter

```matlab
[b, a] = butter(N, Wn, type);
```

| Typ | `Wn` | `type` | Počet koeficientov `a` aj `b` |
|---|---|---|---|
| dolný, horný priepust | číslo | `'low'`, `'high'` | N + 1 |
| pásmový priepust, pásmová zádrž | `[w1 w2]` | `'bandpass'`, `'stop'` | 2N + 1 |

Medzné frekvencie filtra Butterworth sú pri poklese o 3 dB.

## Frekvenčná odozva a export

```matlab
freqz(b, 1);                % FIR
freqz(b, a);                % IIR
[H, f] = freqz(b, 1, 1024, fs);
plot(f, abs(H));            % zisk v Hz, vhodné na porovnanie s meraním

export_c('b', 'float', b);
export_c('b', 'int64_t', round(b * 1048576));
```

Výpis skopírujte z Command Window do skeču.
