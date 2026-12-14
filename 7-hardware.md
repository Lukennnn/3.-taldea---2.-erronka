# Hardwarea — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** CPD-a, SAI-a eta *hot-swap* gailuak, berreskuratze-irudiak, lizentziak eta ikusmen murriztuko langileen lanpostuak.
> **Araua:** egin, dokumentatu eta justifikatu; dokumentazioak benetako konfigurazioarekin bat etorri behar du.

---

## 1. CPD-a eta SAI-a

**Zer dago CPD-an:**
- Bi zerbitzari fisiko (Proxmox klusterra, `proxmox` eta `3taldea` nodoak).
- Switch-a.
- NAS-a (babeskopiak).

**CPD-aren eskakizunak:**

| Arloa | Eskakizuna |
|---|---|
| Kokapena | Gela itxia, giltzarekin; sarbidea IT-ko langileentzat bakarrik |
| Klimatizazioa | 18–27 °C eta % 40–60 hezetasuna; aire girotua etengabe |
| Elektrizitatea | Linea bereizia, SAI-a eta lurreko konexioa |
| Suteak | Ke-detektagailua eta CO₂ / gas itzalgailua (ez urarekin) |
| Antolaketa | Rack-a, kableak etiketatuta, zerbitzarien artean aire-fluxua |

**SAI-a:**
- **Kontsumoa:** bi zerbitzari (~300 W bakoitza) + switch-a + NAS-a ≈ **800 W**.
- **Aukeratutakoa:** **1500 VA / 1000 W**, *line-interactive* edo *online* motakoa, **10–15 minutuko** autonomiarekin.
- **Itzaltze automatikoa:** SAI-a USB bidez konektatzen da, eta **NUT**-ek (*Network UPS Tools*) Proxmox nodoak ordenan itzaltzen ditu bateria agortu baino lehen. Horrela ez da Ceph-eko daturik galtzen.
- **Itzaltze-ordena:** lehenik makina birtualak, gero NAS-a eta azkenik Proxmox nodoak.

**SAI motak eta tentsio-egonkorgailuak:**

| Mota | Nola babesten du | TungTunning-en |
|---|---|---|
| *Offline (standby)* | Argia joatean bateriara pasatzen da (4–10 ms) | Ez |
| *Line-interactive* + AVR | Tentsio-igoerak eta -jaitsierak AVR-arekin zuzentzen ditu, bateria erabili gabe | Administratzaileen PCak |
| *Online* (bihurketa bikoitza) | Irteera beti inbertsoretik: 0 ms, tentsio garbia | CPD-ko rack-a |

Tentsio-egonkorgailu (AVR) hutsak gorabeherak zuzentzen ditu, baina ez du itzalaldietan babesten. Bulegoko PC arruntak sobretentsio-babesa duen regleta batera konektatzen dira.

**Etxeko hardwarea eta enpresakoa:**

| Ezaugarria | Etxeko PCa | Enpresako zerbitzaria |
|---|---|---|
| Memoria | DDR arrunta | ECC (akatsak zuzentzen ditu) |
| Elikadura | Iturri bakarra | 2 iturri erredundante, *hot-swap* |
| Diskoak | Barnean, torlojuz | Aurrealdeko *hot-swap* badiak, RAID-ean |
| Kudeaketa | Ez dago | iDRAC / IPMI: urrunetik piztu eta kontsola |
| Erabilera | Egunean 8 h | 24/7 |

Hardware berezia behar dute: datu-baseek eta birtualizazioak (ECC eta RAM asko), fitxategi-zerbitzariek (RAID eta *hot-swap* diskoak) eta 24/7 zerbitzuek (iturri erredundanteak eta SAI-a).

**Beroan alda daitezkeen gailuak (*hot-swap*):**

| Gailua | Teknologia | Non |
|---|---|---|
| Diskoak (*caddy*-an) | SATA AHCI / SAS | NAS-a (RAID 5) eta zerbitzariak |
| Elikadura-iturriak | PSU 1+1 erredundantea | Zerbitzariak |
| SAI-aren bateriak | Bateria-pakete aldagarriak | CPD-ko SAI-a |
| Kanpoko diskoak | USB 3.2 | Kopien txandaketa |

Disko bat aldatzeko: UEFI-n AHCI eta *Hot-Plug* gaituta, diskoa sistema eragilean lineaz kanpo jarri, atera eta berria sartu. RAID-ak bere kabuz berreraikitzen du (*resync*), zerbitzua eten gabe.

---

## 2. Berreskuratze-irudiak

