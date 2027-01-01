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
| `EkMukta` yazı tipi yeni sürümü Mukta ile değişti (Google Fonts, OFL; dosya adı aynı) | Eski sürümde küçük `ı` harfi yoktu |
| Polis, jandarma ve doktorluğa davetle değil sınavla girilir (`StateCareer`) | Başvuru belediyedeki memurda: 10 saat oyun, ehliyet, temiz sabıka; yazılı sınav, sürüş, beceri, akademi, 7 gün ve 15 görev stajyerlik. State ve Rescue daveti kapandı |
| Birlikler Polis, İstihbarat, Jandarma, Sağlık; rütbeler Türkçe | `Name_Short` kodda karşılaştırıldığı için SAPD, FBI, SASF, Rescue kaldı |
| Devlette kazanç iş başına (`DevletKazanc`, `/gorev`) | Devriye, ihbar, yol kontrolü, ambulans çağrısı, yakalama, tedavi. Aynı kişi günde bir kez prim verir; elle verilen yıldıza ve para cezasına prim yok |
| Polis bilgisayarı (`/gbt`) | Kişi, plaka, aranan, para cezası, parmak izi, çalıntı araç, muhbir, savcı. Her sorgu kayda geçer. eXo panelindeki boş web sekmesinin yerini aldı |
| Hapis cezasını NPC hâkim verir (`Mahkeme`), kefalet ve hapis para cezası kalktı | 5-45 dakika; tekrar eden suç, teslim olma, sahte kimlik ve firar cezayı değiştirir. `/hapis`: avukat, iş, muhbirlik |
| Hapishane kaçışı topluca yapılır | Dışarıda 4 çete üyesi, içeride 2 mahkûm, görevde 4 polis; 3 günde bir. Kaçan 4 yıldızla aranır, yakalanınca cezası uzar |
| Tutuklama, teslim olma ve yıldız verme olayları sunucuda yetki, uzaklık ve üst sınır denetler | eXo istemciden gelen isteğe güveniyordu |
| Oyundan çıkınca kalan hapis süresi gerçek süreden yazılır | eXo bir saatten uzun oturumda yanlış hesaplıyordu |
| `/112 metin` | Konumu polise ve sağlığa iletir; telefon `DevletOlay.acilCagri(player, metin, "polis"/"saglik"/nil)` çağırabilir |
| Devlet ekranları ve minigame'ler (`client/classes/Devlet`) | `arayuz` çalışıyorsa onunla, yoksa eXo pencereleriyle açılır. Oyunda denenmedi |
| Yeraltı katmanı (dimension 50000) | Çete bölgelerini ve savaşları legal oyuncular görmesin; onlara bu veri hiç gönderilmez |
| eXo'nun Gangwar alanları yüklenmez, yerine `Turf` | Bölgeler yeraltında; sabit bölge geliri yok, haraç turu ve satış payı var |
| Ev soygunu `HouseRobbery` | Gözetle, kilit aç, sessiz ara, çalıntı malcıya sat. Eski `GroupHouseRob` başlatılmaz |
| Silah ve uyuşturucu kamyonu `ConvoyManager` | Birlik yerine çetelerin ve illegal sivillerin işi; eski sınıflar başlatılmaz |
| Çeteye yalnız illegal taraf girer, ayrılan 7 gün bekler, kurucu en az 3 suç işi yapmış olur | Oyun dinamikleri tasarımı |
| `arayuz` resource'u eklendi: bütün yeni ekranlar, gösterge, harita, minigame'ler | Efekan: basit, sade, modern arayüz. Kurallar ve kullanım `arayuz/TASARIM.md` içinde |
| Bütün legal meslekler `payForJob` ile öder, minigame ve özel müşteri var | Taban ücret iş birimine bağlı; hız, minigame puanı, şans ve seviye çarpar |
| Yeni meslekler: taksici (`JobTaxi`), avcı (`JobHunter`), tüccar, esnaf, emlakçı | NPC ve oyuncu müşteri, av bölgesi, toptan ticaret, lokanta, ev satışı |
| Balıkçılık yeniden yazıldı (`Fishing`) | Türü ve fiyatı sunucu belirler (5 kademe), çekme minigame ile. eXo'da istemci belirliyordu |
| Ruhsat bürosu (`PermitOffice`, belediye önü) | Balık, av (atış sınavı), taksi (yazılı), ticaret, emlak ruhsatları. Sorular `shared/constants/sinavlar.lua` |
| Sürücü kursunda ağır vasıta için otomatik sınav | Eğitmen oyuncu yokken kamyonculuğa girilemiyordu; sınavdan kalmak ehliyeti silmez |
| Beş toptan hal, 13 mal (`Market`), fiyat stoğa göre oynar | Tüccarlık: `/defter` gezilen halin fiyatını tutar, defter satılabilir, `/teslim` lokanta siparişini doldurur |
| Yemek dükkânları oyuncuya satılır (`Restaurant`, `RestaurantManager`, `/mekan`) | Menü, fiyat, bozulan stok, düzenli sipariş, çalışan, NPC misafir (en çok 60) ve NPC sürücü. Misafir yalnız sahibi ya da çalışanı içerideyken gelir. Idlewood pizzacısı mesleğe ayrıldı |
| NPC sürücü malı halde yüklerken soyulabilir | Yalnız illegal taraf; sahibine sigorta %70 öder |
| İnşa aracı (`Building`, istemcide `BuildTool`, `/insa`) | Ev içi 60, arsa 150, mekân 40 parça. Katalog `shared/constants/building.lua`; kaldırılan parçanın yarısı geri gelir |
| Kırsalda 9 arsa ve emlak bürosu (`RealEstate`, belediye önü) | 40.000 $; kereste kamyonetle getirilir ya da pahalıya hazır alınır. Konumların zemini oyunda bakılacak |
| Haftalık emlak vergisi %1, %2, %3; araç vergisi haftada araç başına 600 $ | Pazartesi 18.00. Üç hafta ödenmeyen mülk yarı bedelle devlete döner. eXo araç vergisini oynanan her saatte alıyordu |
| Oyuncu en çok 3 ev alır | eXo'da tekti; vergi oranı ev sayısıyla artar. Ev oyuncuya satılınca eşyası evle geçer |
| 10. seviye işletmeleri (`Mastery`, `/isletme`, ticaret odası) | 80.000 $, 5 çalışan (emlak ofisi 3), %10 pay, günlük sözleşme; 14 gün çalışmayan kapanır |
| İşletmelerin özel işleri (`MasteryOps`) | Ekibin her 1.500 $ kazancı bir iş hakkı verir: tekne filosu, NPC ırgat, ocak, hızar, kasap, durak taksisi, kurye, danışman. Mal işletme deposuna girer; hale toplu satılır, lokantaların siparişine ya da arsa inşaatına gider. Nakliye şirketi 3 günde 15 seferlik taşıma alır |
| Oyuncudan oyuncuya iş yeri ve arsa satışı (`Listings`, emlak bürosu) | Büro payı %5; emlak ofisinin portföyünden satılırsa ofis %3 alır. Borçlu mülk satılmaz |
| Arsada parça parça ev (`tools/yapi_uret.py`, `files/models/yapi`) | 15 parça: temel, kat, ahşap ve tuğla duvar, pencere, kapı, merdiven, çatı. 4 m ızgara, 4 kat. Modelleri kendi aracımız üretir, kullanılmayan Liberty City model numaralarının yerine yüklenir. Oyunda denenmedi |
| Çiftçi tarla için günde 1.000 $ kira öder | Çiftlik ekibi ödemez |
| Yeni oyuncu turu yeniden yazıldı (`Tour`), başlangıç parası 2.500 $ | Kural sınavı, ücretsiz ehliyet, 3 pizza, banka; toplam 1.000 $. eXo turu yaklaşık 17.000 $ veriyordu |
| İlk 5 saat koruması iki yönlü (`Guns:isDamageBetweenAllowed`) | Yeni oyuncu vurulamaz, soyulamaz, suç işleyemez, ölünce nakdi düşmez. Görevdeki polis dışında |
| Karakter yaratma (`Karakter`, tablo `vrp_character_identity`, seçenekler `shared/constants/karakter.lua`) | Ad, soyad, doğum, cinsiyet, görünüş, yürüyüş. Sohbet, isim etiketi ve belgeler hesap adını değil karakter adını yazar. Bir kez yaratılır |
| F1 ana menüsü (`AnaMenu`, `AnaMenuVeri`) | Araçlar, mülkler, meslek, üyelikler, ayarlar. Başka sistem `AnaMenu.sayfaEkle` ile sayfa ekler. eXo'nun Self menüsü ve yardımı tuşsuz kaldı, ayarlardan tuş verilebilir |
| Envanter Tab'da, oyuncu listesi F7'de, cüzdan F2'de | Tuşu daha önce elle değiştirmiş oyuncuda eski seçimi kalır |
| Cüzdan ve kimlik (`Cuzdan`): vesikalık karakterin gerçek yüzü | `arayuz/ui/yuz` içinde 299 görünüşün oyundan alınmış yüzü. Kimlik gösterme `IDCardGUI` yerine bununla açılır |
| Gösterge ve küçük harita `arayuz`dan (`Gosterge`) | `HUDUI`, `HUDRadar`, `HUDSpeedo` bilgiyi toplar ama çizmez. `arayuz` kapalıysa eXo'nunki geri gelir |
| Yol tarifi istemcide hesaplanır (`GPS.lua`, `arayuz/istemci/harita.lua`) | eXo'nun ses dosyaları ve sunucu hesabı kullanılmaz |
| M haritası (`Sehir`, `arayuz/istemci/sehirharita.lua`) | Gruplar, semt adları, tıklanan yere yol; taksi için yer seçme. Ekran kartında çizilir, dokuları bellekte kalır. F11 de açar. Harita oyunun kendi yol verisinden çizildi (`tools/harita_uret.py`) |
| Tek telefon (`Telefon`; tablolar `vrp_phone_messages`, `vrp_phone_ads`) | Rehber, yazışma, arama, taksi, ilan, 112, havale, hal fiyatları, davetler. eXo telefonundaki uygulamalar kapalı; `arayuz` yoksa eXo telefonu açılır |
| Destek talebi oyun içinde (`Destek`, tablo `vrp_support`) | eXo'nunki kapanmış web panosuydu. `TicketGUI`, `MigratorPanel` ve yönetici panelinin web sekmesi silindi |
| Yardım, kurallar ve meslek penceresi oyun içi metinlerle yeniden yazıldı (`HelpGUI`, `LoginGUI`, `JobGUI`) | Metinler web servisinden geliyordu |
| eXo pencerelerinin görünüşü `Tema.lua` ve `Color.lua` içinde; yazı tipi Barlow | Yeni ekranlarla aynı dursun. Bilgi kutuları `arayuz` bildirimi olarak çıkar |
| `arayuz` ekranı fareyi tutarken `ClickHandler` tıklamaya karışmaz; yazarken `BindManager` çalışmaz | Tıklama yazı odağını siliyor, arkadaki nesnenin menüsünü açıyordu |
| Maaş kutusu ve ayarı kaldırıldı | Saatlik maaş yok |
| Girişte uzak site izni istenmez, dışarıdan kaplama indirilmez | eXo her saniye i.imgur.com izni soruyordu; adresler yabancı sunucudaydı |
| `AppCall` döngüsündeki `_` ve `PhoneNumber.load` dönüşü düzeltildi | İkisi de eXo hatası: arama listesi açılmıyor, yeni numara `nil` dönüyordu |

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
| `table.insert(PlayerEconomy.WorkListeners, function(player, meslek, tutar) end)` | Biten her işi dinler |
| `Market.supply(mal, miktar, hal)` | Üretilen malı hal stoğuna ekler |
| `Cargo.findVehicle(player, konum, uzaklık)`, `Cargo.change(araç, mal, fark)` | Araçtaki yük |
| `ServiceNPC.create(skin, konum, açı, ad, tıklanınca, blip)`, `Exam.start(player, soru bankası, başlık, function(player, geçti) end)` | Görevli NPC, sınav |
| `RestaurantManager:getSingleton():getDailyTurnover(player)` | Mekânlarının bugünkü cirosu |
| `Building:getSingleton():addArea(tür, function(id) return alan end)` | Yeni inşa alanı (ör. çete üssü); `BUILD_AREAS` satırı da gerekir |
| `Mastery:getSingleton():getBusiness(oyuncu id, meslek)` | Sahibi ya da çalışanı olduğu usta işletmesi |
| `ScreenManager:getSingleton():open(player, "liste", {ad = ...}, function(player, eylem, veri) end)` | `arayuz` ekranını sunucudan açar, cevabı getirir |

