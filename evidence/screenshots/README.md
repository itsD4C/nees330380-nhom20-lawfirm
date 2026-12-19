# Ảnh minh chứng kiểm thử hệ thống (`TC-01` → `TC-14`)

Danh sách ảnh chụp kết quả kiểm thử thực tế trên môi trường Lab VMware (`N20-DC01`, `N20-LNX01`, `N20-CLI01`) và công cụ CLO4:

- `TC01_dhcp_ipconfig.png` — Cấp phát DHCP (`172.23.8.20/26`, DHCP/DNS `172.23.8.10`)
- `TC02_ping_tracert.png` — Kiểm tra `ping` (`0% loss`) & `tracert -d 172.23.8.11` (1 hop)
- `TC03_dns_nslookup.png` — Phân giải DNS Forward (`A`, `CNAME`) & Reverse (`PTR`)
- `TC04_join_domain.png` — Xác nhận `N20-CLI01` gia nhập miền `nhom20.local`
- `TC05a_dfs_luatsu_write.png`, `TC05_dfs_luatsu_modify.png` — Quyền `Modify` của `luatsu01` trên `H:\HoSoVuViec`
- `TC06a_dfs_troly_read.png`, `TC06b_dfs_troly_write_ok.png`, `TC06_dfs_troly_read_write_no_delete.png` — Quyền `Read & Write (không Delete)` của `troly01`
- `TC07_dfs_hanhchinh_it_denied.png`, `TC07b_dfs_it01_denied.png` — Chặn truy cập `HoSoVuViec` với `hanhchinh01` & `it01`
- `TC08_gpo_rdp_it_success.png`, `TC08b_gpo_rdp_it_whoami.png` — GPO 1: `it01` RDP thành công vào `N20-DC01`
- `TC09_gpo_rdp_non_it_denied.png` — GPO 1: `luatsu01` bị từ chối RDP vào `N20-DC01`
- `TC10_gpo_map_drive_dfs.png` — GPO 2: Tự động map ổ `H:` (`\\nhom20.local\HoSo`) & `gpresult /r`
- `TC11_gpo_screen_lock.png` — GPO 3: Tự động khóa màn hình sau 60 giây
- `TC12_ubuntu_https_web.png` — Truy cập Web nội bộ `https://www.nhom20.local` (Apache SSL tự ký)
- `TC13_windows_ssh_ubuntu.png` — Kết nối `ssh bang@web.nhom20.local` từ Windows Client (hiển thị Banner Nhóm 20)
- `TC14_clo4_effective_perms.png` — Kết quả chạy công cụ Python CLO4 (`fixed` vs `buggy`) và `5/5 pytest PASS`
