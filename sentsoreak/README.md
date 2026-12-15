# Sentsoreen monitorizazio-estazioa (PROG)

Tailerreko ingurumen-datuak jaso eta datu-base batean gordetzen dituen sistema.
Errubrikako **PROG (IE5)** atala: *zerbitzari aldeko atazak programatzea, sentsoreek
bidalitako datuak jaso eta DBan gordetzeko*.

## Nola funtzionatzen duen

```
Arduino UNO R4 WiFi  --- HTTP POST (JSON, WiFi) --->  zerbitzaria.js  ---> MongoDB (VM 106)
   (sentsoreak)                                       (Node.js/Express)      tungtunning.sentsoreak
```

1. **`estazioa.ino`** — Arduino-ko programa. Lau datu neurtzen ditu (tenperatura,
   hezetasuna, soinua eta mugimendua) eta 10 segundoro `POST /datuak` bidaltzen du
   WiFi bidez, JSON formatuan. Gainera LCDan erakusten ditu eta irteerak kontrolatzen
   ditu (soinu-semaforoa, haizagailua 25 °C-tik gora, lapurreta-alarma).
2. **`zerbitzaria.js`** — zerbitzari aldeko programa (Node.js). POST-a jasotzen du,
   datuak balidatzen ditu eta **MongoDB**-n gordetzen ditu `data` zigiluarekin.
   `GET /azkenak` bidez azken 20 neurketak itzultzen ditu.

## Datu-eredua (MongoDB: `tungtunning.sentsoreak`)

```json
{
  "tenperatura": 24.5,
  "hezetasuna": 48.0,
  "soinua": 312,
  "mugimendua": false,
  "data": "2026-12-15T10:00:00.000Z"
}
```

## Zerbitzaria abiarazteko

```bash
npm install
node zerbitzaria.js
```

## Probatzeko (Arduino gabe)

```bash
curl -X POST http://localhost:3000/datuak \
  -H "Content-Type: application/json" \
  -d '{"tenperatura":24.5,"hezetasuna":48,"soinua":312,"mugimendua":false}'
```

Lotura: [Jasangarritasuna](../8-jasangarritasuna.md) · [Datu-baseak](../5-datu-baseak.md)