## Devlet tarafının ortak arayüzü

Sabitler `shared/constants/devlet.lua`, kod `server/classes/Devlet`.

| Çağrı | Ne yapar |
| --- | --- |
| `player:isStateEmployee()` / `StateCareer.getLeftAt(id)` | Devlet görevlisi mi / ayrılma zamanı ya da nil |
| `CriminalRecord.isClean(id)`, `getCleanDays(id)`, `clear(id)` | Sabıka; firarinin kaydı silinmez |
| `player:addCrimeReason("Ev soyma")` | Suçun adı mahkemeye ve sabıkaya yazılır |
| `PoliceComputer.setStolen(aracId, durum, neden)` | Plaka sorgusunda çalıntı görünür |
| `RaidEvidence.add(puan, neden)` | Yeraltı baskını için delil |
| `Hapis.icerideMi(player)`, `kalan(player)`, `azalt(player, saniye)` | Hapis süresi |
| `DevletEkran.liste/form/onay(player, spec, fn)` | Sunucudan ekran açar, cevabı denetleyip getirir |

## Web servisi kaldırıldığı için boş kalan ekranlar

Telefonun banka dökümü, birlik kayıtları ve bazı müzikler. Destek, yardım, kurallar, telefon mesajları ve yol tarifi oyun içine alındı.

