# Teória k CV1: vzorkovanie a prvý FIR filter

[← Zadanie CV1](README.md)

**V skratke:** Procesor nevidí spojitý signál, len jeho hodnoty v pravidelných okamihoch. Z nich počíta nové čísla
a posiela ich von ako schody. Ak sú vzorky dosť husté, o signál neprídeme. Filter je vážený priemer posledných vzoriek.

## 1. Cesta signálu

```mermaid
flowchart LR
  A[Generátor] --> B[ADC<br>napätie → číslo] --> C[Program<br>výpočet] --> D[DAC<br>číslo → napätie] --> E[Osciloskop]
```

Úplný systém má ešte dva analógové filtre: **zrkadlový** (antialiasing) pred ADC a **rekonštrukčný** za DAC, ktorý vyhladí schody.
Na našom pracovisku nie sú. Preto na výstupe vidíte schody a pred aliasingom vás nič nechráni.

## 2. Vzorkovanie

Vzorkovanie je ako film: obraz sa nesníma stále, ale v pravidelných okamihoch. Čas medzi vzorkami je
**perióda vzorkovania** $T_s$, ich počet za sekundu je **vzorkovacia frekvencia**

$$f_s = \frac{1}{T_s}$$

![Spojitý sínus, jeho vzorky a schodovitý výstup DAC](../docs/obr/cv1-vzorkovanie.png)

DAC drží hodnotu až do ďalšej vzorky. **Šírka jedného schodu je preto priamo $T_s$**, a tú meriate v úlohe 3.

> **Príklad:** Schod má šírku 131 µs. Potom $f_s$ = 1 / 131 µs ≈ 7634 Hz.

Náš program nemá pevne nastavenú $f_s$. Jeden prechod `loop()` trvá toľko, koľko trvá ADC, výpočet a DAC spolu:

$$T_s = t_{ADC} + t_{vypocet} + t_{DAC}$$

Každý riadok kódu navyše $f_s$ zníži. V praxi sa vzorkovanie riadi časovačom a prerušením, aby bolo $T_s$ stále.

## 3. Vzorkovacia teoréma a aliasing

Signál sa dá zo vzoriek obnoviť, ak je vzorkovacia frekvencia **viac než dvojnásobná** oproti najvyššej frekvencii v signáli:

$$f_s > 2 f_{max}$$

Hranica $f_s/2$ sa volá **Nyquistova frekvencia**. Vyššie frekvencie nezmiznú, ale objavia sa ako iné, nižšie. To je **aliasing** (zrkadlenie):

![Signál 9 kHz vzorkovaný frekvenciou 10 kHz dáva rovnaké vzorky ako signál 1 kHz](../docs/obr/cv1-aliasing.png)

Oba signály prechádzajú tými istými bodmi. Program ich nemá ako rozlíšiť. Poznáte to z filmu, kde sa kolesá auta točia pomaly dozadu.

Zdanlivá frekvencia je vzdialenosť od najbližšieho násobku $f_s$:

$$f_{zdanliva} = |f - k f_s|$$

