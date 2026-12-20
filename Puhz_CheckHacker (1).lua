-- Puhz Menu - ALL IN ONE (chay tren executor)
-- Tab: Check Hacker | Anti Cheat | Visual | Teleport | Runner | Settings
-- Chuc nang dang BAT tu dong nam o cuoi moi tab. Anti-cheat co the bao nham: chi la heuristic phia client.
--==================== CONFIG ====================
local TITLE     = "Puhz"
local ICON_ID   = "rbxassetid://0"
local ICON_SIZE = 56
local PANEL_W, PANEL_H = 560, 330
local LOAD_TIME = 3
local ACCENT = Color3.fromRGB(130, 150, 255) -- mau nhan (doi mau o day)
local HOLD_TIME = 0.5  -- phai giu bao lau (giay) moi keo duoc menu / nut tron
local MOVE_SLOP = 10   -- vuot qua so pixel nay truoc khi du HOLD_TIME = huy (khong keo)
-- Bieu tuong (emoji) cua tung chuc nang tren nut nhanh. Doi hinh o day; chuc nang khong co trong bang se dung hinh mac dinh.
local QUICK_ICONS = {
	["Fly"] = "🚀", ["Noclip"] = "👻", ["Speed"] = "⚡", ["Jump Power"] = "🦘",
	["Infinite Jump"] = "🐇", ["Auto Check"] = "🕵", ["Anti Fling"] = "🛡", ["Anti Void"] = "🕳", ["Anti Invisible"] = "👁", ["Wall Walk"] = "🧗", ["Anti Fling"] = "🛡", ["Anti AFK"] = "💤", ["Fullbright"] = "💡",
}
local QUICK_ICON_DEFAULT = "🔘"

local TABS = { "Check Hacker", "Anti Cheat", "Visual", "Teleport", "Runner", "Settings" }

local ITEMS = {
	-- { "VIP", 123456789 },
}
--================================================

