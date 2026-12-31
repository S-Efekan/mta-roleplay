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

F1 ana menüsüne sayfa eklemek için vrp istemcisinde `AnaMenu.sayfaEkle` kullanılır (`vrp/client/classes/Arayuz/AnaMenu.lua`).

## MTA'nın tarayıcısı

- Eski Windows'ta Chromium 109 çalışır: iç içe CSS, `color-mix`, `oklch` kullanılmaz.
- Doku alfa ile çarpılmış gelir; `dxSetBlendMode("add")` olmadan yarı saydam yerler kararır. Arkadaki oyun bulanıklaştırılamaz.
- Escape art arda iki kez iptal edilemez, ikinci basış oyunun menüsünü açar. Kapatma tuşu Backspace, Escape de çalışır.
- Uzak adres yüklenmez; yazı ve görsel paketin içindedir.

## Harita

`harita/` altındaki döşemeleri, yol ağını ve genel haritayı `tools/harita_uret.py` üretir, simgeleri `tools/simge_uret.js`. `istemci/harita.lua` çizer.

## Sınama

`node tests/arayuz/ekran_testi.js` bütün ekranları ve minigame'leri tarayıcıda oynar. `python tests/arayuz/kopru_testi.py` Lua köprüsünü taklit MTA ile dener. Oyunda `/arayuz <ekran>` örnek veriyle açar.
