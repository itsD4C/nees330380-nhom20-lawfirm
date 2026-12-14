# Runbook 01: Mạng VMware Host-Only & Cài đặt Nền 3 Máy ảo

> **Phụ trách chính:** TV1, TV2 | **Lưu trữ VM:** Bắt buộc lưu toàn bộ thư mục máy ảo trên ổ **`D:\`** (tránh đầy ổ `C:`).

---

## Bước 1.1: Tạo card mạng Host-Only `VMnet2` (Tắt DHCP của VMware)
1. Mở **VMware Workstation Pro** → **Edit** → **Virtual Network Editor...** → bấm **Change Settings** (quyền Admin).
2. Chọn **Add Network...** → chọn **`VMnet2`** → OK.
3. Cấu hình thông số cho **`VMnet2`**:
   - Chọn **Host-only (connect VMs internally in a private network)**.
   - **BỎ TICK** mục **`Use local DHCP service to distribute IP address to VMs`** *(cực kỳ quan trọng để tránh xung đột với DHCP Server `N20-DC01`)*.
   - **Subnet IP:** `172.23.8.0` | **Subnet mask:** `255.255.255.192` (`/26`).
4. Bấm **Apply** → **OK**.

---

## Bước 1.2: Tạo và cài đặt nền 3 máy ảo

| Máy ảo | OS từ ISO | Tài nguyên gợi ý | Card mạng ban đầu |
|---|---|---|---|
| `N20-DC01` | Windows Server 2019/2022 (Standard Desktop Experience) | 4 GB RAM, 2 vCPU, 40 GB | `VMnet2` (Host-Only) |
| `N20-LNX01` | Ubuntu Server 22.04/24.04 LTS | 2 GB RAM, 2 vCPU, 20 GB | **NAT** *(tạm thời để `apt install` Apache2 + OpenSSH, xong mới chuyển sang `VMnet2`)* |
| `N20-CLI01` | Windows 10 Pro *(tuyệt đối không dùng bản Home)* | 4 GB RAM, 2 vCPU, 40 GB | `VMnet2` (Host-Only) |

### Lưu ý khi cài `N20-LNX01` (Ubuntu Server)
- Trong màn hình **Profile setup**, đặt server name là **`N20-LNX01`**, username quản trị là **`nhom20admin`**.
- Trong màn hình **SSH Setup**, **TÍCH CHỌN `Install OpenSSH server`** (đúng gợi ý của đề bài 20).
- Sau khi cài xong và còn đang dùng card **NAT** (có Internet), chạy ngay:
  ```bash
  sudo apt update && sudo apt install -y apache2 openssh-server
  ```
- Sau khi cài xong 2 gói trên, tắt/chuyển card mạng của `N20-LNX01` trong VMware Settings từ **NAT** sang **Custom (`VMnet2`)**.

### Lưu ý đặt Hostname & IP tĩnh nền trên `N20-DC01`
1. Đổi tên máy tính thành **`N20-DC01`** và khởi động lại.
2. Đặt IP tĩnh cho card Ethernet:
   - IP address: `172.23.8.10`
   - Subnet mask: `255.255.255.192`
   - Default gateway: `172.23.8.1`
   - Preferred DNS server: `127.0.0.1`
3. Tắt Internet Explorer Enhanced Security (tùy chọn) để tiện thao tác, kiểm tra Windows Firewall (hoặc mở các rule File/Printer Sharing, ICMP Echo Request, Remote Desktop, DNS, DHCP).

### Lưu ý đặt Hostname nền trên `N20-CLI01`
1. Đổi tên máy tính thành **`N20-CLI01`**, khởi động lại.
2. Để IP card mạng ở chế độ **Obtain an IP address automatically (DHCP)** và **Obtain DNS server address automatically**.

---

## Bước 1.3: Chụp VMware Snapshot #1 (`S1_BaseOS_IP`)
- Kiểm tra từ `N20-DC01` ping sang `172.23.8.11` (sau khi cấu hình IP tĩnh cho `N20-LNX01` ở Runbook 04) hoặc chụp ngay Snapshot #1 cho từng máy sau khi cài sạch OS + update tên máy (`S1_BaseOS`).
- **Snapshot giúp rollback trong 10 giây** nếu cấu hình AD/GPO gặp sự cố.
