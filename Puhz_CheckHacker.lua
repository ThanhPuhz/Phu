-- Puhz Menu - CHECK HACKER (ban doc lap, chay tren executor)
-- Tu dong quet nguoi choi khac khi chay: danh dau (khung sang + nhan ten) nguoi co dau hieu
-- Speed / Fly / Teleport / Noclip / Infinite Jump / Fling-Spin / Hitbox / chi so bat thuong.
-- LUU Y: day la heuristic phia client -> chi "kha nghi", co the nham (xe, portal, game co tang toc...).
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
	["Infinite Jump"] = "🐇", ["Auto Check"] = "🕵", ["Anti Fling"] = "🛡", ["Anti AFK"] = "💤", ["Fullbright"] = "💡",
}
local QUICK_ICON_DEFAULT = "🔘"

local TABS = { "Check Hacker", "Settings" }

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

	local function addToggle(tabName, text, callback, default, noReg)
		local pg = pages[tabName]
		if not pg then return end
		local state = false
		local ON_FACE = C_FACE:Lerp(ACCENT, 0.16)
		local OFF_TRACK = Color3.fromRGB(20, 21, 28)
		local wrap, face, fs, st = make3D(pg, 34, C_FACE)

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
		end
		local api = { subs = {}, get = function() return state end }
		local function set(on)
			if state == on then return end
			state = on
			apply(state, true)
			if callback then pcall(callback, state) end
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

	--==================== CHECK HACKER: BAN DICH ====================
	do
		local TX = {
			vi = {
				["Check Hacker"]="Kiểm Tra Hacker",["Detection"]="Phát Hiện",["Auto Check"]="Tự Động Quét",["Show Tags"]="Hiện Nhãn",
				["Highlight"]="Tô Sáng Người Chơi",["Alert on Detect"]="Báo Khi Phát Hiện",["Sensitivity"]="Độ Nhạy",
				["Low"]="Thấp",["Medium"]="Vừa",["High"]="Cao",["Detected Players"]="Người Chơi Bị Đánh Dấu",
				["No suspicious players"]="Chưa có người khả nghi",["Scanning"]="Đang quét",["Flagged"]="Bị đánh dấu",
				["Clear Marks"]="Xóa Đánh Dấu",["Copy Report"]="Sao Chép Báo Cáo",["Copied!"]="Đã sao chép!",["Not supported"]="Executor không hỗ trợ",
				["Suspicious"]="Khả Nghi",["Cheater"]="Hacker",["Speed Hack"]="Hack Tốc Độ",["Fly Hack"]="Hack Bay",["Teleport"]="Dịch Chuyển Tức Thời",
				["Noclip"]="Xuyên Tường",["Infinite Jump"]="Nhảy Vô Hạn",["Fling / Spin"]="Văng Người / Xoay",["Hitbox"]="Hitbox Lớn Bất Thường",["Abnormal Stats"]="Chỉ Số Bất Thường",["Display"]="Hiển Thị",["Actions"]="Thao Tác",
			},
			es = {
				["Check Hacker"]="Detectar Hackers",["Detection"]="Detección",["Auto Check"]="Escaneo Automático",["Show Tags"]="Mostrar Etiquetas",
				["Highlight"]="Resaltar Jugador",["Alert on Detect"]="Avisar al Detectar",["Sensitivity"]="Sensibilidad",
				["Low"]="Baja",["Medium"]="Media",["High"]="Alta",["Detected Players"]="Jugadores Marcados",
				["No suspicious players"]="Sin jugadores sospechosos",["Scanning"]="Escaneando",["Flagged"]="Marcados",
				["Clear Marks"]="Borrar Marcas",["Copy Report"]="Copiar Informe",["Copied!"]="¡Copiado!",["Not supported"]="No compatible",
				["Suspicious"]="Sospechoso",["Cheater"]="Tramposo",["Speed Hack"]="Hack de Velocidad",["Fly Hack"]="Hack de Vuelo",["Teleport"]="Teletransporte",
				["Noclip"]="Atravesar Paredes",["Infinite Jump"]="Salto Infinito",["Fling / Spin"]="Lanzamiento / Giro",["Hitbox"]="Hitbox Anormal",["Abnormal Stats"]="Stats Anormales",["Display"]="Pantalla",["Actions"]="Acciones",
			},
			pt = {
				["Check Hacker"]="Detectar Hackers",["Detection"]="Detecção",["Auto Check"]="Escaneamento Automático",["Show Tags"]="Mostrar Etiquetas",
				["Highlight"]="Destacar Jogador",["Alert on Detect"]="Avisar ao Detectar",["Sensitivity"]="Sensibilidade",
				["Low"]="Baixa",["Medium"]="Média",["High"]="Alta",["Detected Players"]="Jogadores Marcados",
				["No suspicious players"]="Nenhum jogador suspeito",["Scanning"]="Escaneando",["Flagged"]="Marcados",
				["Clear Marks"]="Limpar Marcas",["Copy Report"]="Copiar Relatório",["Copied!"]="Copiado!",["Not supported"]="Não suportado",
				["Suspicious"]="Suspeito",["Cheater"]="Trapaceiro",["Speed Hack"]="Hack de Velocidade",["Fly Hack"]="Hack de Voo",["Teleport"]="Teleporte",
				["Noclip"]="Atravessar Paredes",["Infinite Jump"]="Pulo Infinito",["Fling / Spin"]="Arremesso / Giro",["Hitbox"]="Hitbox Anormal",["Abnormal Stats"]="Stats Anormais",["Display"]="Exibição",["Actions"]="Ações",
			},
			id = {
				["Check Hacker"]="Deteksi Hacker",["Detection"]="Deteksi",["Auto Check"]="Pindai Otomatis",["Show Tags"]="Tampilkan Label",
				["Highlight"]="Sorot Pemain",["Alert on Detect"]="Beri Tahu Saat Terdeteksi",["Sensitivity"]="Sensitivitas",
				["Low"]="Rendah",["Medium"]="Sedang",["High"]="Tinggi",["Detected Players"]="Pemain Ditandai",
				["No suspicious players"]="Tidak ada pemain mencurigakan",["Scanning"]="Memindai",["Flagged"]="Ditandai",
				["Clear Marks"]="Hapus Tanda",["Copy Report"]="Salin Laporan",["Copied!"]="Tersalin!",["Not supported"]="Tidak didukung",
				["Suspicious"]="Mencurigakan",["Cheater"]="Pencurang",["Speed Hack"]="Hack Kecepatan",["Fly Hack"]="Hack Terbang",["Teleport"]="Teleport",
				["Noclip"]="Tembus Tembok",["Infinite Jump"]="Lompat Tanpa Batas",["Fling / Spin"]="Lempar / Putar",["Hitbox"]="Hitbox Tidak Wajar",["Abnormal Stats"]="Statistik Tidak Wajar",["Display"]="Tampilan",["Actions"]="Aksi",
			},
		}
		for code, tbl in pairs(TX) do
			T[code] = T[code] or {}
			for k, v in pairs(tbl) do T[code][k] = v end
		end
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
				distUntil = 0, tpUntil = 0,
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
			if not r then r = { count = 0, last = -99, first = nil } st.reasons[key] = r end
			if now - r.last < 1.5 then return end
			if r.count == 0 then
				if not r.first or now - r.first > 25 then
					r.first = now        -- lan dau: chi ghi nhan, chua tinh
					return
				end
			end
			r.last = now
			r.count = r.count + 1
			st.score = math.min(200, st.score + pts * (r.count == 1 and 2 or 1)) -- lan xac nhan dau tinh bu lan ghi nhan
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

		local BAD_STATES = {
			[Enum.HumanoidStateType.FallingDown] = true,
			[Enum.HumanoidStateType.Ragdoll] = true,
			[Enum.HumanoidStateType.GettingUp] = true,
			[Enum.HumanoidStateType.Physics] = true,
		}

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

			-- lag cua chinh minh: bo qua, dat lai moc de khong bi tinh nham do vi tri nhay
			if now < lagUntil then
				st.wPos, st.wT, st.ncPos, st.ncT = nil, now, nil, now
				st.lastPos = nil
				st.airAcc, st.spdAcc, st.ncAcc = 0, 0, 0
				return
			end
			if not lastPos or now - st.spawnT < GRACE then
				st.wPos, st.wT, st.ncPos, st.ncT = pos, now, pos, now
				return
			end
			local dt = now - lastT
			if dt <= 0 or dt > 0.6 then st.wPos, st.wT, st.ncPos, st.ncT = pos, now, pos, now return end

			local c = cfg()
			local delta = pos - lastPos
			local dist = delta.Magnitude
			local vy = delta.Y / dt
			local vel = root.AssemblyLinearVelocity
			local hv = Vector3.new(vel.X, 0, vel.Z)
			local velH = hv.Magnitude
			local angV = root.AssemblyAngularVelocity.Magnitude
			local okS, state = pcall(function() return hum:GetState() end)
			local special = okS and (state == Enum.HumanoidStateType.Swimming or state == Enum.HumanoidStateType.Climbing)
			local badState = okS and BAD_STATES[state] == true

			-- bi hat van / roi tu do / nga / ragdoll => "nhieu loan vat ly": tam ngung moi phep do trong vai giay
			if vel.Magnitude > 110 or vy < -45 or vel.Y < -45 or badState then
				st.distUntil = math.max(st.distUntil, now + 2.5)
			end
			-- dung gan nguoi dang xoay manh hon minh => minh la nan nhan bi fling
			local nearBigger = false
			for _, hs in ipairs(hotspots) do
				if hs.plr ~= plr and hs.acc > st.spinAcc + 0.3 and (hs.pos - pos).Magnitude < 16 then
					nearBigger = true
					break
				end
			end
			if nearBigger then st.distUntil = math.max(st.distUntil, now + 3) end

			local disturbed = now < st.distUntil
			if hum.SeatPart or hum.Sit then -- ngoi tren xe / ghe: bo qua
				st.wPos, st.wT, st.ncPos, st.ncT = pos, now, pos, now
				st.airAcc, st.spdAcc, st.ncAcc, st.spinAcc, st.lastVy = 0, 0, 0, 0, 0
				return
			end

			-- FLING / SPIN: xoay cuc nhanh keo dai (khong tinh khi la nan nhan / dang nga / lag)
			local look = root.CFrame.LookVector
			local yaw = math.atan2(-look.X, -look.Z)
			local dy = (yaw - st.lastYaw + math.pi) % (2 * math.pi) - math.pi
			st.lastYaw = yaw
			local w = math.max(math.abs(dy) / dt, angV)
			if w > 40 and not nearBigger and not badState and vy > -45 then
				st.spinAcc = st.spinAcc + dt
			else
				st.spinAcc = math.max(0, st.spinAcc - dt * 2)
			end
			if st.spinAcc > 2.2 then hit(st, "Fling / Spin", 16, now) st.spinAcc = 1 end

			if disturbed then -- dang bi anh huong vat ly: khong xet toc do / bay / xuyen tuong / dich chuyen
				st.wPos, st.wT, st.ncPos, st.ncT = pos, now, pos, now
				st.airAcc, st.spdAcc, st.ncAcc = 0, 0, 0
				st.jumps = {}
				st.lastVy = vy
				return
			end

			-- TELEPORT: nhay qua xa trong 1 nhip quet (van toc bao cao nho => khong phai bi hat)
			if dist > 60 and dist / dt > 300 then
				hit(st, "Teleport", 10, now)
				st.wPos, st.wT, st.ncPos, st.ncT = pos, now, pos, now
				st.airAcc, st.spdAcc = 0, 0
				st.tpUntil = now + 1.5
				return
			end
			if now < st.tpUntil then st.wPos, st.wT = pos, now return end

			-- do cao so voi mat dat
			local rr = workspace:Raycast(pos, Vector3.new(0, -80, 0), rayParams)
			local gy = rr and rr.Position.Y or (pos.Y - 80)
			local stand = (hum.RigType == Enum.HumanoidRigType.R6) and 3 or (hum.HipHeight + root.Size.Y * 0.5)
			local h = pos.Y - gy - stand

			-- FLY: lo lung tren khong lau, khong roi
			if h > 4 and vy > -22 and vel.Y > -22 and not special then
				st.airAcc = st.airAcc + dt
			else
				st.airAcc = math.max(0, st.airAcc - dt * 3)
			end
			if st.airAcc > 2.6 then hit(st, "Fly Hack", 18, now) st.airAcc = 1 end

			-- INFINITE JUMP: nhieu cu "bat len" khi dang o tren khong
			if h > 3 and vy > 20 and (vy - st.lastVy) > 28 and not special then
				st.jumps[#st.jumps + 1] = now
			end
			local keepJ = {}
			for _, tt in ipairs(st.jumps) do if now - tt < 5 then keepJ[#keepJ + 1] = tt end end
			st.jumps = keepJ
			if #st.jumps >= c.ij then hit(st, "Infinite Jump", 14, now) st.jumps = {} end
			st.lastVy = vy

			-- SPEED: vi tri VA van toc bao cao deu vuot nguong (loai bo giat lag replication)
			if now - st.wT >= 0.5 and st.wPos then
				local wd = pos - st.wPos
				local hs = Vector3.new(wd.X, 0, wd.Z).Magnitude / (now - st.wT)
				st.wPos, st.wT = pos, now
				local limit = math.max(hum.WalkSpeed, 16) * c.speed + 4
				if hs > limit and hs < 220 and velH > limit * 0.6 then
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
				if st.ncAcc >= 1.2 then hit(st, "Noclip", 16, now) st.ncAcc = 0.3 end
			end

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
				if dt > 0.25 then lagUntil = os.clock() + 2 end -- khung hinh cua minh bi giat
				acc = acc + dt
				if acc < SCAN then return end
				acc = 0
				local now = os.clock()
				refreshFilters()
				-- tim nhung nguoi dang xoay cuc nhanh (nghi la nguoi fling)
				hotspots = {}
				for _, p in ipairs(Players:GetPlayers()) do
					local st = states[p]
					local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if st and r and st.spinAcc > 0.3 then
						hotspots[#hotspots + 1] = { plr = p, pos = r.Position, acc = st.spinAcc }
					end
				end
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


	--==================== SETTINGS ====================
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
		panelScale.Scale = 1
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
			tween(panelScale, { Scale = 1 }, 0.42, Enum.EasingStyle.Back)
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