# Segurtasuna — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** sare diseinua, pfSense, DMZ, VPNa eta IDS.
> **Araua:** egin, dokumentatu eta justifikatu; dokumentazioak benetako konfigurazioarekin bat etorri behar du.

---

## 1. Sare diseinua

![](irudiak/sare-eskema.png)

---

## 2. Suebakia (pfSense)

- LAN, WAN eta DMZ banatuta.
- DMZ → LAN **blokeatuta**, DMZ → Internet baimenduta.
- NAT: 443 → intraneta, 22 → SFTP, 10000 → Webmin, 8443 → WordPress.

**Justifikazioa:** printzipioa *dena ukatu, behar dena baimendu*. Kanpora begirako weba (WordPress) DMZ-n dago: norbaitek hura hausten badu, ezin du LAN-era pasa (DMZ → LAN blokeatuta).

**Firewall → NAT → Port Forward (WAN-etik barneko zerbitzuetara):**

![](irudiak/seg-01-pfsense-nat.jpg)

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

<!-- Argazkia: VPN → IPsec (Phase 1/2) eta Windows-eko konexioa. -->
![](irudiak/seg-02-vpn.png)

---

## 4. IDS (Suricata)

pfSense-n **Suricata** (IDS) WAN interfazean (`em0`), **ET Open** arauekin (scan, exploit, dos, web_server…). Arauak egunero eguneratzen dira. IDS moduan dago (alertak), ez du trafikoa blokeatzen.

**Suricata martxan WAN-en (`suricata -i em0`):**

![](irudiak/seg-03-ids.png)

**Services → Suricata: WAN (em0) interfazea martxan (egoera berdea):**

![](irudiak/seg-05-suricata.jpg)

---

## Laburpena

- [x] Sare diseinu egokia
- [x] Suebakiak martxan (LAN, DMZ, NAT)
- [x] Telelanerako VPNa
- [x] IDS (Suricata) martxan

---

*TungTunning · 3. taldea · Segurtasuna*
