#include <IRremote.hpp>

#define IR_RECEIVE_PIN 2

uint8_t lastCommand = 0;

void setup() {
  Serial.begin(9600);
  IrReceiver.begin(IR_RECEIVE_PIN, ENABLE_LED_FEEDBACK);
}

void loop() {

  if (IrReceiver.decode()) {

    if (!(IrReceiver.decodedIRData.flags & IRDATA_FLAGS_IS_REPEAT)) {

      uint8_t command = IrReceiver.decodedIRData.command;

      if (command != lastCommand && command != 0) {

        Serial.print("Command: ");
        Serial.println(command, HEX);

        lastCommand = command;
      }
    }

    IrReceiver.resume();
  }
}