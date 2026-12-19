# Đồ án Mạng máy tính căn bản (NEES330380) — Nhóm 20

> **Tổ chức giả định:** Văn phòng Luật sư Công Lý — Nhóm 20  
> **Đề tài #20 (Nhánh VMware):** Thiết kế, cấu hình và demo hệ thống mạng nội bộ doanh nghiệp theo mô hình Domain Controller (AD DS), DFS Namespace, Phân quyền Share/NTFS, Group Policy (3 GPO), DHCP/DNS, Web HTTPS & SSH trên Ubuntu, cùng công cụ Python tính quyền hiệu lực (CLO4).

---

## 1. Tổng quan kiến trúc hệ thống

Hệ thống chạy khép kín trên **3 máy ảo VMware** kết nối chung card mạng **Host-Only (`VMnet2`)**, tắt dịch vụ DHCP mặc định của VMware, sử dụng subnet **`172.23.8.0/26` (Luật sư)** làm subnet đại diện cho môi trường Lab.

```text
+-------------------------------------------------------------------+
|               VMnet2 (Host-Only: 172.23.8.0/26)                   |
|               Gateway quy hoạch: 172.23.8.1 (Lab nội bộ)          |
+----------------+-----------------------+--------------------------+
                 |                       |
   +-------------+-----------+ +---------+---------------+  +-------+-------------------+
   |        N20-DC01         | |        N20-LNX01        |  |         N20-CLI01         |
   |  Windows Server (DC)    | |   Ubuntu Server LTS     |  |    Windows 10/11 Pro      |
   |  IP: 172.23.8.10/26     | |   IP: 172.23.8.11/26    |  |   IP: DHCP (.20 - .60)    |
   +-------------------------+ +-------------------------+  +---------------------------+
   | - AD DS: nhom20.local   | | - Apache2 + HTTPS       |  | - Join Domain nhom20.local|
   | - DNS Server (A/PTR/CNAME)|   (a2enmod ssl /        |  | - Kiểm thử DHCP, DNS      |
   | - DHCP (6 scopes VLSM)  | |    default-ssl)         |  | - Map ổ DFS (H:)          |
   | - DFS: \\nhom20.local\HoSo| - OpenSSH Server (22)   |  | - Test Share/NTFS & 3 GPO |
   | - Share & NTFS (AGDLP)  | | - Banner nhận diện N20  |  | - SSH client & HTTPS web  |
   | - 3 GPO (RDP IT, DFS,   | +-------------------------+  +---------------------------+
   |   Screen Lock)          |
   +-------------------------+
```

### Quy hoạch tên định danh bắt buộc (Nhóm 20)
- **Domain:** `nhom20.local` (NetBIOS: `NHOM20`)
- **Domain Controller / File / DHCP / DNS:** `N20-DC01` (`172.23.8.10/26`)
- **Linux Web & SSH Server:** `N20-LNX01` (`172.23.8.11/26`, FQDN: `web.nhom20.local`, CNAME: `www.nhom20.local`)
- **Windows Client kiểm thử:** `N20-CLI01` (DHCP pool `172.23.8.20 – 172.23.8.60`)
- **DFS Namespace:** `\\nhom20.local\HoSo`

---

## 2. Cấu trúc thư mục dự án

```text
nees330380-nhom20-lawfirm/
├── README.md                              # Tài liệu tổng quan & phân công nhóm
├── .gitignore                             # Loại trừ file tạm, .venv và đĩa ảo VMware lớn
├── docs/
│   ├── ip-plan/
│   │   └── vlsm-ipv6-plan.md              # Bảng quy hoạch IPv4 (VLSM +20%) & IPv6 (/64)
│   ├── topology/
│   │   └── network-topology.md            # Đặc tả sơ đồ mạng logic/vật lý & hướng dẫn vẽ draw.io
│   ├── test-plan/
│   │   └── test-cases.md                  # Kịch bản kiểm thử (Expected vs Actual) & danh mục ảnh chụp
│   ├── runbook/
│   │   ├── 01-vmware-network-base.md      # Bước 1: Tạo VMnet2 & cài đặt nền 3 máy ảo
│   │   ├── 02-windows-server-ad-dns-dhcp.md # Bước 2: AD DS, OU/User/Group (AGDLP), DNS, DHCP
│   │   ├── 03-dfs-ntfs-gpo.md             # Bước 3: DFS Namespace, Share/NTFS, 3 GPO (có RDP IT)
│   │   ├── 04-ubuntu-https-ssh.md         # Bước 4: Apache HTTPS (self-signed) & OpenSSH + Banner
│   │   └── 05-client-join-and-verify.md   # Bước 5: Join domain & chạy full test kiểm chứng
│   └── report-notes/
│       ├── report-outline-and-ai-declaration.md # Đề cương báo cáo 20-35 trang & mục khai báo AI
│       └── defense-qa-cheatsheet.md       # Bộ câu hỏi ôn vấn đáp chéo & thao tác trực tiếp cho 5 SV
├── scripts/
│   ├── windows/
│   │   ├── 01-create-ad-structure.ps1     # Script tạo OU, Global/Domain Local Groups & Users mẫu
│   │   ├── 02-create-dhcp-scopes.ps1      # Script tạo đủ 6 DHCP scopes theo bảng VLSM + Exclusion
│   │   ├── 03-setup-shares-and-ntfs.ps1   # Script tạo thư mục, tắt kế thừa, gỡ Users, gán NTFS/Share
│   │   └── 04-verify-client.ps1           # Script thu thập kết quả kiểm thử trên client/DC
│   └── linux/
│       └── setup-https-ssh.sh             # Script mẫu cấu hình Apache HTTPS, OpenSSH & banner N20
├── configs/
│   ├── linux/                             # Nơi lưu bản sao file cấu hình thực tế từ N20-LNX01
│   └── windows-server/                    # Nơi lưu ảnh cấu hình AD/DFS/GPO/DHCP/DNS (hoặc export)
├── evidence/
│   └── screenshots/                       # Nơi lưu ảnh chụp minh chứng theo mã TC-xx
├── presentation/                          # Slide bảo vệ (10 phút) & kịch bản quay Video demo (5-8 phút)
└── tool-effective-permissions/            # Công cụ lập trình CLO4 (Python + uv + pytest)
    ├── pyproject.toml
    ├── README.md
    ├── data/
    ├── src/effective_perms/
    └── tests/
```

