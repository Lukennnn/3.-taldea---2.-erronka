# 3. taldea (Tung-Tuning) · 2. erronka — Dokumentazio teknikoa

Egoera: 2026-12-03 (arratsaldea)

![Sare-eskema](sare-eskema.png)

## Edukia

1. [Sarea eta makinak](#1-sarea-eta-makinak)
2. [Proxmox klusterra eta Ceph](#2-proxmox-klusterra-eta-ceph)
3. [pfSense suebakia (LAN, DMZ, NAT)](#3-pfsense-suebakia)
4. [Intraneta (web + datu-basea)](#4-intraneta)
5. [GLPI](#5-glpi)
6. [SFTP](#6-sftp)
7. [Babeskopiak (cron) eta Webmin](#7-babeskopiak-cron-eta-webmin)
8. [Windows Server: AD, DFS, ataza programatuak](#8-windows-server)
9. [MongoDB (Arduino sentsoreak)](#9-mongodb)
10. [WordPress DMZ-n](#10-wordpress-dmz-n)
11. [Nola sartu (laburpena)](#11-nola-sartu)
12. [Egoera](#12-egoera)

---

## 1. Sarea eta makinak

| Sarea | Tartea | Proxmox bridge | pfSense |
|---|---|---|---|
| Kanpokoa (WAN) | `192.168.71.0/24` (gw `.254`) | `vmbr0` | em0 `192.168.71.240` |
| LAN (barnekoa) | `192.168.1.0/24` | `vmbr1` | em1 `192.168.1.1` |
| DMZ | `192.168.20.0/24` | `vmbr2` | em2 `192.168.20.254` |
| Corosync | `10.10.10.0/24` | — | — |
| Ceph | `10.10.20.0/24` | — | — |

| VM | Izena | Sarea / IP | Zertarako |
|---|---|---|---|
| 104 | WServer | `192.168.71.251` | Windows Server 2019: AD (`3taldea.lan`), DNS, DHCP, DFS, ataza programatuak |
| 105 | pfsense-suebakia | WAN `.71.240` · LAN `.1.1` · DMZ `.20.254` | Suebakia eta NAT |
| 106 | windows-mongodb | `192.168.71.245` | MongoDB (sentsoreen datuak) |
| 111 | intranet-web-glpi-sftp | `192.168.1.22` | Ubuntu 26.04: Intraneta, GLPI, SFTP, cron babeskopia, Webmin |
| 112 | wordpress-dmz | `192.168.20.21` | WordPress (DMZ) |

Abioa automatikoa (`onboot=1`): 105 → 111/104 → 106.

## 2. Proxmox klusterra eta Ceph

- Nodoak: `proxmox` `192.168.71.215` (PVE 8.4) eta `3taldea` `192.168.71.216` (PVE 9.2).
- Kudeaketa: `https://192.168.71.215:8006` (root@pam).
- Ceph (Squid 19.2): monitorea `proxmox`-en, manager-ak bi nodoetan (aktiboa + standby).
  - OSD-ak: `osd.0` (proxmox, 15 GB) eta `osd.1` (3taldea, 1 TB).
  - Pool-a `ceph-pool` (size 2 / min 1), Proxmox-en biltegi gisa gehituta.
- Egiaztapena: `ceph -s` → `HEALTH_OK`.

## 3. pfSense suebakia

- Interfazeak: WAN (em0), LAN (em1), DMZ/OPT1 (em2).
- DMZ arauak: DMZ → LAN **blokeatuta**, DMZ → Internet **baimenduta**.
- **Telelanerako VPNa**: IPsec IKEv2, erabiltzaile/pasahitzarekin (asier, luken, enol). Bezeroek `10.10.30.0/24` tarteko IP bat jasotzen dute eta Proxmox sarera (`192.168.71.0/24`) sartzen dira. Xehetasunak: [vpn/README.md](vpn/README.md).

| NAT (port forward) | Helburua | Zertarako |
|---|---|---|
| WAN:443 | `192.168.1.22:443` | Intraneta HTTPS |
| WAN:22 | `192.168.1.22:22` | SFTP |
| WAN:10000 | `192.168.1.22:10000` | Webmin |
| WAN:8443 | `192.168.20.21:443` | WordPress (DMZ) |

## 4. Intraneta

- Zerbitzaria: VM 111, Apache2 + PHP + MySQL, HTTPS (auto-sinatutako ziurtagiria, HTTP → HTTPS birbideratuta).
- Kodea: `/var/www/html/intranet` (klaseko "Nola sortu web aplikazio bat" egitura).

```
intranet/
├── index.html
├── css/estiloa.css
├── js/app.js          ($.ajax deiak)
└── PHP/
    ├── login/index.php    (SELECT)
    ├── getAll/index.php   (SELECT iruzkinak)
    └── insert/index.php   (INSERT iruzkina)
```

- Datu-basea: `intranet_db` (taulak `erabiltzaileak`, `iruzkinak`).
  - Webak `intranet_web@localhost` erabiltzailea erabiltzen du, `SELECT` eta `INSERT` baimenekin bakarrik.
- Erabiltzaileak: Luken, Enol, Asier.
- Funtzioak: saioa hasi, iruzkinak irakurri/idatzi, GLPI-rako esteka.

## 5. GLPI

- GLPI 12 VM 111-n (`/var/www/glpi`, Apache Alias `/glpi`), datu-basea `glpi`.
- Erabiltzaileak: Asier, Luken, Enol (Super-Admin).

## 6. SFTP

- OpenSSH `internal-sftp`, `sftp` taldea, chroot `/srv/sftp`.
- Karpetak: `softwarea`, `gidak`, `babeskopiak`, `intranet`.
- Erabiltzaileak: `luken`, `enol`, `asier`.

## 7. Babeskopiak (cron) eta Webmin

| Non | Noiz | Scripta | Zer |
|---|---|---|---|
| VM 111 (intraneta) | `0 22 * * *` | `/root/scripts/babeskopia-intranet.sh` | `intranet_db` (`mysqldump`) + web-fitxategiak (`tar.gz`) → `/srv/sftp/babeskopiak/` (SFTP bidez deskargagarriak), 7 egun gordeta. Log-a: `/var/log/babeskopia-intranet.log` |
| Nodoa `proxmox` | `0 22 * * *` | `/root/scripts/babeskopia.sh` | `/etc/pve` + sare-konfigurazioa → `/root/babeskopiak/` |
| Nodoa `proxmox` | `*/30 * * * *` | `/root/scripts/ceph-egoera.sh` | `ceph health` → `/var/log/ceph-egoera.log` |

Webmin 2.600 VM 111-n: cron-ak web bidez kudeatzeko (*System → Scheduled Cron Jobs*).

## 8. Windows Server

- Windows Server 2019, domeinua `3taldea.lan`. Rolak: AD DS, DNS, DHCP, File Server, DFS.
- **DFS** izen-espazioa: `\\3taldea.lan\Partekatuak`.
  - Karpeta `Langileak` → `C:\Datuak\Langileak`.
- **Ataza programatuak** (Task Scheduler, `SYSTEM`):

| Ataza | Noiz | Zer |
|---|---|---|
| `Babeskopia-Langileak` | egunero 22:30 | `C:\Datuak\Langileak` → `C:\Babeskopiak\Langileak-DATA.zip` |
| `Antibirusa-Eskaneoa` | egunero 23:00 | Windows Defender: sinadurak eguneratu + eskaneo azkarra → `C:\Scripts\antibirusa.log` |

Xehetasunak eta egiaztapenak: [SEA-KP1.md](SEA-KP1.md).

## 9. MongoDB

- VM 106 (Windows 11, `192.168.71.245`, domeinuan), MongoDB 9.0 + Compass instalatuta.
- Arduino sentsoreen datuak jasotzeko prest; konfigurazioa taldekide batek egiten du.

## 10. WordPress DMZ-n

- VM 112 `wordpress-dmz` (`192.168.20.21`), WordPress instalatuta.
- Kanpotik: `https://192.168.71.240:8443`.
- **Zain:** aurreko erronkako webgunea migratzea (`wordpress_db` + `wp-content`).

## 11. Nola sartu

| Zer | Helbidea / bidea |
|---|---|
| Proxmox | `https://192.168.71.215:8006` |
| Intraneta | `https://192.168.71.240/intranet/` |
| GLPI | `https://192.168.71.240/glpi/` (edo intranetako esteka) |
| SFTP | `sftp <erabiltzailea>@192.168.71.240` (FileZilla: SFTP, 22 ataka) |
| Webmin | `https://192.168.71.240:10000` → System → Scheduled Cron Jobs |
| WordPress | `https://192.168.71.240:8443` |
| DFS | Domeinuko PC batetik: `\\3taldea.lan\Partekatuak` |
| Windows atazak | VM 104 → *Programador de tareas* → `Babeskopia-Langileak`, `Antibirusa-Eskaneoa` |
| Cron | VM 111 edo `proxmox` nodoa: `sudo crontab -l` |
| VPN | Windows-eko VPN bezeroa → `192.168.71.240` (IKEv2, asier/luken/enol) · [vpn/README.md](vpn/README.md) |

## 12. Egoera

| Atala | Egoera |
|---|---|
| Proxmox klusterra + Ceph | ✅ |
| pfSense (LAN, DMZ, NAT) | ✅ |
| Intraneta (login, iruzkinak, HTTPS) | ✅ |
| GLPI | 🟡 Instalatuta, web instalatzailea amaitzeke |
| FTP anonimoa | ⬜ Egiteke |
| Proxmox failover proba | ⬜ Egiteke |
| SFTP | ✅ |
| Cron babeskopiak + Webmin | ✅ |
| DFS + Windows atazak (babeskopia, antibirusa) | ✅ |
| Telelanerako VPNa (pfSense IPsec IKEv2) | 🟡 Eginda; etxetik sartzeko ikastetxeak UDP 500/4500 ireki behar ditu |
| Proxmox babeskopiak (vzdump, igandero) | ✅ |
| DNS erregistroak (A, CNAME, MX, tungtuning.eus) | ✅ |
| RDP (Windows Server) | ✅ |
| IDS (Suricata pfSense-n) | 🟡 Instalatuta, konfiguratzeke |
| jQuery lokalean (WAE KP2) | 🟡 Egiteke (sudo) |
| Konfiantza-harremana (2. enpresa) | ⬜ Egiteke |
| MongoDB | 🟡 Prest, datu-basea konfiguratzeko |
| WordPress DMZ-ra migratzea | 🟡 Egiteko |

## Gidak (errazak)

- Dokumentazio_Orokorra.docx — proiektua laburki
- Proxmox_Gida.docx — Proxmox-en non begiratu
- KP1_Gida.docx eta KP2_Gida.docx — kontrol-puntu bakoitzean non begiratu