**Zerbitzariak:** Proxmox-ek makina osoaren irudia egiten du (**vzdump**, *snapshot* modua, makina gelditu gabe):

| Lana | Noiz | Zer | Non | Gordetzea |
|---|---|---|---|---|
| Asterokoa | igandero 00:00 | 105 pfSense, 111 intraneta/GLPI/SFTP, 112 WordPress (DMZ) | `local` (proxmox nodoa) | azken 2ak |
| Egunerokoa | egunero 02:00 | VM guztiak, baita 104 WServer (DC) eta 113 ENPRESA2-DC ere | `nas` (CIFS) | biltegiaren arabera |

> NAS-a itzalita badago, eguneroko lanak huts egiten du (`could not activate storage 'nas'`). Horregatik zerbitzari nagusien kopia `local`-en ere gordetzen da.

**Berreskuratu:** *Storage → local → Backups* → irudia aukeratu → **Restore**. Makina berdina edo ID berri bat sortzen da, eta ez da ezer instalatu behar.

**Bezeroak:**
- Bezero mota bakoitzerako (IT, bulegoa, tailerra, irisgarritasuna) **irudi bat** egiten da, ekipo bat prestatu ondoren (SE + softwarea + domeinua).
- Irudia NAS-ean gordetzen da, Windows-en *Copia de seguridad (imagen del sistema)* edo Clonezilla bidez.
- Ekipo bat hondatzean, irudia berrezartzen da eta minutu gutxitan lanean dago.

| Metodoa | Zer da | Denbora ekipoko | Noiz |
|---|---|---|---|
| Instalazio estandarra | SE-a ISO-tik, gero driverrak eta aplikazioak banan-banan | 2–3 h | Lehen ekipoa, irudia sortzeko |
| Aurreinstalazioa (OEM) | Fabrikatzaileak instalatutako SE-a | ~30 min | Ekipo bakarra, irudirik gabe |
| Irudia | Disko osoaren kopia, aplikazio eta konfigurazioarekin | 10–15 min | Ekipo asko berdin prestatzeko eta matxuren ondoren |

Domeinuko ekipoek SID bakarra behar dute; horregatik irudia hartu aurretik Windows orokortzen da: `sysprep /generalize /oobe /shutdown`.

**Abio-sekuentziak eta partizio-tresnak:**

| Abioa | Nola aktibatu | Erabilera |
|---|---|---|
| Diskoa (lehenetsia) | UEFI-ko abio-ordena | Eguneroko abioa |
| USB | F12 / F11 abio-menua | Clonezilla, instalazioak |
| Sarea (PXE) | Abio-menua | Irudiak saretik |
| Windows RE | 3 abio huts edo `reagentc /boottore` | Windows-en berreskuratzea |

| Tresna | SE-a | Adibidea |
|---|---|---|
| Disko-kudeaketa | Windows (grafikoa) | Bolumena txikitu, partizioa sortu |
| `diskpart` | Windows (komandoa) | `select disk 1` → `clean` → `convert gpt` → `create partition primary` |
| GParted | Linux / Clonezilla | Partizioen tamaina aldatu irudia berrezarri ondoren |
| `lsblk` / `parted` | Linux (komandoa) | `lsblk -f`, `parted /dev/sdb mklabel gpt` |

**Datacenter → Backup: bi lanak (asterokoa `local`-era eta egunerokoa `nas`-era):**

![](irudiak/hw-02a-backup-lanak.jpg)

**`local` biltegiko irudiak (105, 111, 112), bi asteetakoak:**

![](irudiak/hw-02b-irudiak.jpg)

---

## 3. Ekipoak, softwarea eta lizentziak

### GLPI (inbentarioa)

- GLPI 12: `https://192.168.71.240/glpi/` (VM 111). Intranetaren **GLPI** botoitik ere irekitzen da.
- **Entitateak:** `TungTunning` eta `ENPRESA2` (erositako enpresa).
- **Erabiltzaileak:**
  - AD-tik inportatuak (LDAP, `glpi-ldap` kontuarekin).
  - Lokalak: `asier`, `luken` eta `enol` (Super-Admin), intranetako pasahitz berarekin.
- **Taldeak:** IT, Finantzak, Arreta, Tailerra eta Marketin. Ekipo bakoitzak bere saila du, eta IT da talde teknikoa.
- **Inbentario automatikoa:**
  - **GLPI Agent 1.21** WServer-en instalatuta, astero (168 h).
  - Agenteak `glpi-agent` erabiltzailearekin autentifikatzen dira (*Basic auth*), ez edonork.

