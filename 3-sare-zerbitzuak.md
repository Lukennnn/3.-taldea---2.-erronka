# Sare Zerbitzuak — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** sareak eta DHCP, web zerbitzariak, HTTPS, SFTP eta DNS.
> **Araua:** egin, dokumentatu eta justifikatu; dokumentazioak benetako konfigurazioarekin bat etorri behar du.

---

## 1. Sareak eta suebakia

pfSense-k hiru sare banatzen ditu:

| Sarea | IPa | Zertarako |
|-------|-----|-----------|
| WAN | 192.168.71.240 | Kanpoa |
| LAN | 192.168.1.0/24 | Barneko zerbitzariak |
| DMZ | 192.168.20.0/24 | Kanpora begirako weba |

![](irudiak/sare-eskema.png)

### DHCP (Windows Server, VM 104)

LAN-eko DHCPa domeinuko zerbitzariak ematen du (pfSense-ren DHCPa LAN-en desgaituta dago, bi zerbitzari ez izateko).

| Aukera | Balioa |
|---|---|
| Esparrua | `3Taldea` 192.168.1.0/24, tartea .3 – .50 (baimenduta AD-n) |
| Bazterketa | 192.168.1.22 (VM 111-ren IP finkoa) |
| 003 Router | 192.168.1.1 (pfSense) |
| 006 DNS | 192.168.1.2 (WServer) |
| 015 Domeinua | `3taldea.lan` |

**Justifikazioa:** bezeroek DNS gisa domeinuko zerbitzaria jasotzen dute, domeinura sartu eta izenak ebazteko. Zerbitzariek IP finkoa dute eta tartetik kanpo edo baztertuta daude, gatazkarik ez izateko.

---

## 2. Web zerbitzariak

| Weba | Non | Sarea | Helbidea |
|------|-----|-------|----------|
| Intraneta | VM 111 | LAN | `https://192.168.71.240/intranet/` |
| GLPI | VM 111 | LAN | `https://192.168.71.240/glpi/` |
| WordPress | VM 112 | DMZ | `https://192.168.71.240:8443` |

Sarbide segurua: **HTTPS** (HTTP → HTTPS birbideratuta).

### WordPress-a DMZ-ra migratu

1. erronkako webgunea (XAMPP, `wordpress_db` + `wp-content`) VM 112-ra eraman da:

1. Datu-basea (`mysqldump`) eta `wp-content` (`tar.gz`) esportatu.
2. Fitxategiak Proxmox-era igo eta VM 112-ra kopiatu (md5 egiaztatuta).
3. `wp-migrate.sh`: datu-basea inportatu, `wp-content` kopiatu eta URLak aldatu (`wp search-replace` → `https://192.168.71.240:8443`).

**Migrazioaren emaitza (VM 112):**

![](irudiak/sz-04-wp-migrazioa.png)

**Webgunea DMZ-tik, `https://192.168.71.240:8443`:**

![](irudiak/sz-05-wp-dmz.jpg)

**Babeskopiak: UpdraftPlus plugina instalatuta eta aktibatuta:**

![](irudiak/sz-07-updraftplus.png)

---

## 3. Fitxategien transferentzia (SFTP)

- OpenSSH, `sftp` taldea, chroot `/srv/sftp` (`/srv/sftp` bera `root:root 755`, chroot-ak hala eskatzen du).
- `sshd_config`-aren amaieran:

```
Match Group sftp
    ChrootDirectory /srv/sftp
    ForceCommand internal-sftp
    AllowTcpForwarding no
    X11Forwarding no
```

  `sftp` taldekoek ez dute shell-ik eta ezin dute `/srv/sftp`-tik kanpo ezer ikusi; administratzailea (`admin3taldea`) ez dago taldean, beraz SSH normala du. Egiaztapena: `sshd -T -C user=luken,...` → `chrootdirectory /srv/sftp`, `forcecommand internal-sftp`.
- Karpetak: `softwarea`, `gidak`, `babeskopiak` (jabea `root:sftp`, baimenak `2775`: taldeak idatz dezake, fitxategi berriek taldea heredatzen dute).
- Erabiltzaileak: luken, enol, asier (`sftp` taldean).

**`sftp` taldea, karpeten baimenak eta SSH zerbitzua martxan (VM 111):**

![](irudiak/sz-02-sftp.png)

### FTP anonimoa (vsftpd)

Softwarea eta gidak jaisteko, **irakurtzeko bakarrik**:

| Aukera | Balioa |
|---|---|
| `anonymous_enable` / `write_enable` | YES / NO |
| Karpeta | `/srv/ftp/pub` |
| Mugak | 100 KB/s, 10 bezero, 2 IP bakoitzeko |
| Pasiboa | 40000-40010 (`pasv_address=192.168.71.240`, pfSense NAT 40000-40010 → 192.168.1.22) |

Proba kanpotik: `curl --ftp-pasv ftp://192.168.71.240/pub/` → `IRAKURRI.txt` zerrendatzen da (modu aktiboan eta pasiboan); igotzeko saiakera ukatuta.

**vsftpd martxan (21) eta `pub/` karpeta:**

![](irudiak/sz-06-ftp.png)

**Taldeak:** `sftp` taldeko langileek (luken, enol, asier) SFTP bidez idatz dezakete; kanpokoek FTP anonimoz irakurri bakarrik.

---

## 4. DNS (izenez sartzeko)

`intranet.3taldea.lan`, `glpi.3taldea.lan`, `webmin.3taldea.lan`, `wordpress.3taldea.lan` → CNAME `pfsense.3taldea.lan` (192.168.71.240). Ikus *Sistema Eragileak*.

**`3taldea.lan` zonako erregistroak eta proba: `nslookup intranet.3taldea.lan` → pfSense (192.168.71.240):**

![](irudiak/sea-04-dns.jpg)

---

## Laburpena

- [x] DHCP eta sareak suebakiarekin banatuta
- [x] Intraneta LAN-en (HTTPS)
- [x] WordPress DMZ-ra migratu (+ UpdraftPlus)
- [x] SFTP taldeekin (chroot `/srv/sftp`)
- [x] FTP anonimoa (mugekin, aktiboa eta pasiboa)
- [x] DNS erregistroak

---

*TungTunning · 3. taldea · Sare Zerbitzuak*
