<#
.SYNOPSIS
    Tao du 6 DHCP Scopes theo bang quy hoach VLSM (172.23.8.0/24) tren N20-DC01.
.DESCRIPTION
    Scope 1 (LuatSu-Lab, 172.23.8.0/26) dung de cap IP cho N20-CLI01 trong mang VMnet2.
    5 scope con lai tao de chup cau hinh theo yeu cau de bai nhanh VMware.
#>

Import-Module DhcpServer

$DnsIP = "172.23.8.10"
$DomainName = "nhom20.local"

$Scopes = @(
    @{
        Name       = "N20-Scope1-LuatSu-Lab"
        ScopeId    = "172.23.8.0"
        StartRange = "172.23.8.2"
        EndRange   = "172.23.8.62"
        Mask       = "255.255.255.192"
        ExclStart  = "172.23.8.2"
        ExclEnd    = "172.23.8.19"
        Router     = "172.23.8.1"
    },
    @{
        Name       = "N20-Scope2-TroLy"
        ScopeId    = "172.23.8.64"
        StartRange = "172.23.8.66"
        EndRange   = "172.23.8.94"
        Mask       = "255.255.255.224"
        ExclStart  = "172.23.8.66"
        ExclEnd    = "172.23.8.69"
        Router     = "172.23.8.65"
    },
    @{
        Name       = "N20-Scope3-HanhChinh"
        ScopeId    = "172.23.8.96"
        StartRange = "172.23.8.98"
        EndRange   = "172.23.8.110"
        Mask       = "255.255.255.240"
        ExclStart  = "172.23.8.98"
        ExclEnd    = "172.23.8.99"
        Router     = "172.23.8.97"
    },
    @{
        Name       = "N20-Scope4-Server"
        ScopeId    = "172.23.8.112"
        StartRange = "172.23.8.114"
        EndRange   = "172.23.8.126"
        Mask       = "255.255.255.240"
        ExclStart  = "172.23.8.114"
        ExclEnd    = "172.23.8.122"
        Router     = "172.23.8.113"
    },
    @{
        Name       = "N20-Scope5-MayIn"
        ScopeId    = "172.23.8.128"
        StartRange = "172.23.8.130"
        EndRange   = "172.23.8.142"
        Mask       = "255.255.255.240"
        ExclStart  = "172.23.8.130"
        ExclEnd    = "172.23.8.135"
        Router     = "172.23.8.129"
    },
    @{
        Name       = "N20-Scope6-IT"
        ScopeId    = "172.23.8.144"
        StartRange = "172.23.8.146"
        EndRange   = "172.23.8.150"
        Mask       = "255.255.255.248"
        ExclStart  = "172.23.8.146"
        ExclEnd    = "172.23.8.146"
        Router     = "172.23.8.145"
    }
)

foreach ($s in $Scopes) {
    if (-not (Get-DhcpServerv4Scope -ScopeId $s.ScopeId -ErrorAction SilentlyContinue)) {
        Add-DhcpServerv4Scope `
            -Name $s.Name `
            -StartRange $s.StartRange `
            -EndRange $s.EndRange `
            -SubnetMask $s.Mask `
            -State Active
    }

    Add-DhcpServerv4ExclusionRange `
        -ScopeId $s.ScopeId `
        -StartRange $s.ExclStart `
        -EndRange $s.ExclEnd `
        -ErrorAction SilentlyContinue

    Set-DhcpServerv4OptionValue `
        -ScopeId $s.ScopeId `
        -Router $s.Router `
        -DnsServer $DnsIP `
        -DnsDomain $DomainName
}

Get-DhcpServerv4Scope | Format-Table ScopeId, Name, SubnetMask, StartRange, EndRange, State -AutoSize
Write-Host "[OK] Da tao du 6 DHCP Scopes theo quy hoach VLSM Nhom 20." -ForegroundColor Green
