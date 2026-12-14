# Runbook 02: Cấu hình AD DS, OU/User/Group (AGDLP), DNS & DHCP trên `N20-DC01`

> **Phụ trách chính:** TV1 | **Máy thực hiện:** `N20-DC01` (`172.23.8.10/26`)

---

## Bước 2.1: Cài đặt và Promote Active Directory Domain Services (`nhom20.local`)
1. Mở **Server Manager** → **Add roles and features** → cài đặt:
   - `Active Directory Domain Services` (AD DS)
   - `DNS Server`
   - `DHCP Server`
   - Mở rộng **File and Storage Services → File and iSCSI Services → `DFS Namespaces`** (cài luôn để dùng cho Runbook 03).
2. Bấm cờ thông báo vàng → **Promote this server to a domain controller**:
   - Chọn **Add a new forest** → Root domain name: **`nhom20.local`**.
   - NetBIOS domain name: **`NHOM20`**.
   - Đặt mật khẩu DSRM (ghi chú chung cho nhóm, VD: `Nhom20@2026`).
   - Hoàn tất wizard và khởi động lại `N20-DC01`.
3. Đăng nhập lại bằng tài khoản **`NHOM20\Administrator`**.

---

## Bước 2.2: Tạo cấu trúc OU, User & Group theo mô hình AGDLP
Có 2 cách thực hiện (khuyến nghị **dùng script PowerShell mẫu** cho nhanh và chuẩn 100% chính tả, sau đó mở `dsa.msc` kiểm tra và chụp ảnh):

- **Cách nhanh (Chạy script mẫu):** Copy file `scripts/windows/01-create-ad-structure.ps1` vào `N20-DC01`, mở PowerShell (Run as Administrator) và chạy:
  ```powershell
  Set-ExecutionPolicy Bypass -Scope Process -Force
  .\01-create-ad-structure.ps1
  ```
- **Cấu trúc tạo ra (khớp với dữ liệu công cụ CLO4):**
  - **OU gốc:** `OU=N20_VanPhongLuatSu,DC=nhom20,DC=local`
    - `OU=LuatSu` → users: `luatsu01`, `luatsu02`
    - `OU=TroLy` → users: `troly01`, `troly02`
    - `OU=HanhChinh` → users: `hanhchinh01`, `hanhchinh02`
    - `OU=IT` → users: `it01`, `it02`
    - `OU=Groups` → chứa nhóm:
      - **Global Groups (vai trò):** `G_LuatSu`, `G_TroLy`, `G_HanhChinh`, `G_IT`
      - **Domain Local Groups (tài nguyên):**
        - `DL_HoSoVuViec_Modify` ← thành viên: `G_LuatSu`
        - `DL_HoSoVuViec_ReadWrite` ← thành viên: `G_TroLy`
        - `DL_HanhChinh_Modify` ← thành viên: `G_HanhChinh`
        - `DL_TaiLieuChung_Read` ← thành viên: `G_LuatSu`, `G_TroLy`, `G_HanhChinh`, `G_IT`
        - `DL_TaiLieuChung_Modify` ← thành viên: `G_LuatSu`, `G_HanhChinh`
  - **Quyền RDP cho IT:** Thêm `G_IT` vào nhóm **`Builtin\Remote Desktop Users`**.
- Mở **`dsa.msc`** kiểm tra cây OU, thành viên các nhóm và **chụp ảnh cấu hình** lưu vào `configs/windows-server/`.

---

## Bước 2.3: Cấu hình DNS (`dnsmgmt.msc`)
1. Mở **DNS Manager** (`dnsmgmt.msc`) → `N20-DC01`.
2. Trong **Forward Lookup Zones → `nhom20.local`**:
   - Kiểm tra bản ghi `A` của `N20-DC01` (`172.23.8.10`) và các bản ghi `_msdcs` (SRV records của AD).
   - Tạo mới **Host (A)**: Name = `web`, IP = `172.23.8.11` (tích *Create associated pointer (PTR) record* nếu đã tạo Reverse Zone).
   - Tạo mới **Alias (CNAME)**: Alias name = `www`, FQDN target = `web.nhom20.local.`.
3. Trong **Reverse Lookup Zones**:
   - Tạo Primary Zone kiểu IPv4 Reverse Lookup Zone, Network ID = `172.23.8` (`8.23.172.in-addr.arpa`).
   - Đảm bảo có bản ghi **PTR** cho `.10` (`N20-DC01.nhom20.local`) và `.11` (`web.nhom20.local`).
4. **Chụp ảnh Forward & Reverse Zone** lưu vào `configs/windows-server/`.

---

## Bước 2.4: Cấu hình DHCP đủ 6 Scopes (`dhcpmgmt.msc`)
1. Trong Server Manager → bấm cờ vàng **Complete DHCP configuration** → Authorize DHCP Server bằng tài khoản `NHOM20\Administrator`.
2. Chạy script mẫu `scripts/windows/02-create-dhcp-scopes.ps1` (hoặc tạo thủ công trong `dhcpmgmt.msc`):
   - **Scope 1 (Lab Active):** `LuatSu-Lab` — Network `172.23.8.0/26`, Pool `.2 – .62`, Exclusion `.1 – .19`, Option 003 Router `172.23.8.1`, Option 006 DNS `172.23.8.10`, Option 015 `nhom20.local`.
   - **Scope 2–6 (Tạo & chụp cấu hình theo quy hoạch VLSM):** `TroLy` (`.64/27`), `HanhChinh` (`.96/28`), `Server` (`.112/28`), `MayIn` (`.128/28`), `IT` (`.144/29`).
3. Kiểm tra trạng thái cả 6 Scope đều Active (mũi tên xanh), **chụp ảnh danh sách 6 scopes và Address Pool / Scope Options**.

---

## Bước 2.5: Chụp VMware Snapshot #2 (`S2_AD_DNS_DHCP`)
- Sau khi hoàn tất AD, DNS và DHCP, chụp Snapshot #2 trên `N20-DC01`.
