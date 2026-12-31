<#
.SYNOPSIS
  Windows'ta sunucuyu açar. İlk çalıştırmada veritabanını da hazırlar; bunun için MariaDB root şifresini sorar.
.NOTES
  Root şifresi hiçbir yere kaydedilmez. Sunucunun kendi veritabanı şifresi rastgele üretilir ve config.ini içinde durur.
#>
param([string]$Sunucu = $PSScriptRoot, [string]$Mariadb = '', [int]$Port = 3306, [switch]$YalnizHazirla)

$ErrorActionPreference = 'Stop'
$ayarKlasor = Join-Path $Sunucu 'mods/deathmatch/resources/[exo]/vrp/server/config'
$ayar = Join-Path $ayarKlasor 'config.ini'

if (-not (Test-Path -LiteralPath $ayar)) {
    if (-not $Mariadb) {
        $bulunan = Get-ChildItem -Path (Join-Path $env:ProgramFiles 'MariaDB*\bin\mariadb.exe') -ErrorAction SilentlyContinue |
            Sort-Object FullName -Descending | Select-Object -First 1
        if (-not $bulunan) { throw 'MariaDB bulunamadı. Program Files altında kurulu olmalı.' }
        $Mariadb = $bulunan.FullName
    }
    $bayt = New-Object byte[] 24
    $uretec = [Security.Cryptography.RandomNumberGenerator]::Create()
    $uretec.GetBytes($bayt)
    $sifre = -join ($bayt | ForEach-Object { $_.ToString('x2') })
    $uretec.GetBytes($bayt)
    $jwt = -join ($bayt | ForEach-Object { $_.ToString('x2') })

    $sql = "CREATE DATABASE IF NOT EXISTS vrp CHARACTER SET utf8mb4;"
    foreach ($h in 'localhost', '127.0.0.1') {
        $sql += "CREATE USER IF NOT EXISTS 'vrp'@'$h' IDENTIFIED BY '$sifre';"
        $sql += "ALTER USER 'vrp'@'$h' IDENTIFIED BY '$sifre';"
        $sql += "GRANT ALL PRIVILEGES ON vrp.* TO 'vrp'@'$h';"
    }

    Write-Host 'İlk kurulum: veritabanı hazırlanacak.'
    $tamam = $false
    foreach ($deneme in 1..3) {
        $gizli = Read-Host 'MariaDB kurarken belirlediğin root şifresi (yazarken yalnız yıldız görünür)' -AsSecureString
        # Şifre komut satırında görünmesin diye yalnız bu işlemin ortam değişkeniyle verilir.
        $env:MYSQL_PWD = (New-Object Net.NetworkCredential('', $gizli)).Password
        try { $sql | & $Mariadb --no-defaults --protocol=tcp -h 127.0.0.1 -P $Port -u root } finally { $env:MYSQL_PWD = $null }
        if ($LASTEXITCODE -eq 0) { $tamam = $true; break }
        Write-Warning 'Bağlanılamadı. Yukarıdaki hata "Access denied" ise şifre yanlış, "Can''t connect" ise MariaDB çalışmıyor.'
    }
    if (-not $tamam) { throw 'Veritabanı hazırlanamadı.' }

    $icerik = [IO.File]::ReadAllText((Join-Path $ayarKlasor 'config.ini.example'))
    $icerik = $icerik.Replace('BURAYI_DEGISTIR', $sifre).Replace('JWT_SECRET=', "JWT_SECRET=$jwt")
    $icerik = $icerik -replace '(MYSQL_\w+_PORT)=\d+', "`${1}=$Port"
    $icerik = $icerik -replace "`r?`n", "`r`n"
    [IO.File]::WriteAllText($ayar, $icerik, (New-Object Text.UTF8Encoding($false)))
    Write-Host 'Veritabanı hazır.'
}

if ($YalnizHazirla) { return }
Write-Host 'Sunucu açılıyor. İlk açılış bir iki dakika sürebilir. Kapatmak için bu pencereye shutdown yaz.'
Set-Location -LiteralPath $Sunucu
& (Join-Path $Sunucu 'MTA Server.exe')
