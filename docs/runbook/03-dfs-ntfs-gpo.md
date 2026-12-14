# Runbook 03: Cấu hình DFS Namespace, Share/NTFS & 3 GPO trên `N20-DC01`

> **Phụ trách chính:** TV1 | **Máy thực hiện:** `N20-DC01`

---

## Bước 3.1: Tạo thư mục chia sẻ & Phân quyền sâu Share / NTFS
Theo yêu cầu đã chốt cho Đề 20:
- `C:\Shares\HoSoVuViec` (Share ẩn `HoSoVuViec$`):
  - **Luật sư (`DL_HoSoVuViec_Modify`)**: **Modify** (Đọc, Ghi, Thực thi, Xóa).
  - **Trợ lý (`DL_HoSoVuViec_ReadWrite`)**: **Read & Write — KHÔNG được xóa** (`ReadAndExecute` + `Write`).
  - **Hành chính & IT**: **Không có quyền** (truy cập phải báo *Access Denied*).
  - **LƯU Ý KỸ THUẬT CỰC KỲ QUAN TRỌNG:** Khi bấm **Disable inheritance → Convert inherited permissions...**, ngoài nhóm **`BUILTIN\Users`**, ổ `C:\` của Windows Server thường kế thừa thêm **`CREATOR OWNER`** (cấp Full Control cho người tạo file!). **Phải gỡ cả `BUILTIN\Users` VÀ `CREATOR OWNER`**, nếu không Trợ lý vẫn tự xóa được file do chính mình vừa tạo! Chỉ giữ lại `Administrators (Full)`, `SYSTEM (Full)`, `DL_HoSoVuViec_Modify (Modify)`, `DL_HoSoVuViec_ReadWrite (Read & Execute + Write)`.
- `C:\Shares\HanhChinh` (Share `HanhChinh$`): tắt kế thừa, gỡ `Users` & `CREATOR OWNER`, giữ `Administrators`, `SYSTEM`, `DL_HanhChinh_Modify (Modify)`.
- `C:\Shares\TaiLieuChung` (Share `TaiLieuChung$`): tắt kế thừa, gỡ `Users` & `CREATOR OWNER`, giữ `Administrators`, `SYSTEM`, `DL_TaiLieuChung_Read (Read & Execute)`, `DL_TaiLieuChung_Modify (Modify)`.
- **Share Permissions (cả 3 thư mục):** Cấp `NHOM20\Authenticated Users` = **Full Control** *(hoặc **Change** — để khớp 100% mô hình quản trị khuyến nghị ở Chương 5 và dữ liệu kiểm thử của công cụ CLO4)*.

*(Có thể chạy script mẫu `scripts/windows/03-setup-shares-and-ntfs.ps1` rồi kiểm tra lại bằng GUI Properties → Security → Advanced để chụp ảnh minh chứng.)*

---

## Bước 3.2: Tạo DFS Namespace (`\\nhom20.local\HoSo`)
1. Mở **DFS Management** (`dfsmgmt.msc`).
2. Chuột phải **Namespaces** → **New Namespace...**:
   - Server: `N20-DC01.nhom20.local`
   - Namespace name: **`HoSo`**
   - Type: **Domain-based namespace** (`\\nhom20.local\HoSo`).
3. Trong namespace `\\nhom20.local\HoSo`, chuột phải → **New Folder...** tạo 3 folder trỏ tới các share target trên `N20-DC01`:
   - `HoSoVuViec` → target `\\N20-DC01.nhom20.local\HoSoVuViec$`
   - `HanhChinh` → target `\\N20-DC01.nhom20.local\HanhChinh$`
   - `TaiLieuChung` → target `\\N20-DC01.nhom20.local\TaiLieuChung$`
4. Thử mở Run (`Win + R`) ngay trên `N20-DC01` gõ `\\nhom20.local\HoSo` để xác nhận thấy cả 3 thư mục. **Chụp ảnh `dfsmgmt.msc`**.

---

## Bước 3.3: Cấu hình 3 Group Policy Objects (`gpmc.msc`)

Mở **Group Policy Management** (`gpmc.msc`) → mở rộng Forest `nhom20.local` → Domains → `nhom20.local`.

### GPO 1: `N20-GPO-RDP-IT` — Chỉ group IT được Remote Desktop vào DC
1. **Bật Remote Desktop trên `N20-DC01`:**
   - Server Manager → Local Server → **Remote Desktop** → chọn **Allow remote connections to this computer** (giữ NLA).
   - Xác nhận nhóm **`G_IT`** đã nằm trong **`Builtin\Remote Desktop Users`** (Runbook 02).
2. **Tạo và Link GPO đúng chỗ (bắt buộc):**
   - Chuột phải lên OU **`Domain Controllers`** → **Create a GPO in this domain, and Link it here...** → đặt tên **`N20-GPO-RDP-IT`**.
   - *(Cẩn trọng: Không link vào OU `IT`, vì chính sách User Rights Assignment là Computer Configuration áp lên máy chủ DC nằm trong OU `Domain Controllers`!)*
3. Chỉnh sửa **`N20-GPO-RDP-IT`**:
   - Vào đường dẫn: `Computer Configuration → Policies → Windows Settings → Security Settings → Local Policies → User Rights Assignment`.
   - Mở mục **`Allow log on through Remote Desktop Services`**:
     - Tick **Define these policy settings**.
     - Add cả **`Administrators`** (tránh tự khóa quyền Admin!) và **`NHOM20\G_IT`**.
   - Mở mục **`Deny log on through Remote Desktop Services`** *(nên kiểm tra để không chặn nhầm; tốt nhất không thêm nếu chỉ cần Allow list nghiêm ngặt, vì nguyên tắc Windows: tài khoản không nằm trong Allow list sẽ bị từ chối)*.

### GPO 2: `N20-GPO-Map-DFS` — Tự động Map ổ đĩa mạng DFS (`H:`)
1. Chuột phải lên OU **`N20_VanPhongLuatSu`** → **Create a GPO in this domain, and Link it here...** → đặt tên **`N20-GPO-Map-DFS`**.
2. Chỉnh sửa **`N20-GPO-Map-DFS`**:
   - Vào: `User Configuration → Preferences → Windows Settings → Drive Maps`.
   - Chuột phải → **New → Mapped Drive**:
     - Action: **Update** (hoặc Replace)
     - Location: **`\\nhom20.local\HoSo`**
     - Tick **Reconnect**
     - Label as: **`HoSo Nhom 20`**
     - Drive Letter: Use **`H:`**.

### GPO 3: `N20-GPO-Screen-Lock` — Chính sách khóa màn hình
1. Chuột phải lên OU **`N20_VanPhongLuatSu`** → **Create a GPO in this domain, and Link it here...** → đặt tên **`N20-GPO-Screen-Lock`**.
2. Chỉnh sửa **`N20-GPO-Screen-Lock`**:
   - Vào: `User Configuration → Policies → Administrative Templates → Control Panel → Personalization`.
   - Bật (**Enabled**) đầy đủ cả 4 chính sách sau (để Windows 10/11 chắc chắn khóa khi demo):
     1. **`Enable screen saver`** → `Enabled`
     2. **`Password protect the screen saver`** → `Enabled`
     3. **`Screen saver timeout`** → `Enabled` → đặt **`60`** giây (1 phút — dễ chờ kiểm chứng khi demo!)
     4. **`Force specific screen saver`** → `Enabled` → Screen saver executable name: **`scrnsave.scr`**.
   - *(Tùy chọn bổ sung trong Computer Configuration → Windows Settings → Security Settings → Local Policies → Security Options: `Interactive logon: Machine inactivity limit` = `60` seconds — lưu ý nếu đặt cái này trên DC thì màn hình DC cũng khóa sau 60s khi đang bảo vệ, nên chỉ link lên OU chứa Client nếu muốn an toàn cho buổi bảo vệ!)*

---

## Bước 3.4: Cập nhật Policy & Chụp Snapshot #3 (`S3_DFS_GPO_Done`)
1. Trên `N20-DC01`, chạy PowerShell:
   ```powershell
   gpupdate /force
   ```
2. **Chụp ảnh màn hình `gpmc.msc`** hiển thị rõ vị trí link của cả 3 GPO.
3. Chụp **VMware Snapshot #3 (`S3_DFS_GPO_Done`)** cho `N20-DC01`.
