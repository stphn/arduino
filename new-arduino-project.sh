#!/bin/bash
# Create a new Arduino project with VS Code configuration

if [ -z "$1" ]; then
  echo "Usage: ./new-arduino-project.sh ProjectName"
  exit 1
fi

PROJECT_NAME="$1"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR/$PROJECT_NAME"

# Create project directory
mkdir -p "$PROJECT_DIR"

# Copy VS Code configuration
cp -r "$SCRIPT_DIR/.vscode-template" "$PROJECT_DIR/.vscode"

# Copy clang-format configuration from BlinkTest example
cp "$SCRIPT_DIR/BlinkTest/.clang-format" "$PROJECT_DIR/.clang-format"

# Create compile_commands.json for clangd
cat > "$PROJECT_DIR/compile_commands.json" << COMPILE_EOF
[
  {
    "directory": "$PROJECT_DIR",
    "command": "/usr/bin/clang++ -I$HOME/Library/Arduino15/packages/arduino/hardware/avr/1.8.6/cores/arduino -I$HOME/Library/Arduino15/packages/arduino/hardware/avr/1.8.6/variants/standard -DARDUINO=10819 -DARDUINO_AVR_UNO -DARDUINO_ARCH_AVR -DF_CPU=16000000L -D__AVR_ATmega328P__ -DUBRR0H -std=c++11 -include Arduino.h -c $PROJECT_NAME.ino",
    "file": "$PROJECT_DIR/$PROJECT_NAME.ino"
  }
]
COMPILE_EOF

# Create .ino file with template
cat > "$PROJECT_DIR/$PROJECT_NAME.ino" << 'EOF'
// Basic Arduino startup template
// LED blinks and sends status to serial

const int LED_PIN = LED_BUILTIN;  // Built-in LED (pin 13 on Uno)
const long BLINK_INTERVAL = 1000; // 1 second
unsigned long previousMillis = 0;
bool ledState = LOW;

void setup() {
  // Initialize serial communication at 9600 baud
  Serial.begin(9600);
  while (!Serial) {
    ; // Wait for serial port to connect (needed for native USB)
  }

  Serial.println("=== Arduino Started ===");
  Serial.print("Project: ");
  Serial.println(__FILE__);
  Serial.println("Ready!");

  // Initialize LED pin
  pinMode(LED_PIN, OUTPUT);
  digitalWrite(LED_PIN, LOW);
}

void loop() {
  // Non-blocking LED blink using millis()
  unsigned long currentMillis = millis();

  if (currentMillis - previousMillis >= BLINK_INTERVAL) {
    previousMillis = currentMillis;

    // Toggle LED
    ledState = !ledState;
    digitalWrite(LED_PIN, ledState);

    // Print status
    if (ledState) {
      Serial.println("LED: ON");
    } else {
      Serial.println("LED: OFF");
    }
  }

  // Your code here
}
EOF

echo "✓ Created Arduino project: $PROJECT_DIR"
echo ""
echo "Project created! You can now:"
echo "  - VS Code:  code $PROJECT_DIR"
echo "  - Neovim:   $SCRIPT_DIR/arduino-dev.sh $PROJECT_NAME"
echo ""

# Ask user which editor to open
read -p "Open with (v)scode, (n)vim, or (s)kip? [v/n/s]: " choice
case "$choice" in
  n|N)
    exec "$SCRIPT_DIR/arduino-dev.sh" "$PROJECT_NAME"
    ;;
  v|V)
    code "$PROJECT_DIR"
    ;;
  *)
    echo "Skipped. Happy coding!"
    ;;
esac
