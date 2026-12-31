# Oyuncu arayüzü

Tek resource, tek tarayıcı. Tarayıcıda deneme: `tools/arayuz-prototip/index.html`. Oyunda deneme: `/arayuz` ekranları listeler, `/arayuz hal` ekranı örnek veriyle açar, `/arayuz gosterge` göstergeyi açar.

## Fikir

Ekranlar menü değil, karakterin eline aldığı ya da baktığı eşya: manav etiketi, spiralli defter, tapu, optik form, mukavva harita. Sokakta görünen her şey trafik levhası dilinde konuşur. Taraflar malzemeden anlaşılır: devlet resmî kâğıt ve levha, esnaf el yazısı ve etiket, yeraltı mukavva ve keçeli kalem.

## Kurallar

- Ekranın iki yeri var: **elde** (sağ altta, yürürken kullanılır) ve **masada** (ortada, arkası kararır).
- Tuş şeridi hep altta ortada. Enter onaylar, Backspace geri gider, rakam doğrudan seçer.
- Pahalı ya da geri dönüşü olmayan iş **basılı tutularak** yapılır: imza atılır, parmak basılır, makbuz kesilir.
- Her ekran fare olmadan kullanılabilir.
- Para değişince sebebini yazan bir fiş çıkar.
- Bulanıklık ve cam efekti yok: tarayıcı, arkasındaki oyunu bulanıklaştıramaz.
- En küçük yazı 1080p'de 17 piksel civarı. Ölçüler `rem`, 1rem = ekran yüksekliğinin 1/108'i.

## Ekranlar

| Ad | Ne | Sunucuya giden eylemler |
| --- | --- | --- |
| `nufus` | İlk giriş, kimlik formu | `basla` |
| `telefon` `cuzdan` `envanter` `atm` `yarali` `yardim` | Herkes | `goster`, `kullan`, `birak`, `cek`, `yatir`, `havale`, `pes` |
| `isler` | İş panosu | `basla`, `sart` |
| `hal` `defter` | Hal ve fiyat defteri | `al`, `sat`, `yaz` |
| `lokanta` | Menü, kiler, düzenli sipariş | `fiyat`, `siparis`, `kasa` |
| `emlak` | İlan ve tapu | `gez`, `satinal` |
| `insa` | Parça yerleştirme | `tasi`, `dondur`, `koy` |
| `sinav` | Yazılı sınav | `teslim` (sonuç `guncelle` ile döner) |
| `gbt` | Polis terminali | `sorgu`, `ceza`, `ver`, `ustlen` |
| `hasta` | Yaralıya müdahale | `uygula`, `oncelik`, `tasi` |
| `kilit` | Maymuncuk | `takirti`, `kirildi`, `cozuldu` |
| `harita` `aklama` `cete` | Yeraltı | `ilan`, `ver` / `paravan` / `mal` / `gece`, `kur` |

Göstergenin anahtarları: `can zirh nakit saat gun yer arac taksi gorev hedef aranma konusan ipucu gurultu savas`. Her ekranın beklediği verinin örneği `ui/js/ornek.js` içinde.

## Bağlama

```lua
exports.arayuz:ac("hal", veri)
exports.arayuz:gosterge({nakit = 12480})
addEventHandler("onArayuz", getResourceRootElement(getResourceFromName("arayuz")), function(ekran, eylem, veri)
	if ekran == "hal" and eylem == "al" then triggerServerEvent("hal:al", localPlayer, veri.mal, veri.adet) end
end)
```

- Tarayıcıdan gelen hiçbir sayıya güvenilmez. Fiyatı, tutarı, mesafeyi ve yetkiyi sunucu kendisi hesaplar; arayüz yalnız niyeti bildirir.
- Sınavın doğru cevapları oyuncuya gönderilmez. `ornek.js` içindeki cevaplar yalnız örnektir, gerçek soru havuzu sunucuda ayrı tutulur.
- Yeraltı verisi (bölgeler, savaş, nüfus) legal oyuncuya hiç yollanmaz.

## Sınırlar

- Oyun içinde henüz denenmedi. Denemek için `ARAYUZU-DENE.bat`: `arayuz-deneme` resource’u ekranları San Andreas’ın gerçek yerlerinde gezdirir, görüntüleri `goruntu/`, hataları `gunluk.txt` içine yazar. Senaryolar `ui/js/senaryo.js` içinde, prototiple ortaktır; olayları `onArayuzDeneme` adıyla gelir. Köprü taklit MTA fonksiyonlarıyla (`tests/arayuz`), resource gerçek 1.6 sunucusunda açılarak denendi.
- Radarın haritasını eXo çizer; arayüz yalnız çerçeveyi koyar.
- Sohbet şimdilik MTA'nın kendi kutusunda kalır.
- Escape art arda iptal edilemez, ikinci basış MTA menüsünü açar. Kapatma tuşu bu yüzden Backspace.
- Windows 7 ve öncesinde MTA eski Chromium 109 kullanır; CSS'te iç içe kural, `color-mix` ve `oklch` kullanma.

Yazı tipleri SIL OFL, lisanslar `ui/fontlar/LISANSLAR.txt` içinde.
