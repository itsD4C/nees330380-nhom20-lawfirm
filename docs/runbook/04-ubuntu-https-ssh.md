# Runbook 04: Cấu hình Apache HTTPS & OpenSSH trên Ubuntu (`N20-LNX01`)

> **Phụ trách chính:** TV2 | **Máy thực hiện:** `N20-LNX01` (Ubuntu Server LTS)  
> *Ghi chú phạm vi môn học:* Dịch vụ HTTPS (SSL tự ký) và SSH nằm ở mục **Tự học Chương 4** và **Yêu cầu đặc thù Đề 20**.

---

## Bước 4.1: Cấu hình IP tĩnh thuộc `VMnet2` (`172.23.8.11/26`)
1. Đảm bảo đã cài xong `apache2` và `openssh-server` khi còn ở chế độ NAT (Runbook 01), rồi chuyển card mạng của `N20-LNX01` sang **`VMnet2` (Host-Only)**.
2. Kiểm tra tên card mạng bằng `ip link` (thường là `ens33`) và tên file trong `/etc/netplan/`.
3. Cấu hình Netplan (chú ý thụt lề YAML bằng dấu cách, không dùng Tab):
   ```yaml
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
   ```
4. Áp dụng cấu hình và kiểm tra ping sang `N20-DC01`:
   ```bash
   sudo netplan apply
   ip a
   ping -c 4 172.23.8.10
   ```

---

## Bước 4.2: Kích hoạt Apache HTTPS (Self-Signed) & Banner Web Nhóm 20
*(Hoặc chạy thẳng script mẫu `scripts/linux/setup-https-ssh.sh` với quyền `sudo`.)*

1. Bật module SSL và site HTTPS mặc định sẵn có của Ubuntu:
   ```bash
   sudo a2enmod ssl
   sudo a2ensite default-ssl
   ```
2. Cập nhật file `/var/www/html/index.html` mang thương hiệu **"Văn phòng Luật sư Công Lý — Nhóm 20 (N20-LNX01)"** để khi mở trình duyệt trên `N20-CLI01` giảng viên nhận diện ngay hệ thống của nhóm.
3. Kiểm tra cấu hình và khởi động lại Apache:
   ```bash
   sudo apache2ctl configtest
   sudo systemctl enable --now apache2
   sudo systemctl restart apache2
   sudo ss -tlnp | grep -E ':80|:443'
   ```

---

## Bước 4.3: Cấu hình OpenSSH Server & Banner nhận diện `N20`
1. Tạo file `/etc/issue.net` chứa banner nhận diện Nhóm 20:
   ```text
   ************************************************************
   *   VAN PHONG LUAT SU CONG LY - NHOM 20 (N20-LNX01)        *
   *   He thong Web & Quan tri noi bo - Chi danh cho nhan su  *
   ************************************************************
   ```
2. Trong `/etc/ssh/sshd_config`, bật dòng:
   ```text
   Banner /etc/issue.net
   ```
3. Kiểm tra cú pháp và khởi động lại SSH:
   ```bash
   sudo sshd -t
   sudo systemctl enable --now ssh
   sudo systemctl restart ssh
   sudo ss -tlnp | grep ':22'
   ```
4. Nếu bật `ufw` trên Ubuntu, mở các cổng `22/tcp`, `80/tcp`, `443/tcp`:
   ```bash
   sudo ufw allow 22/tcp
   sudo ufw allow 80/tcp
   sudo ufw allow 443/tcp
   ```

---

## Bước 4.4: Thu thập file cấu hình & Chụp Snapshot
1. Copy các file sau về thư mục `configs/linux/` trong repo (có thể dùng `scp` từ máy thật hoặc lệnh `cat`/USB/shared folder sau khi hoàn tất):
   - `/etc/netplan/*.yaml`
   - `/etc/apache2/sites-available/default-ssl.conf`
   - `/var/www/html/index.html`
   - `/etc/ssh/sshd_config`
   - `/etc/issue.net`
2. Chụp **VMware Snapshot** cho `N20-LNX01`.
