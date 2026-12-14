# Quy hoạch Địa chỉ IPv4 (VLSM) & IPv6 — Đề tài 20 (Nhóm 20)

> **Tổ chức:** Văn phòng Luật sư Công Lý — Nhóm 20  
> **Khối IPv4 được cấp:** `172.23.8.0/24` (256 địa chỉ: `.0` – `.255`)  
> **Khối IPv6 được cấp:** `2001:db8:20::/48` (Dạng đầy đủ: `2001:0db8:0020:0000:0000:0000:0000:0000/48`)

---

## 1. Quy tắc tính toán theo chuẩn Chương 2 (`NEES330380`)

1. **Dự phòng 20% làm tròn lên (`ceil`):**  
   $$\text{Host}_{\text{dự phòng}} = \lceil \text{Host}_{\text{gốc}} \times 1.2 \rceil$$
2. **Tìm số bit host $h$ nhỏ nhất** sao cho số địa chỉ dùng được thỏa mãn:
   $$2^h - 2 \ge \text{Host}_{\text{dự phòng}} \implies \text{Prefix} = 32 - h$$
   *(Địa chỉ Default Gateway lấy 1 địa chỉ nằm trong $2^h - 2$, không cộng thêm vào số host.)*
3. **Thuật toán VLSM:** Sắp xếp các khu vực theo thứ tự **giảm dần số host yêu cầu** để đảm bảo quy tắc chia hết Block Size (alignment).
4. **IPv6:** Gán mỗi subnet một prefix `/64` từ khối `2001:db8:20::/48`, ghi rõ cả **dạng đầy đủ (8 nhóm × 4 hex)** và **dạng rút gọn đúng quy tắc** (bỏ số `0` đứng đầu mỗi nhóm và thay 1 chuỗi nhóm `0000` liên tiếp dài nhất bằng `::`). *(Chỉ quy hoạch trong bảng, không bắt buộc cấu hình trên VM.)*

### Chi tiết phép tính từng khu vực
- **Luật sư:** $30 \times 1.2 = 36 \rightarrow h = 6 \ (2^6 - 2 = 62 \ge 36) \rightarrow \text{/26}$, Block Size = `64`.
- **Trợ lý:** $20 \times 1.2 = 24 \rightarrow h = 5 \ (2^5 - 2 = 30 \ge 24) \rightarrow \text{/27}$, Block Size = `32`.
- **Hành chính:** $10 \times 1.2 = 12 \rightarrow h = 4 \ (2^4 - 2 = 14 \ge 12) \rightarrow \text{/28}$, Block Size = `16`.
- **Server:** $8 \times 1.2 = 9.6 \xrightarrow{\text{làm tròn lên}} 10 \rightarrow h = 4 \ (2^4 - 2 = 14 \ge 10) \rightarrow \text{/28}$, Block Size = `16`.
- **Máy in:** $6 \times 1.2 = 7.2 \xrightarrow{\text{làm tròn lên}} 8 \rightarrow h = 4 \ (2^4 - 2 = 14 \ge 8) \rightarrow \text{/28}$, Block Size = `16`.
- **IT:** $4 \times 1.2 = 4.8 \xrightarrow{\text{làm tròn lên}} 5 \rightarrow h = 3 \ (2^3 - 2 = 6 \ge 5) \rightarrow \text{/29}$, Block Size = `8`.

---

## 2. Bảng Quy hoạch IPv4 (VLSM) hoàn chỉnh

| STT | Khu vực / Subnet | Host gốc | +20% (làm tròn lên) | Network ID | Prefix / Subnet Mask | Số host dùng được | Dải Host khả dụng | Gateway (gợi ý) | Broadcast | Dư dự phòng mở rộng |
|---:|---|---:|---:|---|---|---:|---|---|---|---:|
| 1 | **Luật sư *(Lab Subnet)*** | 30 | 36 | `172.23.8.0` | `/26` (`255.255.255.192`) | 62 | `172.23.8.1` – `172.23.8.62` | `172.23.8.1` | `172.23.8.63` | 26 |
| 2 | **Trợ lý** | 20 | 24 | `172.23.8.64` | `/27` (`255.255.255.224`) | 30 | `172.23.8.65` – `172.23.8.94` | `172.23.8.65` | `172.23.8.95` | 6 |
| 3 | **Hành chính** | 10 | 12 | `172.23.8.96` | `/28` (`255.255.255.240`) | 14 | `172.23.8.97` – `172.23.8.110` | `172.23.8.97` | `172.23.8.111` | 2 |
| 4 | **Server** | 8 | 10 | `172.23.8.112` | `/28` (`255.255.255.240`) | 14 | `172.23.8.113` – `172.23.8.126` | `172.23.8.113` | `172.23.8.127` | 4 |
| 5 | **Máy in** | 6 | 8 | `172.23.8.128` | `/28` (`255.255.255.240`) | 14 | `172.23.8.129` – `172.23.8.142` | `172.23.8.129` | `172.23.8.143` | 6 |
| 6 | **IT** | 4 | 5 | `172.23.8.144` | `/29` (`255.255.255.248`) | 6 | `172.23.8.145` – `172.23.8.150` | `172.23.8.145` | `172.23.8.151` | 1 |
| — | **Chưa cấp phát (Dự trữ)** | — | — | `172.23.8.152` – `172.23.8.255` | — | **104 IP tổng** | *(Dành cho mở rộng)* | — | — | — |

