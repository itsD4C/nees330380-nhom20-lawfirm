# Công cụ CLO4: Tính Quyền Hiệu Lực Share & NTFS (`effective-perms`)

> **Đề tài 20 — Mạng máy tính căn bản (`NEES330380`)**  
> Đọc file CSV thành viên group (hỗ trợ lồng nhóm AGDLP) và file CSV phân quyền Share/NTFS của thư mục, tính toán quyền hiệu lực của từng user theo đúng chuẩn Microsoft Windows.

---

## 1. Nguyên lý thuật toán
1. **Mở rộng nhóm lồng nhau (AGDLP):** Từ tài khoản `User` mở rộng sang `Global Group`, `Domain Local Group` (có chống vòng lặp đồ thị) và nhóm mặc định `Authenticated Users` / `Everyone`.
2. **Tổng hợp từng lớp (`Share` và `NTFS`):** Với mỗi lớp, hợp tất cả các quyền `Allow` rồi trừ toàn bộ quyền `Explicit Deny` (`Deny` luôn thắng `Allow`).
3. **Giao hai lớp (`Most Restrictive`):** Quyền hiệu lực truy cập qua mạng bằng **giao** giữa tập quyền nguyên tử của lớp **Share** và lớp **NTFS**.

---

## 2. Cấu trúc dữ liệu CSV đầu vào

### `data/group_members.csv`
```csv
member,group
luatsu01,G_LuatSu
G_LuatSu,DL_HoSoVuViec_Modify
```

### `data/folder_permissions_fixed.csv`
```csv
folder,layer,principal,permission,effect
HoSoVuViec,Share,Authenticated Users,Full Control,Allow
HoSoVuViec,NTFS,DL_HoSoVuViec_Modify,Modify,Allow
HoSoVuViec,NTFS,DL_HoSoVuViec_ReadWrite,Read_Write,Allow
```

---

## 3. Hướng dẫn cài đặt & chạy bằng `uv`

```powershell
cd D:\Workspace\nees330380-nhom20-lawfirm\tool-effective-permissions

# 1. Dong bo moi truong ao (.venv) va cai pytest
uv sync

# 2. Chay tinh quyen hieu luc tren du lieu chuan (da tat ke thua & go Users)
uv run effective-perms --groups data/group_members.csv --perms data/folder_permissions_fixed.csv

# 3. So sanh truoc va sau khi go nhom BUILTIN\Users (doi chung canh bao de bai)
uv run effective-perms --groups data/group_members.csv --perms data/folder_permissions_fixed.csv --compare-perms data/folder_permissions_buggy.csv --folder HoSoVuViec

# 4. Xuat ket qua ra file CSV
uv run effective-perms --groups data/group_members.csv --perms data/folder_permissions_fixed.csv --output-csv out_effective.csv

# 5. Chay kiem thu tu dong (Unit Tests)
uv run pytest -v
```
