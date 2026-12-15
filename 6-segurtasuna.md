# Segurtasuna — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** sare diseinua, pfSense, DMZ, VPNa, kontuen segurtasuna, honeypot-a, IDS eta ahultasun-auditoria/pentest-a.
> **Araua:** egin, dokumentatu eta justifikatu; dokumentazioak benetako konfigurazioarekin bat etorri behar du.

---

## 1. Sare diseinua

![](irudiak/sare-eskema.png)

---

## 2. Suebakia (pfSense)

- LAN, WAN eta DMZ banatuta.
- DMZ → LAN **blokeatuta**, DMZ → Internet baimenduta.
- NAT: 443 → intraneta, 22 → SFTP, 21 + 40000-40010 → FTP (pasiboa), 10000 → Webmin, 8443 → WordPress.
- WAN-en ez dago "dena baimendu" araurik: NAT-ek sortutako arauak (goiko atakak bakarrik), pfSense-ren kudeaketa (HTTPS 4443, 192.168.71.0/24 saretik bakarrik) eta ping-a. VPN-aren arauak (UDP 500/4500, ESP) pfSense-k automatikoki sortzen ditu.
- pfSense-ren web kudeaketa **HTTPS**-z bakarrik (`https://192.168.71.240:4443`); HTTP (80) eskaerak HTTPS-ra birbideratzen dira.

**Justifikazioa:** printzipioa *dena ukatu, behar dena baimendu*. Kanpora begirako weba (WordPress) DMZ-n dago: norbaitek hura hausten badu, ezin du LAN-era pasa (DMZ → LAN blokeatuta). Kudeaketa-panela zifratuta dago eta ez dago 443 atakan (hori intranetarentzat da).

**Firewall → NAT → Port Forward (WAN-etik barneko zerbitzuetara):**

![](irudiak/seg-01-pfsense-nat.jpg)

**Firewall → Rules → WAN: "dena baimendu" araua desgaituta, kudeaketa eta ping-a bakarrik baimenduta (gainerakoa NAT arauen bidez):**

![](irudiak/seg-07-wan-arauak.png)

**DMZ arauak: DNS baimenduta, LAN eta suebakia blokeatuta, Internet baimenduta:**

![](irudiak/seg-01b-dmz.jpg)

**Proba: Status → System Logs → Firewall, arauek trafikoa blokeatzen dute (Default deny):**

![](irudiak/seg-06-fw-log.jpg)

---

## 3. Telelanerako VPNa

| Zer | Balioa |
|-----|--------|
| Mota | IPsec IKEv2 (pfSense) |
| Autentifikazioa | Erabiltzailea + pasahitza (asier, luken, enol) |
| Bezeroa | Windows-eko VPN bezeroa (ez da ezer instalatu behar) |
| Sarbidea | LAN (192.168.1.0/24, zerbitzariak) eta DMZ (192.168.20.0/24); beste trafikoa zuzenean (*split tunnel*) |
| Bezeroaren konfigurazioa | `vpn-bezeroa.ps1`: `Add-VpnConnection` + `Add-VpnConnectionRoute` LAN eta DMZ-rako |

> **Oharra:** etxetik sartzeko, ikastetxeak UDP 500 eta 4500 atakak pfSense-ra bideratu behar ditu.

**VPN → IPsec → Tunnels: Phase 1 (IKEv2, EAP-MSCHAPv2, AES-256) eta bi Phase 2 (LAN eta DMZ):**

![](irudiak/seg-02-vpn.png)

---

## 4. Kontuen segurtasuna (domeinua)

| Politika | Balioa |
|----------|--------|
| Pasahitzaren konplexutasuna | Aktibatuta, gutxienez 7 karaktere |
| Kontua blokeatzeko atalasea | 5 saiakera oker |
| Blokeoaren iraupena | 15 minutu |
| Kontagailua berrezartzea | 15 minutu |

