# Báo cáo Tiến độ Dự án — Đồ án Mạng máy tính căn bản (`NEES330380`)

- **Nhóm thực hiện:** Nhóm 20 — Đề tài #20 (*Văn phòng Luật sư Công Lý*, nhánh VMware)
- **Thời điểm cập nhật:** 2026-12-15
- **Kho lưu trữ cục bộ:** `D:\Workspace\nees330380-nhom20-lawfirm`
- **GitHub Private Repo:** `https://github.com/itsD4C/nees330380-nhom20-lawfirm` (nhánh `main`)

---

## 1. Tóm tắt Trạng thái Tổng thể

| Hạng mục lớn | Trạng thái | Tỷ lệ | Ghi chú |
|---|---|---:|---|
| 1. Phân tích tài liệu & Quy hoạch VLSM/IPv6 | **Hoàn tất** | 100% | Chuẩn Chương 2 (`172.23.8.0/24` +20%, `2001:db8:20::/48`) |
| 2. Hạ tầng 3 Máy ảo VMware (`N20-DC01`, `N20-LNX01`, `N20-CLI01`) | **Hoàn tất** | 100% | Đã cấu hình trọn bộ & chụp Snapshot **`S4_Ready_For_Defense`** trên cả 3 VM |
| 3. Kiểm thử thực tế (`TC-01` → `TC-14`) & Thu thập minh chứng | **Hoàn tất** | 100% | **14/14 PASS** — lưu đủ 21 ảnh Windows Server, 2 ảnh + 5 file config Linux, 19 ảnh kiểm thử |
| 4. Công cụ lập trình CLO4 (`effective-perms`, Python + `uv`) | **Hoàn tất** | 100% | Khớp 100% thực tế lab, đối chứng `fixed` vs `buggy`, **5/5 unit tests PASS** |
| 5. Sơ đồ mạng (`.drawio` + `.png`) | **Hoàn tất** | 100% | `01_logical_topology_6subnets` & `02_vmware_lab_topology` trong `docs/topology/` |
| 6. Báo cáo Word (`.docx`) hoàn chỉnh | **Hoàn tất** | 100% | `docs/BaoCao_NEES330380_Nhom20_DeTai20.docx` (**33 trang** chuẩn 20–35 trang, Mục lục tự động đã cập nhật, 42 hình ảnh thật) |
| 7. **Slide bảo vệ (10 phút) & Video Demo (5–8 phút)** | **Bàn giao thành viên thực hiện** | 0% | Chỉ cần điền `[Họ tên - MSSV]` vào trang bìa/Chương 7 báo cáo + làm Slide & quay Video Demo từ 3 VM đang ở `S4_Ready_For_Defense` |

---

## 2. Danh sách Sản phẩm Đã sẵn sàng trong Repo

1. **Báo cáo Word hoàn chỉnh (33 trang):** `docs/BaoCao_NEES330380_Nhom20_DeTai20.docx`
2. **Sơ đồ mạng:** `docs/topology/01_logical_topology_6subnets.{drawio,png}`, `docs/topology/02_vmware_lab_topology.{drawio,png}`
3. **File cấu hình & Ảnh cấu hình:**
   - Windows Server (`configs/windows-server/`): 21 ảnh (`00a` → `06c`)
   - Linux Ubuntu (`configs/linux/`): 2 ảnh (`07a`, `07b`) + 5 file cấu hình thật (`01-netcfg.yaml`, `default-ssl.conf`, `index.html`, `sshd_config`, `issue.net`)
4. **Minh chứng Kiểm thử (`evidence/screenshots/`):** 19 ảnh phủ trọn `TC-01` → `TC-14`, đã điền đủ cột Actual vào `docs/test-plan/test-cases.md`.
5. **Mã nguồn CLO4 (`tool-effective-permissions/`):** Python CLI + dữ liệu CSV thật + 5/5 `pytest` PASS.
6. **Tài liệu ôn bảo vệ chéo:** `docs/report-notes/defense-qa-cheatsheet.md` & kịch bản Video Demo trong `presentation/README.md`.
