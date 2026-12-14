<#
.SYNOPSIS
    Tao thu muc chia se, tat ke thua NTFS, go BUILTIN\Users & CREATOR OWNER, va gan quyen Share/NTFS.
.DESCRIPTION
    Thuc hien dung yeu cau phan quyen sau De 20:
    - HoSoVuViec: Luat su = Modify; Tro ly = Read & Write (KHONG Delete); Hanh chinh & IT = Khong co quyen.
    - HanhChinh:  Hanh chinh = Modify.
    - TaiLieuChung: Tat ca Read; Luat su & Hanh chinh = Modify.
#>

$BaseDir = "C:\Shares"
New-Item -Path $BaseDir -ItemType Directory -Force | Out-Null

function Set-HardenedNtfsFolder {
    param(
        [string]$Path,
        [string]$ShareName,
        [hashtable[]]$GroupRights
    )

    New-Item -Path $Path -ItemType Directory -Force | Out-Null

    # Tao SMB Share an ($) voi quyen Share = Authenticated Users (Full) de NTFS kiem soat chi tiet
    if (-not (Get-SmbShare -Name $ShareName -ErrorAction SilentlyContinue)) {
        New-SmbShare -Name $ShareName -Path $Path -FullAccess "NHOM20\Authenticated Users" | Out-Null
    }

    $acl = Get-Acl -Path $Path
    # Tat ke thua (Disable inheritance) va chuyen doi ACE hien co thanh explicit
    $acl.SetAccessRuleProtection($true, $true)
    Set-Acl -Path $Path -AclObject $acl

    # Doc lai ACL va go bo BUILTIN\Users cung CREATOR OWNER
    # (Ngan chan moi user tu tao/xoa file ke thua tu C:\ va ngan Tro ly xoa file do minh tao)
    $acl = Get-Acl -Path $Path
    $rulesToRemove = $acl.Access | Where-Object {
        $_.IdentityReference.Value -in @("BUILTIN\Users", "CREATOR OWNER")
    }
    foreach ($rule in $rulesToRemove) {
        [void]$acl.RemoveAccessRule($rule)
    }

    $inheritFlags = [System.Security.AccessControl.InheritanceFlags]::ContainerInherit -bor `
                    [System.Security.AccessControl.InheritanceFlags]::ObjectInherit
    $propFlags = [System.Security.AccessControl.PropagationFlags]::None

    foreach ($gr in $GroupRights) {
        $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            $gr.Identity,
            $gr.Rights,
            $inheritFlags,
            $propFlags,
            [System.Security.AccessControl.AccessControlType]::Allow
        )
        $acl.AddAccessRule($rule)
    }

    Set-Acl -Path $Path -AclObject $acl
}

# 1. HoSoVuViec: Luat su = Modify; Tro ly = ReadAndExecute + Write (khong Delete)
$ReadWriteNoDelete = [System.Security.AccessControl.FileSystemRights]::ReadAndExecute -bor `
                     [System.Security.AccessControl.FileSystemRights]::Write

Set-HardenedNtfsFolder `
    -Path "$BaseDir\HoSoVuViec" `
    -ShareName "HoSoVuViec$" `
    -GroupRights @(
        @{ Identity = "NHOM20\DL_HoSoVuViec_Modify";    Rights = [System.Security.AccessControl.FileSystemRights]::Modify },
        @{ Identity = "NHOM20\DL_HoSoVuViec_ReadWrite"; Rights = $ReadWriteNoDelete }
    )

# 2. HanhChinh: Hanh chinh = Modify
Set-HardenedNtfsFolder `
    -Path "$BaseDir\HanhChinh" `
    -ShareName "HanhChinh$" `
    -GroupRights @(
        @{ Identity = "NHOM20\DL_HanhChinh_Modify"; Rights = [System.Security.AccessControl.FileSystemRights]::Modify }
    )

# 3. TaiLieuChung: Tat ca = ReadAndExecute; Luat su & Hanh chinh = Modify
Set-HardenedNtfsFolder `
    -Path "$BaseDir\TaiLieuChung" `
    -ShareName "TaiLieuChung$" `
    -GroupRights @(
        @{ Identity = "NHOM20\DL_TaiLieuChung_Read";   Rights = [System.Security.AccessControl.FileSystemRights]::ReadAndExecute },
        @{ Identity = "NHOM20\DL_TaiLieuChung_Modify"; Rights = [System.Security.AccessControl.FileSystemRights]::Modify }
    )

Write-Host "[OK] Da thiet lap Share/NTFS thanh cong. Kiem tra nhanh bang icacls:" -ForegroundColor Green
icacls "$BaseDir\HoSoVuViec"
