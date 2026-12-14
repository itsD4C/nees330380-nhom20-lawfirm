# Thư mục Slide bảo vệ & Kịch bản Video Demo

Nhóm lưu tại đây:
1. File Slide bảo vệ (`Nhom20_DeTai20_VanPhongLuatSu.pptx` / `.pdf`) — thiết kế cô đọng cho **10 phút trình bày + demo trực tiếp**.
2. File Video demo dự phòng (`Nhom20_DeTai20_Demo.mp4` — thời lượng **5–8 phút**, *không push file `.mp4` nặng lên GitHub, đã chặn trong `.gitignore`; lưu qua Google Drive/OneDrive và gắn link trong báo cáo*).

## Kịch bản gợi ý Video Demo 5–8 phút
1. **(0:00 – 0:45)** Giới thiệu đề tài 20, 3 máy ảo `N20-DC01`, `N20-LNX01`, `N20-CLI01` trên `VMnet2` Host-Only.
2. **(0:45 – 2:00)** Kiểm tra hạ tầng mạng trên `N20-CLI01`: `ipconfig /all` (nhận IP từ DHCP `172.23.8.10`), `ping`, `nslookup www.nhom20.local`.
3. **(2:00 – 4:00)** Demo AD DS, DFS `\\nhom20.local\HoSo` & phân quyền sâu `HoSoVuViec`:
   - Đăng nhập user **Luật sư**: tạo, sửa, xóa file thành công.
   - Đăng nhập user **Trợ lý**: đọc & tạo/ghi file thành công, **xóa file bị từ chối (Access Denied)**.
   - Đăng nhập user **Hành chính / IT**: **không truy cập được** `HoSoVuViec`.
4. **(4:00 – 5:30)** Demo 3 GPO (`gpresult /r`): ổ đĩa DFS tự map, tự khóa màn hình/chính sách khóa màn hình, user **IT** RDP vào `N20-DC01` thành công trong khi user khác bị từ chối.
5. **(5:30 – 6:45)** Demo Linux: mở trình duyệt trên `N20-CLI01` truy cập `https://www.nhom20.local` (chứng chỉ self-signed, trang Văn phòng Luật sư Công Lý — Nhóm 20) và chạy `ssh` từ Windows vào `N20-LNX01` (hiện banner Nhóm 20).
6. **(6:45 – 7:30)** Demo công cụ Python CLO4: chạy CLI trên dữ liệu thật của Nhóm 20, đối chiếu kết quả quyền hiệu lực của `Luật sư`, `Trợ lý`, `Hành chính`, `IT`.
