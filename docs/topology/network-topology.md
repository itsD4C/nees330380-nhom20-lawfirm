# Sơ đồ Mạng — Văn phòng Luật sư Công Lý (Nhóm 20)

Thư mục này chứa 2 sơ đồ kiến trúc (gồm cả tệp nguồn `.drawio` và ảnh độ phân giải cao `.png`):

1. **`01_logical_topology_6subnets.{drawio,png}`** — Sơ đồ mạng Logic tổng thể 6 Subnet theo bảng quy hoạch VLSM từ `172.23.8.0/24` (dự phòng 20%) và IPv6 `/64` từ `2001:db8:20::/48`:
   - `VLAN 10 — Luật sư`: `172.23.8.0/26` (GW `.1`, 62 usable) — *Subnet đại diện cho Lab VMware*
   - `VLAN 20 — Trợ lý`: `172.23.8.64/27` (GW `.65`, 30 usable)
   - `VLAN 30 — Hành chính`: `172.23.8.96/28` (GW `.97`, 14 usable)
   - `VLAN 40 — Server`: `172.23.8.112/28` (GW `.113`, 14 usable)
   - `VLAN 50 — Máy in`: `172.23.8.128/28` (GW `.129`, 14 usable)
   - `VLAN 60 — IT`: `172.23.8.144/29` (GW `.145`, 6 usable)

2. **`02_vmware_lab_topology.{drawio,png}`** — Sơ đồ triển khai Lab VMware khép kín trên `VMnet2` Host-Only (tắt Local DHCP của VMware), gồm 3 máy ảo:
   - `N20-DC01` (`172.23.8.10/26`): AD DS (`nhom20.local`), DNS, DHCP (6 scopes), DFS (`\\nhom20.local\HoSo`), Share/NTFS, 3 GPO.
   - `N20-LNX01` (`172.23.8.11/26`): Apache2 HTTPS (`443`) & OpenSSH (`22`).
   - `N20-CLI01` (`172.23.8.20/26` DHCP): Máy trạm Windows 10 Pro đã Join Domain.
