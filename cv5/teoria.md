# Teória k CV5: priama číslicová syntéza (DDS)

[← Zadanie CV5](README.md) · Predtým: [teória k CV4](../cv4/teoria.md)

**V skratke:** Sínus netreba stále počítať. Stačí ho raz uložiť do tabuľky a čítať ju dookola. Frekvenciu potom zmeníte tým, ako rýchlo
alebo po akých veľkých skokoch tabuľku čítate. Takto pracujú aj moderné laboratórne generátory.

## 1. Dve možnosti, ako získať sínus

| | Výpočet `sin()` | Tabuľka |
|---|---|---|
| Čo robí v každom kroku | desiatky operácií | jedno čítanie z pamäte |
| Pamäť | takmer žiadna | 1000 hodnôt typu `int16_t` = 2000 bajtov |
| Zmena tvaru signálu | nový program | iná tabuľka |

Ak výpočet trvá dlhšie než `PERIOD`, krok sa predĺži a skutočná frekvencia je nižšia než vypočítaná. Tabuľka presúva prácu z behu programu do jeho prípravy.

Existuje aj tretia cesta: nahradiť sínus krátkym polynómom, ktorý je dosť presný len pre danú úlohu. Pre 8-bitový DAC nemá zmysel počítať sínus na sedem
platných číslic, ako to robí bežná knižnica.

Tabuľka obsahuje hodnoty

$$table[i] = 127 \sin\frac{2 \pi i}{1000}, \qquad i = 0, 1, \dots, 999$$

zaokrúhlené na celé čísla. Rozsah −127 až 127 sa po pripočítaní 127 zmestí do 8 bitov DAC.

## 2. Frekvencia z tabuľky

Predstavte si tabuľku ako kruhovú dráhu s 1000 dielikmi. Pozícia na nej je **fáza** a v každom kroku sa posunie o $\Delta$ dielikov:

$$f = \Delta \frac{f_s}{N}$$

$f_s$ je počet krokov za sekundu, $N$ dĺžka tabuľky, $\Delta$ **fázový prírastok**. Frekvenciu teda možno meniť dvoma spôsobmi:

- **zmenou rýchlosti krokov** ($f_s$, u nás `PERIOD`) pri $\Delta$ = 1,
- **zmenou prírastku** $\Delta$ pri stálom $f_s$. Toto je princíp DDS (direct digital synthesis).

![Čítanie tabuľky s krokom 20 a 100](../docs/obr/cv5-krok.png)

> **Príklad:** Krok 25 µs, teda $f_s$ = 40 kHz, a tabuľka s 1000 hodnotami. Pri Δ = 1 je frekvencia 40 Hz.
> Pri Δ = 10 je to 400 Hz a na jednu periódu pripadne 100 vzoriek.

Väčší prírastok znamená vyššiu frekvenciu, ale menej vzoriek na periódu a hrubšie schody. Podľa vzorkovacej teorémy musí byť $\Delta < N/2$,
v praxi sa volí oveľa menej.

## 3. Jemné nastavenie frekvencie

S celočíselným Δ viete v príklade nastaviť len násobky 40 Hz. Skutočné generátory používajú **fázový akumulátor**: pozícia má aj desatinnú časť, napríklad v 32-bitovom
celom čísle, a tabuľka sa číta podľa jeho horných bitov. Pri $f_s$ = 40 kHz je potom najmenší krok frekvencie 40000 / 2<sup>32</sup> Hz, teda asi 9 µHz.

Pretečenie akumulátora tu neprekáža. Naopak, presne zodpovedá návratu na začiatok kruhu.

**Menšia tabuľka vďaka interpolácii.** Keď pozícia padne medzi dve hodnoty, netreba brať tú nižšiu. Môžete medzi nimi viesť úsečku:

$$y = T[i] + d \cdot (T[i+1] - T[i])$$

$i$ je celá časť pozície, $d$ jej desatinná časť.

