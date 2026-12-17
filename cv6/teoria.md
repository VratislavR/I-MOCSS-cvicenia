# Teória k CV6: od zadania k odmeranému filtru

[← Zadanie CV6](README.md)

**V skratke:** Návrh filtra je kruh: zmeraj $f_s$, navrhni, nahraj, zmeraj znova. Tu je postup, ktorý spája všetko z CV1 až CV3.

## 1. Postup

```mermaid
flowchart LR
  A[Program so správnym<br>počtom koeficientov] --> B[Zmeraj f<sub>s</sub>] --> C[Vypočítaj W<sub>n</sub>] --> D[Navrhni filter<br>a pozri freqz] --> E[Nahraj koeficienty] --> F[Zmeraj f<sub>s</sub><br>a medzné frekvencie]
  F -->|f<sub>s</sub> sa zmenila| C
```

$f_s$ závisí od počtu koeficientov a ich typu, **nie od ich hodnôt**. Preto ju môžete odmerať ešte pred návrhom s ľubovoľnými koeficientmi
v poli správnej dĺžky.

Pred návrhom skontrolujte, či sa zadanie vôbec dá splniť: všetky zadané frekvencie musia byť menšie než $f_s/2$.

## 2. Vzorový príklad

Zadanie: dolný priepust FIR, rád 40, medzná frekvencia 500 Hz. Nameraná $f_s$ je 8000 Hz.

1. $W_n$ = 500 / (8000 / 2) = 0,125.
2. `b = fir1(40, 0.125);`
3. Kontrola vo `freqz`: pri 500 Hz je zisk 0,500, teda −6 dB. Pokles o 3 dB je už pri 420 Hz.
4. Šírka prechodu je 6,6 / 40 = 0,165, čo zodpovedá 660 Hz. Pokles je teda pozvoľný.

Nameraných 420 Hz je v poriadku, presne to predpovedá návrh. Ak zadanie vyžaduje **pokles o 3 dB práve pri 500 Hz**, treba filter navrhnúť
na vyššiu frekvenciu, v tomto prípade na 580 Hz. Do protokolu napíšte, ktorú dohodu ste použili.

Pri filtri `butter` tento problém nie je, zadané frekvencie sú priamo body s poklesom o 3 dB.

## 3. Ktorý filter zvoliť

```mermaid
flowchart TD
  A{Záleží na tvare signálu?} -->|áno| B[FIR, lineárna fáza]
  A -->|nie| C{Je málo času na výpočet?}
  C -->|nie| B
  C -->|áno| D[IIR, over stabilitu a presnosť]
```

Napríklad pri EKG lekár hodnotí tvar krivky, preto sa hodí FIR. Pri ekvalizéri zvuku obvykle postačí IIR.

## 4. Keď to nefunguje

| Čo vidíte | Pravdepodobná príčina |
|---|---|
| Rovná čiara okolo 1,65 V | chýbajú koeficienty, alebo je vstup mimo priepustného pásma |
| Výstup skáče medzi 0 a 3,3 V | nestabilný IIR filter, často zlé znamienko alebo vymenené `a` a `b` |
| Medzné frekvencie sú posunuté v rovnakom pomere | návrh s nesprávnou $f_s$ |
| Orezané vrcholy | priveľký rozkmit alebo nesprávny offset |
| Vysoká frekvencia na vstupe, nízka na výstupe | aliasing, vstup je nad $f_s/2$ |
| Výstup má správny tvar, ale je posunutý v čase | v poriadku, oneskorenie filtra |
| `too many initializers` pri preklade | koeficientov je viac než `TAPS` |

## 5. Čo by ste mali vedieť vysvetliť

- Prečo treba poznať $f_s$ skôr, než navrhnete filter?
- Prečo má FIR filter na zadanej frekvencii menší zisk, než ste čakali?
- Prečo bandpass 3. rádu má 7 koeficientov?
- Prečo ste zvolili práve tento zápis koeficientov?
- Ktorý z dvoch filtrov je strmší a ktorý potrebuje viac násobení na vzorku?

<details><summary>Pomôcka k poslednej otázke</summary>

Spočítajte násobenia: FIR má jedno na každý koeficient b. IIR má násobenia pre b aj pre a (okrem a₀ = 1). Strmosť porovnajte v jednom grafe z freqz.
</details>
