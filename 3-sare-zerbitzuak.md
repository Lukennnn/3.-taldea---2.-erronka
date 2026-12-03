# Sare Zerbitzuak — Tung-Tuning

> **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** sareak eta DHCP, web zerbitzariak, HTTPS, SFTP eta DNS.

---

## 1. Sareak eta suebakia

pfSense-k hiru sare banatzen ditu:

| Sarea | IPa | Zertarako |
|-------|-----|-----------|
| WAN | 192.168.71.240 | Kanpoa |
| LAN | 192.168.1.0/24 | Barneko zerbitzariak |
| DMZ | 192.168.20.0/24 | Kanpora begirako weba |

![](irudiak/sare-eskema.png)

---

## 2. Web zerbitzariak

| Weba | Non | Sarea | Helbidea |
|------|-----|-------|----------|
| Intraneta | VM 111 | LAN | `https://192.168.71.240/intranet/` |
| GLPI | VM 111 | LAN | `https://192.168.71.240/glpi/` |
| WordPress | VM 112 | DMZ | `https://192.168.71.240:8443` |

Sarbide segurua: **HTTPS** (HTTP → HTTPS birbideratuta).

<!-- Argazkia: intraneta HTTPS-rekin eta WordPress DMZ-n. -->
![](irudiak/sz-01-webak.png)

---

## 3. Fitxategien transferentzia (SFTP)

- OpenSSH, `sftp` taldea, chroot `/srv/sftp`.
- Karpetak: `softwarea`, `gidak`, `babeskopiak`, `intranet`.
- Erabiltzaileak: luken, enol, asier.

<!-- Argazkia: FileZilla konektatuta (192.168.71.240:22). -->
![](irudiak/sz-02-sftp.png)

---

## 4. DNS (izenez sartzeko)

`intranet.3taldea.lan`, `glpi.3taldea.lan`, `webmin.3taldea.lan` → pfSense. Ikus *Sistema Eragileak*.

<!-- Argazkia: nslookup intranet.3taldea.lan. -->
![](irudiak/sz-03-dns.png)

---

## Laburpena

- [x] DHCP eta sareak suebakiarekin banatuta
- [x] Intraneta LAN-en (HTTPS)
- [ ] WordPress DMZ-ra migratu
- [x] SFTP taldeekin
- [ ] FTP anonimoa
- [x] DNS erregistroak

---

*Tung-Tuning · 3. taldea · Sare Zerbitzuak*
