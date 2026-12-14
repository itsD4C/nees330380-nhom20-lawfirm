# Runbook 05: Join Domain trên `N20-CLI01` & Kiểm thử Toàn diện

> **Phụ trách chính:** TV2 (Join Domain) & TV4 (Kiểm thử + Chụp ảnh minh chứng)  
> **Điều kiện trước khi chạy:** `N20-DC01` và `N20-LNX01` đang bật; `N20-CLI01` kết nối `VMnet2` ở chế độ nhận IP/DNS tự động (DHCP).

---

## Bước 5.1: Kiểm tra nhận IP từ DHCP và Join Domain `nhom20.local`
1. Trên `N20-CLI01`, mở CMD chạy:
   ```cmd
   ipconfig /release
   ipconfig /renew
   ipconfig /all
   ```
   Xác nhận:
   - IPv4 Address thuộc `172.23.8.20 – 172.23.8.60`
   - Subnet Mask: `255.255.255.192`
   - Default Gateway: `172.23.8.1`
   - DHCP Server & DNS Server: `172.23.8.10`
2. Kiểm tra phân giải tên nội bộ:
   ```cmd
   nslookup nhom20.local
   nslookup www.nhom20.local
   ```
3. **Join Domain:**
   - Mở `sysdm.cpl` → tab **Computer Name** → **Change...** → chọn **Domain:** gõ **`nhom20.local`** → OK.
   - Nhập tài khoản Join Domain: `NHOM20\Administrator` + mật khẩu.
   - Hiện thông báo *"Welcome to the nhom20.local domain"* → khởi động lại `N20-CLI01`.
4. **Di chuyển Computer Object `N20-CLI01` vào OU của nhóm:**
   - Trên `N20-DC01`, mở `dsa.msc` → vào container `Computers` → chuột phải **`N20-CLI01`** → **Move...** sang `OU=N20_VanPhongLuatSu` (nên tạo thêm `OU=Workstations` bên dưới `N20_VanPhongLuatSu` hoặc để trong `N20_VanPhongLuatSu`).

---

## Bước 5.2: Thực hiện đủ 14 Test Case & Chụp ảnh Minh chứng
Thực hiện tuần tự theo bảng `docs/test-plan/test-cases.md` (`TC-01` đến `TC-14`). Lưu ý:
1. **Kiểm tra tài khoản từng phòng ban (Sign out → Sign in Other user):**
   - `NHOM20\luatsu01`: Vào ổ `H:` (hoặc `\\nhom20.local\HoSo`) → `HoSoVuViec` → thử tạo `an_01.txt`, sửa và xóa 1 file test → **thành công**.
   - `NHOM20\troly01`: Vào `HoSoVuViec` → mở đọc `an_01.txt` (thành công), tạo & ghi file `bien_ban.txt` (thành công), thử **Delete** file → **Access Denied**!
   - `NHOM20\hanhchinh01` và `NHOM20\it01`: Vào `HoSoVuViec` → **Access Denied**.
2. **Kiểm tra 3 GPO:**
   - Chạy `gpupdate /force` và `gpresult /r` trên `N20-CLI01` (với user domain) và trên `N20-DC01` (với GPO RDP).
   - Chạy `mstsc /v:172.23.8.10`: thử `NHOM20\it01` (**vào được DC**) và `NHOM20\luatsu01` (**bị từ chối**). *(Lưu ý: chỉ test khi đã chụp Snapshot, tránh ngắt phiên đang thao tác.)*
   - Kiểm tra ổ **`H:`** tự động mount trong `This PC`.
   - Chờ 60 giây không đụng chuột/phím trên `N20-CLI01` để xác nhận tự động khóa màn hình (Screen Saver password lock).
3. **Kiểm tra dịch vụ Ubuntu (`N20-LNX01`) từ `N20-CLI01`:**
   - Mở Edge/Chrome vào `https://www.nhom20.local` → chọn **Advanced → Continue to www.nhom20.local (unsafe)** (vì self-signed cert) → thấy trang web Văn phòng Luật sư Công Lý — Nhóm 20.
   - Mở PowerShell/CMD gõ `ssh nhom20admin@web.nhom20.local` → thấy **Banner Nhóm 20**, đăng nhập thành công.
4. Có thể chạy script hỗ trợ `scripts/windows/04-verify-client.ps1` trên `N20-CLI01` để in gọn thông tin mạng, DNS, `gpresult` phục vụ đối chiếu nhanh.

---

## Bước 5.3: Chụp Snapshot Cuối (`S4_Ready_For_Defense`)
- Chụp Snapshot #4 cho **cả 3 máy ảo** ở trạng thái đang bật/sạch sẽ để mang đi bảo vệ trực tiếp trên lớp!
