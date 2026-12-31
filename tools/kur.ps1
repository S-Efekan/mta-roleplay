<#
.SYNOPSIS
  Projeyi Windows'taki MTA sunucusuna kopyalar ve mtaserver.conf dosyasını ayarlar.
.EXAMPLE
  .\tools\kur.ps1 -Sunucu "D:\mta-server"
.NOTES
  Sunucu kapalıyken çalıştır. Tekrar çalıştırmak güvenlidir; kodu güncellemek için de kullanılır.
#>
param([Parameter(Mandatory = $true)][string]$Sunucu)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$mod = Join-Path $Sunucu 'mods/deathmatch'
$conf = Join-Path $mod 'mtaserver.conf'
if (-not (Test-Path -LiteralPath $conf)) {
    throw "mtaserver.conf bulunamadı: $conf. -Sunucu, içinde 'MTA Server.exe' olan klasör olmalı."
}
$kaynaklar = Join-Path $mod 'resources'

# 1) Şifrelerin durduğu config.ini, kopyalama sırasında korunur.
$hedef = Join-Path $kaynaklar '[exo]'
$ayarHedef = Join-Path $hedef 'vrp/server/config/config.ini'
$ayar = $null
if (Test-Path -LiteralPath $ayarHedef) { $ayar = [IO.File]::ReadAllBytes($ayarHedef) }

# 2) [exo] klasörü tamamen bu projeye aittir; silinmiş dosyalar geride kalmasın diye baştan yazılır.
if (Test-Path -LiteralPath $hedef) { Remove-Item -LiteralPath $hedef -Recurse -Force }
[IO.Directory]::CreateDirectory($hedef) | Out-Null
Get-ChildItem -LiteralPath (Join-Path $repo 'resources/[exo]') | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination $hedef -Recurse -Force
}
if ($ayar) { [IO.File]::WriteAllBytes($ayarHedef, $ayar) }

# 3) MTA aynı adlı iki resource'u kabul etmez. eXo kendi superman sürümünü getirir,
#    hazır olan silinmez, resources dışına taşınır.
#    Windows kurulumunda zip, ayrı indirilen pakette klasör olarak gelir.
foreach ($ad in 'superman', 'superman.zip') {
    $hazir = Join-Path $kaynaklar "[gameplay]/$ad"
    if (Test-Path -LiteralPath $hazir) {
        $kenar = Join-Path $mod "yedek-$ad"
        if (Test-Path -LiteralPath $kenar) { $kenar = "$kenar-$(Get-Date -Format 'yyyyMMdd-HHmmss')" }
        [IO.Directory]::Move($hazir, $kenar)
    }
}

# 4) mtaserver.conf: önce yedek, sonra resource listesi.
$yedek = "$conf.yedek-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
Copy-Item -LiteralPath $conf -Destination $yedek
$xml = New-Object System.Xml.XmlDocument
$xml.PreserveWhitespace = $true
$xml.Load($conf)
$kok = $xml.DocumentElement

# Bunların işini eXo kendi yapar; birlikte çalışırlarsa oyuncuyu iki kez doğurur, ekranı çift çizerler.
$kapat = 'play', 'admin', 'mapcycler', 'mapmanager', 'spawnmanager', 'votemanager', 'helpmanager', 'joinquit',
    'defaultstats', 'playercolors', 'scoreboard', 'speedometer', 'voice'
foreach ($r in $kok.SelectNodes('resource')) {
    if ($kapat -contains $r.GetAttribute('src')) { $r.SetAttribute('startup', '0') }
}
foreach ($ad in 'realdriveby_exo', 'vrp', 'admin_exo') {
    $r = $kok.SelectSingleNode("resource[@src='$ad']")
    if (-not $r) {
        $r = $xml.CreateElement('resource')
        $r.SetAttribute('src', $ad)
        [void]$kok.AppendChild($xml.CreateTextNode('    '))
        [void]$kok.AppendChild($r)
        [void]$kok.AppendChild($xml.CreateTextNode("`n"))
    }
    $r.SetAttribute('startup', '1')
    $r.SetAttribute('protected', '0')
}
$secenek = New-Object System.Xml.XmlWriterSettings
$secenek.OmitXmlDeclaration = $true
$secenek.Encoding = New-Object System.Text.UTF8Encoding($false)
$yazici = [System.Xml.XmlWriter]::Create($conf, $secenek)
try { $xml.Save($yazici) } finally { $yazici.Close() }

# 5) vrp'nin meta.xml içinde istediği yetkiler acl.xml'e yazılır ("aclrequest allow vrp all" ile aynı sonuç).
$aclYol = Join-Path $mod 'acl.xml'
$acl = New-Object System.Xml.XmlDocument
$acl.Load($aclYol)
$meta = New-Object System.Xml.XmlDocument
$meta.Load((Join-Path $hedef 'vrp/meta.xml'))
foreach ($eski in @($acl.DocumentElement.SelectNodes("group[@name='autoGroup_vrp'] | acl[@name='autoACL_vrp']"))) {
    [void]$acl.DocumentElement.RemoveChild($eski)
}
function Ekle($ust, $etiket, $nitelikler) {
    $e = $acl.CreateElement($etiket)
    foreach ($n in $nitelikler.GetEnumerator()) { $e.SetAttribute($n.Key, $n.Value) }
    [void]$ust.AppendChild($e)
    return $e
}
$grup = Ekle $acl.DocumentElement 'group' @{ name = 'autoGroup_vrp' }
[void](Ekle $grup 'acl' @{ name = 'autoACL_vrp' })
[void](Ekle $grup 'object' @{ name = 'resource.vrp' })
$liste = Ekle $acl.DocumentElement 'acl' @{ name = 'autoACL_vrp' }
$tarih = Get-Date -Format 'yy-MM-dd HH:mm:ss'
foreach ($h in $meta.SelectNodes('/meta/aclrequest/right')) {
    [void](Ekle $liste 'right' @{ name = $h.GetAttribute('name'); access = 'true'; who = 'kur.ps1'; pending = 'false'; date = $tarih })
}
$acl.Save($aclYol)

Write-Host "Kod kopyalandı: $hedef"
Write-Host "Eski ayarların yedeği: $yedek"
if (-not $ayar) {
    Write-Host "Sıradaki adım: tools\windows-baslat.ps1 veritabanını hazırlar ve sunucuyu açar."
}