**Justifikazioa:** blokeorik gabe, edonork pasahitzak proba ditzake mugarik gabe (indar gordinaren erasoa). 5 saiakeraren ondoren kontua 15 minutuz blokeatzen da.

---

## 5. Honeypot-a (makina zaurgarria)

| Zer | Balioa |
|---|---|
| Makina | VM 102 `honeypot` (Ubuntu 26.04, Docker) |
| Sarea | DMZ (`vmbr2`), IPa `192.168.20.22` |
| Zerbitzu irekiak | 22, 2222 (SSH faltsua, "OpenSSH Debian" iragartzen du), 23, 80, 443, 3306, 3389 (zerbitzu faltsuak, erasotzailea erakartzeko) |
| Kanpora irten | **EZ**: pfSense-ko DMZ arau batek honeypot-etik irteten den guztia blokeatzen du (Internet, LAN eta suebakia), eta log-ean gordetzen du |
| LAN-etik sartu | **BAI**: LAN-eko "Default allow LAN to any" arauari esker (proba: `ping 192.168.20.22` LAN-etik → 3/3 erantzun; 22 eta 2222 atakak irekita) |

**Justifikazioa:** honeypot-a erasotzaileak erakartzeko makina zaurgarria da. Norbaitek hura hartzen badu, ezin du handik beste inora jo (ez Internetera, ez LAN-era). Horregatik bere araua DMZ-ko beste guztien **gainean** dago (pfSense-k goitik behera aplikatzen ditu arauak, eta lehenengoak balio du). LAN-etik, berriz, sar daiteke, auditoria eta frogak egiteko.

**Firewall → Rules → DMZ: honeypot-aren blokeo-araua lehenengoa:**

![](irudiak/seg-08-honeypot-arauak.png)

**Proba: honeypot-a Internetera irten nahian (NTP, 123/UDP) eta pfSense-k blokeatuta (Status → System Logs → Firewall):**

![](irudiak/seg-09-honeypot-blokeatuta.png)

---

## 6. IDS (Suricata)

pfSense-n **Suricata** (IDS) WAN interfazean (`em0`), **ET Open** arauekin (scan, exploit, dos, web_server…). Arauak egunero eguneratzen dira. IDS moduan dago (alertak), ez du trafikoa blokeatzen.

**Suricata martxan WAN-en (`suricata -i em0`):**

![](irudiak/seg-03-ids.png)

**Services → Suricata: WAN (em0) interfazea martxan (egoera berdea):**

![](irudiak/seg-05-suricata.jpg)

### IDS-a DMZ-n: honeypot-aren erasoak nondik datozen

Honeypot-ak erasoa erakartzen du; IDS-ak **nork eta nondik** erasotzen duen erregistratzen du. Horretarako Suricata bigarren interfaze batean gehitu da:

| Interfazea | Zer zaintzen du | Arauak |
|---|---|---|
| WAN (`em0`) | Kanpoko mehatxuak | ET Open: attack_response, dos, exploit, scan, web_server |
| DMZ (`em2`) | Barneko mehatxuak eta honeypot-a | ET Open (berdinak) + **arau propioak** (`custom.rules`) |

**Arau propioak (Services → Suricata → DMZ → Rules → `custom.rules`):** honeypot-a ez da ezertarako erabiltzen, beraz hara doan konexio oro susmagarria da.

```
alert tcp any any -> 192.168.20.22 any (msg:"HONEYPOT: TCP konexioa honeypot-era"; flags:S; classtype:attempted-recon; sid:9000001; rev:1;)
alert icmp any any -> 192.168.20.22 any (msg:"HONEYPOT: ping honeypot-era"; itype:8; classtype:attempted-recon; sid:9000002; rev:1;)
alert tcp any any -> 192.168.20.22 [22,2222] (msg:"HONEYPOT: SSH saiakera honeypot-era"; flow:to_server,established; content:"SSH-"; depth:4; classtype:attempted-admin; sid:9000003; rev:1;)
```

