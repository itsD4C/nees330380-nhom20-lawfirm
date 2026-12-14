# Bộ Câu hỏi Ôn tập Vấn đáp Chéo & Thao tác Trực tiếp — Nhóm 20

> **Quy định bảo vệ:** 10 phút trình bày + demo; 25 phút hỏi đáp cá nhân (**4 câu/sinh viên**, có câu **thao tác trực tiếp** trên máy ảo hoặc công cụ CLO4). Cả 5 thành viên bắt buộc phải nắm vững toàn bộ các câu dưới đây.

---

## Phần A: Câu hỏi Lý thuyết & Giải thích Kiến trúc (Chuẩn slide Chương 2, 4, 5)

1. **Quy hoạch IP (Chương 2):**
   - *Hỏi:* Vì sao nhóm chọn `172.23.8.0/26` (Luật sư) làm subnet cho môi trường Lab VMware mà không dùng subnet `Server` (`172.23.8.112/28`)? Giải thích cách tính `/26` cho 30 host Luật sư và `/28` cho 8 Server.
   - *Đáp:* Luật sư cần 30 host; cộng 20% dự phòng: $30 \times 1.2 = 36$. Ta chọn $h=6$ vì $2^6 - 2 = 62 \ge 36 \Rightarrow \text{prefix } 32-6 = /26$ (địa chỉ gateway lấy 1 IP trong 62 IP này). Server cần 8 host: $8 \times 1.2 = 9.6 \rightarrow 10 \Rightarrow h=4 \ (2^4 - 2 = 14 \ge 10) \Rightarrow /28$. Dùng subnet Luật sư cho Lab vì dải host rộng (62 IP), dễ tách vùng Exclusion tĩnh (`.1–.19`) và cấp DHCP cho client kiểm thử. Theo đề bài, Lab chỉ có 1 subnet Host-Only nên 5 scope còn lại được tạo trên DHCP Server và chụp cấu hình.

2. **Tại sao phải tắt DHCP tích hợp của VMware Host-Only?**
   - *Đáp:* Nếu để VMware Host-Only DHCP bật, khi Client gửi broadcast `DHCPDISCOVER`, VMware DHCP có thể phản hồi `DHCPOFFER` trước `N20-DC01`, làm Client nhận sai IP, sai Gateway và sai DNS (không tìm được DC để join domain).

3. **Tại sao Client Join Domain hay bị lỗi nếu DNS trỏ ra `8.8.8.8`?**
   - *Đáp:* Theo Chương 5, Client cần truy vấn bản ghi **SRV** (ví dụ `_ldap._tcp.dc._msdcs.nhom20.local`) để định vị Domain Controller. DNS công cộng `8.8.8.8` không có zone nội bộ `nhom20.local`, nên bắt buộc phải trỏ DNS của Client về `172.23.8.10` (`N20-DC01`).

4. **Giải thích cơ chế xác thực khi truy cập thư mục chia sẻ trong Domain:**
   - *Đáp:* Domain dùng giao thức **Kerberos (SSO)**: Client đăng nhập → DC (KDC) cấp **TGT** → khi mở `\\nhom20.local\HoSo`, Client dùng TGT xin **Service Ticket** → File Server kiểm tra ticket và đối chiếu quyền hiệu lực **Share ∩ NTFS** mà không hỏi lại mật khẩu.

