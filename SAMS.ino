/*
 * SAMS - Smart Agriculture Monitoring System
 * NodeMCU ESP8266 WiFi Sensor Server
 * 
 * Hardware Connections:
 * DHT11/22 VCC  -> NodeMCU 3.3V
 * DHT11/22 DATA -> NodeMCU D5 (GPIO14)
 * DHT11/22 GND  -> NodeMCU GND
 * Soil Moisture -> NodeMCU A0
 * Rain Sensor   -> NodeMCU D3
 * 
 * Note: Add a 10K ohm pull-up resistor between DATA and VCC
 * (some DHT modules have this built-in)
 * 
 * Required Libraries:
 * - DHT sensor library by Adafruit
 * - Adafruit Unified Sensor
 * - ESP8266WiFi (included with ESP8266 board package)
 * - ESP8266WebServer (included with ESP8266 board package)
 */

#include <ESP8266WiFi.h>
#include <ESP8266WebServer.h>
#include <DHT.h>

// ============ WIFI CONFIGURATION ============
const char* ssid = "OZA";
const char* password = "";  // Empty for open network
// ============================================

// DHT Sensor Configuration
#define DHTPIN D5            // GPIO14 (D5 on NodeMCU)
#define DHTTYPE DHT11        // DHT11 or DHT22
#define TEMP_OFFSET 21       // Temperature calibration offset (base: 21°C)

// Soil Moisture Sensor Configuration
#define SOIL_MOISTURE_PIN A0
#define DRY_VALUE 1024       // Analog reading when sensor is dry
#define WET_VALUE 300        // Analog reading when sensor is wet

// Rain Sensor Configuration
#define RAIN_DETECTION_PIN D3

// Initialize sensors and server
DHT dht(DHTPIN, DHTTYPE);
ESP8266WebServer server(80);

// Sensor data variables
float humidity = 0;
float tempC = 0;
float tempF = 0;
float heatIndexC = 0;
float heatIndexF = 0;
int moisturePercent = 0;
bool isRaining = false;

// Read all sensor data
void readSensors() {
  // Read DHT sensor
  humidity = dht.readHumidity();
  float rawTempC = dht.readTemperature();
  
  // Check if reading failed
  if (isnan(humidity) || isnan(rawTempC)) {
    Serial.println("⚠️ Failed to read from DHT sensor!");
    return;
  }
  
  // Apply calibration offset
  tempC = rawTempC + TEMP_OFFSET;
  tempF = (tempC * 9.0 / 5.0) + 32.0;
  
  // Calculate heat index
  heatIndexC = dht.computeHeatIndex(tempC, humidity, false);
  heatIndexF = dht.computeHeatIndex(tempF, humidity, true);
  
  // Read soil moisture
  int rawMoisture = analogRead(SOIL_MOISTURE_PIN);
  moisturePercent = map(rawMoisture, DRY_VALUE, WET_VALUE, 0, 100);
  moisturePercent = constrain(moisturePercent, 0, 100);
  
  // Read rain sensor (LOW = rain detected)
  isRaining = !digitalRead(RAIN_DETECTION_PIN);
}

// Handle root endpoint - returns JSON sensor data
void handleRoot() {
  readSensors();
  
  String json = "{";
  json += "\"humidity\":" + String(humidity, 1) + ",";
  json += "\"tempC\":" + String(tempC, 1) + ",";
  json += "\"tempF\":" + String(tempF, 1) + ",";
  json += "\"heatIndexC\":" + String(heatIndexC, 1) + ",";
  json += "\"heatIndexF\":" + String(heatIndexF, 1) + ",";
  json += "\"moisture\":" + String(moisturePercent) + ",";
  json += "\"rain\":" + String(isRaining ? 1 : 0);
  json += "}";
  
  // Enable CORS for Flutter app
  server.sendHeader("Access-Control-Allow-Origin", "*");
  server.send(200, "application/json", json);
  
  Serial.printf("📡 Data sent: %.1f°C, %.1f%% humidity, %d%% moisture, rain=%d\n", 
                tempC, humidity, moisturePercent, isRaining);
}

// Handle 404 - Not Found
void handleNotFound() {
  server.send(404, "text/plain", "Not Found - Use / for sensor data");
}

void setup() {
  Serial.begin(115200);
  delay(100);
  
  Serial.println("\n========================================");
  Serial.println("🌱 SAMS - Smart Agriculture Monitoring");
  Serial.println("========================================");
  
  // Initialize pins
  pinMode(SOIL_MOISTURE_PIN, INPUT);
  pinMode(RAIN_DETECTION_PIN, INPUT);
  
  // Initialize DHT sensor
  dht.begin();
  Serial.println("✅ DHT sensor initialized");
  
  // Connect to WiFi
  Serial.printf("📶 Connecting to WiFi: %s", ssid);
  WiFi.begin(ssid, password);
  
  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 30) {
    delay(500);
    Serial.print(".");
    attempts++;
  }
  
  if (WiFi.status() == WL_CONNECTED) {
    Serial.println("\n✅ WiFi Connected!");
    Serial.println("========================================");
    Serial.print("🌐 IP Address: ");
    Serial.println(WiFi.localIP());
    Serial.println("========================================");
    Serial.println("📱 Use this IP in your kisan_sams app!");
    Serial.println("========================================\n");
  } else {
    Serial.println("\n❌ WiFi Connection Failed!");
    Serial.println("Please check your SSID and password.");
    return;
  }
  
  // Setup web server routes
  server.on("/", HTTP_GET, handleRoot);
  server.onNotFound(handleNotFound);
  
  // Start server
  server.begin();
  Serial.println("🚀 HTTP server started on port 80");
  Serial.println("Waiting for connections...\n");
}

void loop() {
  server.handleClient();
  
  // Optional: Print sensor data to Serial every 5 seconds
  static unsigned long lastPrint = 0;
  if (millis() - lastPrint > 5000) {
    readSensors();
    Serial.printf("🌡️ Temp: %.1f°C | 💧 Humidity: %.1f%% | 🌱 Soil: %d%% | ☔ Rain: %s\n",
                  tempC, humidity, moisturePercent, isRaining ? "Yes" : "No");
    lastPrint = millis();
  }
}
