# MTA Roleplay

Multi Theft Auto: San Andreas 1.6 için roleplay sunucusu. [eXo vRoleplay](https://github.com/eXo-OpenSource/mta-gamemode) üzerine kuruludur. Üç taraf: devlet, legal sivil, illegal sivil.

| Yer | İçerik |
| --- | --- |
| `resources/[exo]/vrp` | Oyun modu (Lua) |
| `resources/[exo]/[deps]`, `[maps]`, `[shader]` | Modun kullandığı yardımcı resource'lar |
| `tools` | Windows kurulum betiği, veritabanı kullanıcısı |
| `tests` | Gerçek sunucuda çalışan denemeler |
| [DEGISIKLIKLER.md](DEGISIKLIKLER.md) | eXo'dan neyi neden değiştirdik, sırada ne var |

## Windows'ta kurulum

1. MTA 1.6 sunucusunu yazma iznin olan bir klasöre kur, örneğin `D:\mta-server`.
2. [MariaDB](https://mariadb.org/download/) kur. `tools/veritabani.sql` içindeki şifreyi değiştirip root kullanıcısıyla çalıştır.
3. Sunucu kapalıyken PowerShell'de:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\tools\kur.ps1 -Sunucu "D:\mta-server"
   ```
4. `mods\deathmatch\resources\[exo]\vrp\server\config` klasöründe `config.ini.example` dosyasını `config.ini` adıyla kopyala, şifreni üç yere yaz.
5. `MTA Server.exe` dosyasını çalıştır. Sunucu penceresine bir kez `aclrequest allow vrp all` yaz, sonra sunucuyu kapatıp aç. Tablolar kendiliğinden oluşur.
6. Oyundan bağlanıp hesap aç. Kendini yönetici yapmak için sunucu kapalıyken veritabanında: `UPDATE vrp_account SET Rank = 9 WHERE Name = 'hesap_adın';`

Kodu güncellemek için 3. adımı tekrarla; `config.ini` korunur.

Linux'ta 64 bit MTA sunucusunun MySQL modülü `libssl.so.1.1` ister. Yeni dağıtımlarda bu ayrıca kurulmalıdır.

## Lisans

Kod [AGPL-3.0](LICENSE) altındadır. Sunucu oyunculara açılınca **değiştirdiğimiz kaynak kodunu oyunculara sunmak zorundayız**. Oyundaki `/kaynak` komutu `SOURCE_CODE_URL` adresini gösterir; açılıştan önce o adres herkesin erişebildiği bir yer olmalıdır. `resources/[exo]/vrp/files` içindeki bazı görsel ve seslerin kaynakları `vrp/Sources.txt` dosyasındadır.
