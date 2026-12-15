# Hướng dẫn Chi tiết Từng bước Dựng Lab 3 Máy ảo VMware — Đề tài 20 (Nhóm 20)

> **Tổ chức giả định:** Văn phòng Luật sư Công Lý — Nhóm 20  
> **Học phần:** Mạng máy tính căn bản (`NEES330380`)  
> **Ước tính thời gian:** ~1 giờ 30 phút – 2 giờ 30 phút (có thể chia 2 chặng: Phần 1–3 và Phần 4–6)

---

## Mục lục nhanh
- [Phần 0: Kiểm tra trước khi bắt đầu & Lưu ý Copy/Paste](#phần-0-kiểm-tra-trước-khi-bắt-đầu--lưu-ý-copypaste)
- [Phần 1: `N20-DC01` (Windows Server 2025) — IP tĩnh, Hostname, Roles & AD DS](#phần-1-n20-dc01-windows-server-2025--ip-tĩnh-hostname-roles--ad-ds)
- [Phần 2: `N20-DC01` — OU/User/Group (AGDLP), DNS & 6 DHCP Scopes](#phần-2-n20-dc01--ouusergroup-agdlp-dns--6-dhcp-scopes)
- [Phần 3: `N20-DC01` — Share/NTFS (Tắt kế thừa), DFS Namespace & 3 GPO](#phần-3-n20-dc01--share-ntfs-tắt-kế-thừa-dfs-namespace--3-gpo)
- [Phần 4: `N20-LNX01` (Ubuntu) — Hostname, IP tĩnh, Apache HTTPS & OpenSSH](#phần-4-n20-lnx01-ubuntu--hostname-ip-tĩnh-apache-https--openssh)
- [Phần 5: `N20-CLI01` (Windows Client) — DHCP, Đổi tên & Join Domain](#phần-5-n20-cli01-windows-client--dhcp-đổi-tên--join-domain)
- [Phần 6: Kiểm thử 14 Test Case (`TC-01` → `TC-14`) & Snapshot cuối](#phần-6-kiểm-thử-14-test-case-tc-01--tc-14--snapshot-cuối)
- [Phần 7: Xử lý nhanh các lỗi thường gặp (Troubleshooting)](#phần-7-xử-lý-nhanh-các-lỗi-thường-gặp-troubleshooting)
- [Phần 8: Bảng tổng hợp Checklist 29 Ảnh chụp Báo cáo](#phần-8-bảng-tổng-hợp-checklist-29-ảnh-chụp-báo-cáo)

---

## Phần 0: Kiểm tra trước khi bắt đầu & Lưu ý Copy/Paste

### 0.1. Thông số quy hoạch cố định (dùng xuyên suốt)
| Thành phần | Giá trị chuẩn Nhóm 20 |
|---|---|
| **Mạng Lab Host-Only** | `VMnet2` — Subnet Luật sư `172.23.8.0/26` (`255.255.255.192`), **tắt Local DHCP của VMware** |
| **Gateway quy hoạch** | `172.23.8.1` |
| **Domain AD** | `nhom20.local` (NetBIOS: `NHOM20`) |
| **`N20-DC01` (Windows Server 2025)** | IP tĩnh `172.23.8.10/26` \| DNS `127.0.0.1` |
| **`N20-LNX01` (Ubuntu)** | IP tĩnh `172.23.8.11/26` \| DNS `172.23.8.10` \| `web.nhom20.local` / `www.nhom20.local` |
| **`N20-CLI01` (Windows Client)** | Nhận động qua DHCP (`172.23.8.20 – 172.23.8.60`) \| DNS `172.23.8.10` |
| **DFS Namespace** | `\\nhom20.local\HoSo` |

### 0.2. Lưu ý Copy/Paste & Mẹo chụp ảnh đẹp
- **Windows Server 2025 (`Clean-Win2025`):** VMware Tools đang sẵn sàng → Copy/Paste bình thường.
- **Ubuntu (`Pre_N20_Base`):** Đã có sẵn `apache2`, `openssh-server`, `open-vm-tools`. Khi paste lệnh vào Terminal Ubuntu dùng phím **`Ctrl + Shift + V`**.
- **Client (`Clean-Client`):** Nếu bật lên mà chưa Copy/Paste được thì trên thanh menu VMware chọn **VM → Install VMware Tools** → mở ổ đĩa ảo chạy `setup64.exe` → Restart.
- **Mẹo chụp ảnh báo cáo:** Dùng **Snipping Tool (`Win + Shift + S`)** cắt gọn vùng cửa sổ cần thiết, luôn giữ rõ thanh tiêu đề / prompt để thấy tên máy `N20-*` và tài khoản đang dùng.

> **📸 CHỤP ẢNH NGAY TẠI ĐÂY (`00a_vmnet2_no_dhcp.png`)**  
> - **Mở:** VMware Workstation → **Edit → Virtual Network Editor...** → chọn **`VMnet2`**.  
> - **Thấy rõ:** `VMnet2` là Host-Only và **đã bỏ tick** *Use local DHCP service*.  
> - **Lưu vào:** `configs/windows-server/00a_vmnet2_no_dhcp.png`

---

## Phần 1: `N20-DC01` (Windows Server 2025) — IP tĩnh, Hostname, Roles & AD DS
*(Ước tính: 15–20 phút)*

### Bước 1.1: Đặt IP tĩnh `172.23.8.10/26`, mở Firewall, cài 4 Roles & đổi tên `N20-DC01`
Bật máy ảo **Windows Server 2025**, đăng nhập `Administrator`, mở **PowerShell (Run as Administrator)** rồi copy-paste toàn bộ khối sau:

```powershell
# 1. Dat IP tinh 172.23.8.10/26 cho card mang dang Up
$nic = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1
Get-NetIPAddress -InterfaceIndex $nic.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | Remove-NetIPAddress -Confirm:$false -ErrorAction SilentlyContinue
Get-NetRoute -InterfaceIndex $nic.ifIndex -AddressFamily IPv4 -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue | Remove-NetRoute -Confirm:$false -ErrorAction SilentlyContinue

New-NetIPAddress -InterfaceIndex $nic.ifIndex -IPAddress "172.23.8.10" -PrefixLength 26 -DefaultGateway "172.23.8.1"
Set-DnsClientServerAddress -InterfaceIndex $nic.ifIndex -ServerAddresses ("127.0.0.1")

# 2. Mo Firewall cho Ping (ICMP), File Sharing va Remote Desktop
Enable-NetFirewallRule -DisplayGroup "File and Printer Sharing" -ErrorAction SilentlyContinue
Enable-NetFirewallRule -DisplayGroup "Remote Desktop" -ErrorAction SilentlyContinue
New-NetFirewallRule -DisplayName "N20-Allow-ICMPv4" -Direction Inbound -Protocol ICMPv4 -IcmpType 8 -Action Allow -ErrorAction SilentlyContinue | Out-Null

# 3. Cai dat 4 Roles: AD DS, DNS, DHCP, DFS Namespaces (+ cong cu quan tri)
Install-WindowsFeature -Name AD-Domain-Services, DNS, DHCP, FS-DFS-Namespace -IncludeManagementTools

# 4. Doi ten may thanh N20-DC01 va khoi dong lai
Rename-Computer -NewName "N20-DC01" -Force -Restart
```

Chờ máy khởi động lại (~1–2 phút).

### Bước 1.2: Promote lên Domain Controller (`nhom20.local`)
Đăng nhập lại `Administrator`, mở **PowerShell (Admin)**, kiểm tra nhanh `hostname` ra `N20-DC01`, sau đó chạy:

```powershell
Import-Module ADDSDeployment
Install-ADDSForest `
    -DomainName "nhom20.local" `
    -DomainNetbiosName "NHOM20" `
    -InstallDns:$true `
    -CreateDnsDelegation:$false `
    -NoRebootOnCompletion:$false `
    -Force:$true
```

- Khi được hỏi `SafeModeAdministratorPassword`, nhập mật khẩu phức tạp (VD: `Nhom20@2026`).
- Chờ máy tự Promote và khởi động lại (~2–3 phút).
- Đăng nhập lại bằng **`NHOM20\Administrator`**, sau đó chạy 2 dòng sau để chắc chắn DNS trỏ về `127.0.0.1` (tránh bị đổi sang `::1`):

```powershell
$nic = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1
Set-DnsClientServerAddress -InterfaceIndex $nic.ifIndex -ServerAddresses ("127.0.0.1")
```

> **📸 CHỤP ẢNH NGAY TẠI ĐÂY (`00b_dc_base_ip_roles.png`)**  
> - **Mở:** **Server Manager → Local Server** trên `N20-DC01`.  
> - **Thấy rõ:** Computer name `N20-DC01`, Domain `nhom20.local`, IP `172.23.8.10`, cột trái đã có đủ `AD DS`, `DHCP`, `DNS`, `File and Storage Services`.  
> - **Lưu vào:** `configs/windows-server/00b_dc_base_ip_roles.png`

> **💾 CHỤP SNAPSHOT #1:** VMware → **VM → Snapshot → Take Snapshot** → đặt tên **`S1_N20_DC01_AD_Done`**.

---

## Phần 2: `N20-DC01` — OU/User/Group (AGDLP), DNS & 6 DHCP Scopes
*(Ước tính: 10–15 phút)*

### Bước 2.1: Tạo cây OU, Global Groups, Domain Local Groups (AGDLP) & Users
Mở **PowerShell (Admin)** trên `N20-DC01` và copy-paste khối sau:

```powershell
# Nhap mat khau chung cho cac tai khoan user lab (VD: Nhom20@2026)
$DefaultUserPassword = Read-Host -Prompt "Nhap mat khau chung cho user lab" -AsSecureString

Import-Module ActiveDirectory
$DomainDN = (Get-ADDomain).DistinguishedName
$RootOUName = "N20_VanPhongLuatSu"
$RootOUDN = "OU=$RootOUName,$DomainDN"

if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$RootOUDN'" -ErrorAction SilentlyContinue)) {
    New-ADOrganizationalUnit -Name $RootOUName -Path $DomainDN -ProtectedFromAccidentalDeletion $true
}

foreach ($ou in @("LuatSu", "TroLy", "HanhChinh", "IT", "Groups", "Workstations")) {
    $ouDN = "OU=$ou,$RootOUDN"
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$ouDN'" -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $ou -Path $RootOUDN -ProtectedFromAccidentalDeletion $true
    }
}

$GroupsOUDN = "OU=Groups,$RootOUDN"

foreach ($g in @("G_LuatSu", "G_TroLy", "G_HanhChinh", "G_IT")) {
    if (-not (Get-ADGroup -Filter "Name -eq '$g'" -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $g -SamAccountName $g -GroupCategory Security -GroupScope Global -Path $GroupsOUDN
    }
}

foreach ($dl in @("DL_HoSoVuViec_Modify", "DL_HoSoVuViec_ReadWrite", "DL_HanhChinh_Modify", "DL_TaiLieuChung_Read", "DL_TaiLieuChung_Modify")) {
    if (-not (Get-ADGroup -Filter "Name -eq '$dl'" -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $dl -SamAccountName $dl -GroupCategory Security -GroupScope DomainLocal -Path $GroupsOUDN
    }
}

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
    $targetOU = "OU=$($u.OU),$RootOUDN"
    if (-not (Get-ADUser -Filter "SamAccountName -eq '$($u.Sam)'" -ErrorAction SilentlyContinue)) {
        New-ADUser -Name $u.Name -SamAccountName $u.Sam -UserPrincipalName "$($u.Sam)@nhom20.local" `
            -Path $targetOU -AccountPassword $DefaultUserPassword -PasswordNeverExpires $true -Enabled $true
    }
    Add-ADGroupMember -Identity $u.Group -Members $u.Sam -ErrorAction SilentlyContinue
}

# Gan Global Groups -> Domain Local Groups (AGDLP)
Add-ADGroupMember -Identity "DL_HoSoVuViec_Modify"    -Members "G_LuatSu" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "DL_HoSoVuViec_ReadWrite" -Members "G_TroLy"  -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "DL_HanhChinh_Modify"     -Members "G_HanhChinh" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "DL_TaiLieuChung_Read"    -Members @("G_LuatSu", "G_TroLy", "G_HanhChinh", "G_IT") -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "DL_TaiLieuChung_Modify"  -Members @("G_LuatSu", "G_HanhChinh") -ErrorAction SilentlyContinue

# Them G_IT vao Builtin\Remote Desktop Users (yeu cau GPO RDP De 20)
Add-ADGroupMember -Identity "Remote Desktop Users" -Members "G_IT" -ErrorAction SilentlyContinue
Write-Host "[OK] Xong AD OU/User/Group!" -ForegroundColor Green
```

> **📸 CHỤP 2 ẢNH NGAY TẠI ĐÂY:**
> 1. **`01a_ad_ou_users_groups.png`** — Mở `dsa.msc`, mở rộng cây `N20_VanPhongLuatSu` hiển thị đủ các OU con và danh sách user/group.  
> 2. **`01b_ad_agdlp_and_rdp_group.png`** — Mở tab **Members** của `DL_HoSoVuViec_Modify` (chứa `G_LuatSu`), `DL_HoSoVuViec_ReadWrite` (chứa `G_TroLy`), và `Builtin → Remote Desktop Users` (chứa `G_IT`).  
> - **Lưu vào:** `configs/windows-server/`

### Bước 2.2: Cấu hình DNS (Forward Zone: `A`, `CNAME` & Reverse Zone: `PTR`)
Chạy trong **PowerShell (Admin)** trên `N20-DC01`:

```powershell
Import-Module DnsServer

# 1. Tao Reverse Lookup Zone cho 172.23.8.0/24 (8.23.172.in-addr.arpa)
if (-not (Get-DnsServerZone -Name "8.23.172.in-addr.arpa" -ErrorAction SilentlyContinue)) {
    Add-DnsServerPrimaryZone -NetworkID "172.23.8.0/24" -ReplicationScope "Domain"
}

# 2. Tao ban ghi A cho Ubuntu (web.nhom20.local & N20-LNX01.nhom20.local) kem PTR
Add-DnsServerResourceRecordA -ZoneName "nhom20.local" -Name "web" -IPv4Address "172.23.8.11" -CreatePtr -ErrorAction SilentlyContinue
Add-DnsServerResourceRecordA -ZoneName "nhom20.local" -Name "N20-LNX01" -IPv4Address "172.23.8.11" -ErrorAction SilentlyContinue

# 3. Tao ban ghi CNAME: www.nhom20.local -> web.nhom20.local
Add-DnsServerResourceRecordCName -ZoneName "nhom20.local" -Name "www" -HostNameAlias "web.nhom20.local." -ErrorAction SilentlyContinue

# 4. Tao ban ghi PTR cho N20-DC01 (172.23.8.10)
Add-DnsServerResourceRecordPtr -ZoneName "8.23.172.in-addr.arpa" -Name "10" -PtrDomainName "N20-DC01.nhom20.local." -ErrorAction SilentlyContinue

Get-DnsServerResourceRecord -ZoneName "nhom20.local" | Where-Object { $_.HostName -in @("N20-DC01","web","www","N20-LNX01") }
Get-DnsServerResourceRecord -ZoneName "8.23.172.in-addr.arpa"
```

> **📸 CHỤP ẢNH NGAY TẠI ĐÂY (`02_dns_zones.png`)**  
> - **Mở:** `dnsmgmt.msc` → chụp **Forward Lookup Zone `nhom20.local`** (thấy `A`, `CNAME`, `_msdcs`) và **Reverse Lookup Zone `8.23.172.in-addr.arpa`** (thấy 2 bản ghi `PTR` `.10` và `.11`).  
> - **Lưu vào:** `configs/windows-server/02_dns_zones.png`

### Bước 2.3: Authorize DHCP & Tạo đủ 6 DHCP Scopes theo bảng VLSM
Chạy trong **PowerShell (Admin)** trên `N20-DC01`:

```powershell
Import-Module DhcpServer

# 1. Authorize DHCP Server trong AD va tat canh bao Post-install
Add-DhcpServerInDC -DnsName "N20-DC01.nhom20.local" -IPAddress "172.23.8.10" -ErrorAction SilentlyContinue
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\ServerManager\Roles\12" -Name ConfigurationState -Value 2 -ErrorAction SilentlyContinue

# 2. Tao du 6 Scopes VLSM
$DnsIP = "172.23.8.10"
$DomainName = "nhom20.local"

$Scopes = @(
    @{ Name="N20-Scope1-LuatSu-Lab"; ScopeId="172.23.8.0";   Start="172.23.8.2";   End="172.23.8.62";  Mask="255.255.255.192"; ExS="172.23.8.2";   ExE="172.23.8.19";  GW="172.23.8.1"   },
    @{ Name="N20-Scope2-TroLy";      ScopeId="172.23.8.64";  Start="172.23.8.66";  End="172.23.8.94";  Mask="255.255.255.224"; ExS="172.23.8.66";  ExE="172.23.8.69";  GW="172.23.8.65"  },
    @{ Name="N20-Scope3-HanhChinh";  ScopeId="172.23.8.96";  Start="172.23.8.98";  End="172.23.8.110"; Mask="255.255.255.240"; ExS="172.23.8.98";  ExE="172.23.8.99";  GW="172.23.8.97"  },
    @{ Name="N20-Scope4-Server";     ScopeId="172.23.8.112"; Start="172.23.8.114"; End="172.23.8.126"; Mask="255.255.255.240"; ExS="172.23.8.114"; ExE="172.23.8.122"; GW="172.23.8.113" },
    @{ Name="N20-Scope5-MayIn";      ScopeId="172.23.8.128"; Start="172.23.8.130"; End="172.23.8.142"; Mask="255.255.255.240"; ExS="172.23.8.130"; ExE="172.23.8.135"; GW="172.23.8.129" },
    @{ Name="N20-Scope6-IT";         ScopeId="172.23.8.144"; Start="172.23.8.146"; End="172.23.8.150"; Mask="255.255.255.248"; ExS="172.23.8.146"; ExE="172.23.8.146"; GW="172.23.8.145" }
)

foreach ($s in $Scopes) {
    if (-not (Get-DhcpServerv4Scope -ScopeId $s.ScopeId -ErrorAction SilentlyContinue)) {
        Add-DhcpServerv4Scope -Name $s.Name -StartRange $s.Start -EndRange $s.End -SubnetMask $s.Mask -State Active
    }
    Add-DhcpServerv4ExclusionRange -ScopeId $s.ScopeId -StartRange $s.ExS -EndRange $s.ExE -ErrorAction SilentlyContinue
    Set-DhcpServerv4OptionValue -ScopeId $s.ScopeId -Router $s.GW -DnsServer $DnsIP -DnsDomain $DomainName
}

Restart-Service DHCPServer
Get-DhcpServerv4Scope | Format-Table ScopeId, Name, SubnetMask, StartRange, EndRange, State -AutoSize
```

> **📸 CHỤP ẢNH NGAY TẠI ĐÂY (`03a_dhcp_6scopes.png`)**  
> - **Mở:** `dhcpmgmt.msc` → mở rộng `IPv4` hiển thị **đủ 6 Scopes** đều mũi tên xanh Active (bắt buộc theo đề bài nhánh VMware).  
> - **Lưu vào:** `configs/windows-server/03a_dhcp_6scopes.png`  
> *(Ảnh `03b_dhcp_lab_pool_options_lease.png` sẽ chụp ở cuối Phần 5 sau khi `N20-CLI01` nhận IP để thấy luôn Address Leases!)*

> **💾 CHỤP SNAPSHOT #2:** VMware → đặt tên **`S2_N20_DC01_AD_DNS_DHCP`**.

---

## Phần 3: `N20-DC01` — Share/NTFS (Tắt kế thừa), DFS Namespace & 3 GPO
*(Ước tính: 15–20 phút)*

### Bước 3.1: (Rất nên chụp đối chứng) Chụp trạng thái NTFS TRƯỚC khi tắt kế thừa
Trước khi chạy script phân quyền, tạo nhanh thư mục `C:\Shares\HoSoVuViec` bằng lệnh `mkdir C:\Shares\HoSoVuViec`.

> **📸 CHỤP ẢNH ĐỐI CHỨNG (`04a_ntfs_before_hardening.png`)**  
> - **Mở:** Chuột phải `C:\Shares\HoSoVuViec` → **Properties → Security → Advanced**.  
> - **Thấy rõ:** Còn kế thừa quyền của **`Users`** và **`CREATOR OWNER`** từ ổ `C:\` (dùng để minh họa trực quan lỗi kinh điển mà đề bài cảnh báo & đối chiếu với file `buggy` của công cụ CLO4!).  
> - **Lưu vào:** `configs/windows-server/04a_ntfs_before_hardening.png`

### Bước 3.2: Phân quyền sâu Share & NTFS (Tắt kế thừa, gỡ `Users` & `CREATOR OWNER`)
Chạy khối lệnh sau trong **PowerShell (Admin)** trên `N20-DC01`:
- `HoSoVuViec`: **Luật sư = `Modify`**, **Trợ lý = `Read & Write` (không Delete)**, **Hành chính & IT = Không có quyền**.
- `HanhChinh`: **Hành chính = `Modify`**.
- `TaiLieuChung`: **Tất cả = `Read & Execute`**, **Luật sư & Hành chính = `Modify`**.

```powershell
$BaseDir = "C:\Shares"
New-Item -Path $BaseDir -ItemType Directory -Force | Out-Null

function Set-HardenedNtfsFolder {
    param([string]$Path, [string]$ShareName, [hashtable[]]$GroupRights)
    New-Item -Path $Path -ItemType Directory -Force | Out-Null
    if (-not (Get-SmbShare -Name $ShareName -ErrorAction SilentlyContinue)) {
        New-SmbShare -Name $ShareName -Path $Path -FullAccess "Authenticated Users" | Out-Null
    }
    $acl = Get-Acl -Path $Path
    $acl.SetAccessRuleProtection($true, $true) # Disable Inheritance + Convert to Explicit
    Set-Acl -Path $Path -AclObject $acl

    $acl = Get-Acl -Path $Path
    $toRemove = $acl.Access | Where-Object { $_.IdentityReference.Value -in @("BUILTIN\Users", "CREATOR OWNER") }
    foreach ($r in $toRemove) { [void]$acl.RemoveAccessRule($r) }

    $inherit = [System.Security.AccessControl.InheritanceFlags]::ContainerInherit -bor [System.Security.AccessControl.InheritanceFlags]::ObjectInherit
    $prop = [System.Security.AccessControl.PropagationFlags]::None
    foreach ($gr in $GroupRights) {
        $rule = New-Object System.Security.AccessControl.FileSystemAccessRule($gr.Identity, $gr.Rights, $inherit, $prop, [System.Security.AccessControl.AccessControlType]::Allow)
        $acl.AddAccessRule($rule)
    }
    Set-Acl -Path $Path -AclObject $acl
}

$ReadWriteNoDelete = [System.Security.AccessControl.FileSystemRights]::ReadAndExecute -bor [System.Security.AccessControl.FileSystemRights]::Write

Set-HardenedNtfsFolder -Path "$BaseDir\HoSoVuViec" -ShareName "HoSoVuViec$" -GroupRights @(
    @{ Identity = "NHOM20\DL_HoSoVuViec_Modify";    Rights = [System.Security.AccessControl.FileSystemRights]::Modify },
    @{ Identity = "NHOM20\DL_HoSoVuViec_ReadWrite"; Rights = $ReadWriteNoDelete }
)
Set-HardenedNtfsFolder -Path "$BaseDir\HanhChinh" -ShareName "HanhChinh$" -GroupRights @(
    @{ Identity = "NHOM20\DL_HanhChinh_Modify"; Rights = [System.Security.AccessControl.FileSystemRights]::Modify }
)
Set-HardenedNtfsFolder -Path "$BaseDir\TaiLieuChung" -ShareName "TaiLieuChung$" -GroupRights @(
    @{ Identity = "NHOM20\DL_TaiLieuChung_Read";   Rights = [System.Security.AccessControl.FileSystemRights]::ReadAndExecute },
    @{ Identity = "NHOM20\DL_TaiLieuChung_Modify"; Rights = [System.Security.AccessControl.FileSystemRights]::Modify }
)

# Tao 1 file mau trong HoSoVuViec de test quyen doc/xoa cua Tro ly
"Ho so vu an mau - Van phong Luat su Cong Ly - Nhom 20" | Out-File "$BaseDir\HoSoVuViec\HoSo_Mau_01.txt" -Encoding utf8
icacls "$BaseDir\HoSoVuViec"
```

> **📸 CHỤP ẢNH NGAY TẠI ĐÂY (`04b_ntfs_hosovuviec_hardened.png`)**  
> - **Mở:** Chuột phải `C:\Shares\HoSoVuViec` → **Properties → Security → Advanced** (thấy nút *Enable inheritance* tức đã tắt kế thừa, không còn `Users` & `CREATOR OWNER`, chỉ còn `Administrators`, `SYSTEM`, `DL_HoSoVuViec_Modify`, `DL_HoSoVuViec_ReadWrite`) + chụp kèm tab **Sharing → Permissions** (`Authenticated Users: Full Control`).  
> - **Lưu vào:** `configs/windows-server/04b_ntfs_hosovuviec_hardened.png`

### Bước 3.3: Tạo DFS Namespace (`\\nhom20.local\HoSo`)
Chạy trong **PowerShell (Admin)** trên `N20-DC01`:

```powershell
New-Item -Path "C:\DFSRoots\HoSo" -ItemType Directory -Force | Out-Null
if (-not (Get-SmbShare -Name "HoSo" -ErrorAction SilentlyContinue)) {
    New-SmbShare -Name "HoSo" -Path "C:\DFSRoots\HoSo" -FullAccess "Everyone" | Out-Null
}

New-DfsnRoot -Path "\\nhom20.local\HoSo" -TargetPath "\\N20-DC01.nhom20.local\HoSo" -Type DomainV2
New-DfsnFolder -Path "\\nhom20.local\HoSo\HoSoVuViec"   -TargetPath "\\N20-DC01.nhom20.local\HoSoVuViec$"
New-DfsnFolder -Path "\\nhom20.local\HoSo\HanhChinh"    -TargetPath "\\N20-DC01.nhom20.local\HanhChinh$"
New-DfsnFolder -Path "\\nhom20.local\HoSo\TaiLieuChung" -TargetPath "\\N20-DC01.nhom20.local\TaiLieuChung$"
```

Kiểm tra: Nhấn `Win + R` gõ `\\nhom20.local\HoSo` → hiện đủ 3 thư mục.

> **📸 CHỤP ẢNH NGAY TẠI ĐÂY (`05_dfs_namespace.png`)**  
> - **Mở:** `dfsmgmt.msc` → mở rộng `Namespaces → \\nhom20.local\HoSo` thấy đủ 3 Folder Targets.  
> - **Lưu vào:** `configs/windows-server/05_dfs_namespace.png`

### Bước 3.4: Bật Remote Desktop trên `N20-DC01`
Chạy trong **PowerShell (Admin)**:

```powershell
Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -Name "fDenyTSConnections" -Value 0
Enable-NetFirewallRule -DisplayGroup "Remote Desktop"
```

### Bước 3.5: Cấu hình 3 GPO bằng giao diện (`gpmc.msc`)
Nhấn `Win + R` → gõ `gpmc.msc` → Enter → mở rộng `nhom20.local`.

1. **GPO 1 — `N20-GPO-RDP-IT` (Chỉ group IT & Administrators được RDP vào DC):**
   - Chuột phải lên OU **`Domain Controllers`** *(bắt buộc đúng OU này, KHÔNG link vào OU `IT`!)* → **Create a GPO in this domain, and Link it here...** → tên `N20-GPO-RDP-IT`.
   - Chuột phải `N20-GPO-RDP-IT` → **Edit...** → vào:  
     `Computer Configuration → Policies → Windows Settings → Security Settings → Local Policies → User Rights Assignment`
   - Mở **`Allow log on through Remote Desktop Services`** → tick **Define these policy settings** → Add **`Administrators`** và **`NHOM20\G_IT`** → OK.

2. **GPO 2 — `N20-GPO-Map-DFS` (Tự động Map ổ đĩa `H:` → `\\nhom20.local\HoSo`):**
   - Chuột phải lên OU **`N20_VanPhongLuatSu`** → **Create a GPO in this domain, and Link it here...** → tên `N20-GPO-Map-DFS`.
   - **Edit...** → vào: `User Configuration → Preferences → Windows Settings → Drive Maps`.
   - Chuột phải khung phải → **New → Mapped Drive**:
     - Action: `Update` \| Location: `\\nhom20.local\HoSo` \| Tick `Reconnect` \| Label as: `HoSo Nhom 20` \| Drive Letter: **`H`**.

3. **GPO 3 — `N20-GPO-Screen-Lock` (Khóa màn hình sau 60 giây):**
   - Chuột phải lên OU **`N20_VanPhongLuatSu`** → **Create a GPO in this domain, and Link it here...** → tên `N20-GPO-Screen-Lock`.
   - **Edit...** → vào: `User Configuration → Policies → Administrative Templates → Control Panel → Personalization`.
   - Bật (**Enabled**) **đủ cả 4 mục**:
     - `Enable screen saver` → **Enabled**
     - `Password protect the screen saver` → **Enabled**
     - `Screen saver timeout` → **Enabled** → **`60`**
     - `Force specific screen saver` → **Enabled** → **`scrnsave.scr`**

Cuối cùng chạy lệnh cập nhật Policy trên `N20-DC01`:
```powershell
gpupdate /force
gpresult /r
```

> **📸 CHỤP 3 ẢNH NGAY TẠI ĐÂY:**
> 1. **`06a_gpo_links_tree.png`** — Cửa sổ `gpmc.msc` thấy rõ `N20-GPO-RDP-IT` nằm dưới `Domain Controllers` và 2 GPO còn lại dưới `N20_VanPhongLuatSu`.  
> 2. **`06b_gpo_settings_detail.png`** — Tab **Settings** (bấm *Show All*) của 3 GPO (thấy rõ danh sách RDP, Drive Map `H:`, và 4 mục Screen Saver).  
> 3. **`06c_dc_rdp_enabled_gpresult.png`** — Server Manager thấy `Remote Desktop: Enabled` + kết quả `gpresult /r` trên `N20-DC01` xác nhận `N20-GPO-RDP-IT` đã apply.  
> - **Lưu vào:** `configs/windows-server/`

> **💾 CHỤP SNAPSHOT #3:** VMware → đặt tên **`S3_N20_DC01_DFS_GPO`**.

---

## Phần 4: `N20-LNX01` (Ubuntu) — Hostname, IP tĩnh, Apache HTTPS & OpenSSH
*(Ước tính: ~10 phút)*

### Bước 4.1: Đổi hostname `N20-LNX01` và đặt IP tĩnh `172.23.8.11/26`
Bật máy ảo **Ubuntu (2)**, đăng nhập user `bang`, mở Terminal (`Ctrl + Alt + T`) và dán (`Ctrl + Shift + V`):

```bash
sudo hostnamectl set-hostname N20-LNX01

sudo tee /etc/netplan/01-netcfg.yaml > /dev/null <<'EOF'
network:
  version: 2
  ethernets:
    ens33:
      dhcp4: false
      addresses:
        - 172.23.8.11/26
      routes:
        - to: default
          via: 172.23.8.1
      nameservers:
        search: [nhom20.local]
        addresses: [172.23.8.10]
EOF

sudo chmod 600 /etc/netplan/01-netcfg.yaml
sudo netplan apply

hostname
ip -br a
ping -c 4 172.23.8.10
```

> **📸 CHỤP ẢNH NGAY TẠI ĐÂY (`07a_ubuntu_netplan_ping.png`)**  
> - **Thấy rõ:** `N20-LNX01`, `ens33` mang IP `172.23.8.11/26`, và `ping -c 4 172.23.8.10` thành công `0% packet loss`.  
> - **Lưu vào:** `configs/linux/07a_ubuntu_netplan_ping.png`

### Bước 4.2: Kích hoạt Apache HTTPS (self-signed), trang Web Nhóm 20 & Banner OpenSSH
Dán khối lệnh sau vào Terminal Ubuntu:

```bash
sudo a2enmod ssl
sudo a2ensite default-ssl

sudo tee /var/www/html/index.html > /dev/null <<'EOF'
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8" />
  <title>Văn phòng Luật sư Công Lý - Nhóm 20</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 40px; background: #f4f6f9; color: #1f2937; }
    .card { max-width: 720px; margin: auto; background: #fff; padding: 28px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.08); }
    h1 { color: #0f4c81; margin-top: 0; }
    .badge { display: inline-block; background: #0f4c81; color: #fff; padding: 4px 10px; border-radius: 4px; font-size: 13px; }
  </style>
</head>
<body>
  <div class="card">
    <span class="badge">NEES330380 | NHÓM 20 | N20-LNX01</span>
    <h1>Văn phòng Luật sư Công Lý</h1>
    <p>Cổng thông tin nội bộ chạy trên máy chủ <strong>Ubuntu Apache2 HTTPS</strong> (chứng chỉ tự ký SSL).</p>
    <ul>
      <li><strong>Tên miền:</strong> www.nhom20.local (CNAME trỏ về web.nhom20.local)</li>
      <li><strong>Địa chỉ IP:</strong> 172.23.8.11/26</li>
      <li><strong>Dịch vụ Linux:</strong> HTTPS (TCP 443) &amp; OpenSSH (TCP 22)</li>
    </ul>
  </div>
</body>
</html>
EOF

sudo tee /etc/issue.net > /dev/null <<'EOF'
****************************************************************
*    VAN PHONG LUAT SU CONG LY - NHOM 20 (N20-LNX01)           *
*    He thong quan tri noi bo qua OpenSSH (172.23.8.11/26)     *
****************************************************************
EOF

if sudo grep -qE '^#?Banner\s+' /etc/ssh/sshd_config; then
  sudo sed -i 's|^#\?Banner\s\+.*|Banner /etc/issue.net|' /etc/ssh/sshd_config
else
  echo "Banner /etc/issue.net" | sudo tee -a /etc/ssh/sshd_config > /dev/null
fi

sudo apache2ctl configtest
sudo sshd -t
sudo systemctl enable --now apache2 ssh
sudo systemctl restart apache2 ssh
sudo ufw allow 22/tcp 2>/dev/null || true
sudo ufw allow 80/tcp 2>/dev/null || true
sudo ufw allow 443/tcp 2>/dev/null || true

sudo ss -tlnp | grep -E ':22|:80|:443'
systemctl is-active apache2 ssh
curl -kI https://127.0.0.1
```

> **📸 CHỤP ẢNH & COPY FILE CONFIG NGAY TẠI ĐÂY:**
> - **Ảnh `07b_ubuntu_apache_ssh_status.png`:** Terminal hiển thị `ss -tlnp` mở đủ port `22`, `80`, `443`, `apache2`/`ssh` trạng thái `active`, và `curl -kI https://127.0.0.1` trả về `HTTP/1.1 200 OK` → lưu vào `configs/linux/`.
> - **Copy 5 file config thật** về thư mục `configs/linux/` trên máy thật (để nộp sản phẩm *File cấu hình*):  
>   `/etc/netplan/01-netcfg.yaml`, `/etc/apache2/sites-available/default-ssl.conf`, `/var/www/html/index.html`, `/etc/ssh/sshd_config`, `/etc/issue.net`.

> **💾 CHỤP SNAPSHOT UBUNTU:** VMware → đặt tên **`S3_N20_LNX01_Done`**.

---

## Phần 5: `N20-CLI01` (Windows Client) — DHCP, Đổi tên & Join Domain
*(Ước tính: 10–15 phút)*

### Bước 5.1: Nhận IP động từ `N20-DC01`
Bật máy ảo **CLIENT** (khi `N20-DC01` và `N20-LNX01` đang chạy). Đảm bảo card mạng để chế độ tự động nhận IP & DNS (DHCP). Mở CMD (Admin) chạy:

```cmd
ipconfig /release
ipconfig /renew
ipconfig /all
```

Kiểm tra phải nhận IP thuộc `172.23.8.20 – .60`, Mask `255.255.255.192`, Gateway `172.23.8.1`, DHCP & DNS `172.23.8.10`.

### Bước 5.2: Đổi tên `N20-CLI01` & Join Domain `nhom20.local`
1. Nhấn `Win + R` → gõ `sysdm.cpl` → tab **Computer Name → Change...**:
   - Computer name: **`N20-CLI01`**
   - Member of: chọn **Domain** → gõ **`nhom20.local`** → OK.
2. Nhập tài khoản: `NHOM20\Administrator` + mật khẩu Server → thấy *"Welcome to the nhom20.local domain"* → **Restart Now**.
3. Trên **`N20-DC01`**, mở `dsa.msc` → vào `Computers` → chuột phải **`N20-CLI01`** → **Move...** sang `N20_VanPhongLuatSu → Workstations`.

> **📸 CHỤP ẢNH DHCP LEASE NGAY TẠI ĐÂY (`03b_dhcp_lab_pool_options_lease.png`)**  
> - **Mở trên `N20-DC01`:** `dhcpmgmt.msc` → Scope 1 (`172.23.8.0/26`) → chụp **Address Pool** (thấy Exclusion `.1–.19`), **Scope Options** (`003`, `006`, `015`) và **Address Leases** (thấy rõ `N20-CLI01.nhom20.local` đã được cấp IP!).  
> - **Lưu vào:** `configs/windows-server/03b_dhcp_lab_pool_options_lease.png`

---

## Phần 6: Kiểm thử 14 Test Case (`TC-01` → `TC-14`) & Snapshot cuối
*(Ước tính: 25–35 phút — Lưu toàn bộ ảnh vào `evidence/screenshots/`)*

### 6.1. Kiểm thử hạ tầng mạng cơ bản trên `N20-CLI01`
1. **DHCP:** Chạy `ipconfig /all`  
   > 📸 Lưu **`evidence/screenshots/TC01_dhcp_ipconfig.png`**
2. **Ping & Tracert:** Chạy `ping -n 3 172.23.8.10`, `ping -n 3 172.23.8.11`, `tracert -d 172.23.8.11`  
   > 📸 Lưu **`evidence/screenshots/TC02_ping_tracert.png`**
3. **DNS Forward & Reverse:** Chạy `nslookup nhom20.local`, `nslookup www.nhom20.local`, `nslookup 172.23.8.11`  
   > 📸 Lưu **`evidence/screenshots/TC03_dns_nslookup.png`**
4. **Join Domain:** Chạy `systeminfo | findstr /B /C:"Host Name" /C:"Domain"` (hoặc mở `sysdm.cpl`)  
   > 📸 Lưu **`evidence/screenshots/TC04_join_domain.png`**

### 6.2. Kiểm thử DFS & Phân quyền sâu Share/NTFS (Sign out / Sign in 4 tài khoản)
5. **Luật sư (`NHOM20\luatsu01` — quyền `Modify`):**  
   Mở `H:\HoSoVuViec` → tạo `luatsu_test.txt`, sửa, lưu, rồi **xóa** file → **Thành công**.  
   > 📸 Lưu **`evidence/screenshots/TC05_dfs_luatsu_modify.png`**
6. **Trợ lý (`NHOM20\troly01` — quyền `Read & Write`, KHÔNG Delete):**  
   Mở `H:\HoSoVuViec` → đọc `HoSo_Mau_01.txt` (OK), tạo & lưu `troly_note.txt` (OK), bấm **Delete** file → **Access Denied**!  
   > 📸 Lưu **`evidence/screenshots/TC06_dfs_troly_read_write_no_delete.png`** *(chụp thấy cả file `troly_note.txt` vừa tạo lẫn hộp thoại Access Denied khi xóa)*
7. **Hành chính & IT (`NHOM20\hanhchinh01`, sau đó `NHOM20\it01` — Không có quyền):**  
   Mở `H:\HoSoVuViec` → **Access is denied**!  
   > 📸 Lưu **`evidence/screenshots/TC07_dfs_hanhchinh_it_denied.png`**

### 6.3. Kiểm thử 3 Group Policy Objects
8. **GPO 1 — RDP vào DC bằng IT (Thành công):**  
   Đăng nhập `NHOM20\it01`, chạy `mstsc /v:172.23.8.10` → đăng nhập `NHOM20\it01` → **vào được `N20-DC01`**! *(Sau khi chụp thì Sign out phiên RDP.)*  
   > 📸 Lưu **`evidence/screenshots/TC08_gpo_rdp_it_success.png`**
9. **GPO 1 — RDP vào DC bằng Non-IT (Bị chặn):**  
   Chạy `mstsc /v:172.23.8.10` → thử đăng nhập `NHOM20\luatsu01` → **bị từ chối**!  
   > 📸 Lưu **`evidence/screenshots/TC09_gpo_rdp_non_it_denied.png`**
10. **GPO 2 — Map ổ đĩa DFS (`H:`) & `gpresult /r`:**  
    Đăng nhập `NHOM20\luatsu01`, mở `This PC` (thấy ổ `H:`) + CMD chạy `gpresult /r` (thấy `N20-GPO-Map-DFS` & `N20-GPO-Screen-Lock`).  
    > 📸 Lưu **`evidence/screenshots/TC10_gpo_map_drive_dfs.png`**
11. **GPO 3 — Khóa màn hình (Screen Lock 60 giây):**  
    Để yên `N20-CLI01` đúng 60 giây không đụng chuột/phím → màn hình tự khóa đòi mật khẩu khi di chuột.  
    > 📸 Lưu **`evidence/screenshots/TC11_gpo_screen_lock.png`**

### 6.4. Kiểm thử dịch vụ Ubuntu (`HTTPS` & `SSH`) và Công cụ CLO4
12. **Web Apache HTTPS:** Trên trình duyệt của `N20-CLI01`, mở `https://www.nhom20.local` → bấm **Advanced → Continue** → thấy trang *Văn phòng Luật sư Công Lý — Nhóm 20* (bấm xem thêm chứng chỉ tự ký SSL).  
    > 📸 Lưu **`evidence/screenshots/TC12_ubuntu_https_web.png`**
13. **OpenSSH từ Windows Client:** Trên CMD/PowerShell của `N20-CLI01`, chạy:
    ```cmd
    ssh bang@web.nhom20.local
    ```
    Gõ `yes`, nhập mật khẩu `bang`, thấy **Banner Nhóm 20**, chạy tiếp `hostname && ip -br a && systemctl is-active apache2`.  
    > 📸 Lưu **`evidence/screenshots/TC13_windows_ssh_ubuntu.png`**
14. **Công cụ Python CLO4 (chạy trên máy thật):**
    ```powershell
    cd D:\Workspace\nees330380-nhom20-lawfirm\tool-effective-permissions
    uv run effective-perms --groups data/group_members.csv --perms data/folder_permissions_fixed.csv --compare-perms data/folder_permissions_buggy.csv --folder HoSoVuViec
    ```
    > 📸 Lưu **`evidence/screenshots/TC14_clo4_effective_perms.png`**

> **💾 CHỤP SNAPSHOT CUỐI CÙNG (`S4_Ready_For_Defense`) CHO CẢ 3 MÁY ẢO** để sẵn sàng mang đi bảo vệ trực tiếp!

---

## Phần 7: Xử lý nhanh các lỗi thường gặp (Troubleshooting)

1. **Client không nhận IP `172.23.8.x` (nhận `169.254.x.x` APIPA):**
   - Kiểm tra DHCP trên `N20-DC01` đã Authorize (mũi tên xanh) chưa; card mạng cả 2 máy có cùng `VMnet2` chưa; chạy `Restart-Service DHCPServer` trên DC.
2. **Client không Join Domain được (*Domain Controller could not be contacted*):**
   - Chạy `ipconfig /all`: DNS Server **bắt buộc phải là `172.23.8.10`** (không để `8.8.8.8`). Kiểm tra `ping 172.23.8.10`.
3. **Đăng nhập user domain mà chưa thấy ổ `H:`:**
   - Chạy `gpupdate /force` trên Client rồi **Sign out** và đăng nhập lại. Kiểm tra trong `dsa.msc` user có nằm dưới `OU=N20_VanPhongLuatSu` không.
4. **Trợ lý vẫn xóa được file do chính mình tạo trong `HoSoVuViec`:**
   - Kiểm tra `C:\Shares\HoSoVuViec → Properties → Security → Advanced`: phải gỡ **cả `BUILTIN\Users` VÀ `CREATOR OWNER`**.
5. **User IT không RDP vào DC được:**
   - Kiểm tra đủ 3 điều kiện: (a) Remote Desktop trên DC đã `Enabled`; (b) `G_IT` nằm trong `Builtin\Remote Desktop Users`; (c) `N20-GPO-RDP-IT` link đúng vào OU **`Domain Controllers`** và đã chạy `gpupdate /force` trên DC.

---

## Phần 8: Bảng tổng hợp Checklist 29 Ảnh chụp Báo cáo

### Nhóm A — Hạ tầng & Windows Server (`configs/windows-server/`) — 13 ảnh
- [ ] `00a_vmnet2_no_dhcp.png` — VMnet2 Host-Only đã tắt DHCP
- [ ] `00b_dc_base_ip_roles.png` — Server Manager (`N20-DC01`, `172.23.8.10`, 4 Roles)
- [ ] `01a_ad_ou_users_groups.png` — Cây OU & User trong `dsa.msc`
- [ ] `01b_ad_agdlp_and_rdp_group.png` — Members nhóm `DL_*` (AGDLP) & `Remote Desktop Users` (`G_IT`)
- [ ] `02_dns_zones.png` — DNS Forward (`A`, `CNAME`, `_msdcs`) & Reverse (`PTR`)
- [ ] `03a_dhcp_6scopes.png` — Danh sách đủ 6 DHCP Scopes Active
- [ ] `03b_dhcp_lab_pool_options_lease.png` — Scope 1 Pool/Exclusion, Options & Lease của `N20-CLI01`
- [ ] `04a_ntfs_before_hardening.png` — NTFS mặc định trước khi tắt kế thừa (còn `Users`)
- [ ] `04b_ntfs_hosovuviec_hardened.png` — NTFS sau khi tắt kế thừa/gỡ `Users` & `CREATOR OWNER` + Tab Share
- [ ] `05_dfs_namespace.png` — `dfsmgmt.msc` (`\\nhom20.local\HoSo` + 3 targets)
- [ ] `06a_gpo_links_tree.png` — Cây link 3 GPO trong `gpmc.msc`
- [ ] `06b_gpo_settings_detail.png` — Tab Settings chi tiết của cả 3 GPO
- [ ] `06c_dc_rdp_enabled_gpresult.png` — Remote Desktop Enabled + `gpresult /r` trên `N20-DC01`

### Nhóm B — Linux Ubuntu (`configs/linux/`) — 2 ảnh + 5 file config
- [ ] `07a_ubuntu_netplan_ping.png` — `hostname`, `ip -br a`, `ping 172.23.8.10`
- [ ] `07b_ubuntu_apache_ssh_status.png` — `ss -tlnp`, `apache2`/`ssh` active, `curl -kI https://127.0.0.1`
- [ ] Copy 5 file config: `01-netcfg.yaml`, `default-ssl.conf`, `index.html`, `sshd_config`, `issue.net`

### Nhóm C — Minh chứng Kiểm thử (`evidence/screenshots/`) — 14 ảnh
- [ ] `TC01_dhcp_ipconfig.png` \| `TC02_ping_tracert.png` \| `TC03_dns_nslookup.png` \| `TC04_join_domain.png`
- [ ] `TC05_dfs_luatsu_modify.png` \| `TC06_dfs_troly_read_write_no_delete.png` \| `TC07_dfs_hanhchinh_it_denied.png`
- [ ] `TC08_gpo_rdp_it_success.png` \| `TC09_gpo_rdp_non_it_denied.png` \| `TC10_gpo_map_drive_dfs.png` \| `TC11_gpo_screen_lock.png`
- [ ] `TC12_ubuntu_https_web.png` \| `TC13_windows_ssh_ubuntu.png` \| `TC14_clo4_effective_perms.png`
