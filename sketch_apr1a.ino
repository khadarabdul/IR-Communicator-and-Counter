#include <IRremote.hpp>

#define IR_RECEIVE_PIN 2
#define PIN1 13   // Button 0
#define PIN2 12   // Button 1

void setup() {
  Serial.begin(9600);
  IrReceiver.begin(IR_RECEIVE_PIN, ENABLE_LED_FEEDBACK);

  pinMode(PIN1, OUTPUT);
  pinMode(PIN2, OUTPUT);

  digitalWrite(PIN1, LOW);
  digitalWrite(PIN2, LOW);
}

// Clean exclusive pulse
void sendPulse(int pin) {

  // FORCE both LOW first
  digitalWrite(PIN1, LOW);
  digitalWrite(PIN2, LOW);
  delay(2);  // small separation

  // Only one HIGH
  digitalWrite(pin, HIGH);
  delay(30);   // pulse width

  // Back to LOW
  digitalWrite(pin, LOW);
}

void loop() {
  if (IrReceiver.decode()) {

    if (!(IrReceiver.decodedIRData.flags & IRDATA_FLAGS_IS_REPEAT)) {

      uint8_t cmd = IrReceiver.decodedIRData.command;

      if (cmd == 0x7) {
        Serial.println("Button 0");
        sendPulse(PIN1);
      }

      else if (cmd == 0xA) {
        Serial.println("Button 1");
        sendPulse(PIN2);
      }
    }

    IrReceiver.resume();
  }
}