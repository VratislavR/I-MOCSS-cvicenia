// CV5 - Implementácia funkčného generátora 2

#include <math.h>

#define DAC_PIN 25   // GPIO25 (DAC1) - výstup na osciloskop

int y = 0;
uint32_t next = 0;
uint16_t i = 0;

//**************** Premenné ******************************

#define PERIOD 1     // perióda opakovania loop() [us]
//const int16_t table[1000] = {  };

//********************************************************

void setup() {
}

void loop() {
  // čakanie, kým od posledného kroku neuplynie PERIOD
  while (next > micros());
  next = micros() + PERIOD;

  i = (i + 1) % 1000;     // i = 0..999

//**************** Generátor *****************************

  float d = ((M_PI * 2) * i) / 1000;
  y = sin(d) * 127;
  //y = table[i];

//********************************************************

  y += 127;

  if (y > 255) y = 255;   // DAC má 8 bitov
  if (y < 0) y = 0;
  dacWrite(DAC_PIN, y);
}
