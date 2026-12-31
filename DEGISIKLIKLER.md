# eXo vRoleplay'den farklar

Temel: `eXo-OpenSource/mta-gamemode`, commit `2831f93bbe4099261f456457898075d098c2aed8`. İlk commit bu kodun değiştirilmemiş hâlidir; farkları görmek için `git diff` ilk commit ile karşılaştırılır.

## Değişenler (31 Aralık 2026)

| Ne | Neden |
| --- | --- |
| `buildinfo.lua` üretim modunda | Dosya boşken kod DEBUG modunda çalışır ve her oyuncu `/drun` ile sunucuda kod çalıştırabilir |
| Şifreler bcrypt; 5 hatada 5 dakika kilit | eXo tek tur SHA-256 kullanıyordu |
| JWT ve TeamSpeak anahtarları `config.ini`'den | Kaynakta herkese açık sabit anahtarlar vardı |
| HTTP'ye açık yönetim fonksiyonları kapatıldı | eXo'nun web paneli için vardı, bizde yok |
| Oyun dosyaları MTA'nın kendi indirmesiyle gider (`<vrpfile>` yerine `<file>`) | Eski yöntem eXo'nun indirme sunucularına bağlıydı |
| eXo web adresleri `web.invalid` yapıldı | Oturum bilgisi ve ekran görüntüsü yabancı sunuculara gitmesin |
| `QuestionBox` numarası artıyor | Aynı anda iki soru açılınca biri diğerini siliyordu |
| Çete: 5 kurucu, kişi başı 30.000 $ ve 15 saat | Oyun dinamikleri tasarımı |
| Firma çeteye dönüştürülemez | Kuruluş şartı 20.000 $ ile atlanabiliyordu |
| `/kaynak` komutu | AGPL-3.0 |
| Giriş şifresi `mtaserver.conf` içinden gelir | eXo her açılışta şifreyi siliyordu; test sunucusu herkese açık kalırdı |
| Giriş sinematiği (`GirisSinematigi`, sahneler `GirisSahneleri.lua`); eXo'nun boş `Intro` sahnesi silindi | İlk girişte şehri, yapılabilecekleri ve üç tarafı gösterir; `/tanitim` ile yeniden izlenir. İzlendi bilgisi `character.TutorialStage` kolonunda. eXo'nun tur sorusu artık sinematikten sonra gelir. Oyunda denenmedi |

## Web servisi kaldırıldığı için boş kalan ekranlar

Bilet/rapor penceresi, yardım sözlüğü, sunucu kuralları, telefonun mesaj ve banka dökümü uygulamaları, birlik kayıtları, GPS sesleri ve bazı müzikler. Bunların yerine kendi çözümümüz gerekecek.

## Tarafların eXo'daki karşılığı

| Taraf | eXo |
| --- | --- |
| Devlet | `State` tipi birlikler (PD, FBI, SASF), Rescue Team |
| Legal sivil | Şirketler, `Firma` grupları, meslekler |
| İllegal sivil | `Evil` tipi birlikler, `Gang` grupları |

## Sırada

- Arayüz Almanca ve kısmen İngilizce; Türkçe çeviri `vrp/files/translation` altına eklenecek.
- Yeraltı katmanı: çete bölgeleri ve savaşları ayrı dimension'a taşınacak.
- Devlet birliklerine sınavla giriş.
- Çete şartlarından "en az 3 suç görevi" ve 14 günlük aday dönemi.
