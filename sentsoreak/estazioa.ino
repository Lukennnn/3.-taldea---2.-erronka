/*
 * TungTunning - Sentsoreen monitorizazio-estazioa
 * Arduino UNO R4 WiFi
 *
 * Sentsoreak: DHT11 (tenperatura/hezetasuna), soinu sentsorea (analogikoa),
 * MPU-6050 (mugimendua/lapurreta). Irteerak: 3 LED (soinu-semaforoa),
 * bozgorailua (alarma), LCD 16x2 eta haizagailua (25 C-tik gora).
 *
 * Lau datu WiFi bidez zerbitzarira bidaltzen dira (HTTP POST, JSON),
 * eta han MongoDB-n gordetzen dira (ikus zerbitzaria.js).
 */

#include <WiFiS3.h>
#include <DHT.h>
#include <Wire.h>
#include <MPU6050.h>
#include <LiquidCrystal_I2C.h>

// ---- Konfigurazioa ----
const char* WIFI_SSID = "TungTunning";
const char* WIFI_PASS = "********";              // sarearen pasahitza
const char* ZERBITZARIA = "192.168.71.246";       // ingesta-zerbitzaria (VM)
const int   ATAKA = 3000;
const char* BIDEA = "/datuak";

// ---- Pinak ----
#define DHT_PINA   2
#define SOINU_PINA A0
#define LED_BERDEA 5
#define LED_URDINA 6
#define LED_GORRIA 7
#define BOZGORAILUA 8
#define HAIZAGAILUA 9

DHT dht(DHT_PINA, DHT11);
MPU6050 mpu;
LiquidCrystal_I2C lcd(0x27, 16, 2);
WiFiClient bezeroa;

int16_t ax0, ay0, az0;  // mugimendua neurtzeko oinarria

void wifiKonektatu() {
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  int saiakerak = 0;
  while (WiFi.status() != WL_CONNECTED && saiakerak < 20) {
    delay(500);
    saiakerak++;
  }
}

void setup() {
  Serial.begin(115200);
  pinMode(LED_BERDEA, OUTPUT);
  pinMode(LED_URDINA, OUTPUT);
  pinMode(LED_GORRIA, OUTPUT);
  pinMode(BOZGORAILUA, OUTPUT);
  pinMode(HAIZAGAILUA, OUTPUT);

  dht.begin();
  Wire.begin();
  mpu.initialize();
  lcd.init();
  lcd.backlight();

  mpu.getAcceleration(&ax0, &ay0, &az0);  // atsedenerako oinarria
  wifiKonektatu();
}

// Soinu-semaforoa: isilik -> berdea, ertaina -> urdina, zaratatsu -> gorria
void soinuSemaforoa(int soinua) {
  digitalWrite(LED_BERDEA, soinua < 300);
  digitalWrite(LED_URDINA, soinua >= 300 && soinua < 600);
  digitalWrite(LED_GORRIA, soinua >= 600);
}

// Mugimendua: oinarriarekiko aldea handia bada -> lapurreta
bool lapurretaDetektatu() {
  int16_t ax, ay, az;
  mpu.getAcceleration(&ax, &ay, &az);
  long aldea = abs((long)ax - ax0) + abs((long)ay - ay0) + abs((long)az - az0);
  return aldea > 8000;
}

void datuakBidali(float tenp, float hez, int soinua, bool mugimendua) {
  if (WiFi.status() != WL_CONNECTED) wifiKonektatu();
  if (!bezeroa.connect(ZERBITZARIA, ATAKA)) return;

  String json = "{";
  json += "\"tenperatura\":" + String(tenp, 1) + ",";
  json += "\"hezetasuna\":" + String(hez, 1) + ",";
  json += "\"soinua\":" + String(soinua) + ",";
  json += "\"mugimendua\":" + String(mugimendua ? "true" : "false");
  json += "}";

  bezeroa.println("POST " + String(BIDEA) + " HTTP/1.1");
  bezeroa.println("Host: " + String(ZERBITZARIA));
  bezeroa.println("Content-Type: application/json");
  bezeroa.println("Content-Length: " + String(json.length()));
  bezeroa.println("Connection: close");
  bezeroa.println();
  bezeroa.println(json);
  bezeroa.stop();
}

void loop() {
  float tenp = dht.readTemperature();
  float hez  = dht.readHumidity();
  int soinua = analogRead(SOINU_PINA);
  bool mugimendua = lapurretaDetektatu();

  // Irteerak
  soinuSemaforoa(soinua);
  digitalWrite(HAIZAGAILUA, tenp > 25 ? HIGH : LOW);   // aireztapena 25 C-tik gora
  if (mugimendua) tone(BOZGORAILUA, 1000, 500);        // lapurreta-alarma

  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("T:"); lcd.print(tenp, 1);
  lcd.print(" H:"); lcd.print(hez, 0); lcd.print("%");
  lcd.setCursor(0, 1);
  lcd.print(mugimendua ? "ALERTA ROBO" : "Soinua:");
  if (!mugimendua) lcd.print(soinua);

  datuakBidali(tenp, hez, soinua, mugimendua);
  delay(10000);  // 10 segundoro
}
