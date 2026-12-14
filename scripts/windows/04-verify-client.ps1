<#
.SYNOPSIS
    Script thu thap nhanh ket qua kiem thu tren Windows Client (N20-CLI01).
#>

Write-Host "=== [1] THONG TIN IP & DHCP (ipconfig /all) ===" -ForegroundColor Cyan
ipconfig /all

Write-Host "`n=== [2] KIEM TRA KET NOI L3 & TRACERT ===" -ForegroundColor Cyan
ping -n 2 172.23.8.10
ping -n 2 172.23.8.11
tracert -d -h 5 172.23.8.11

Write-Host "`n=== [3] KIEM TRA PHAN GIAI DNS (nslookup) ===" -ForegroundColor Cyan
nslookup nhom20.local
nslookup www.nhom20.local
nslookup 172.23.8.11

Write-Host "`n=== [4] KIEM TRA GROUP POLICY & O DIA MAP (gpresult /r) ===" -ForegroundColor Cyan
gpresult /r
net use
