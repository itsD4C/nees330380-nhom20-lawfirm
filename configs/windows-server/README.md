# Thư mục lưu cấu hình Windows Server (N20-DC01)

Theo yêu cầu đề bài nhánh VMware, nhóm lưu tại đây ảnh chụp sắc nét (hoặc file export XML/TXT nếu muốn đính kèm phụ lục) của:
1. Active Directory Users and Computers (`dsa.msc`): cây OU `N20_VanPhongLuatSu`, danh sách User và Group (AGDLP).
2. DFS Management (`dfsmgmt.msc`): Namespace `\\nhom20.local\HoSo` và các Folder Targets.
3. Share & NTFS Permissions: Tab Security (đã Disable Inheritance, gỡ nhóm `Users`) và Tab Sharing trên thư mục `HoSoVuViec`.
4. Group Policy Management (`gpmc.msc`): 3 GPO (`N20-GPO-RDP-IT` link ở OU `Domain Controllers`, `N20-GPO-Map-DFS`, `N20-GPO-Screen-Lock`).
5. DHCP (`dhcpmgmt.msc`): 6 scopes theo bảng VLSM + Exclusion + Lease của `N20-CLI01`.
6. DNS (`dnsmgmt.msc`): Forward Lookup Zone `nhom20.local` (A, CNAME) và Reverse Lookup Zone `8.23.172.in-addr.arpa` (PTR).
