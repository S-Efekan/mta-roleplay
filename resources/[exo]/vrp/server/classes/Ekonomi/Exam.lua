-- Çoktan seçmeli sınav. Sorular shared/constants/sinavlar.lua içinde; doğru şık istemciye gönderilmez.
-- Exam.start(player, "taksi", "Taksi sınavı", function(player, passed, correct) end)
Exam = {QUESTIONS = 5, REQUIRED = 4, RETRY = 10 * 60}

function Exam.start(player, bank, title, callback)
	player.m_ExamRetry = player.m_ExamRetry or {}
	local wait = (player.m_ExamRetry[bank] or 0) - getRealTime().timestamp
	if wait > 0 then
		player:sendWarning(("Sınava %d dakika sonra yeniden girebilirsin."):format(math.ceil(wait / 60)))
		return false
	end
	local pool = {}
	for i, question in ipairs(EXAMS[bank]) do pool[i] = question end
	local exam = {bank = bank, title = title, callback = callback, questions = {}, index = 1, correct = 0}
	for i = 1, math.min(Exam.QUESTIONS, #pool) do
		exam.questions[i] = table.remove(pool, math.random(#pool))
	end
	Exam.ask(player, exam)
	return true
end

function Exam.ask(player, exam)
	local question = exam.questions[exam.index]
	-- Doğru şık tabloda hep ilktir; her soruda karıştırılır.
	local order, rows = {}, {}
	for i = 2, #question do table.insert(order, math.random(#order + 1), i) end
	for i, answer in ipairs(order) do rows[i] = {id = i, ad = question[answer]} end
	ScreenManager:getSingleton():open(player, "liste", {ad = "sinav", yer = "orta", baslik = question[1],
		alt = ("%s, soru %d/%d"):format(exam.title, exam.index, #exam.questions), satirlar = rows, tuslar = {{k = "Enter", e = "Cevapla", is = "cevap"}}},
		function(player, action, data)
			local answer = order[tonumber(data.id)]
			if action ~= "cevap" or not answer then return end
			if answer == 2 then exam.correct = exam.correct + 1 end
			exam.index = exam.index + 1
			if exam.questions[exam.index] then
				Exam.ask(player, exam)
			else
				ScreenManager:getSingleton():close(player, "sinav")
				Exam.finish(player, exam)
			end
		end)
end

function Exam.finish(player, exam)
	local passed = exam.correct >= math.min(Exam.REQUIRED, #exam.questions)
	if not passed then
		player.m_ExamRetry[exam.bank] = getRealTime().timestamp + Exam.RETRY
		player:sendError(("%d doğru yaptın, %d gerekiyordu. 10 dakika sonra yeniden dene."):format(exam.correct, Exam.REQUIRED))
	end
	exam.callback(player, passed, exam.correct)
end
