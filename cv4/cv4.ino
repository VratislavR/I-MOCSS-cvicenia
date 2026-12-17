// CV4 - Implementácia funkčného generátora 1

#define DAC_PIN 25   // GPIO25 (DAC1) - výstup na osciloskop

int y = 0;
uint32_t next = 0;

//**************** Premenné ******************************

#define PERIOD 100   // perióda opakovania loop() [us]

//********************************************************

void setup() {
}

void loop() {
  // čakanie, kým od posledného kroku neuplynie PERIOD
  while (next > micros());
  next = micros() + PERIOD;

//**************** Generátor *****************************

  // TODO: vypočítajte novú hodnotu y (0..255)

//********************************************************

  if (y > 255) y = 255;   // DAC má 8 bitov
  if (y < 0) y = 0;
  dacWrite(DAC_PIN, y);
}
