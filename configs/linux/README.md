# Cấu hình máy chủ Ubuntu (`N20-LNX01` — `172.23.8.11/26`)

Thư mục lưu 5 tệp cấu hình trích xuất trực tiếp từ `N20-LNX01` cùng 2 ảnh xác minh dịch vụ:

- `01-netcfg.yaml` — Cấu hình IP tĩnh Netplan (`/etc/netplan/01-netcfg.yaml`)
- `default-ssl.conf` — Cấu hình VirtualHost Apache2 HTTPS (`/etc/apache2/sites-available/default-ssl.conf`)
- `index.html` — Trang web nội bộ Văn phòng Luật sư Công Lý — Nhóm 20 (`/var/www/html/index.html`)
- `sshd_config` — Cấu hình OpenSSH Server (`/etc/ssh/sshd_config`)
- `issue.net` — Banner nhận diện Nhóm 20 khi đăng nhập SSH (`/etc/issue.net`)
- `07a_ubuntu_netplan_ping.png` & `07b_ubuntu_apache_ssh_status.png` — Ảnh kiểm chứng mạng, Apache HTTPS (`:443`) và OpenSSH (`:22`)
