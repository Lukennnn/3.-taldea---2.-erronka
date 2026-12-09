# Sistema Banatuak — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** Proxmox klusterra, sareak, Ceph biltegiratzea, babeskopiak eta jarraitutasun altua.
> **Araua:** egin, dokumentatu eta justifikatu; dokumentazioak benetako konfigurazioarekin bat etorri behar du.

---

## 1. Klusterra

| Nodoa | IPa | Bertsioa |
|-------|-----|----------|
| `proxmox` | 192.168.71.215 | PVE 8.4 |
| `3taldea` | 192.168.71.216 | PVE 9.2 |

Non ikusi: Proxmox → **Datacenter → Cluster**.

**`Proxmox` klusterra, bi nodorekin (Corosync 10.10.10.x esteka nagusia):**

![](irudiak/sb-01-klusterra.jpg)

---

## 2. Klusterreko sareak

| Sarea | Tartea | Erabilera |
|-------|--------|-----------|
| vmbr0 | 192.168.71.0/24 | Kanpoa |
| vmbr1 | 192.168.1.0/24 | LAN (pfSense atzean) |
| vmbr2 | 192.168.20.0/24 | DMZ |
| Corosync | 10.10.10.0/24 | Klusterraren komunikazioa |
| Ceph | 10.10.20.0/24 | Biltegiratzea |

**`proxmox` nodoaren sareak (eno3 = Corosync, eno2 = Ceph, vmbr0/1/2 = kanpoa, LAN, DMZ):**

![](irudiak/sb-02-sareak.jpg)

---

## 3. Biltegiratzea (Ceph)

- 2 OSD (bat nodo bakoitzean), pool-a `ceph-pool` (2 kopia).
- Egoera: **HEALTH_OK**.

**Ceph HEALTH_OK, 2 OSD martxan (up/in), PG guztiak active+clean:**

![](irudiak/sb-03-ceph.jpg)

---

## 4. NASa (OpenMediaVault) — RAID 5

Babeskopiak gordetzeko NAS fisiko bat: **OpenMediaVault 8**, IP finkoa `192.168.71.209`.

| Diskoa | Modeloa | Tamaina | Erabilera |
|---|---|---|---|
| `sda` | WDC WD2500AAKX | 250 GB | Sistema |
| `sdb` | WDC WD5000AZLX | 500 GB | RAID 5 |
| `sdc` | ST1000DM003 | 1 TB | RAID 5 |
| `sdd` | ST1000DM003 | 1 TB | RAID 5 |

**Zergatik RAID 5:** 3 diskorekin, disko bat hondatuz gero datuak ez dira galtzen (paritatea). Edukiera erabilgarria: ~931 GB (disko txikienaren tamaina × 2).

**Diskoak (sistema-diskoa `sda` ez da ukitu):**

![](irudiak/nas-01-diskoak.jpg)

**RAID 5 sortzen (`openmediavault-md` plugina):**

![](irudiak/nas-02-raid5-sortu.jpg)

**`/dev/md0` RAID 5 sortuta (sinkronizatzen):**

![](irudiak/nas-03-raid5-md0.jpg)

**EXT4 fitxategi-sistema md0-n, muntatuta (915 GB libre):**

![](irudiak/nas-05-ext4-montatuta.jpg)

**`datos` karpeta SMB bidez partekatuta (ez publikoa, `proxmox` erabiltzailea):**

![](irudiak/nas-07-smb-datos.jpg)

**IP finkoa (DHCP-k IPa aldatzen zuen):**

![](irudiak/nas-06-ip-finkoa.jpg)

---

## 5. Babeskopiak (vzdump → NAS)

| Lana | Noiz | Zer | Non | Gordetzea |
|---|---|---|---|---|
| Egunerokoa | 02:00 | VM/CT guztiak (snapshot, ZSTD) | `nas` (SMB) | 3 azkenak, 7 egunero, 4 astero |
| Astekoa | Igandea 00:00 | 105, 111, 112 | `local` | 2 azkenak |

Snapshot moduan egiten da: makinak **ez dira gelditzen**.

**Proxmox-en `nas` biltegia (SMB/CIFS, Backup edukia) eta gordetze-politika:**

![](irudiak/nas-08-pve-retention.jpg)

![](irudiak/nas-09-pve-storage.jpg)

**Proba: CT 114-ren babeskopia NASean (OK):**

![](irudiak/nas-10-babeskopia.jpg)

**Berreskuratze proba:** babeskopia hori CT 914 berri batean berreskuratu da (`qdevice-proba-restore`, sarea deskonektatuta IP gatazkarik ez izateko) → **OK**.

---

## 6. Jarraitutasun altua (HA)

Bi nodorekin, bat erortzean quorum-a galtzen da. Horregatik **QDevice** bat gehitu da (CT 114, `192.168.71.253`, `corosync-qnetd`): hirugarren botoa.

**Justifikazioa:** HA-ko makinaren diskoa Ceph-en dago (bi nodoetan kopiatuta), beraz nodo batek huts egitean besteak berehala abiarazi dezake datuak galdu gabe.

```bash
pvecm qdevice setup 192.168.71.253
ha-manager add ct:115 --state started
```

**Klusterra 3 botorekin (2 nodo + QDevice):**

![](irudiak/sb-06-qdevice.png)

**HA proba:** CT 115 (`ha-web`, nginx, diskoa `ceph-pool`-en) HA-n dago. `ha-manager migrate` → 3taldea nodora pasa da eta weba erantzuten jarraitzen du:

![](irudiak/sb-05-ha.png)

**HA egoera: quorum OK, fencing armatuta (watchdog), `ct:115` started:**

![](irudiak/sb-07-ha-egoera.jpg)

---

## Laburpena

- [x] Klusterreko hardwarea (2 zerbitzari)
- [x] Klusterra sortuta
- [x] Klusterreko sareak
- [x] Biltegiratzea (Ceph)
- [x] Babeskopiak NASera (egunero) + berreskuratze proba
- [x] RAID 5 (NAS)
- [ ] HA + failover proba

---

*TungTunning · 3. taldea · Sistema Banatuak*