> **Príklad:** $f_s$ = 7634 Hz, na vstupe je 7000 Hz. Na výstupe uvidíte |7000 − 7634| = 634 Hz.
>
> **Vyskúšajte si to** v [simulátore](https://vratislavr.github.io/esp32-dsp-simulator/#cv1), kde má CV1 bez filtra $f_s$ ≈ 9,9 kHz.
> Pri vstupe 9800 Hz sa na výstupe objaví signál s frekvenciou asi 100 Hz.

## 4. Kvantovanie a čísla v programe

ADC zaokrúhli napätie na jednu z konečného počtu hodnôt:

| | Bitov | Hodnoty | Jeden krok pri rozsahu 3,3 V |
|---|---|---|---|
| ADC | 12 | 0 – 4095 | 0,81 mV |
| DAC | 8 | 0 – 255 | 12,9 mV |

Zaokrúhlenie sa správa ako pridaný šum. Pre sínus cez celý rozsah platí pre $B$ bitov odstup signálu od kvantizačného šumu

$$SQNR = \text{6,02} B + \text{1,76} \ \text{dB}$$

To je 74,0 dB pre 12 bitov a 49,9 dB pre 8 bitov. Najslabším miestom nášho reťazca je teda DAC. Ak signál využije len 1 V z 3,3 V,
odstup klesne ešte o 20 log(3,3) = 10,4 dB.

Z toho vyplývajú tri riadky v kóde:

- `x -= 2048`: ESP32 meria len kladné napätie, sínus je preto posunutý do stredu rozsahu. Filter má počítať s hodnotami okolo nuly, posun odčítame a na konci vrátime.
- `>> 4`: z 12 bitov na 8 bitov, posun o 4 bity je delenie číslom 16.
- `if (y > 4095) y = 4095`: **saturácia**. Bez nej by číslo mimo rozsahu pretieklo a z vrcholu signálu by sa stala špička opačným smerom.

## 5. FIR filter ako vážený priemer

$$y[n] = b_0 x[n] + b_1 x[n-1] + \dots + b_P x[n-P]$$

$x[n]$ je najnovšia vzorka, $x[n-1]$ predchádzajúca. Filter vynásobí posledné vzorky váhami $b_i$ a sčíta ich. Tento výpočet sa volá **konvolúcia**.

**Prečo to filtruje?** Priemer vyhladzuje. Pomalý signál sa medzi susednými vzorkami takmer nemení a priemer ho zachová.
Rýchly signál strieda kladné a záporné hodnoty a tie sa v priemere odčítajú.

> **Príklad na papier:** Váhy sú {¼, ¼, ¼, ¼}, vstup je 4, 8, 0, 0, 0, 0.
>
> | n | Posledné 4 vzorky | y[n] |
> |---|---|---|
> | 0 | 4, 0, 0, 0 | 1 |
> | 1 | 8, 4, 0, 0 | 3 |
> | 2 | 0, 8, 4, 0 | 3 |
> | 3 | 0, 0, 8, 4 | 3 |
> | 4 | 0, 0, 0, 8 | 2 |
> | 5 | 0, 0, 0, 0 | 0 |

Po poslednej nenulovej vzorke odozva po konečnom počte krokov skončí. Odtiaľ názov **FIR** (finite impulse response, konečná impulzová charakteristika).
Ak na vstup privediete jedinú jednotku, na výstupe sa postupne objavia priamo koeficienty $b_0, b_1, \dots$

Súčet koeficientov je zisk pre jednosmerný signál. Pri dolnom priepuste má byť 1.

**Rád a počet koeficientov:** filter rádu $P$ má $P + 1$ koeficientov. Čím vyšší rád, tým strmší filter. S rádom 3 sa strmý filter
urobiť nedá, aj keď si v MATLABe zadáte nízku medznú frekvenciu. Presvedčíte sa o tom v úlohe 4.

### Na čo je dobrý obyčajný priemer

Filter s rovnakými váhami sa volá **kĺzavý priemer**. Najlepšie sa hodí na potlačenie náhodného šumu. Signál je vo všetkých vzorkách
podobný, šum je raz kladný a raz záporný, preto sa čiastočne odčíta. Ak sú chyby vzoriek navzájom nezávislé, priemer z $M$ vzoriek zmenší šum $\sqrt{M}$ ráz.

![Impulz so šumom bez filtra, s priemerom zo 4 a z 25 vzoriek](../docs/obr/cv1-priemer.png)

Oranžový je pôvodný signál, modrý je zašumený a potom filtrovaný. Viac vzoriek znamená menej šumu, ale pozvoľnejšie hrany. Niečo za niečo.

> **Príklad:** Štyri vzorky zmenšia šum na polovicu, sto vzoriek na desatinu. Ďalšie desaťnásobné zlepšenie by si vyžiadalo až 10 000 vzoriek.

Na oddelenie frekvencií sa kĺzavý priemer hodí zle. Priemer zo 4 vzoriek potlačí frekvencie $f_s/4$ a $f_s/2$ úplne, ale medzi nimi má zisk
až 0,27, teda len −11 dB. Preto v CV2 budete váhy navrhovať.

> **Trik:** Súčet netreba počítať stále odznova. Stačí pripočítať novú vzorku a odčítať tú, ktorá z priemeru vypadla. Priemer z 1000 vzoriek je potom
> rovnako rýchly ako zo 4. Počítajte v celých číslach, pri type `float` by sa zaokrúhľovacie chyby postupne hromadili.

## 6. Kruhový buffer

Filter potrebuje posledné vzorky. Jednoduchý spôsob je všetky posunúť o jedno miesto, ako ľudia v rade. Pri $N$ koeficientoch je to $N - 1$ presunov na každú vzorku.

**Kruhový buffer** nič neposúva. Nová vzorka prepíše najstaršiu a posunie sa len ukazovateľ, ako ručička na hodinách:

```
pred zápisom:  [ x[n-4]  x[n-3]  x[n-2]  x[n-1] ]    ukazovateľ → 0 (najstaršia)
po zápise:     [ x[n]    x[n-3]  x[n-2]  x[n-1] ]    ukazovateľ → 1
```

K staršej vzorke sa dostanete cestou dozadu: `(buffer_index - i + N) % N`.

> **Pozor v jazyku C:** `-1 % 4` je **−1**, nie 3. Preto sa pred operáciou `%` pripočítava `N`, inak by program čítal mimo poľa.

Signálové procesory majú kruhové adresovanie priamo v hardvéri. Na ESP32 ho počíta program a aj operácia `%` niečo stojí.

## Over si, či rozumieš

<details><summary>1. Schody majú šírku 80 µs. Akú najvyššiu frekvenciu môžete na vstup priviesť bez aliasingu?</summary>

f<sub>s</sub> = 1 / 80 µs = 12,5 kHz, frekvencia teda musí byť nižšia než 6,25 kHz.
</details>

<details><summary>2. Pri f<sub>s</sub> = 10 kHz je na vstupe 10,2 kHz. Čo uvidíte na výstupe?</summary>

Signál s frekvenciou |10,2 − 10| = 0,2 kHz = 200 Hz.
</details>

<details><summary>3. Váhy filtra sú {0,5; 0,5}. Čo urobí so signálom, ktorý strieda hodnoty +1, −1, +1, −1?</summary>

Súčet dvoch susedných vzoriek je vždy nula, signál úplne potlačí. Je to práve frekvencia f<sub>s</sub>/2.
</details>

<details><summary>4. Prečo sa po pridaní filtra zmení f<sub>s</sub>?</summary>

Výpočet filtra predĺži jeden prechod funkciou loop(), T<sub>s</sub> sa zväčší a f<sub>s</sub> klesne.
</details>

<details><summary>5. Koľko vzoriek treba spriemerovať, aby náhodný šum klesol na pätinu?</summary>

Odmocnina z M má byť 5, teda M = 25 vzoriek.
</details>

## Kde čítať ďalej

Smith, *The Scientist and Engineer's Guide to DSP*: kapitola 3 (ADC and DAC), 14 (Introduction to Digital Filters) a 15 (Moving Average Filters), [dspguide.com](http://www.dspguide.com/pdfbook.htm).
Tan, *Digital Signal Processing*: kapitola 2 o vzorkovaní, rekonštrukcii a kvantovaní s riešenými príkladmi.
Ganssle, *The Art of Programming Embedded Systems*: kapitola 10 o vyhladzovaní nameraných hodnôt.
Na prednáškach témy *Vzorkovanie, A/D a D/A subsystém* a *Implementácia FIR filtrov*.
