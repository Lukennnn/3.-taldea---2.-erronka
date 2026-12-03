# Telelanerako VPNa (pfSense · IPsec IKEv2)

Egoera: 2026-12-03

Erronkak eskatzen duena: **telelanerako VPNa pfSense-n, autentifikazioarekin**.

| Zer | Balioa |
|---|---|
| Zerbitzaria | pfSense (VM 105), WAN `192.168.71.240` |
| Mota | IPsec **IKEv2**, Mobile Clients |
| Autentifikazioa | Erabiltzailea + pasahitza (**EAP-MSCHAPv2**) + zerbitzariaren ziurtagiria |
| Erabiltzaileak | `asier`, `luken`, `enol` |
| Bezeroen IPak | `10.10.30.0/24` |
| Sarbidea | `192.168.71.0/24` sarea → Proxmox nodoak `192.168.71.215` eta `192.168.71.216` (biak batera) |
| Zifratzea | AES-256, SHA-256, DH 14 (Windows-en lehenetsiak ere onartuta: AES-256/SHA-1/DH 2) |
| Ziurtagiriak | `VPN-CA (3taldea)` (CA) eta `VPN zerbitzaria` (SAN: `192.168.71.240`, `212.81.192.58`) |
| Bezeroa | Windows-eko VPN bezero integratua (ez da ezer instalatu behar) |

## Nola konfiguratu da

1. **CA eta zerbitzariaren ziurtagiria** sortu (System → Cert. Manager).
2. **Mobile Clients** gaitu, IP tartea `10.10.30.0/24` (VPN → IPsec → Mobile Clients).
3. **Phase 1**: IKEv2, WAN interfazea, EAP-MSCHAPv2, zerbitzariaren ziurtagiria.
4. **Phase 2**: tunnel modua, sare lokala `192.168.71.0/24`.
5. **Erabiltzaileak** (VPN → IPsec → Pre-Shared Keys, mota EAP): asier, luken, enol.
6. **Suebakia**:
   - IPsec fitxan, `10.10.30.0/24` sareari pasatzen utzi.
   - **Outbound NAT** (Hybrid): `10.10.30.0/24` → WAN helbidea. Horrela Proxmox zerbitzariek `.240`-ri erantzuten diote.

Dena script batekin egin da, Proxmox nodotik:
- [`vpn.sh`](vpn.sh): pfSense-ren kontsolan idazten du (`qm sendkey`) eta pasahitza eskatzen du.
- [`pfsense-vpn-ipsec.php`](pfsense-vpn-ipsec.php): pfSense-ren konfigurazioa aldatu eta aplikatzen du.

Emaitza: `APPLY OK`. CA-a nodoan gordeta: `/root/vpn-ca.crt`.

## Bezeroa (Windows, ezer instalatu gabe)

1. CA-a ekarri: `scp root@192.168.71.215:/root/vpn-ca.crt .`
2. PowerShell **Administratzaile** gisa: `.\vpn-bezeroa.ps1` (edo kanpotik: `.\vpn-bezeroa.ps1 -Zerbitzaria 212.81.192.58`). Ikus [`vpn-bezeroa.ps1`](vpn-bezeroa.ps1).
3. *Ezarpenak → Sarea eta Internet → VPN → 3taldea VPN → Konektatu*. Erabiltzailea: `asier` / `luken` / `enol`.
4. Proxmox: `https://192.168.71.215:8006` eta `https://192.168.71.216:8006`.

## Etxetik sartzeko (egiteke)

Etxetik egindako proba (2026-12-03): **809 errorea**. Ikastetxearen IP publikoak (`212.81.192.58`) ez ditu IPsec atakak pfSense-ra bidaltzen.
- Konponbidea: ikastetxeko sareko arduradunari eskatu **UDP 500 eta UDP 4500** atakak `192.168.71.240`-ra birbideratzeko.
- Hori egin arte, VPNa ikastetxeko saretik (71 sarea / Isard) bakarrik erabil daiteke.