| Araua | Zer detektatzen du |
|---|---|
| `9000001` | Edozein ataka ireki nahi (SYN): ataka-eskaneatzea |
| `9000002` | Ping-a (makina bizirik dagoen begiratzea) |
| `9000003` | SSH saio-hasiera saiakera (22 eta 2222; 2222-k Debian SSH faltsu bat erakusten du) |

**Suricata martxan bi interfazeetan (WAN eta DMZ):**

![](irudiak/seg-11-suricata-wan-dmz.png)

**Proba (eraso simulazioa):** LAN-eko ekipo batetik (WServer, `192.168.1.2`) honeypot-a eskaneatu zen: ping-a, 21, 22, 23, 80, 443, 2222, 3306 eta 3389 atakak eta hiru SSH saiakera 2222-ra. Honeypot-ak zerbitzu faltsuekin erantzun zuen, eta Suricata-k **21 alerta** sortu zituen. Alerta bakoitzean ikusten da erasotzailearen IPa (`192.168.1.2`), ataka eta eraso mota:

![](irudiak/seg-10-ids-honeypot-alertak.png)

**Justifikazioa:** honeypot-ak erasoa bere gain hartzen du (ezin du inora irten, ikus 5. atala) eta IDS-ak erasotzailea identifikatzen du. Horrela badakigu sareko zein ekipo dagoen arriskuan edo erasoka ari den. IDS moduan dago (alertak bakarrik), benetako trafikoa ez blokeatzeko.

---

## 7. Ahultasun-auditoria eta pentest-a (HACK)

Honeypot-a (makina zaurgarria) eta enpresako zerbitzariak auditatu ditugu, **kutxa zuriko** ikuspegitik (sareko ezagutza osoarekin). LAN-eko ekipo bat erabili dugu lan-estazio gisa (`192.168.1.22`), klaseko tresnekin: **nmap** (informazio bilketa) eta **hydra** (ustiapena).

### Fase 1 — Helburuak eta mugak

| Elementua | Zehaztapena |
|---|---|
| Helburua | Honeypot-aren eta zerbitzarien ahultasunak aurkitu eta sailkatu, eta erasoak defendatzeko neurriak proposatu |
| Esparrua (scope) | Honeypot-a (`192.168.20.22`, DMZ) eta LAN zerbitzariak: pfSense (`192.168.1.1`), WServer (`192.168.1.2`), intraneta (`192.168.1.22`) |
| Mugak | Ekoizpen-zerbitzariak ez dira eraso-probaz hondatu behar; ustiapen-probak honeypot-ean soilik egin dira (horretarako prestatua) |
| Mota | Kutxa zuria (white box): sistemen ezagutza osoa dugu |

### Fase 2 — Informazio bilketa (nmap)

Ataka guztiak eta zerbitzuen bertsioak eskaneatu ditugu (`nmap -sS -sV -p-`), eta autentifikazio-metodoak NSE scriptekin.

**Honeypot-a (`192.168.20.22`):** bi SSH zerbitzu ditu — `22` ataka Ubuntu-ren kudeaketa erreala da, eta `2222` ataka **Debian SSH faltsu bat** (amua, erasotzailea erakartzeko). Biek **pasahitza bidezko sarbidea** onartzen dute.

![](irudiak/seg-12-nmap-honeypot.png)

**Enpresako zerbitzariak (LAN):**

| Zerbitzaria | Ataka irekiak (nmap) |
|---|---|
| pfSense `192.168.1.1` | 53 (DNS Unbound), 80 (web kudeaketa) |
| WServer `192.168.1.2` | 22 (SSH), 53 (DNS), 135/139/445 (SMB), 3389 (RDP) |
| Intraneta `192.168.1.22` | 21 (FTP vsftpd), 22 (SSH), 80/443 (Apache), 3306 (MySQL 8.4) |

### Fase 3 — Larritasunaren araberako analisia eta sailkapena

