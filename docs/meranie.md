# Meranie

## Vzorkovacia frekvencia

Program vzorkuje tak rýchlo, ako stihne prejsť funkciu `loop()`. Perióda vzorkovania je súčet času ADC,
výpočtu a DAC, preto sa s každou zmenou kódu mení.

1. Nastavte vstup na sínus s frekvenciou niekoľko sto Hz.
2. Na výstupe (CH2) zmenšite časovú základňu, až uvidíte jednotlivé schody.
3. Kurzormi zmerajte čas viacerých schodov a vydeľte ho ich počtom. Dostanete $T_s$.
4. Vypočítajte $f_s = 1/T_s$.

Merajte tam, kde sa signál mení najrýchlejšie (v strede rozkmitu). Pri vrchole môže mať niekoľko vzoriek
po prevode na 8 bitov rovnakú hodnotu a schody splynú.

## Zisk

$$A = \frac{U_{pp,výst}}{U_{pp,vst}}, \qquad A_{dB} = 20 \log_{10} A$$

Merajte striedavé rozkmity (V<sub>pp</sub>), offset sa do zisku nepočíta. ADC a DAC nemajú presne rovnaký rozsah,
preto zisk vzťahujte na hodnotu v priepustnom pásme:

| Zisk oproti priepustnému pásmu | dB |
|---|---|
| 1 | 0 |
| 0,707 | −3 |
| 0,5 | −6 |
| 0,1 | −20 |

## Medzná (kritická) frekvencia

1. V priepustnom pásme zmerajte rozkmit výstupu $U_{pp,0}$. Pri dolnom priepuste pri nízkej frekvencii,
   pri pásmovom priepuste tam, kde je výstup najväčší.
2. Vypočítajte $U_{pp,0}/\sqrt{2}$.
3. Meňte frekvenciu generátora, kým výstup neklesne na túto hodnotu. Rozkmit vstupu nemeňte.

Pásmový priepust má dve medzné frekvencie, dolnú a hornú.

## Frekvenčná odozva

Zmerajte aspoň 10 bodov, hustejšie v okolí medznej frekvencie. Nameraný zisk vyneste do jedného grafu
s priebehom z `freqz`. Merajte len do $f_s/2$, vyššie frekvencie sa prejavia ako aliasing.
