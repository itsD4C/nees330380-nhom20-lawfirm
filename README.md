# Đồ án Mạng máy tính căn bản (NEES330380) — Nhóm 20

> **Tổ chức giả định:** Văn phòng Luật sư Công Lý — Nhóm 20  
> **Đề tài #20 (Nhánh VMware):** Thiết kế, cấu hình và triển khai hệ thống mạng nội bộ doanh nghiệp theo mô hình Domain Controller (AD DS), DFS Namespace, Phân quyền Share/NTFS, Group Policy (3 GPO), DHCP/DNS, Web HTTPS & SSH trên Ubuntu, cùng công cụ Python tính quyền hiệu lực (CLO4).  
> **Giảng viên hướng dẫn:** ThS. Đỗ Minh Hậu — Trường ĐH Công nghệ Kỹ thuật TP.HCM (HCM-UTE)

---

## 1. Tổng quan hệ thống

Hệ thống vận hành khép kín trên **3 máy ảo VMware** kết nối chung mạng **Host-Only (`VMnet2`)**, tắt dịch vụ Local DHCP của VMware, sử dụng subnet **`172.23.8.0/26` (Luật sư)** làm subnet đại diện cho môi trường Lab:

- **Domain Active Directory:** `nhom20.local` (NetBIOS: `NHOM20`)
- **`N20-DC01` (Windows Server 2025):** `172.23.8.10/26` — AD DS, DNS (Forward/Reverse), DHCP (6 Scopes VLSM), DFS Namespace (`\\nhom20.local\HoSo`), Share/NTFS (AGDLP), 3 GPO (`N20-GPO-RDP-IT`, `N20-GPO-Map-DFS`, `N20-GPO-Screen-Lock`).
- **`N20-LNX01` (Ubuntu LTS):** `172.23.8.11/26` — Apache2 HTTPS (self-signed SSL, `web.nhom20.local` / `www.nhom20.local`) & OpenSSH Server kèm banner nhận diện `N20`.
- **`N20-CLI01` (Windows 10 Pro):** Nhận IP động từ DHCP (`172.23.8.20/26`) — Join Domain `nhom20.local`, kiểm thử toàn bộ 14 kịch bản (`TC-01` → `TC-14`).

---

## 2. Cấu trúc kho lưu trữ sản phẩm nộp

```text
nees330380-nhom20-lawfirm/
├── README.md
├── docs/
│   ├── BaoCao_NEES330380_Nhom20_DeTai20.pdf  # Báo cáo chính thức (PDF)
│   ├── ip-plan/
│   │   └── vlsm-ipv6-plan.md                 # Bảng quy hoạch IPv4 (VLSM +20%) & IPv6 (/64)
│   └── topology/
│       ├── 01_logical_topology_6subnets.{drawio,png}
│       ├── 02_vmware_lab_topology.{drawio,png}
│       └── network-topology.md
├── configs/
│   ├── windows-server/                       # 21 ảnh cấu hình AD, AGDLP, DNS, 6 DHCP Scopes, DFS, NTFS, 3 GPO
│   └── linux/                                # 5 file cấu hình thật (Netplan, Apache SSL, SSH, Banner) + 2 ảnh kiểm chứng
├── evidence/
│   └── screenshots/                          # 19 ảnh minh chứng kiểm thử thực tế (TC-01 → TC-14)
├── scripts/
│   ├── windows/                              # Script PowerShell hỗ trợ triển khai AD, DHCP, Share/NTFS & kiểm thử
│   └── linux/                                # Script Bash cấu hình Apache HTTPS & OpenSSH
└── tool-effective-permissions/               # Công cụ lập trình CLO4 (Python + uv + pytest)
    ├── pyproject.toml
    ├── README.md
    ├── data/                                 # Dữ liệu CSV thật của Nhóm 20 (fixed & buggy đối chứng)
    ├── src/effective_perms/
    └── tests/                                # 5/5 unit tests (pytest)
```

---

## 3. Phân công thành viên Nhóm 20

| STT | Họ và tên | MSSV | Hạng mục phụ trách chính |
|---:|---|---|---|
| 1 | **Đặng Thành Được** | `25162024` | Thiết kế mạng, Quy hoạch IPv4 (VLSM) & IPv6 + Hạ tầng VMware |
| 2 | **Trịnh Vạn Hào** | `25162027` | Dịch vụ nền tảng Windows Server (`N20-DC01`): AD DS (AGDLP), DNS & 6 DHCP Scopes |
| 3 | **Trần Gia Hân** | `25162031` | Phân quyền Share/NTFS chuyên sâu & DFS Namespace (`\\nhom20.local\HoSo`) |
| 4 | **Hồ Thiên Long** | `25162074` | 3 Group Policy Objects (GPO) & Quản trị Client Join Domain (`N20-CLI01`) |
| 5 | **Tống Tuấn Đạt** | `25162020` | Máy chủ Ubuntu (`N20-LNX01`: Apache HTTPS + OpenSSH) & Công cụ lập trình CLO4 |

---

## 4. Chạy nhanh công cụ lập trình CLO4 (`effective-perms`)

```powershell
cd tool-effective-permissions
uv sync
uv run effective-perms --groups data/group_members.csv --perms data/folder_permissions_fixed.csv --compare-perms data/folder_permissions_buggy.csv --folder HoSoVuViec
uv run pytest -v
```
