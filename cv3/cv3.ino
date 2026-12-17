// CV3 - Implementácia IIR filtra

#define ADC_PIN 36   // GPIO36 (ADC1_CH0) - vstup z generátora
#define DAC_PIN 25   // GPIO25 (DAC1) - výstup na osciloskop

#define TAPS 7       // bandpass 3. rádu: 2*3 + 1 koeficientov

// TODO: koeficienty z MATLABu (a[0] = 1)
const float a[TAPS] = { 1 };
const float b[TAPS] = {  };

float x_old[TAPS];   // x[n], x[n-1], ...
float y_old[TAPS];   // y[n-1], y[n-2], ...

// posunie pole o jednu vzorku a novú hodnotu uloží na začiatok
void store(float *arr, float val, int n) {
  for (int i = n - 1; i > 0; i--)
    arr[i] = arr[i - 1];
  arr[0] = val;
}

void setup() {
  analogReadResolution(12);
}

void loop() {
  int x = analogRead(ADC_PIN);
  x -= 2048;                       // odstránenie offsetu
  store(x_old, x, TAPS);

  float y = 0;
  for (int i = 0; i < TAPS; i++)
    y += b[i] * x_old[i];
  for (int i = 1; i < TAPS; i++)
    y -= a[i] * y_old[i - 1];
  store(y_old, y, TAPS);

  y += 2048;                       // návrat offsetu
  if (y < 0) y = 0;                // saturácia
  if (y > 4095) y = 4095;
  dacWrite(DAC_PIN, (int)y >> 4);  // 12 bitov -> 8 bitov
}
