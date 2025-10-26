// Blink test with Serial output
void setup() {
  Serial.begin(9600);
  pinMode(LED_BUILTIN, OUTPUT);
  Serial.println("Sketch started!");
}

void loop() {
  Serial.println("LED ON");
  digitalWrite(LED_BUILTIN, HIGH);
  delay(2000);  // 2 seconds on

  Serial.println("LED OFF");
  digitalWrite(LED_BUILTIN, LOW);
  delay(2000);  // 2 seconds off
}
