-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/Events/Easter/Easter.lua
-- *  PURPOSE:     Easter class
-- *
-- ****************************************************************************

Easter = inherit(Singleton)

Easter.HidingRabbitPositions = {
    {2081.79, 1902.12, 14.85, 280},         --The Visage (M)
    {-1846.37, -1712.12, 41.11, 345},       --Whetstone (M)
    {-2706.46, 1930.05, 3.22, 142},         --Gant Bridge (M)
    {1530.45, 1937.2, 10.82, 180},          --Redsands West (D)
    {-154.94, -256.56, 3.91, 180},          --Fleischberg (M)
    {-2177.318, 712.2, 53.89, 180},         --Chinatown SF (M)
    {1635.26, 10.68, 9.24, 160},            --Redcounty Bridge (M)
    {-2510, -686.774, 139.32, 90},          --Missionary Hill (D)
    {-2475.60, 1553.74, 33.23, 180},        --SF Bay Boat (M)
    {249.32, -1465.10, 38.40, 275},         --LS Billboard (M)
    {2542.94, 1028.45, 10.82, 180},         --Come-A-Lot (M)
    {1297.765, 2605.634, 10.82, 0},         --Prickle Pine (D)
    {-1675.48, 1008.66, 7.92, 270},         --SF Labyrinth (SD)
    {679.17, -2621.65, 2.70, 90},           --Fisher Island (M)
    {-1528.61, 2656.57, 56.28, 90},         --El Quebrados (M)
}
Easter.RabbitHints = {
    {"Tanışalım, ben Paskalya tavşanı. Senden bir ricada bulunabilir miyim?", "15 küçük yardımcım henüz geri dönmedi...", "Yardımcılarımdan birini kuzeydeki macera şehrinin tam ortasına göndermiştim.", "Onu arar mısın? Yoksa üşütecek...", "Yardımcılarım biraz da miyoptur.", "Onu bulursan lütfen tam önünde dur, yoksa seni göremez."},
    {"Merhaba, ilkini buldun mu bile?", "Sıradaki ne yazık ki San Fierro yolunda, şu dağın yakınında kayboldu...", "Tüyleri tozdan simsiyah olmuştu. Acaba nerede kaldı?"},
    {"Aa, yine geldin.", "Kötü haber. Bir yardımcım kuzeybatıdaki küçük kasabaya gidecekti...", "Şimdi ufaklık mahsur kaldı, o dev yapıdan inemiyor.", "Onu bir an önce bulabilir misin? Lütfen lütfen lütfen."},
    {"Döndün mü? Harika, bir saniye, neredeydi bu...", "Hah, sıradaki yardımcım ilkinin yakınında. Hani kuzeydeki şehirde.", "Havalimanının kuzeyinde gangsterlerden kaçıp saklanmış.", "Yardımcım kesin korkuyordur, lütfen acele et!"},
    {"Selam selam.", "Bu küçük yardımcı aslında perhizdeydi.", "Onu keyifle birkaç kutu bira içerken yakaladım!", "Şimdi utancından saklanmış olmalı, bira da epey pahalıydı.", "Nerede olabileceğine dair bir fikrin var mı?"},
    {"Yine merhaba, bu sefer iş zor.", "San Fierro'daki yardımcımın nerede kaldığını hiç bilmiyorum.", "Ama oraya yakın bir yerde yabancı kökenli, kültürü zengin insanların yaşadığını biliyorum.", "Bu ipucu belki işine yarar?"},
    {"*burnunu çekiyor* Ah, sen misin.", "Bir yardımcımın hâlâ Los Santos'un kuzeyinde olduğunu tamamen unutmuşum.", "Yakınında otoyol var, yanında da eski bir çetenin ünlü yarışı yapılmış...", "Acaba neresi olabilir?"},
    {"İyi günler! Seni göreceğimi umuyordum.", "San Fierro'nun güneyinde bir yardımcım yine yolunu kaybetti.", "Biraz yüksek bir yerdeymiş, orada telefon epey iyi çekiyormuş.", "Bu sana bir şey hatırlatıyor mu?"},
    {"Ahoy, seni burada görmek ne güzel!", "Seni küçük yaramaz... Bir yardımcım az önce bana özçekimini gönderdi.", "Nerede olduğunu bilmiyorum ama arkasında büyük camların önünde bir sürü elektronik alet var.", "Camdan da... büyük, renkli metal kutular mı görünüyor?", "Lütfen bir bakıver."},
    {"Selamlar.", "Dün akşam yardımcımı görmüştüm ama gerisini hatırlamıyorum.", "Ama bu şehirdeydi, bir de yanıklarla ilgili bir reklam gördüğümü hatırlıyorum...", "Tuhaf, hafızama kazınmış olmalı.", "Neyse. Yola çıkabilir misin lütfen?"},
    {"İşte yine geldin!", "Bu sefer kesin bilgim yok ama yardımcım kısa süre önce tatildeydi.", "Las Venturas'ta bir otelde kalmış, sonra da salaş bir striptiz kulübüne düşmüş...", "Lütfen ben terapiye gitmek zorunda kalmadan onu geri getir, olur mu?"},
    {"Selam. Yeni bir tur daha!", "Galiba yardımcılarımdan biri işten kaytarmaya çalışıyor.", "O da kuzeydeki macera şehrinde oturuyor, sakin bir semt. Düzenli gelen lastik seslerini saymazsak.", "Onu harekete geçirebilirsin, değil mi?"},
    {"Selam, hoş geldin.", "Eyvah, yolunu kaybetmesi bu sefer belki de benim suçum.", "Sakladığım Paskalya yumurtalarını bulsun diye yardımcımı San Fierro'daki bir labirente gönderdim...", "Onu oradan çıkarır mısın lütfen?"},
    {"Selam ve günaydın!", "Ah, bu biraz zor olabilir.", "Yardımcılarımdan biri telsizle aradı, balık tutarken teknesi bozulmuş ve burada mahsur kalmış.", "Ona yardım edersen harika olur."},
    {"Güzel bir gün dilerim.", "Oh, neredeyse tüm yardımcılarım döndü, yalnızca biri eksik.", "Ammunation'dan silah topladıktan sonra geniş Bone County'de bir köye sığınmış.", "Lütfen aklını başına getir, sonra geri dön, olur mu?"},
}
addRemoteEvents{"Easter:loadHidingRabbit"}

