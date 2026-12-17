# Teória k CV3: IIR filter

[← Zadanie CV3](README.md) · Predtým: [teória k CV2](../cv2/teoria.md)

**V skratke:** IIR filter používa okrem vstupných vzoriek aj svoje vlastné predchádzajúce výstupy. Vďaka tejto spätnej väzbe stačí
niekoľko koeficientov tam, kde ich FIR potrebuje desiatky. Cenou je, že sa môže rozkmitať a je citlivý na presnosť výpočtu.

## 1. Spätná väzba

Najjednoduchší IIR filter má dve násobenia:

$$y[n] = \text{0,1} \cdot x[n] + \text{0,9} \cdot y[n-1]$$

Nový výstup je z 90 % starý výstup a z 10 % nová vzorka. Hodnota sa mení pomaly, filter teda vyhladzuje. Pripomína to hrniec s vodou,
ktorého teplota sleduje horák s oneskorením.

> **Príklad:** Na vstup príde jediná jednotka a potom samé nuly. Výstup je 0,1; 0,09; 0,081; 0,0729; …
> Stále klesá, ale matematicky nikdy nedosiahne nulu. Odtiaľ názov **IIR** (infinite impulse response, nekonečná impulzová charakteristika).

Všeobecne:

$$y[n] = \sum_{i=0}^{P} b_i x[n-i] - \sum_{j=1}^{Q} a_j y[n-j]$$

> **Pozor na znamienko.** MATLAB vracia koeficienty `a` pre rovnicu, v ktorej sa spätná väzba **odčítava**. V niektorých knihách, na schémach
> aj na prednáškach nájdete tvar so znamienkom plus, tam majú koeficienty $a_j$ opačné znamienko. Smith má navyše **vymenené písmená**: `a` píše
> pri vstupe a `b` pri spätnej väzbe. Ak si to pomýlite, filter sa takmer isto rozkmitá.

### Číslicový RC článok

Filter s jedným koeficientom v spätnej väzbe sa správa ako RC dolný priepust. Číslo pri $y[n-1]$ určuje, ako pomaly sa „kondenzátor“ nabíja:

$$y[n] = (1 - p) \cdot x[n] + p \cdot y[n-1], \qquad p = e^{-2 \pi f_c / f_s}$$

$f_c$ je medzná frekvencia pre pokles o 3 dB. Vzorec je približný a platí dobre, kým je $f_c$ oveľa menšia než $f_s$.

> **Príklad:** Filter zo začiatku má $p$ = 0,9. Pri $f_s$ = 8 kHz je jeho medzná frekvencia −ln(0,9) / 2π · 8000 ≈ 134 Hz.
> Ak chcete 50 Hz, vyjde $p$ = 0,9615 a rovnica je y[n] = 0,0385·x[n] + 0,9615·y[n−1].

Sú to dve násobenia na vzorku a stačí jedna uložená hodnota. Na vyhladenie údajov zo snímača to často úplne postačí. Strmý filter z toho ale nebude.

## 2. FIR alebo IIR

| | FIR | IIR |
|---|---|---|
| Koeficientov na strmý filter | veľa (desiatky až stovky) | málo |
| Stabilita | vždy stabilný | treba overiť |
| Fáza | môže byť lineárna, tvar signálu sa zachová | nelineárna, rôzne frekvencie sa oneskoria rôzne |
| Citlivosť na zaokrúhlenie koeficientov | malá | veľká |
| Použitie | keď záleží na tvare signálu | keď záleží na rýchlosti a pamäti |

### Čo znamená „zachová tvar signálu“

Na obrázku prechádza ten istý impulz dvoma filtrami s rovnakou medznou frekvenciou:

![Impulz za FIR filtrom má symetrické hrany, za IIR filtrom nesymetrické](../docs/obr/cv3-hrany.png)

- **FIR s lineárnou fázou:** nábežná a dobežná hrana sú zrkadlovo rovnaké.
- **IIR:** hrany sa líšia, zvlnenie je vždy až za nimi.

Ani symetrický filter nie je bez chyby. Keď jeho oneskorenie odpočítate, zvlnenie sa objaví aj **pred** hranou, teda skôr, než sa niečo stalo.
Seizmológom to komplikuje určenie presného začiatku otrasu. Ktorý filter je lepší, preto závisí od toho, čo chcete zo signálu zistiť.

## 3. Prenosová funkcia, póly a nuly

Označme oneskorenie o jednu vzorku ako $z^{-1}$. Rovnicu filtra potom prepíšeme na **prenosovú (systémovú) funkciu**, podiel dvoch mnohočlenov:

$$H(z) = \frac{b_0 + b_1 z^{-1} + \dots + b_P z^{-P}}{1 + a_1 z^{-1} + \dots + a_Q z^{-Q}}$$

- **Nuly** sú korene čitateľa. V ich blízkosti je zisk malý.
- **Póly** sú korene menovateľa. V ich blízkosti je zisk veľký.

Predstavte si gumenú plachtu: pól ju zospodu podopiera ako tyč, nula ju pribije k zemi. Frekvencia je miesto na **jednotkovej kružnici**:
vpravo (z = 1) je 0 Hz, vľavo (z = −1) je $f_s/2$. Výška plachty nad kružnicou je zisk filtra.

