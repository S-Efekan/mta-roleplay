#!/usr/bin/env bash
# MTA sunucusunu, veritabanını ve oyun modunu tek seferde kurar. Ubuntu 22.04+ / Debian 12+, 64 bit.
#   sudo ./tools/kur-linux.sh
# Kodu güncellemek için: git pull, sonra aynı komut. Şifreler ve veritabanı korunur.
set -euo pipefail

KOK=${KOK:-/opt/mta}
SRV=$KOK/multitheftauto_linux_x64
MOD=$SRV/mods/deathmatch
LIB=$KOK/lib
KONSOL=$KOK/konsol
REPO=$(cd "$(dirname "$0")/.." && pwd)
AYAR="$MOD/resources/[exo]/vrp/server/config/config.ini"

SSL_URL=https://conda.anaconda.org/conda-forge/linux-64/openssl-1.1.1w-hd590300_0.conda
SSL_SHA=4fe19885c77f0758084feb54954bd1977dfeeab7134fba0a1d9c0cfff821d6bd

bilgi() { printf '\n== %s\n' "$*"; }
hata() { printf 'HATA: %s\n' "$*" >&2; exit 1; }
rastgele() { openssl rand -hex "$1"; }
systemd_var() { [ -d /run/systemd/system ]; }
kullanici() { runuser -u mta -- env HOME="$KOK" LD_LIBRARY_PATH="$LIB" "$@"; }

[ "$(id -u)" = 0 ] || hata "root olarak çalıştır: sudo $0"
[ "$(uname -m)" = x86_64 ] || hata "64 bit x86 sunucu gerekiyor, burada $(uname -m) var."
command -v apt-get >/dev/null || hata "Bu betik Ubuntu ve Debian içindir."

bilgi "Gerekli paketler"
eksik=()
for p in mariadb-server curl unzip zstd python3 openssl ca-certificates; do
    dpkg -s "$p" >/dev/null 2>&1 || eksik+=("$p")