---

## 3. Bảng phân công công việc nhóm (5 thành viên)

> **Lưu ý quy định bảo vệ:** Mỗi thành viên phụ trách chính ít nhất 1 hạng mục nhưng **phải nắm và thao tác được cả phần của người khác** vì giảng viên chấm điểm hỏi đáp cá nhân (4 câu/người, có câu thao tác trực tiếp).

| STT | Họ và tên | MSSV | Hạng mục phụ trách chính | Kiến thức phải học chéo |
|---:|---|---|---|---|
| 1 | **Đặng Thành Được** | `25162024` | Thiết kế mạng, Quy hoạch IPv4 (VLSM) & IPv6 + Hạ tầng VMware (`VMnet2`, 3 VM, Snapshot) | Dịch vụ AD/DNS/DHCP, NTFS/DFS, 3 GPO, Linux & CLO4 |
| 2 | **Trần Gia Hân** | `25162031` | Dịch vụ nền tảng Windows Server (`N20-DC01`): AD DS (AGDLP), DNS & 6 DHCP Scopes | Quy hoạch VLSM, DFS/NTFS, 3 GPO & thao tác Client |
| 3 | **Trịnh Vạn Hào** | `25162027` | Phân quyền Share/NTFS chuyên sâu & DFS Namespace (`\\nhom20.local\HoSo`) | AGDLP, 3 GPO, DHCP/DNS & công cụ Python CLO4 |
| 4 | **Hồ Thiên Long** | `25162074` | 3 Group Policy Objects (GPO) & Quản trị Client Join Domain (`N20-CLI01`) | AD/DNS/DHCP, Share/NTFS, Linux HTTPS/SSH |
| 5 | **Tống Tuất Đạt** | `25162020` | Máy chủ Ubuntu (`N20-LNX01`: Apache HTTPS + OpenSSH) & Công cụ lập trình CLO4 | VLSM, AD DS, DFS/NTFS & 3 GPO trên Windows Server |

---

## 4. Lộ trình Sprint 4 ngày

- **Ngày 1 — Hạ tầng & Thiết kế:** Chốt bảng IP + sơ đồ mạng; tạo `VMnet2` (tắt DHCP VMware); cài xong 3 VM nền (`N20-DC01`, `N20-LNX01` cài sẵn `apache2` + `openssh-server` trước khi chuyển Host-Only, `N20-CLI01`) → **Snapshot #1**.
- **Ngày 2 — Dịch vụ & Công cụ CLO4:** Dựng AD DS, DNS, 6 DHCP scopes (**Snapshot #2**); dựng DFS, Share/NTFS (tắt kế thừa, gỡ `Users`), 3 GPO (**Snapshot #3**); cấu hình HTTPS + SSH trên Linux; Join Domain client; hoàn thiện & test công cụ CLO4 trên dữ liệu thật.
- **Ngày 3 — Kiểm thử & Tài liệu:** Chạy đủ 14 test case trên `N20-CLI01`, thu thập ảnh cấu hình & file config Linux (**Snapshot #4**); viết hoàn chỉnh Báo cáo 20–35 trang & Slide.
- **Ngày 4 — Video Demo & Diễn tập Vấn đáp:** Quay Video demo 5–8 phút; rà soát chéo 5 sản phẩm nộp; tổ chức diễn tập 60 phút hỏi đáp chéo + thao tác tay trực tiếp cho cả 5 thành viên.

---

## 5. Tài liệu tham chiếu chuẩn của học phần

- Tài liệu đề tài chính thức: `De tai BTL NEES330380.pdf` (HCM-UTE, ThS. Đỗ Minh Hậu)
- Slide bài giảng: Chương 1 (Tổng quan), Chương 2 (Địa chỉ IP), Chương 4 (Dịch vụ mạng), Chương 5 (Các mô hình quản trị hệ thống mạng)
- *Phân biệt công cụ/kiến thức mở rộng ngoài slide:* DFS Namespaces, HTTPS (self-signed SSL), OpenSSH (thuộc mục Tự học trong Chương 4–5); Git/GitHub, Python + `uv` + `pytest`, `draw.io` là công cụ hỗ trợ kỹ thuật & quản lý dự án.