![Póly a nuly bandpass filtra a jeho frekvenčná odozva](../docs/obr/cv3-poly.png)

Bandpass na obrázku má nuly v bodoch 1 a −1, preto neprepustí jednosmernú zložku ani $f_s/2$. Póly sú pri frekvenciách, ktoré má prepúšťať.

## 4. Stabilita

![Odozva na jednotkový impulz pre pól 0,8, 1 a 1,1](../docs/obr/cv3-stabilita.png)

> **Filter je stabilný, ak všetky póly ležia vnútri jednotkovej kružnice**, teda $|p| < 1$.

Pri každom kroku sa príspevok pólu vynásobí jeho veľkosťou. Číslo menšie než 1 sa postupne stratí, väčšie narastie do obrovských hodnôt.
V MATLABe to overíte príkazom `max(abs(roots(a)))`. FIR filter nemá menovateľ, preto je stabilný vždy.

## 5. Butterworthov filter a bilineárna transformácia

IIR filtre sa zvyčajne odvodzujú z analógových. Funkcia `butter` urobí tri kroky:

1. prepočíta zadané frekvencie na analógové,
2. navrhne analógový Butterworthov filter, ktorý má v priepustnom pásme čo najplochejší priebeh a na medznej frekvencii zisk 0,707 (−3 dB),
3. prevedie ho na číslicový **bilineárnou transformáciou**.

Tretí krok stlačí celú nekonečnú analógovú os do rozsahu 0 až $f_s/2$, preto sa frekvencie musia vopred predskresliť:

$$f_{analog} = \frac{f_s}{\pi} \tan\frac{\pi f}{f_s}$$

> **Príklad:** Pri $f_s$ = 8 kHz zodpovedá frekvencii 1 kHz analógových 1055 Hz, ale frekvencii 3 kHz až 6148 Hz.
> `butter` to robí za vás, medzné frekvencie preto sedia presne.

**Prečo 7 koeficientov pri ráde 3?** Pásmový priepust vzniká spojením dolného a horného priepustu. Každý je 3. rádu, výsledok je teda rádu 6 a má 6 + 1 koeficientov.

## 6. Presnosť výpočtu

Póly úzkeho pásma pri nízkych frekvenciách ležia tesne pri kružnici. Filter z úlohy 1 má najväčší pól s veľkosťou 0,973.
Nepatrná zmena koeficientu posunie pól a s ním aj frekvenčnú odozvu:

| Výpočet filtra `butter(3, [0.05 0.1])` | Zisk na dolnej hrane W = 0,05 |
|---|---|
| presné koeficienty (`double`) | 0,707 |
| koeficienty typu `float`, priama štruktúra | 0,665 |
| koeficienty typu `float`, kaskáda sekcií 2. rádu | 0,707 |

Preto sa filtre vyššieho rádu v praxi nerealizujú jednou dlhou rovnicou, ale ako **kaskáda sekcií 2. rádu** (SOS, second-order sections):
výstup jednej malej sekcie je vstupom ďalšej. V MATLABe ich získate príkazom `[sos, g] = tf2sos(b, a)`.

## Over si, či rozumieš

<details><summary>1. Filter má rovnicu y[n] = x[n] + 1,05·y[n−1]. Je stabilný?</summary>

Nie. Pól je 1,05, leží mimo jednotkovej kružnice a výstup neobmedzene rastie. V programe ho zastaví len saturácia alebo pretečenie.
</details>

<details><summary>2. MATLAB vypísal a = {1; −0,9} a b = {0,1}. Napíšte rovnicu filtra.</summary>

y[n] = 0,1·x[n] − (−0,9)·y[n−1] = 0,1·x[n] + 0,9·y[n−1]. Je to filter z prvej časti.
</details>

<details><summary>3. Koľko koeficientov b má pásmový priepust 2. rádu z funkcie butter?</summary>

2 · 2 + 1 = 5.
</details>

<details><summary>4. Prečo filter na výstupe nemá jednosmernú zložku a my napriek tomu vidíme priebeh okolo 1,65 V?</summary>

Pásmový priepust jednosmernú zložku potlačí. Offset pripočíta až program príkazom y += 2048.
</details>

<details><summary>5. Akú medznú frekvenciu má filter y[n] = 0,2·x[n] + 0,8·y[n−1] pri f<sub>s</sub> = 10 kHz?</summary>

f<sub>c</sub> ≈ −ln(0,8) / 2π · 10 000 ≈ 355 Hz.
</details>

## Kde čítať ďalej

Smith, *The Scientist and Engineer's Guide to DSP*: kapitola 19 (Recursive Filters).
Tan, *Digital Signal Processing*: časť 6.3 o póloch, nulách a stabilite, 8.2 – 8.3 o bilineárnej transformácii a Butterworthovom filtri, 8.10 o presnosti koeficientov.
Scherbaum, *Of Poles and Zeros*: názorný výklad pólov a núl na seizmických signáloch, kapitola 8 o zvlnení pred hranou. Na prednáškach téma *IIR číslicové filtre*.
