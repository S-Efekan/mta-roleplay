-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/MapEditor/MapEditorHelpGUI.lua
-- *  PURPOSE:     Map Editor Help GUI class
-- *
-- ****************************************************************************

MapEditorHelpGUI = inherit(GUIForm)
inherit(Singleton, MapEditorHelpGUI)

function MapEditorHelpGUI:constructor()
	GUIWindow.updateGrid()
	self.m_Width = grid("x", 20)
	self.m_Height = grid("y", 15)
	GUIForm.constructor(self, screenWidth/2-self.m_Width/2, screenHeight/2-self.m_Height/2, self.m_Width, self.m_Height, true)
	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, _"Harita düzenleyici kılavuzu", true, true, self)
	self.m_Scrollable = GUIGridScrollableArea:new(1, 1, 19, 14, 19, 40, true, false, self.m_Window)
    self.m_Scrollable:updateGrid()
	
	GUIGridLabel:new(1, 1, 19, 1, "Giriş", self.m_Scrollable):setHeader()
	GUIGridLabel:new(1, 2, 19, 9, [[Harita düzenleyici, haritayı canlı olarak değiştirmeye yarar. Standart haritadaki nesneleri kaldırabilir ve yeni nesneler ekleyebilirsin. Kodla eklenen nesneler (birlik üsleri, küçük süslemeler gibi) buradan değiştirilemez.

Amacı; şantiye, kaza ve yol kapatma gibi etkinlikleri oyun sırasında hazırlayabilmek ve yönetime harita üzerinde serbestlik tanımaktır.

Haritayı değiştirmek oyunu her zaman çok etkiler, bu yüzden düzenleyiciyi dikkatle kullan. 
Oyunda beklenmedik bir sonuca yol açabilecek bir şey kurmadan önce iki kez düşün ya da ekipteki diğer kişilerle konuş.]], self.m_Scrollable)
    

    GUIGridLabel:new(1, 12, 19, 1, "Haritaya başlama", self.m_Scrollable):setHeader()
	GUIGridLabel:new(1, 13, 19, 2, "Harita düzenlerken ekranın altında üç düğmeli bir pencere görürsün:", self.m_Scrollable)
    
    GUIGridLabel:new(1, 15, 1, 1, FontAwesomeSymbols.Plus, self.m_Scrollable):setFont(FontAwesome(30))
	GUIGridLabel:new(2, 15, 18, 1, "Yeni nesne oluşturmak için artı işareti", self.m_Scrollable):setHeader("sub")
	GUIGridLabel:new(1, 16, 19, 2, [[    Nesneleri isme veya kategoriye göre süzebileceğin bir pencere açılır. 
    Sonra nesneyi farenle yerleştirebilirsin.]], self.m_Scrollable)

    GUIGridLabel:new(1, 18, 1, 1, FontAwesomeSymbols.Erase, self.m_Scrollable):setFont(FontAwesome(30))
	GUIGridLabel:new(2, 18, 18, 1, "Standart harita nesnelerini kaldırmak için silgi", self.m_Scrollable):setHeader("sub")
	GUIGridLabel:new(1, 19, 19, 3, [[    Faren artık kaldırılabilecek standart nesneleri gösterir. Nesneye çift sol tıklarsan 
    nesne kırmızıya boyanır ve haritada bir işaret çıkar.
    Bazı nesneler kodla algılanamaz.
    Bu nesneler düzenleyiciyle kaldırılamaz.]], self.m_Scrollable)

    GUIGridLabel:new(1, 22, 1, 1, FontAwesomeSymbols.Edit, self.m_Scrollable):setFont(FontAwesome(30))
	GUIGridLabel:new(2, 22, 18, 1, "Harita seçmek ve yeni harita eklemek için düzenleme simgesi", self.m_Scrollable):setHeader("sub")
	GUIGridLabel:new(1, 23, 19, 7, [[    Soldaki liste oluşturulan haritaları ve durumlarını gösterir. 
    Sağdaki liste haritaya ait nesneleri gösterir. Çarpışması olmadığı için tıklayamadığın 
    bir nesneyi buradan bulup seçebilir ve düzenleyebilirsin. 
    Seçilen nesne eksen çizgileri, sınır çerçevesi ve harita işaretiyle belirtilir. 
    Kaldırılan standart nesneler de buradan geri getirilebilir; 
    bunlar da renk ve harita işaretiyle gösterilir.
    Üst düzey yetkililer bir haritayı kapatabilir. O zaman haritanın nesneleri kaybolur 
    ve kaldırılan standart nesneler harita yeniden açılana kadar geri gelir.]], self.m_Scrollable)

	
	GUIGridLabel:new(1, 31, 19, 1, "Diğer", self.m_Scrollable):setHeader()
	GUIGridLabel:new(1, 32, 19, 2, [[Yeni yerleştirilen bir nesneye çift tıklarsan ayrıntılı düzenleme penceresi açılır. Seçili nesne Delete tuşuyla silinir.
Nesneye sağ tıklarsan onu fareyle yeniden yerleştirebilirsin.]], self.m_Scrollable)

	
	GUIGridLabel:new(1, 35, 19, 1, "Harita düzenleyiciyi açma", self.m_Scrollable):setHeader()
	GUIGridLabel:new(1, 36, 19, 4, [[Harita düzenleyiciyi yalnızca adminler ve üstü açabilir. Ama ekipten başkalarını da davet edebilirler: yönetim penceresindeki "Düzenle" düğmesine sağ tıklayınca davet penceresi açılır. 
Üst düzey yetkililer "Şu anda düzenleyenler" düğmesiyle başkalarının düzenleyicisini kapatabilir.]], self.m_Scrollable)
end

function MapEditorHelpGUI:destructor()
	GUIForm.destructor(self)
end