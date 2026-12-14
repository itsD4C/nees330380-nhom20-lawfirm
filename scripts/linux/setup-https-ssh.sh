#!/usr/bin/env bash
# Script mau cau hinh Apache HTTPS (self-signed) & OpenSSH Banner cho N20-LNX01 (Ubuntu Server)
# Luu y: Cai dat goi apache2 va openssh-server khi may ao con NAT truoc khi chuyen sang VMnet2 Host-Only.

set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Vui long chay bang sudo: sudo bash $0"
  exit 1
fi

echo "[1/4] Bat module SSL va site HTTPS mac dinh cua Apache..."
a2enmod ssl
a2ensite default-ssl

echo "[2/4] Tao trang chu Web noi bo Van phong Luat su Cong Ly - Nhom 20..."
cat <<'EOF' > /var/www/html/index.html
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8" />
  <title>Văn phòng Luật sư Công Lý - Nhóm 20</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 40px; background: #f4f6f9; color: #1f2937; }
    .card { max-width: 720px; margin: auto; background: #fff; padding: 28px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.08); }
    h1 { color: #0f4c81; margin-top: 0; }
    .badge { display: inline-block; background: #0f4c81; color: #fff; padding: 4px 10px; border-radius: 4px; font-size: 13px; }
  </style>
</head>
<body>
  <div class="card">
    <span class="badge">NEES330380 | NHÓM 20 | N20-LNX01</span>
    <h1>Văn phòng Luật sư Công Lý</h1>
    <p>Cổng thông tin nội bộ chạy trên máy chủ <strong>Ubuntu Apache2 HTTPS</strong> (chứng chỉ tự ký SSL).</p>
    <ul>
      <li><strong>Tên miền:</strong> www.nhom20.local (CNAME trỏ về web.nhom20.local)</li>
      <li><strong>Địa chỉ IP:</strong> 172.23.8.11/26</li>
      <li><strong>Dịch vụ Linux:</strong> HTTPS (TCP 443) &amp; OpenSSH (TCP 22)</li>
    </ul>
  </div>
</body>
</html>
EOF

echo "[3/4] Cau hinh Banner SSH nhan dien Nhom 20..."
cat <<'EOF' > /etc/issue.net
****************************************************************
*    VAN PHONG LUAT SU CONG LY - NHOM 20 (N20-LNX01)           *
*    He thong quan tri noi bo qua OpenSSH (172.23.8.11/26)     *
****************************************************************
EOF

if grep -qE '^#?Banner\s+' /etc/ssh/sshd_config; then
  sed -i 's|^#\?Banner\s\+.*|Banner /etc/issue.net|' /etc/ssh/sshd_config
else
  echo "Banner /etc/issue.net" >> /etc/ssh/sshd_config
fi

echo "[4/4] Kiem tra cu phap va khoi dong lai dich vu..."
apache2ctl configtest
sshd -t
systemctl enable --now apache2 ssh
systemctl restart apache2 ssh

echo "[OK] Hoan tat cau hinh HTTPS va SSH cho N20-LNX01."
ss -tlnp | grep -E ':22|:80|:443' || true
