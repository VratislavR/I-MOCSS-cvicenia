# Teória k CV2: návrh FIR filtra a celočíselná aritmetika

[← Zadanie CV2](README.md) · Predtým: [teória k CV1](../cv1/teoria.md)

**V skratke:** Koeficienty dolného priepustu sú kus krivky sinc, ktorej okraje utlmíme oknom. Čím viac koeficientov, tým strmší filter,
ale tým dlhší výpočet. Desatinné koeficienty vieme nahradiť celými číslami, ak ich vhodne vynásobíme.

## 1. Odkiaľ sa berú koeficienty

Ideálny dolný priepust prepustí všetko pod medznou frekvenciou a nič nad ňou. Zodpovedajú mu koeficienty v tvare funkcie **sinc**:

$$h[n] = W_n \frac{\sin(\pi W_n n)}{\pi W_n n}, \qquad h[0] = W_n$$

Problém je, že ich je nekonečne veľa. Necháme preto len 51 okolo stredu, lenže orezaním vzniknú na okrajoch ostré hrany a filter zle tlmí.
**Okno** okraje plynulo stiahne k nule. Hammingovo okno pre rád $N$ je

$$w[n] = \text{0,54} - \text{0,46} \cos\frac{2 \pi n}{N}$$

![Koeficienty a frekvenčná odozva s oknom a bez okna](../docs/obr/cv2-okno.png)

Bez okna filter potlačí nežiaduce frekvencie len asi o 21 dB, s Hammingovým oknom aspoň o 53 dB. Cena je širší prechod medzi
priepustným a nepriepustným pásmom. Presne toto robí v MATLABe `fir1(50, 0.05)`.

## 2. Aký strmý filter získam

Šírka prechodového pásma s Hammingovým oknom závisí len od rádu:

$$\Delta W \approx \frac{\text{6,6}}{N}$$

> **Príklad:** Pri ráde 50 je ΔW ≈ 0,13. Filter s $W_n$ = 0,05 má teda prechodové pásmo širšie než samotné priepustné pásmo.
> Nečakajte zvislú stenu, ale pozvoľný pokles.

## 3. Kde je vlastne medzná frekvencia

Medzná frekvencia sa zvyčajne udáva pri poklese o 3 dB, teda pri zisku 0,707. `fir1` však používa inú dohodu: pri $W_n$ je zisk približne **0,5 (−6 dB)**.

![Pokles o 3 dB je pri W = 0,038, zadané Wn = 0,05 má zisk 0,54](../docs/obr/cv2-medzna.png)

> **Príklad:** Pre `fir1(50, 0.05)` a $f_s$ = 7634 Hz zodpovedá $W_n$ frekvencii 0,05 · 3817 = 191 Hz.
> Pokles o 3 dB však nameriate už pri 0,038 · 3817 ≈ 145 Hz. **Nie je to chyba merania.**

## 4. Lineárna fáza

Koeficienty sú symetrické: prvý je rovnaký ako posledný. Vďaka tomu filter oneskorí všetky frekvencie o rovnaký čas a nezmení tvar signálu:

$$\tau = \frac{N}{2} T_s$$

> **Príklad:** Rád 50 a $T_s$ = 131 µs: oneskorenie je 25 · 131 µs = 3,3 ms. Na osciloskope ho uvidíte ako posun výstupu voči vstupu.

## 5. Ako počítať s desatinnými číslami

| Typ | Ako je uložený | ESP32 |
|---|---|---|
| `float` | 32 bitov, približne 7 platných číslic | počíta ho priamo jednotka FPU |
| `double` | 64 bitov, približne 16 platných číslic | FPU ho nevie, počíta ho program, preto je pomalý |
| `int64_t` | 64-bitové celé číslo | 32-bitový procesor ho skladá z viacerých operácií |

Mnohé lacné procesory FPU nemajú vôbec. Tam sa používa **fixed point**: koeficient vynásobíme veľkým číslom, zaokrúhlime a na konci výsledok vydelíme.
Je to ako počítať v centoch namiesto v eurách.

> **Príklad:** Stredný koeficient je 0,0535665. Po vynásobení číslom 1048576 a zaokrúhlení je to 56169.
> Späť: 56169 / 1048576 = 0,0535669. Chyba je na siedmom desatinnom mieste.

