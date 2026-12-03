#! VM 104 (Windows Server) PowerShell-ean idazteko: DNS erregistroak + RDP
Add-DnsServerResourceRecordA -ZoneName 3taldea.lan -Name pfsense -IPv4Address 192.168.71.240
Add-DnsServerResourceRecordA -ZoneName 3taldea.lan -Name proxmox1 -IPv4Address 192.168.71.215
Add-DnsServerResourceRecordA -ZoneName 3taldea.lan -Name proxmox2 -IPv4Address 192.168.71.216
Add-DnsServerResourceRecordA -ZoneName 3taldea.lan -Name mail -IPv4Address 192.168.71.251
Add-DnsServerResourceRecordCName -ZoneName 3taldea.lan -Name intranet -HostNameAlias pfsense.3taldea.lan
Add-DnsServerResourceRecordCName -ZoneName 3taldea.lan -Name glpi -HostNameAlias pfsense.3taldea.lan
Add-DnsServerResourceRecordCName -ZoneName 3taldea.lan -Name webmin -HostNameAlias pfsense.3taldea.lan
Add-DnsServerResourceRecordMX -ZoneName 3taldea.lan -Name . -MailExchange mail.3taldea.lan -Preference 10
Add-DnsServerForwarder -IPAddress 8.8.8.8
Add-DnsServerPrimaryZone -Name tungtuning.eus -ZoneFile tungtuning.eus.dns
Add-DnsServerResourceRecordA -ZoneName tungtuning.eus -Name www -IPv4Address 192.168.71.240
Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -Name fDenyTSConnections -Value 0
Get-NetFirewallRule -Name RemoteDesktop* | Enable-NetFirewallRule
cls
Get-DnsServerResourceRecord -ZoneName 3taldea.lan | Where-Object RecordType -in A,CNAME,MX | Select-Object HostName,RecordType -First 20 | Format-Table -AutoSize
Resolve-DnsName intranet.3taldea.lan | Select-Object Name,Type,IPAddress,NameHost | Format-Table -AutoSize
Get-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server' | Select-Object fDenyTSConnections
Get-NetTCPConnection -LocalPort 3389 -State Listen | Select-Object LocalAddress,LocalPort,State
