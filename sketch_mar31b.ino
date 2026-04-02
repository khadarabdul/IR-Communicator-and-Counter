#include <IRremote.hpp>

#define IR_RECEIVE_PIN 2
#define LED_PIN_1 13
#define LED_PIN_2 12

uint8_t lastCommand = 0;
uint8_t currentPin = LED_PIN_1;
bool displayOff = false;

void setup() {
  Serial.begin(9600);
  IrReceiver.begin(IR_RECEIVE_PIN, ENABLE_LED_FEEDBACK);
  pinMode(LED_PIN_1, OUTPUT);
  pinMode(LED_PIN_2, OUTPUT);
  digitalWrite(LED_PIN_1, LOW);
  digitalWrite(LED_PIN_2, LOW);
}

void loop() {
  if (IrReceiver.decode()) {
    if (!(IrReceiver.decodedIRData.flags & IRDATA_FLAGS_IS_REPEAT)) {
      uint8_t command = IrReceiver.decodedIRData.command;

      if (command != lastCommand && command != 0) {
        Serial.print("Command: ");
        Serial.println(command, HEX);

        if (command == 0x7) {
          currentPin = LED_PIN_1;
          displayOff = false;
          Serial.println("Mode 1 (Pin 13) - Display ON");
        }
        else if (command == 0xA) {
          currentPin = LED_PIN_2;
          displayOff = false;
          Serial.println("Mode 2 (Pin 12) - Display ON");
        }
        else {
          displayOff = true;
          Serial.println("Other button - Display OFF");
        }

        lastCommand = command;
      }
    }
    IrReceiver.resume();
  }

  digitalWrite(currentPin, HIGH);
  delay(500);
  digitalWrite(currentPin, LOW);
  delay(500);
}