> **Príklad:** Tabuľka má 64 hodnôt s rozkmitom ±127. Ak desatinnú časť zahodíte, chyba je až 12,4 kroku DAC. S interpoláciou najviac 0,15 kroku.
> Je teda presnejšia než tabuľka s 1000 hodnotami bez interpolácie, kde je chyba do 0,8 kroku. Cenou je jedno násobenie navyše.

## 4. Prečo výstup nie je dokonalý sínus

**Schody a obrazy.** DAC drží hodnotu do ďalšieho kroku. Vo frekvencii sa to prejaví tak, že okolo násobkov $f_s$ vzniknú **obrazy** žiadaného signálu:

![Žiadaný signál a jeho obrazy](../docs/obr/cv5-obrazy.png)

Držanie hodnoty zároveň signál zoslabuje podľa krivky $\left|\frac{\sin(\pi f / f_s)}{\pi f / f_s}\right|$. Na obrázku je $f = f_s/5$: obrazy sú výrazné a aj samotný signál je slabší o 0,58 dB.
Keď je vzoriek na periódu veľa, obrazy sú slabé a ďaleko, takže ich odstráni jednoduchý RC filter.

> **Príklad:** Pri 400 Hz a $f_s$ = 40 kHz je najbližší obraz na 39,6 kHz a je o 40 dB slabší než signál.

**Kvantovanie.** S 8 bitmi je odstup signálu od kvantizačného šumu najviac 49,9 dB ([teória k CV1](../cv1/teoria.md), časť 4).

**Nepravidelný krok.** Ak krok netrvá vždy rovnako, hrany sa chvejú. Nazýva sa to **jitter** alebo fázový šum.

## 5. Sínus bez tabuľky a bez funkcie sin()

Sínus sa dá generovať aj IIR filtrom, ktorý má póly presne **na** jednotkovej kružnici, teda na hranici stability z [CV3](../cv3/teoria.md):

$$y[n] = 2 \cos\theta \cdot y[n-1] - y[n-2], \qquad \theta = \frac{2 \pi f}{f_s}$$

Stačí jedno násobenie a jedno odčítanie na vzorku. Treba nastaviť počiatočné hodnoty, napríklad $y[0] = 0$ a $y[1] = \sin\theta$.

> **Príklad:** Pre 400 Hz pri $f_s$ = 40 kHz je 2 cos θ = 1,996053.

## Over si, či rozumieš

<details><summary>1. Tabuľka má 500 hodnôt, f<sub>s</sub> = 20 kHz, Δ = 3. Aká je frekvencia?</summary>

f = 3 · 20000 / 500 = 120 Hz.
</details>

<details><summary>2. Pri PERIOD = 1 vychádza teoreticky 1 kHz, nameriate však oveľa menej. Prečo?</summary>

Krok nemôže byť kratší než práca v ňom. Výpočet a dacWrite trvajú dlhšie než 1 µs, skutočný krok je preto dlhší.
</details>

<details><summary>3. Prečo stačí uložiť len štvrtinu periódy sínusu?</summary>

Zvyšné tri štvrtiny sú jej zrkadlové obrazy v čase alebo s opačným znamienkom. Ušetrí to pamäť za cenu niekoľkých operácií navyše.
</details>

<details><summary>4. Koľko vzoriek na periódu má signál s Δ = 40 pri tabuľke s 1000 hodnotami?</summary>

1000 / 40 = 25 vzoriek.
</details>

## Kde čítať ďalej

Na prednáškach téma *Oscilátory a funkčné generátory, DDS*. Smith, *The Scientist and Engineer's Guide to DSP*: kapitola 3, časť o prevode D/A.
Tan, *Digital Signal Processing*: časť 8.11.1 o generovaní tónu IIR filtrom. Ganssle, *The Art of Designing Embedded Systems*: časť 4.4 o rýchlych približných výpočtoch funkcií.
