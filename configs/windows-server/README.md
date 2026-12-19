# Ảnh cấu hình Windows Server (`N20-DC01` — `172.23.8.10/26`)

Thư mục lưu 21 ảnh chụp đầy đủ cấu hình hạ tầng và dịch vụ trên `N20-DC01`:

- `00a`–`00b`: Cấu hình `VMnet2` Host-Only (tắt Local DHCP) và Server Manager sau khi nâng cấp DC `nhom20.local`
- `01a`–`01d`: Cây OU `N20_VanPhongLuatSu`, mô hình phân nhóm AGDLP (`G_*` → `DL_*`) và `Builtin\Remote Desktop Users`
- `02a`–`02b`: DNS Forward Lookup Zone (`nhom20.local`) và Reverse Lookup Zone (`8.23.172.in-addr.arpa`)
- `03a`, `03b1`–`03b3`: Đầy đủ 6 DHCP Scopes VLSM Active, Address Pool/Exclusion, Scope Options và Address Leases của `N20-CLI01`
- `04a`–`04c`: Phân quyền Share & NTFS trên `HoSoVuViec` (đối chứng trước & sau khi tắt kế thừa, gỡ `Users` & `CREATOR OWNER`)
- `05`: DFS Namespace `\\nhom20.local\HoSo` gom 3 Folder Targets
- `06a`, `06b1`–`06b3`, `06c`: Cấu hình và vị trí link 3 GPO trong `gpmc.msc` + `gpresult /r` trên `N20-DC01`