function Easter:constructor()
    RabbitManager:new()

    self.m_Blip = Blip:new("BunnyHead.png", 1477.5, -1663, 200, {177, 162, 133})
    self.m_Blip:setDisplayText("Paskalya tavşanı")

    self.m_Rabbit = createPed(304, 1480.62, -1673.24, 14.05, 180)
    RabbitManager:getSingleton():setPedRabbit(self.m_Rabbit)
    RabbitManager:getSingleton():setPedIdleStance(self.m_Rabbit)
    RabbitManager:getSingleton():addPedEggBasket(self.m_Rabbit)

    self.m_Marker = createMarker(1480.53, -1675.5, 13.1, "cylinder", 1, 255, 255, 255, 255)
    triggerEvent("elementInfoCreate", localPlayer, self.m_Marker, "Paskalya tavşanı", 1, "Egg", true)
    addEventHandler("onClientMarkerHit", self.m_Marker, bind(self.onClientMarkerHit, self))

    self.m_HidingRabbits = {}
    addEventHandler("Easter:loadHidingRabbit", root, bind(self.loadHidingRabbit, self))
    triggerServerEvent("Easter:requestHidingRabbits", localPlayer) 

    for index, object in pairs(getElementsByType("object")) do
        if object:getModel() == 3095 then
            local x, y, z = getElementPosition(object)
            if getDistanceBetweenPoints3D(x, y, z, -1677, 1006, 5) < 100 then
                FileTextureReplacer:new(object, "files/images/Textures/JetdoorMetal.png", "sam_camo", {}, true, true)
            end
        end
    end
end

