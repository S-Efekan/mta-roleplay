-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Jobs/JobServiceTechnicianTask.lua
-- *  PURPOSE:     Job service technician task question class
-- *
-- ****************************************************************************
JobServiceTechnicianTaskQuestion = inherit(JobServiceTechnicianTask)

function JobServiceTechnicianTaskQuestion:start(player)

    player:triggerEvent("openServiceTechnicianQuestionGraphicUserInterface", self:getQuestionSet(3)) -- by Shape alias Gibaex mit freundlichen Grüßen

end

function JobServiceTechnicianTaskQuestion:getQuestionSet(numQuestions)
	return Randomizer:getRandomOf(numQuestions, JobServiceTechnicianTaskQuestion.Questions)
end



addEvent("serviceTechnicianQuestionsRetrieve", true)
addEventHandler("serviceTechnicianQuestionsRetrieve", root,
    function(results)

    end
)

JobServiceTechnicianTaskQuestion.Questions = {
    {
        [[Şu yapılandırma verilmiş: 192.168.2.1, 192.168.2.127 ve 192.168.2.254 IP'li, ön ek uzunluğu 24 olan 3 istemci.
        Varsayılan ağ geçidinin IP'si 192.168.1.1. İstemciler internete bağlanamıyor. Sorun nedir?]],
        "Varsayılan ağ geçidi, 3 istemciden farklı bir alt ağda",
        "Varsayılan ağ geçidinin IP adresi 192.168.1.255 yapılmalı",
        "Ağda RIP yönlendirme protokolü etkin değil",
        "WLAN kablosu kopmuş" -- by jusi
    },
    {
        [[Bir Windows bilgisayar düzgün çalışmıyor. Deneyimsiz kullanıcıya ilk olarak ne önermelisin?]],
        "Bilgisayarı yeniden başlat",
        "Kayıt dosyalarında hata aramak",
        "SPF algoritmasını yeniden ayarla",
        "Microsoft Linux'u yeniden derle"
    },
    {
        [[Müşteri, Windows komut satırında "D" sürücüsüne geçme komutunu öğrenmek istiyor.]],
        "D:",
        "cd D:",
        "D",
        "cd D"
    }
}
for index in ipairs(JobServiceTechnicianTaskQuestion.Questions) do
	JobServiceTechnicianTaskQuestion.Questions[index][6] = index
end