### Kiểm tra tính hợp lệ (Alignment Check)
- `0 % 64 = 0` (Hợp lệ `/26`)
- `64 % 32 = 0` (Hợp lệ `/27`)
- `96 % 16 = 0` (Hợp lệ `/28`)
- `112 % 16 = 0` (Hợp lệ `/28`)
- `128 % 16 = 0` (Hợp lệ `/28`)
- `144 % 8 = 0` (Hợp lệ `/29`)
- Tổng địa chỉ sử dụng: $64 + 32 + 16 + 16 + 16 + 8 = 152 / 256$ địa chỉ ($59.38\%$).

---

## 3. Bảng Quy hoạch IPv6 (`/64` từ khối `2001:db8:20::/48`)

| STT | Khu vực / Subnet | Subnet ID (16-bit) | IPv6 Prefix dạng đầy đủ | IPv6 Prefix dạng rút gọn |
|---:|---|---|---|---|
| 1 | **Luật sư** | `0001` | `2001:0db8:0020:0001:0000:0000:0000:0000/64` | `2001:db8:20:1::/64` |
| 2 | **Trợ lý** | `0002` | `2001:0db8:0020:0002:0000:0000:0000:0000/64` | `2001:db8:20:2::/64` |
| 3 | **Hành chính** | `0003` | `2001:0db8:0020:0003:0000:0000:0000:0000/64` | `2001:db8:20:3::/64` |
| 4 | **Server** | `0004` | `2001:0db8:0020:0004:0000:0000:0000:0000/64` | `2001:db8:20:4::/64` |
| 5 | **Máy in** | `0005` | `2001:0db8:0020:0005:0000:0000:0000:0000/64` | `2001:db8:20:5::/64` |
| 6 | **IT** | `0006` | `2001:0db8:0020:0006:0000:0000:0000:0000/64` | `2001:db8:20:6::/64` |

---

## 4. Ánh xạ IP vào Môi trường Lab VMware (`VMnet2` — Subnet `172.23.8.0/26`)

| Thiết bị / Thành phần | Hostname | IP Address | Subnet Mask | Gateway | DNS Server | Ghi chú |
|---|---|---|---|---|---|---|
| Windows Server (DC/AD/DNS/DHCP/DFS) | `N20-DC01` | `172.23.8.10` | `255.255.255.192` (`/26`) | `172.23.8.1` | `127.0.0.1` (hoặc `172.23.8.10`) | IP tĩnh (nằm trong Exclusion `.1–.19`) |
| Ubuntu Linux (Apache HTTPS + OpenSSH) | `N20-LNX01` | `172.23.8.11` | `255.255.255.192` (`/26`) | `172.23.8.1` | `172.23.8.10` | IP tĩnh (nằm trong Exclusion `.1–.19`) |
| Windows 10/11 Pro Client | `N20-CLI01` | DHCP (`.20–.60`) | `255.255.255.192` (`/26`) | `172.23.8.1` | `172.23.8.10` | Nhận động từ DHCP Scope `LuatSu-Lab` |

### Quy hoạch 6 DHCP Scopes trên `N20-DC01`
- **Scope 1 (Active & Kiểm thử thực tế):** `LuatSu-Lab` (`172.23.8.0/26`) — Pool: `.2 – .62`, Exclusion: `.1 – .19` *(cấp thực tế từ `.20 – .60`)*, Option 003 Router `172.23.8.1`, Option 006 DNS `172.23.8.10`, Option 015 Domain `nhom20.local`.
- **Scope 2 (Tạo & Chụp cấu hình):** `TroLy` (`172.23.8.64/27`) — Pool: `.66 – .94`, Exclusion: `.65 – .69`, Router `172.23.8.65`, DNS `172.23.8.10`.
- **Scope 3 (Tạo & Chụp cấu hình):** `HanhChinh` (`172.23.8.96/28`) — Pool: `.98 – .110`, Exclusion: `.97 – .99`, Router `172.23.8.97`, DNS `172.23.8.10`.
- **Scope 4 (Tạo & Chụp cấu hình):** `Server` (`172.23.8.112/28`) — Pool: `.114 – .126`, Exclusion: `.113 – .122`, Router `172.23.8.113`, DNS `172.23.8.10`.
- **Scope 5 (Tạo & Chụp cấu hình):** `MayIn` (`172.23.8.128/28`) — Pool: `.130 – .142`, Exclusion: `.129 – .135`, Router `172.23.8.129`, DNS `172.23.8.10`.
- **Scope 6 (Tạo & Chụp cấu hình):** `IT` (`172.23.8.144/29`) — Pool: `.146 – .150`, Exclusion: `.145 – .146`, Router `172.23.8.145`, DNS `172.23.8.10`.