function Easter:loadHidingRabbit(rabbitsFound)
    local rabbit = rabbitsFound+1
    if rabbit <= #Easter.HidingRabbitPositions then
        self.m_HidingRabbitId = rabbit
        self.m_HidingRabbit = createPed(304, unpack(Easter.HidingRabbitPositions[rabbit]))
        RabbitManager:getSingleton():setPedRabbit(self.m_HidingRabbit)
        RabbitManager:getSingleton():setPedIdleStance(self.m_HidingRabbit)
        RabbitManager:getSingleton():addPedEggBasket(self.m_HidingRabbit)
        self.m_HidingRabbit.colshape = createColSphere(self.m_HidingRabbit.position + self.m_HidingRabbit.matrix.forward*2, 1)
        addEventHandler("onClientColShapeHit", self.m_HidingRabbit.colshape, 
            function(hitElement, matchingDim)
                if matchingDim then
                    if hitElement == localPlayer then
                        DialogGUI:new(bind(self.onHidingRabbitFound, self),
                            "Beni buldun, teşekkürler!",
                            "Şimdi Pershing Meydanı'na dönüyorum!"
                        )
                    end
                end
            end
        )
    end
end

function Easter:destroyHidingRabbit()
    RabbitManager:getSingleton():removePedIdleStance(self.m_HidingRabbit)
    RabbitManager:getSingleton():removePedEggBasket(self.m_HidingRabbit)
    self.m_HidingRabbit.colshape:destroy()
    self.m_HidingRabbit:destroy()
    self.m_HidingRabbit = nil
    self.m_HidingRabbitId = nil
end

function Easter:onClientMarkerHit(hitElement, matchingDim)
    if matchingDim then
        if hitElement == localPlayer then
            if self.m_HidingRabbitId then
                DialogGUI:new(false,
                    unpack(Easter.RabbitHints[self.m_HidingRabbitId])
                )
            else
                DialogGUI:new(false,
                    "Yardımın için çok çok teşekkürler!"
                )
            end
        end
    end
end

function Easter:onHidingRabbitFound()
    fadeCamera(false, 0.001)
    setTimer(
        function()
            triggerServerEvent("Easter:onHidingRabbitFound", localPlayer, self.m_HidingRabbitId)
            self:destroyHidingRabbit()
            triggerServerEvent("Easter:requestHidingRabbits", localPlayer) 
            fadeCamera(true)
        end
    , 500, 1)
end

function Easter.updateTextures() 
	Easter.Textures = {}
	function Easter.updateTexture(texname, file, object)
		if not Easter.Textures[file] then
			Easter.Textures[file] = {}
			Easter.Textures[file].shader = dxCreateShader("files/shader/texreplace.fx")
			Easter.Textures[file].tex = dxCreateTexture(file)
			dxSetShaderValue(Easter.Textures[file].shader, "gTexture", Easter.Textures[file].tex)
		end

		engineApplyShaderToWorldTexture(Easter.Textures[file].shader, texname, object)
	end

	for index, object in pairs(getElementsByType("object")) do
		if object:getModel() == 2347 and getElementData(object, "EasterSlotmachine") then
			Easter.updateTexture("cj_wheel_69256", "files/images/Events/Easter/slot_1.png", object) -- 69
			Easter.updateTexture("cj_wheel_B1256", "files/images/Events/Easter/slot_2.png", object) -- Gold 1
			Easter.updateTexture("cj_wheel_B2256", "files/images/Events/Easter/slot_7.png", object) -- Gold 2
			Easter.updateTexture("cj_wheel_Bell256", "files/images/Events/Easter/slot_4.png", object) -- Glocke
			Easter.updateTexture("cj_wheel_Cherry256", "files/images/Events/Easter/slot_5.png", object) -- Kirsche
			Easter.updateTexture("cj_wheel_Grape256", "files/images/Events/Easter/slot_6.png", object) -- Traube
		elseif object:getModel() == 2325 and object:getData("Easter") then
			Easter.updateTexture("slot5_ind", "files/images/Events/Easter/slotmachine"..math.random(1,2)..".jpg", object)
		end
	end
end