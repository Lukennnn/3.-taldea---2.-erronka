# Telelanerako VPN bezeroa (Windows-eko VPN bezero integratua, ez da ezer instalatu behar)
# PowerShell Administratzaile gisa exekutatu, vpn-ca.crt fitxategia karpeta berean dagoela.
param(
    [string]$Zerbitzaria = "192.168.71.240",   # kanpotik: ikastetxearen IP publikoa (212.81.192.58)
    [string]$CA = "$PSScriptRoot\vpn-ca.crt"
)
$Izena = "3taldea VPN"

# 1. pfSense-ren CA-a konfiantzazko gisa gehitu
Import-Certificate -FilePath $CA -CertStoreLocation Cert:\LocalMachine\Root | Out-Null

# 2. VPN konexioa sortu: IKEv2, erabiltzaile/pasahitza (EAP-MSCHAPv2), split tunneling
Add-VpnConnection -Name $Izena -ServerAddress $Zerbitzaria -TunnelType Ikev2 `
    -AuthenticationMethod Eap -EncryptionLevel Required -SplitTunneling -Force
Set-VpnConnectionIPsecConfiguration -ConnectionName $Izena -AuthenticationTransformConstants SHA256128 `
    -CipherTransformConstants AES256 -EncryptionMethod AES256 -IntegrityCheckMethod SHA256 `
    -DHGroup Group14 -PfsGroup None -Force

# 3. Proxmox sarea (192.168.71.0/24) VPN bidez
Add-VpnConnectionRoute -ConnectionName $Izena -DestinationPrefix 192.168.71.0/24

"Eginda. Konektatu: Ezarpenak > Sarea eta Internet > VPN > '$Izena' (erabiltzailea: asier / luken / enol)"
