#! VM 105 (pfSense) shell-ean idazteko: Suricata IDS paketea instalatu
pkg install -y pfSense-pkg-suricata
clear
pkg info | grep -i suricata