done
if [ ${#eksik[@]} -gt 0 ]; then
    apt-get update -q
    DEBIAN_FRONTEND=noninteractive apt-get install -y -q "${eksik[@]}"
fi

id mta >/dev/null 2>&1 || useradd --system --home-dir "$KOK" --shell /usr/sbin/nologin mta
mkdir -p "$KOK" "$LIB" "$KOK/yedek"
chmod 700 "$KOK/yedek"
GECICI=$(mktemp -d)
trap 'rm -rf "$GECICI"' EXIT

systemd_var && systemctl enable --now mariadb >/dev/null
mariadb -e 'SELECT 1' >/dev/null || hata "MariaDB'ye root olarak bağlanılamadı."
if systemd_var && systemctl is-active -q mta; then
    bilgi "Çalışan sunucu durduruluyor"
    systemctl stop mta
fi

if [ ! -x "$SRV/mta-server64" ]; then
    bilgi "MTA sunucusu indiriliyor"
    curl -fsSL -o "$GECICI/mta.tgz" https://linux.multitheftauto.com/dl/multitheftauto_linux_x64.tar.gz
    curl -fsSL -o "$GECICI/conf.tgz" https://linux.multitheftauto.com/dl/baseconfig.tar.gz
    curl -fsSL -o "$GECICI/res.zip" https://mirror.multitheftauto.com/mtasa/resources/mtasa-resources-latest.zip
    tar -xzf "$GECICI/conf.tgz" -C "$GECICI"
    mkdir "$GECICI/srv"
    tar -xzf "$GECICI/mta.tgz" -C "$GECICI/srv" --strip-components=1
    cp -n "$GECICI"/baseconfig/* "$GECICI/srv/mods/deathmatch/"
    mkdir -p "$GECICI/srv/mods/deathmatch/resources"
    unzip -q "$GECICI/res.zip" -d "$GECICI/srv/mods/deathmatch/resources"
    # Yarım kalan indirme kurulmuş sayılmasın diye en son yerine taşınır.
    [ ! -e "$SRV" ] || hata "$SRV var ama içinde mta-server64 yok. Klasörü elle kontrol et."
    mv "$GECICI/srv" "$SRV"
fi

# MTA'nın MySQL modülü OpenSSL 1.1 ister; yeni dağıtımlarda yok. Yalnız MTA'nın göreceği klasöre konur.
if [ ! -e "$LIB/libssl.so.1.1" ]; then
    bilgi "libssl 1.1 indiriliyor"
    curl -fsSL -o "$GECICI/ssl.zip" "$SSL_URL"
    echo "$SSL_SHA  $GECICI/ssl.zip" | sha256sum -c --quiet || hata "libssl paketi beklenen dosya değil."
    mkdir "$GECICI/ssl"
    unzip -q "$GECICI/ssl.zip" -d "$GECICI/ssl"
    tar --zstd -xf "$GECICI"/ssl/pkg-*.tar.zst -C "$GECICI/ssl" lib/libssl.so.1.1 lib/libcrypto.so.1.1
    cp "$GECICI"/ssl/lib/lib{ssl,crypto}.so.1.1 "$LIB/"
fi

bilgi "Veritabanı"
if [ -f "$AYAR" ]; then
    cp -p "$AYAR" "$GECICI/config.ini"
    yedek="$KOK/yedek/vrp-$(date +%Y%m%d-%H%M%S).sql.gz"
    mariadb-dump --single-transaction vrp | gzip > "$yedek"
    echo "Güncelleme öncesi yedek: $yedek"
else
    sifre=$(rastgele 24)
    mariadb <<SQL
CREATE DATABASE IF NOT EXISTS vrp CHARACTER SET utf8mb4;
CREATE USER IF NOT EXISTS 'vrp'@'localhost' IDENTIFIED BY '$sifre';
CREATE USER IF NOT EXISTS 'vrp'@'127.0.0.1' IDENTIFIED BY '$sifre';
ALTER USER 'vrp'@'localhost' IDENTIFIED BY '$sifre';
ALTER USER 'vrp'@'127.0.0.1' IDENTIFIED BY '$sifre';
GRANT ALL PRIVILEGES ON vrp.* TO 'vrp'@'localhost';
GRANT ALL PRIVILEGES ON vrp.* TO 'vrp'@'127.0.0.1';
SQL
    sed -e "s/BURAYI_DEGISTIR/$sifre/" -e "s/^JWT_SECRET=.*/JWT_SECRET=$(rastgele 32)/" \
        "$REPO/resources/[exo]/vrp/server/config/config.ini.example" > "$GECICI/config.ini"
fi

bilgi "Oyun modu kopyalanıyor"
rm -rf "$MOD/resources/[exo]"
cp -r "$REPO/resources/[exo]" "$MOD/resources/"
cp "$GECICI/config.ini" "$AYAR"
# Aynı adlı iki resource olamaz; eXo kendi superman sürümünü getirir.
if [ -e "$MOD/resources/[gameplay]/superman" ]; then
    mv "$MOD/resources/[gameplay]/superman" "$MOD/yedek-superman-$(date +%Y%m%d-%H%M%S)"
fi

if [ ! -f "$KOK/.ayarlandi" ]; then
    python3 -I - "$MOD/mtaserver.conf" "$(rastgele 4)" <<'PY'
import re, sys
yol, sifre = sys.argv[1:]
s = open(yol, encoding="utf-8").read()
def deger(ad, yeni):
    global s
    s, n = re.subn(rf"<{ad}>[^<]*</{ad}>", f"<{ad}>{yeni}</{ad}>", s, count=1)
    if n != 1: sys.exit(f"mtaserver.conf içinde <{ad}> bulunamadı")
deger("servername", "MTA Roleplay (test)")
deger("password", sifre)
deger("ase", "0")  # test sunucusu genel sunucu listesinde görünmesin
# İlk grubun işini eXo kendi yapar; ikincisi internete açık sunucuda gereksiz yönetim sayfalarıdır.
for ad in ("play admin mapcycler mapmanager spawnmanager votemanager helpmanager joinquit defaultstats "
           "playercolors scoreboard speedometer voice "
           "webadmin resourcebrowser resourcemanager performancebrowser ipb").split():
    s = re.sub(rf'(<resource src="{ad}" startup=)"1"', r'\1"0"', s)
yeni = "".join(f'    <resource src="{ad}" startup="1" protected="0"/>\n' for ad in ("realdriveby_exo", "vrp", "admin_exo"))
s = s.replace("</config>", yeni + "</config>")
open(yol, "w", encoding="utf-8").write(s)
PY
fi

chown -R mta:mta "$SRV" "$LIB"
chmod 600 "$AYAR" "$MOD/mtaserver.conf"

if [ ! -f "$KOK/.ayarlandi" ]; then
    bilgi "İlk açılış: izinler veriliyor, tablolar oluşturuluyor (bir iki dakika sürebilir)"
    ilk=$KOK/ilk-acilis.log
    gunluk=$MOD/logs/server.log
    (
        for _ in $(seq 120); do grep -qs 'ready to accept' "$gunluk" && break; sleep 1; done
        sleep 10; echo 'aclrequest allow vrp all'; sleep 5; echo shutdown; sleep 10
    ) | (cd "$SRV" && kullanici timeout 240 ./mta-server64 -t -n) > "$ilk" 2>&1 || true
    [ "$(mariadb -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='vrp'")" -gt 100 ] \
        || hata "Tablolar oluşmadı. Ayrıntı: $ilk"
    grep -q 'resource.vrp' "$MOD/acl.xml" || hata "vrp izinleri verilemedi. Ayrıntı: $ilk"
    touch "$KOK/.ayarlandi"
fi

[ -p "$KONSOL" ] || mkfifo "$KONSOL"
chown mta:mta "$KONSOL"
chmod 600 "$KONSOL"
cat > "$KOK/baslat.sh" <<SH
#!/bin/bash
# Konsola komut: echo "refresh" | sudo tee $KONSOL
cd "$SRV"
export LD_LIBRARY_PATH="$LIB"
exec ./mta-server64 -t -n <>"$KONSOL"
SH
chmod 755 "$KOK/baslat.sh"

if systemd_var; then
    cat > /etc/systemd/system/mta.service <<UNIT
[Unit]
Description=MTA Roleplay sunucusu
After=network-online.target mariadb.service
Wants=network-online.target
Requires=mariadb.service

[Service]
User=mta
ExecStart=$KOK/baslat.sh
ExecStop=/bin/bash -c 'echo shutdown > $KONSOL; tail --pid=\$MAINPID -f /dev/null'
TimeoutStopSec=60
Restart=on-failure
RestartSec=10
NoNewPrivileges=yes
ProtectSystem=full
ProtectHome=yes
PrivateTmp=yes

[Install]
WantedBy=multi-user.target
UNIT
    systemctl daemon-reload
    systemctl enable --now mta
fi

if command -v ufw >/dev/null && ufw status | grep -q '^Status: active'; then
    ufw allow 22003/udp >/dev/null
    ufw allow 22005/tcp >/dev/null
fi

bilgi "Kurulum bitti"
cat <<SON
Oyundan bağlan : sunucu IP adresi, port 22003
Giriş şifresi  : $(sed -n 's/.*<password>\(.*\)<\/password>.*/\1/p' "$MOD/mtaserver.conf" | head -1)
Durum          : systemctl status mta
Günlük         : journalctl -u mta -f
Barındırma firmasının güvenlik duvarında da 22003/udp ve 22005/tcp açık olmalı.
SON
