<#
.SYNOPSIS
    Tao cau truc OU, Global Group, Domain Local Group (AGDLP) va User mau cho Nhom 20.
.DESCRIPTION
    Chay tren N20-DC01 sau khi da promote AD DS (nhom20.local) voi quyen Domain Admin.
    Khong chay tren may that ngoai lab.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [SecureString]$DefaultUserPassword
)

Import-Module ActiveDirectory

$DomainDN = (Get-ADDomain).DistinguishedName
$RootOUName = "N20_VanPhongLuatSu"
$RootOUDN = "OU=$RootOUName,$DomainDN"

# 1. Tao OU goc va cac OU phong ban
if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$RootOUDN'" -ErrorAction SilentlyContinue)) {
    New-ADOrganizationalUnit -Name $RootOUName -Path $DomainDN -ProtectedFromAccidentalDeletion $true
}

$DeptOUs = @("LuatSu", "TroLy", "HanhChinh", "IT", "Groups", "Workstations")
foreach ($ou in $DeptOUs) {
    $ouDN = "OU=$ou,$RootOUDN"
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$ouDN'" -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $ou -Path $RootOUDN -ProtectedFromAccidentalDeletion $true
    }
}

$GroupsOUDN = "OU=Groups,$RootOUDN"

# 2. Tao Global Groups (theo vai tro phong ban)
$GlobalGroups = @("G_LuatSu", "G_TroLy", "G_HanhChinh", "G_IT")
foreach ($g in $GlobalGroups) {
    if (-not (Get-ADGroup -Filter "Name -eq '$g'" -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $g -SamAccountName $g -GroupCategory Security -GroupScope Global -Path $GroupsOUDN
    }
}

# 3. Tao Domain Local Groups (theo quyen truy cap tai nguyen - AGDLP)
$DomainLocalGroups = @(
    "DL_HoSoVuViec_Modify",
    "DL_HoSoVuViec_ReadWrite",
    "DL_HanhChinh_Modify",
    "DL_TaiLieuChung_Read",
    "DL_TaiLieuChung_Modify"
)
foreach ($dl in $DomainLocalGroups) {
    if (-not (Get-ADGroup -Filter "Name -eq '$dl'" -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $dl -SamAccountName $dl -GroupCategory Security -GroupScope DomainLocal -Path $GroupsOUDN
    }
}

# 4. Tao tai khoan User mau tung phong ban va gan vao Global Group
$Users = @(
    @{ Sam = "luatsu01";    Name = "Nguyen Van Luat Su 01";  OU = "LuatSu";    Group = "G_LuatSu" },
    @{ Sam = "luatsu02";    Name = "Tran Thi Luat Su 02";    OU = "LuatSu";    Group = "G_LuatSu" },
    @{ Sam = "troly01";     Name = "Le Van Tro Ly 01";       OU = "TroLy";     Group = "G_TroLy" },
    @{ Sam = "troly02";     Name = "Pham Thi Tro Ly 02";     OU = "TroLy";     Group = "G_TroLy" },
    @{ Sam = "hanhchinh01"; Name = "Hoang Van Hanh Chinh 01";OU = "HanhChinh"; Group = "G_HanhChinh" },
    @{ Sam = "hanhchinh02"; Name = "Vo Thi Hanh Chinh 02";   OU = "HanhChinh"; Group = "G_HanhChinh" },
    @{ Sam = "it01";        Name = "Dang Thanh IT 01";       OU = "IT";        Group = "G_IT" },
    @{ Sam = "it02";        Name = "Bui Minh IT 02";         OU = "IT";        Group = "G_IT" }
)

foreach ($u in $Users) {
    $upn = "$($u.Sam)@nhom20.local"
    $targetOU = "OU=$($u.OU),$RootOUDN"
    if (-not (Get-ADUser -Filter "SamAccountName -eq '$($u.Sam)'" -ErrorAction SilentlyContinue)) {
        New-ADUser `
            -Name $u.Name `
            -SamAccountName $u.Sam `
            -UserPrincipalName $upn `
            -Path $targetOU `
            -AccountPassword $DefaultUserPassword `
            -PasswordNeverExpires $true `
            -Enabled $true
    }
    Add-ADGroupMember -Identity $u.Group -Members $u.Sam -ErrorAction SilentlyContinue
}

# 5. Gan Global Groups vao Domain Local Groups (AGDLP)
Add-ADGroupMember -Identity "DL_HoSoVuViec_Modify"    -Members "G_LuatSu" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "DL_HoSoVuViec_ReadWrite" -Members "G_TroLy"  -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "DL_HanhChinh_Modify"     -Members "G_HanhChinh" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "DL_TaiLieuChung_Read"    -Members @("G_LuatSu", "G_TroLy", "G_HanhChinh", "G_IT") -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "DL_TaiLieuChung_Modify"  -Members @("G_LuatSu", "G_HanhChinh") -ErrorAction SilentlyContinue

# 6. Them G_IT vao Builtin\Remote Desktop Users (yeu cau GPO RDP De 20)
Add-ADGroupMember -Identity "Remote Desktop Users" -Members "G_IT" -ErrorAction SilentlyContinue

Write-Host "[OK] Hoan tat khoi tao OU, User, Group (AGDLP) cho nhom20.local." -ForegroundColor Green