## Oyuncu ekranlarının ortak arayüzü

İstemci kodu `client/classes/Arayuz`, sunucu kodu `server/classes/Arayuz`, ekran biçimleri `arayuz/TASARIM.md`.

| Çağrı | Ne yapar |
| --- | --- |
| `Arayuz.ac(ekran, veri, function(eylem, veri) end)` (istemci) | Ekran açar, cevabı getirir; `guncelle`, `kapat`, `bildirim`, `bosMu` da var |
| `AnaMenu.sayfaEkle({ad, baslik, ik, sira, veri, eylem, gorunur})` (istemci) | F1 menüsüne sayfa ekler; `gorunur` `false` dönerse sekme çıkmaz |
| `Telefon.davet(ad, metin, evet, hayir)` (istemci) | Telefona cevap bekleyen davet düşürür |
| `player:getCharacterName()` / `Karakter.adi(player)` | Sunucuda / istemcide karakter adı |
| `turkceOnce(a, b)` | Türkçe alfabeye göre sıralama |

`_("…")` çağrılan blokta döngü değişkenine `_` adı verilirse çeviri fonksiyonu gölgelenir ve ekran açılmaz.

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
| Durak taksisi gerçekten gelir (`DurakTaksisi`, `TaksiYolu`) | Eski hâli ekranı karartıp ışınlıyordu, 600 metreden yakına hiç gitmiyordu. Araç yol ağında yürür, F ile binilir, boşluk yolu geçer; en kısa mesafe 150 m |
| Yeni oyuncu turu F6 ya da `/turubitir` ile bitirilir, adım geçilebilir | Başlayan turdan çıkış yoktu. Geçilen adım ödül vermez; F1 > Ayarlar'dan sürdürülür |
| eXo adı ve logoları oyuncunun gördüğü her yerden çıktı (yazılar, resimler, kaplamalar, veritabanı kayıtları) | Efekan'ın isteği. Dönen logo toplama işi (`Collectables`) bütünüyle silindi. Lisans, kaynak dosyalarındaki telif satırları ve iç isimler durur |
| F1 > Ayarlar'da (ya da `/ayarlar`) arayüz büyüklüğü %70-%130 | Bütün sayfalar, gösterge, haritalar ve eXo pencereleri birlikte büyür (`A.olcek`, `CacheArea.Olcek`). Sığmayan ekran kendiliğinden küçülür |
| Çeviri tablosu metnin parçalarına da bakar (`Turkce.lua`) | "Etiket: değer", numaralı ve çok satırlı metinler Almanca kalıyordu |

