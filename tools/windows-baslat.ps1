<#
.SYNOPSIS
  Windows'ta sunucuyu açar, hazır olunca MTA'yı başlatıp ona bağlanır (yalnız sunucu için -YalnizSunucu). İlk çalıştırmada veritabanını da hazırlar; bunun için MariaDB root şifresini sorar.
.NOTES
  Root şifresi hiçbir yere kaydedilmez. Sunucunun kendi veritabanı şifresi rastgele üretilir ve config.ini içinde durur.
#>
param([string]$Sunucu = $PSScriptRoot, [string]$Mariadb = '', [int]$Port = 3306, [switch]$YalnizHazirla, [switch]$YalnizSunucu,
    [long]$OyunuBekle = -1)

$ErrorActionPreference = 'Stop'
$gunluk = Join-Path $Sunucu 'mods/deathmatch/logs/server.log'
$adres = 'mtasa://127.0.0.1:22003'

# MTA'nın yeri kayıt defterinden okunur; orada yoksa olağan kurulum klasörlerine bakılır.
function Oyunu-Bul {
    $adaylar = @()
    foreach ($k in 'HKLM:\SOFTWARE\WOW6432Node\Multi Theft Auto: San Andreas All\1.6', 'HKLM:\SOFTWARE\Multi Theft Auto: San Andreas All\1.6') {
        $o = Get-ItemProperty -LiteralPath $k -ErrorAction SilentlyContinue
        if ($o -and $o.'Last Run Location') { $adaylar += (Join-Path $o.'Last Run Location' 'Multi Theft Auto.exe') }
    }
    foreach ($k in 'HKCU:\Software\Classes\mtasa\shell\open\command', 'HKLM:\SOFTWARE\Classes\mtasa\shell\open\command') {
        $o = Get-ItemProperty -LiteralPath $k -ErrorAction SilentlyContinue
        if ($o -and $o.'(default)' -match '^\s*"([^"]+\.exe)"') { $adaylar += $Matches[1] }
    }
    foreach ($k in ${env:ProgramFiles(x86)}, $env:ProgramFiles) {
        if ($k) { $adaylar += "$k\MTA San Andreas 1.6\Multi Theft Auto.exe" }
    }
    foreach ($a in $adaylar) {
        if (Test-Path -LiteralPath $a -ErrorAction SilentlyContinue) { return $a }
    }
}

function Oyunu-Ac {
    $oyun = Oyunu-Bul
    if ($oyun) { Start-Process -FilePath $oyun -ArgumentList $adres }
}

function Oyun-Bilgisi($bulundu) {
    $oyun = Oyunu-Bul
    if ($oyun) { Write-Host $bulundu; Write-Host "MTA: $oyun" }
    else { Write-Warning 'MTA bu bilgisayarda bulunamadı, oyun kendiliğinden açılmayacak. MTA''yı kendin aç, sunucu adresine 127.0.0.1, porta 22003 yaz ve bağlan.' }
    return
}

# Bu dosya kendini arka planda bir kez daha çalıştırır: günlüğe "hazır" satırı düşünce oyunu açar.
# $OyunuBekle, sunucu başlamadan önceki günlük boyudur; eski açılışların satırları sayılmasın diye.
if ($OyunuBekle -ge 0) {
    $son = (Get-Date).AddMinutes(10)
    while ((Get-Date) -lt $son) {
        Start-Sleep -Seconds 1
        if (-not (Test-Path -LiteralPath $gunluk)) { continue }
        $akis = New-Object IO.FileStream($gunluk, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]'ReadWrite, Delete')
        try {
            if ($akis.Length -lt $OyunuBekle) { $OyunuBekle = 0 }
            [void]$akis.Seek($OyunuBekle, [IO.SeekOrigin]::Begin)
            $metin = (New-Object IO.StreamReader($akis)).ReadToEnd()
        } finally { $akis.Dispose() }
        if ($metin.Contains('Server started and is ready to accept connections')) { Oyunu-Ac; return }
    }
    return
}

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
$exe = Join-Path $Sunucu 'MTA Server.exe'
if (Get-Process -Name 'MTA Server' -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $exe }) {
    Write-Host 'Sunucu zaten açık.'
    if (-not $YalnizSunucu) { Oyun-Bilgisi 'Oyun açılıyor.'; Oyunu-Ac }
    return
}
Write-Host 'Sunucu açılıyor. İlk açılış bir iki dakika sürebilir. Kapatmak için bu pencereye shutdown yaz.'
if (-not $YalnizSunucu) {
    Oyun-Bilgisi 'Sunucu hazır olunca MTA kendiliğinden açılıp bağlanacak.'
    $boy = 0
    if (Test-Path -LiteralPath $gunluk) { $boy = (Get-Item -LiteralPath $gunluk).Length }
    Start-Process -FilePath 'powershell' -WindowStyle Hidden -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Sunucu `"$Sunucu`" -OyunuBekle $boy"
}
Set-Location -LiteralPath $Sunucu
& $exe