**Prečo práve 1048576?** Je to $2^{20}$. Deliť mocninou dvoch znamená posunúť bity, rovnako ako delenie číslom 1000 je v desiatkovej sústave posun čiarky.
Číslo 1000000 je pohodlné pre človeka, nie pre procesor. Ktorý z troch zápisov je na ESP32 naozaj najrýchlejší, zistíte meraním v úlohe 2.

## 6. Pretečenie a zaokrúhľovanie

V programe je vynásobená vzorka aj koeficient, preto sa delí `MUL * MUL`. Najväčší možný súčet pre `MUL` = 1048576 je asi 2,3 · 10<sup>15</sup>:

| Typ | Najväčšia hodnota | Stačí? |
|---|---|---|
| `int32_t` | 2,1 · 10<sup>9</sup> | nie, pretečie |
| `int64_t` | 9,2 · 10<sup>18</sup> | áno |

**Ako to zistiť pre ľubovoľný filter?** Najhorší prípad nastane, keď má každá vzorka najväčšiu možnú veľkosť a také znamienko, že sa všetky súčiny sčítajú:

$$|y|_{max} = |x|_{max} \sum_{i=0}^{N} |b_i|$$

> **Príklad:** Vzorky sú najviac 2048 a pre `fir1(50, 0.05)` je súčet absolútnych hodnôt 1,012. Predstavte si, že celými číslami nahradíme len koeficienty, vzorky nie.
> S násobkom 2<sup>20</sup> vyjde 2048 · 1,012 · 2<sup>20</sup> ≈ 2,17 · 10<sup>9</sup>, čo je **tesne nad** rozsahom `int32_t`. S násobkom 2<sup>19</sup> je to 1,09 · 10<sup>9</sup> a súčet sa zmestí vždy.

Pretečenie sa pri bežnom meraní nemusí ukázať, lebo takýto vstup je zriedkavý. Preto ho treba vypočítať, nie len vyskúšať.

Delenie celých čísel zahadzuje zvyšok. V našom programe sa delí po každom násobení, zvyšok sa teda stratí 51-krát na jednu vzorku.
V simulácii tým zisk v priepustnom pásme klesol z 0,978 na 0,959. Keby sa najprv všetko sčítalo a delilo až na konci, stratil by sa len raz.

Základnú operáciu filtra, *vynásob a pripočítaj*, nazývame **MAC** (multiply-accumulate). Signálové procesory ju robia v jednom takte a ich akumulátor má
bity navyše, aby súčet nepretiekol.

## Over si, či rozumieš

<details><summary>1. Chcete dvakrát užšie prechodové pásmo. Čo zmeníte a čo vás to bude stáť?</summary>

Rád filtra zdvojnásobíte. Zdvojnásobí sa počet násobení aj oneskorenie. Na našom pracovisku navyše klesne f<sub>s</sub>, takže filter treba navrhnúť znova.
</details>

<details><summary>2. Namerali ste f<sub>s</sub> = 8 kHz a chcete W<sub>n</sub> pre 400 Hz. Aké je?</summary>

W<sub>n</sub> = 400 / (8000 / 2) = 0,1.
</details>

<details><summary>3. Filter navrhnutý pre f<sub>s</sub> = 8 kHz spustíte v programe, ktorý má f<sub>s</sub> = 6 kHz. Čo sa stane s medznou frekvenciou?</summary>

Normovaná frekvencia sa nezmení, skutočná klesne v rovnakom pomere: zo 400 Hz na 400 · 6/8 = 300 Hz.
</details>

<details><summary>4. Prečo výstup zaostáva za vstupom, aj keď je procesor rýchly?</summary>

Oneskorenie N/2 vzoriek vyplýva zo samotného filtra: výstup zodpovedá stredu úseku, z ktorého sa počíta priemer.
</details>

## Kde čítať ďalej

Smith, *The Scientist and Engineer's Guide to DSP*: kapitola 16 (Windowed-Sinc Filters), 4 (DSP Software) o presnosti čísel a časti o fixed point a floating point v kapitole 28.
Tan, *Digital Signal Processing*: časť 7.3 o metóde okien, 7.8 o presnosti koeficientov a 9.4 – 9.5 o výpočte filtra v celých číslach.
Ingle, Proakis, *Digital Signal Processing using MATLAB*: kapitola 7, tabuľka 7.1 s parametrami okien.
