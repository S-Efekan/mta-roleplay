-- Her mesleğin nerede başladığı, ne istediği ve malzemesinin nereden alındığı. F1 > Meslek sayfası ve Rehber buradan okur.
-- yerler: {düğme yazısı, {{x, y}, ...}}; birden çok yer varsa oyuncuya en yakın olanına yol tarifi verilir.
IsRehberi = {}

local RUHSAT = {"Ruhsat bürosuna git", {{1476.5, -1765.5}}}
local KURS = {"Sürücü kursuna git", {{1779.1, -1725.9}}}
local BELEDIYE = {"Belediyeye git", {{1481.1, -1770.1}}}
local BALIKCI = {{393, -1902}, {-2057.4, -2464.5}, {-1354.1, 2057.7}}
local HALLER = {}
for _, hal in pairs(MARKET_HALLS) do HALLER[#HALLER + 1] = {hal.x, hal.y} end

IsRehberi.Liste = {
	balikci = {
		metin = "Olta ve soğutucu çanta balıkçı dükkânında satılır. Dükkân Los Santos'ta Santa Maria plajında, balıkçının yanındaki işarettedir; Angel Pine ve Tierra Robada'da da birer tane var. Oltayı envanterden (Tab) kullan, suya dön ve sol tıkla at.",
		gerekli = {{"Bambu olta", "150 $"}, {"Küçük soğutucu çanta", "50 $, 15 balık alır"}, {"Balık satmak için", "balıkçılık ruhsatı, 500 $"}, {"Yem ve iyi oltalar", "balıkçılık seviyesi 3'ten sonra"}},
		yerler = {{"Olta ve soğutucu al", BALIKCI}, RUHSAT, {"Balık sat", BALIKCI}}
	},
	avci = {
		metin = "Tüfek satın alınmaz. Av ruhsatını alıp av kulübesindeki görevliden işe girince tüfek av bölgesinde verilir, bölgeden çıkınca alınır. Et hale, deri tüccara satılır.",
		gerekli = {{"Av ruhsatı", "1.000 $ ve atış sınavı"}}, yerler = {{"Av kulübesine git", {{-1632.5, -2239.5}}}, RUHSAT, {"En yakın hale git", HALLER}}
	},
	oduncu = {
		metin = "Malzeme almana gerek yok. Kamptaki görevliden işe girince motorlu testere verilir, kütükleri taşıyacağın kamyon da oradadır.",
		yerler = {{"Oduncu kampına git", {{1104.3, -298.1}}}}
	},
	madenci = {
		metin = "Malzeme almana gerek yok. Ocaktaki görevliden işe girince kazma verilir. Dozer ve damperli kamyon ocağın içindedir.",
		gerekli = {{"Oyun süresi", "5 saat"}}, yerler = {{"Taş ocağına git", {{585, 869.7}}}}
	},
	ciftci = {
		metin = "Çiftlikteki görevliden işe gir. Traktör, biçerdöver ve kamyonet oradan verilir, tohum çiftliğin deposundadır. Tarla günlük kirayla tutulur.",
		gerekli = {{"Tarla kirası", "günde 1.000 $"}}, yerler = {{"Çiftliğe git", {{-62.6, 76.3}}}}
	},
	taksi = {
		metin = "Duraktaki görevliden işe girince taksi verilir.",
		gerekli = {{"Otomobil ehliyeti", "sürücü kursundan"}, {"Taksi ruhsatı", "300 $ ve 5 soru"}}, yerler = {{"Taksi durağına git", {{1747.8, -1863.6}}}, RUHSAT, KURS}
	},
	kamyoncu = {
		metin = "Depodaki görevliden işe girince çekici ve yük verilir.",
		gerekli = {{"Ağır vasıta ehliyeti", "sürücü kursundan"}}, yerler = {{"En yakın depoya git", {{1589.3, 2286.2}, {-1741.9, 36.5}, {-244.9, -246.4}, {2407.3, -2439}}}, KURS}
	},
	pizza = {metin = "Patrondan işe gir. Motoru dükkânın önündeki işaretten alırsın, başka malzeme gerekmez.", yerler = {{"Pizzacıya git", {{2109, -1790.7}}}}},
	copcu = {metin = "Görevliden işe gir, çöp kamyonu orada verilir.", yerler = {{"Çöpçülerin garajına git", {{2090.3, -2079.7}}}}},
	supurge = {metin = "Görevliden işe gir, süpürge aracı orada verilir.", yerler = {{"İşe gir", {{198.4, -1448.9}}}}},
	helikopter = {metin = "Görevliden işe gir, helikopter orada verilir.", yerler = {{"İşe gir", {{1786.1, -2271.6}}}}},
	forklift = {metin = "Görevliden işe gir, forklift orada verilir.", yerler = {{"İşe gir", {{91.7, -221.1}}}}},
	hazine = {metin = "Görevliden işe girince mıknatıslı tekne verilir. Batıkların üstüne gelince Boşluk tuşuyla çekersin.", yerler = {{"İskeleye git", {{714.3, -1703.3}}}}},
	boksor = {metin = "Salondaki görevliden işe gir, malzeme gerekmez.", yerler = {{"Boks salonuna git", {{2228.4, -1718.6}}}}},
	emlakci = {
		metin = "Emlak bürosundan müşteri alır, aradığı evi gösterirsin.",
		gerekli = {{"Emlakçı lisansı", "10.000 $, 5 soru ve 20 saat oyun"}}, yerler = {{"Emlak bürosuna git", {{1485.6, -1765.5}}}, RUHSAT}
	},
	tuccar = {
		metin = "Malı bir halden ucuza alıp pahalı olduğu hale götürürsün. Fiyatlar telefondaki Hal uygulamasında. Kamyoneti hallerden kiralayabilirsin.",
		gerekli = {{"Ticaret ruhsatı", "5.000 $"}, {"Otomobil ehliyeti", "sürücü kursundan"}}, yerler = {{"En yakın hale git", HALLER}, RUHSAT, KURS}
	},
	esnaf = {
		metin = "Bir yemek dükkânının içindeyken /mekan yazıp orayı satın alırsın. Malzemeyi toptan hallerden alır ya da telefondaki Hal uygulamasından sipariş verirsin.",
		yerler = {{"En yakın hale git", HALLER}}
	},
	suc = {
		metin = "Maymuncuk, sprey boya, tohum ve kimyasal yeraltındaki karaborsada, Tilki adlı satıcıda satılır; yalnız kara para geçer. Yeraltına girebilenler kapıların yerini haritada görür."
	},
	sahteci = {
		metin = "Boş kimlik kartı ve özel mürekkep yeraltındaki karaborsada, Tilki adlı satıcıda satılır. Bir kimlik için ikisinden birer tane gerekir."
	}
}
local DEVLET = {metin = "Başvuruyu belediyedeki memura yaparsın; sınavı ve eğitimi geçince silah, üniforma ve araç kurumdan verilir.", yerler = {BELEDIYE}}
IsRehberi.Liste.polis, IsRehberi.Liste.jandarma, IsRehberi.Liste.doktor = DEVLET, DEVLET, DEVLET

-- F1 > Meslek satırının düğmeleri: 1, 2, 3
function IsRehberi.eylemler(id)
	local l, is = {}, IsRehberi.Liste[id]
	for i, yer in ipairs(is and is.yerler or {}) do l[i] = {k = tostring(i), e = yer[1], is = "yer" .. i} end
	return #l > 0 and l or nil
end

function IsRehberi.enYakin(id, sira)
	local is = IsRehberi.Liste[id]
	local yer = is and is.yerler and is.yerler[sira]
	if not yer then return end
	local x, y = getElementPosition(localPlayer)
	local en, sonuc = math.huge, nil
	for _, k in ipairs(yer[2]) do
		local u = getDistanceBetweenPoints2D(x, y, k[1], k[2])
		if u < en then en, sonuc = u, k end
	end
	return sonuc[1], sonuc[2]
end

-- Rehber penceresi için düz yazı
function IsRehberi.metin(id)
	local is = IsRehberi.Liste[id]
	if not is then return "" end
	local l = {is.metin}
	if is.gerekli then
		local g = {}
		for i, s in ipairs(is.gerekli) do g[i] = s[1] .. ": " .. s[2] end
		l[#l + 1] = "Gerekenler\n" .. table.concat(g, "\n")
	end
	if is.yerler then l[#l + 1] = "Yol tarifi için F1 menüsündeki Meslek sayfasını aç." end
	return table.concat(l, "\n\n")
end
