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
| Oyun Türkçe; dil seçimi kaldırıldı | Almanca metinler kaynakta duruyor, ekrana giderken `shared/translation/tr.lua` tablosundan çevrilir (`shared/classes/Turkce.lua`). Yeni metinler doğrudan Türkçe yazılır |
| Bütün tablolar utf8mb4 | latin1 kolonlar ı, ş, ğ, İ harflerini bozuyordu |
| Çizim oyununun kelimeleri Türkçe | Almanca kelimeler tahmin edilemezdi |
| Oyun makinelerindeki `_` ataması düzeltildi | Makine dönünce çeviri fonksiyonu siliniyor, sonraki bütün bildirimler hata veriyordu (eXo hatası) |
| Giriş sinematiği (`GirisSinematigi`, sahneler `GirisSahneleri.lua`); eXo'nun boş `Intro` sahnesi silindi | İlk girişte şehri, yapılabilecekleri ve üç tarafı gösterir; `/tanitim` ile yeniden izlenir. İzlendi bilgisi `character.TutorialStage` kolonunda. eXo'nun tur sorusu artık sinematikten sonra gelir. Oyunda denenmedi |
| Saatlik maaş, banka faizi, yeni oyuncu ve grup bonusu yok | Efekan: herkes çalıştığı kadar ve şansı kadar kazansın. `payDay` yalnız araç vergisi ve ev kirasını keser |
| Kara para üçüncü bakiye (`vrp_player_economy`) | Bankaya yatmaz, üstte en çok 50.000 $; ölünce nakit gibi yarısı düşer (eXo %25 düşürüyordu) |
| Yeraltı katmanı (dimension 50000) | Çete bölgelerini ve savaşları legal oyuncular görmesin; onlara bu veri hiç gönderilmez |
| eXo'nun Gangwar alanları yüklenmez, yerine `Turf` | Bölgeler yeraltında; sabit bölge geliri yok, haraç turu ve satış payı var |
| Ev soygunu `HouseRobbery` | Gözetle, kilit aç, sessiz ara, çalıntı malcıya sat. Eski `GroupHouseRob` başlatılmaz |
| Silah ve uyuşturucu kamyonu `ConvoyManager` | Birlik yerine çetelerin ve illegal sivillerin işi; eski sınıflar başlatılmaz |
| Çeteye yalnız illegal taraf girer, ayrılan 7 gün bekler, kurucu en az 3 suç işi yapmış olur | Oyun dinamikleri tasarımı |

## Ortak ekonomi arayüzü

Sabitler `shared/constants/ekonomi.lua`, kod `server/classes/Ekonomi`.

| Çağrı | Ne yapar |
| --- | --- |
| `player:getBlackMoney()` / `giveBlackMoney(tutar, neden)` | `give` üstüne sığan ve verilen tutarı döndürür |
| `player:takeBlackMoney(tutar, neden)` | Yetmezse `false` |
| `player:transferBlackMoney(hedef, tutar, neden)` / `seizeBlackMoney(neden)` | Elden ele / tamamına el koyar, tutarı döndürür |
| `player:payForJob(meslek, {base, count, score, performance, factor, xp, noLuck, black, account, reason, cash})` | taban × performans × şans × seviye; öder, XP verir. Her iş ödemesi bundan geçer |
| `player:giveJobXP(meslek, miktar)`, `getJobXP`, `getJobXPLevel` | Meslek anahtarları `JOBS` tablosunda |
| `player:hasPermit(ad)` / `setPermit(ad, durum)` | Ruhsatlar |
| `player:isNewbieProtected()` | İlk 5 saat |
| `JobMinigame:getSingleton():start(player, tur, {title, hint, difficulty = 1-5, job}, function(player, puan) end)` | Süreyi sunucu denetler; türler `MINIGAMES` tablosunda |
| `ScreenManager:getSingleton():open(player, "liste", {ad = ...}, function(player, eylem, veri) end)` | `arayuz` ekranını sunucudan açar, cevabı getirir |

## Web servisi kaldırıldığı için boş kalan ekranlar

Bilet/rapor penceresi, yardım sözlüğü, sunucu kuralları, telefonun mesaj ve banka dökümü uygulamaları, birlik kayıtları, GPS sesleri ve bazı müzikler. Bunların yerine kendi çözümümüz gerekecek.

## İllegal taraf arayüzü

Sabitler `shared/constants/underworld.lua`, kod `server/classes/Underworld` ve `client/classes/Underworld`. Deneme: `tests/illegal_testi.lua` (`illegaltest`).

| Çağrı | Ne yapar |
| --- | --- |
| `player:isIllegal()` / `player:isInUnderworld()` | Taraf ve yeraltında olma |
| `Underworld:getSingleton():openRaid(oyuncular, dakika)`, `getGates()` | Polis baskını; haftanın kapıları `{x, y, z, name}` |
| `FakeId.getActive(player)` | `{name, level, forgerId, expires}` ya da `nil` |
| `FakeId.checkRoadside(player)` | Yol kontrolü; sahte fark edilirse `true`, kimlik yanar |
| `FakeId.isForger(karakterId)` | Hiç kimlik basmış mı |
| `GangManager:getSingleton():get(grup)` | Çetenin deposu, silah sandığı, üssü |
| `Illegal.pay`, `Illegal.crime`, `Illegal.wanted`, `Illegal.alertPolice` | Suç ödemesi, suç sayacı, aranma, polis ihbarı |

Komutlar: `/cete`, `/kimliksat isim fiyat`; yönetici için `/yeralti acik|kapali|oto` ve `/sandikdusur`.

`Illegal.onUse(öncelik, işlev)` E tuşuna iş ekler, küçük sayı önce çalışır.


## Tarafların eXo'daki karşılığı

| Taraf | eXo |
| --- | --- |
| Devlet | `State` tipi birlikler (PD, FBI, SASF), Rescue Team |
| Legal sivil | Şirketler, `Firma` grupları, meslekler |
| İllegal sivil | `Evil` tipi birlikler, `Gang` grupları |

## Sırada

- Arayüz Almanca ve kısmen İngilizce; Türkçe çeviri `vrp/files/translation` altına eklenecek.
- Devlet birliklerine sınavla giriş.