| Ahultasuna | Non | Larritasuna | Arrisku-azalpena |
|---|---|---|---|
| SSH pasahitzez + kredentzial ahulak | Honeypot `2222` | **Altua** | Indar-gordinarekin sartu daiteke (`root:admin`) |
| Debian SSH bertsio zaharra (9.2) | Honeypot `2222` | Ertaina | Bertsio zaharrak ahultasun ezagunak izan ditzake |
| SMB agerian (445) + RDP (3389) | WServer | Ertaina | Zerbitzu arriskutsuak; LAN barruan baino ez egon behar |
| MySQL agerian (3306) | Intraneta | Ertaina | DBra sare osotik iristen da; LAN-era mugatu behar |
| FTP (21, zifratu gabe) | Intraneta | Baxua | FTP anonimoa; kredentzialik gabeko edukia soilik |

### Pentest-a: ustiapena, post-ustiapena eta defentsa

**Ustiapena (exploitation).** `hydra`-rekin SSH indar-gordineko erasoa egin dugu honeypot-aren `2222` atakan, erabiltzaile eta pasahitz-zerrenda txiki batekin. Emaitza: **kredentzial baliodun bat aurkitu da (`root:admin`)** — sarbidea lortu da. Alderantziz, kudeaketako SSH errealean (`22`) eraso berak **ez du funtzionatu** (0 pasahitz baliodun): pasahitz sendoa du.

![](irudiak/seg-13-hydra-lan.png)

Egindako probak (gutxienez 3, bat arrakastatsua):

| # | Proba | Tresna | Emaitza |
|---|---|---|---|
| 1 | Autentifikazio-metodoen azterketa | nmap NSE | Pasahitza gaituta (ahultasuna berretsita) |
| 2 | SSH indar-gordina honeypot `2222` | hydra | ✅ **Arrakasta** (`root:admin`) |
| 3 | SSH indar-gordina kudeaketa `22` | hydra | ❌ Huts (pasahitz sendoa) |

**Post-ustiapena.** Behin honeypot-ean sartuta, erasotzaileak makina kontrolpean hartuko luke; baina honeypot-a **isolatuta dago**: ezin du DMZ-tik irten (ez Internetera, ez LAN-era; ikus 5. atala), beraz ezin du erasoa sarean hedatu, eta Suricata IDS-ak saiakera guztiak erregistratu ditu (ikus 6. atala, erasotzailearen IParekin).

**Defentsa-neurriak (proposamena):**

- SSH-n **pasahitza desgaitu** eta **gako publikoa (SSH key)** bakarrik erabili; `root`-en saio-hasiera debekatu (`PermitRootLogin no`).
- **Fail2ban** instalatu, indar-gordineko saiakerak IPz blokeatzeko.
- Zerbitzu arriskutsuak (SMB, RDP, MySQL) **LAN-era mugatu** suebakian, eta kanpora inoiz ez atera.
- Softwarea **eguneratuta** eduki (SSH eta zerbitzuen bertsio berriak).
- IDS-a (Suricata) martxan mantendu, erasoak garaiz detektatzeko.

---

## Laburpena

- [x] Sare diseinu egokia
- [x] Suebakiak martxan (LAN, DMZ, NAT)
- [x] WAN-en "dena baimendu" araurik ez; kudeaketa HTTPS-z
- [x] Telelanerako VPNa
- [x] Kontuak blokeatzeko politika (5 saiakera / 15 min)
- [x] Honeypot-a DMZ-n: kanpora irten ezin, LAN-etik atzigarri
- [x] IDS (Suricata) martxan WAN-en eta DMZ-n; honeypot-aren erasoak detektatuta (erasotzailearen IPa)
- [x] Ahultasun-auditoria 3 fasetan (nmap) eta pentest-a honeypot-ean (hydra: `root:admin`) + defentsa-neurriak

---

*TungTunning · 3. taldea · Segurtasuna*
