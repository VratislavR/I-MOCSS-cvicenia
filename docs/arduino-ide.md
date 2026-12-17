# Arduino IDE a ESP32

## Inštalácia

1. Nainštalujte [Arduino IDE 2](https://www.arduino.cc/en/software).
2. V **Tools → Board → Boards Manager** vyhľadajte `esp32` a nainštalujte balík **esp32 by Espressif Systems**.
3. Vyberte dosku **Tools → Board → esp32 → ESP32 Dev Module**.
4. Pripojte kit cez USB a vyberte port v **Tools → Port**.

## Nahratie programu

1. Otvorte súbor `.ino`, napríklad `cv1/cv1.ino`. Skeč musí zostať v priečinku s rovnakým názvom.
2. Kliknite na **Upload** (Ctrl+U).

## Ak to nefunguje

| Problém | Čo skúsiť |
|---|---|
| V zozname nie je žiadny port | Iný USB kábel (niektoré sú len nabíjacie), ovládač prevodníka CP210x alebo CH340 podľa kitu |
| `Failed to connect to ESP32` | Počas hlásenia `Connecting...` podržte na kite tlačidlo **BOOT** |
| `'dacWrite' was not declared` | Vybraná je iná doska. DAC má pôvodný ESP32, varianty S3 a C3 ho nemajú |
| Na výstupe je len konštantné napätie | V CV2 a CV3 ešte nie sú doplnené koeficienty filtra |