5. **Vì sao bắt buộc phải Disable Inheritance và gỡ nhóm `Users` trên `HoSoVuViec`?**
   - *Đáp:* Thư mục mới tạo dưới `C:\` mặc định kế thừa quyền từ ổ `C:\`, trong đó nhóm `BUILTIN\Users` (chứa `Authenticated Users` / `Domain Users`, tức **mọi tài khoản trong domain**) có quyền đọc và tạo thư mục/file con. Nếu không tắt kế thừa và gỡ `Users`, nhân viên Hành chính và IT vẫn có thể vào đọc/tạo file trong hồ sơ vụ việc.

6. **So sánh quyền của Luật sư (`Modify`) và Trợ lý (`Read & Write`, không xóa) trên `HoSoVuViec`:**
   - *Đáp:* Nhóm `Luật sư` có quyền `Modify` (bao gồm Đọc, Ghi, Thực thi và **Delete**). Nhóm `Trợ lý` chỉ được cấp `Read & Execute` + `Write` (hoặc cấp qua Special Permissions bỏ tích `Delete` và `Delete subfolders and files`), nên Trợ lý xem và tạo/sửa được file nhưng khi xóa file sẽ bị **Access Denied**. Quyền hiệu lực trên mạng là phần giao (**Most Restrictive**) giữa Share và NTFS (với Share cấp `Full Control` hoặc `Change` cho `Authenticated Users`, NTFS quyết định chi tiết).

7. **Vì sao GPO cấp quyền RDP cho nhóm IT phải link vào OU `Domain Controllers`?**
   - *Đáp:* Theo slide Chương 5, thứ tự xử lý GPO là **LSDOU** (`Local → Site → Domain → OU`). Chính sách **User Rights Assignment** (*Allow log on through Remote Desktop Services*) là cấu hình thuộc **Computer Configuration**, nên phải áp lên **tài khoản máy tính (Computer Object)** của máy chủ cần RDP vào. Vì `N20-DC01` là Domain Controller nên Computer Object của nó nằm trong OU mặc định **`Domain Controllers`** (không nằm ở OU `IT`). Ngoài ra, cần giữ nhóm `Administrators` trong danh sách được phép RDP và thêm nhóm `G_IT` vào `Builtin\Remote Desktop Users`.

8. **Giải thích DFS Namespace `\\nhom20.local\HoSo` có lợi ích gì?**
   - *Đáp:* Thay vì người dùng phải nhớ nhiều đường dẫn vật lý (`\\N20-DC01\HoSoVuViec$`, `\\N20-DC01\HanhChinh$`), DFS Namespace gom tất cả vào một cây thư mục logic duy nhất gắn theo tên miền (`\\nhom20.local\HoSo`), giúp ẩn cấu trúc máy chủ bên dưới và dễ di chuyển dữ liệu về sau mà không đổi đường dẫn map ổ đĩa trên client.

9. **Apache HTTPS chứng chỉ tự ký (Self-signed) và SSH trên Ubuntu hoạt động ra sao?**
   - *Đáp:* HTTPS chạy trên cổng **TCP 443** dùng SSL/TLS để mã hóa lưu lượng Web (trình duyệt cảnh báo vì chứng chỉ tự ký không do CA công cộng cấp, nhưng vẫn mã hóa kết nối). OpenSSH chạy trên cổng **TCP 22**, mã hóa toàn bộ phiên quản trị dòng lệnh thay cho Telnet truyền văn bản rõ.

10. **Công cụ Python CLO4 tính quyền hiệu lực theo nguyên tắc nào?**
    - *Đáp:* 3 bước chuẩn Windows: (1) Mở rộng thành viên nhóm lồng nhau theo mô hình AGDLP (`User → G_* → DL_*`); (2) Tổng hợp quyền ở từng lớp Share và NTFS theo quy tắc `Explicit Deny > Allow`; (3) Chuẩn hóa về tập quyền nguyên tử (`read`, `list`, `execute`, `write`, `delete`, ...) rồi lấy **giao (Most Restrictive)** giữa lớp Share và lớp NTFS.

---

## Phần B: Checklist 10 Thao tác Trực tiếp Giảng viên hay yêu cầu (Cả 5 người phải làm được)

1. Trên `N20-CLI01`: mở CMD gõ `ipconfig /all`, chỉ rõ IP, Gateway, DHCP Server, DNS Server.
2. Trên `N20-CLI01`: gõ `nslookup www.nhom20.local` và giải thích CNAME vs A record.
3. Trên `N20-DC01`: mở `dsa.msc`, chỉ ra cây OU, mô hình AGDLP (`G_LuatSu` nằm trong `DL_HoSoVuViec_Modify`).
4. Trên `N20-DC01`: mở Properties của `C:\Shares\HoSoVuViec` → tab **Security** → **Advanced** để chứng minh đã Disable Inheritance và gỡ `Users`, chỉ rõ khác biệt quyền giữa Luật sư và Trợ lý.
5. Trên `N20-DC01`: mở `gpmc.msc`, chỉ ra 3 GPO, chứng minh GPO RDP đang link ở `Domain Controllers` và kiểm tra Scope / Settings.
6. Trên `N20-CLI01`: chạy `gpresult /r` để chứng minh GPO đã áp xuống user/máy trạm; mở `This PC` chỉ ổ `H:` đã map từ DFS.
7. Trên `N20-CLI01`: dùng `mstsc` thử RDP vào `172.23.8.10` bằng tài khoản `it01` (vào được) và `luatsu01` (bị chặn).
8. Trên `N20-CLI01`: mở trình duyệt vào `https://www.nhom20.local`, bấm xem thông tin chứng chỉ tự ký.
9. Trên `N20-CLI01`: chạy `ssh nhom20admin@web.nhom20.local`, kiểm tra `systemctl status apache2`.
10. Trên máy chạy code: sửa thử 1 dòng trong file CSV (hoặc chuyển sang file `buggy`) rồi chạy lại lệnh Python CLO4 và giải thích sự thay đổi quyền hiệu lực của user tương ứng.
