# Testovanie bez ESP32

Cvičenia si môžete vyskúšať doma aj bez vývojového kitu, generátora a osciloskopu v online simulátore:

### ▶ [ESP32 DSP simulátor](https://vratislavr.github.io/esp32-dsp-simulator/)

Funguje v aktuálnom prehliadači na počítači, bez inštalácie a bez účtu. Pri prvom spustení programu sa stiahne
prekladač (asi 20 MB). Zdrojový kód je voľne dostupný s [licenciou MIT](https://github.com/VratislavR/esp32-dsp-simulator).

| Cvičenie | Otvoriť v simulátore |
|---|---|
| CV1 | [Vzorkovanie a FIR filter](https://vratislavr.github.io/esp32-dsp-simulator/#cv1) |
| CV2 | [FIR filter](https://vratislavr.github.io/esp32-dsp-simulator/#cv2) |
| CV3 | [IIR filter](https://vratislavr.github.io/esp32-dsp-simulator/#cv3) |
| CV4 | [Funkčný generátor 1](https://vratislavr.github.io/esp32-dsp-simulator/#cv4) |
| CV5 | [Funkčný generátor 2](https://vratislavr.github.io/esp32-dsp-simulator/#cv5) |
| CV6 | vychádzajte z CV2 a CV3 |

## Postup na príklade CV1

1. Otvorte [CV1 v simulátore](https://vratislavr.github.io/esp32-dsp-simulator/#cv1). Načíta sa kostra kódu z tohto repozitára.
2. Zapojte pracovisko podľa [schémy](zapojenie.md). Vodič vytvoríte kliknutím na dva vývody:
   - generátor OUT → GPIO36 a CH1 osciloskopu,
   - GPIO25 → CH2 osciloskopu,
   - zem generátora aj osciloskopu → GND.
3. Nastavte generátor: sínus, 300 Hz, rozkmit 1 V<sub>pp</sub>, **offset 1,65 V**. Ak je signál mimo 0 až 3,3 V,
   simulátor vás upozorní. Skutočný kit by ste tým mohli zničiť.
4. Kliknite na **Spustiť**. Chyby v programe sa vypíšu pod editorom aj s číslom riadka.
5. Nastavte čas na dielik na 200 µs. Na CH2 uvidíte schody, ktorých šírka je perióda vzorkovania $T_s$.
   Odmerajte ju kurzormi A a B, hodnota 1/Δt je $f_s$.
6. Doplňte filter, znova spustite program a meňte frekvenciu generátora. V tabuľke pod osciloskopom odčítajte V<sub>pp</sub> oboch kanálov.

## Čo treba merať na skutočnom kite

Simulátor overí, či je program správny a či filter prepúšťa správne frekvencie. Nenahrádza meranie:

- **Vzorkovacia frekvencia** vychádza z nastavených časov, nie z rýchlosti vášho kódu. Porovnanie troch zápisov
  koeficientov (CV2, úloha 2), kruhového buffera (CV1, úloha 6) a výpočtu s tabuľkou (CV5) urobte na ESP32.
- **Filter navrhnutý pre simulátor** má na kite iné medzné frekvencie, lebo kit má inú $f_s$. `Wn` treba prepočítať.
- ADC a DAC sú v simulátore ideálne, bez šumu a nelinearity.

Hodnoty do protokolu uvádzajte z merania na kite, ak cvičiaci neurčí inak.

## Simulátory na iné projekty

Na projekty s displejmi, senzormi alebo Wi-Fi sú vhodnejšie tieto nástroje. Pre I-MOCSS im chýba dôležitá časť:
vo svojich opisoch neuvádzajú DAC ESP32 ani generátor signálu s analógovým osciloskopom (stav december 2026).

| Nástroj | Poznámka |
|---|---|
| [Wokwi](https://wokwi.com/projects/new/esp32) | ESP32 s Arduino kódom, Wi-Fi, logický analyzátor |
| [Tinkered](https://www.tinkered.ai/simulate) | 3D kontaktné pole, ESP32, Arduino, Pico, STM32 |
| [Cirkit Designer](https://www.cirkitdesigner.com/esp32-simulator) | kreslenie zapojenia a simulácia, časť funkcií je platená |
| [Schematik](https://www.schematik.io/simulator) | na spustenie projektu treba účet |
