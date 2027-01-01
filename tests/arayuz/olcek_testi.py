# Arayüz büyüklüğü: pencerenin ekrandaki yeri ile fare yerinin birbirini tutup tutmadığı (CacheArea.ekranYeri / fare)
# python3 tests/arayuz/olcek_testi.py
import os
from lupa.lua51 import LuaRuntime
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../resources/[exo]/vrp/client/classes/GUI/')
lua = LuaRuntime(unpack_returned_tuples=True)
lua.execute('screenWidth, screenHeight = 1280, 720; DxElement = {}; function inherit() return {} end')
lua.execute(open(K + 'CacheArea.lua', encoding='utf-8').read())
lua.execute('''
local function yakin(a, b, m) assert(math.abs(a - b) < 0.01, m .. ": " .. a .. " / " .. b) end
for _, o in ipairs({0.7, 1, 1.15, 1.3}) do
	CacheArea.Olcek = o
	for _, k in ipairs({{10, 10, 300, 600}, {340, 110, 600, 500}, {970, 410, 300, 300}, {40, 60, 1200, 300}, {0, 0, 1280, 720}}) do
		local p = {m_AbsoluteX = k[1], m_AbsoluteY = k[2], m_Width = k[3], m_Height = k[4], m_Olceklenir = true, m_CachingEnabled = true}
		p.ekranYeri = CacheArea.ekranYeri
		local s, x, y = p:ekranYeri()
		assert(x >= -0.01 and y >= -0.01 and x + k[3] * s <= 1280.01 and y + k[4] * s <= 720.01, "ekrandan taşıyor")
		if k[3] == 1280 then assert(s == 1, "tam ekran pencere ölçeklendi") end
		if k[3] == 600 then yakin(x + 300 * s, 640, "ortadaki pencere ortada kalmadı") end
		-- Çizilen pencerenin dörtte birine tıklamak, pencerenin kendi dörtte birine denk gelir
		local fx, fy = CacheArea.fare({m_CacheArea = p}, x + k[3] * s / 4, y + k[4] * s / 4)
		yakin(fx, k[1] + k[3] / 4, "fare x") yakin(fy, k[2] + k[4] / 4, "fare y")
	end
end
''')
print('tamam, büyütülen pencerelerde fare ve yer tutuyor')