local ok, err = pcall(function()
	local Players = game:GetService("Players")
	local UIS = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local MarketplaceService = game:GetService("MarketplaceService")
	local player = Players.LocalPlayer
	local camera = workspace.CurrentCamera or workspace:WaitForChild("Camera")
	local wait_ = (task and task.wait) or wait
	local spawn_ = (task and task.spawn) or spawn
	local delay_ = (task and task.delay) or delay

	-- panel tu thu nho cho vua man hinh dien thoai
	do
		local vp = camera.ViewportSize
		PANEL_W = math.clamp(vp.X - 24, 380, PANEL_W)
		PANEL_H = math.clamp(vp.Y - 24, 260, PANEL_H)
	end

	local HAS_IMAGE = ICON_ID ~= "" and ICON_ID ~= "rbxassetid://0"
	local GRAY = Color3.fromRGB(110, 110, 118)
	local DARKGRAY = Color3.fromRGB(70, 70, 76)
	local TEXT = Color3.fromRGB(235, 235, 240)
	local WHITE = Color3.new(1, 1, 1)

	local function tween(obj, props, t, style, dir)
		local tw = TweenService:Create(obj, TweenInfo.new(t or 0.15, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
		tw:Play()
		return tw
	end

	local function getParent()
		if gethui then
			local s, r = pcall(gethui)
			if s and r then return r end
		end
		local s, core = pcall(function() return game:GetService("CoreGui") end)
		if s and core then
			local t = Instance.new("ScreenGui")
			local s2 = pcall(function() t.Parent = core end)
			t:Destroy()
			if s2 then return core end
		end
		return player:WaitForChild("PlayerGui")
	end

	local parent = getParent()
	local old = parent:FindFirstChild("PuhzCheckHacker")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "PuhzCheckHacker"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 999
	gui.Parent = parent

	local function corner(obj, r)
		local c = Instance.new("UICorner")
		c.CornerRadius = r or UDim.new(0, 8)
		c.Parent = obj
		return c
	end

	local function stroke(obj, color, th)
		local s = Instance.new("UIStroke")
		s.Color = color
		s.Thickness = th
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = obj
		return s
	end

	local function newScale(obj, v)
		local s = Instance.new("UIScale")
		s.Scale = v or 1
		s.Parent = obj
		return s
	end

	-- hieu ung nut: hover sang + vien mau nhan, bam thi lun xuong
	local function fx(btn, st)
		local base = btn.BackgroundColor3
		local hover = base:Lerp(WHITE, 0.08)
		local stBase = st and st.Color
		local sc = newScale(btn, 1)
		btn.MouseEnter:Connect(function()
			tween(btn, { BackgroundColor3 = hover }, 0.12)
			if st then tween(st, { Color = ACCENT }, 0.12) end
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, { BackgroundColor3 = base }, 0.15)
			if st then tween(st, { Color = stBase }, 0.15) end
			tween(sc, { Scale = 1 }, 0.1)
		end)
		btn.MouseButton1Down:Connect(function() tween(sc, { Scale = 0.95 }, 0.07) end)
		btn.MouseButton1Up:Connect(function()
			tween(sc, { Scale = 1 }, 0.18, Enum.EasingStyle.Back)
		end)
	end

	--==================== NGON NGU (mac dinh English, tu luu lua chon) ====================
	-- Moi chu trong menu la 1 "khoa" tieng Anh; tr(khoa) tra ve ban dich theo ngon ngu dang chon.
	-- Doi ngon ngu: moi chu da dang ky (reg) se duoc cap nhat ngay, khong can mo lai menu.
	local LANG_FILE = "PuhzMenu_lang.txt"
	local LANGS = {
		{ code = "en", name = "English" },
		{ code = "vi", name = "Tiếng Việt" },
		{ code = "es", name = "Español" },
		{ code = "pt", name = "Português" },
		{ code = "id", name = "Bahasa Indonesia" },
	}
	local T = {
		vi = {
			["Combat"] = "Chiến Đấu",
			["Aimbot"] = "Aimbot",
			["Aim Settings"] = "Cài Đặt Aimbot",
			["Quick Buttons"] = "Nút Nhanh",
			["Quick Button"] = "Nút Nhanh",
			["Quick Button Size"] = "Kích Thước Nút Nhanh",
			["Clear All"] = "Xóa Tất Cả",
			["ESP"] = "ESP",
			["Player"] = "Người Chơi",
			["Auto Tele"] = "Tự Dịch Chuyển",
			["Server"] = "Máy Chủ",
			["Fix Lag"] = "Giảm Lag",
			["Settings"] = "Cài Đặt",
			["Flight"] = "Bay",
			["Protection"] = "Bảo Vệ",
			["Movement"] = "Di Chuyển",
			["Camera & Misc"] = "Camera & Khác",
			["Graphics"] = "Đồ Họa",
			["Lighting"] = "Ánh Sáng",
			["Auto Hop"] = "Tự Đổi Server",
			["Hitbox"] = "Hitbox",
			["ESP Options"] = "Tùy Chọn ESP",
			["Auto Teleport"] = "Tự Động Dịch Chuyển",
			["Position"] = "Vị Trí",
			["Language"] = "Ngôn Ngữ",
			["Game Pass"] = "Game Pass",
			["Pet"] = "Thú Cưng",
			["Dragon ESP"] = "ESP Rồng",
			["Dragon Pet"] = "Thú Cưng Rồng",
			["Box ESP"] = "ESP Khung",
			["Fly"] = "Bay",
			["Fly Speed"] = "Tốc Độ Bay",
			["Anti Fling"] = "Chống Văng",
			["Speed"] = "Tốc Độ Chạy",
			["Walk Speed"] = "Tốc Độ Đi",
			["Jump Power"] = "Lực Nhảy",
			["Infinite Jump"] = "Nhảy Vô Hạn",
			["Noclip"] = "Xuyên Tường",
			["Gravity"] = "Trọng Lực",
			["Camera FOV"] = "FOV Camera",
			["Anti AFK"] = "Chống AFK",
			["Disable Shadows"] = "Tắt Bóng Đổ",
			["Low Graphics"] = "Đồ Họa Thấp",
			["Fullbright"] = "Sáng Toàn Map",
			["Hop Server"] = "Đổi Server",
			["Hop Low Server"] = "Đổi Server Ít Người",
			["Hop Full Server"] = "Đổi Server Đông Người",
			["Rejoin Server"] = "Vào Lại Server",
			["Copy Job ID"] = "Sao Chép Job ID",
			["Auto Hop Delay (s)"] = "Thời Gian Tự Đổi (giây)",
			["Hitbox Size"] = "Kích Thước Hitbox",
			["Team Check"] = "Bỏ Qua Đồng Đội",
			["Wall Check"] = "Kiểm Tra Vật Cản",
			["Show FOV Circle"] = "Hiện Vòng FOV",
			["FOV Size"] = "Kích Thước FOV",
			["Smoothness"] = "Độ Mượt",
			["Aim Part"] = "Bộ Phận Ngắm",
			["Head"] = "Đầu",
			["Torso"] = "Thân",
			["Random"] = "Ngẫu Nhiên",
			["Target"] = "Mục Tiêu",
			["Closest"] = "Gần Nhất",
			["Lowest HP"] = "Máu Thấp Nhất",
			["Closest to Crosshair"] = "Gần Tâm Ngắm",
			["Aim Mode"] = "Chế Độ Ngắm",
			["Auto"] = "Tự Động",
			["Hold"] = "Giữ",
			["Name ESP"] = "ESP Tên",
			["Health ESP"] = "ESP Máu",
			["Distance ESP"] = "ESP Khoảng Cách",
			["Tracer"] = "Đường Kẻ",
			["Chams"] = "Chams",
			["Team Color"] = "Màu Đội",
			["ESP Color"] = "Màu ESP",
			["White"] = "Trắng",
			["Red"] = "Đỏ",
			["Green"] = "Xanh Lá",
			["Blue"] = "Xanh Dương",
			["Rainbow"] = "Cầu Vồng",
			["Loop Tele"] = "Lặp Dịch Chuyển",
			["Tele Delay (s)"] = "Độ Trễ Dịch Chuyển (giây)",
			["Nearest"] = "Gần Nhất",
			["Selected"] = "Đã Chọn",
			["Tele to Player"] = "Dịch Chuyển Tới Người Chơi",
			["Tele to Spawn"] = "Dịch Chuyển Về Điểm Hồi Sinh",
			["Save Position"] = "Lưu Vị Trí",
			["Tele to Saved"] = "Dịch Chuyển Tới Vị Trí Đã Lưu",
			["Searching servers..."] = "Đang tìm server...",
			["No server found"] = "Không tìm thấy server",
			["Teleporting..."] = "Đang chuyển server...",
			["Copied!"] = "Đã sao chép!",
			["Not supported"] = "Không hỗ trợ",
			["ON"] = "BẬT",
			["OFF"] = "TẮT",
			["Delete menu?"] = "Xóa menu?",
			["Delete"] = "Xóa",
			["Cancel"] = "Hủy",
			["Loading..."] = "Đang tải...",
			["Done!"] = "Xong!",
			["UP"] = "LÊN",
			["DOWN"] = "XUỐNG",
			["Auto Clicker"] = "Tự Động Click",
			["Touch Teleport"] = "Dịch Chuyển Chạm Đúp",
			["Custom Targets"] = "Mục Tiêu Tùy Chọn",
			["Custom Teamers"] = "Đồng Đội Tùy Chọn",
			["Targeting"] = "Chọn Mục Tiêu",
			["Utility"] = "Tiện Ích",
			["Skeleton ESP"] = "ESP Khung Xương",
			["Bhop"] = "Nhảy Liên Tục",
			["CFrame Speed"] = "Tốc Độ CFrame",
			["Wall Climb"] = "Leo Tường",
			["Hide Other Players"] = "Ẩn Người Chơi Khác",
			["Extra Movement"] = "Di Chuyển Thêm",
			["FPS Booster"] = "Tăng FPS",
			["Performance"] = "Hiệu Năng",
		},
		es = {
			["Combat"] = "Combate",
			["Aimbot"] = "Aimbot",
			["Aim Settings"] = "Ajustes de Aimbot",
			["Quick Buttons"] = "Botones Rápidos",
			["Quick Button"] = "Botón Rápido",
			["Quick Button Size"] = "Tamaño de Botón Rápido",
			["Clear All"] = "Quitar Todos",
			["ESP"] = "ESP",
			["Player"] = "Jugador",
			["Auto Tele"] = "Tele Auto",
			["Server"] = "Servidor",
			["Fix Lag"] = "Reducir Lag",
			["Settings"] = "Ajustes",
			["Flight"] = "Vuelo",
			["Protection"] = "Protección",
			["Movement"] = "Movimiento",
			["Camera & Misc"] = "Cámara y Otros",
			["Graphics"] = "Gráficos",
			["Lighting"] = "Iluminación",
			["Auto Hop"] = "Auto Cambio",
			["Hitbox"] = "Hitbox",
			["ESP Options"] = "Opciones de ESP",
			["Auto Teleport"] = "Teletransporte Automático",
			["Position"] = "Posición",
			["Language"] = "Idioma",
			["Game Pass"] = "Game Pass",
			["Pet"] = "Mascota",
			["Dragon ESP"] = "ESP Dragón",
			["Dragon Pet"] = "Mascota Dragón",
			["Box ESP"] = "ESP Caja",
			["Fly"] = "Volar",
			["Fly Speed"] = "Velocidad de Vuelo",
			["Anti Fling"] = "Anti Lanzamiento",
			["Speed"] = "Velocidad",
			["Walk Speed"] = "Velocidad al Caminar",
			["Jump Power"] = "Fuerza de Salto",
			["Infinite Jump"] = "Salto Infinito",
			["Noclip"] = "Atravesar Paredes",
			["Gravity"] = "Gravedad",
			["Camera FOV"] = "FOV de Cámara",
			["Anti AFK"] = "Anti AFK",
			["Disable Shadows"] = "Desactivar Sombras",
			["Low Graphics"] = "Gráficos Bajos",
			["Fullbright"] = "Brillo Total",
			["Hop Server"] = "Cambiar Servidor",
			["Hop Low Server"] = "Servidor Vacío",
			["Hop Full Server"] = "Servidor Lleno",
			["Rejoin Server"] = "Reingresar",
			["Copy Job ID"] = "Copiar Job ID",
			["Auto Hop Delay (s)"] = "Retraso Auto Cambio (s)",
			["Hitbox Size"] = "Tamaño de Hitbox",
			["Team Check"] = "Ignorar Equipo",
			["Wall Check"] = "Verificar Paredes",
			["Show FOV Circle"] = "Mostrar Círculo FOV",
			["FOV Size"] = "Tamaño de FOV",
			["Smoothness"] = "Suavidad",
			["Aim Part"] = "Parte de Apuntado",
			["Head"] = "Cabeza",
			["Torso"] = "Torso",
			["Random"] = "Aleatorio",
			["Target"] = "Objetivo",
			["Closest"] = "Más Cercano",
			["Lowest HP"] = "Menor Vida",
			["Closest to Crosshair"] = "Cerca de la Mira",
			["Aim Mode"] = "Modo de Apuntado",
			["Auto"] = "Automático",
			["Hold"] = "Mantener",
			["Name ESP"] = "ESP Nombre",
			["Health ESP"] = "ESP Vida",
			["Distance ESP"] = "ESP Distancia",
			["Tracer"] = "Trazador",
			["Chams"] = "Chams",
			["Team Color"] = "Color de Equipo",
			["ESP Color"] = "Color ESP",
			["White"] = "Blanco",
			["Red"] = "Rojo",
			["Green"] = "Verde",
			["Blue"] = "Azul",
			["Rainbow"] = "Arcoíris",
			["Loop Tele"] = "Tele en Bucle",
			["Tele Delay (s)"] = "Retraso de Tele (s)",
			["Nearest"] = "Más Cercano",
			["Selected"] = "Seleccionado",
			["Tele to Player"] = "Ir al Jugador",
			["Tele to Spawn"] = "Ir al Spawn",
			["Save Position"] = "Guardar Posición",
			["Tele to Saved"] = "Ir a la Posición Guardada",
			["Searching servers..."] = "Buscando servidores...",
			["No server found"] = "No se encontró servidor",
			["Teleporting..."] = "Cambiando de servidor...",
			["Copied!"] = "¡Copiado!",
			["Not supported"] = "No compatible",
			["ON"] = "ACTIVADO",
			["OFF"] = "DESACTIVADO",
			["Delete menu?"] = "¿Eliminar menú?",
			["Delete"] = "Eliminar",
			["Cancel"] = "Cancelar",
			["Loading..."] = "Cargando...",
			["Done!"] = "¡Listo!",
			["UP"] = "SUBIR",
			["DOWN"] = "BAJAR",
		},
		pt = {
			["Combat"] = "Combate",
			["Aimbot"] = "Aimbot",
			["Aim Settings"] = "Configurações do Aimbot",
			["Quick Buttons"] = "Botões Rápidos",
			["Quick Button"] = "Botão Rápido",
			["Quick Button Size"] = "Tamanho do Botão Rápido",
			["Clear All"] = "Remover Todos",
			["ESP"] = "ESP",
			["Player"] = "Jogador",
			["Auto Tele"] = "Tele Auto",
			["Server"] = "Servidor",
			["Fix Lag"] = "Reduzir Lag",
			["Settings"] = "Configurações",
			["Flight"] = "Voo",
			["Protection"] = "Proteção",
			["Movement"] = "Movimento",
			["Camera & Misc"] = "Câmera e Outros",
			["Graphics"] = "Gráficos",
			["Lighting"] = "Iluminação",
			["Auto Hop"] = "Auto Troca",
			["Hitbox"] = "Hitbox",
			["ESP Options"] = "Opções de ESP",
			["Auto Teleport"] = "Teletransporte Automático",
			["Position"] = "Posição",
			["Language"] = "Idioma",
			["Game Pass"] = "Game Pass",
			["Pet"] = "Mascote",
			["Dragon ESP"] = "ESP Dragão",
			["Dragon Pet"] = "Mascote Dragão",
			["Box ESP"] = "ESP Caixa",
			["Fly"] = "Voar",
			["Fly Speed"] = "Velocidade de Voo",
			["Anti Fling"] = "Anti Arremesso",
			["Speed"] = "Velocidade",
			["Walk Speed"] = "Velocidade de Caminhada",
			["Jump Power"] = "Força de Pulo",
			["Infinite Jump"] = "Pulo Infinito",
			["Noclip"] = "Atravessar Paredes",
			["Gravity"] = "Gravidade",
			["Camera FOV"] = "FOV da Câmera",
			["Anti AFK"] = "Anti AFK",
			["Disable Shadows"] = "Desativar Sombras",
			["Low Graphics"] = "Gráficos Baixos",
			["Fullbright"] = "Brilho Total",
			["Hop Server"] = "Trocar Servidor",
			["Hop Low Server"] = "Servidor Vazio",
			["Hop Full Server"] = "Servidor Cheio",
			["Rejoin Server"] = "Reentrar",
			["Copy Job ID"] = "Copiar Job ID",
			["Auto Hop Delay (s)"] = "Atraso Auto Troca (s)",
			["Hitbox Size"] = "Tamanho da Hitbox",
			["Team Check"] = "Ignorar Equipe",
			["Wall Check"] = "Verificar Paredes",
			["Show FOV Circle"] = "Mostrar Círculo FOV",
			["FOV Size"] = "Tamanho do FOV",
			["Smoothness"] = "Suavidade",
			["Aim Part"] = "Parte da Mira",
			["Head"] = "Cabeça",
			["Torso"] = "Torso",
			["Random"] = "Aleatório",
			["Target"] = "Alvo",
			["Closest"] = "Mais Próximo",
			["Lowest HP"] = "Menor Vida",
			["Closest to Crosshair"] = "Perto da Mira",
			["Aim Mode"] = "Modo de Mira",
			["Auto"] = "Automático",
			["Hold"] = "Segurar",
			["Name ESP"] = "ESP Nome",
			["Health ESP"] = "ESP Vida",
			["Distance ESP"] = "ESP Distância",
			["Tracer"] = "Traçador",
			["Chams"] = "Chams",
			["Team Color"] = "Cor da Equipe",
			["ESP Color"] = "Cor do ESP",
			["White"] = "Branco",
			["Red"] = "Vermelho",
			["Green"] = "Verde",
			["Blue"] = "Azul",
			["Rainbow"] = "Arco-íris",
			["Loop Tele"] = "Tele em Loop",
			["Tele Delay (s)"] = "Atraso do Tele (s)",
			["Nearest"] = "Mais Próximo",
			["Selected"] = "Selecionado",
			["Tele to Player"] = "Ir ao Jogador",
			["Tele to Spawn"] = "Ir ao Spawn",
			["Save Position"] = "Salvar Posição",
			["Tele to Saved"] = "Ir à Posição Salva",
			["Searching servers..."] = "Procurando servidores...",
			["No server found"] = "Nenhum servidor encontrado",
			["Teleporting..."] = "Trocando de servidor...",
			["Copied!"] = "Copiado!",
			["Not supported"] = "Não suportado",
			["ON"] = "LIGADO",
			["OFF"] = "DESLIGADO",
			["Delete menu?"] = "Excluir menu?",
			["Delete"] = "Excluir",
			["Cancel"] = "Cancelar",
			["Loading..."] = "Carregando...",
			["Done!"] = "Pronto!",
			["UP"] = "SUBIR",
			["DOWN"] = "DESCER",
		},
		id = {
			["Combat"] = "Tempur",
			["Aimbot"] = "Aimbot",
			["Aim Settings"] = "Pengaturan Aimbot",
			["Quick Buttons"] = "Tombol Cepat",
			["Quick Button"] = "Tombol Cepat",
			["Quick Button Size"] = "Ukuran Tombol Cepat",
			["Clear All"] = "Hapus Semua",
			["ESP"] = "ESP",
			["Player"] = "Pemain",
			["Auto Tele"] = "Tele Otomatis",
			["Server"] = "Server",
			["Fix Lag"] = "Atasi Lag",
			["Settings"] = "Pengaturan",
			["Flight"] = "Terbang",
			["Protection"] = "Perlindungan",
			["Movement"] = "Gerakan",
			["Camera & Misc"] = "Kamera & Lainnya",
			["Graphics"] = "Grafis",
			["Lighting"] = "Pencahayaan",
			["Auto Hop"] = "Auto Pindah",
			["Hitbox"] = "Hitbox",
			["ESP Options"] = "Opsi ESP",
			["Auto Teleport"] = "Teleport Otomatis",
			["Position"] = "Posisi",
			["Language"] = "Bahasa",
			["Game Pass"] = "Game Pass",
			["Pet"] = "Peliharaan",
			["Dragon ESP"] = "ESP Naga",
			["Dragon Pet"] = "Peliharaan Naga",
			["Box ESP"] = "ESP Kotak",
			["Fly"] = "Terbang",
			["Fly Speed"] = "Kecepatan Terbang",
			["Anti Fling"] = "Anti Lempar",
			["Speed"] = "Kecepatan",
			["Walk Speed"] = "Kecepatan Jalan",
			["Jump Power"] = "Kekuatan Lompat",
			["Infinite Jump"] = "Lompat Tanpa Batas",
			["Noclip"] = "Tembus Dinding",
			["Gravity"] = "Gravitasi",
			["Camera FOV"] = "FOV Kamera",
			["Anti AFK"] = "Anti AFK",
			["Disable Shadows"] = "Matikan Bayangan",
			["Low Graphics"] = "Grafis Rendah",
			["Fullbright"] = "Terang Penuh",
			["Hop Server"] = "Pindah Server",
			["Hop Low Server"] = "Server Sepi",
			["Hop Full Server"] = "Server Ramai",
			["Rejoin Server"] = "Gabung Ulang",
			["Copy Job ID"] = "Salin Job ID",
			["Auto Hop Delay (s)"] = "Jeda Auto Pindah (d)",
			["Hitbox Size"] = "Ukuran Hitbox",
			["Team Check"] = "Cek Tim",
			["Wall Check"] = "Cek Dinding",
			["Show FOV Circle"] = "Tampilkan Lingkaran FOV",
			["FOV Size"] = "Ukuran FOV",
			["Smoothness"] = "Kehalusan",
			["Aim Part"] = "Bagian Bidik",
			["Head"] = "Kepala",
			["Torso"] = "Badan",
			["Random"] = "Acak",
			["Target"] = "Target",
			["Closest"] = "Terdekat",
			["Lowest HP"] = "HP Terendah",
			["Closest to Crosshair"] = "Dekat Crosshair",
			["Aim Mode"] = "Mode Bidik",
			["Auto"] = "Otomatis",
			["Hold"] = "Tahan",
			["Name ESP"] = "ESP Nama",
			["Health ESP"] = "ESP Darah",
			["Distance ESP"] = "ESP Jarak",
			["Tracer"] = "Garis Pelacak",
			["Chams"] = "Chams",
			["Team Color"] = "Warna Tim",
			["ESP Color"] = "Warna ESP",
			["White"] = "Putih",
			["Red"] = "Merah",
			["Green"] = "Hijau",
			["Blue"] = "Biru",
			["Rainbow"] = "Pelangi",
			["Loop Tele"] = "Tele Berulang",
			["Tele Delay (s)"] = "Jeda Tele (d)",
			["Nearest"] = "Terdekat",
			["Selected"] = "Dipilih",
			["Tele to Player"] = "Teleport ke Pemain",
			["Tele to Spawn"] = "Teleport ke Spawn",
			["Save Position"] = "Simpan Posisi",
			["Tele to Saved"] = "Teleport ke Posisi Tersimpan",
			["Searching servers..."] = "Mencari server...",
			["No server found"] = "Server tidak ditemukan",
			["Teleporting..."] = "Pindah server...",
			["Copied!"] = "Tersalin!",
			["Not supported"] = "Tidak didukung",
			["ON"] = "AKTIF",
			["OFF"] = "NONAKTIF",
			["Delete menu?"] = "Hapus menu?",
			["Delete"] = "Hapus",
			["Cancel"] = "Batal",
			["Loading..."] = "Memuat...",
			["Done!"] = "Selesai!",
			["UP"] = "NAIK",
			["DOWN"] = "TURUN",
		},
	}
	local function validLang(c)
		for _, L in ipairs(LANGS) do if L.code == c then return true end end
		return false
	end
	local curLang = "en" -- lan dau chay: tieng Anh
	pcall(function()
		if isfile and readfile and isfile(LANG_FILE) then
			local v = string.gsub(readfile(LANG_FILE), "%s", "")
			if validLang(v) then curLang = v end
		end
	end)
	pcall(function() -- du phong khi executor khong co writefile: nho trong phien chay
		local g = getgenv and getgenv()
		if g and curLang == "en" and validLang(g.PuhzMenuLang) then curLang = g.PuhzMenuLang end
	end)
	local function tr(k)
		local t = T[curLang]
		return (t and t[k]) or k
	end

	-- chu in hoa co dau (string.upper cua Luau chi xu ly ASCII)
	local function upperU(s)
		local out = {}
		for _, cp in utf8.codes(s) do
			if cp >= 97 and cp <= 122 then
				cp = cp - 32
			elseif (cp >= 0xE0 and cp <= 0xFE and cp ~= 0xF7) then
				cp = cp - 32
			elseif (cp >= 0x100 and cp <= 0x17F and cp % 2 == 1 and cp ~= 0x131) then
				cp = cp - 1
			elseif cp == 0x1A1 or cp == 0x1B0 then
				cp = cp - 1
			elseif cp >= 0x1EA1 and cp <= 0x1EF9 and cp % 2 == 1 then
				cp = cp - 1
			end
			out[#out + 1] = utf8.char(cp)
		end
		return table.concat(out)
	end

	local langRegs = {}
	local refreshOf = setmetatable({}, { __mode = "k" }) -- nut -> ham lam moi chu
	local function reg(fn)
		langRegs[#langRegs + 1] = fn
		pcall(fn)
		return fn
	end
	local function setLang(code)
		if not validLang(code) then return end
		curLang = code
		pcall(function() if writefile then writefile(LANG_FILE, code) end end) -- tu dong luu
		pcall(function() local g = getgenv and getgenv(); if g then g.PuhzMenuLang = code end end)
		for _, fn in ipairs(langRegs) do pcall(fn) end
	end
	local function fitText(obj, maxSize) -- chu dai (tieng Viet...) tu co lai cho vua, khong tran khung
		obj.TextScaled = true
		local c = Instance.new("UITextSizeConstraint")
		c.MaxTextSize = maxSize
		c.MinTextSize = 7
		c.Parent = obj
	end

	local function fillLogo(frame, textSize, z)
		if HAS_IMAGE then
			local img = Instance.new("ImageLabel")
			img.Size = UDim2.new(1, 0, 1, 0)
			img.BackgroundTransparency = 1
			img.Image = ICON_ID
			img.ScaleType = Enum.ScaleType.Crop
			img.ZIndex = z or 1
			img.Parent = frame
			corner(img, UDim.new(0, 6))
		else
			local t = Instance.new("TextLabel")
			t.Size = UDim2.new(1, 0, 1, 0)
			t.BackgroundTransparency = 1
			t.Text = "Puhz"
			t.TextColor3 = WHITE
			t.Font = Enum.Font.GothamBlack
			t.TextSize = textSize
			t.ZIndex = z or 1
			t.Parent = frame
		end
	end

	-- Theo doi cac ngon tay dang cham man hinh (de biet nguoi choi co dang dung 2 tay khong)
	local activeTouches = {}
	local function othersDown(except)
		local n = 0
		for inp in pairs(activeTouches) do
			local st = inp.UserInputState
			if st == Enum.UserInputState.End or st == Enum.UserInputState.Cancel then
				activeTouches[inp] = nil
			elseif inp ~= except then
				n = n + 1
			end
		end
		return n
	end
	UIS.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch then activeTouches[i] = true end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch then activeTouches[i] = nil end
	end)

	-- Keo menu: phai GIU HOLD_TIME giay bang DUNG 1 NGON TAY moi vao che do keo.
	-- Chi theo doi dung ngon tay do (ngon khac cham/vuot khong keo nham). Ngon thu 2 cham vao -> huy keo.
	-- onArm(true/false): goi khi bat dau / ket thuc che do keo (de hien hieu ung).
	local function makeDraggable(handle, target, onArm)
		local dragInput, dragStart, startPos = nil, nil, nil
		local armed, moved, token = false, false, 0

		local function stopDrag()
			if armed and onArm then pcall(onArm, false) end
			armed, dragInput = false, nil
		end

		handle.InputBegan:Connect(function(i)
			local isTouch = i.UserInputType == Enum.UserInputType.Touch
			if not (isTouch or i.UserInputType == Enum.UserInputType.MouseButton1) then return end
			if dragInput then return end
			if isTouch and othersDown(i) > 0 then return end -- dang co ngon khac tren man hinh: khong cho keo
			token = token + 1
			local my = token
			dragInput, dragStart, startPos = i, i.Position, target.Position
			armed, moved = false, false
			delay_(HOLD_TIME, function()
				if my ~= token or dragInput ~= i or armed then return end
				if isTouch and othersDown(i) > 0 then dragInput = nil return end
				armed = true
				dragStart, startPos = i.Position, target.Position
				if onArm then pcall(onArm, true) end
			end)
		end)

		UIS.InputBegan:Connect(function(i)
			if dragInput and i ~= dragInput and i.UserInputType == Enum.UserInputType.Touch then
				stopDrag() -- ngon thu 2 cham vao man hinh
			end
		end)

		UIS.InputChanged:Connect(function(i)
			if not dragInput then return end
			local isTouch = dragInput.UserInputType == Enum.UserInputType.Touch
			if isTouch then
				if i ~= dragInput then return end
			elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
				return
			end
			local d = i.Position - dragStart
			if not armed then
				if d.Magnitude > MOVE_SLOP then moved = true; dragInput = nil end -- vuot truoc khi du gio -> khong keo
				return
			end
			if isTouch and othersDown(i) > 0 then stopDrag() return end
			if d.Magnitude > 6 then moved = true end
			if moved then
				target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end)

		UIS.InputEnded:Connect(function(i)
			if not dragInput then return end
			if i == dragInput or (i.UserInputType == Enum.UserInputType.MouseButton1 and dragInput.UserInputType == Enum.UserInputType.MouseButton1) then
				stopDrag()
			end
		end)

		return function() return moved end
	end

	local spinners = {} -- cac UIGradient se xoay lien tuc

	--==================== PANEL ====================
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.Size = UDim2.new(0, PANEL_W, 0, PANEL_H)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.new(0.5, 0, 0.5, 0)
	panel.BackgroundColor3 = WHITE
	panel.BorderSizePixel = 0
	panel.Visible = false
	panel.ClipsDescendants = true -- cat phan thua khi thu nho / mo ra, khong lo thanh nao
	panel.Parent = gui
	corner(panel, UDim.new(0, 12))
	local panelScale = newScale(panel, 1)
	local UI_SCALE = 1

	local panelBg = Instance.new("UIGradient")
	panelBg.Color = ColorSequence.new(Color3.fromRGB(27, 28, 38), Color3.fromRGB(12, 13, 18))
	panelBg.Rotation = 90
	panelBg.Parent = panel

	local panelStroke = stroke(panel, WHITE, 2)
	local panelStrokeGrad = Instance.new("UIGradient")
	panelStrokeGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, GRAY),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(190, 195, 215)),
		ColorSequenceKeypoint.new(1, GRAY),
	})
	panelStrokeGrad.Parent = panelStroke
	table.insert(spinners, { panelStrokeGrad, 0.6 })

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 40)
	bar.BackgroundColor3 = Color3.fromRGB(30, 31, 42)
	bar.BorderSizePixel = 0
	bar.Parent = panel
	corner(bar, UDim.new(0, 12))

	local barFix = Instance.new("Frame")
	barFix.Size = UDim2.new(1, 0, 0, 12)
	barFix.Position = UDim2.new(0, 0, 1, -12)
	barFix.BackgroundColor3 = bar.BackgroundColor3
	barFix.BorderSizePixel = 0
	barFix.Parent = bar

	local barLine = Instance.new("Frame") -- duong ke sang chay duoi thanh tieu de
	barLine.Size = UDim2.new(1, -24, 0, 2)
	barLine.Position = UDim2.new(0, 12, 1, -1)
	barLine.BackgroundColor3 = ACCENT
	barLine.BackgroundTransparency = 0.3
	barLine.BorderSizePixel = 0
	barLine.Parent = bar
	local barShine = Instance.new("UIGradient")
	barShine.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	barShine.Offset = Vector2.new(-1, 0)
	barShine.Parent = barLine
	TweenService:Create(barShine, TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Offset = Vector2.new(1, 0) }):Play()

	local barLogo = Instance.new("Frame")
	barLogo.Size = UDim2.new(0, 28, 0, 28)
	barLogo.Position = UDim2.new(0, 8, 0, 6)
	barLogo.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
	barLogo.BorderSizePixel = 0
	barLogo.Parent = bar
	corner(barLogo, UDim.new(0, 7))
	stroke(barLogo, GRAY, 1)
	fillLogo(barLogo, 9)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -150, 1, 0)
	title.Position = UDim2.new(0, 44, 0, 0)
	title.BackgroundTransparency = 1
	title.Text = TITLE
	title.TextColor3 = TEXT
	title.Font = Enum.Font.GothamBold
	title.TextSize = 18
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = bar

	local function barButton(text, offsetX, color)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0, 28, 0, 28)
		b.Position = UDim2.new(1, offsetX, 0, 6)
		b.BackgroundColor3 = color
		b.Text = text
		b.TextColor3 = WHITE
		b.Font = Enum.Font.GothamBold
		b.TextSize = 16
		b.AutoButtonColor = false
		b.Parent = bar
		corner(b, UDim.new(0, 7))
		local st = stroke(b, color:Lerp(WHITE, 0.25), 1)
		fx(b, st)
		return b
	end

	local deleteBtn = barButton("X", -36, Color3.fromRGB(205, 62, 78))
	local minBtn = barButton("-", -70, Color3.fromRGB(52, 55, 72))

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, 0, 0, PANEL_H - 40) -- co dinh: thu nho chi la "cuon len", noi dung khong bi bop meo
	body.Position = UDim2.new(0, 0, 0, 40)
	body.BackgroundTransparency = 1
	body.Parent = panel

	-- Sidebar (khung giu bo chon truot) + trang + nut 3D
	local TAB_H, TAB_GAP = 32, 4
	local C_SURF = Color3.fromRGB(21, 22, 29)
	local C_EDGE = Color3.fromRGB(8, 9, 13)
	local C_FACE = Color3.fromRGB(38, 40, 52)
	local C_LINE = Color3.fromRGB(56, 59, 76)
	local C_MUTED = Color3.fromRGB(150, 155, 172)

	local function grad(obj, c0, c1, rot)
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new(c0, c1)
		g.Rotation = rot or 90
		g.Parent = obj
		return g
	end

	local pages, tabButtons, tabIndex = {}, {}, {}
	local currentTab = nil

	local sideHolder = Instance.new("Frame")
	sideHolder.Name = "SideHolder"
	sideHolder.Size = UDim2.new(0, 140, 1, -14)
	sideHolder.Position = UDim2.new(0, 8, 0, 6)
	sideHolder.BackgroundColor3 = C_SURF
	sideHolder.BorderSizePixel = 0
	sideHolder.ClipsDescendants = true
	sideHolder.Parent = body
	corner(sideHolder, UDim.new(0, 10))
	stroke(sideHolder, C_LINE, 1)

	-- thanh chon truot giua cac tab
	local selector = Instance.new("Frame")
	selector.Name = "Selector"
	selector.Size = UDim2.new(1, -12, 0, TAB_H)
	selector.Position = UDim2.new(0, 6, 0, 6)
	selector.BackgroundColor3 = ACCENT:Lerp(Color3.fromRGB(20, 21, 30), 0.6)
	selector.BorderSizePixel = 0
	selector.ZIndex = 1
	selector.Parent = sideHolder
	corner(selector, UDim.new(0, 8))
	local selStroke = stroke(selector, ACCENT, 1)
	selStroke.Transparency = 0.4
	grad(selector, WHITE, Color3.fromRGB(190, 190, 210), 0)
	local selBar = Instance.new("Frame")
	selBar.Size = UDim2.new(0, 3, 0.55, 0)
	selBar.AnchorPoint = Vector2.new(0, 0.5)
	selBar.Position = UDim2.new(0, 3, 0.5, 0)
	selBar.BackgroundColor3 = ACCENT
	selBar.BorderSizePixel = 0
	selBar.Parent = selector
	corner(selBar, UDim.new(1, 0))

	local sidebar = Instance.new("ScrollingFrame")
	sidebar.Name = "Sidebar"
	sidebar.Size = UDim2.new(1, 0, 1, 0)
	sidebar.BackgroundTransparency = 1
	sidebar.BorderSizePixel = 0
	sidebar.ScrollBarThickness = 0
	sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
	sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sidebar.ZIndex = 2
	sidebar.Parent = sideHolder

	local sidePad = Instance.new("UIPadding")
	sidePad.PaddingTop = UDim.new(0, 6)
	sidePad.PaddingBottom = UDim.new(0, 6)
	sidePad.PaddingLeft = UDim.new(0, 6)
	sidePad.PaddingRight = UDim.new(0, 6)
	sidePad.Parent = sidebar

	local sideLayout = Instance.new("UIListLayout")
	sideLayout.Padding = UDim.new(0, TAB_GAP)
	sideLayout.Parent = sidebar

	-- khung noi dung (CanvasGroup de mo/hien ca trang muot; neu khong co thi dung Frame)
	local okCG, cg = pcall(function() return Instance.new("CanvasGroup") end)
	local hasCG = okCG and cg ~= nil
	local contentBox = hasCG and cg or Instance.new("Frame")
	contentBox.Name = "Content"
	contentBox.Size = UDim2.new(1, -164, 1, -14)
	contentBox.Position = UDim2.new(0, 156, 0, 6)
	contentBox.BackgroundColor3 = C_SURF
	contentBox.BorderSizePixel = 0
	if not hasCG then contentBox.ClipsDescendants = true end
	contentBox.Parent = body
	corner(contentBox, UDim.new(0, 10))
	stroke(contentBox, C_LINE, 1)

	--==================== GIU VI TRI (khong nhay len dau) ====================
	local scrollMem, lockUntil = {}, 0
	local function lockRemember(t) lockUntil = os.clock() + t end
	local function rememberScroll(name)
		local p = pages[name]
		if not p or os.clock() < lockUntil then return end
		if p.Visible and panel.Visible and body.Visible then scrollMem[name] = p.CanvasPosition end
	end
	local function restoreScroll(name)
		local p = pages[name]
		local pos = name and scrollMem[name]
		if not p or not pos then return end
		lockRemember(0.45)
		p.CanvasPosition = pos
		delay_(0.06, function() if currentTab == name and p.Parent then p.CanvasPosition = pos end end)
		delay_(0.25, function() if currentTab == name and p.Parent then p.CanvasPosition = pos end end)
	end

	-- bo chon truot
	local selIdx = 1
	local selTween
	local function selectorY(idx) return 6 + (idx - 1) * (TAB_H + TAB_GAP) - sidebar.CanvasPosition.Y end
	local function moveSelector(idx, animate)
		selIdx = idx
		local target = UDim2.new(0, 6, 0, selectorY(idx))
		if selTween then selTween:Cancel(); selTween = nil end
		if animate then
			selTween = tween(selector, { Position = target }, 0.32, Enum.EasingStyle.Quint)
		else
			selector.Position = target
		end
	end
	sidebar:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if selTween then selTween:Cancel(); selTween = nil end
		selector.Position = UDim2.new(0, 6, 0, selectorY(selIdx))
	end)

	-- cuon sidebar de tab dang chon luon nam trong tam nhin (khong nhay ve dau)
	local SIDE_VIEW_H = PANEL_H - 54
	local function ensureVisible(idx)
		local n = #TABS
		local canvasH = 12 + n * TAB_H + (n - 1) * TAB_GAP
		local maxS = math.max(0, canvasH - SIDE_VIEW_H)
		local top = 6 + (idx - 1) * (TAB_H + TAB_GAP)
		local cp = sidebar.CanvasPosition.Y
		local want = cp
		if top - 6 < cp then
			want = top - 6
		elseif top + TAB_H + 6 > cp + SIDE_VIEW_H then
			want = top + TAB_H + 6 - SIDE_VIEW_H
		end
		want = math.clamp(want, 0, maxS)
		if math.abs(want - cp) > 0.5 then sidebar.CanvasPosition = Vector2.new(0, want) end
	end

	local function selectTab(name)
		local pg0 = pages[name]
		if not pg0 then return end
		if name == currentTab and pg0.Visible then return end
		if currentTab then rememberScroll(currentTab) end
		currentTab = name
		lockRemember(0.45)
		for n, p in pairs(pages) do
			if n == name then
				p.Position = UDim2.new(0, 8, 0, 20)
				p.Visible = true
				tween(p, { Position = UDim2.new(0, 8, 0, 8) }, 0.3, Enum.EasingStyle.Quint)
			else
				p.Visible = false
			end
		end
		if hasCG then
			contentBox.GroupTransparency = 0.55
			tween(contentBox, { GroupTransparency = 0 }, 0.28)
		end
		restoreScroll(name)
		for n, b in pairs(tabButtons) do
			local active = (n == name)
			tween(b, { TextColor3 = active and WHITE or C_MUTED, BackgroundTransparency = 1 }, 0.15)
		end
		ensureVisible(tabIndex[name])
		moveSelector(tabIndex[name], panel.Visible)
	end

	for idx, name in ipairs(TABS) do
		tabIndex[name] = idx
		local tb = Instance.new("TextButton")
		tb.Size = UDim2.new(1, 0, 0, TAB_H)
		tb.BackgroundColor3 = WHITE
		tb.BackgroundTransparency = 1
		tb.Text = tr(name)
		reg(function() tb.Text = tr(name) end)
		tb.TextColor3 = C_MUTED
		tb.Font = Enum.Font.GothamBold
		tb.TextSize = 13
		tb.TextXAlignment = Enum.TextXAlignment.Left
		tb.AutoButtonColor = false
		tb.ZIndex = 3
		tb.Parent = sidebar
		corner(tb, UDim.new(0, 8))
		local tpad = Instance.new("UIPadding")
		tpad.PaddingLeft = UDim.new(0, 14)
		tpad.Parent = tb
		fitText(tb, 13)
		tabButtons[name] = tb

		local sc = newScale(tb, 1)
		tb.MouseEnter:Connect(function()
			if currentTab ~= name then
				tween(tb, { BackgroundTransparency = 0.92, TextColor3 = TEXT }, 0.12)
			end
		end)
		tb.MouseLeave:Connect(function()
			if currentTab ~= name then
				tween(tb, { BackgroundTransparency = 1, TextColor3 = C_MUTED }, 0.15)
			end
			tween(sc, { Scale = 1 }, 0.1)
		end)
		tb.MouseButton1Down:Connect(function() tween(sc, { Scale = 0.96 }, 0.07) end)
		tb.MouseButton1Up:Connect(function() tween(sc, { Scale = 1 }, 0.18, Enum.EasingStyle.Back) end)

		local pg = Instance.new("ScrollingFrame")
		pg.Name = name
		pg.Size = UDim2.new(1, -16, 1, -16)
		pg.Position = UDim2.new(0, 8, 0, 8)
		pg.BackgroundTransparency = 1
		pg.BorderSizePixel = 0
		pg.ScrollBarThickness = 3
		pg.ScrollBarImageColor3 = ACCENT:Lerp(GRAY, 0.5)
		pg.CanvasSize = UDim2.new(0, 0, 0, 0)
		pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
		pg.Visible = false
		pg.Parent = contentBox
		pages[name] = pg

		local pl = Instance.new("UIListLayout")
		pl.Padding = UDim.new(0, 6)
		pl.SortOrder = Enum.SortOrder.LayoutOrder
		pl.Parent = pg
		local orderN = 0
		pg.ChildAdded:Connect(function(ch)
			if ch:IsA("GuiObject") then
				orderN = orderN + 1
				ch.LayoutOrder = orderN
			end
		end)
		pg:GetPropertyChangedSignal("CanvasPosition"):Connect(function() rememberScroll(name) end)

		tb.MouseButton1Click:Connect(function() selectTab(name) end)
	end

	--==================== THONG BAO NHO (toast) ====================
	local toast = Instance.new("Frame")
	toast.AnchorPoint = Vector2.new(0.5, 1)
	toast.Position = UDim2.new(0.5, 0, 1, 8)
	toast.Size = UDim2.new(0, 0, 0, 26)
	toast.AutomaticSize = Enum.AutomaticSize.X
	toast.BackgroundColor3 = Color3.fromRGB(14, 15, 20)
	toast.BorderSizePixel = 0
	toast.Visible = false
	toast.ZIndex = 30
	toast.Parent = panel
	corner(toast, UDim.new(1, 0))
	local toastStroke = stroke(toast, ACCENT, 1)
	toastStroke.Transparency = 0.2
	local toastPad = Instance.new("UIPadding")
	toastPad.PaddingLeft = UDim.new(0, 14)
	toastPad.PaddingRight = UDim.new(0, 14)
	toastPad.Parent = toast
	local toastLbl = Instance.new("TextLabel")
	toastLbl.Size = UDim2.new(0, 0, 1, 0)
	toastLbl.AutomaticSize = Enum.AutomaticSize.X
	toastLbl.BackgroundTransparency = 1
	toastLbl.Text = ""
	toastLbl.TextColor3 = TEXT
	toastLbl.Font = Enum.Font.GothamMedium
	toastLbl.TextSize = 12
	toastLbl.ZIndex = 31
	toastLbl.Parent = toast
	local toastTok = 0
	local function notify(msg)
		toastTok = toastTok + 1
		local my = toastTok
		toastLbl.Text = msg
		toast.Visible = true
		toast.Position = UDim2.new(0.5, 0, 1, 8)
		tween(toast, { Position = UDim2.new(0.5, 0, 1, -10) }, 0.3, Enum.EasingStyle.Back)
		delay_(1.5, function()
			if my ~= toastTok then return end
			tween(toast, { Position = UDim2.new(0.5, 0, 1, 8) }, 0.25)
			delay_(0.27, function() if my == toastTok then toast.Visible = false end end)
		end)
	end

	--==================== HELPERS (nut 3D: co canh duoi, lun xuong khi bam) ====================
	local TOGGLES = {} -- ten toggle -> { set, get, subs }: de nut nhanh tren man hinh dieu khien / dong bo voi toggle trong menu
	local function ripple(face, input)
		pcall(function()
			local frac = 0.5
			if input and input.Position and face.AbsoluteSize.X > 0 then
				frac = math.clamp((input.Position.X - face.AbsolutePosition.X) / face.AbsoluteSize.X, 0, 1)
			end
			local r = Instance.new("Frame")
			r.SizeConstraint = Enum.SizeConstraint.RelativeXX
			r.AnchorPoint = Vector2.new(0.5, 0.5)
			r.Position = UDim2.new(frac, 0, 0.5, 0)
			r.Size = UDim2.new(0, 0, 0, 0)
			r.BackgroundColor3 = WHITE
			r.BackgroundTransparency = 0.82
			r.BorderSizePixel = 0
			r.ZIndex = 5
			r.Parent = face
			corner(r, UDim.new(1, 0))
			tween(r, { Size = UDim2.new(1.6, 0, 1.6, 0), BackgroundTransparency = 1 }, 0.5)
			delay_(0.55, function() r:Destroy() end)
		end)
	end

	local function make3D(pg, h, faceColor)
		local wrap = Instance.new("Frame")
		wrap.Size = UDim2.new(1, -4, 0, h)
		wrap.BackgroundColor3 = C_EDGE
		wrap.BorderSizePixel = 0
		wrap.Parent = pg
		corner(wrap, UDim.new(0, 9))
		local face = Instance.new("TextButton")
		face.Size = UDim2.new(1, 0, 1, -3)
		face.BackgroundColor3 = faceColor
		face.BorderSizePixel = 0
		face.AutoButtonColor = false
		face.Text = ""
		face.ClipsDescendants = true
		face.Parent = wrap
		corner(face, UDim.new(0, 9))
		grad(face, WHITE, Color3.fromRGB(206, 206, 218), 90)
		local fs = stroke(face, C_LINE, 1)
		local st = { base = faceColor, hi = faceColor:Lerp(WHITE, 0.09) }
		local down = false
		face.MouseEnter:Connect(function()
			tween(face, { BackgroundColor3 = st.hi }, 0.12)
			tween(fs, { Color = ACCENT }, 0.12)
		end)
		face.MouseLeave:Connect(function()
			tween(face, { BackgroundColor3 = st.base }, 0.15)
			tween(fs, { Color = C_LINE }, 0.15)
			if down then
				down = false
				tween(face, { Position = UDim2.new(0, 0, 0, 0) }, 0.12)
			end
		end)
		face.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				down = true
				tween(face, { Position = UDim2.new(0, 0, 0, 2) }, 0.06)
				ripple(face, i)
			end
		end)
		face.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				down = false
				tween(face, { Position = UDim2.new(0, 0, 0, 0) }, 0.18, Enum.EasingStyle.Back)
			end
		end)
		return wrap, face, fs, st
	end

	local function addLabel(tabName, text)
		local pg = pages[tabName]
		if not pg then return end
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, -4, 0, 20)
		f.BackgroundTransparency = 1
		f.Parent = pg
		local line = Instance.new("Frame")
		line.Size = UDim2.new(1, 0, 0, 1)
		line.Position = UDim2.new(0, 0, 0.5, 0)
		line.BackgroundColor3 = C_LINE
		line.BorderSizePixel = 0
		line.Parent = f
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(0, 0, 1, 0)
		l.AutomaticSize = Enum.AutomaticSize.X
		l.BackgroundColor3 = C_SURF
		l.BorderSizePixel = 0
		reg(function() l.Text = upperU((type(text) == "function") and text() or tr(text)) end)
		l.TextColor3 = ACCENT
		l.Font = Enum.Font.GothamBold
		l.TextSize = 11
		l.Parent = f
		local lp = Instance.new("UIPadding")
		lp.PaddingLeft = UDim.new(0, 2)
		lp.PaddingRight = UDim.new(0, 8)
		lp.Parent = l
		return f
	end

	local function addButton(tabName, text, callback)
		local pg = pages[tabName]
		if not pg then return end
		local wrap, face = make3D(pg, 34, C_FACE)
		face.TextColor3 = TEXT
		face.Font = Enum.Font.GothamMedium
		face.TextSize = 13
		local fpad = Instance.new("UIPadding")
		fpad.PaddingLeft = UDim.new(0, 8)
		fpad.PaddingRight = UDim.new(0, 8)
		fpad.Parent = face
		fitText(face, 13)
		local function refresh() face.Text = (type(text) == "function") and text() or tr(text) end
		refreshOf[face] = refresh
		reg(refresh)
		face.MouseButton1Click:Connect(function()
			if callback then pcall(callback) end
			if type(text) == "function" then pcall(refresh) end -- nut doi gia tri: cap nhat chu sau khi bam
		end)
		return face
	end

	-- Chuc nang dang BAT tu dong dich xuong cuoi tab (duoi nhan "Dang Bat"); tat thi tro ve cho cu
	local activeCount, activeSeq, activeLbl = {}, 0, {}
	local function setActiveLabel(tabName, show)
		local f = activeLbl[tabName]
		if not f and show then
			f = addLabel(tabName, "Active")
			activeLbl[tabName] = f
			delay_(0.08, function() if f.Parent then f.LayoutOrder = 99990 end end)
		end
		if f then f.Visible = show end
	end
	local function addToggle(tabName, text, callback, default, noReg)
		local pg = pages[tabName]
		if not pg then return end
		local state = false
		local ON_FACE = C_FACE:Lerp(ACCENT, 0.16)
		local OFF_TRACK = Color3.fromRGB(20, 21, 28)
		local wrap, face, fs, st = make3D(pg, 34, C_FACE)
		local baseOrder, placed = nil, false
		local function place(on)
			if noReg then return end
			delay_(0.08, function()
				if not wrap.Parent then return end
				if on and not placed then
					baseOrder = baseOrder or wrap.LayoutOrder
					placed = true
					activeCount[tabName] = (activeCount[tabName] or 0) + 1
					activeSeq = activeSeq + 1
					wrap.LayoutOrder = 100000 + activeSeq
				elseif (not on) and placed then
					placed = false
					activeCount[tabName] = math.max(0, (activeCount[tabName] or 1) - 1)
					wrap.LayoutOrder = baseOrder or wrap.LayoutOrder
				end
				setActiveLabel(tabName, (activeCount[tabName] or 0) > 0)
			end)
		end

		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(0, 3, 0, 0)
		bar.AnchorPoint = Vector2.new(0, 0.5)
		bar.Position = UDim2.new(0, 0, 0.5, 0)
		bar.BackgroundColor3 = ACCENT
		bar.BorderSizePixel = 0
		bar.Parent = face
		corner(bar, UDim.new(1, 0))

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -62, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = TEXT
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = face
		fitText(lbl, 13)
		reg(function() lbl.Text = (type(text) == "function") and text() or tr(text) end)

		local sw = Instance.new("Frame")
		sw.Size = UDim2.new(0, 34, 0, 18)
		sw.AnchorPoint = Vector2.new(1, 0.5)
		sw.Position = UDim2.new(1, -10, 0.5, 0)
		sw.BackgroundColor3 = OFF_TRACK
		sw.BorderSizePixel = 0
		sw.Parent = face
		corner(sw, UDim.new(1, 0))
		local swStroke = stroke(sw, C_LINE, 1.2)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 12, 0, 12)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Position = UDim2.new(0, 9, 0.5, 0)
		knob.BackgroundColor3 = C_MUTED
		knob.BorderSizePixel = 0
		knob.ZIndex = 2
		knob.Parent = sw
		corner(knob, UDim.new(1, 0))
		grad(knob, WHITE, Color3.fromRGB(200, 200, 212), 90)

		local function apply(on, animate)
			local t = animate and 0.22 or 0
			tween(knob, {
				Position = on and UDim2.new(0, 25, 0.5, 0) or UDim2.new(0, 9, 0.5, 0),
				BackgroundColor3 = on and WHITE or C_MUTED,
			}, t, Enum.EasingStyle.Back)
			tween(sw, { BackgroundColor3 = on and ACCENT or OFF_TRACK }, t)
			tween(swStroke, { Color = on and ACCENT or C_LINE }, t)
			tween(bar, { Size = on and UDim2.new(0, 3, 0, 14) or UDim2.new(0, 3, 0, 0) }, t, Enum.EasingStyle.Back)
			tween(lbl, { TextColor3 = on and WHITE or TEXT }, t)
			st.base = on and ON_FACE or C_FACE
			st.hi = st.base:Lerp(WHITE, 0.09)
			tween(face, { BackgroundColor3 = st.base }, t)
			if animate then
				knob.Size = UDim2.new(0, 17, 0, 12) -- keo dai roi thu lai
				tween(knob, { Size = UDim2.new(0, 12, 0, 12) }, 0.28, Enum.EasingStyle.Back)
			end
		end

		if default then
			state = true
			apply(true, false)
			if callback then pcall(callback, true) end
			place(true)
		end
		local api = { subs = {}, get = function() return state end }
		local function set(on)
			if state == on then return end
			state = on
			apply(state, true)
			if callback then pcall(callback, state) end
			place(state)
			for _, fn in ipairs(api.subs) do pcall(fn, state) end -- bao cho nut nhanh doi mau theo
		end
		api.set = set
		if not noReg and TOGGLES[text] == nil then TOGGLES[text] = api end
		face.MouseButton1Click:Connect(function()
			set(not state)
			notify(((type(text) == "function") and text() or tr(text)) .. "  " .. (state and tr("ON") or tr("OFF")))
		end)
		return face, set, api
	end

	if #ITEMS > 0 then addLabel("Settings", "Game Pass") end
	for _, it in ipairs(ITEMS) do
		addButton("Settings", it[1], function()
			MarketplaceService:PromptGamePassPurchase(player, it[2])
		end)
	end

	--==================== NUT NHANH TREN MAN HINH ====================
	-- Duoi moi chuc nang co 1 toggle "Nut Nhanh": bat -> tao 1 nut tron tren man hinh de bat/tat nhanh chuc nang do
	-- (van hien khi thu menu vao nut tron). Keo nut: giu HOLD_TIME giay + 1 ngon tay, giong nut tron menu.
	local QB_SIZE = 52
	local GREEN = Color3.fromRGB(90, 230, 140)
	local OFF_BG = Color3.fromRGB(26, 27, 36)
	local ON_BG = ACCENT:Lerp(Color3.fromRGB(20, 21, 30), 0.35)
	local quick, slotUsed, quickSets = {}, {}, {}

	local function destroyQuick(name)
		local q = quick[name]
		if not q then return end
		quick[name] = nil
		slotUsed[q.slot] = nil
		for i, sp in ipairs(spinners) do
			if sp == q.spin then table.remove(spinners, i) break end
		end
		local api = TOGGLES[name]
		if api then
			for i, fn in ipairs(api.subs) do
				if fn == q.sub then table.remove(api.subs, i) break end
			end
		end
		tween(q.scale, { Scale = 0 }, 0.18, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		local b = q.btn
		delay_(0.2, function() b:Destroy() end)
	end

	local function createQuick(name)
		if quick[name] then return end
		local api = TOGGLES[name]
		if not api then
			warn("[Puhz Menu] Khong co chuc nang: " .. tostring(name))
			return
		end
		local slot = 1
		while slotUsed[slot] do slot = slot + 1 end
		slotUsed[slot] = name
		local col, row = (slot - 1) % 6, math.floor((slot - 1) / 6)

		local b = Instance.new("TextButton")
		b.Name = "Quick_" .. name
		b.Size = UDim2.new(0, QB_SIZE, 0, QB_SIZE)
		b.Position = UDim2.new(0, 14 + col * (QB_SIZE + 12), 0.18, row * (QB_SIZE + 12))
		b.BackgroundColor3 = OFF_BG
		b.BorderSizePixel = 0
		b.Text = ""
		b.AutoButtonColor = false
		b.ZIndex = 8
		b.Parent = gui
		corner(b, UDim.new(1, 0))
		grad(b, WHITE, Color3.fromRGB(150, 150, 170), 90)
		local sc = newScale(b, 0)

		-- vien gradient xoay giong nut tron menu
		local st = stroke(b, WHITE, 2)
		local sg = Instance.new("UIGradient")
		sg.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, GRAY),
			ColorSequenceKeypoint.new(0.5, ACCENT),
			ColorSequenceKeypoint.new(1, GRAY),
		})
		sg.Parent = st
		local spin = { sg, 3 }
		table.insert(spinners, spin)

		-- vong sang bao ngoai khi dang BAT
		local halo = Instance.new("Frame")
		halo.AnchorPoint = Vector2.new(0.5, 0.5)
		halo.Position = UDim2.new(0.5, 0, 0.5, 0)
		halo.Size = UDim2.new(1, 12, 1, 12)
		halo.BackgroundTransparency = 1
		halo.BorderSizePixel = 0
		halo.Parent = b
		corner(halo, UDim.new(1, 0))
		local haloSt = stroke(halo, ACCENT, 3)
		haloSt.Transparency = 1

		local ico = Instance.new("TextLabel")
		ico.AnchorPoint = Vector2.new(0.5, 0.5)
		ico.Position = UDim2.new(0.5, 0, 0.5, 0)
		ico.Size = UDim2.new(0.62, 0, 0.62, 0)
		ico.BackgroundTransparency = 1
		ico.Text = QUICK_ICONS[name] or QUICK_ICON_DEFAULT
		ico.TextColor3 = WHITE
		ico.Font = Enum.Font.SourceSansBold -- hien emoji on dinh hon Gotham
		ico.TextTransparency = 0 -- luon ro, khong mo nua
		ico.ZIndex = 9
		ico.Parent = b
		fitText(ico, 30)

		local lbl = Instance.new("TextLabel")
		lbl.AnchorPoint = Vector2.new(0.5, 0)
		lbl.Position = UDim2.new(0.5, 0, 0.58, 0)
		lbl.Size = UDim2.new(0.84, 0, 0.26, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = C_MUTED
		lbl.Font = Enum.Font.GothamBold
		lbl.TextWrapped = true
		lbl.Visible = false -- bieu tuong nam giua nut, khong can nhan chu
		lbl.Parent = b
		fitText(lbl, 10)
		reg(function() lbl.Text = upperU(tr(name)) end)

		local function paint(on, animate)
			local t = animate and 0.18 or 0
			tween(b, { BackgroundColor3 = on and ON_BG or OFF_BG }, t)
			tween(st, { Transparency = on and 0 or 0.45 }, t)
			tween(haloSt, { Transparency = on and 0.55 or 1 }, t)
			tween(lbl, { TextColor3 = on and WHITE or C_MUTED }, t)
			tween(ico, { TextColor3 = on and WHITE or Color3.fromRGB(170, 172, 190) }, t)
		end

		local moved = makeDraggable(b, b, function(on)
			tween(sc, { Scale = on and 1.15 or 1 }, 0.12, Enum.EasingStyle.Back)
			tween(st, { Thickness = on and 4 or 2 }, 0.12)
		end)
		b.MouseButton1Down:Connect(function() tween(sc, { Scale = 0.92 }, 0.07) end)
		b.MouseButton1Up:Connect(function() tween(sc, { Scale = 1 }, 0.18, Enum.EasingStyle.Back) end)
		b.MouseButton1Click:Connect(function()
			if moved() then return end
			api.set(not api.get())
		end)

		local sub = function(on) paint(on, true) end -- dong bo khi bat/tat tu noi khac (tab Player, tu ha canh...)
		api.subs[#api.subs + 1] = sub
		paint(api.get(), false)
		quick[name] = { btn = b, scale = sc, spin = spin, sub = sub, slot = slot }
		tween(sc, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
	end

	local function addQuickToggle(tab, name)
		local _, set = addToggle(tab, function() return (QUICK_ICONS[name] or QUICK_ICON_DEFAULT) .. "  " .. tr("Quick Button") end, function(on)
			if on then createQuick(name) else destroyQuick(name) end
		end, false, true)
		quickSets[#quickSets + 1] = set
	end
	local function setQuickSize(v)
		QB_SIZE = v
		for _, q in pairs(quick) do q.btn.Size = UDim2.new(0, v, 0, v) end
	end
	local function clearQuick()
		for _, set in ipairs(quickSets) do set(false) end
	end

	--==================== ADD YOUR STUFF HERE ====================
	-- addToggle("Player", "Ten chuc nang", function(on) print(on) end)
	-- addButton("Server", "Ten nut", function() print("bam") end)
	-- addLabel("Combat", "Tieu de nho")
	--=============================================================
	--==================== SLIDER / CYCLE / CHOICES ====================
	local cons = {}
	local function keep(c) cons[#cons + 1] = c return c end
	gui.Destroying:Connect(function()
		for _, c in ipairs(cons) do pcall(function() c:Disconnect() end) end
	end)


	-- ====== THANH KEO + NHAP SO + NUT SO CO SAN ======
	local function addSlider(tab, name, min, max, default, step, presets, callback)
		local pg = pages[tab]
		if not pg then return end
		step = step or 1
		local value = default
		local CARD_BG = Color3.fromRGB(44, 44, 50)
		local INNER = Color3.fromRGB(19, 20, 27)

		local function fmt(v)
			if step >= 1 then return tostring(math.floor(v + 0.5)) end
			return tostring(math.floor(v * 100 + 0.5) / 100)
		end

		local cardWrap = Instance.new("Frame")
		cardWrap.Size = UDim2.new(1, -4, 0, 98)
		cardWrap.BackgroundColor3 = C_EDGE
		cardWrap.BorderSizePixel = 0
		cardWrap.Parent = pg
		corner(cardWrap, UDim.new(0, 9))
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 1, -3)
		card.BackgroundColor3 = C_FACE
		card.BorderSizePixel = 0
		card.Parent = cardWrap
		corner(card, UDim.new(0, 9))
		grad(card, WHITE, Color3.fromRGB(206, 206, 218), 90)
		stroke(card, C_LINE, 1)

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -110, 0, 24)
		title.Position = UDim2.new(0, 10, 0, 6)
		title.BackgroundTransparency = 1
		reg(function() title.Text = tr(name) end)
		title.TextColor3 = TEXT
		title.Font = Enum.Font.GothamMedium
		title.TextSize = 14
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Parent = card
		fitText(title, 14)

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(0, 84, 0, 24)
		box.Position = UDim2.new(1, -94, 0, 6)
		box.BackgroundColor3 = INNER
		box.Text = ""
		box.ClearTextOnFocus = false
		box.TextColor3 = ACCENT
		box.Font = Enum.Font.GothamBold
		box.TextSize = 14
		box.Parent = card
		corner(box, UDim.new(0, 6))
		stroke(box, DARKGRAY, 1)

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -28, 0, 8)
		track.Position = UDim2.new(0, 14, 0, 40)
		track.BackgroundColor3 = INNER
		track.BorderSizePixel = 0
		track.Parent = card
		corner(track, UDim.new(1, 0))

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = ACCENT
		fill.BorderSizePixel = 0
		fill.Parent = track
		corner(fill, UDim.new(1, 0))
		grad(fill, WHITE, Color3.fromRGB(185, 190, 235), 0)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 18, 0, 18)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Position = UDim2.new(0, 0, 0.5, 0)
		knob.BackgroundColor3 = WHITE
		knob.BorderSizePixel = 0
		knob.ZIndex = 2
		knob.Parent = track
		corner(knob, UDim.new(1, 0))
		local knobStroke = stroke(knob, ACCENT, 2)

		-- vung cham rong hon de de keo tren dien thoai
		local hit = Instance.new("TextButton")
		hit.Size = UDim2.new(1, 0, 0, 30)
		hit.AnchorPoint = Vector2.new(0, 0.5)
		hit.Position = UDim2.new(0, 0, 0.5, 0)
		hit.BackgroundTransparency = 1
		hit.Text = ""
		hit.ZIndex = 3
		hit.Parent = track

		local chips = {}
		if presets and #presets > 0 then
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -20, 0, 24)
			row.Position = UDim2.new(0, 10, 0, 62)
			row.BackgroundTransparency = 1
			row.Parent = card
			local lay = Instance.new("UIListLayout")
			lay.FillDirection = Enum.FillDirection.Horizontal
			lay.Padding = UDim.new(0, 5)
			lay.Parent = row
			for _, pv in ipairs(presets) do
				local c = Instance.new("TextButton")
				c.Size = UDim2.new(1 / #presets, -5, 1, 0)
				c.BackgroundColor3 = Color3.fromRGB(56, 56, 64)
				c.Text = fmt(pv)
				c.TextColor3 = Color3.fromRGB(180, 180, 190)
				c.Font = Enum.Font.GothamBold
				c.TextSize = 13
				c.AutoButtonColor = false
				c.Parent = row
				corner(c, UDim.new(0, 6))
				chips[#chips + 1] = { b = c, v = pv }
			end
		end

		local function setValue(v, silent)
			v = tonumber(v)
			if not v then return end
			v = math.clamp(v, min, max)
			v = math.floor(v / step + 0.5) * step
			v = math.clamp(v, min, max)
			value = v
			local f = (max == min) and 0 or (v - min) / (max - min)
			fill.Size = UDim2.new(f, 0, 1, 0)
			knob.Position = UDim2.new(f, 0, 0.5, 0)
			box.Text = fmt(v)
			for _, ch in ipairs(chips) do
				local on = math.abs(ch.v - v) < step / 2
				ch.b.TextColor3 = on and WHITE or Color3.fromRGB(180, 180, 190)
				ch.b.BackgroundColor3 = on and Color3.fromRGB(44, 44, 50):Lerp(ACCENT, 0.45) or Color3.fromRGB(56, 56, 64)
			end
			if callback and not silent then pcall(callback, v) end
		end

		for _, ch in ipairs(chips) do
			ch.b.MouseButton1Click:Connect(function() setValue(ch.v) end)
		end

		box.FocusLost:Connect(function()
			local n = tonumber(box.Text)
			if n then setValue(n) else setValue(value, true) end
		end)

		local dragging = false
		local function fromX(x)
			local w = track.AbsoluteSize.X
			if w <= 0 then return end
			setValue(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / w, 0, 1))
		end
		hit.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				tween(knobStroke, { Thickness = 5 }, 0.12)
				pg.ScrollingEnabled = false -- khong cho trang cuon khi dang keo
				fromX(i.Position.X)
			end
		end)
		keep(UIS.InputChanged:Connect(function(i)
			if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				fromX(i.Position.X)
			end
		end))
		keep(UIS.InputEnded:Connect(function(i)
			if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
				tween(knobStroke, { Thickness = 2 }, 0.2)
				pg.ScrollingEnabled = true
			end
		end))

		setValue(default, true)
		return { set = setValue, get = function() return value end }
	end

	-- nut doi gia tri khi bam
	local function addCycle(tab, prefix, options, start, callback)
		local i = start or 1
		return addButton(tab, function() return tr(prefix) .. ": " .. tr(tostring(options[i])) end, function()
			i = i % #options + 1
			if callback then callback(options[i], i) end
		end)
	end

	-- nhom nut chon 1 trong nhieu
	local function addChoices(tab, items, default, callback)
		local btns = {}
		local function pick(i)
			for j, b in ipairs(btns) do b.TextColor3 = (j == i) and ACCENT or TEXT end
			if callback then callback(items[i], i) end
		end
		for i, nm in ipairs(items) do
			btns[i] = addButton(tab, nm, function() pick(i) end)
		end
		for j, b in ipairs(btns) do b.TextColor3 = (j == (default or 1)) and ACCENT or TEXT end
	end

	--==================== TIEN ICH CHUNG CHO CAC TAB ====================
	local CHAPI = { states = nil }   -- Check Hacker chia se danh sach nghi van cho Anti Cheat
	local U = { restores = {}, voidHold = false }
	local CFG = { espColor = Color3.fromRGB(255, 255, 255), rainbow = false }
	local RS = game:GetService("RunService")
	local Lighting = game:GetService("Lighting")
	do
		local conns = {}
		function U.keep(c) conns[#conns + 1] = c return c end
		gui.Destroying:Connect(function()
			for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
			for _, f in ipairs(U.restores) do pcall(f) end
		end)
	end
	function U.root(p) local c = (p or player).Character return c and c:FindFirstChild("HumanoidRootPart") end
	function U.hum(p) local c = (p or player).Character return c and c:FindFirstChildOfClass("Humanoid") end
	function U.safe(name, fn)
		local ok2, e2 = pcall(fn)
		if not ok2 then warn("[Puhz Menu] Loi muc " .. name .. ": " .. tostring(e2)) end
	end
	function U.tp(cf)
		local r = U.root()
		if r then
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
			r.CFrame = cf
		end
	end
	function U.espColor()
		if CFG.rainbow then return Color3.fromHSV((os.clock() % 4) / 4, 1, 1) end
		return CFG.espColor
	end
	function U.voidY()
		local ok2, v = pcall(function() return workspace.FallenPartsDestroyHeight end)
		if ok2 and type(v) == "number" and v > -20000 then return v end
		return -500
	end
	function U.alivePlayers()
		local t = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				local h, r = U.hum(p), U.root(p)
				if h and r and h.Health > 0 then t[#t + 1] = p end
			end
		end
		return t
	end


	--==================== CHECK HACKER: BAN DICH ====================
	do
		local TX = {
			vi = {
				["Check Hacker"]="Kiểm Tra Hacker",["Detection"]="Phát Hiện",["Auto Check"]="Tự Động Quét",["Show Tags"]="Hiện Nhãn",
				["Highlight"]="Tô Sáng Người Chơi",["Alert on Detect"]="Báo Khi Phát Hiện",["Sensitivity"]="Độ Nhạy",
				["Low"]="Thấp",["Medium"]="Vừa",["High"]="Cao",["Detected Players"]="Người Chơi Bị Đánh Dấu",
				["No suspicious players"]="Chưa có người khả nghi",["Scanning"]="Đang quét",["Flagged"]="Bị đánh dấu",
				["Clear Marks"]="Xóa Đánh Dấu",["Copy Report"]="Sao Chép Báo Cáo",["Copied!"]="Đã sao chép!",["Not supported"]="Executor không hỗ trợ",
				["Suspicious"]="Khả Nghi",["Cheater"]="Hacker",["Speed Hack"]="Hack Tốc Độ",["Fly Hack"]="Hack Bay",["Teleport Hack"]="Dịch Chuyển Tức Thời",
				["Noclip"]="Xuyên Tường",["Infinite Jump"]="Nhảy Vô Hạn",["Fling / Spin"]="Văng Người / Xoay",["Hitbox"]="Hitbox Lớn Bất Thường",["Abnormal Stats"]="Chỉ Số Bất Thường",["Display"]="Hiển Thị",["Actions"]="Thao Tác",
			},
			es = {
				["Check Hacker"]="Detectar Hackers",["Detection"]="Detección",["Auto Check"]="Escaneo Automático",["Show Tags"]="Mostrar Etiquetas",
				["Highlight"]="Resaltar Jugador",["Alert on Detect"]="Avisar al Detectar",["Sensitivity"]="Sensibilidad",
				["Low"]="Baja",["Medium"]="Media",["High"]="Alta",["Detected Players"]="Jugadores Marcados",
				["No suspicious players"]="Sin jugadores sospechosos",["Scanning"]="Escaneando",["Flagged"]="Marcados",
				["Clear Marks"]="Borrar Marcas",["Copy Report"]="Copiar Informe",["Copied!"]="¡Copiado!",["Not supported"]="No compatible",
				["Suspicious"]="Sospechoso",["Cheater"]="Tramposo",["Speed Hack"]="Hack de Velocidad",["Fly Hack"]="Hack de Vuelo",["Teleport Hack"]="Teletransporte",
				["Noclip"]="Atravesar Paredes",["Infinite Jump"]="Salto Infinito",["Fling / Spin"]="Lanzamiento / Giro",["Hitbox"]="Hitbox Anormal",["Abnormal Stats"]="Stats Anormales",["Display"]="Pantalla",["Actions"]="Acciones",
			},
			pt = {
				["Check Hacker"]="Detectar Hackers",["Detection"]="Detecção",["Auto Check"]="Escaneamento Automático",["Show Tags"]="Mostrar Etiquetas",
				["Highlight"]="Destacar Jogador",["Alert on Detect"]="Avisar ao Detectar",["Sensitivity"]="Sensibilidade",
				["Low"]="Baixa",["Medium"]="Média",["High"]="Alta",["Detected Players"]="Jogadores Marcados",
				["No suspicious players"]="Nenhum jogador suspeito",["Scanning"]="Escaneando",["Flagged"]="Marcados",
				["Clear Marks"]="Limpar Marcas",["Copy Report"]="Copiar Relatório",["Copied!"]="Copiado!",["Not supported"]="Não suportado",
				["Suspicious"]="Suspeito",["Cheater"]="Trapaceiro",["Speed Hack"]="Hack de Velocidade",["Fly Hack"]="Hack de Voo",["Teleport Hack"]="Teleporte",
				["Noclip"]="Atravessar Paredes",["Infinite Jump"]="Pulo Infinito",["Fling / Spin"]="Arremesso / Giro",["Hitbox"]="Hitbox Anormal",["Abnormal Stats"]="Stats Anormais",["Display"]="Exibição",["Actions"]="Ações",
			},
			id = {
				["Check Hacker"]="Deteksi Hacker",["Detection"]="Deteksi",["Auto Check"]="Pindai Otomatis",["Show Tags"]="Tampilkan Label",
				["Highlight"]="Sorot Pemain",["Alert on Detect"]="Beri Tahu Saat Terdeteksi",["Sensitivity"]="Sensitivitas",
				["Low"]="Rendah",["Medium"]="Sedang",["High"]="Tinggi",["Detected Players"]="Pemain Ditandai",
				["No suspicious players"]="Tidak ada pemain mencurigakan",["Scanning"]="Memindai",["Flagged"]="Ditandai",
				["Clear Marks"]="Hapus Tanda",["Copy Report"]="Salin Laporan",["Copied!"]="Tersalin!",["Not supported"]="Tidak didukung",
				["Suspicious"]="Mencurigakan",["Cheater"]="Pencurang",["Speed Hack"]="Hack Kecepatan",["Fly Hack"]="Hack Terbang",["Teleport Hack"]="Teleport",
				["Noclip"]="Tembus Tembok",["Infinite Jump"]="Lompat Tanpa Batas",["Fling / Spin"]="Lempar / Putar",["Hitbox"]="Hitbox Tidak Wajar",["Abnormal Stats"]="Statistik Tidak Wajar",["Display"]="Tampilan",["Actions"]="Aksi",
			},
		}
		for code, tbl in pairs(TX) do
			T[code] = T[code] or {}
			for k, v in pairs(tbl) do T[code][k] = v end
		end
	end


	--==================== BAN DICH CAC TAB MOI (Tieng Viet co dau) ====================
	do
		local V = {
			["Anti Cheat"] = "Chống Hack",
			["Visual"] = "Hình Ảnh",
			["Teleport"] = "Dịch Chuyển",
			["Runner"] = "Chạy Nhanh",
			["Active"] = "Đang Bật",
			["Counter Cheater"] = "Đối Phó Hacker",
			["Chat Protection"] = "Bảo Vệ Chat",
			["Anti Invisible"] = "Chống Tàng Hình",
			["Anti Void"] = "Chống Rơi Void",
			["Anti Crash"] = "Chống Crash",
			["Anti Cheater Tele"] = "Chống Hacker Bám Theo",
			["Anti Spam Chat"] = "Chống Spam Chat",
			["Anti 18+"] = "Chống Chat 18+",
			["Needs TextChatService"] = "Game không dùng TextChatService",
			["Skeleton ESP"] = "ESP Khung Xương",
			["Player Outline"] = "Viền Người Chơi",
			["ESP Distance"] = "Khoảng Cách ESP Tối Đa",
			["Visual Options"] = "Tùy Chọn Hình Ảnh",
			["Range"] = "Phạm Vi",
			["Auto (Nearest)"] = "Tự Động (Gần Nhất)",
			["Teleport Modes"] = "Chế Độ Dịch Chuyển",
			["Random Around"] = "Dịch Chuyển Ngẫu Nhiên Quanh",
			["Behind Target"] = "Ra Sau Lưng",
			["Orbit Target"] = "Xoay Quanh",
			["At Feet"] = "Xuống Chân",
			["Lead Target"] = "Đón Đầu",
			["Return To Saved"] = "Về Điểm Đã Lưu",
			["Tune"] = "Tinh Chỉnh",
			["Tele Radius"] = "Bán Kính",
			["Tele Interval (s)"] = "Chu Kỳ (giây)",
			["Orbit Speed"] = "Tốc Độ Xoay",
			["Behind Distance"] = "Khoảng Cách Sau Lưng",
			["Lead Time (s)"] = "Thời Gian Đón Đầu",
			["Feet Offset"] = "Độ Lệch Chân",
			["Saved Position"] = "Điểm Đã Lưu",
			["Save Position"] = "Lưu Điểm Dịch Chuyển",
			["Tele to Saved"] = "Dịch Chuyển Về Điểm Đã Lưu",
			["Position Saved!"] = "Đã lưu vị trí!",
			["No saved position"] = "Chưa lưu vị trí",
			["Movement"] = "Di Chuyển",
			["Wall Walk"] = "Đi Trên Tường",
			["Wall Speed"] = "Tốc Độ Leo Tường",
			["Teleport Tools"] = "Công Cụ Dịch Chuyển",
			["Tele Random Player"] = "Tới Người Chơi Ngẫu Nhiên",
			["Tele Random Map"] = "Tới Điểm Ngẫu Nhiên Trên Map",
			["Random Map Range"] = "Phạm Vi Ngẫu Nhiên",
			["Tele Under Void"] = "Xuống Dưới Void",
			["Back From Void"] = "Về Từ Void",
			["No player found"] = "Không có người chơi",
			["No ground found"] = "Không tìm thấy mặt đất",
			["Menu"] = "Menu",
			["Menu Size"] = "Kích Thước Menu",
			["Border Color"] = "Màu Viền Menu",
			["ESP Color"] = "Màu ESP",
			["Device"] = "Thiết Bị",
			["Phone"] = "Điện Thoại",
			["PC"] = "Máy Tính",
			["Reduce Lag"] = "Giảm Lag",
			["Hide Effects"] = "Ẩn Hiệu Ứng",
			["Default"] = "Mặc Định",
			["Red"] = "Đỏ",
			["Green"] = "Xanh Lá",
			["Blue"] = "Xanh Dương",
			["Purple"] = "Tím",
			["Gold"] = "Vàng Kim",
			["Yellow"] = "Vàng",
			["White"] = "Trắng",
			["Rainbow"] = "Cầu Vồng",
			["FPS Booster"] = "Tăng FPS",
		}
		T.vi = T.vi or {}
		for k, v in pairs(V) do T.vi[k] = v end
	end

	--==================== CHECK HACKER ====================
	-- Quet nguoi choi khac, tu dong danh dau nguoi co dau hieu cheat.
	-- Day la heuristic phia client (chi doc du lieu da replicate), co the nham -> chi la "kha nghi", khong phai bang chung.
	do
		local TAB = "Check Hacker"
		local StarterGui = game:GetService("StarterGui")
		local RS = game:GetService("RunService")

		local SCAN = 0.1     -- chu ky quet (giay)
		local GRACE = 4      -- bo qua may giay dau sau khi hoi sinh / vao game (teleport spawn)
		local SENS = { "Low", "Medium", "High" }
		local SENS_CFG = {
			Low    = { speed = 1.9, sus = 45, cheat = 90, ij = 4 },
			Medium = { speed = 1.5, sus = 30, cheat = 60, ij = 3 },
			High   = { speed = 1.3, sus = 20, cheat = 45, ij = 2 },
		}
		local sensIdx = 2
		local function cfg() return SENS_CFG[SENS[sensIdx]] end

		local COL_SUS = Color3.fromRGB(255, 205, 70)
		local COL_CHEAT = Color3.fromRGB(255, 70, 80)

		local showTags, showHL, alertOn = true, true, true
		local states = {}
		CHAPI.states = states
		local conn = nil

		local marks = Instance.new("Folder")
		marks.Name = "HackerMarks"
		marks.Parent = parent

		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.IgnoreWater = true
		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Exclude

		local function newState()
			return {
				score = 0, level = 0, reasons = {}, char = nil,
				spawnT = 0, lastPos = nil, lastT = 0, lastVy = 0, lastYaw = 0,
				wPos = nil, wT = 0, ncPos = nil, ncT = 0, hbT = 0, decT = os.clock(),
				airAcc = 0, spdAcc = 0, ncAcc = 0, spinAcc = 0, jumps = {},
				hl = nil, tag = nil, tagLbl = nil,
			}
		end

		local function removeMark(st)
			if st.hl then st.hl:Destroy() st.hl = nil end
			if st.tag then st.tag:Destroy() st.tag = nil st.tagLbl = nil end
		end

		local function hex(c)
			return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
		end
		local function esc(s)
			s = string.gsub(s, "&", "&amp;")
			s = string.gsub(s, "<", "&lt;")
			s = string.gsub(s, ">", "&gt;")
			return s
		end
		local function dispName(plr)
			if plr.DisplayName ~= plr.Name then return plr.DisplayName .. " (@" .. plr.Name .. ")" end
			return plr.Name
		end
		local function reasonText(st)
			local list = {}
			for k, r in pairs(st.reasons) do if r.count > 0 then list[#list + 1] = { k = k, n = r.count } end end
			table.sort(list, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.k < b.k end)
			local out = {}
			for _, e in ipairs(list) do out[#out + 1] = tr(e.k) .. (e.n > 1 and (" x" .. e.n) or "") end
			return table.concat(out, ", ")
		end

		local function updateMark(plr, st)
			local char = plr.Character
			if st.level == 0 or not char then removeMark(st) return end
			local col = (st.level == 2) and COL_CHEAT or COL_SUS
			if showHL then
				if not st.hl or st.hl.Adornee ~= char then
					if st.hl then st.hl:Destroy() end
					local h = Instance.new("Highlight")
					h.Adornee = char
					h.FillTransparency = 0.75
					h.OutlineTransparency = 0
					h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					h.Parent = marks
					st.hl = h
				end
				st.hl.FillColor = col
				st.hl.OutlineColor = col
			elseif st.hl then
				st.hl:Destroy() st.hl = nil
			end
			if showTags then
				local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
				if head then
					if not st.tag or st.tag.Adornee ~= head then
						if st.tag then st.tag:Destroy() end
						local b = Instance.new("BillboardGui")
						b.Size = UDim2.new(0, 240, 0, 48)
						b.StudsOffset = Vector3.new(0, 3.2, 0)
						b.AlwaysOnTop = true
						b.Adornee = head
						b.Parent = marks
						local l = Instance.new("TextLabel")
						l.Size = UDim2.new(1, 0, 1, 0)
						l.BackgroundTransparency = 1
						l.RichText = true
						l.TextWrapped = true
						l.Font = Enum.Font.GothamBold
						l.TextSize = 14
						l.TextColor3 = WHITE
						l.TextStrokeTransparency = 0.3
						l.Parent = b
						st.tag, st.tagLbl = b, l
					end
					local lvlTxt = tr(st.level == 2 and "Cheater" or "Suspicious")
					st.tagLbl.Text = '<font color="' .. hex(col) .. '">[!] ' .. esc(dispName(plr)) .. "  [" .. esc(lvlTxt) .. "]</font>\n"
						.. '<font size="11">' .. esc(reasonText(st)) .. "</font>"
				end
			elseif st.tag then
				st.tag:Destroy() st.tag, st.tagLbl = nil, nil
			end
		end

		-- Moi ly do phai lap lai >= 2 lan trong 25 giay moi duoc tinh diem (loai bo loi don le / lag / bi hat van)
		local function hit(st, key, pts, now)
			local r = st.reasons[key]
			if not r then r = { count = 0, last = -99 } st.reasons[key] = r end
			if now - r.last < 1.5 then return end
			r.last = now
			r.count = r.count + 1
			st.score = math.min(200, st.score + pts)
		end

		local function alert(plr, st)
			if not alertOn then return end
			local lvl = tr(st.level == 2 and "Cheater" or "Suspicious")
			local txt = plr.Name .. ": " .. lvl .. " - " .. reasonText(st)
			pcall(function()
				StarterGui:SetCore("SendNotification", { Title = "Puhz | " .. tr(TAB), Text = string.sub(txt, 1, 200), Duration = 6 })
			end)
			pcall(notify, "[!] " .. plr.Name .. ": " .. lvl)
		end

		local function updateLevel(plr, st)
			local c = cfg()
			local lvl = 0
			if st.score >= c.cheat or (st.level == 2 and st.score >= c.cheat * 0.5) then
				lvl = 2
			elseif st.score >= c.sus or (st.level >= 1 and st.score >= c.sus * 0.5) then
				lvl = 1
			end
			local old = st.level
			st.level = lvl
			if lvl == 0 then st.reasons = {} end
			if lvl > old then alert(plr, st) end
			if lvl ~= old then updateMark(plr, st) end
		end

		local lagUntil = 0
		local hotspots = {} -- nguoi dang xoay cuc nhanh (nghi la nguoi fling) -> de loai nan nhan bi hat van

		local function resetMotion(st, now)
			st.spawnT = now
			st.lastPos, st.wPos, st.ncPos = nil, nil, nil
			st.airAcc, st.spdAcc, st.ncAcc, st.spinAcc = 0, 0, 0, 0
			st.jumps = {}
			st.lastVy = 0
		end

		local function scanPlayer(plr, now)
			local st = states[plr]
			if not st then st = newState() states[plr] = st end
			st.score = math.max(0, st.score - (now - st.decT) * 0.25) -- diem tu giam dan theo thoi gian
			st.decT = now

			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if not (hum and root and root:IsA("BasePart")) or hum.Health <= 0 then
				st.char = nil
				st.lastPos = nil
				return
			end
			if st.char ~= char then
				resetMotion(st, now)
				st.char = char
			end

			local pos = root.Position
			local lastPos, lastT = st.lastPos, st.lastT
			st.lastPos, st.lastT = pos, now
			if not lastPos or now - st.spawnT < GRACE then
				st.wPos, st.wT, st.ncPos, st.ncT = pos, now, pos, now
				return
			end
			local dt = now - lastT
			if dt <= 0 or dt > 1 then st.wPos, st.wT = pos, now return end

			if hum.SeatPart or hum.Sit then -- ngoi tren xe / ghe: bo qua
				st.wPos, st.wT, st.ncPos, st.ncT = pos, now, pos, now
				st.airAcc, st.spdAcc, st.ncAcc, st.spinAcc, st.lastVy = 0, 0, 0, 0, 0
				return
			end

			local c = cfg()
			local delta = pos - lastPos
			local dist = delta.Magnitude

			-- TELEPORT: nhay qua xa trong 1 nhip quet
			if dist > 60 and dist / dt > 300 then
				hit(st, "Teleport Hack", 10, now)
				st.wPos, st.wT, st.ncPos, st.ncT = pos, now, pos, now
				st.airAcc, st.spdAcc = 0, 0
				st.tpUntil = now + 1.5
				return
			end
			if now < (st.tpUntil or 0) then st.wPos, st.wT = pos, now return end

			local vy = delta.Y / dt

			-- do cao so voi mat dat
			local rr = workspace:Raycast(pos, Vector3.new(0, -80, 0), rayParams)
			local gy = rr and rr.Position.Y or (pos.Y - 80)
			local stand = (hum.RigType == Enum.HumanoidRigType.R6) and 3 or (hum.HipHeight + root.Size.Y * 0.5)
			local h = pos.Y - gy - stand

			local okS, state = pcall(function() return hum:GetState() end)
			local special = okS and (state == Enum.HumanoidStateType.Swimming or state == Enum.HumanoidStateType.Climbing)

			-- FLY: lo lung tren khong lau, khong roi nhanh
			if h > 4 and vy > -22 and not special then
				st.airAcc = st.airAcc + dt
			else
				st.airAcc = math.max(0, st.airAcc - dt * 3)
			end
			if st.airAcc > 2.4 then hit(st, "Fly Hack", 18, now) st.airAcc = 1 end

			-- INFINITE JUMP: nhieu cu "bat len" khi dang o tren khong
			if h > 3 and vy > 20 and (vy - st.lastVy) > 28 and not special then
				st.jumps[#st.jumps + 1] = now
			end
			local keepJ = {}
			for _, tt in ipairs(st.jumps) do if now - tt < 5 then keepJ[#keepJ + 1] = tt end end
			st.jumps = keepJ
			if #st.jumps >= c.ij then hit(st, "Infinite Jump", 14, now) st.jumps = {} end
			st.lastVy = vy

			-- SPEED: toc do ngang trung binh 0.5s vuot nguong
			if now - st.wT >= 0.5 and st.wPos then
				local wd = pos - st.wPos
				local hs = Vector3.new(wd.X, 0, wd.Z).Magnitude / (now - st.wT)
				st.wPos, st.wT = pos, now
				local limit = math.max(hum.WalkSpeed, 16) * c.speed + 4
				if hs > limit and hs < 220 then -- >220 coi nhu bi fling / game phong di
					st.spdAcc = st.spdAcc + 0.5
				else
					st.spdAcc = math.max(0, st.spdAcc - 1)
				end
				if st.spdAcc >= 1.5 then hit(st, "Speed Hack", 14, now) st.spdAcc = 0.5 end
			end

			-- NOCLIP: dang di chuyen ma nam trong vat the CanCollide
			if now - st.ncT >= 0.25 and st.ncPos then
				local dtn = now - st.ncT
				local moving = (pos - st.ncPos).Magnitude > 1
				st.ncT, st.ncPos = now, pos
				local inside = false
				local okP, parts = pcall(function()
					return workspace:GetPartBoundsInBox(root.CFrame, Vector3.new(1.4, 2.6, 1), overlapParams)
				end)
				if okP then
					for _, p in ipairs(parts) do
						if p.CanCollide and not p:IsA("Terrain") then inside = true break end
					end
				end
				if inside and moving then
					st.ncAcc = st.ncAcc + dtn
				else
					st.ncAcc = math.max(0, st.ncAcc - dtn * 2)
				end
				if st.ncAcc >= 1 then hit(st, "Noclip", 16, now) st.ncAcc = 0.3 end
			end

			-- FLING / SPIN: xoay cuc nhanh keo dai
			local look = root.CFrame.LookVector
			local yaw = math.atan2(-look.X, -look.Z)
			local dy = (yaw - st.lastYaw + math.pi) % (2 * math.pi) - math.pi
			st.lastYaw = yaw
			local w = math.max(math.abs(dy) / dt, root.AssemblyAngularVelocity.Magnitude)
			if w > 40 or (math.abs(dy) / dt > 14 and root.AssemblyAngularVelocity.Magnitude > 14) then
				st.spinAcc = st.spinAcc + dt
			else
				st.spinAcc = math.max(0, st.spinAcc - dt * 2)
			end
			if st.spinAcc > 2 then hit(st, "Fling / Spin", 16, now) st.spinAcc = 1 end

			-- HITBOX / CHI SO BAT THUONG (2 giay/lan)
			if now - st.hbT >= 2 then
				st.hbT = now
				local s = root.Size
				local head = char:FindFirstChild("Head")
				if s.X > 5 or s.Y > 5 or s.Z > 5 or (head and head:IsA("BasePart") and head.Size.X > 5) then
					hit(st, "Hitbox", 25, now)
				end
				if hum.WalkSpeed >= 80 or hum.JumpPower >= 150 then
					hit(st, "Abnormal Stats", 12, now)
				end
			end
		end

		local function refreshFilters()
			local list = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p.Character then list[#list + 1] = p.Character end
			end
			rayParams.FilterDescendantsInstances = list
			overlapParams.FilterDescendantsInstances = list
		end

		local function clearAll()
			for plr, st in pairs(states) do
				removeMark(st)
				states[plr] = nil
			end
		end

		local acc = 0
		local function stop()
			if conn then conn:Disconnect() conn = nil end
			clearAll()
		end
		local function start()
			if conn then return end
			acc = 0
			conn = RS.Heartbeat:Connect(function(dt)
				acc = acc + dt
				if acc < SCAN then return end
				acc = 0
				local now = os.clock()
				refreshFilters()
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= player then
						local ok2, e2 = pcall(scanPlayer, plr, now)
						if not ok2 then warn("[Puhz CheckHacker] " .. tostring(e2)) end
						local st = states[plr]
						if st then pcall(updateLevel, plr, st) end
					end
				end
			end)
		end

		Players.PlayerRemoving:Connect(function(plr)
			local st = states[plr]
			if st then removeMark(st) states[plr] = nil end
		end)
		gui.Destroying:Connect(function()
			stop()
			marks:Destroy()
		end)

		--==== GIAO DIEN TAB: bang "CCCD" o tren (co tieu de + chuyen trang), chuc nang chia nhom o duoi ====
		local PER, PH, GAP = 4, 168, 6
		local HEAD_H = 26
		local pageIdx = 1
		local refreshUI, lastSig

		local BG_PANEL = Color3.fromRGB(12, 13, 19)
		local BG_HEAD = Color3.fromRGB(24, 26, 36)
		local BG_CARD = Color3.fromRGB(28, 30, 41)

		addLabel(TAB, "Detected Players")
		local panelBox = Instance.new("Frame")
		panelBox.Size = UDim2.new(1, -4, 0, PH)
		panelBox.BackgroundColor3 = BG_PANEL
		panelBox.BorderSizePixel = 0
		panelBox.ClipsDescendants = true
		panelBox.Parent = pages[TAB]
		corner(panelBox, UDim.new(0, 10))
		stroke(panelBox, C_LINE, 1.5)

		-- thanh tieu de: tong so + chuyen trang
		local head = Instance.new("Frame")
		head.Size = UDim2.new(1, 0, 0, HEAD_H)
		head.BackgroundColor3 = BG_HEAD
		head.BorderSizePixel = 0
		head.ZIndex = 2
		head.Parent = panelBox
		local headLine = Instance.new("Frame")
		headLine.Size = UDim2.new(1, 0, 0, 1)
		headLine.Position = UDim2.new(0, 0, 1, -1)
		headLine.BackgroundColor3 = ACCENT
		headLine.BackgroundTransparency = 0.5
		headLine.BorderSizePixel = 0
		headLine.ZIndex = 3
		headLine.Parent = head

		local status = Instance.new("TextLabel")
		status.Size = UDim2.new(1, -96, 1, 0)
		status.Position = UDim2.new(0, 10, 0, 0)
		status.BackgroundTransparency = 1
		status.RichText = true
		status.TextColor3 = C_MUTED
		status.Font = Enum.Font.GothamBold
		status.TextSize = 12
		status.TextXAlignment = Enum.TextXAlignment.Left
		status.ZIndex = 3
		status.Parent = head
		fitText(status, 12)

		local function pageBtn(txt, xOff)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0, 22, 0, 18)
			b.Position = UDim2.new(1, xOff, 0.5, 0)
			b.AnchorPoint = Vector2.new(0, 0.5)
			b.BackgroundColor3 = C_FACE
			b.Text = txt
			b.TextColor3 = TEXT
			b.Font = Enum.Font.GothamBold
			b.TextSize = 12
			b.AutoButtonColor = false
			b.ZIndex = 3
			b.Parent = head
			corner(b, UDim.new(0, 5))
			return b
		end
		local nextBtn = pageBtn(">", -28)
		local prevBtn = pageBtn("<", -82)
		local pageLbl = Instance.new("TextLabel")
		pageLbl.Size = UDim2.new(0, 28, 0, 18)
		pageLbl.Position = UDim2.new(1, -56, 0.5, 0)
		pageLbl.AnchorPoint = Vector2.new(0, 0.5)
		pageLbl.BackgroundTransparency = 1
		pageLbl.TextColor3 = C_MUTED
		pageLbl.Font = Enum.Font.GothamBold
		pageLbl.TextSize = 11
		pageLbl.ZIndex = 3
		pageLbl.Parent = head
		prevBtn.MouseButton1Click:Connect(function() pageIdx = math.max(1, pageIdx - 1) lastSig = nil pcall(refreshUI) end)
		nextBtn.MouseButton1Click:Connect(function() pageIdx = pageIdx + 1 lastSig = nil pcall(refreshUI) end)

		local body = Instance.new("Frame")
		body.Name = "CardArea"
		body.Size = UDim2.new(1, 0, 1, -HEAD_H)
		body.Position = UDim2.new(0, 0, 0, HEAD_H)
		body.BackgroundTransparency = 1
		body.Parent = panelBox

		local function chip(parentF, text, col)
			local c = Instance.new("TextLabel")
			c.AutomaticSize = Enum.AutomaticSize.X
			c.Size = UDim2.new(0, 0, 0, 18)
			c.BackgroundColor3 = col:Lerp(Color3.fromRGB(20, 21, 28), 0.72)
			c.Text = text
			c.TextColor3 = col:Lerp(WHITE, 0.35)
			c.Font = Enum.Font.GothamBold
			c.TextSize = 11
			c.Parent = parentF
			corner(c, UDim.new(0, 9))
			stroke(c, col, 1)
			local pd = Instance.new("UIPadding")
			pd.PaddingLeft = UDim.new(0, 8)
			pd.PaddingRight = UDim.new(0, 8)
			pd.Parent = c
			return c
		end

		local function buildCard(e, y, ph)
			local st, plr = e.st, e.plr
			local col = (st.level == 2) and COL_CHEAT or COL_SUS
			local card = Instance.new("TextButton")
			card.Size = UDim2.new(1, -12, 0, ph)
			card.Position = UDim2.new(0, 6, 0, y)
			card.BackgroundColor3 = BG_CARD
			card.AutoButtonColor = false
			card.Text = ""
			card.ClipsDescendants = true
			card.Parent = body
			corner(card, UDim.new(0, 8))
			stroke(card, C_LINE, 1)

			local accent = Instance.new("Frame") -- vach mau theo muc do o mep trai
			accent.Size = UDim2.new(0, 4, 1, 0)
			accent.BackgroundColor3 = col
			accent.BorderSizePixel = 0
			accent.Parent = card

			local av = math.max(24, ph - 14)
			local avatar = Instance.new("ImageLabel")
			avatar.Size = UDim2.new(0, av, 0, av)
			avatar.Position = UDim2.new(0, 12, 0.5, 0)
			avatar.AnchorPoint = Vector2.new(0, 0.5)
			avatar.BackgroundColor3 = C_EDGE
			avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. plr.UserId .. "&w=150&h=150"
			avatar.Parent = card
			corner(avatar, UDim.new(0, 6))
			stroke(avatar, col, 1.5)

			local x = av + 24
			local lvlTxt = upperU(tr(st.level == 2 and "Cheater" or "Suspicious"))
			local reasons = reasonText(st)

			if ph < 64 then -- the nho (nhieu nguoi): 2 dong gon
				local tag = Instance.new("TextLabel")
				tag.Size = UDim2.new(0, 70, 0, 16)
				tag.Position = UDim2.new(1, -76, 0, 4)
				tag.BackgroundColor3 = col
				tag.Text = lvlTxt
				tag.TextColor3 = Color3.fromRGB(20, 20, 26)
				tag.Font = Enum.Font.GothamBlack
				tag.TextSize = 9
				tag.Parent = card
				corner(tag, UDim.new(0, 8))
				local n = Instance.new("TextLabel")
				n.BackgroundTransparency = 1
				n.RichText = true
				n.Font = Enum.Font.GothamBold
				n.TextColor3 = TEXT
				n.TextXAlignment = Enum.TextXAlignment.Left
				n.TextTruncate = Enum.TextTruncate.AtEnd
				n.Size = UDim2.new(1, -(x + 84), 0, ph * 0.5 - 2)
				n.Position = UDim2.new(0, x, 0, 3)
				n.TextSize = math.clamp(math.floor(ph * 0.3), 10, 13)
				n.Text = esc(plr.DisplayName) .. "  <font color=\"#969BAC\">@" .. esc(plr.Name) .. "</font>"
				n.Parent = card
				local r = Instance.new("TextLabel")
				r.BackgroundTransparency = 1
				r.Font = Enum.Font.GothamMedium
				r.TextColor3 = col:Lerp(WHITE, 0.3)
				r.TextXAlignment = Enum.TextXAlignment.Left
				r.TextTruncate = Enum.TextTruncate.AtEnd
				r.Size = UDim2.new(1, -(x + 8), 0, ph * 0.5 - 4)
				r.Position = UDim2.new(0, x, 0, ph * 0.5)
				r.TextSize = math.clamp(math.floor(ph * 0.26), 9, 12)
				r.Text = reasons
				r.Parent = card
			else -- the lon: kieu CCCD day du
				local n = Instance.new("TextLabel")
				n.BackgroundTransparency = 1
				n.Font = Enum.Font.GothamBold
				n.TextColor3 = TEXT
				n.TextXAlignment = Enum.TextXAlignment.Left
				n.TextTruncate = Enum.TextTruncate.AtEnd
				n.Size = UDim2.new(1, -(x + 110), 0, 20)
				n.Position = UDim2.new(0, x, 0, 8)
				n.TextSize = 17
				n.Text = plr.DisplayName
				n.Parent = card
				local tag = Instance.new("TextLabel")
				tag.Size = UDim2.new(0, 92, 0, 18)
				tag.Position = UDim2.new(1, -98, 0, 8)
				tag.BackgroundColor3 = col
				tag.Text = lvlTxt
				tag.TextColor3 = Color3.fromRGB(20, 20, 26)
				tag.Font = Enum.Font.GothamBlack
				tag.TextSize = 10
				tag.Parent = card
				corner(tag, UDim.new(0, 9))
				local u = Instance.new("TextLabel")
				u.BackgroundTransparency = 1
				u.Font = Enum.Font.GothamMedium
				u.TextColor3 = ACCENT
				u.TextXAlignment = Enum.TextXAlignment.Left
				u.TextTruncate = Enum.TextTruncate.AtEnd
				u.TextSize = 12
				u.Size = UDim2.new(1, -(x + 8), 0, 14)
				u.Position = UDim2.new(0, x, 0, 30)
				u.Text = "@" .. plr.Name .. "   |   ID " .. plr.UserId
				u.Parent = card
				local ln = Instance.new("Frame")
				ln.Size = UDim2.new(1, -(x + 10), 0, 1)
				ln.Position = UDim2.new(0, x, 0, 50)
				ln.BackgroundColor3 = C_LINE
				ln.BorderSizePixel = 0
				ln.Parent = card
				-- moi ly do 1 "chip" rieng, tu xuong dong
				local flow = Instance.new("Frame")
				flow.BackgroundTransparency = 1
				flow.Size = UDim2.new(1, -(x + 10), 1, -58)
				flow.Position = UDim2.new(0, x, 0, 55)
				flow.Parent = card
				local lay = Instance.new("UIListLayout")
				lay.FillDirection = Enum.FillDirection.Horizontal
				lay.Wraps = true
				lay.Padding = UDim.new(0, 4)
				lay.SortOrder = Enum.SortOrder.LayoutOrder
				lay.Parent = flow
				local list = {}
				for k, rr in pairs(st.reasons) do
					if rr.count > 0 then list[#list + 1] = { k = k, n = rr.count } end
				end
				table.sort(list, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.k < b.k end)
				for i, it in ipairs(list) do
					local c = chip(flow, tr(it.k) .. (it.n > 1 and ("  x" .. it.n) or ""), col)
					c.LayoutOrder = i
				end
			end
			card.MouseButton1Click:Connect(function()
				notify(plr.Name .. ": " .. reasons)
			end)
		end

		refreshUI = function()
			local arr, total = {}, 0
			for _, p in ipairs(Players:GetPlayers()) do if p ~= player then total = total + 1 end end
			for plr, st in pairs(states) do
				if st.level > 0 then arr[#arr + 1] = { plr = plr, st = st } end
			end
			table.sort(arr, function(a, b) return a.st.score > b.st.score end)
			local cheat, sus = 0, 0
			for _, e in ipairs(arr) do if e.st.level == 2 then cheat = cheat + 1 else sus = sus + 1 end end
			status.Text = upperU(tr("Scanning")) .. " " .. (conn and total or 0)
				.. '   <font color="' .. hex(COL_SUS) .. '">' .. sus .. " " .. esc(tr("Suspicious")) .. "</font>"
				.. '   <font color="' .. hex(COL_CHEAT) .. '">' .. cheat .. " " .. esc(tr("Cheater")) .. "</font>"

			local nPages = math.max(1, math.ceil(#arr / PER))
			pageIdx = math.clamp(pageIdx, 1, nPages)
			pageLbl.Text = pageIdx .. "/" .. nPages
			prevBtn.Visible, nextBtn.Visible, pageLbl.Visible = nPages > 1, nPages > 1, nPages > 1

			local parts = {}
			for _, e in ipairs(arr) do
				parts[#parts + 1] = e.plr.UserId .. ":" .. e.st.level .. ":" .. reasonText(e.st)
				if showTags or showHL then pcall(updateMark, e.plr, e.st) end
			end
			local sig = curLang .. "|" .. pageIdx .. "|" .. (conn and "1" or "0") .. "|" .. total .. "|" .. table.concat(parts, "|")
			if sig == lastSig then return end
			lastSig = sig

			for _, ch in ipairs(body:GetChildren()) do ch:Destroy() end
			if #arr == 0 then
				local e = Instance.new("TextLabel")
				e.Size = UDim2.new(1, 0, 1, 0)
				e.BackgroundTransparency = 1
				e.Text = tr("No suspicious players")
				e.TextColor3 = C_MUTED
				e.Font = Enum.Font.GothamMedium
				e.TextSize = 13
				e.Parent = body
				return
			end
			-- chia khung: 1 nguoi -> 1 the lon, 2 nguoi -> 2 phan, 3 nguoi -> 3 phan ...
			local first = (pageIdx - 1) * PER
			local count = math.min(PER, #arr - first)
			local ph = (PH - HEAD_H - 12 - GAP * (count - 1)) / count
			for k = 1, count do
				buildCard(arr[first + k], 6 + (k - 1) * (ph + GAP), ph)
			end
		end

		--==== CHUC NANG: chia nhom ro rang ====
		addLabel(TAB, "Detection")
		addToggle(TAB, "Auto Check", function(on) if on then start() else stop() end end, true)
		addQuickToggle(TAB, "Auto Check")
		addCycle(TAB, "Sensitivity", SENS, sensIdx, function(_, i) sensIdx = i end)
		addToggle(TAB, "Alert on Detect", function(on) alertOn = on end, true, true)

		addLabel(TAB, "Display")
		addToggle(TAB, "Show Tags", function(on)
			showTags = on
			for plr, st in pairs(states) do if not on then removeMark(st) end updateMark(plr, st) end
		end, true, true)
		addToggle(TAB, "Highlight", function(on)
			showHL = on
			for plr, st in pairs(states) do updateMark(plr, st) end
		end, true, true)

		addLabel(TAB, "Actions")
		addButton(TAB, "Clear Marks", function()
			clearAll()
			lastSig = nil
			refreshUI()
		end)
		addButton(TAB, "Copy Report", function()
			local lines = {}
			for plr, st in pairs(states) do
				if st.level > 0 then
					lines[#lines + 1] = plr.Name .. " (" .. plr.UserId .. ") [" .. (st.level == 2 and "Cheater" or "Suspicious") .. "] " .. reasonText(st)
				end
			end
			local txt = (#lines > 0) and table.concat(lines, "\n") or "No suspicious players"
			if setclipboard then
				pcall(setclipboard, txt)
				notify(tr("Copied!"))
			else
				notify(tr("Not supported"))
			end
		end)

		reg(function() lastSig = nil pcall(refreshUI) end)
		spawn_(function()
			while gui.Parent do
				wait_(1)
				pcall(refreshUI)
			end
		end)
	end


	--==================== ANTI CHEAT ====================
	do
		local TAB = "Anti Cheat"

		addLabel(TAB, "Protection")

		-- ---- CHONG TANG HINH: hien lai nguoi choi bi lam trong suot ----
		U.safe("AntiInvisible", function()
			local on = false
			local saved = setmetatable({}, { __mode = "k" })
			local acc = 0
			local function restore()
				for p, v in pairs(saved) do
					if p and p.Parent then p.Transparency = v end
				end
				saved = setmetatable({}, { __mode = "k" })
			end
			U.keep(RS.Heartbeat:Connect(function(dt)
				if not on then return end
				acc = acc + dt
				if acc < 0.4 then return end
				acc = 0
				for _, plr in ipairs(Players:GetPlayers()) do
					local ch = plr ~= player and plr.Character
					if ch then
						local hidden = {}
						for _, p in ipairs(ch:GetChildren()) do
							if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Transparency >= 0.9 then
								hidden[#hidden + 1] = p
							end
						end
						if #hidden >= 3 then -- >=3 bo phan than bi an => tang hinh that (khong phai headless)
							for _, p in ipairs(hidden) do
								if saved[p] == nil then saved[p] = p.Transparency end
								p.Transparency = 0
							end
						end
					end
				end
			end))
			U.restores[#U.restores + 1] = function() on = false restore() end
			addToggle(TAB, "Anti Invisible", function(v) on = v if not v then restore() end end, true)
			addQuickToggle(TAB, "Anti Invisible")
		end)

		-- ---- CHONG VOID: khong chet vi roi void ----
		U.safe("AntiVoid", function()
			local on = false
			local lastSafe, acc, cool = nil, 0, 0
			local function spawnCF()
				local s = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
				return s and (s.CFrame + Vector3.new(0, 5, 0)) or CFrame.new(0, 100, 0)
			end
			U.keep(RS.Heartbeat:Connect(function(dt)
				if not on or U.voidHold then return end
				local root, hum = U.root(), U.hum()
				if not (root and hum) or hum.Health <= 0 then lastSafe = nil return end
				local y = root.Position.Y
				local vy = root.AssemblyLinearVelocity.Y
				local dY = U.voidY()
				if y < dY + 80 or (lastSafe and y < lastSafe.Position.Y - 250 and vy < -60) then
					if os.clock() > cool then
						cool = os.clock() + 1
						notify(tr("Anti Void"))
					end
					root.AssemblyLinearVelocity = Vector3.zero
					root.CFrame = (lastSafe or spawnCF()) + Vector3.new(0, 3, 0)
					return
				end
				acc = acc + dt
				if acc >= 0.25 and hum.FloorMaterial ~= Enum.Material.Air and y > dY + 150 then
					acc = 0
					lastSafe = root.CFrame
				end
			end))
			addToggle(TAB, "Anti Void", function(v) on = v lastSafe = nil end, true)
			addQuickToggle(TAB, "Anti Void")
		end)

		-- ---- CHONG FLING: tat va cham voi nguoi khac + tra ve cho cu neu bi quang ----
		U.safe("AntiFling", function()
			local AF_SPEED_LIMIT, AF_SPIN_LIMIT = 150, 50
			local afOn = false
			local origCollide = {}
			local lastSafe, lastStamp = nil, 0
			local function restoreCollide()
				for part, v in pairs(origCollide) do
					if part and part.Parent then part.CanCollide = v end
				end
				origCollide = {}
			end
			U.keep(RS.Stepped:Connect(function()
				if not afOn then return end
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= player and plr.Character then
						for _, part in ipairs(plr.Character:GetDescendants()) do
							if part:IsA("BasePart") then
								if origCollide[part] == nil then origCollide[part] = part.CanCollide end
								part.CanCollide = false
							end
						end
					end
				end
			end))
			U.keep(RS.Heartbeat:Connect(function()
				if not afOn or U.voidHold then return end
				local hrp = U.root()
				if not hrp then lastSafe = nil return end
				local v = hrp.AssemblyLinearVelocity
				local flat = Vector3.new(v.X, 0, v.Z).Magnitude
				local spin = hrp.AssemblyAngularVelocity.Magnitude
				if flat > AF_SPEED_LIMIT or spin > AF_SPIN_LIMIT or math.abs(v.Y) > 400 then
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					if lastSafe then hrp.CFrame = lastSafe end
				else
					local now = tick()
					if now - lastStamp > 0.15 then
						lastStamp = now
						lastSafe = hrp.CFrame
					end
				end
			end))
			U.restores[#U.restores + 1] = function() afOn = false restoreCollide() end
			addToggle(TAB, "Anti Fling", function(v) afOn = v lastSafe = nil if not v then restoreCollide() end end, true)
			addQuickToggle(TAB, "Anti Fling")
		end)

		-- ---- CHONG CRASH (phia client): gioi han spam hieu ung / am thanh / lag dot ngot ----
		U.safe("AntiCrash", function()
			local on = false
			local recent, count, acc = {}, 0, 0
			local EFFECTS = { ParticleEmitter = true, Explosion = true, Fire = true, Smoke = true, Sparkles = true, Trail = true, Beam = true, Sound = true }
			U.keep(workspace.DescendantAdded:Connect(function(d)
				if not on then return end
				count = count + 1
				if EFFECTS[d.ClassName] then
					if #recent < 1500 then recent[#recent + 1] = d end
					pcall(function()
						if d:IsA("Sound") then
							if d.Volume > 3 then d.Volume = 3 end
						elseif d:IsA("ParticleEmitter") then
							if d.Rate > 40 then d.Rate = 40 end
						elseif d:IsA("Explosion") then
							d.BlastPressure = 0
							d.DestroyJointRadiusPercent = 0
						end
					end)
				end
			end))
			local lowFps = 0
			U.keep(RS.Heartbeat:Connect(function(dt)
				if not on then return end
				acc = acc + dt
				if dt > 0.12 then lowFps = lowFps + dt else lowFps = math.max(0, lowFps - dt) end
				if acc >= 1 then
					acc = 0
					if count > 600 and #recent > 0 then -- bao dong: qua nhieu hieu ung moi sinh ra trong 1 giay
						for _, d in ipairs(recent) do pcall(function() d:Destroy() end) end
						notify(tr("Anti Crash"))
					end
					recent, count = {}, 0
				end
				if lowFps > 3 then -- FPS tut nghiem trong: ha do hoa, tat hieu ung
					lowFps = 0
					pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
					for _, d in ipairs(workspace:GetDescendants()) do
						if d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
							pcall(function() d.Enabled = false end)
						end
					end
					notify(tr("Anti Crash"))
				end
			end))
			addToggle(TAB, "Anti Crash", function(v) on = v recent, count = {}, 0 end, true)
		end)

		-- ---- CHONG HACKER BAM THEO: dua "moi" xuong sat do cao void ----
		-- Khi nguoi bi Check Hacker danh dau cu bam sat ban, ban tu dich chuyen den sat do cao bi void giet va dung yen (neo).
		-- Hacker dich chuyen / bay theo se roi qua do cao void va chet. Het bam theo (hoac sau 10 giay) -> tu ve cho cu.
		addLabel(TAB, "Counter Cheater")
		U.safe("AntiCheaterTele", function()
			local on = false
			local near, acc = 0, 0
			local bait = nil
			local function follower(maxD)
				local st = CHAPI.states
				local root = U.root()
				if not (st and root) then return nil end
				for plr, s in pairs(st) do
					if s.level and s.level >= 1 then
						local r = U.root(plr)
						if r and (r.Position - root.Position).Magnitude < maxD then return plr end
					end
				end
				return nil
			end
			local function release()
				if not bait then return end
				local root, hum = U.root(), U.hum()
				if root then root.Anchored = false end
				if hum then hum.PlatformStand = false end
				U.voidHold = false
				if root then U.tp(bait.back) end
				bait = nil
				near = 0
			end
			U.keep(RS.Heartbeat:Connect(function(dt)
				if not on then return end
				acc = acc + dt
				if acc < 0.2 then return end
				local step = acc
				acc = 0
				local root, hum = U.root(), U.hum()
				if not (root and hum) or hum.Health <= 0 then
					bait, near = nil, 0
					U.voidHold = false
					return
				end
				if bait then
					if follower(20) then bait.gone = 0 else bait.gone = bait.gone + step end
					if bait.gone >= 2.5 or os.clock() - bait.t > 10 then release() end
				else
					if follower(14) then near = near + step else near = math.max(0, near - step) end
					if near >= 2 then
						local dY = U.voidY()
						if dY < -20000 or dY > -50 then near = 0 return end -- game khong dung do cao void chuan: khong bay
						bait = { back = root.CFrame, t = os.clock(), gone = 0 }
						U.voidHold = true
						root.AssemblyLinearVelocity = Vector3.zero
						root.CFrame = CFrame.new(root.Position.X, dY + 8, root.Position.Z)
						root.Anchored = true
						notify(tr("Anti Cheater Tele"))
					end
				end
			end))
			U.restores[#U.restores + 1] = function() on = false release() end
			addToggle(TAB, "Anti Cheater Tele", function(v) on = v if not v then release() end end, true)
		end)

		-- ---- BAO VE CHAT: chong spam + chong chat 18+ (an tin nhan, khong xoa tai khoan) ----
		addLabel(TAB, "Chat Protection")
		U.safe("ChatGuard", function()
			local TCS = game:GetService("TextChatService")
			local spamOn, badOn = false, false
			local hist = {}

			-- DANH SACH TU CAM (sua o day). STRICT: khop nguyen tu, dung dau. LOOSE: khop khong dau, ca khi viet lien.
			local STRICT = { ["lọ"] = true, ["nắc"] = true, ["lồn"] = true, ["cặc"] = true, ["buồi"] = true, ["địt"] = true, ["đụ"] = true }
			local LOOSE = { ["bucu"] = true, ["bulon"] = true, ["ditme"] = true, ["ditcon"] = true }

			local MAP = {}
			local function addMap(base, chars)
				for _, cp in utf8.codes(chars) do MAP[cp] = base end
			end
			addMap("a", "àáảãạăằắẳẵặâầấẩẫậÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬ")
			addMap("e", "èéẻẽẹêềếểễệÈÉẺẼẸÊỀẾỂỄỆ")
			addMap("i", "ìíỉĩịÌÍỈĨỊ")
			addMap("o", "òóỏõọôồốổỗộơờớởỡợÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢ")
			addMap("u", "ùúủũụưừứửữựÙÚỦŨỤƯỪỨỬỮỰ")
			addMap("y", "ỳýỷỹỵỲÝỶỸỴ")
			addMap("d", "đĐ")

			local function lowerCp(cp)
				if cp >= 65 and cp <= 90 then return cp + 32 end
				if cp >= 0xC0 and cp <= 0xDE and cp ~= 0xD7 then return cp + 32 end
				if cp >= 0x100 and cp <= 0x17F and cp % 2 == 0 then return cp + 1 end
				if cp == 0x1A0 or cp == 0x1AF then return cp + 1 end
				if cp >= 0x1EA0 and cp <= 0x1EF8 and cp % 2 == 0 then return cp + 1 end
				return cp
			end
			local function isSep(cp)
				if cp < 128 then return not ((cp >= 48 and cp <= 57) or (cp >= 65 and cp <= 90) or (cp >= 97 and cp <= 122)) end
				return false
			end
			local function words(s, folded)
				local out, cur = {}, {}
				local function flush()
					if #cur > 0 then out[#out + 1] = table.concat(cur) cur = {} end
				end
				local okU = pcall(function()
					for _, cp in utf8.codes(s) do
						if isSep(cp) then
							flush()
						else
							local lc = lowerCp(cp)
							if folded and MAP[cp] then cur[#cur + 1] = MAP[cp]
							else cur[#cur + 1] = utf8.char(lc) end
						end
					end
				end)
				flush()
				return out
			end
			local function isBad(text)
				local w1 = words(text, false)
				for _, w in ipairs(w1) do if STRICT[w] then return true end end
				local w2 = words(text, true)
				for i, w in ipairs(w2) do
					if LOOSE[w] then return true end
					if w2[i + 1] and LOOSE[w .. w2[i + 1]] then return true end
				end
				return false
			end

			local function handler(msg)
				local props = Instance.new("TextChatMessageProperties")
				local src = msg.TextSource
				if not src or src.UserId == player.UserId then return props end
				local uid, now = src.UserId, os.clock()
				local h = hist[uid]
				if not h then h = { t = {}, mute = 0, last = "", rep = 0, lastT = 0 } hist[uid] = h end
				local hide = false
				if badOn and isBad(msg.Text or "") then hide = true end
				if spamOn then
					if now < h.mute then
						hide = true
					else
						local keepT = {}
						for _, tt in ipairs(h.t) do if now - tt < 6 then keepT[#keepT + 1] = tt end end
						keepT[#keepT + 1] = now
						h.t = keepT
						local same = (msg.Text == h.last) and (now - h.lastT < 20)
						h.rep = same and (h.rep + 1) or 0
						h.last, h.lastT = msg.Text, now
						if #keepT >= 5 or h.rep >= 2 then
							h.mute = now + 60 -- bo qua nguoi nay 60 giay
							hide = true
						end
					end
				end
				if hide then
					props.Text = ""
					props.PrefixText = ""
				end
				return props
			end

			local hooked = false
			local function hook()
				if hooked then return true end
				local okV, ver = pcall(function() return TCS.ChatVersion end)
				if okV and ver ~= Enum.ChatVersion.TextChatService then
					notify(tr("Needs TextChatService"))
					return false
				end
				local okS = pcall(function() TCS.OnIncomingMessage = handler end)
				hooked = okS
				if not okS then notify(tr("Not supported")) end
				return okS
			end
			U.restores[#U.restores + 1] = function() spamOn, badOn = false, false end
			addToggle(TAB, "Anti Spam Chat", function(v) spamOn = v if v then hook() end end, true)
			addToggle(TAB, "Anti 18+", function(v) badOn = v if v then hook() end end, true)
		end)
	end


	--==================== VISUAL (ESP) ====================
	do
		local TAB = "Visual"
		U.safe("Visual", function()
			local boxOn, nameOn, distOn, hpOn, skelOn, outOn = false, false, false, false, false, false
			local maxDist = 2000
			local folder = Instance.new("Folder")
			folder.Name = "PuhzESP"
			folder.Parent = gui
			local hlFolder = Instance.new("Folder")
			hlFolder.Name = "PuhzOutline"
			hlFolder.Parent = parent
			U.restores[#U.restores + 1] = function() hlFolder:Destroy() end

			local R15 = {
				{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
				{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
				{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
				{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
				{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
			}
			local R6 = {
				{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
				{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
			}

			local P, HL = {}, {}

			local function ensure(plr)
				local d = P[plr]
				if d then return d end
				d = { lines = {}, dots = {} }
				local box = Instance.new("Frame")
				box.BackgroundTransparency = 1
				box.BorderSizePixel = 0
				box.Visible = false
				box.Parent = folder
				d.box = box
				d.boxStroke = stroke(box, WHITE, 1.5)
				local label = Instance.new("TextLabel")
				label.AnchorPoint = Vector2.new(0.5, 1)
				label.Size = UDim2.fromOffset(220, 32)
				label.BackgroundTransparency = 1
				label.Font = Enum.Font.GothamBold
				label.TextSize = 12
				label.TextColor3 = WHITE
				label.TextStrokeTransparency = 0.35
				label.Visible = false
				label.Parent = folder
				d.label = label
				local hb = Instance.new("Frame")
				hb.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
				hb.BorderSizePixel = 0
				hb.Visible = false
				hb.Parent = folder
				d.hpBack = hb
				local hf = Instance.new("Frame")
				hf.AnchorPoint = Vector2.new(0, 1)
				hf.Position = UDim2.new(0, 0, 1, 0)
				hf.BorderSizePixel = 0
				hf.Parent = hb
				d.hpFill = hf
				P[plr] = d
				return d
			end

			local function hideAll(d)
				d.box.Visible = false
				d.label.Visible = false
				d.hpBack.Visible = false
				for _, l in ipairs(d.lines) do l.Visible = false end
				for _, x in ipairs(d.dots) do x.Visible = false end
			end

			local function poolLine(d, i)
				local f = d.lines[i]
				if f then return f end
				f = Instance.new("Frame")
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.BorderSizePixel = 0
				f.Visible = false
				f.Parent = folder
				d.lines[i] = f
				return f
			end
			local function poolDot(d, i)
				local f = d.dots[i]
				if f then return f end
				f = Instance.new("Frame")
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Size = UDim2.fromOffset(6, 6)
				f.BorderSizePixel = 0
				f.Visible = false
				f.Parent = folder
				corner(f, UDim.new(1, 0))
				d.dots[i] = f
				return f
			end

			local function removePlayer(plr)
				local d = P[plr]
				if d then
					d.box:Destroy() d.label:Destroy() d.hpBack:Destroy()
					for _, l in ipairs(d.lines) do l:Destroy() end
					for _, x in ipairs(d.dots) do x:Destroy() end
					P[plr] = nil
				end
				if HL[plr] then HL[plr]:Destroy() HL[plr] = nil end
			end
			U.keep(Players.PlayerRemoving:Connect(removePlayer))

			U.keep(RS.RenderStepped:Connect(function()
				local any = boxOn or nameOn or distOn or hpOn or skelOn
				local cam = workspace.CurrentCamera
				local col = U.espColor()
				local myRoot = U.root()
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= player then
						local ch = plr.Character
						local hum = ch and ch:FindFirstChildOfClass("Humanoid")
						local root = ch and ch:FindFirstChild("HumanoidRootPart")
						local alive = hum ~= nil and root ~= nil and hum.Health > 0

						-- vien nguoi choi (Highlight)
						if outOn and alive then
							local h = HL[plr]
							if not h or h.Adornee ~= ch then
								if h then h:Destroy() end
								h = Instance.new("Highlight")
								h.FillTransparency = 1
								h.OutlineTransparency = 0
								h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
								h.Adornee = ch
								h.Parent = hlFolder
								HL[plr] = h
							end
							h.OutlineColor = col
						elseif HL[plr] then
							HL[plr]:Destroy()
							HL[plr] = nil
						end

						local d = P[plr]
						if not any or not alive or not cam then
							if d then hideAll(d) end
						else
							local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 0
							if dist > maxDist then
								if d then hideAll(d) end
							else
								d = ensure(plr)
								local top = cam:WorldToViewportPoint(root.Position + Vector3.new(0, 2.8, 0))
								local bot = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3.1, 0))
								if top.Z > 0 and bot.Z > 0 then
									local h = math.abs(bot.Y - top.Y)
									local w = h * 0.55
									local cx = (top.X + bot.X) / 2
									local y0 = math.min(top.Y, bot.Y)

									d.box.Visible = boxOn
									if boxOn then
										d.box.Position = UDim2.fromOffset(cx - w / 2, y0)
										d.box.Size = UDim2.fromOffset(w, h)
										d.boxStroke.Color = col
									end

									-- chu: ten | khoang cach | mau
									if nameOn or distOn or hpOn then
										local parts = {}
										if nameOn then parts[#parts + 1] = plr.DisplayName end
										if distOn then parts[#parts + 1] = math.floor(dist) .. "m" end
										local txt = table.concat(parts, "  |  ")
										if hpOn then
											txt = txt .. ((txt ~= "") and "\n" or "") .. "HP " .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth)
										end
										d.label.Text = txt
										d.label.TextColor3 = col
										d.label.Position = UDim2.fromOffset(cx, y0 - 2)
										d.label.Visible = true
									else
										d.label.Visible = false
									end

									-- thanh mau ben trai khung
									if hpOn then
										local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
										d.hpBack.Position = UDim2.fromOffset(cx - w / 2 - 7, y0)
										d.hpBack.Size = UDim2.fromOffset(4, h)
										d.hpFill.Size = UDim2.new(1, 0, ratio, 0)
										d.hpFill.BackgroundColor3 = Color3.fromHSV(ratio * 0.33, 1, 1)
										d.hpBack.Visible = true
									else
										d.hpBack.Visible = false
									end
								else
									d.box.Visible = false
									d.label.Visible = false
									d.hpBack.Visible = false
								end

								-- khung xuong + khop
								if skelOn then
									local bones = (ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("LowerTorso")) and R15 or R6
									local nd = 0
									for i, pair in ipairs(bones) do
										local a, b = ch:FindFirstChild(pair[1]), ch:FindFirstChild(pair[2])
										local f = poolLine(d, i)
										if a and b then
											local pa = cam:WorldToViewportPoint(a.Position)
											local pb = cam:WorldToViewportPoint(b.Position)
											if pa.Z > 0 and pb.Z > 0 then
												local dx, dy = pb.X - pa.X, pb.Y - pa.Y
												f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 2)
												f.Position = UDim2.fromOffset((pa.X + pb.X) / 2, (pa.Y + pb.Y) / 2)
												f.Rotation = math.deg(math.atan2(dy, dx))
												f.BackgroundColor3 = col
												f.Visible = true
												if i == 1 then
													nd = nd + 1
													local dt0 = poolDot(d, nd)
													dt0.Position = UDim2.fromOffset(pa.X, pa.Y)
													dt0.BackgroundColor3 = WHITE
													dt0.Visible = true
												end
												nd = nd + 1
												local dt1 = poolDot(d, nd)
												dt1.Position = UDim2.fromOffset(pb.X, pb.Y)
												dt1.BackgroundColor3 = WHITE
												dt1.Visible = true
											else
												f.Visible = false
											end
										else
											f.Visible = false
										end
									end
									for i = #bones + 1, #d.lines do d.lines[i].Visible = false end
									for i = nd + 1, #d.dots do d.dots[i].Visible = false end
								else
									for _, l in ipairs(d.lines) do l.Visible = false end
									for _, x in ipairs(d.dots) do x.Visible = false end
								end
							end
						end
					end
				end
			end))

			addLabel(TAB, "Visual Options")
			addToggle(TAB, "Box ESP", function(on) boxOn = on end)
			addToggle(TAB, "Name ESP", function(on) nameOn = on end)
			addToggle(TAB, "Distance ESP", function(on) distOn = on end)
			addToggle(TAB, "Health ESP", function(on) hpOn = on end)
			addToggle(TAB, "Skeleton ESP", function(on) skelOn = on end)
			addToggle(TAB, "Player Outline", function(on) outOn = on end)
			addLabel(TAB, "Range")
			addSlider(TAB, "ESP Distance", 100, 5000, 2000, 50, { 500, 1000, 2000, 5000 }, function(v) maxDist = v end)
		end)
	end


	--==================== TELEPORT ====================
	do
		local TAB = "Teleport"
		U.safe("Teleport", function()
			local selPlr = nil
			local saved = nil
			local mode = nil

			-- ---- BANG CHON MUC TIEU ----
			addLabel(TAB, "Target")
			local pickBox = Instance.new("Frame")
			pickBox.Size = UDim2.new(1, -4, 0, 130)
			pickBox.BackgroundColor3 = Color3.fromRGB(14, 15, 21)
			pickBox.BorderSizePixel = 0
			pickBox.Parent = pages[TAB]
			corner(pickBox, UDim.new(0, 10))
			stroke(pickBox, C_LINE, 1.5)
			local pickScroll = Instance.new("ScrollingFrame")
			pickScroll.Size = UDim2.new(1, -10, 1, -10)
			pickScroll.Position = UDim2.new(0, 5, 0, 5)
			pickScroll.BackgroundTransparency = 1
			pickScroll.BorderSizePixel = 0
			pickScroll.ScrollBarThickness = 3
			pickScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
			pickScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
			pickScroll.Parent = pickBox
			local pickLay = Instance.new("UIListLayout")
			pickLay.Padding = UDim.new(0, 3)
			pickLay.SortOrder = Enum.SortOrder.LayoutOrder
			pickLay.Parent = pickScroll

			local lastSig = nil
			local function refreshPick()
				if selPlr and selPlr.Parent ~= Players then selPlr = nil end
				local list = {}
				for _, p in ipairs(Players:GetPlayers()) do if p ~= player then list[#list + 1] = p end end
				table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
				local ids = {}
				for _, p in ipairs(list) do ids[#ids + 1] = p.UserId end
				local sig = curLang .. "|" .. (selPlr and selPlr.UserId or 0) .. "|" .. table.concat(ids, ",")
				if sig == lastSig then return end
				lastSig = sig
				for _, ch in ipairs(pickScroll:GetChildren()) do
					if ch:IsA("GuiObject") then ch:Destroy() end
				end
				local function row(txt, plr, order)
					local sel = (selPlr == plr)
					local b = Instance.new("TextButton")
					b.Size = UDim2.new(1, -6, 0, 26)
					b.LayoutOrder = order
					b.BackgroundColor3 = sel and ACCENT:Lerp(Color3.fromRGB(20, 21, 30), 0.5) or C_FACE
					b.AutoButtonColor = false
					b.Text = txt
					b.TextColor3 = sel and WHITE or TEXT
					b.Font = Enum.Font.GothamMedium
					b.TextSize = 12
					b.TextXAlignment = Enum.TextXAlignment.Left
					b.TextTruncate = Enum.TextTruncate.AtEnd
					b.Parent = pickScroll
					corner(b, UDim.new(0, 6))
					if sel then stroke(b, ACCENT, 1) end
					local pd = Instance.new("UIPadding")
					pd.PaddingLeft = UDim.new(0, 10)
					pd.Parent = b
					b.MouseButton1Click:Connect(function()
						selPlr = plr
						lastSig = nil
						refreshPick()
					end)
				end
				row(tr("Auto (Nearest)"), nil, 0)
				for i, p in ipairs(list) do
					row(p.DisplayName .. "  (@" .. p.Name .. ")", p, i)
				end
			end
			reg(function() lastSig = nil pcall(refreshPick) end)
			spawn_(function()
				while gui.Parent do
					wait_(1.5)
					pcall(refreshPick)
				end
			end)

			local function getTarget()
				if selPlr and selPlr.Parent == Players then
					local r = U.root(selPlr)
					if r then return selPlr, r end
					return nil
				end
				local me = U.root()
				if not me then return nil end
				local best, bd, br
				for _, p in ipairs(U.alivePlayers()) do
					local r = U.root(p)
					local d = (r.Position - me.Position).Magnitude
					if not bd or d < bd then best, bd, br = p, d, r end
				end
				return best, br
			end

			-- ---- THONG SO ----
			local radiusS, intervalS, orbitS, behindS, leadS, feetS

			-- ---- CHE DO (chi 1 che do chay tai 1 thoi diem) ----
			local modeSet = {}
			local function setMode(name, on)
				if on then
					mode = name
					for n, st in pairs(modeSet) do
						if n ~= name then st(false) end
					end
				elseif mode == name then
					mode = nil
				end
			end
			local acc, ang = 0, 0
			U.keep(RS.Heartbeat:Connect(function(dt)
				if not mode then return end
				local me = U.root()
				local hum = U.hum()
				if not me or not hum or hum.Health <= 0 then return end
				if mode == "Return To Saved" then
					acc = acc + dt
					if acc >= intervalS.get() then
						acc = 0
						if saved and (me.Position - saved.Position).Magnitude > 4 then U.tp(saved) end
					end
					return
				end
				local plr, tr0 = getTarget()
				if not tr0 then return end
				local tp = tr0.Position
				if mode == "Random Around" then
					acc = acc + dt
					if acc >= intervalS.get() then
						acc = 0
						local a = math.random() * math.pi * 2
						local r = radiusS.get() * (0.4 + 0.6 * math.random())
						local pos = tp + Vector3.new(math.cos(a) * r, math.random() * 2, math.sin(a) * r)
						U.tp(CFrame.lookAt(pos, Vector3.new(tp.X, pos.Y, tp.Z)))
					end
				elseif mode == "Behind Target" then
					local back = tp - tr0.CFrame.LookVector * behindS.get()
					U.tp(CFrame.lookAt(back, Vector3.new(tp.X, back.Y, tp.Z)))
				elseif mode == "Orbit Target" then
					ang = (ang + orbitS.get() * dt) % (math.pi * 2)
					local r = radiusS.get()
					local pos = tp + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
					U.tp(CFrame.lookAt(pos, Vector3.new(tp.X, pos.Y, tp.Z)))
				elseif mode == "At Feet" then
					U.tp(CFrame.new(tp + Vector3.new(0, feetS.get(), 0)))
				elseif mode == "Lead Target" then
					local v = tr0.AssemblyLinearVelocity
					local flat = Vector3.new(v.X, 0, v.Z)
					local ahead
					if flat.Magnitude > 1 then
						ahead = flat * leadS.get() + flat.Unit * 3
					else
						ahead = tr0.CFrame.LookVector * 4
					end
					local pos = tp + ahead
					U.tp(CFrame.lookAt(pos, Vector3.new(tp.X, pos.Y, tp.Z)))
				end
			end))

			addLabel(TAB, "Teleport Modes")
			for _, name in ipairs({ "Random Around", "Behind Target", "Orbit Target", "At Feet", "Lead Target", "Return To Saved" }) do
				local _, set = addToggle(TAB, name, function(on) setMode(name, on) end)
				modeSet[name] = set
			end
			U.restores[#U.restores + 1] = function() mode = nil end

			addLabel(TAB, "Tune")
			radiusS = addSlider(TAB, "Tele Radius", 3, 80, 12, 1, { 6, 12, 25, 50 })
			intervalS = addSlider(TAB, "Tele Interval (s)", 0.1, 5, 0.8, 0.1, { 0.2, 0.5, 1, 3 })
			orbitS = addSlider(TAB, "Orbit Speed", 0.5, 12, 3, 0.5, { 1, 3, 6, 10 })
			behindS = addSlider(TAB, "Behind Distance", 2, 25, 5, 1, { 3, 5, 10, 20 })
			leadS = addSlider(TAB, "Lead Time (s)", 0.1, 2.5, 0.6, 0.1, { 0.3, 0.6, 1, 2 })
			feetS = addSlider(TAB, "Feet Offset", -6, 3, -2, 0.5, { -4, -2, 0, 2 })

			addLabel(TAB, "Saved Position")
			addButton(TAB, "Save Position", function()
				local r = U.root()
				if r then
					saved = r.CFrame
					notify(tr("Position Saved!"))
				end
			end)
			addButton(TAB, "Tele to Saved", function()
				if saved then U.tp(saved) else notify(tr("No saved position")) end
			end)
		end)
	end


	--==================== RUNNER ====================
	do
		local TAB = "Runner"

		addLabel(TAB, "Movement")

		-- ---- SPEED / JUMP ----
		U.safe("Speed/Jump", function()
			local speedOn, jumpOn = false, false
			local speedS, jumpS
			local cur, oWS, oJP, oUJP = nil, 16, 50, true
			local function restoreMove()
				if cur and cur.Parent then
					if not speedOn then cur.WalkSpeed = oWS end
					if not jumpOn then
						cur.JumpPower = oJP
						cur.UseJumpPower = oUJP
					end
				end
			end
			U.keep(RS.Heartbeat:Connect(function()
				local h = U.hum()
				if not h then return end
				if h ~= cur then
					cur = h
					oWS, oJP, oUJP = h.WalkSpeed, h.JumpPower, h.UseJumpPower
				end
				if speedOn then h.WalkSpeed = speedS.get() end
				if jumpOn then
					h.UseJumpPower = true
					h.JumpPower = jumpS.get()
				end
			end))
			U.restores[#U.restores + 1] = function() speedOn, jumpOn = false, false restoreMove() end

			addToggle(TAB, "Speed", function(on)
				speedOn = on
				if on then
					local h = U.hum()
					if h and h == cur then oWS = h.WalkSpeed end
				else
					restoreMove()
				end
			end)
			addQuickToggle(TAB, "Speed")
			speedS = addSlider(TAB, "Walk Speed", 16, 300, 50, 1, { 16, 50, 100, 200 })

			addToggle(TAB, "Jump Power", function(on)
				jumpOn = on
				if on then
					local h = U.hum()
					if h and h == cur then oJP, oUJP = h.JumpPower, h.UseJumpPower end
				else
					restoreMove()
				end
			end)
			addQuickToggle(TAB, "Jump Power")
			jumpS = addSlider(TAB, "Jump Power", 50, 350, 100, 1, { 50, 100, 150, 250 })
		end)

		-- ---- GRAVITY ----
		U.safe("Gravity", function()
			local gOn, gOrig, gS = false, workspace.Gravity, nil
			U.restores[#U.restores + 1] = function() if gOn then workspace.Gravity = gOrig end end
			addToggle(TAB, "Gravity", function(on)
				gOn = on
				if on then
					gOrig = workspace.Gravity
					workspace.Gravity = gS.get()
				else
					workspace.Gravity = gOrig
				end
			end)
			gS = addSlider(TAB, "Gravity", 0, 400, 196, 1, { 196, 100, 50, 10 }, function(v)
				if gOn then workspace.Gravity = v end
			end)
		end)

		-- ---- DI TREN TUONG: cham tuong thi leo / bo doc theo be mat tuong ----
		U.safe("WallWalk", function()
			local on = false
			local sS
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			U.keep(RS.Heartbeat:Connect(function()
				if not on then return end
				local hum, hrp = U.hum(), U.root()
				if not (hum and hrp) then return end
				local dir = hum.MoveDirection
				if dir.Magnitude < 0.1 then return end
				rp.FilterDescendantsInstances = { player.Character }
				local hit = workspace:Raycast(hrp.Position, dir.Unit * 3, rp)
				if hit and hit.Instance.CanCollide and math.abs(hit.Normal.Y) < 0.6 then
					local n = hit.Normal
					local tang = dir - n * dir:Dot(n)
					hrp.AssemblyLinearVelocity = tang * hum.WalkSpeed + Vector3.new(0, sS.get(), 0) - n * 4
					hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position - Vector3.new(n.X, 0, n.Z))
				end
			end))
			addToggle(TAB, "Wall Walk", function(v) on = v end)
			addQuickToggle(TAB, "Wall Walk")
			sS = addSlider(TAB, "Wall Speed", 10, 120, 40, 1, { 20, 40, 70, 100 })
		end)

		-- ---- DICH CHUYEN NHANH ----
		addLabel(TAB, "Teleport Tools")
		U.safe("RunnerTele", function()
			local rangeS
			local voidPlat, voidBack = nil, nil

			addButton(TAB, "Tele Random Player", function()
				local list = U.alivePlayers()
				if #list == 0 then notify(tr("No player found")) return end
				local p = list[math.random(1, #list)]
				U.tp(U.root(p).CFrame * CFrame.new(math.random(-4, 4), 0, math.random(-4, 4)))
			end)

			addButton(TAB, "Tele Random Map", function()
				local me = U.root()
				if not me then return end
				local rp = RaycastParams.new()
				rp.FilterType = Enum.RaycastFilterType.Exclude
				rp.FilterDescendantsInstances = { player.Character }
				for _ = 1, 10 do
					local a = math.random() * math.pi * 2
					local r = rangeS.get() * math.sqrt(math.random())
					local o = me.Position + Vector3.new(math.cos(a) * r, 300, math.sin(a) * r)
					local hit = workspace:Raycast(o, Vector3.new(0, -800, 0), rp)
					if hit and hit.Position.Y > U.voidY() + 50 then
						U.tp(CFrame.new(hit.Position + Vector3.new(0, 4, 0)))
						return
					end
				end
				notify(tr("No ground found"))
			end)
			rangeS = addSlider(TAB, "Random Map Range", 100, 3000, 400, 50, { 200, 400, 1000, 3000 })

			local function backFromVoid()
				if voidPlat then voidPlat:Destroy() voidPlat = nil end
				U.voidHold = false
				if voidBack then U.tp(voidBack) voidBack = nil end
			end
			U.restores[#U.restores + 1] = function() if voidPlat then voidPlat:Destroy() voidPlat = nil end U.voidHold = false end

			addButton(TAB, "Tele Under Void", function()
				local me = U.root()
				if not me then return end
				if voidPlat then return end
				local rp = RaycastParams.new()
				rp.FilterType = Enum.RaycastFilterType.Exclude
				rp.FilterDescendantsInstances = { player.Character }
				local hit = workspace:Raycast(me.Position, Vector3.new(0, -2000, 0), rp)
				local gy = hit and hit.Position.Y or me.Position.Y
				local y = math.max(U.voidY() + 60, gy - 150)
				voidBack = me.CFrame
				U.voidHold = true -- tam dung Anti Void de khong bi keo nguoc len
				voidPlat = Instance.new("Part")
				voidPlat.Name = "PuhzVoidPlatform"
				voidPlat.Anchored = true
				voidPlat.Size = Vector3.new(40, 2, 40)
				voidPlat.Transparency = 0.6
				voidPlat.Position = Vector3.new(me.Position.X, y - 3.5, me.Position.Z)
				voidPlat.Parent = workspace
				U.tp(CFrame.new(me.Position.X, y, me.Position.Z))
			end)
			addButton(TAB, "Back From Void", backFromVoid)
		end)
	end


	--==================== SETTINGS (ngon ngu / nut nhanh) ====================
	-- ===================== SETTINGS: LANGUAGE =====================
	addLabel("Settings", "Language")
	local langBtns = {}
	local function paintLang()
		for code, btn in pairs(langBtns) do btn.TextColor3 = (code == curLang) and ACCENT or TEXT end
	end
	for _, L in ipairs(LANGS) do
		langBtns[L.code] = addButton("Settings", L.name, function()
			setLang(L.code) -- doi chu toan menu + tu dong luu
			paintLang()
		end)
	end
	paintLang()

	addLabel("Settings", "Quick Buttons")
	addSlider("Settings", "Quick Button Size", 40, 90, 52, 1, { 44, 52, 64, 80 }, setQuickSize)
	addButton("Settings", "Clear All", clearQuick)

	--==================== COMBAT ====================
	-- (cho code combat cua ban)

	selectTab(TABS[1])
	makeDraggable(bar, panel, function(on)
		tween(panelStroke, { Thickness = on and 4 or 2 }, 0.12)
	end)

	--==================== CONFIRM DELETE ====================
	local confirm = Instance.new("Frame")
	confirm.Size = UDim2.new(1, 0, 1, 0)
	confirm.BackgroundColor3 = Color3.new(0, 0, 0)
	confirm.BackgroundTransparency = 0.5
	confirm.BorderSizePixel = 0
	confirm.Visible = false
	confirm.ZIndex = 50
	confirm.Active = true
	confirm.Parent = gui

	local box = Instance.new("Frame")
	box.Size = UDim2.new(0, 300, 0, 140)
	box.Position = UDim2.new(0.5, 0, 0.5, 0)
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.BackgroundColor3 = Color3.fromRGB(24, 24, 27)
	box.BorderSizePixel = 0
	box.ZIndex = 51
	box.Parent = confirm
	corner(box, UDim.new(0, 12))
	stroke(box, GRAY, 2)
	local boxScale = newScale(box, 1)

	local msg = Instance.new("TextLabel")
	msg.Size = UDim2.new(1, -24, 0, 70)
	msg.Position = UDim2.new(0, 12, 0, 8)
	msg.BackgroundTransparency = 1
	reg(function() msg.Text = tr("Delete menu?") end)
	msg.TextColor3 = TEXT
	msg.Font = Enum.Font.GothamBold
	msg.TextSize = 17
	msg.TextWrapped = true
	msg.ZIndex = 52
	msg.Parent = box

	local function confirmBtn(text, posX, color)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0.5, -18, 0, 36)
		b.Position = posX
		b.BackgroundColor3 = color
		reg(function() b.Text = tr(text) end)
		b.TextColor3 = WHITE
		b.Font = Enum.Font.GothamBold
		b.TextSize = 15
		b.AutoButtonColor = false
		b.ZIndex = 52
		b.Parent = box
		corner(b, UDim.new(0, 8))
		local st = stroke(b, color:Lerp(WHITE, 0.25), 1)
		fx(b, st)
		return b
	end

	local yesBtn = confirmBtn("Delete", UDim2.new(0, 12, 1, -48), Color3.fromRGB(190, 55, 55))
	local noBtn = confirmBtn("Cancel", UDim2.new(0.5, 6, 1, -48), Color3.fromRGB(60, 60, 68))

	deleteBtn.MouseButton1Click:Connect(function()
		boxScale.Scale = 0.8
		confirm.Visible = true
		tween(boxScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)
	end)
	noBtn.MouseButton1Click:Connect(function() confirm.Visible = false end)

	--==================== ROUND ICON ====================
	local icon = Instance.new("ImageButton")
	icon.Name = "Icon"
	icon.Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE)
	icon.Position = UDim2.new(0, 14, 0.4, 0)
	icon.BackgroundColor3 = Color3.fromRGB(24, 24, 27)
	icon.Image = HAS_IMAGE and ICON_ID or ""
	icon.ScaleType = Enum.ScaleType.Crop
	icon.AutoButtonColor = false
	icon.Visible = false
	icon.Parent = gui
	corner(icon, UDim.new(1, 0))
	local iconStroke = stroke(icon, WHITE, 2.5)
	local iconGrad = Instance.new("UIGradient")
	iconGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, GRAY),
		ColorSequenceKeypoint.new(0.5, ACCENT),
		ColorSequenceKeypoint.new(1, GRAY),
	})
	iconGrad.Parent = iconStroke
	table.insert(spinners, { iconGrad, 3 })
	local iconScale = newScale(icon, 0)

	if not HAS_IMAGE then
		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, 0, 1, 0)
		t.BackgroundTransparency = 1
		t.Text = "Puhz"
		t.TextColor3 = WHITE
		t.Font = Enum.Font.GothamBlack
		t.TextSize = 14
		t.Parent = icon
	end

	local iconMoved = makeDraggable(icon, icon, function(on)
		tween(iconScale, { Scale = on and 1.18 or 1 }, 0.12, Enum.EasingStyle.Back)
		tween(iconStroke, { Thickness = on and 5 or 2.5 }, 0.12)
	end)

	--==================== ANIMATION MENU <-> ICON ====================
	local panelHome = panel.Position
	local busy = false
	local minimized = false
	local SHIFT = (PANEL_H - 40) / 2

	local function iconCenter()
		-- icon va panel cung la con cua gui -> dung Position cua icon (khong dung AbsolutePosition de khong lech do notch / thanh tren)
		local p = icon.Position
		return UDim2.new(p.X.Scale, p.X.Offset + ICON_SIZE / 2, p.Y.Scale, p.Y.Offset + ICON_SIZE / 2)
	end

	local function pulse(big)
		tween(iconScale, { Scale = big }, 0.12)
		delay_(0.12, function()
			tween(iconScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)
		end)
	end

	--==== THU NHO / MO RA THANH TIEU DE (cuon len, giu co dinh canh tren) ====
	-- busy khoa bam lien tuc -> khong lech vi tri, khong chay 2 hieu ung chong nhau.
	-- Noi dung chi bi cat boi panel; chi an han sau khi cuon xong -> khong lo / khong du thanh nao.
	local COLLAPSED_H = 40
	local function setMinimized(v)
		if busy or v == minimized or not panel.Visible then return end
		busy = true
		minimized = v
		minBtn.Text = v and "+" or "-"
		toastTok = toastTok + 1 -- tat thong bao nho de khong ro len thanh tieu de
		toast.Visible = false
		lockRemember(0.7)       -- khong ghi de vi tri cuon cua trang trong luc co/gian

		local pos = panel.Position
		local dy = v and -SHIFT or SHIFT
		local newPos = UDim2.new(pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset + dy)

		if v then
			tween(barLine, { BackgroundTransparency = 1 }, 0.2)
			tween(panel, { Size = UDim2.new(0, PANEL_W, 0, COLLAPSED_H), Position = newPos }, 0.28, Enum.EasingStyle.Quint)
			delay_(0.3, function()
				if minimized then
					body.Visible = false
					barFix.Visible = false
					barLine.Visible = false
				end
				busy = false
			end)
		else
			body.Visible = true
			barFix.Visible = true
			barLine.Visible = true
			tween(barLine, { BackgroundTransparency = 0.3 }, 0.3)
			restoreScroll(currentTab)
			tween(panel, { Size = UDim2.new(0, PANEL_W, 0, PANEL_H), Position = newPos }, 0.32, Enum.EasingStyle.Quint)
			delay_(0.34, function() busy = false end)
		end
	end

	minBtn.MouseButton1Click:Connect(function() setMinimized(not minimized) end)

	--==== AN / HIEN MENU BANG ICON TRON (thu vao icon / phong ra tu icon) ====
	-- Panel luon duoc tra ve trang thai sach (scale 1, xoay 0, vien hien) sau moi lan -> bam bat/tat lien tuc khong loi.
	local function resetPanel()
		panelScale.Scale = UI_SCALE
		panel.Rotation = 0
		panel.Position = panelHome
		panelStroke.Transparency = 0
	end

	local function showPanel(v)
		if busy or v == panel.Visible then return end
		busy = true
		toastTok = toastTok + 1
		toast.Visible = false
		lockRemember(0.8)
		local center = iconCenter()
		if v then -- MO: phong ra tu nut tron
			panelScale.Scale = 0.05
			panel.Position = center
			panelStroke.Transparency = 1
			panel.Visible = true
			restoreScroll(currentTab)
			pulse(1.2)
			tween(panelScale, { Scale = UI_SCALE }, 0.42, Enum.EasingStyle.Back)
			tween(panel, { Position = panelHome }, 0.42, Enum.EasingStyle.Quint)
			tween(panelStroke, { Transparency = 0 }, 0.3)
			delay_(0.45, function()
				resetPanel()
				busy = false
			end)
		else -- TAT: thu vao nut tron, nho vi tri hien tai
			panelHome = panel.Position
			tween(panelScale, { Scale = 0.05 }, 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.In)
			tween(panel, { Position = center }, 0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			tween(panelStroke, { Transparency = 1 }, 0.25)
			delay_(0.34, function()
				panel.Visible = false -- an han truoc, roi moi tra scale/xoay/vien ve nhu cu
				resetPanel()
				pulse(1.25)
				busy = false
			end)
		end
	end

	yesBtn.MouseButton1Click:Connect(function()
		confirm.Visible = false
		if panel.Visible then
			showPanel(false)
			delay_(0.6, function() gui:Destroy() end)
		else
			gui:Destroy()
		end
	end)

	icon.MouseEnter:Connect(function() tween(iconScale, { Scale = 1.1 }, 0.15) end)
	icon.MouseLeave:Connect(function() tween(iconScale, { Scale = 1 }, 0.15) end)
	icon.MouseButton1Down:Connect(function() tween(iconScale, { Scale = 0.92 }, 0.07) end)
	icon.MouseButton1Up:Connect(function() tween(iconScale, { Scale = 1 }, 0.18, Enum.EasingStyle.Back) end)
	icon.MouseButton1Click:Connect(function()
		if not iconMoved() then showPanel(not panel.Visible) end
	end)

	-- xoay vien gradient
	spawn_(function()
		while gui.Parent do
			for _, s in ipairs(spinners) do
				s[1].Rotation = (s[1].Rotation + s[2]) % 360
			end
			wait_(0.03)
		end
	end)

	--==================== SETTINGS: KICH THUOC / MAU VIEN / THIET BI / GIAM LAG ====================
	do
		local TAB = "Settings"

		addLabel(TAB, "Menu")
		local sizeS
		sizeS = addSlider(TAB, "Menu Size", 70, 140, 100, 5, { 80, 100, 120, 140 }, function(v)
			UI_SCALE = v / 100
			panelScale.Scale = UI_SCALE
		end)

		-- ---- MAU VIEN MENU ----
		local BORDERS = {
			Default = { GRAY, Color3.fromRGB(190, 195, 215) },
			Red = { Color3.fromRGB(120, 30, 40), Color3.fromRGB(255, 90, 100) },
			Green = { Color3.fromRGB(30, 110, 60), Color3.fromRGB(110, 255, 150) },
			Blue = { Color3.fromRGB(30, 60, 130), Color3.fromRGB(110, 170, 255) },
			Purple = { Color3.fromRGB(80, 40, 130), Color3.fromRGB(200, 130, 255) },
			Gold = { Color3.fromRGB(130, 90, 20), Color3.fromRGB(255, 215, 100) },
		}
		local borderNames = { "Default", "Red", "Green", "Blue", "Purple", "Gold", "Rainbow" }
		local rainbowBorder = false
		local function seq(a, b)
			return ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.5, b), ColorSequenceKeypoint.new(1, a) })
		end
		local function applyBorder(name)
			rainbowBorder = (name == "Rainbow")
			if rainbowBorder then
				spawn_(function()
					local h = 0
					while rainbowBorder and gui.Parent do
						h = (h + 0.01) % 1
						local s = seq(Color3.fromHSV(h, 0.6, 0.7), Color3.fromHSV((h + 0.15) % 1, 0.7, 1))
						panelStrokeGrad.Color = s
						iconGrad.Color = s
						wait_(0.05)
					end
				end)
				return
			end
			local c = BORDERS[name] or BORDERS.Default
			local s = seq(c[1], c[2])
			panelStrokeGrad.Color = s
			iconGrad.Color = s
		end
		addCycle(TAB, "Border Color", borderNames, 1, function(v) applyBorder(v) end)

		-- ---- MAU ESP ----
		local ESPC = {
			White = Color3.fromRGB(255, 255, 255), Red = Color3.fromRGB(255, 70, 80), Green = Color3.fromRGB(90, 230, 140),
			Blue = Color3.fromRGB(90, 150, 255), Yellow = Color3.fromRGB(255, 220, 80), Purple = Color3.fromRGB(190, 120, 255),
		}
		addCycle(TAB, "ESP Color", { "White", "Red", "Green", "Blue", "Yellow", "Purple", "Rainbow" }, 1, function(v)
			CFG.rainbow = (v == "Rainbow")
			if ESPC[v] then CFG.espColor = ESPC[v] end
		end)

		-- ---- THIET BI: DIEN THOAI / MAY TINH ----
		local function applyDevice(v)
			local pc = (v == "PC")
			HOLD_TIME = pc and 0.15 or 0.5      -- PC: keo menu gan nhu ngay lap tuc
			sizeS.set(pc and 115 or 100)
		end
		addCycle(TAB, "Device", { "Phone", "PC" }, UIS.TouchEnabled and 1 or 2, function(v) applyDevice(v) end)
		if not UIS.TouchEnabled then applyDevice("PC") end

		-- ---- GIAM LAG ----
		addLabel(TAB, "Reduce Lag")
		U.safe("ReduceLag", function()
			local shOrig, lowOrig = Lighting.GlobalShadows, nil
			addToggle(TAB, "Disable Shadows", function(on)
				if on then
					shOrig = Lighting.GlobalShadows
					Lighting.GlobalShadows = false
				else
					Lighting.GlobalShadows = shOrig
				end
			end)
			addToggle(TAB, "Low Graphics", function(on)
				pcall(function()
					local r = settings().Rendering
					if on then
						lowOrig = r.QualityLevel
						r.QualityLevel = Enum.QualityLevel.Level01
					elseif lowOrig then
						r.QualityLevel = lowOrig
					end
				end)
			end)

			local orig = setmetatable({}, { __mode = "k" })
			local boostOn = false
			local function restoreMat()
				for p, m in pairs(orig) do
					if p and p.Parent then pcall(function() p.Material = m end) end
				end
				orig = setmetatable({}, { __mode = "k" })
			end
			U.restores[#U.restores + 1] = function() boostOn = false restoreMat() end
			addToggle(TAB, "FPS Booster", function(v)
				boostOn = v
				if v then
					spawn_(function()
						local n = 0
						for _, p in ipairs(workspace:GetDescendants()) do
							if not boostOn then break end
							if p:IsA("BasePart") and p.Material ~= Enum.Material.SmoothPlastic
								and not (player.Character and p:IsDescendantOf(player.Character)) then
								if not orig[p] then orig[p] = p.Material end
								p.Material = Enum.Material.SmoothPlastic
							end
							n = n + 1
							if n % 400 == 0 then wait_() end
						end
					end)
				else
					restoreMat()
				end
			end)

			local fxOff = setmetatable({}, { __mode = "k" })
			addToggle(TAB, "Hide Effects", function(on)
				if on then
					for _, d in ipairs(workspace:GetDescendants()) do
						if (d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") or d:IsA("Trail") or d:IsA("Beam")) and d.Enabled then
							fxOff[d] = true
							pcall(function() d.Enabled = false end)
						end
					end
				else
					for d in pairs(fxOff) do
						if d and d.Parent then pcall(function() d.Enabled = true end) end
					end
					fxOff = setmetatable({}, { __mode = "k" })
				end
			end)
		end)
	end


	--==================== LOADING SCREEN ====================
	local loadH = math.floor(camera.ViewportSize.Y * 0.1)
	if loadH < 64 then loadH = 64 end
	local pad = 8
	local innerH = loadH - pad * 2
	local PCT_W = 46
	local textX = innerH + pad * 2
	local textW = -(innerH + pad * 3 + PCT_W + pad)

	local loader = Instance.new("Frame")
	loader.Size = UDim2.new(0, math.max(loadH * 4.5, 300), 0, loadH)
	loader.Position = UDim2.new(0.5, 0, 0.5, 0)
	loader.AnchorPoint = Vector2.new(0.5, 0.5)
	loader.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
	loader.BorderSizePixel = 0
	loader.Parent = gui
	corner(loader, UDim.new(0, 12))
	local loaderScale = newScale(loader, 0)

	local loaderStroke = stroke(loader, WHITE, 2)
	local loaderGrad = Instance.new("UIGradient")
	loaderGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, GRAY),
		ColorSequenceKeypoint.new(0.5, ACCENT),
		ColorSequenceKeypoint.new(1, GRAY),
	})
	loaderGrad.Parent = loaderStroke
	table.insert(spinners, { loaderGrad, 3 })

	local loaderLogo = Instance.new("Frame")
	loaderLogo.Size = UDim2.new(0, innerH, 0, innerH)
	loaderLogo.Position = UDim2.new(0, pad, 0, pad)
	loaderLogo.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
	loaderLogo.BorderSizePixel = 0
	loaderLogo.Parent = loader
	corner(loaderLogo, UDim.new(0, 9))
	stroke(loaderLogo, GRAY, 1)
	fillLogo(loaderLogo, math.max(12, math.floor(innerH * 0.3)))

	local loadTitle = Instance.new("TextLabel")
	loadTitle.Size = UDim2.new(1, textW, 0, 22)
	loadTitle.Position = UDim2.new(0, textX, 0, pad)
	loadTitle.BackgroundTransparency = 1
	loadTitle.Text = TITLE
	loadTitle.TextColor3 = TEXT
	loadTitle.Font = Enum.Font.GothamBold
	loadTitle.TextSize = 16
	loadTitle.TextXAlignment = Enum.TextXAlignment.Left
	loadTitle.Parent = loader

	local loadSub = Instance.new("TextLabel")
	loadSub.Size = UDim2.new(1, textW, 0, 16)
	loadSub.Position = UDim2.new(0, textX, 0, pad + 22)
	loadSub.BackgroundTransparency = 1
	loadSub.Text = tr("Loading...")
	loadSub.TextColor3 = Color3.fromRGB(165, 165, 175)
	loadSub.Font = Enum.Font.GothamMedium
	loadSub.TextSize = 12
	loadSub.TextXAlignment = Enum.TextXAlignment.Left
	loadSub.Parent = loader

	local pct = Instance.new("TextLabel")
	pct.Size = UDim2.new(0, PCT_W, 0, 22)
	pct.Position = UDim2.new(1, -(PCT_W + pad), 0, pad)
	pct.BackgroundTransparency = 1
	pct.Text = "0%"
	pct.TextColor3 = ACCENT
	pct.Font = Enum.Font.GothamBold
	pct.TextSize = 15
	pct.TextXAlignment = Enum.TextXAlignment.Right
	pct.Parent = loader

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -(textX + pad), 0, 8)
	track.Position = UDim2.new(0, textX, 1, -(pad + 8))
	track.BackgroundColor3 = Color3.fromRGB(44, 44, 50)
	track.BorderSizePixel = 0
	track.Parent = loader
	corner(track, UDim.new(1, 0))

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = ACCENT
	fill.BorderSizePixel = 0
	fill.Parent = track
	corner(fill, UDim.new(1, 0))

	local fillGrad = Instance.new("UIGradient")
	fillGrad.Color = ColorSequence.new(ACCENT:Lerp(Color3.new(0, 0, 0), 0.25), ACCENT:Lerp(WHITE, 0.3))
	fillGrad.Parent = fill

	tween(loaderScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)

	spawn_(function()
		local t0 = tick()
		while gui.Parent do
			local a = math.clamp((tick() - t0) / math.max(LOAD_TIME, 0.1), 0, 1)
			fill.Size = UDim2.new(a, 0, 1, 0)
			pct.Text = math.floor(a * 100) .. "%"
			if a >= 1 then break end
			wait_(0.03)
		end
		if not gui.Parent then return end

		loadSub.Text = tr("Done!")
		wait_(0.25)
		tween(loaderScale, { Scale = 0 }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		wait_(0.32)
		loader:Destroy()

		icon.Visible = true
		tween(iconScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
		wait_(0.45)
		showPanel(true)
	end)
end)

if not ok then
	warn("[Puhz Menu] Loi: " .. tostring(err))
end