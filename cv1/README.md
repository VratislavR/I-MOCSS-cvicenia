# CV1: Základy vzorkovania a implementácie filtra na ESP32

## Cieľ

- Oboznámiť sa s prostredím ESP32 (Arduino) a analyzovať vzorový kód.
- Zmerať vzorkovaciu frekvenciu.
- Implementovať FIR filter a optimalizovať ho kruhovým bufferom.

**Teória:** [teoria.md](teoria.md) · **Kód:** [cv1.ino](cv1.ino) · **Bez kitu:** [simulátor](https://vratislavr.github.io/esp32-dsp-simulator/#cv1)

## Úlohy

### 1. Príprava pracoviska

Zapojte generátor, ESP32 a osciloskop a nastavte vstupný signál podľa návodu [Zapojenie pracoviska](../docs/zapojenie.md).

### 2. Analýza vzorového kódu

Nahrajte vzorový program do ESP32 a analyzujte ho. Odpovedzte:

- Prečo sa od vzorky odčíta 2048 a pred zápisom do DAC sa zasa pripočíta?
- Prečo sa hodnota pred zápisom do DAC posúva o 4 bity?
- Na čo slúži saturácia?

### 3. Meranie vzorkovacej frekvencie

1. Na osciloskope sledujte výstupný signál a zmerajte periódu vzorkovania $T_s$ ([postup](../docs/meranie.md#vzorkovacia-frekvencia)).
2. Vypočítajte vzorkovaciu frekvenciu $f_s = 1/T_s$.
3. Porovnajte ju s teoretickou hodnotou z kódu. Program nemá nastavenú pevnú periódu, preto jej hodnotu
   odhadnite z času jedného prechodu `loop()`, ktorý zmeriate funkciou `micros()`.
4. Zhodnoťte rozdiely (oneskorenia, réžia behu programu).

### 4. Návrh FIR filtra v MATLABe

Navrhnite lowpass FIR filter 3. rádu a exportujte koeficienty ([návod](../docs/navrh-filtrov.md)):

```matlab
order = 3;
cutoff = 0.1;
b = fir1(order, cutoff);
export_c('b', 'float', b);
```

Zobrazte `freqz(b, 1)` a z grafu odčítajte, pri akej frekvencii klesne zisk o 3 dB. Zodpovedá to hodnote `cutoff`? Prečo?

### 5. Implementácia FIR filtra

Vložte koeficienty do premennej `b` a priamy prenos `y = x` nahraďte filtrom:

```cpp
for (int i = FLT_LENGTH - 1; i > 0; i--) {
  x_old[i] = x_old[i - 1];
}
x_old[0] = x;

float y = 0;
for (int i = 0; i < FLT_LENGTH; i++) {
  y += b[i] * x_old[i];
}
```

Overte funkčnosť: porovnajte vstupný a výstupný signál pri nízkej a vysokej frekvencii.

### 6. Optimalizácia kruhovým bufferom

Namiesto posúvania celého poľa sa posúva len index najnovšej vzorky:

```cpp
x_old[buffer_index] = x;

float y = 0;
for (int i = 0; i < FLT_LENGTH; i++) {
  int idx = (buffer_index - i + FLT_LENGTH) % FLT_LENGTH;
  y += b[i] * x_old[idx];
}
buffer_index = (buffer_index + 1) % FLT_LENGTH;
```

Zmerajte $f_s$ pre obe verzie a porovnajte ich výpočtovú náročnosť. Pre aký rád filtra sa kruhový buffer oplatí?

## Výstupy do protokolu

- výpočet vzorkovacej frekvencie,
- FIR filter (návrh v MATLABe a kód pre ESP32),
- porovnanie oboch implementácií,
- priebehy signálov z osciloskopu.
