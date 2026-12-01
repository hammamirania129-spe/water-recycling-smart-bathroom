// ---------- Pins ----------
const int MAIN_TRIG = 2, MAIN_ECHO = 3;
const int TANK_TRIG = 4, TANK_ECHO = 5;
const int RELAY_PUMP = 7;

// Most relay modules are active LOW. Set to false if yours is active HIGH.
const bool RELAY_ACTIVE_LOW = true;

// ---------- Thresholds (cm, distance from sensor to water surface) ----------
// Small distance = lots of water. Adjust to your bottles.
const float MAIN_MIN_CM = 17;   // >= this: not enough water in main, pump must stop
const float TANK_FULL_CM = 5;   // <= this: toilet tank full
const float TANK_EMPTY_CM = 15; // >= this: toilet tank empty

// ---------- State ----------
bool pumpOn = false;

void setRelay(int pin, bool on) {
  digitalWrite(pin, (on == RELAY_ACTIVE_LOW) ? LOW : HIGH);
}

float readDistanceOnce(int trig, int echo) {
  digitalWrite(trig, LOW);
  delayMicroseconds(2);
  digitalWrite(trig, HIGH);
  delayMicroseconds(10);
  digitalWrite(trig, LOW);
  long d = pulseIn(echo, HIGH, 30000UL); // 30 ms timeout
  if (d == 0) return -1;                 // no echo
  return d * 0.0343 / 2.0;
}

// Median of 5 readings to reject noise. Returns -1 if the sensor fails.
float readDistance(int trig, int echo) {
  float v[5];
  int n = 0;
  for (int i = 0; i < 5; i++) {
    float r = readDistanceOnce(trig, echo);
    if (r > 0) v[n++] = r;
    delay(30);
  }
  if (n < 3) return -1;
  for (int i = 0; i < n - 1; i++)
    for (int j = i + 1; j < n; j++)
      if (v[j] < v[i]) {
        float t = v[i];
        v[i] = v[j];
        v[j] = t;
      }
  return v[n / 2];
}

void setup() {
  Serial.begin(9600);
  pinMode(MAIN_TRIG, OUTPUT);
  pinMode(MAIN_ECHO, INPUT);
  pinMode(TANK_TRIG, OUTPUT);
  pinMode(TANK_ECHO, INPUT);
  pinMode(RELAY_PUMP, OUTPUT);
  setRelay(RELAY_PUMP, false);
}

void loop() {
  float mainD = readDistance(MAIN_TRIG, MAIN_ECHO);
  float tankD = readDistance(TANK_TRIG, TANK_ECHO);

  // Safety: if a sensor fails, stop the pump
  if (mainD < 0 || tankD < 0) {
    pumpOn = false;
    setRelay(RELAY_PUMP, false);
    Serial.println("Sensor error - pump OFF");
    delay(500);
    return;
  }

  bool mainHasWater = (mainD < MAIN_MIN_CM);
  bool tankFull = (tankD <= TANK_FULL_CM);
  bool tankEmpty = (tankD >= TANK_EMPTY_CM);

  // Pump: stop if tank full or main out of water; start if tank empty and main has water
  if (tankFull || !mainHasWater) pumpOn = false;
  else if (tankEmpty && mainHasWater) pumpOn = true;

  setRelay(RELAY_PUMP, pumpOn);

  Serial.print("Main: "); Serial.print(mainD);
  Serial.print(" cm | Tank: "); Serial.print(tankD);
  Serial.print(" cm | Pump: "); Serial.println(pumpOn ? "ON" : "OFF");

  delay(200);
}