**Enpresaren ekipoak (simulazioa):** inbentario-fitxategiekin inportatuak (*Administrazioa → Inbentarioa → Importar desde archivo*), agente batek bidaliko balitu bezala.

| Saila | Ekipoak | SE |
|---|---|---|
| IT | TT-IT-01, TT-IT-02 | Windows 11 Pro / Ubuntu 24.04 |
| Finantzak | TT-FIN-01, TT-FIN-02 | Windows 11 Pro |
| Arreta (ikusmen murriztua) | TT-ARR-01, TT-ARR-02 (NVDA + ZoomText) | Windows 11 Pro |
| Tailerra | TT-TAL-01, TT-TAL-02 | Windows 10 Pro |
| Marketin | TT-MKT-01 | Windows 11 Pro |
| ENPRESA2 | E2-PC-01, E2-PC-02 | Windows 10 Pro |

**Ordenagailuak GLPI-n (WServer erreala + simulatutako ekipoak):**

![](irudiak/glpi-01-ordenagailuak.jpg)

**Agenteak (azken kontaktua eta `TungTunning` etiketa):**

![](irudiak/glpi-02-agenteak.jpg)

---

### Lizentziak (ekipo simulatuen softwarea, GLPI-tik)

| Softwarea | Mota | Ekipoak | Libre ordezkoa |
|---|---|---|---|
| Windows 11 / 10 Pro | Jabeduna (OEM, ekipoarekin) | 10 | Ubuntu (TT-IT-02-k erabiltzen du) |
| Microsoft Office Hasiera eta Enpresa 2021 | Jabeduna (ordainketa bakarra) | 8 | LibreOffice (ekipo guztietan instalatuta) |
| Adobe Photoshop 2025 | Jabeduna (harpidetza) | 1 (Marketin) | GIMP, Inkscape |
| ZoomText Fusion | Jabeduna | 2 (Arreta) | NVDA (doakoa) eta Windows-en Lupa |
| A3 Contabilidad | Jabeduna (harpidetza) | 2 (Finantzak) | — |
| Autel / ECM Titanium | Jabeduna (diagnosi-hardwarearekin) | 2 (Tailerra) | — |
| Firefox, 7-Zip, LibreOffice, NVDA, PuTTY, Wireshark | Librea / doakoa | denak | — |

**Ondorioa:**
- Software librea erabiltzen da lana bera egiten duen guztietan: ofimatika, nabigatzailea, irudiak eta pantaila-irakurgailua.
- Jabeduna sail bakoitzak behar duenean bakarrik: kontabilitatea, tailerreko diagnosia eta irisgarritasun aurreratua.
- Lizentziak GLPI-n kontrolatzen dira: *Kudeaketa → Lizentziak*, softwareari lotuta.

---

## 4. Ikusmen murriztuko langileen lanpostuak

Arretako bi langileek ikusmen murriztua dute: **TT-ARR-01** eta **TT-ARR-02**.

**Hardwarea:**
- 27" monitorea, besoarekin (altuera eta distantzia egokitzeko).
- Tekla handiko teklatua, kontraste handikoa.
- Entzungailuak, pantaila-irakurgailua beste langileei traba egin gabe entzuteko.
- Lanpostuan argi zuzena, islarik gabe.

**Windows-en irisgarritasun-aukerak (*Configuración → Accesibilidad*):**

| Aukera | Konfigurazioa |
|---|---|
| Testuaren tamaina | % 150 |
| Lupa | Gaituta (`Win` + `+`), % 200, pantaila osoa |
| Kontraste-gaiak | *Desierto* edo *Atardecer* |
| Saguaren erakuslea | Handia eta horia |
| Narratzailea / NVDA | NVDA saioa hastean abiarazten da |

**Software gehigarria:**
- **NVDA**: pantaila-irakurgailu librea.
- **ZoomText Fusion**: handigailua eta irakurgailua batera.

Biak GLPI-ko inbentarioan agertzen dira ekipo horietan.

---

## Laburpena

- [x] CPD-aren eskakizunak eta SAI-a (motak, AVR, itzaltze-ordena)
- [x] Etxeko eta enpresako hardwarea, *hot-swap* gailuak
- [x] Abio-sekuentziak eta partizio-tresnak
- [x] Berreskuratze-irudiak (zerbitzariak, Proxmox vzdump)
- [x] GLPI: ekipoak, taldeak, erabiltzaileak eta asteroko inbentarioa
- [x] Lizentzien txostena
- [x] Lanpostuen egokitzapena

---

*TungTunning · 3. taldea · Hardwarea*
