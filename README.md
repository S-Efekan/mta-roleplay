# MTA Roleplay

Multi Theft Auto: San Andreas 1.6 için roleplay sunucusu. [eXo vRoleplay](https://github.com/eXo-OpenSource/mta-gamemode) üzerine kuruludur. Üç taraf: devlet, legal sivil, illegal sivil.

| Yer | İçerik |
| --- | --- |
| `resources/[exo]/vrp` | Oyun modu (Lua) |
| `resources/[exo]/[deps]`, `[maps]`, `[shader]` | Modun kullandığı yardımcı resource'lar |
| `tools` | Windows ve Linux kurulum betikleri |
| `tests` | Gerçek sunucuda çalışan denemeler |
| [DEGISIKLIKLER.md](DEGISIKLIKLER.md) | eXo'dan neyi neden değiştirdik, sırada ne var |

## Windows'ta kurulum

1. [MariaDB](https://mariadb.org/download/) kur, root şifresini not et.
2. MTA 1.6 sunucusunu yazma iznin olan bir klasöre koy, örneğin `D:\mta-server`. MTA kurulumundaki `server` klasörünün kopyası yeterli.
3. Sunucu kapalıyken PowerShell'de:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\tools\kur.ps1 -Sunucu "D:\mta-server"
   ```
4. `tools` içindeki `windows-baslat.ps1` ve `SUNUCUYU-BASLAT.bat` dosyalarını sunucu klasörüne kopyala.
5. `SUNUCUYU-BASLAT.bat` dosyasını çift tıkla. İlk seferde MariaDB root şifresini sorar, veritabanını hazırlar, sonra sunucuyu açar. Tablolar kendiliğinden oluşur. Sunucu hazır olunca MTA açılır ve kendiliğinden bağlanır.
6. Oyun açılınca hesap aç. MTA açılmazsa kendin açıp `127.0.0.1`, port `22003` ile bağlan. Kendini yönetici yapmak için sunucu kapalıyken veritabanında: `UPDATE vrp_account SET Rank = 9 WHERE Name = 'hesap_adın';`

Kodu güncellemek için 3. adımı tekrarla; `config.ini` korunur.

Sunucu normalde şifresiz açılır. Yalnız senin girmen için `mtaserver.conf` içindeki `<password>` alanını doldur.

## Linux sunucuda kurulum

Ubuntu 22.04+ veya Debian 12+, 64 bit. Repoyu sunucuya indirdikten sonra:

```bash
sudo ./tools/kur-linux.sh
```

MTA sunucusunu, MariaDB'yi ve oyun modunu `/opt/mta` altına kurar, şifreleri kendisi üretir, giriş şifresini en sonda yazar. Sunucu `mta` servisi olarak çalışır ve genel sunucu listesinde görünmez. Barındırma firmasının güvenlik duvarında 22003/udp ve 22005/tcp açık olmalı.

- Güncelleme: `git pull`, sonra aynı komut. Önce veritabanını `/opt/mta/yedek` içine yedekler, şifreleri korur.
- Sunucu konsoluna komut: `echo "refresh" | sudo tee /opt/mta/konsol`
- Yönetici olmak: hesabı açıp oyundan çık, sonra `sudo mariadb vrp -e "UPDATE vrp_account SET Rank = 9 WHERE Name = 'hesap_adın';"`

## Lisans

Kod [AGPL-3.0](LICENSE) altındadır. Sunucu oyunculara açılınca **değiştirdiğimiz kaynak kodunu oyunculara sunmak zorundayız**. Oyundaki `/kaynak` komutu `SOURCE_CODE_URL` adresini gösterir; açılıştan önce o adres herkesin erişebildiği bir yer olmalıdır. `resources/[exo]/vrp/files` içindeki bazı görsel ve seslerin kaynakları `vrp/Sources.txt` dosyasındadır.
