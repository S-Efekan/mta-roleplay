-- 10. seviye işletmeleri. Meslek başına ad JOBS[...].master içindedir; oyuncu başına tek işletme.
MASTER_PRICE = 80000
MASTER_WORKERS = 5
MASTER_SHARE = 0.10				-- çalışanın işinden işletme kasasına (çalışandan kesilmez)
MASTER_WORKER_BONUS = 0.05		-- çalışanın iş başına ek kazancı
MASTER_IDLE_DAYS = 14
MASTER_CONTRACT_TARGET = 8000	-- günlük sözleşme: ekibin bir günde kazanması gereken tutar
MASTER_CONTRACT_REWARD = 1600
MASTER_CONTRACTS = {
	taksi = "Havalimanı servisi", pizza = "Ofis siparişleri", balikci = "Lokantalara balık", ciftci = "Hal için hasat", kamyoncu = "Uzun dönem taşıma",
	emlakci = "Site satışı", tuccar = "Limandaki toplu mal", avci = "Lokantalarla et sözleşmesi", madenci = "Çimento fabrikası", oduncu = "İnşaat malzemesi siparişi",
}
MASTER_IMPORT_AMOUNT, MASTER_IMPORT_FACTOR = 100, 0.7	-- ithalat deposu: günde bir parti, taban fiyatın bu katı
