# Đặc tả Sơ đồ Mạng (Logic & Lab VMware) — Nhóm 20

Để đáp ứng yêu cầu **"Phân tích và thiết kế: vẽ sơ đồ mạng, ghi địa chỉ lên sơ đồ"** trong báo cáo (20–35 trang), thành viên phụ trách sơ đồ (**TV3**) nên vẽ **2 sơ đồ bằng draw.io (diagrams.net)** và xuất `.png` độ phân giải cao lưu trong thư mục này (`docs/topology/`):

---

## Sơ đồ 1: Sơ đồ Logic Tổng thể Văn phòng Luật sư Công Lý (6 Subnet)

Mục đích: Thể hiện đầy đủ kiến trúc quy hoạch cho **cả 6 khu vực** trong đề tài 20 theo bảng VLSM `172.23.8.0/24`:
- Khối **Router / Core Switch (Inter-VLAN)** ở trung tâm làm Default Gateway cho 6 VLAN/Subnet:
  1. `VLAN 10 — Luật sư`: `172.23.8.0/26` (GW `.1`, 30 host / 62 usable)
  2. `VLAN 20 — Trợ lý`: `172.23.8.64/27` (GW `.65`, 20 host / 30 usable)
  3. `VLAN 30 — Hành chính`: `172.23.8.96/28` (GW `.97`, 10 host / 14 usable)
  4. `VLAN 40 — Server`: `172.23.8.112/28` (GW `.113`, 8 host / 14 usable) — chứa `N20-DC01` (AD DS, DNS, DHCP, DFS) và `N20-LNX01` (Apache HTTPS, OpenSSH)
  5. `VLAN 50 — Máy in`: `172.23.8.128/28` (GW `.129`, 6 host / 14 usable)
  6. `VLAN 60 — IT`: `172.23.8.144/29` (GW `.145`, 4 host / 6 usable)

*(Lưu ý ghi chú rõ dưới hình: Sơ đồ 1 là thiết kế quy hoạch đầy đủ của tổ chức; trong môi trường Lab VMware khép kín 1 subnet theo hướng dẫn đề tài trang 2, nhóm dùng Sơ đồ 2 làm mô hình triển khai thực nghiệm.)*

---

## Sơ đồ 2: Sơ đồ Triển khai Lab VMware Khép kín (`VMnet2` Host-Only)

```mermaid
flowchart TB
    subgraph VMnet2["VMnet2 (Host-Only | VMware DHCP: OFF)<br/>Subnet đại diện: 172.23.8.0/26 (Luật sư) | GW quy hoạch: 172.23.8.1"]
        direction LR
        DC["<b>N20-DC01</b><br/>Windows Server<br/>IP: 172.23.8.10/26<br/>DNS: 127.0.0.1<br/>----------------<br/>• AD DS: nhom20.local<br/>• DNS (A, CNAME, PTR, SRV)<br/>• DHCP (6 Scopes VLSM)<br/>• DFS: \\nhom20.local\\HoSo<br/>• Share/NTFS + 3 GPO"]
        LNX["<b>N20-LNX01</b><br/>Ubuntu Server LTS<br/>IP: 172.23.8.11/26<br/>DNS: 172.23.8.10<br/>----------------<br/>• Apache2 HTTPS (443)<br/>• OpenSSH Server (22)<br/>• FQDN: web.nhom20.local<br/>• Alias: www.nhom20.local"]
        CLI["<b>N20-CLI01</b><br/>Windows 10/11 Pro<br/>IP: DHCP (172.23.8.20–.60)<br/>DNS: 172.23.8.10<br/>----------------<br/>• Joined: nhom20.local<br/>• Map Drive H: (DFS)<br/>• Test NTFS, 3 GPO, RDP<br/>• Browser HTTPS & ssh CLI"]
    end
```

### Checklist bắt buộc khi xuất sơ đồ trong draw.io
- [ ] Ghi rõ tên tổ chức: **"Văn phòng Luật sư Công Lý — Nhóm 20"**.
- [ ] Mọi thiết bị trên sơ đồ Lab đều phải ghi đúng hostname (`N20-DC01`, `N20-LNX01`, `N20-CLI01`), IP/Prefix, Gateway, DNS và danh sách dịch vụ chính.
- [ ] Ghi rõ ghi chú **VMnet2 Host-Only (Tắt VMware Local DHCP)** để giải thích vì sao `N20-CLI01` chắc chắn nhận IP từ `N20-DC01`.
- [ ] Lưu cả file gốc `.drawio` và file ảnh `.png` (300 dpi hoặc scale 200%) vào `docs/topology/`.
