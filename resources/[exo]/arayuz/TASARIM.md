# Arayüz kuralları

Sade, modern, okunaklı. Ekran bir eşyanın resmi değildir: kâğıt, defter, levha dokusu ve süs çizimi yok. Oyunun kendisi görünür kalır.

## Görünüş

| Ne | Değer |
| --- | --- |
| Yazı | Barlow; sayı ve başlıkta Barlow Condensed. Sedgwick yalnız duvar yazısında |
| Zemin | `--z1` panel, `--z2` satır, `--z3` üstüne gelinen |
| Seçili satır | Kırık beyaz zemin, koyu yazı. Ekranda tek seçili yer olur |
| Renk | Sarı görev ve uyarı, yeşil para ve olumlu, kırmızı tehlike, mavi yol ve polis. Süs için renk kullanılmaz |
| Ölçü | `1rem` = 1080p'de 10 piksel. Oyuncu ayarlardan büyütebilir |
| Yüz | Karakterin gerçek yüzü: `ui/yuz/<skin>.webp`. Çizim portre yok |

Pencere yerleri: `orta` (arka karartılır), `sag` (oyun görünür), `el` (telefon, cüzdan; yürürken açık kalır), `tam` (F1), `oyna` (minigame; altta ortada, karartma yok).

Her pencere aynı parçalardan kurulur: başlık, liste ya da form, altta tuş satırı. Tuş satırında yazmayan bir tuş yoktur. Geri alınamayan iş (satın alma, ceza, silme) basılı tutularak onaylanır.

## Metin

Türkçe, kısa, tam. Sayı `12.480 $` biçiminde. Neden yapılamadığı satırın kendisinde yazar ("Seviye 3 ister"), ayrı hata penceresi açılmaz. Saatlik kazanç yazılmaz: kazanç işe ve şansa göredir.

## Başka resource'tan kullanım

Hazır üç ekran çoğu işe yeter, JavaScript gerekmez. Biçimlerin tamamı `ui/js/ornek.js` içinde.

```lua
exports.arayuz:ac("liste", {ad = "silahci", yer = "sag", baslik = "Silahçı", sekmeler = {"Al", "Sat"}, satirlar = {
	{id = "colt", ik = "tabanca", ad = "Colt 45", sag = "1.200 $", kapali = "Çete ister",
	 ayrinti = {metin = "", degerler = {{"Mermi", "17"}}, cubuklar = {{"Hasar", 0.4, "%40"}}}}
}, tuslar = {{k = "Enter", e = "Satın al", is = "al", tut = 900}}, miktar = {1, 20}})
exports.arayuz:ac("form", {ad = "ilan", baslik = "İlan ver", alanlar = {{id = "baslik", ad = "Başlık", tur = "yazi"}}, gonder = "Yayınla"})
exports.arayuz:ac("onay", {ad = "sat", baslik = "Aracı sat", metin = "64.000 $ alacaksın.", evet = "Sat"})
exports.arayuz:ac("oyun", {ad = "balik1", tur = "balik", zorluk = 3, baslik = "Balık tut"})
exports.arayuz:bildirim("Araç çekildi.", "kotu") -- iyi, kotu, uyari
exports.arayuz:gosterge({gorev = {baslik = "Pizzacı", sure = 180, satirlar = {{m = "Teslimat", d = "2 / 5"}}}})
exports.arayuz:haritaYol(1481, -1749)

addEventHandler("onArayuz", root, function(ad, eylem, veri) end)
```

- `ad`: liste, form, onay ve oyunda verdiğin ad, diğerlerinde ekranın adı.
- `eylem`: tuşun `is` değeri; formda `gonder` (değerler `veri` içinde, alanın `id`siyle), onayda `evet` ya da `hayir`, oyunda `bitti` (`veri.puan` 0-1, 0 başarısız).
- `kapandi`: ekran cevap verilmeden kapandı. `evet`, `gonder` ya da `bitti` ile biten ekran için ayrıca gelmez. Aynı `ad` ile yeniden açmak içeriği yeniler, `kapandi` göndermez.
- Form gönderince kapanır; sunucunun cevabını bekleyecekse `kalsin = true` ver, `guncelle(ad, {hata = "..."})` ile hatayı yaz, `kapat(ad)` ile kapat.
- `secim` alanında `secenekler = {"Satılık", "İş"}` ya da `{{"satilik", "Satılık"}, ...}`; ikincisinde cevapta kimlik gelir.
- Tuşta `bos = true`: satır seçili olmasa da çalışır. `sure = 30`: başlıkta geri sayım (süreyi yine sunucu tutar).
- Bilinmeyen oyun türünde `ac` `false` döner. Türler: `balik odun maden av tarla firin yuk siparis kilit kablo isi muhur cizgi`.
- `kapat(ad)` yalnız o ekran açıksa kapatır.
- Ekrandan gelen hiçbir değere güvenilmez; tutarı, yetkiyi, süreyi sunucu denetler. Yeraltı verisi yalnız görmesi gereken oyuncuya gönderilir.

