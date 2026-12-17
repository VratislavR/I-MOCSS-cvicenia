# CV5: Implementácia funkčného generátora 2

## Cieľ

- Vygenerovať harmonický signál priamym výpočtom a z tabuľky.
- Zistiť, čo obmedzuje najvyššiu frekvenciu generátora.

**Teória:** [teoria.md](teoria.md) · **Kód:** [cv5.ino](cv5.ino) · **MATLAB:** [export_c.m](../matlab/export_c.m) · **Bez kitu:** [simulátor](https://vratislavr.github.io/esp32-dsp-simulator/#cv5) · Externý generátor **odpojte**, merajte len výstup GPIO25.

Jedna perióda sínusu má 1000 krokov, teoretická frekvencia je

$$f = \frac{1}{1000 \cdot PERIOD}$$

## Úlohy

### 1. Dodaný kód

Nahrajte dodaný zdrojový kód, pozorujte vygenerovaný harmonický signál a zmerajte jeho frekvenciu.
Na základe definície `PERIOD` vypočítajte teoretickú frekvenciu generovaného signálu a porovnajte ich.

### 2. Zadané frekvencie

Upravte definíciu `PERIOD` tak, aby ste dosiahli frekvencie 10 Hz, 20 Hz a 50 Hz. Pre všetky frekvencie
vypočítajte teoretickú hodnotu a porovnajte ju s nameranou. Sledujte zmeny tvaru signálu.

### 3. Tabuľka hodnôt

Vygenerujte tabuľku 1000 výstupných hodnôt pre sínus v rozsahu 0 až 2π a vložte ich do premennej `table`.
Hodnoty musia byť celé čísla v rozsahu −127 až 127, offset pripočíta program. Na výpis použite
`export_c('table', 'int16_t', ...)`.

Zmeňte kód tak, aby sa namiesto priameho výpočtu používali hodnoty z tabuľky, a zopakujte merania z úlohy 2.

| Požadovaná $f$ | `PERIOD` [µs] | $f$ teoretická | $f$ nameraná, výpočet | $f$ nameraná, tabuľka |
|---|---|---|---|---|
| dodaný kód | 1 | | | |
| 10 Hz | | | | |
| 20 Hz | | | | |
| 50 Hz | | | | |

### Bonus

Upravte kód tak, aby ste dosiahli frekvenciu 1 kHz.

## Výstupy do protokolu

- výpočet teoretických frekvencií a vyplnená tabuľka,
- zdrojový kód generátora s tabuľkou a kód, ktorým ste tabuľku vytvorili,
- vysvetlenie rozdielu medzi výpočtom a tabuľkou,
- priebehy signálov z osciloskopu.
