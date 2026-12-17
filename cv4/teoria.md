# Teória k CV4: generovanie signálu v presnom čase

[← Zadanie CV4](README.md)

**V skratke:** Generátor je program, ktorý v pravidelných krokoch posiela čísla do DAC. Frekvenciu určujú len dve veci: ako dlho trvá jeden krok
a koľko krokov má jedna perióda.

## 1. Čas kroku a počet krokov

$$f = \frac{1}{N \cdot T_{krok}}$$

$N$ je počet krokov na periódu, $T_{krok}$ čas jedného kroku. Je to ako bežec na dráhe: čas na kolo závisí od počtu krokov a od ich trvania.

> **Príklad:** Štvorcový signál 250 Hz pri kroku 100 µs. Perióda je 1 / 250 Hz = 4 ms, teda 40 krokov: 20 krokov hodnota 255 a 20 krokov hodnota 0.

Štvorec potrebuje aspoň dva kroky na periódu. Pri kroku 100 µs je preto najvyššia možná frekvencia 1 / 200 µs = 5 kHz. Kto chce viac, musí krok skrátiť.

## 2. Ako program čaká

```cpp
while (next > micros());      // čakaj, kým nepríde čas ďalšieho kroku
next = micros() + PERIOD;     // naplánuj ďalší
```

Program sa pozerá na hodiny `micros()` a čaká. Na tomto spôsobe sú dôležité dve veci:

- **Krok je vždy o niečo dlhší než `PERIOD`.** Medzi koncom čakania a novým plánom uplynie trochu času a ten sa pri každom kroku pridá.
- **Krok nemôže byť kratší než práca v ňom.** Ak výpočet a `dacWrite` trvajú 12 µs, nastavenie `PERIOD` na 5 µs nič nezrýchli.

> **Príklad:** `PERIOD` je 100 µs, krok v skutočnosti trvá 102 µs. Signál so 40 krokmi má frekvenciu 245 Hz namiesto 250 Hz, teda o 2 % menej.
> Preto zadanie hovorí, aby ste `PERIOD` upravili podľa merania.

Čakanie v slučke je najjednoduchší z troch bežných spôsobov:

| Spôsob | Kto stráži čas | Čo robí procesor medzitým | Presnosť kroku |
|---|---|---|---|
| čakanie v slučke (naše cvičenie) | program | nič užitočné, len sa pýta na čas | závisí od zvyšku programu |
| prerušenie od časovača | hardvérový časovač | iný program, pri prerušení odskočí | dobrá, kolíše len o čas reakcie |
| časovač a DMA | hardvér | iný program, pripravuje ďalší blok údajov | najlepšia |

Je to ako čakanie na návštevu. Môžete stáť pri dverách, alebo si dať zvonček. **DMA** (direct memory access) je pomocník, ktorý dvere otvorí za vás:
presúva údaje medzi pamäťou a perifériou bez procesora.

Obsluha prerušenia má byť krátka. Ak trvá dlhšie než perióda časovača, ďalší krok sa nestihne a frekvencia opäť nesedí.

Ako osciloskopom zmerať, koľko čas výpočtu naozaj trvá, je v návode [Meranie](../docs/meranie.md#ako-dlho-trvá-kus-programu).

## 3. Píla a trojuholník

Píla je počítadlo: v každom kroku pridá rovnaký prírastok a po dosiahnutí maxima začne znova. DAC má 8 bitov, teda 256 úrovní.
Ak použijete všetky s prírastkom 1, má perióda 256 krokov. Trojuholník ide nahor aj nadol, krokov má preto pri rovnakom prírastku približne dvojnásobok.

> **Príklad:** Píla 40 Hz s 256 krokmi potrebuje krok 1 / (40 · 256) = 97,66 µs. `PERIOD` je celé číslo, zvolíme 98 µs a dostaneme 39,86 Hz, odchýlka je −0,35 %.

Ak je krok príliš krátky, pridajte väčší prírastok, napríklad 4. Krokov bude štyrikrát menej, ale schody na výstupe budú štyrikrát vyššie.
Je to voľba medzi **rýchlosťou a hladkosťou** signálu.

## 4. Z čoho sa skladá štvorec

Každý periodický signál sa dá zložiť zo sínusov: zo základnej frekvencie a jej násobkov, **harmonických zložiek**.

![Harmonické zložky štvorca, píly a trojuholníka](../docs/obr/cv4-spektrum.png)

| Signál | Ktoré harmonické obsahuje | Ako klesajú |
|---|---|---|
| štvorec | len nepárne (1, 3, 5, …) | 1/k |
| píla | všetky (1, 2, 3, …) | 1/k |
| trojuholník | len nepárne | 1/k² |

Ostré hrany potrebujú vysoké frekvencie. Trojuholník žiadne skoky nemá, preto jeho zložky klesajú oveľa rýchlejšie a najviac sa podobá na sínus.
Súvisí to s filtrami: keby ste štvorec pustili cez dolný priepust, ktorý prepustí len prvú harmonickú, ostal by z neho sínus.

## Over si, či rozumieš

<details><summary>1. Krok trvá 50 µs a signál má mať 400 Hz. Koľko krokov má perióda?</summary>

Perióda je 2,5 ms, čo je 2500 / 50 = 50 krokov.
</details>

<details><summary>2. Namerali ste 490 Hz namiesto 500 Hz. Treba PERIOD zväčšiť alebo zmenšiť?</summary>

Frekvencia je nízka, perióda teda príliš dlhá. PERIOD treba zmenšiť, približne o 2 %.
</details>

<details><summary>3. Štvorcový signál má 1 kHz. Aké sú frekvencie jeho prvých troch zložiek a pomer ich amplitúd?</summary>

1 kHz, 3 kHz a 5 kHz v pomere 1 : 1/3 : 1/5.
</details>

## Kde čítať ďalej

Smith, *The Scientist and Engineer's Guide to DSP*: kapitola 3 (ADC and DAC).
Ganssle, *The Art of Designing Embedded Systems*: kapitola 4 (Real Time) o prerušeniach a meraní času.
Gbati, *Bare-Metal Embedded C Programming*: kapitoly 9 (časovače) a 17 (DMA), príklady sú pre procesory Arm. Na prednáškach téma *Oscilátory a funkčné generátory*.
