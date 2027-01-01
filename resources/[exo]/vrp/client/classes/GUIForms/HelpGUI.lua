-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/HelpGUI.lua
-- *  PURPOSE:     HelpGUI GUI
-- *
-- ****************************************************************************
-- eXo'nun yardımı kendi web sitesinden geliyordu. Burada konular pakette durur: meslekler
-- kendi açıklamasından, kalanı aşağıdaki tablodan okunur. Anahtar LexiconPages içindeki addır.
HelpGUI = inherit(GUIForm)
inherit(Singleton, HelpGUI)

local KONULAR = {
	{"baslangic", "Başlangıç", "F1 ana menüyü açar: araçların, mülklerin, mesleğin ve üyeliklerin orada durur. Tab envanterini, F2 cüzdanını, M haritayı açar. Bütün tuşlar F1 menüsündeki Ayarlar sayfasında yazar.\n\nPara oturarak gelmez. Bir mesleğe girer, malzeme alıp satar, esnaf olur ya da yeraltına bulaşırsın; her işin kendi riski ve kazancı var."},
	{LexiconPages.BankATM, "Banka ve bankamatik", "Nakit cebinde, kalanı banka hesabında durur. Bankamatikte para çeker, yatırır ya da başka bir oyuncuya havale edersin. Havaleyi telefondaki Banka uygulamasından da yapabilirsin."},
	{LexiconPages.IDCard, "Cüzdan ve kimlik", "Cüzdanında kimliğin, ehliyetlerin ve ruhsatların durur. Kimliğini yanındaki bir oyuncuya gösterebilirsin; polis çevirdiğinde senden bunu ister."},
	{LexiconPages.Group, "Firma ve çete", "Arkadaşlarınla ortak kasası, araçları ve rütbeleri olan bir firma ya da çete kurabilirsin. Kuruluş para ve oyun süresi ister, güncel şartlar kuruluş penceresinde yazar. Üyeleri, rütbeleri ve izinleri F1 menüsündeki Üyelikler sayfasından yönetirsin."},
	{LexiconPages.WeaponLevel, "Silah seviyesi", "Silah seviyen yükseldikçe daha iyi silah alabilir ve onu daha iyi kullanırsın. Seviye 10'a kadar çıkar. Her seviyenin eğitimi atış alanında ücretli bir sınavdır."},
	{LexiconPages.VehicleTake, "Araç geri alma", "Çekilen aracın otoparkta bekler. Oradaki işarete girip aracını seç, 1.000 $ ödeyince geri alırsın."},
	{LexiconPages.Animation, "Hareketler", "Listeden bir harekete çift tıklayınca karakterin onu oynar. Boşluk tuşu hareketi bitirir."},
	{LexiconPages.Walkingstyle, "Yürüyüş", "Karakterinin nasıl yürüyeceğini seçersin. Seçimin kalıcıdır, istediğin zaman değiştirirsin."},
	{LexiconPages.ShortMessage, "Bildirimler", "Ekranda kısa süre görünen bildirimler bu listede saklanır. Kaçırdığın bir şey olursa buradan okursun."},
	{LexiconPages.Achievement, "Başarımlar", "Oyunda bazı işleri ilk kez yaptığında ya da belli bir sayıya ulaştığında başarım kazanırsın."},
}

-- Kaynak metinlerdeki girinti ve satır sonlarını temizler, paragrafları korur
function metniDuzle(metin)
	metin = metin:gsub("\r", ""):gsub("[ \t]*\n[ \t]*", "\n"):gsub("\n\n+", "\1"):gsub("\n", " "):gsub("\1", "\n\n")
	return (metin:gsub("^%s+", ""):gsub("%s+$", ""))
end

function HelpGUI.konular()
	local liste = {}
	for _, konu in ipairs(KONULAR) do liste[#liste + 1] = {sayfa = konu[1], ad = konu[2], metin = konu[3]} end
	liste[#liste + 1] = {sayfa = false, ad = "Balıkçı", metin = IsRehberi.metin("balikci"), meslek = true}
	liste[#liste + 1] = {sayfa = false, ad = "Tüccar", metin = IsRehberi.metin("tuccar"), meslek = true}
	liste[#liste + 1] = {sayfa = false, ad = "Emlakçı", metin = IsRehberi.metin("emlakci"), meslek = true}
	liste[#liste + 1] = {sayfa = false, ad = "Esnaf", metin = IsRehberi.metin("esnaf"), meslek = true}
	for _, is in ipairs(JobManager:isInstantiated() and JobManager:getSingleton().m_Jobs or {}) do
		if is.m_Description and is.m_Description ~= "" then
			liste[#liste + 1] = {sayfa = is.m_LexiconPage or false, ad = is:getName(), metin = metniDuzle(is.m_Description), meslek = true}
		end
	end
	return liste
end

function HelpGUI.konuVarMi(sayfa)
	if not sayfa then return false end
	for _, konu in ipairs(HelpGUI.konular()) do
		if konu.sayfa == sayfa then return true end
	end
	return false
end

function HelpGUI:constructor()
	GUIForm.constructor(self, screenWidth/2-380, screenHeight/2-240, 760, 480, true)
	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, "Rehber", true, true, self)
	self.m_Grid = GUIGridList:new(12, 44, 236, 424, self.m_Window)
	self.m_Grid:addColumn("Konu", 1)
	self.m_Title = GUILabel:new(268, 48, 476, 40, "", self.m_Window):setFont(VRPFont(44, Fonts.Baslik))
	self.m_Text = GUIScrollableText:new(268, 98, 476, 366, "", 24, self.m_Window)

	self.m_Items = {}
	local meslekBasladi = false
	for _, konu in ipairs(HelpGUI.konular()) do
		if konu.meslek and not meslekBasladi then
			meslekBasladi = true
			self.m_Grid:addItemNoClick("Meslekler")
		end
		local satir = self.m_Grid:addItem(konu.ad)
		satir.onLeftClick = function() self:goster(konu) end
		satir.m_Konu = konu
		self.m_Items[#self.m_Items + 1] = satir
	end
	self:openLexiconPage("baslangic")
end

function HelpGUI:goster(konu)
	self.m_Title:setText(konu.ad)
	self.m_Text:setText(konu.metin)
end

function HelpGUI:openLexiconPage(sayfa)
	for _, satir in ipairs(self.m_Items) do
		if satir.m_Konu.sayfa == sayfa then
			self.m_Grid:onInternalSelectItem(satir)
			self:goster(satir.m_Konu)
			return
		end
	end
end