Satır simgesi `ik`, adları `ui/js/ikonlar.js` içinde; bilinmeyen ad boş çizilir, yeni gerekiyorsa oraya eklenir.

## vrp'nin ekranları

vrp içinde `exports.arayuz` yerine `Arayuz.ac(ekran, veri, dinleyen)` kullanılır (`vrp/client/classes/Arayuz/Arayuz.lua`): cevabı doğrudan dinleyene verir, `arayuz` kapalıysa hata vermez.

| Ekran | Dosya | Tuş |
| --- | --- | --- |
| `menu` | `AnaMenu.lua`; sayfa eklemek için `AnaMenu.sayfaEkle`, `gorunur` `false` dönerse sekme çıkmaz | F1 |
| `cuzdan`, `belge` | `Cuzdan.lua` | F2 |
| `envanter` | `Envanter.lua` | Tab |
| `sehir` | `Sehir.lua`, çizimi `istemci/sehirharita.lua` | M |
| `telefon` | `Telefon.lua` | U |
| `karakter` | `Karakter.lua` | ilk giriş |
| `destek` | `Destek.lua` | F1, Yardım |

Bu tuşlar ayarlardan değişebilir. Tuş satırında yazmayan bir tuşu dinlemesi gereken ekran (telefonda rakamlar) onu `ekTus` ile bildirir. eXo'nun kalan pencereleri `vrp/client/classes/GUI/Tema.lua` ile aynı renk ve yazıyı alır; asıl düğme `:setBarEnabled(false):setBackgroundColor(Color.Secili):setColor(Color.SeciliYazi)`.

## MTA'nın tarayıcısı

- Eski Windows'ta Chromium 109 çalışır: iç içe CSS, `color-mix`, `oklch` kullanılmaz.
- Doku alfa ile çarpılmış gelir; `dxSetBlendMode("add")` olmadan yarı saydam yerler kararır. Arkadaki oyun bulanıklaştırılamaz.
- Yazı `onClientCharacter` ile gelir, tarayıcı odağı (`focusBrowser`) kullanılmaz: vrp'nin `ClickHandler`'ı her tıklamada odağı kaldırır. Yazı alan ekran `yaziyor` ile bildirir, harfler `tus(harf)` olarak düşer.
- Basılı tutulan tuşu MTA yinelemez; okları ve silme tuşunu `kopru.lua` yineler.
- Escape art arda iki kez iptal edilemez, ikinci basış oyunun menüsünü açar. Kapatma tuşu Backspace, Escape de çalışır.
- Uzak adres yüklenmez; yazı ve görsel paketin içindedir.

## Harita ve gösterge

`harita/` altındaki döşemeleri, yol ağını ve genel haritayı `tools/harita_uret.py` üretir, simgeleri `tools/simge_uret.js`. `istemci/harita.lua` çizer.

| Export | Ne yapar |
| --- | --- |
| `haritaIsaret({{tur, x, y, resim, renk, boy, hep, eleman, z}})` | Simgeler; `tur` `harita/simge` içindeki ad, `hep` olan uzaktayken kenarda durur, `eleman` verilirse yeri ondan okunur |
| `haritaAlan({{x, y, en, boy, renk, yanip}})` | Bölge renkleri; `yanip` yanıp söner |
| `haritaYol(x, y)` / `haritaYol()` | Yol tarifi; mesafeyi metre döndürür. Boş çağrı siler |
| `haritaRota()` | `{rota, x, y, mesafe}` ya da `false` |
| `haritaYeri(x, y)` | İç mekândayken haritada görünecek kapı |
| `gostergeAc(acik, harita)`, `gostergeKisi(oyuncu)` | Göstergeyi açar; izlenen oyuncuyu gösterir |

## Sınama

- `node tests/arayuz/ekran_testi.js`: bütün ekranları ve minigame'leri tarayıcıda oynar.
- `python3 tests/arayuz/kopru_testi.py`: Lua köprüsünü taklit MTA ile dener.
- `python3 tests/arayuz/pencere_onizle.py`: vrp'nin bütün istemci dosyalarını yükler, `senaryo.lua cikti.png` verilirse eXo penceresini çizer.
- `python3 tests/arayuz/pencere_onizle.py tests/arayuz/ekranlar.lua ekranlar.json`, ardından `node tests/arayuz/ekranlar.js ekranlar.json klasor`: istemci kodunu taklit oyuncuyla çalıştırır, her düğmeye basar, çıkan ekranların resmini alır.
- Sunucuda `arayuztest` (`tests/arayuz_testi.lua`): karakter, cüzdan, menü, telefon, destek.

Oyunda `/arayuz <ekran>` örnek veriyle açar.