Komutlar: `/cete`, `/kimliksat isim fiyat`; yönetici için `/yeralti acik|kapali|oto` ve `/sandikdusur`.

`Illegal.onUse(öncelik, işlev)` E tuşuna iş ekler, küçük sayı önce çalışır.


## Tarafların eXo'daki karşılığı

| Taraf | eXo |
| --- | --- |
| Devlet | `State` tipi birlikler (PD, FBI, SASF), Rescue Team |
| Legal sivil | Şirketler, `Firma` grupları, meslekler |
| İllegal sivil | `Evil` tipi birlikler, `Gang` grupları |

## Almanca metinlerin kaynaktan kaldırılması (2027-01-01)

- Kaynaktaki yaklaşık 8.000 Almanca yazı doğrudan Türkçe yazıldı. Kodun anahtar olarak kullandığı adlar (eşya, birlik, mağaza sınıfı) yerinde duruyor; ekrana, sohbete ve CEF sayfasına giderken `shared/classes/Turkce.lua` çeviriyor.
- `Migration_20270101_0100_turkce_kayitlar` başarımları, yangınları, araç sınıflarını, mülk ve dükkân adlarını, asansör duraklarını ve yönetici ışınlanma yerlerini çevirir.
- Sohbet komutları: `/katil`, `/teklif`, `/sonuc`, `/atyarisi`, `/teskilat`, `/sirket`. Eski Almanca adları kalktı.
- Almanca yazılı görseller (belediye panosu, otobüs durağı, tabela, giyim mağazası) yeniden çizildi. Yol tarifinin Almanca sesi kapatıldı.

## Meslek rehberi

- `client/classes/Arayuz/IsRehberi.lua`: her mesleğin yeri, şartı ve malzemesi. F1 > Meslek sayfasında 1, 2, 3 tuşları en yakın yere yol tarifi verir.
- Tuşlar: harita M, emniyet kemeri J (eskiden M).
