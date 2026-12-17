// CV2 - Implementácia FIR filtra

#define ADC_PIN 36   // GPIO36 (ADC1_CH0) - vstup z generátora
#define DAC_PIN 25   // GPIO25 (DAC1) - výstup na osciloskop

#define TAPS 51      // počet koeficientov = rád + 1

// Zápis parametrov filtra:
//   1 - floating point
//   2 - fixed point, násobok 1000000 (10^6)
//   3 - fixed point, násobok 1048576 (1024^2 = 2^20)
#define VARIANT 1

// TODO: do zátvoriek vložte koeficienty z MATLABu (bez nich je na výstupe len offset)
#if VARIANT == 1
  #define MUL 1
  typedef float num_t;
  const num_t b[TAPS] = {  };
#elif VARIANT == 2
  #define MUL 1000000
  typedef int64_t num_t;
  const num_t b[TAPS] = {  };
#elif VARIANT == 3
  #define MUL 1048576
  typedef int64_t num_t;
  const num_t b[TAPS] = {  };
#endif

num_t x_old[TAPS];   // kruhový buffer vstupných vzoriek
int x_ptr = 0;

void setup() {
  analogReadResolution(12);
}

void loop() {
  int x = analogRead(ADC_PIN);
  x -= 2048;                                // odstránenie offsetu

  x_old[x_ptr] = (num_t)x * MUL;

  num_t y = 0;
  for (int i = 0; i < TAPS; i++) {
    int index = (x_ptr - i + TAPS) % TAPS;
    y += (x_old[index] * b[i]) / ((num_t)MUL * MUL);
  }
  x_ptr = (x_ptr + 1) % TAPS;

  y += 2048;                                // návrat offsetu
  if (y < 0) y = 0;                         // saturácia
  if (y > 4095) y = 4095;
  dacWrite(DAC_PIN, (int)y >> 4);           // 12 bitov -> 8 bitov
}
