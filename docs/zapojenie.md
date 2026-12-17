# Zapojenie pracoviska

```mermaid
flowchart LR
  G[Generátor<br>sínus, offset 1,65 V] -->|signál| P36[ESP32 GPIO36<br>ADC 12 bitov]
  G -->|signál| CH1[Osciloskop CH1<br>vstup]
  P25[ESP32 GPIO25<br>DAC 8 bitov] -->|signál| CH2[Osciloskop CH2<br>výstup]
```

| Signál | ESP32 | Prístroj |
|---|---|---|
| Vstup x | GPIO36 (na kite aj `VP` alebo `SVP`) | Generátor a CH1 osciloskopu |
| Výstup y | GPIO25 | CH2 osciloskopu |
| Zem | GND | Zem generátora aj oboch sond |

V CV4 a CV5 je generátorom samotný ESP32. Externý generátor odpojte a merajte len GPIO25.

> [!CAUTION]
> Na GPIO36 smie byť len napätie **0 až 3,3 V**. Záporné napätie alebo napätie nad 3,3 V môže ESP32 zničiť.
> Sínus bez offsetu je polovicu periódy záporný.

## Nastavenie generátora

| Parameter | Hodnota |
|---|---|
| Priebeh | sínus |
| Offset (DC) | 1,65 V |
| Rozkmit | 1 V<sub>pp</sub> |
| Záťaž (Load) | High-Z |
| Frekvencia | podľa úlohy, na začiatok 100 Hz |

**Prečo High-Z:** vstup ESP32 má veľkú impedanciu. Ak je generátor nastavený na záťaž 50 Ω, na výstupe
bude dvojnásobok zobrazeného napätia aj offsetu, teda 3,3 V namiesto 1,65 V.

**Prečo len 1 V<sub>pp</sub>:** ADC v ESP32 je pri okrajoch rozsahu výrazne nelineárny a skreslil by signál.

## Postup

1. Generátor **ešte nepripájajte** k ESP32. Pripojte ho len na CH1 osciloskopu, vstup nastavte na DC.
2. Nastavte hodnoty z tabuľky a na osciloskope skontrolujte, že signál je celý medzi 0 a 3,3 V.
3. Vypnite výstup generátora. Prepojte zeme, potom GPIO36 a GPIO25.
4. Pripojte ESP32 cez USB a až potom zapnite výstup generátora.
5. Pred odpojením USB najprv vypnite výstup generátora.

> [!WARNING]
> Zem osciloskopu je spojená s ochranným vodičom a cez USB počítača aj so zemou kitu.
> Zemniacu svorku sondy pripájajte výhradne na GND.
