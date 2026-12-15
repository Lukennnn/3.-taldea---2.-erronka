# Jasangarritasuna — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** jasangarritasun plana (3 arloak eta Agenda 2030), ekipoen berrerabilera, kutsadura-aztarna eta sentsoreen monitorizazio-estazioa.
> **Araua:** egin, dokumentatu eta justifikatu; dokumentazioak benetako konfigurazioarekin bat etorri behar du.

---

## 1. Esparrua

Jasangarritasuna gaur egungo beharrak asetzea da, etorkizuneko belaunaldienak arriskuan jarri gabe (Brundtland txostena, 1987). Nazioarteko esparru nagusiak:

- **2030 Agenda** eta 17 Garapen Jasangarrirako Helburuak (GJH); Euskadin 18. helburua (euskara).
- **Parisko Akordioa** (klima-aldaketa).
- **Europako Itun Berdea** (2050erako klima-neutraltasuna).

1. erronkan ESG plana egin genuen (ingurumena, gizartea, gobernantza): birtualizazioa, paperik gabeko kudeaketa (GLPI, PDF inprimagailua), RAEE kudeatzaile baimenduekin, ergonomia, zibersegurtasun-prestakuntza eta software librea. 2. erronka honetan plana **datu errealetan** oinarritzen da: tailerrean **Arduino UNO R4 WiFi** monitorizazio-estazio bat jarri da, eta datuak **MongoDB**-n gordetzen dira (VM 106, ikus [Datu-baseak](5-datu-baseak.md)).

---

## 2. Jasangarritasun plana (hiru arloak)

### Ingurumena

| Neurria | Nola | Emaitza |
|---|---|---|
| Klimatizazio adimenduna | Tenperatura eta hezetasun sentsoreak (DHT11) 25 °C gainditzen direnean bakarrik pizten du haizagailua, eta tenperatura jaistean itzali | Aireztapena behar denean bakarrik → elektrizitate-kontsumoa **% 15 inguru** gutxiago |
| Digitalizazioa | Datu guztiak LCD pantailan erakutsi eta MongoDB-n gordetzen dira | Tailerrean ez da paperik erabiltzen datuak erregistratzeko |

### Gizartea

| Neurria | Nola | Emaitza |
|---|---|---|
| Soinu-semaforoa | Soinu sentsorea + 3 LED: **berdea** = zarata baxua, **urdina** = moderatua, **gorria** = oso altua | Langileek badakite noiz jantzi behar dituzten EPIak (belarri-babesleak) |
| Lan-eremuaren segurtasuna | Giroskopioak (MPU-6050) plakaren mugimendua detektatzen badu, bozgorailuak alarma jotzen du eta LCDan **"ALERTA ROBO"** agertzen da | Tailerreko ekipamendua lapurreten aurrean babestuta |

### Ekonomia

| Neurria | Nola | Emaitza |
|---|---|---|
| Aktiboen babesa | Giroskopioa + bozgorailua (lapurreten aurkako sistema) | Lapurretek eragingo lituzketen galera ekonomikoak saihesten dira |
| Argindarraren aurrezpena | Haizagailua 25 °C-tik gora bakarrik | Hileko argindar-faktura txikiagoa; aurreztutakoa etorkizuneko inbertsioetarako |

### Lotura Agenda 2030arekin

| GJH | Zer neurrirekin |
|---|---|
| **7** Energia garbia eta **12** Ekoizpen eta kontsumo arduratsua | Klimatizazio adimenduna (−% 15 argindarra) eta digitalizazioa (paperik ez) |
| **3** Osasuna eta ongizatea eta **8** Lan duina | Soinu-semaforoak entzumena babesten du; lan-ingurune seguruagoa |
| **9** Industria, berrikuntza eta azpiegitura | Arduino eta datu-baseak: tailerraren modernizazio teknologikoa |
| **13** Klima-ekintza | Kontsumo eta kutsadura-aztarna txikiagoa (ikus 4. atala) |
| **18** Euskara (Euskadi) | Dokumentazioa eta web orria euskaraz |

---

## 3. Ekipoen berrerabilera prozesua (ekonomia zirkularra)

Hondakin elektronikoak murrizteko eta ekipoen bizi-zikloa luzatzeko, prozesu arautu hau ezartzen da:

