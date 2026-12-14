# Đề cương Báo cáo (20–35 trang) & Khai báo AI — Nhóm 20

> Tài liệu chuẩn hóa bố cục Word (`.docx`) theo yêu cầu nộp bài của `De tai BTL NEES330380.pdf` (trang 7).

---

## 1. Cấu trúc chuẩn Báo cáo (Khuyến nghị độ dài 25–30 trang)

1. **Trang bìa + Mục lục + Danh mục hình ảnh/bảng biểu** *(~2 trang)*
   - Tên học phần, mã học phần `NEES330380`, giảng viên hướng dẫn `ThS. Đỗ Minh Hậu`, Nhóm `20`, Đề tài `20 — Văn phòng Luật sư Công Lý`, danh sách 5 thành viên + MSSV.
2. **Chương 1: Phân tích yêu cầu & Thiết kế tổng quan** *(~3–4 trang)*
   - Giới thiệu tổ chức giả định (Văn phòng Luật sư Công Lý — Nhóm 20), nhu cầu nghiệp vụ 6 khu vực (Luật sư, Trợ lý, Hành chính, IT, Server, Máy in).
   - Phạm vi triển khai nhánh VMware (Chương 2, 4, 5) và lý do chọn kiến trúc 3 máy ảo khép kín trên `VMnet2` Host-Only.
   - Sơ đồ mạng Logic (6 subnet) và Sơ đồ Lab VMware (ghi đầy đủ địa chỉ IP, hostname `N20-*`).
3. **Chương 2: Quy hoạch địa chỉ IPv4 (VLSM) & IPv6** *(~3 trang)*
   - Trình bày công thức dự phòng 20% làm tròn lên, thuật toán sắp xếp giảm dần theo số host, kiểm tra alignment.
   - Bảng quy hoạch IPv4 VLSM từ `172.23.8.0/24` + lý do chọn `172.23.8.0/26` (Luật sư) làm subnet Lab.
   - Bảng quy hoạch IPv6 `/64` từ `2001:db8:20::/48` (viết đủ cả dạng đầy đủ & rút gọn đúng quy tắc).
4. **Chương 3: Triển khai hạ tầng & Dịch vụ mạng trên Windows Server (`N20-DC01`)** *(~6–8 trang)*
   - Cấu hình AD DS (`nhom20.local`): thiết kế OU theo bộ phận, User và Group theo mô hình **AGDLP**.
   - Cấu hình DNS (Forward zone `nhom20.local`, Reverse zone `8.23.172.in-addr.arpa`, bản ghi A/CNAME/PTR/SRV) và DHCP (tạo đủ 6 scopes theo VLSM, Exclusion, Lease).
   - Cấu hình **DFS Namespace** (`\\nhom20.local\HoSo`) và phân quyền sâu **Share + NTFS** trên `HoSoVuViec` (giải thích chi tiết lý do **tắt kế thừa & gỡ nhóm `Users`**; phân biệt `Modify` của Luật sư vs `Read & Write không Delete` của Trợ lý).
   - Cấu hình **3 GPO**: giải thích thứ tự LSDOU, vì sao GPO RDP phải link vào OU `Domain Controllers`, GPO Map ổ DFS, GPO khóa màn hình.
5. **Chương 4: Triển khai dịch vụ Web HTTPS & SSH trên Ubuntu (`N20-LNX01`)** *(~3 trang)*
   - Cài đặt và cấu hình IP tĩnh Netplan, Apache2 với chứng chỉ tự ký (`a2enmod ssl`, `a2ensite default-ssl`), OpenSSH Server + Banner nhận diện `N20`.
   - *(Ghi chú rõ đây là phần mở rộng thuộc mục Tự học trong slide Chương 4 & yêu cầu đặc thù Đề 20.)*
6. **Chương 5: Kiểm thử hệ thống (Expected vs Actual)** *(~4–5 trang)*
   - Bảng tổng hợp 14 test case (`TC-01` đến `TC-14`) kèm ảnh minh chứng trực tiếp từ `N20-CLI01`, `N20-DC01`, `N20-LNX01`.
7. **Chương 6: Công cụ lập trình CLO4 — Tính quyền hiệu lực Share/NTFS** *(~3 trang)*
   - Mô tả bài toán, cấu trúc dữ liệu đầu vào CSV, thuật toán mở rộng nhóm (AGDLP) → `Explicit Deny > Allow` → `Most Restrictive (Share ∩ NTFS)`.
   - Kết quả chạy thực tế trên dữ liệu Nhóm 20 + so sánh kịch bản lỗi (còn nhóm `Users`) vs kịch bản chuẩn (đã gỡ `Users`).
   - Hướng dẫn cài đặt, chạy CLI và chạy unit test (`pytest`).
8. **Chương 7: Phân công công việc, Khai báo sử dụng AI & Tài liệu tham khảo** *(~2 trang)*
   - Bảng phân công chi tiết 5 thành viên (tỷ lệ đóng góp %, hạng mục chính).
   - Mục **Khai báo sử dụng công cụ AI** *(bắt buộc theo trang 7 đề tài)*.
   - Tài liệu tham khảo (Slide bài giảng Chương 1–5 của ThS. Đỗ Minh Hậu, tài liệu Microsoft Docs / Ubuntu Server Docs).

---

## 2. Mẫu Khai báo sử dụng Công cụ AI (Chèn vào Chương 7 báo cáo)

> *Lưu ý quy định trang 7 đề bài: "Dùng công cụ AI được phép nhưng phải ghi rõ trong báo cáo và giải thích được khi hỏi."*

```markdown
### Khai báo sử dụng công cụ AI
Trong quá trình thực hiện đồ án, Nhóm 20 có sử dụng trợ lý AI để hỗ trợ các công việc sau:
1. Lập cấu trúc thư mục dự án, khung tài liệu Runbook/Checklist và rà soát tính nhất quán của bảng quy hoạch VLSM/IPv6.
2. Hỗ trợ xây dựng mã nguồn khung, cấu trúc unit test cho công cụ Python CLO4 (tính quyền hiệu lực Share/NTFS) và mẫu script PowerShell/Bash tự động hóa thao tác lab.
3. Gợi ý câu hỏi ôn tập vấn đáp chéo cho các thành viên.

**Cam kết của nhóm:** Toàn bộ phép tính IP, cấu hình trên 3 máy ảo VMware, dữ liệu kiểm thử thực tế, ảnh chụp minh chứng và các bước kiểm tra công cụ CLO4 đều do các thành viên Nhóm 20 trực tiếp thực hiện, kiểm chứng lại trên môi trường Lab và hiểu rõ nguyên lý để giải thích trong buổi bảo vệ.
```
