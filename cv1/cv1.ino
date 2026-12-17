// CV1 - Základy vzorkovania a implementácie filtra na ESP32

#define ADC_PIN 36   // GPIO36 (ADC1_CH0) - vstup z generátora
#define DAC_PIN 25   // GPIO25 (DAC1) - výstup na osciloskop

// Parametre filtra (úlohy 5 a 6)
#define FLT_LENGTH 4   // rád 3 = 4 koeficienty

float b[FLT_LENGTH] = { 0.25, 0.25, 0.25, 0.25 };   // TODO: koeficienty z MATLABu
float x_old[FLT_LENGTH] = { 0 };
int buffer_index = 0;                               // úloha 6

void setup() {
  analogReadResolution(12);
}

void loop() {
  // 1. ADC: 12 bitov, 0..4095
  int x = analogRead(ADC_PIN);
  x -= 2048;                    // odstránenie offsetu

  // 2. Spracovanie signálu
  // TODO: priamy prenos nahraďte filtrom (úlohy 5 a 6)
  float y = x;

  // 3. DAC: 8 bitov, 0..255
  y += 2048;                    // návrat offsetu
  if (y < 0) y = 0;             // saturácia
  if (y > 4095) y = 4095;
  dacWrite(DAC_PIN, (int)y >> 4);
}