1. **Erosketa eta konponketa modularra:** departamentu guztietarako ekipo estandarrak erosten dira. Arduino estazioa **soldadurarik gabe** (protoboard bidez) eta **berrerabilitako kaxa** batean muntatu da: pieza bat apurtzen bada, osagai hori bakarrik ordezkatzen da.
2. **Barne-berrerabilera (kaskada-sistema):** IT edo tailerreko ordenagailu aurreratuenak berritzen direnean, lanpostu arinagoetara (administrazioa, arreta) bideratzen dira. Monitoreak eta periferikoak sailen artean berrerabiltzen dira.
3. **Desmuntatzea eta birziklapen arautua:** Arduino proiektua amaitzean, sentsoreak desmuntatu eta beste proiektuetan berrerabiltzen dira. Erabilgarri ez dauden gailuak (inprimagailuak, SAI bateriak) inbentarioan (GLPI) baja ematen zaie eta garbigune edo kudeatzaile baimendu batera eramaten dira (RAEE).

Tailerreko hondakinak (olio erabiliak, bateriak, pneumatikoak) ere kudeatzaile baimenduekin birziklatzen dira.

---

## 4. Kutsadura-aztarna

Azpiegitura informatikoaren aztarna osagaika kalkulatu da:

| Fasea | CO₂ | Osagai nagusiak |
|---|---|---|
| **Fabrikazioa** | 10,42 t guztira | 15 monitoreen LCD panelak eta metalak (4.500 kg); ordenagailuen (5 PC + 3 eramangarri) txipak eta plakak |
| **Erabilera (elektrizitatea)** | 1,52 t urtean | 24 orduz piztuta dagoen zerbitzari fisikoa (455 kg); sareko elementuak: routerra, switch-a, SAI eta NAS (351 kg) |
| **Bizitza amaiera** | 250–300 kg RAEE | SAI bateriak, zirkuitu inprimatuak eta inprimagailuen osagaiak |

**Ondorioa:** inpaktu handiena fabrikazioan dago; horregatik ekipoen bizitza luzatzea (3. atala) da neurririk eraginkorrena. Erabileran, zerbitzariak Proxmox-en birtualizatzeak (makina fisiko gutxiago) eta klimatizazio adimendunak kontsumoa murrizten dute.

---

## 5. Sentsoreen monitorizazio-estazioa

| Osagaia | Zertarako | Datua |
|---|---|---|
| Arduino UNO R4 WiFi | Mikrokontroladorea; WiFi integratua du, datuak kablerik gabe bidaltzeko | — |
| DHT11 | Tenperatura eta hezetasuna | Tenperatura, hezetasuna |
| Soinu sentsorea | Zarata maila | Soinua |
| MPU-6050 (giroskopioa/azelerometroa) | Plakaren mugimendua (lapurreta) | Mugimendua |
| 3 LED (berdea, urdina, gorria) | Soinu-semaforoa | — |
| Bozgorailua | Lapurreta-alarma | — |
| LCD 16x2 pantaila | Datuak tailerrean erakutsi | — |
| Haizagailua | Aireztapena 25 °C-tik gora | — |

Lau datu jasotzen dira (tenperatura, hezetasuna, soinua eta mugimendua), eta WiFi bidez **MongoDB**-ra bidaltzen dira (VM 106, `192.168.71.245`). Zerbitzari aldeko programak (datuak jaso eta DBan gordetzen dituena) eta Arduino-ko kodeak [`sentsoreak/`](sentsoreak/) karpetan daude (ikus [sentsoreak/README](sentsoreak/README.md)).

**Justifikazioa:** UNO R4 WiFi-k WiFi integratua du (ez da modulu gehigarririk behar) eta Arduino-ren liburutegi eta sentsoreekin bateragarria da. Protoboard-ean muntatzeak osagaiak berrerabiltzeko aukera ematen du (3. atala).

**Muntaia: DHT11, soinu sentsorea, MPU-6050, LEDak, bozgorailua, LCDa eta haizagailua Arduino UNO R4 WiFi-ra konektatuta, berrerabilitako kaxa batean:**

![](irudiak/ira-03-sentsoreak.jpg)

---

## Laburpena

- [x] Esparrua: garapen jasangarria, 2030 Agenda, Parisko Akordioa, Itun Berdea
- [x] Plana hiru arloetan (ingurumena, gizartea, ekonomia), datu errealekin
- [x] GJH guztiak neurriekin lotuta (3, 7, 8, 9, 12, 13, 18)
- [x] Ekipoen berrerabilera prozesu arautua planaren barruan
- [x] Kutsadura-aztarna osagaika (fabrikazioa, erabilera, bizitza amaiera)
- [x] Sentsoreak: 4 datu (tenperatura, hezetasuna, soinua, mugimendua) → MongoDB

---

*TungTunning · 3. taldea · Jasangarritasuna*
