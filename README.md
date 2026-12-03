# 3. taldea · 2. erronka · Tung-Tuning

Gure enpresak beste enpresa bat erosi du. Azpiegitura osoa **Proxmox** klusterrean dago, **pfSense** suebakiaren atzean.

![](irudiak/sare-eskema.png)

## Dokumentazioa

| | Irakasgaia | Edukia |
|---|---|---|
| WAE | [Web Aplikazioak](1-wae.md) | Intraneta, login-a, iruzkinak, babeskopiak, GitHub |
| SEA | [Sistema Eragileak](2-sistema-eragileak.md) | DFS, cron, Windows atazak, DNS, RDP, konfiantza-harremana |
| SZERI | [Sare Zerbitzuak](3-sare-zerbitzuak.md) | Sareak, web zerbitzariak, HTTPS, SFTP, DNS |
| SB | [Sistema Banatuak](4-sistema-banatuak.md) | Klusterra, Ceph, babeskopiak, HA |
| DBKS | [Datu-baseak](5-datu-baseak.md) | MySQL, erabiltzaileak, prozedurak, MongoDB |
| SIA | [Segurtasuna](6-segurtasuna.md) | pfSense, DMZ, VPNa, IDS |
| HW | [Hardwarea](7-hardware.md) | CPD-a, SAI-a, irudiak, lizentziak |
| IRAUNK | [Jasangarritasuna](8-jasangarritasuna.md) | Plana, ekonomia zirkularra, sentsoreak |

## Makinak

| Makina | IPa | Zertarako |
|---|---|---|
| Proxmox `proxmox` / `3taldea` | 192.168.71.215 / .216 | Klusterra |
| VM 105 pfSense | 192.168.71.240 | Suebakia, NAT, VPNa, IDS |
| VM 104 Windows Server | 192.168.71.251 | AD, DNS, DHCP, DFS |
| VM 111 Intraneta | 192.168.1.22 | Intraneta, GLPI, SFTP |
| VM 112 WordPress | 192.168.20.21 | Weba (DMZ) |
| VM 106 MongoDB | 192.168.71.245 | Sentsoreen datuak |

Plangintza eta egoera: **Projects → 2. erronka**.
