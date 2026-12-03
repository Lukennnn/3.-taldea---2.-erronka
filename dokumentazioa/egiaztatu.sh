#!/bin/bash
# Proxmox klusterraren egiaztapen azkarra (proxmox nodoan root gisa exekutatu)
ok(){ echo "[OK] $*"; }; ko(){ echo "[!!] $*"; }
chk(){ if eval "$2" >/dev/null 2>&1; then ok "$1"; else ko "$1"; fi; }
web(){ c=$(curl -sk -m 5 -o /dev/null -w '%{http_code}' "$2"); case $c in 2*|3*) ok "$1 ($c)";; *) ko "$1 ($c)";; esac; }

echo "== KLUSTERRA =="
q=$(pvecm status 2>/dev/null | awk '/Quorate/{print $2}'); n=$(pvecm status 2>/dev/null | awk '/^Nodes:/{print $2}')
[ "$q" = "Yes" ] && ok "Quorum: $q, nodoak: $n" || ko "Quorum: $q, nodoak: $n"
for h in proxmox 3taldea; do s=$(pvesh get /nodes/$h/status --output-format json 2>/dev/null | grep -o '"pveversion":"[^"]*"' | cut -d'"' -f4); [ -n "$s" ] && ok "$h: $s" || ko "$h ez du erantzuten"; done
chk "Corosync link (10.10.10.x)" "corosync-cfgtool -s | grep -q connected"
echo "HA: $(ha-manager status 2>/dev/null | grep -c service) zerbitzu"

echo "== CEPH / BILTEGIA =="
h=$(ceph health 2>/dev/null); [ "$h" = "HEALTH_OK" ] && ok "Ceph $h" || ko "Ceph ${h:-ez dago}"
echo "OSD: $(ceph osd stat 2>/dev/null)"
pvesm status 2>/dev/null | awk 'NR>1{printf "%s %s %s %.0f%%\n", ($3=="active"?"[OK]":"[!!]"), $1, $2, $7}'
[ -e /proc/mdstat ] && grep -q '^md' /proc/mdstat && ok "RAID (mdadm) badago" || ko "RAID: ez dago mdadm RAIDik"
zpool status -x 2>/dev/null | head -1

echo "== MAKINAK =="
qm list 2>/dev/null | awk 'NR>1{print $1, $2, $3}' | tr '\n' ';'; echo
pct list 2>/dev/null | awk 'NR>1{print "CT", $1, $2}' | tr '\n' ';'; echo
for id in 104 105 106 111 112; do b=$(qm config $id 2>/dev/null | grep -c '^onboot: 1'); [ "$b" = 1 ] && ok "VM $id onboot" || ko "VM $id onboot ez"; done

echo "== ZERBITZUAK (pfSense NAT bidez) =="
web "Intraneta HTTPS" https://192.168.71.240/intranet/
web "GLPI" https://192.168.71.240/glpi/
web "Webmin" https://192.168.71.240:10000/
web "WordPress DMZ" https://192.168.71.240:8443/
chk "SFTP (22)" "timeout 4 bash -c '</dev/tcp/192.168.71.240/22'"
chk "Windows Server ping (.251)" "ping -c1 -W2 192.168.71.251"
chk "DNS 3taldea.lan (.251)" "host 3taldea.lan 192.168.71.251 || nslookup 3taldea.lan 192.168.71.251"
chk "MongoDB 27017 (.245)" "timeout 4 bash -c '</dev/tcp/192.168.71.245/27017'"
chk "Internet (8.8.8.8)" "ping -c1 -W2 8.8.8.8"

echo "== BABESKOPIAK =="
crontab -l 2>/dev/null | grep -v '^#' | grep . | sed 's/^/cron: /'
tail -1 /var/log/babeskopia.log 2>/dev/null
grep -c vzdump /etc/pve/jobs.cfg 2>/dev/null | sed 's/^/vzdump lanak (Datacenter > Backup): /'
ls /var/lib/vz/dump 2>/dev/null | grep -c vma | sed 's/^/vzdump fitxategiak: /'
