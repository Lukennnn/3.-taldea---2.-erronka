# Sistema Banatuak — Tung-Tuning

> **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** Proxmox klusterra, sareak, Ceph biltegiratzea, babeskopiak eta jarraitutasun altua.

---

## 1. Klusterra

| Nodoa | IPa | Bertsioa |
|-------|-----|----------|
| `proxmox` | 192.168.71.215 | PVE 8.4 |
| `3taldea` | 192.168.71.216 | PVE 9.2 |

Non ikusi: Proxmox → **Datacenter → Cluster**.

<!-- Argazkia: Datacenter → Cluster, bi nodoak. -->
![](irudiak/sb-01-klusterra.png)

---

## 2. Klusterreko sareak

| Sarea | Tartea | Erabilera |
|-------|--------|-----------|
| vmbr0 | 192.168.71.0/24 | Kanpoa |
| vmbr1 | 192.168.1.0/24 | LAN (pfSense atzean) |
| vmbr2 | 192.168.20.0/24 | DMZ |
| Corosync | 10.10.10.0/24 | Klusterraren komunikazioa |
| Ceph | 10.10.20.0/24 | Biltegiratzea |

<!-- Argazkia: nodoa → System → Network. -->
![](irudiak/sb-02-sareak.png)

---

## 3. Biltegiratzea (Ceph)

- 2 OSD (bat nodo bakoitzean), pool-a `ceph-pool` (2 kopia).
- Egoera: **HEALTH_OK**.

<!-- Argazkia: Datacenter → Ceph (HEALTH_OK). -->
![](irudiak/sb-03-ceph.png)

---

## 4. Babeskopiak (vzdump)

Datacenter → **Backup**: igandero VM 105, 111 eta 112, 2 kopia gordeta.

<!-- Argazkia: Backup lana eta vzdump proba (OK). -->
![](irudiak/sb-04-backup.png)

---

## 5. Jarraitutasun altua (HA)

Makina bat nodo batetik bestera automatikoki pasatzeko: **QDevice** (hirugarren botoa) + makinaren diskoa `ceph-pool`-en + Datacenter → HA.

<!-- Argazkia: HA eta failover proba. -->
![](irudiak/sb-05-ha.png)

---

## Laburpena

- [x] Klusterreko hardwarea (2 zerbitzari)
- [x] Klusterra sortuta
- [x] Klusterreko sareak
- [x] Biltegiratzea (Ceph)
- [x] Babeskopiak
- [ ] HA + failover proba
- [ ] RAID

---

*Tung-Tuning · 3. taldea · Sistema Banatuak*
