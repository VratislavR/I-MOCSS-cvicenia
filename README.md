# I-MOCSS: cvičenia na ESP32

Cvičenia k druhej časti semestra predmetu
[Metódy a obvody číslicového spracovania signálov (I-MOCSS)](https://is.stuba.sk/auth/katalog/syllabus.pl?predmet=414530;lang=sk)
na FEI STU v Bratislave. Číslicové filtre a generátory signálov navrhnete v MATLABe, naprogramujete
na vývojovom kite ESP32 a overíte meraním s externým generátorom a osciloskopom.

Cvičiaci: Ing. Vratislav Režo, PhD.

## Cvičenia

| Cvičenie | Téma | Teória | Kód | Generátor |
|---|---|---|---|---|
| [CV1](cv1/) | Základy vzorkovania, prvý FIR filter, kruhový buffer | [teória](cv1/teoria.md) | [cv1.ino](cv1/cv1.ino) | áno |
| [CV2](cv2/) | FIR filter, floating point a fixed point | [teória](cv2/teoria.md) | [cv2.ino](cv2/cv2.ino) | áno |
| [CV3](cv3/) | IIR filter typu bandpass | [teória](cv3/teoria.md) | [cv3.ino](cv3/cv3.ino) | áno |
| [CV4](cv4/) | Funkčný generátor 1: štvorcový a pílový signál | [teória](cv4/teoria.md) | [cv4.ino](cv4/cv4.ino) | nie |
| [CV5](cv5/) | Funkčný generátor 2: sínus výpočtom a z tabuľky | [teória](cv5/teoria.md) | [cv5.ino](cv5/cv5.ino) | nie |
| [CV6](cv6/) | Samostatná úloha: FIR a IIR filter | [teória](cv6/teoria.md) | vlastný z CV2 a CV3 | áno |

Nemáte kit po ruke? Cvičenia si vyskúšate v [online simulátore](https://vratislavr.github.io/esp32-dsp-simulator/) s generátorom a osciloskopom, [návod je tu](docs/simulator.md).

## Pred prvým cvičením

1. Nainštalujte si Arduino IDE a podporu ESP32: [docs/arduino-ide.md](docs/arduino-ide.md).
2. Prečítajte si [zapojenie pracoviska](docs/zapojenie.md). Nesprávne nastavený generátor môže ESP32 zničiť.
3. Pripravte si MATLAB so Signal Processing Toolbox: [docs/navrh-filtrov.md](docs/navrh-filtrov.md).
4. Prečítajte si teóriu k cvičeniu. Na jej konci sú otázky s odpoveďami na overenie.
5. Stiahnite si repozitár: tlačidlo **Code → Download ZIP**, alebo

   ```
   git clone https://github.com/VratislavR/I-MOCSS-cvicenia.git
   ```

## Návody

- [Arduino IDE a ESP32](docs/arduino-ide.md)
- [Zapojenie pracoviska a nastavenie generátora](docs/zapojenie.md)
- [Návrh filtrov v MATLABe a export koeficientov](docs/navrh-filtrov.md)
- [Meranie vzorkovacej a medznej frekvencie](docs/meranie.md)
- [Testovanie bez ESP32 v online simulátore](docs/simulator.md)
- [Šablóna protokolu](docs/protokol.md)

## Odovzdávanie

Z cvičenia vypracujte protokol podľa [šablóny](docs/protokol.md). Čo má obsahovať, je uvedené na konci
každého zadania. Termíny, spôsob odovzdania a bodovanie oznámi cvičiaci.

## Literatúra

- Smith, S. W.: *The Scientist and Engineer's Guide to Digital Signal Processing*. [dspguide.com](http://www.dspguide.com/pdfbook.htm)
- Tan, L.: *Digital Signal Processing. Fundamentals and Applications*. Academic Press, 2008. Veľa riešených príkladov.
- Proakis, J., Manolakis, D.: *Digital Signal Processing*. Prentice Hall, 2007.
- Mitra, S. K.: *Digital Signal Processing. A Computer-Based Approach*. McGraw-Hill, 2006.
- Púčik, J., Cocherová, E.: *Analýza biosignálov*. STU, 2008.
- Scherbaum, F.: *Of Poles and Zeros. Fundamentals of Digital Seismology*. 2. vyd., Kluwer, 2001.
- Ganssle, J.: *The Art of Designing Embedded Systems*. 2. vyd., Newnes, 2008.
- Ganssle, J. G.: *The Art of Programming Embedded Systems*. Academic Press, 1992.
- Ganssle, J. (ed.): *The Firmware Handbook*. Newnes, 2004. Kapitola 1 o práci s osciloskopom.
- Gbati, I.: *Bare-Metal Embedded C Programming*. Packt, 2024.
- Moore, J. H., Davis, C. C., Coplan, M. A., Greer, S. C.: *Building Scientific Apparatus*. 4. vyd., Cambridge University Press, 2009. Kapitola 6 o uzemnení a tienení.
- [Dokumentácia Arduino pre ESP32](https://docs.espressif.com/projects/arduino-esp32/en/latest/)

## Podpora

Modernizácia predmetu bola podporená z grantového programu Digital pre vysoké školy
[Nadácie Tatra banky](https://www.nadaciatatrabanky.sk/). Riešiteľ projektu: Ing. Vratislav Režo, PhD.
