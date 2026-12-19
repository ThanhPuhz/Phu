--==================== CONFIG ====================
local TITLE     = "Puhz"
local ICON_ID   = "rbxassetid://0"
local ICON_SIZE = 56
local PANEL_W, PANEL_H = 560, 330
local LOAD_TIME = 3
local ENABLE_DRAGON = true -- chuc nang rong (Dragon Pet dang bat; Dragon ESP van an)
local ACCENT = Color3.fromRGB(130, 150, 255) -- mau nhan (doi mau o day)
local HOLD_TIME = 0.5  -- phai giu bao lau (giay) moi keo duoc menu / nut tron
local MOVE_SLOP = 10   -- vuot qua so pixel nay truoc khi du HOLD_TIME = huy (khong keo)
-- Bieu tuong (emoji) cua tung chuc nang tren nut nhanh. Doi hinh o day; chuc nang khong co trong bang se dung hinh mac dinh.
local QUICK_ICONS = {
	["Fly"] = "🚀", ["Noclip"] = "👻", ["Speed"] = "⚡", ["Jump Power"] = "🦘",
	["Infinite Jump"] = "🐇", ["Anti Fling"] = "🛡", ["Anti AFK"] = "💤", ["Fullbright"] = "💡",
}
local QUICK_ICON_DEFAULT = "🔘"

local TABS = { "Combat", "ESP", "Player", "Auto Tele", "Server", "Fix Lag", "Settings" }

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
	local old = parent:FindFirstChild("HubMenu")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "HubMenu"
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

	--==================== ESP BOX ====================
	-- Chi ve box bang Frame trong gui cua menu (khong chen gi vao nhan vat/game)
	local RunService = game:GetService("RunService")
	local espFolder = Instance.new("Folder")
	espFolder.Name = "ESPBoxes"
	espFolder.Parent = gui

	local ESP_COLOR = Color3.fromRGB(255, 255, 255)
	local ESP_THICK = 1.5
	local espOn = false
	local espBoxes = {}

	local function getBox(plr)
		local f = espBoxes[plr]
		if f then return f end
		f = Instance.new("Frame")
		f.Name = plr.Name
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Visible = false
		f.Parent = espFolder
		local s = Instance.new("UIStroke")
		s.Color = ESP_COLOR
		s.Thickness = ESP_THICK
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = f
		espBoxes[plr] = f
		return f
	end

	local function removeBox(plr)
		local f = espBoxes[plr]
		if f then f:Destroy() end
		espBoxes[plr] = nil
	end

	Players.PlayerRemoving:Connect(removeBox)

	local espConn
	espConn = RunService.RenderStepped:Connect(function()
		if not gui.Parent then
			espConn:Disconnect()
			return
		end
		if not espOn then return end
		local cam = workspace.CurrentCamera
		if not cam then return end

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				local f = getBox(plr)
				local char = plr.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local shown = false

				if char and hum and hum.Health > 0 then
					local root = char:FindFirstChild("HumanoidRootPart")
					if root then
						-- box co dinh theo than nguoi: dau -> chan, khong tinh mu/vu khi/phu kien
						local top = cam:WorldToViewportPoint(root.Position + Vector3.new(0, 2.5, 0))
						local bot = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
						if top.Z > 0 and bot.Z > 0 then
							local h = math.abs(bot.Y - top.Y)
							local w = h * 0.55
							local cx = (top.X + bot.X) / 2
							f.Position = UDim2.fromOffset(cx - w / 2, math.min(top.Y, bot.Y))
							f.Size = UDim2.fromOffset(w, h)
							shown = true
						end
					end
				end
				f.Visible = shown
			end
		end
	end)

	local function setESP(on)
		espOn = on
		if not on then
			for _, f in pairs(espBoxes) do f.Visible = false end
		end
	end

	addLabel("ESP", "ESP")
	addToggle("ESP", "Box ESP", setESP)

	--==================== DRAGON ESP (3D that) ====================
	-- Rong 3D that ve trong ViewportFrame nam trong gui cua menu (khong chen gi vao workspace/nhan vat).
	-- Bay quanh nguoi choi, ra sau lung/tuong thi mo dan roi an.
	-- [TAM TAT] Doi ENABLE_DRAGON = true o dau file de bat lai Dragon ESP + Dragon Pet.
	if ENABLE_DRAGON then
		local DR_PTS = 22             -- so diem tren than (than ngan gon, chac)
		local DR_SPEED = 1.25         -- toc do bay
		local DR_GAP = 0.085          -- do dai than
		local DR_MAX_DIST = 150       -- xa hon thi an (do lag)
		local DR_MAX_PLAYERS = 1      -- toi da bao nhieu con rong ESP (gan nhat) de do lag
		local LAND_IDLE = 3           -- dung yen bao nhieu giay thi pet dap dat
		local DR_SKIP = 2             -- tinh chuyen dong moi N frame (2 = 30fps hoat anh, nhe may hon nhieu)
		local RAINBOW_SPEED = 0.1     -- toc do doi mau cau vong (0 = dung yen)
		local DR_GAP_PET = 0.058      -- do dai than cua Dragon Pet
		local WING_S, WING_B = 6, 12  -- canh to: khuc vai / diem bam mang
		local LEG_F, LEG_H = 7, 12    -- chan truoc (nguc) / chan sau (hong)
		local C_BONE = Color3.fromRGB(245, 230, 190)
		local C_DARK = Color3.fromRGB(40, 10, 30)
		local UP = Vector3.new(0, 1, 0)
		local HS = 0.95               -- ti le kich thuoc dau

		-- chan: {khuc than, ben(1/-1), ti le, pha, loai}
		local LEGS = { { LEG_F, 1, 1, 0, 1 }, { LEG_F, -1, 1, 1.3, 1 }, { LEG_H, 1, 1.15, 2.6, 2 }, { LEG_H, -1, 1.15, 3.9, 2 } }
		local FYAW, FLEN = { -8, 26, 56, 84 }, { 2.3, 2.7, 2.3, 1.8 }

		-- duong kinh than (studs): co -> nguc vam vo -> eo -> hong -> duoi thon
		local KEYS = { { 0, 0.4 }, { 0.08, 0.46 }, { 0.2, 0.7 }, { 0.3, 0.95 }, { 0.42, 0.72 }, { 0.52, 0.82 }, { 0.62, 0.5 }, { 1, 0.07 } }
		local function prof(a)
			for i = 1, #KEYS - 1 do
				local k0, k1 = KEYS[i], KEYS[i + 1]
				if a <= k1[1] then
					local u = (a - k0[1]) / (k1[1] - k0[1])
					u = u * u * (3 - 2 * u)
					return k0[2] + (k1[2] - k0[2]) * u
				end
			end
			return KEYS[#KEYS][2]
		end

		local function rb(h, s, v)
			return Color3.fromHSV(h % 1, s, v)
		end

		local view = Instance.new("ViewportFrame")
		view.Name = "DragonView"
		view.Size = UDim2.new(1, 0, 1, 0)
		view.BackgroundTransparency = 1
		view.BorderSizePixel = 0
		view.ZIndex = 0
		view.Visible = false
		view.Ambient = Color3.fromRGB(170, 160, 185)
		view.LightColor = Color3.fromRGB(255, 244, 230)
		view.LightDirection = Vector3.new(-0.4, -1, -0.35)
		view.Parent = gui

		local vcam = Instance.new("Camera")
		vcam.Parent = view
		view.CurrentCamera = vcam

		local dragFolder = Instance.new("Folder")
		dragFolder.Name = "Dragons"
		dragFolder.Parent = view

		local dragons = {}
		local dragOn = false
		local petOn = false

		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		pcall(function() rayParams.RespectCanCollide = true end)

		local NEON = Enum.Material.Neon

		local function newPart(parent, kind, color, mat)
			local p = (kind == "wedge") and Instance.new("WedgePart") or Instance.new("Part")
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.CastShadow = false
			p.Material = mat or Enum.Material.SmoothPlastic
			p.Color = color
			p.Size = Vector3.new(0.2, 0.2, 0.2)
			p.Transparency = 1
			if kind == "ball" then
				local m = Instance.new("SpecialMesh")
				m.MeshType = Enum.MeshType.Sphere
				m.Parent = p
			elseif kind == "cyl" then
				p.Shape = Enum.PartType.Cylinder
			end
			p.Parent = parent
			return p
		end

		local function bone(p, a, b, th)
			local dv = b - a
			local len = dv.Magnitude
			if len < 0.01 then return end
			p.Size = Vector3.new(len, th, th)
			p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
		end

		-- ellipsoid (co bap) noi 2 diem: dui, ong chan
		local function elim(p, a, b, th)
			local dv = b - a
			local len = dv.Magnitude
			if len < 0.01 then return end
			p.Size = Vector3.new(th, th, len * 1.15)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end

		local function tri(w1, w2, a, b, c)
			local ab, ac, bc = b - a, c - a, c - b
			local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
			if abd > acd and abd > bcd then
				c, a = a, c
			elseif acd > bcd and acd > abd then
				a, b = b, a
			end
			ab, ac, bc = b - a, c - a, c - b
			local cr = ac:Cross(ab)
			if cr.Magnitude < 1e-4 or bc.Magnitude < 1e-4 then return end
			local right = cr.Unit
			local cu = bc:Cross(right)
			if cu.Magnitude < 1e-4 then return end
			local up = cu.Unit
			local back = bc.Unit
			local height = math.max(math.abs(ab:Dot(up)), 0.01)
			w1.Size = Vector3.new(0.03, height, math.max(math.abs(ab:Dot(back)), 0.01))
			w1.CFrame = CFrame.fromMatrix((a + b) / 2, right, up, back)
			w2.Size = Vector3.new(0.03, height, math.max(math.abs(ac:Dot(back)), 0.01))
			w2.CFrame = CFrame.fromMatrix((a + c) / 2, -right, up, -back)
		end

		local function rotY(v, ang)
			local c, s = math.cos(ang), math.sin(ang)
			return Vector3.new(v.X * c - v.Z * s, v.Y, v.X * s + v.Z * c)
		end

		-- diem tren mat phang 2D cua canh: a = ra ngoai, b = toi truoc. Mat phang uon theo song vo (cang xa vai cang tre pha)
		local function wpt(S0, lat, fw, a, b, base, amp, ph0, lagk)
			local ph = base + amp * math.sin(ph0 - a * lagk)
			return S0 + (lat * math.cos(ph) + UP * math.sin(ph)) * a + fw * b
		end

		--==================== PET: DAP DAT / CUON MINH / DI BO / CHAY ====================
		-- Trang thai: fly (bay quanh nguoi) -> ground (dap dat, di bo / chay theo) -> curl (cuon minh khi ban dung yen)
		-- Ban nhay (len khong) hoac pet cach qua xa -> tu cat canh bay lai. Than duoi dat la chuoi diem noi nhau (ran bo).
		local L_SEG = 0.42
		local LEGGAIT = { 0, math.pi, math.pi, 0 } -- di cheo: truoc phai + sau trai cung pha

		local function groundY(pos, fb)
			local r = workspace:Raycast(pos + Vector3.new(0, 6, 0), Vector3.new(0, -70, 0), rayParams)
			return r and r.Position.Y or fb
		end

		local function emitPuff(d, pos, vel, size)
			for _, pf in ipairs(d.puff) do
				if pf.life <= 0 then
					pf.life, pf.max, pf.pos, pf.vel, pf.sz = 0.9, 0.9, pos, vel, size
					return
				end
			end
		end

		-- tra ve P duoi dat (hoac nil neu dang bay hoan toan). Cap nhat d.fly: 1 = bay, 0 = tren dat
		local function petStep(d, c, dt, N, rayTick, Pf)
			local root, hum = c.root, c.hum
			local rp = root.Position
			if not d.chain then
				d.chain = {}
				for i = 1, N do d.chain[i] = Pf[i] end
				d.state, d.fly, d.curl = "fly", 1, 0
				d.sp, d.gait, d.stride, d.gaitF = 0, 0, 0, 0
				d.idleT, d.airT, d.stT, d.flare, d.squash, d.stepT = 0, 0, 0, 0, 0, 0
				d.gyT = {}
				for i = 1, N do d.gyT[i] = rp.Y - 3 end
				d.gs = { rp.Y - 3, rp.Y - 3, rp.Y - 3 }
			end
			local vel = root.AssemblyLinearVelocity
			local mySp = math.sqrt(vel.X * vel.X + vel.Z * vel.Z)
			local air = hum.FloorMaterial == Enum.Material.Air
			if mySp < 1.5 and not air then d.idleT = d.idleT + dt else d.idleT = 0 end
			if air then d.airT = d.airT + dt else d.airT = 0 end
			d.stT = d.stT + dt

			local ch = d.chain
			local hp = ch[1]
			local dh = math.sqrt((rp.X - hp.X) ^ 2 + (rp.Z - hp.Z) ^ 2)
			local st = d.state
			if st == "fly" then
				if d.idleT > LAND_IDLE then st = "ground"; d.stT = 0; d.flare = 1 end
			elseif st == "ground" then
				if d.airT > 0.25 or dh > 35 then
					st = "fly"; d.stT = 0
				elseif d.idleT > LAND_IDLE and d.stT > 2.5 and dh < 4 then
					st = "curl"; d.stT = 0; d.cc = Vector3.new(hp.X, 0, hp.Z)
				end
			elseif st == "curl" then
				if d.airT > 0.25 or dh > 35 then
					st = "fly"; d.stT = 0
				elseif mySp > 2 or dh > 8 then
					st = "ground"; d.stT = 0
				end
			end
			d.state = st

			local prevFly = d.fly
			local flyT = (st == "fly") and 1 or 0
			if flyT > d.fly then d.fly = math.min(1, d.fly + dt / 1.0) else d.fly = math.max(0, d.fly - dt / 1.4) end
			local curlT = (st == "curl") and 1 or 0
			if curlT > d.curl then d.curl = math.min(1, d.curl + dt / 1.1) else d.curl = math.max(0, d.curl - dt / 0.9) end
			d.flare = math.max(0, d.flare - dt / 1.2)
			d.squash = math.max(0, d.squash - dt * 2.2)
			if st == "fly" and d.fly >= 0.999 then return nil end

			-- DAP DAT: cham dat -> bui toa tron + than nay xuong
			if flyT == 0 and prevFly > 0.15 and d.fly <= 0.15 then
				d.squash = 1
				local cpos = Vector3.new(hp.X, d.gs[1] + 0.2, hp.Z)
				for k = 1, 8 do
					local an = k * math.pi / 4
					emitPuff(d, cpos, Vector3.new(math.cos(an) * 4, 1.2, math.sin(an) * 4), 0.6)
				end
			end

			-- DI THEO: muc tieu ben canh / sau luong, xa thi chay, gan thi di bo, tới noi thi dung
			local cf = root.CFrame
			local T = rp + cf.RightVector * 3.2 - cf.LookVector * 2.4
			local dvx, dvz = T.X - hp.X, T.Z - hp.Z
			local dist = math.sqrt(dvx * dvx + dvz * dvz)
			local want = 0
			if st ~= "curl" and dist > 1.8 then want = math.clamp((dist - 1.3) * 3, 0, 26) end
			d.sp = d.sp + (want - d.sp) * math.min(1, dt * 4)
			local sp = d.sp
			if sp > 0.05 and dist > 0.01 then
				local mv = math.min(sp * dt, dist)
				ch[1] = Vector3.new(hp.X + dvx / dist * mv, hp.Y, hp.Z + dvz / dist * mv)
			end

			-- do cao mat dat (3 mau: dau / giua / duoi)
			if rayTick or not d.gsInit then
				d.gsInit = true
				d.gs[1] = groundY(ch[1], d.gs[1])
				d.gs[2] = groundY(ch[math.floor(N / 2)], d.gs[2])
				d.gs[3] = groundY(ch[N], d.gs[3])
			end

			-- than ran bo: moi khuc bam theo khuc truoc (chi theo mat phang ngang), roi nang len theo mat dat
			local runF = math.clamp((sp - 8) / 8, 0, 1)
			local bob = math.min(1, sp / 8)
			for i = 2, N do
				local a, b = ch[i - 1], ch[i]
				local vx, vz = b.X - a.X, b.Z - a.Z
				local m = math.sqrt(vx * vx + vz * vz)
				if m < 1e-3 then vx, vz, m = -1, 0, 1 end
				ch[i] = Vector3.new(a.X + vx / m * L_SEG, b.Y, a.Z + vz / m * L_SEG)
			end
			local k7 = math.min(1, dt * 7)
			for i = 1, N do
				local a = (i - 1) / (N - 1)
				local g
				if a < 0.5 then g = d.gs[1] + (d.gs[2] - d.gs[1]) * (a * 2) else g = d.gs[2] + (d.gs[3] - d.gs[2]) * ((a - 0.5) * 2) end
				d.gyT[i] = g
				local lift = (0.55 - 0.35 * runF) * math.max(0, 1 - a / 0.22) ^ 1.6 -- co ngoc cao khi di bo, ha thap khi chay
				local ty = g + 0.8 + lift + 0.06 * bob * math.sin(d.gait * 2 - i * 0.3) - 0.14 * d.squash
				local q = ch[i]
				ch[i] = Vector3.new(q.X, q.Y + (ty - q.Y) * k7, q.Z)
			end

			-- nhip chan: toc do cang cao buoc cang dai / nhanh
			local S = 0.55 + 0.3 * runF
			local freq = sp > 1 and math.clamp(math.pi * sp / (2 * S), 3, 24) or 0
			d.gaitF = freq
			d.gait = d.gait + freq * dt
			d.stride = d.stride + (S * math.min(1, sp / 2.5) - d.stride) * math.min(1, dt * 8)

			-- bui duoi chan khi chay
			if sp > 12 then
				d.stepT = d.stepT - dt
				if d.stepT <= 0 then
					d.stepT = 0.12
					local q = ch[LEG_H]
					emitPuff(d, Vector3.new(q.X, d.gyT[LEG_H] + 0.15, q.Z),
						Vector3.new(math.random() - 0.5, 0.9, math.random() - 0.5) * 1.4, 0.28)
				end
			end

			-- CUON MINH: xoay oc quanh tam, dau o giua nang cao nhu dang ngu; tron dan vao theo d.curl
			local out = {}
			if d.curl > 0.001 and d.cc then
				local cs = d.curl * d.curl * (3 - 2 * d.curl)
				local C = d.cc
				local th = 0
				for i = 1, N do
					local r = 0.55 + th / (2 * math.pi) * 0.95
					local y = d.gs[1] + 0.45 + 0.5 * math.max(0, 1 - (i - 1) / 5)
					local sp3 = Vector3.new(C.X + math.cos(th) * r, y, C.Z + math.sin(th) * r)
					out[i] = ch[i]:Lerp(sp3, cs)
					th = th + L_SEG / math.max(r, 0.45)
				end
			else
				for i = 1, N do out[i] = ch[i] end
			end
			for i = 1, N do ch[i] = out[i] end
			return out
		end

		-- ck: 1 = mau cau vong than, 2 = mau cau vong mang (pastel sang), 3 = mau cau vong nhat/sang
		local function makeDragon(plr)
			local N = DR_PTS
			local d = { list = {}, vis = {}, wings = {}, legs = {}, musc = {}, head = {}, tail = {}, ball = {}, belly = {}, spike = {}, spark = {} }
			d.folder = Instance.new("Folder")
			d.folder.Name = plr.Name
			d.folder.Parent = dragFolder
			d.phase = (plr.UserId % 628) / 100
			for i = 1, N do d.vis[i] = 0 end
			local W = Color3.new(1, 1, 1)

			local function mk(kind, color, mat, vi, vj, base, ck, cx, sh)
				local p = newPart(d.folder, kind, color, mat)
				d.list[#d.list + 1] = { p = p, vi = vi, vj = vj, base = base or 0, t = 1, ck = ck, cx = cx or 0, sh = sh }
				return p
			end

			-- THAN: ellipsoid keo dai doc theo song lung, to nguc / eo / hong
			for i = 1, N do
				local a = (i - 1) / (N - 1)
				d.ball[i] = mk("ball", W, nil, i, nil, 0, 1, a)
				if i >= 2 and i <= N - 4 and i % 2 == 0 then
					d.spike[i] = mk("wedge", W, NEON, i, nil, 0, 3, a)
				end
				if i >= 3 and i <= 13 and i % 2 == 1 then
					d.belly[i] = mk("ball", W, nil, i, nil, 0, 3, a + 0.1) -- tam bung sang mau
				end
			end

			-- BAP THIT: vai (truoc) va dui (sau), chan moc vao day
			for li = 1, 4 do
				local idx = LEGS[li][1]
				d.musc[li] = mk("ball", W, nil, idx, nil, 0, 1, (idx - 1) / (N - 1) + 0.04)
			end

			-- DAU
			local hd = d.head
			hd.skull = mk("ball", W, nil, 1, nil, 0, 1, 0)
			hd.snout = mk("ball", W, nil, 1, nil, 0, 1, 0.01)
			hd.jaw = mk("ball", W, nil, 1, nil, 0, 1, 0.04)
			hd.eye, hd.pup, hd.horn, hd.whisk, hd.frill = {}, {}, {}, {}, {}
			for k = 1, 2 do
				hd.eye[k] = mk("ball", Color3.fromRGB(255, 215, 60), NEON, 1)
				hd.pup[k] = mk("ball", Color3.fromRGB(10, 5, 10), nil, 1)
				hd.horn[k] = { mk("cyl", C_BONE, nil, 1), mk("cyl", C_BONE, nil, 1) }
				hd.whisk[k] = { mk("cyl", W, NEON, 1, nil, 0.1, 3, 0.1), mk("cyl", W, NEON, 1, nil, 0.1, 3, 0.15), mk("cyl", W, NEON, 1, nil, 0.1, 3, 0.2) }
				hd.frill[k] = { mk("wedge", W, NEON, 1, nil, 0.2, 2, 0), mk("wedge", W, NEON, 1, nil, 0.2, 2, 0) }
			end

			-- CANH TO (2D phang): tay + 4 ngon, vien neon, mang chuyen mau, bui sang roi
			for side = 1, 2 do
				local w = { bones = {}, edge = {}, wd = {}, beads = {}, orbs = {}, dust = {}, dustE = {} }
				for j = 1, 7 do w.bones[j] = mk("cyl", W, NEON, WING_S, nil, 0, 3, 0.2) end
				for j = 1, 8 do w.edge[j] = mk("cyl", W, NEON, WING_S, nil, 0, 2, 0.1 + j * 0.03) end
				for j = 1, 18 do
					local g = (j <= 12) and math.ceil(j / 4) or ((j <= 14) and 4 or 0)
					w.wd[j] = mk("wedge", W, nil, WING_S, nil, 0.2, 2, g * 0.07 + side * 0.02, 0.1)
				end
				for j = 1, 3 do w.beads[j] = mk("ball", W, NEON, WING_S, nil, 0, 3, 0.4 + j * 0.05) end
				for j = 1, 4 do w.orbs[j] = mk("ball", W, NEON, WING_S, nil, 0, 3, 0.15 * j) end
				for j = 1, 2 do
					w.dust[j] = mk("ball", W, NEON, WING_S, nil, 0, 3, 0.2 + j * 0.1)
					w.dustE[j] = d.list[#d.list]
				end
				d.wings[side] = w
			end
			-- BUI KHI DAP DAT / CHAY (hat khoi nho, tai su dung)
			d.puff = {}
			for k = 1, 10 do
				local pp = mk("ball", Color3.fromRGB(225, 215, 195), nil, 1, nil, 0.35, nil, 0)
				local pe = d.list[#d.list]
				pe.fade = 0
				d.puff[k] = { p = pp, e = pe, life = 0, max = 1, pos = Vector3.new(), vel = Vector3.new(), sz = 0.3 }
			end

			-- 4 CHAN: dui (co bap), ong chan, ban chan, 2 mong
			for li = 1, 4 do
				local idx = LEGS[li][1]
				local a = (idx - 1) / (N - 1)
				d.legs[li] = {
					mk("ball", W, nil, idx, nil, 0, 1, a),
					mk("ball", W, nil, idx, nil, 0, 1, a),
					mk("ball", W, nil, idx, nil, 0, 1, a),
					mk("cyl", C_BONE, nil, idx), mk("cyl", C_BONE, nil, idx),
				}
			end

			-- LONG DUOI: 3 la hinh dieu, moi la 4 wedge
			for k = 1, 3 do
				d.tail[k] = {}
				for j = 1, 4 do d.tail[k][j] = mk("wedge", W, nil, N, nil, 0.1, 2, k * 0.07) end
			end

			-- TIA SANG
			for k = 1, 3 do
				local idx = math.min(N, 2 + k * 5)
				d.spark[k] = { p = mk("ball", W, NEON, idx, nil, 0.1, 3, k * 0.12), idx = idx }
			end

			dragons[plr] = d
			return d
		end

		local function hideDragon(d)
			for i = 1, DR_PTS do d.vis[i] = 0 end
			for _, e in ipairs(d.list) do
				if e.t ~= 1 then
					e.t = 1
					e.p.Transparency = 1
				end
			end
		end

		local function removeDragon(plr)
			local d = dragons[plr]
			if d then d.folder:Destroy() end
			dragons[plr] = nil
		end
		Players.PlayerRemoving:Connect(removeDragon)

		local clock = 0
		local frameN = 0
		local accum = 0
		local dragConn
		dragConn = RunService.RenderStepped:Connect(function(dt)
			if not gui.Parent then
				dragConn:Disconnect()
				return
			end
			if not (dragOn or petOn) then return end
			local cam = workspace.CurrentCamera
			if not cam then return end

			vcam.CFrame = cam.CFrame
			vcam.FieldOfView = cam.FieldOfView

			clock = clock + dt
			frameN = frameN + 1
			accum = accum + dt
			if frameN % DR_SKIP ~= 0 then return end -- bo qua frame le: camera van cap nhat moi frame o tren
			dt = accum
			accum = 0
			local upd = math.floor(frameN / DR_SKIP)
			local rayTick = upd % 2 == 0
			local N = DR_PTS
			local hue0 = clock * RAINBOW_SPEED
			local colorTick = upd % 3 == 0 -- doi mau cau vong thua hon
			local camPos = cam.CFrame.Position
			local myChar = player.Character
			rayParams.FilterDescendantsInstances = myChar and { myChar } or {}
			local k = math.min(1, dt * 14)

			local cands = {}
			for _, plr in ipairs(Players:GetPlayers()) do
				if dragOn and plr ~= player then
					local ch = plr.Character
					local hum = ch and ch:FindFirstChildOfClass("Humanoid")
					local root = ch and ch:FindFirstChild("HumanoidRootPart")
					local dist = root and (root.Position - camPos).Magnitude or math.huge
					if root and hum and hum.Health > 0 and dist < DR_MAX_DIST then
						cands[#cands + 1] = { plr = plr, root = root, dist = dist }
					elseif dragons[plr] then
						hideDragon(dragons[plr])
					end
				end
			end
			table.sort(cands, function(a, b) return a.dist < b.dist end)
			for idx = DR_MAX_PLAYERS + 1, #cands do
				local dd = dragons[cands[idx].plr]
				if dd then hideDragon(dd) end
			end

			local jobs = {}
			for idx = 1, math.min(#cands, DR_MAX_PLAYERS) do jobs[#jobs + 1] = cands[idx] end
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
			if petOn and myRoot and myHum and myHum.Health > 0 then
				jobs[#jobs + 1] = { plr = player, root = myRoot, pet = true, hum = myHum }
			elseif dragons[player] then
				hideDragon(dragons[player])
			end

			for _, c in ipairs(jobs) do
				local d = dragons[c.plr] or makeDragon(c.plr)
				local rootPos = c.root.Position
				if c.pet then -- pet bay theo sau muot, khong dinh cung vao nguoi
					local cc = d.center
					if not cc or (cc - rootPos).Magnitude > 60 then cc = rootPos end
					cc = cc:Lerp(rootPos, math.min(1, dt * 3.5))
					d.center = cc
					rootPos = cc
				end

				-- DUONG BAY
				local P, dia = {}, {}
				local gap = c.pet and DR_GAP_PET or DR_GAP
				for i = 1, N do
					local a = (i - 1) / (N - 1)
					local tau = clock * DR_SPEED + d.phase - (i - 1) * gap
					local neckRise = 0.8 * math.max(0, 1 - a / 0.22) ^ 1.6 -- co ngoc cao
					local ang, rad, h
					if c.pet then -- bay tu do quanh nguoi: ban kinh / do cao / toc do deu doi
						local tp = tau * 0.9
						ang = tp * 0.9 + 1.6 * math.sin(tp * 0.31)
						rad = 9 + 3.2 * math.sin(tp * 0.43 + 1) + 1.6 * math.sin(tp * 1.07) + 0.35 * a * math.sin(clock * 4 - i * 0.5)
						h = 3.6 + 2.4 * math.sin(tp * 0.57) + 1.2 * math.sin(tp * 1.31 + 2) + neckRise + 0.25 * a * math.sin(clock * 5 - i * 0.6)
					else
						ang = tau
						rad = 4.8 + 0.9 * math.sin(tau * 0.7) + 0.35 * a * math.sin(clock * 4 - i * 0.5)
						h = 1.3 + 1.7 * math.sin(tau * 1.3 + 1) + neckRise + 0.25 * a * math.sin(clock * 5 - i * 0.6)
					end
					P[i] = rootPos + Vector3.new(math.cos(ang) * rad, h, math.sin(ang) * rad)
					dia[i] = prof(a)
				end

				-- PET: tron giua duong bay (tren khong) va than bo duoi dat (dap dat / di bo / chay / cuon minh)
				local flyW = 1
				if c.pet then
					local Pg = petStep(d, c, dt, N, rayTick, P)
					if Pg and d.fly < 0.999 then
						local w = d.fly
						local wsm = w * w * (3 - 2 * w)
						for i = 1, N do P[i] = Pg[i]:Lerp(P[i], wsm) end
					else
						for i = 1, N do d.chain[i] = P[i] end
					end
					flyW = d.fly
				end
				local ws = flyW * flyW * (3 - 2 * flyW)
				local fold = 1 - ws -- 0 = bay (canh xoe), 1 = tren dat (canh gap)

				-- UON LUON: song chay doc than, doc lap voi duong bay; tren dat bien do theo toc do, cuon minh thi lang xuong
				do
					local gA, vsc, wf = 1, 1, 3.4
					if c.pet then
						gA = (ws + fold * (0.12 + 0.38 * math.min(1, d.sp / 10))) * (1 - 0.85 * d.curl)
						vsc = ws + 0.25 * fold
						wf = 3.4 + fold * 0.35 * d.gaitF
					end
					d.wvph = (d.wvph or 0) + wf * dt
					local base = {}
					for i = 1, N do base[i] = P[i] end
					for i = 1, N do
						local a = (i - 1) / (N - 1)
						local f = base[math.max(i - 1, 1)] - base[math.min(i + 1, N)]
						f = f.Magnitude > 0.001 and f.Unit or Vector3.new(0, 0, -1)
						local sd = f:Cross(UP)
						sd = sd.Magnitude > 0.001 and sd.Unit or Vector3.new(1, 0, 0)
						local amp = (0.08 + 0.55 * a) * gA
						local wv = d.wvph - i * 0.55 + d.phase
						P[i] = base[i] + sd * (math.sin(wv) * amp) + UP * (math.cos(wv * 0.7 + 1) * amp * 0.6 * vsc)
						local br = 1 + 0.05 * math.sin(clock * 2.2 - i * 0.35)
						if c.pet then br = br + 0.06 * d.curl * math.sin(clock * 1.5) + 0.14 * d.squash end -- tho luc ngu / nay khi cham dat
						dia[i] = dia[i] * br
					end
				end

				-- KIEM TRA BI CHE: chi ban tia moi 3 diem, con lai noi suy (do lag)
				local tr = d.trc or {}
				for i = 1, N do
					if (rayTick or not d.trc) and ((i - 1) % 3 == 0 or i == N) then
						local occ = false
						local dv = P[i] - camPos
						if dv.Magnitude > 0.6 then
							occ = workspace:Raycast(camPos, dv - dv.Unit * 0.4, rayParams) ~= nil
						end
						tr[i] = occ and 0 or 1
					end
				end
				d.trc = tr
				for i = 1, N do
					local tv = tr[i]
					if tv == nil then
						local lo = i - (i - 1) % 3
						local hi = math.min(lo + 3, N)
						tv = tr[lo] + (tr[hi] - tr[lo]) * ((i - lo) / (hi - lo))
					end
					d.vis[i] = d.vis[i] + (tv - d.vis[i]) * k
				end

				local function fwdAt(i)
					local v = P[math.max(i - 1, 1)] - P[math.min(i + 1, N)]
					return v.Magnitude > 0.001 and v.Unit or Vector3.new(0, 0, -1)
				end

				-- THAN
				for i = 1, N do
					local f = fwdAt(i)
					local span = (P[math.max(i - 1, 1)] - P[math.min(i + 1, N)]).Magnitude
					local L = math.max(dia[i] * 1.5, span * 1.45)
					d.ball[i].Size = Vector3.new(dia[i], dia[i] * 0.9, L)
					d.ball[i].CFrame = CFrame.lookAt(P[i], P[i] + f)

					local sk = d.spike[i]
					if sk then
						local a = (i - 1) / (N - 1)
						local hh = (dia[i] * 0.5 + 0.12) * (1.3 - a * 0.6) * (1 + 0.25 * math.sin(clock * 6 - i * 0.8))
						local pos = P[i] + UP * (dia[i] * 0.44 + hh / 2 - 0.04)
						sk.Size = Vector3.new(0.05, hh, 0.3)
						sk.CFrame = CFrame.lookAt(pos, pos + f)
					end
					local bl = d.belly[i]
					if bl then
						bl.Size = Vector3.new(dia[i] * 0.7, 0.14, math.max(0.3, span * 0.95))
						bl.CFrame = CFrame.lookAt(P[i] - UP * (dia[i] * 0.4), P[i] - UP * (dia[i] * 0.4) + f)
					end
				end

				-- DAU
				local hf = fwdAt(1)
				local hCF0 = CFrame.lookAt(P[1], P[1] + hf)
				-- DAU DOC LAP: gat dau / ngang dau / nghieng co muot, luon liec nhin ve camera
				local lk0 = hCF0:PointToObjectSpace(camPos)
				lk0 = lk0.Magnitude > 0.001 and lk0.Unit or Vector3.new(0, 0, -1)
				local tYaw = math.clamp(math.atan2(-lk0.X, -lk0.Z), -0.6, 0.6) * 0.45
				local tPit = math.clamp(math.asin(math.clamp(lk0.Y, -1, 1)), -0.4, 0.4) * 0.4
				local want = Vector3.new(
					tPit - 0.4 * (d.curl or 0) + 0.12 * math.sin(clock * 1.7 + d.phase),
					tYaw + 0.25 * math.sin(clock * 1.05 + d.phase * 1.3),
					0.14 * math.sin(clock * 2.1 + d.phase * 0.7))
				local hs = (d.hs or want):Lerp(want, math.min(1, dt * 6))
				d.hs = hs
				local hCF = hCF0 * CFrame.Angles(hs.X, hs.Y, hs.Z)
				local function HC(x, y, z) return hCF * CFrame.new(x * HS, y * HS, z * HS) end
				local function Hp(x, y, z) return hCF:PointToWorldSpace(Vector3.new(x * HS, y * HS, z * HS)) end
				local function V(x, y, z) return Vector3.new(x * HS, y * HS, z * HS) end
				local hd = d.head
				hd.skull.Size = V(0.72, 0.6, 0.9)
				hd.skull.CFrame = hCF
				hd.snout.Size = V(0.46, 0.3, 0.75)
				hd.snout.CFrame = HC(0, -0.05, -0.62)
				local jawA = math.rad(8 + math.sin(clock * 3 + d.phase) * 6)
				hd.jaw.Size = V(0.38, 0.13, 0.65)
				hd.jaw.CFrame = HC(0, -0.26, -0.5) * CFrame.Angles(jawA, 0, 0)

				local bp = (clock + d.phase * 2) % 4
				local lid = 1
				if bp > 3.7 then lid = math.max(0.08, math.abs(1 - 2 * (bp - 3.7) / 0.3)) end
				if c.pet then lid = math.min(lid, 1 - 0.92 * (d.curl or 0)) end -- nham mat khi cuon minh
				local look = hCF:PointToObjectSpace(camPos)
				look = look.Magnitude > 0.001 and look.Unit or Vector3.new(0, 0, -1)
				local pulse = math.sin(clock * 2 + d.phase)
				local eyeCol = rb(hue0 * 2 + 0.12, 0.65, 1)

				for kk = 1, 2 do
					local sx = kk == 1 and 1 or -1
					hd.eye[kk].Size = V(0.15, 0.15 * lid, 0.15)
					hd.eye[kk].CFrame = HC(sx * 0.28, 0.12, -0.22)
					hd.eye[kk].Color = eyeCol
					hd.pup[kk].Size = V(0.03 + 0.012 * pulse, 0.11 * lid, 0.05)
					hd.pup[kk].CFrame = HC(sx * 0.345 + look.X * 0.02, 0.12 + look.Y * 0.03, -0.24)

					bone(hd.horn[kk][1], Hp(sx * 0.2, 0.25, 0.15), Hp(sx * 0.32, 0.55, 0.5), 0.14 * HS)
					bone(hd.horn[kk][2], Hp(sx * 0.32, 0.55, 0.5), Hp(sx * 0.3, 0.62, 1.0), 0.08 * HS)

					local wp = Hp(sx * 0.15, -0.1, -0.85)
					for m = 1, 3 do
						local dxo = 0.3 + 0.05 * math.sin(clock * 4 + m + kk)
						local dyo = (-0.03 + 0.1 * math.sin(clock * 5 + m * 0.9 + kk * 1.7)) * (m * 0.6)
						local np = wp + hCF:VectorToWorldSpace(Vector3.new(sx * dxo * HS, dyo * HS, 0.3 * HS))
						bone(hd.whisk[kk][m], wp, np, 0.045 - m * 0.01)
						wp = np
					end

					local fl = math.sin(clock * 5 + kk)
					tri(hd.frill[kk][1], hd.frill[kk][2],
						Hp(sx * 0.28, 0.12, 0.25), Hp(sx * 0.28, -0.08, 0.35),
						Hp(sx * (0.9 + 0.08 * fl), 0.18 + 0.1 * math.sin(clock * 6 + kk), 1.0))
				end

				-- CANH TO + CANH NHO (2D phang; canh nho nam DUOI canh to, lo ra phia sau)
				local fwdS = fwdAt(WING_S)
				local rightS = fwdS:Cross(UP)
				rightS = rightS.Magnitude > 0.001 and rightS.Unit or Vector3.new(1, 0, 0)
				d.wph = (d.wph2 or 0) + (6 + 4 * (d.flare or 0)) * dt -- vo canh manh hon khi sap cham dat
				d.wph2 = d.wph
				local ph0 = d.wph + d.phase
				local asc, bsc = 1 - 0.5 * fold, 1 - 0.25 * fold
				local wBase = 0.28 + 0.95 * fold
				local wAmp = 0.62 * (1 + 0.8 * (d.flare or 0)) * (1 - fold) + 0.05 * fold

				for side = 1, 2 do
					local s = side == 1 and 1 or -1

					-- canh to
					do
						local lat = rightS * s
						local S = P[WING_S] + UP * (dia[WING_S] * 0.4)
						local Sb = P[WING_B] + UP * (dia[WING_B] * 0.1)
						local function Q(a, b) return wpt(S, lat, fwdS, a * asc, b * bsc, wBase, wAmp, ph0, 0.16) end
						local E = Q(1.5, 0.5)
						local Wr = Q(2.9, 0.75)
						local claw = Q(3.2, 1.3)
						local tips, Ms = {}, {}
						for j = 1, 4 do
							local psi = math.rad(FYAW[j])
							tips[j] = Q(2.9 + math.cos(psi) * FLEN[j], 0.75 - math.sin(psi) * FLEN[j])
						end
						for j = 1, 3 do -- khe giua cac ngon: keo khuyet vao
							local mid = (tips[j] + tips[j + 1]) / 2
							Ms[j] = mid + (Wr - mid) * 0.3
						end
						local w = d.wings[side]
						bone(w.bones[1], S, E, 0.2)
						bone(w.bones[2], E, Wr, 0.15)
						bone(w.bones[3], Wr, claw, 0.1)
						for j = 1, 4 do bone(w.bones[3 + j], Wr, tips[j], 0.075) end

						local wi = 1
						for j = 1, 3 do
							tri(w.wd[wi], w.wd[wi + 1], Wr, tips[j], Ms[j])
							tri(w.wd[wi + 2], w.wd[wi + 3], Wr, Ms[j], tips[j + 1])
							wi = wi + 4
							bone(w.edge[j * 2 - 1], tips[j], Ms[j], 0.045)
							bone(w.edge[j * 2], Ms[j], tips[j + 1], 0.045)
							local bd = w.beads[j]
							bd.Size = Vector3.new(0.16, 0.16, 0.16)
							bd.CFrame = CFrame.new(Ms[j] + (Wr - Ms[j]).Unit * 0.3)
						end
						tri(w.wd[13], w.wd[14], Wr, tips[4], Sb)
						tri(w.wd[15], w.wd[16], S, Wr, Sb)
						tri(w.wd[17], w.wd[18], S, E, Wr)
						bone(w.edge[7], tips[4], Sb, 0.045)
						bone(w.edge[8], Sb, S, 0.045)

						-- hieu ung: bi sang dau ngon + bui sang roi tu dau canh
						for j = 1, 4 do
							local o = w.orbs[j]
							local sz = 0.12 + 0.08 * math.sin(clock * 7 + j * 1.3 + side)
							o.Size = Vector3.new(sz, sz, sz)
							o.CFrame = CFrame.new(tips[j])
						end
						local drift = -fwdS * 0.8 - UP * 0.9 + lat * 0.25
						for kd = 1, 2 do
							local u = (clock * 0.85 + kd * 0.25 + side * 0.11) % 1
							local sz = 0.04 + 0.1 * (1 - u)
							w.dust[kd].Size = Vector3.new(sz, sz, sz)
							w.dust[kd].CFrame = CFrame.new(tips[kd] + drift * (u * 1.8))
							w.dustE[kd].fade = (1 - u) * (1 - fold)
						end
					end
				end

				-- 4 CHAN gan vao bap vai / dui, co chuyen dong tre khop (khong cung don)
				for li = 1, 4 do
					local sp = LEGS[li]
					local idx, s, sc, ph, kind = sp[1], sp[2], sp[3], sp[4], sp[5]
					local f = fwdAt(idx)
					local r = f:Cross(UP)
					r = r.Magnitude > 0.001 and r.Unit or Vector3.new(1, 0, 0)
					local lat = r * s
					local t = clock * 2.6 + d.phase + ph
					local hip = P[idx] + lat * (dia[idx] * 0.32) - UP * (dia[idx] * 0.12)
					local knee, foot
					if kind == 1 then -- chan truoc: co lai duoi nguc
						knee = hip + lat * (0.22 * sc) + f * (0.3 * sc + 0.08 * math.sin(t)) - UP * (0.38 * sc)
						foot = knee - f * (0.38 * sc + 0.1 * math.sin(t - 0.7)) - UP * (0.4 * sc + 0.06 * math.sin(t - 1.2)) + lat * 0.05
					else -- chan sau: duoi ra phia sau
						knee = hip + lat * (0.26 * sc) - f * (0.2 * sc - 0.08 * math.sin(t)) - UP * (0.4 * sc)
						foot = knee - f * (0.5 * sc + 0.12 * math.sin(t - 0.8)) - UP * (0.3 * sc + 0.06 * math.sin(t - 1.3)) + lat * 0.05
					end

					-- tren dat: chan 2 doan IK, buoc theo nhip di bo / chay, ban chan bam mat dat
					if fold > 0.001 and d.gyT then
						local gyv = d.gyT[idx]
						local gt = d.gait + LEGGAIT[li]
						local stA = d.stride
						local fb = Vector3.new(hip.X, gyv + 0.06, hip.Z) + lat * 0.12
						local gfoot = fb + f * (stA * math.sin(gt)) + UP * (0.26 * math.max(0, math.cos(gt)) * math.min(1, stA / 0.3))
						local l1 = 0.55 * sc
						local dvv = gfoot - hip
						local dl = dvv.Magnitude
						local dst = math.clamp(dl, 0.12, 2 * l1 - 0.03)
						local dir = dl > 0.001 and dvv / dl or -UP
						local aa = dst / 2
						local hh2 = math.sqrt(math.max(0, l1 * l1 - aa * aa))
						local pole = lat * 0.9 + f * (kind == 1 and 0.3 or -0.2)
						pole = pole - dir * pole:Dot(dir)
						pole = pole.Magnitude > 0.001 and pole.Unit or lat
						knee = knee:Lerp(hip + dir * aa + pole * hh2, fold)
						foot = foot:Lerp(hip + dir * dst, fold)
					end

					-- bap thit ngay cho moc chan
					local m = d.musc[li]
					local mp = P[idx] + lat * (dia[idx] * 0.34) - UP * (dia[idx] * 0.05)
					if kind == 1 then
						m.Size = Vector3.new(0.38, 0.55, 0.65)
					else
						m.Size = Vector3.new(0.46, 0.68, 0.8)
					end
					m.CFrame = CFrame.lookAt(mp, mp + f) * CFrame.Angles(0, 0, s * 0.25)

					local lg = d.legs[li]
					elim(lg[1], hip, knee, 0.38 * sc)
					elim(lg[2], knee, foot, 0.2 * sc)
					local fd = foot - knee
					fd = fd.Magnitude > 0.001 and fd.Unit or f
					lg[3].Size = Vector3.new(0.22 * sc, 0.14 * sc, 0.34 * sc)
					lg[3].CFrame = CFrame.lookAt(foot, foot + fd)
					for cc = 1, 2 do
						local tipP = foot + fd * (0.3 * sc) + lat * ((cc - 1.5) * 0.14 * sc) - UP * ((0.08 + 0.05 * math.sin(clock * 5 + cc + ph)) * sc)
						bone(lg[3 + cc], foot, tipP, 0.055 * sc)
					end
				end

				-- LONG DUOI
				local tE = P[N]
				local tv = P[N] - P[N - 1]
				local dT = tv.Magnitude > 0.001 and tv.Unit or Vector3.new(0, 0, 1)
				local YAW = { -0.55, 0, 0.55 }
				local LEN = { 1.0, 1.5, 1.0 }
				local WID = { 0.28, 0.36, 0.28 }
				for kk = 1, 3 do
					local yaw = YAW[kk] + math.sin(clock * 5 + kk * 1.3) * 0.25
					local dir = (rotY(dT, yaw) + UP * (0.1 + math.sin(clock * 4 + kk) * 0.15)).Unit
					local sideV = dir:Cross(UP)
					sideV = sideV.Magnitude > 0.001 and sideV.Unit or Vector3.new(1, 0, 0)
					local tip = tE + dir * LEN[kk]
					local mid = tE + dir * (LEN[kk] * 0.45)
					local tt = d.tail[kk]
					tri(tt[1], tt[2], tE, mid + sideV * WID[kk], mid - sideV * WID[kk])
					tri(tt[3], tt[4], mid + sideV * WID[kk], tip, mid - sideV * WID[kk])
				end

				-- TIA SANG
				for kk = 1, 3 do
					local sk = d.spark[kk]
					local pos = P[sk.idx] + Vector3.new(
						math.sin(clock * 2.3 + kk * 1.7), math.cos(clock * 1.9 + kk * 2.1), math.sin(clock * 2.7 + kk)) * 0.5
					local sz = 0.07 + 0.05 * math.sin(clock * 6 + kk) ^ 2
					sk.p.Size = Vector3.new(sz, sz, sz)
					sk.p.CFrame = CFrame.new(pos)
				end

				-- BUI (dap dat / chay)
				if c.pet then
					for _, pf in ipairs(d.puff) do
						if pf.life > 0 then
							pf.life = pf.life - dt
							pf.vel = pf.vel * math.max(0, 1 - dt * 2.5) + UP * dt * 0.9
							pf.pos = pf.pos + pf.vel * dt
							local u = math.max(0, pf.life / pf.max)
							local sz = pf.sz * (1 + 1.8 * (1 - u))
							pf.p.Size = Vector3.new(sz, sz, sz)
							pf.p.CFrame = CFrame.new(pf.pos)
							pf.e.fade = u * 0.8
						else
							pf.e.fade = 0
						end
					end
				end

				-- DO TRONG SUOT + MAU CAU VONG (mau cap nhat 1 frame/2 cho nhe may)
				for _, e in ipairs(d.list) do
					local v = e.vj and (d.vis[e.vi] + d.vis[e.vj]) / 2 or d.vis[e.vi]
					local bs = e.base
					if e.sh then bs = bs + e.sh * math.sin(clock * 3 + e.cx * 25) end -- mang canh long lanh
					local t = 1 - v * (1 - bs) * (e.fade or 1)
					if v < 0.03 then t = 1 end
					if math.abs(t - e.t) > 0.035 or (t == 1 and e.t ~= 1) then
						e.t = t
						e.p.Transparency = t
					end
					if colorTick and t < 1 then
						local ck = e.ck
						if ck == 1 then
							e.p.Color = rb(hue0 + e.cx * 0.45, 0.7, 1)
						elseif ck == 2 then
							e.p.Color = rb(hue0 + 0.5 + e.cx, 0.75, 1)
						elseif ck == 3 then
							e.p.Color = rb(hue0 + e.cx, 0.3, 1)
						end
					end
				end
			end
		end)

		local function setDragon(on)
			dragOn = on
			view.Visible = dragOn or petOn
			if not on then
				for plr, d in pairs(dragons) do
					if plr ~= player then hideDragon(d) end
				end
			end
		end

		local function setPet(on)
			petOn = on
			view.Visible = dragOn or petOn
			if not on and dragons[player] then hideDragon(dragons[player]) end
		end

		-- addToggle("ESP", "Dragon ESP", setDragon) -- Dragon ESP van tat, bo dau -- de bat lai
		addLabel("Player", "Pet")
		addToggle("Player", "Dragon Pet", setPet)
	end

	local flyActiveShared = false -- Anti Fling bo qua khi dang bay (de toc do bay vo han khong bi keo lai)
	--==================== FLY (bay + animation lo lung) ====================
	-- Khong chen instance nao vao nhan vat/game: chi dat van toc cho HumanoidRootPart va xoay cac khop (Motor6D.C0) ngay tren may ban.
	-- Dieu khien: joystick/WASD bay theo huong camera (nhin len = bay len). Nut UP/DOWN tren man hinh (hoac Space/E len, Ctrl/Q xuong).
	-- Cham dat khi dang bay xuong = tu dong ha canh + animation tiep dat.
	do
		local FLY_STEP, FLY_MIN = 15, 15 -- moi lan bam +/- doi 15, khong gioi han toi da
		local flySpeed = 45
		local flyOn = false
		local flyConn, animConn, landConn, landState
		local curChar, hum, root, J, params, standH
		local c0 = {}
		local prevAutoRotate = true
		local vel = Vector3.zero
		local yaw, t = 0, 0
		local K = { fast = 0, hf = 0, aF = 0, aR = 0, aU = 0, pF = 0, pR = 0, pU = 0, vy = 0, yawRate = 0, sideT = 1 }
		local S -- cac lo xo giam chan cho tung bo phan co the
		local newSprings
		local upHeld, downHeld = false, false
		local takeT, launched = nil, false
		local flySet

		local TAKE_CROUCH, TAKE_TOTAL = 0.22, 0.8
		local LAND_T = 0.55

		local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
		local function ease(x) x = clamp(x, 0, 1) return x * x * (3 - 2 * x) end
		local function angDiff(a, b) return (b - a + math.pi) % (2 * math.pi) - math.pi end

		local function setT(j, cf, tbl)
			tbl = tbl or c0
			if j and tbl[j] then j.C0 = tbl[j] * cf end
		end

		local function getJoints(c, h, r)
			local j = {}
			if h.RigType == Enum.HumanoidRigType.R15 then
				local function m(p, n) local x = c:FindFirstChild(p); return x and x:FindFirstChild(n) end
				j.rig = "R15"
				j.root = m("LowerTorso", "Root")
				j.waist = m("UpperTorso", "Waist")
				j.neck = m("Head", "Neck")
				j.rs, j.ls = m("RightUpperArm", "RightShoulder"), m("LeftUpperArm", "LeftShoulder")
				j.re, j.le = m("RightLowerArm", "RightElbow"), m("LeftLowerArm", "LeftElbow")
				j.rh, j.lh = m("RightUpperLeg", "RightHip"), m("LeftUpperLeg", "LeftHip")
				j.rk, j.lk = m("RightLowerLeg", "RightKnee"), m("LeftLowerLeg", "LeftKnee")
				if not (j.root and j.waist and j.neck) then return nil end
			else
				local torso = c:FindFirstChild("Torso")
				if not torso then return nil end
				j.rig = "R6"
				j.root = r:FindFirstChild("RootJoint")
				j.neck = torso:FindFirstChild("Neck")
				j.rs, j.ls = torso:FindFirstChild("Right Shoulder"), torso:FindFirstChild("Left Shoulder")
				j.rh, j.lh = torso:FindFirstChild("Right Hip"), torso:FindFirstChild("Left Hip")
				if not j.root then return nil end
			end
			local tbl = {}
			for k, v in pairs(j) do
				if k ~= "rig" and typeof(v) == "Instance" then tbl[v] = v.C0 end
			end
			return j, tbl
		end

		-- p: lean, roll, head, ny, twist, breath, drop, armSwR/L, abdR/L, elbR/L, hipR/L, kneeR/L
		local function applyPose(Jt, tbl, p)
			if Jt.rig == "R15" then
				setT(Jt.root, CFrame.new(0, -p.drop, 0) * CFrame.Angles(-p.lean * 0.65 + p.breath, 0, p.roll), tbl)
				setT(Jt.waist, CFrame.Angles(-p.lean * 0.35 - p.breath, p.twist, p.roll * 0.4), tbl)
				setT(Jt.neck, CFrame.Angles(p.head, p.ny or 0, -p.roll * 0.5), tbl)
				setT(Jt.rs, CFrame.Angles(p.armSwR, 0, p.abdR), tbl)
				setT(Jt.ls, CFrame.Angles(p.armSwL, 0, -p.abdL), tbl)
				setT(Jt.re, CFrame.Angles(p.elbR, 0, 0), tbl)
				setT(Jt.le, CFrame.Angles(p.elbL, 0, 0), tbl)
				setT(Jt.rh, CFrame.Angles(p.hipR, 0, 0), tbl)
				setT(Jt.lh, CFrame.Angles(p.hipL, 0, 0), tbl)
				setT(Jt.rk, CFrame.Angles(-p.kneeR, 0, 0), tbl)
				setT(Jt.lk, CFrame.Angles(-p.kneeL, 0, 0), tbl)
			else -- R6 (truc khop khac R15, it test hon)
				setT(Jt.root, CFrame.Angles(p.lean, p.roll, 0), tbl)
				setT(Jt.neck, CFrame.Angles(-p.head, 0, 0), tbl)
				setT(Jt.rs, CFrame.Angles(-p.abdR, 0, p.armSwR), tbl)
				setT(Jt.ls, CFrame.Angles(-p.abdL, 0, -p.armSwL), tbl)
				setT(Jt.rh, CFrame.Angles(0, 0, p.hipR), tbl)
				setT(Jt.lh, CFrame.Angles(0, 0, -p.hipL), tbl)
			end
		end

		local function restoreJoints(Jt, tbl)
			if not Jt then return end
			for k, v in pairs(Jt) do
				if k ~= "rig" and typeof(v) == "Instance" and v.Parent then
					if tbl[v] then v.C0 = tbl[v] end
					v.Transform = CFrame.new()
				end
			end
		end

		--==== TIEP DAT (chay sau khi tat Fly) ====
		local function cancelLanding()
			if landConn then landConn:Disconnect() landConn = nil end
			if landState then
				for inst, cf in pairs(landState.tbl) do
					if inst.Parent then inst.C0 = cf end
				end
				landState = nil
			end
		end

		local function startLanding(c, h, r, j, tbl, impact)
			cancelLanding()
			landState = { tbl = tbl }
			local grounded = impact ~= nil
			local lt, fallV = 0, impact or 0
			landConn = RunService.RenderStepped:Connect(function(dt)
				if not gui.Parent or not h.Parent or not r.Parent or player.Character ~= c or h.Health <= 0 then
					cancelLanding()
					return
				end
				lt = lt + dt
				if not grounded then
					fallV = math.max(fallV, -r.AssemblyLinearVelocity.Y)
					if h.FloorMaterial ~= Enum.Material.Air then
						grounded, lt = true, 0
					elseif lt > 8 then
						cancelLanding()
					end
					return
				end
				local u = lt / LAND_T
				if u >= 1 then cancelLanding() return end
				local str = clamp(fallV / 45, 0.35, 1)
				local w = (u < 0.3) and ease(u / 0.3) or (1 - ease((u - 0.3) / 0.7)) -- ep nhanh, bat len cham
				w = w * str
				applyPose(j, tbl, {
					lean = 0.35 * w, roll = 0, head = -0.25 * w, twist = 0, breath = 0, drop = 0.7 * w,
					armSwR = 0.5 * w, armSwL = 0.5 * w, abdR = 0.30 * w + 0.1, abdL = 0.30 * w + 0.1, elbR = 0.5 * w, elbL = 0.5 * w,
					hipR = 0.8 * w, hipL = 0.8 * w, kneeR = 1.3 * w, kneeL = 1.3 * w,
				})
			end)
		end

		--==== BAY ====
		local function stopTracks()
			local a = hum and hum:FindFirstChildOfClass("Animator")
			if a then
				for _, tr in ipairs(a:GetPlayingAnimationTracks()) do tr:Stop(0) end
			end
		end

		local function groundRay()
			local pos = root.Position
			local res = workspace:Raycast(pos, Vector3.new(0, -(standH + 10), 0), params)
			local d = res and (pos.Y - res.Position.Y) or math.huge
			return res, d
		end

		local function release(skipLand)
			local c, h, r, j, tbl = curChar, hum, root, J, c0
			if animConn then animConn:Disconnect() animConn = nil end
			if h and h.Parent then
				h.PlatformStand = false
				h.AutoRotate = prevAutoRotate
				pcall(function() h:ChangeState(Enum.HumanoidStateType.Freefall) end)
			end
			local wasGrounded = false
			if r and r.Parent then
				local _, d = groundRay()
				wasGrounded = d < standH + 1.2
				r.AssemblyLinearVelocity = vel * 0.3
			end
			restoreJoints(j, tbl)
			curChar, hum, root, J = nil, nil, nil, nil
			takeT = nil
			if c and not skipLand and h and h.Parent and h.Health > 0 and r and r.Parent and gui.Parent and player.Character == c then
				startLanding(c, h, r, j, tbl, wasGrounded and math.max(-vel.Y, 15) or nil)
			end
		end

		local function bind(c)
			local h = c and c:FindFirstChildOfClass("Humanoid")
			local r = c and c:FindFirstChild("HumanoidRootPart")
			if not (h and r and h.Health > 0) then return false end
			cancelLanding()
			local j, tbl = getJoints(c, h, r)
			if not j then return false end
			curChar, hum, root, J, c0 = c, h, r, j, tbl
			params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { c }
			standH = (h.RigType == Enum.HumanoidRigType.R15) and (h.HipHeight + r.Size.Y / 2) or 3
			prevAutoRotate = h.AutoRotate
			h.AutoRotate = false
			h.PlatformStand = true
			local lv = r.CFrame.LookVector
			yaw = math.atan2(-lv.X, -lv.Z)
			vel = Vector3.zero
			K.fast, K.hf, K.aF, K.aR, K.aU, K.pF, K.pR, K.pU, K.vy, K.yawRate = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
			K.sideT = 1
			S = newSprings()
			local _, gd = groundRay()
			if gd < standH + 0.8 then
				takeT, launched = 0, false              -- dung tren dat: ngoi xuong lay da roi bat nhay len
			else
				takeT, launched = TAKE_CROUCH, true     -- dang o tren khong: chi co chan roi dang ra
			end
			local a = h:FindFirstChildOfClass("Animator")
			if a then
				if animConn then animConn:Disconnect() end
				animConn = a.AnimationPlayed:Connect(function(tr) tr:Stop(0) end)
			end
			return true
		end

		function newSprings()
			local function sp() return { x = 0, v = 0 } end
			return {
				pitch = sp(), roll = sp(), twist = sp(), neck = sp(), ny = sp(), side = { x = 1, v = 0 },
				rsX = sp(), lsX = sp(), rsZ = sp(), lsZ = sp(), reX = sp(), leX = sp(),
				rhX = sp(), lhX = sp(), rkX = sp(), lkX = sp(),
			}
		end

		-- lo xo giam chan: x'' = k*(muc tieu - x) - c*x' + luc quan tinh
		local function spr(s, target, k, c, dt, force)
			local n = math.max(1, math.ceil(dt / 0.008))
			local h = dt / n
			for _ = 1, n do
				s.v = s.v + (k * (target - s.x) - c * s.v + (force or 0)) * h
				s.x = s.x + s.v * h
			end
			s.x = clamp(s.x, -3, 3)
			return s.x
		end

		local function lerpN(a, b, x) return a + (b - a) * x end

		local function pose(dt, speed)
			local f, hf = K.fast, K.hf
			local nrm = speed * 4
			local aN = clamp(K.aF / nrm, -1.5, 1.5) -- gia toc truoc/sau (+ = dang tang toc, - = dang phanh)
			local rN = clamp(K.aR / nrm, -1.5, 1.5) -- gia toc ngang
			local uN = clamp(K.aU / nrm, -1.5, 1.5) -- gia toc doc
			local yr = clamp(K.yawRate, -6, 6)
			local vy = clamp(K.vy, -1, 1)
			local down, up = math.max(-vy, 0), math.max(vy, 0)
			local idle = 1 - f

			-- trong so cac giai doan cat canh
			local cW, tuckW, upW = 0, 0, 0
			if takeT then
				if not launched then
					cW = ease(takeT / TAKE_CROUCH)
				else
					local u = clamp((takeT - TAKE_CROUCH) / (TAKE_TOTAL - TAKE_CROUCH), 0, 1)
					tuckW = 1 - ease(u)
					upW = math.sin(u * math.pi)
				end
			end

			-- hai chan KHONG doi xung: 1 chan hoi co (dan dau), 1 chan co manh. Cua sang ben nao thi chan ben do co nhieu
			if yr > 1.0 then K.sideT = -1 elseif yr < -1.0 then K.sideT = 1 end
			local side = spr(S.side, K.sideT, 7, 6, dt)
			local tR = clamp(0.5 + 0.5 * side, 0, 1) -- 1 = chan phai co nhieu
			local tL = 1 - tR
			local leadHip, tuckHip = -0.05 - 0.22 * f, 0.50 + 0.25 * f
			local leadKnee, tuckKnee = 0.35 + 0.05 * f, 0.85 + 0.40 * f
			local comH = cW * 0.6 + tuckW * 0.7 + up * 0.5
			local comK = cW * 1.0 + tuckW * 0.9 + up * 0.6
			-- moi bo phan dao dong rieng (tan so khong trung nhau) nen khong bao gio dong bo may moc
			local w1, w2, w3, w4 = math.sin(t * 1.3), math.sin(t * 1.1 + 1.7), math.sin(t * 0.9 + 3.1), math.sin(t * 1.7 + 0.6)
			local hipRT = lerpN(leadHip, tuckHip, tR) + comH + 0.05 * w1
			local hipLT = lerpN(leadHip, tuckHip, tL) + comH + 0.05 * w2
			local kneeRT = lerpN(leadKnee, tuckKnee, tR) + comK + 0.07 * (0.5 + 0.5 * w3)
			local kneeLT = lerpN(leadKnee, tuckKnee, tL) + comK + 0.07 * (0.5 + 0.5 * w4)

			local armBase = -0.12 - 0.50 * f + down * 0.9 - cW * 0.7 + upW * 2.0
			local abdBase = 0.34 - 0.20 * f + down * 0.25 + upW * 0.3
			local elbBase = 0.30 - 0.15 * f + cW * 0.3

			local leanT = 0.08 + hf * 0.95 + down * 0.45 + cW * 0.35
			local rollT = clamp(yr * 0.09, -0.55, 0.55) * (0.4 + hf)
			local twistT = clamp(yr * 0.05, -0.3, 0.3) + 0.05 * math.sin(t * 0.8) * idle
			local nyT = clamp(yr * 0.10, -0.5, 0.5) -- dau nhin vao huong cua truoc than

			-- luc quan tinh (giong con lac nguoc): tang toc -> phan tren ngua ra sau, tay chan bi keo ra sau;
			-- phanh gap -> than, tay, chan bi vang ve phia truoc roi dao dong tat dan
			local lean = spr(S.pitch, leanT, 80, 11, dt, -aN * 28)
			local roll = spr(S.roll, rollT, 80, 11, dt, rN * 18)
			local twist = spr(S.twist, twistT, 75, 10.5, dt)
			local neck = spr(S.neck, math.min(leanT * 0.8, 0.9), 30, 6, dt, aN * 16)
			local ny = spr(S.ny, nyT, 30, 6, dt)
			local armF = -aN * 26
			local rsX = spr(S.rsX, armBase + 0.05 * w1, 36, 7.2, dt, armF)
			local lsX = spr(S.lsX, armBase + 0.05 * w2, 34, 6.9, dt, armF * 0.85)
			local rsZ = spr(S.rsZ, abdBase + 0.07 * math.sin(t * 1.5 + 1), 36, 7.2, dt, -uN * 14)
			local lsZ = spr(S.lsZ, abdBase + 0.07 * math.sin(t * 1.5 + 3.2), 34, 6.9, dt, -uN * 14)
			local reX = spr(S.reX, elbBase + 0.06 * math.sin(t * 1.9), 40, 7, dt, math.abs(aN) * 10)
			local leX = spr(S.leX, elbBase + 0.06 * math.sin(t * 1.6 + 2), 38, 6.8, dt, math.abs(aN) * 10)
			local hipF = -aN * 30
			local rhX = spr(S.rhX, hipRT, 44, 8, dt, hipF)
			local lhX = spr(S.lhX, hipLT, 42, 7.8, dt, hipF * 0.9)
			local kF = uN * 14 + math.abs(aN) * 6
			local rkX = spr(S.rkX, kneeRT, 52, 8.6, dt, kF)
			local lkX = spr(S.lkX, kneeLT, 50, 8.4, dt, kF * 0.9)

			applyPose(J, c0, {
				lean = lean, roll = roll + 0.035 * math.sin(t * 0.9) * idle, head = neck, ny = ny, twist = twist,
				breath = 0.025 * math.sin(t * 1.2), drop = cW * 0.5,
				armSwR = rsX, armSwL = lsX, abdR = rsZ, abdL = lsZ, elbR = reX, elbL = leX,
				hipR = rhX, hipL = lhX, kneeR = rkX, kneeL = lkX,
			})
		end

		local hasSphere = true
		local function castSphere(origin, dir)
			if hasSphere then
				local ok, res = pcall(function() return workspace:Spherecast(origin, 1.6, dir, params) end)
				if ok then return res end
				hasSphere = false
			end
			return workspace:Raycast(origin, dir, params)
		end

		-- chong xuyen tuong / san / tran: truot doc be mat thay vi di xuyen
		local function collide(v, dt, gRes)
			local sp = v.Magnitude
			for _ = 1, 2 do
				if sp < 0.5 then break end
				local res = castSphere(root.Position, v.Unit * (sp * dt + 1.2))
				if not res then break end
				local n = res.Normal
				local into = v:Dot(n)
				if into < 0 then v = v - n * into end
				sp = v.Magnitude
			end
			local p = root.Position
			if gRes and v.Y < 0 then
				local maxDown = math.min((gRes.Position.Y + standH - p.Y) / dt, 20)
				if v.Y < maxDown then v = Vector3.new(v.X, maxDown, v.Z) end
			end
			if v.Y > 0 then
				local up = workspace:Raycast(p, Vector3.new(0, 2.8 + v.Y * dt, 0), params)
				if up then
					local allow = (up.Position.Y - 2.8 - p.Y) / dt
					v = Vector3.new(v.X, math.min(v.Y, math.max(allow, 0)), v.Z)
				end
			end
			return v
		end

		local function step(dt)
			if not gui.Parent then
				if flyConn then flyConn:Disconnect() flyConn = nil end
				release(true)
				return
			end
			local c = player.Character
			if c ~= curChar or not (hum and hum.Parent and root and root.Parent) then
				if curChar then release(true) end
				if not bind(c) then return end
			end
			if hum.Health <= 0 then release(true) return end
			dt = math.min(dt, 0.1)
			t = t + dt
			if not hum.PlatformStand then hum.PlatformStand = true end
			stopTracks()

			local gRes, gDist = groundRay()
			local grounded = gDist < standH + 0.8

			-- cat canh: ngoi xuong lay da -> bat nhay len
			if takeT then
				takeT = takeT + dt
				if not launched and takeT >= TAKE_CROUCH then
					launched = true
					vel = Vector3.new(vel.X, 40, vel.Z)
					K.pU = 40
				end
				if takeT >= TAKE_TOTAL then takeT = nil end
			end
			local locked = takeT ~= nil and not launched

			-- huong bay: joystick/WASD theo camera, nhin len thi bay len
			local dir = Vector3.zero
			if not locked then
				local cam = workspace.CurrentCamera
				local look = cam.CFrame.LookVector
				local flat = Vector3.new(look.X, 0, look.Z)
				flat = flat.Magnitude > 1e-3 and flat.Unit or Vector3.new(0, 0, -1)
				local mv = hum.MoveDirection
				local fwd = mv:Dot(flat)
				dir = mv + Vector3.new(0, look.Y * fwd, 0)
				local typing = UIS:GetFocusedTextBox() ~= nil
				local up = upHeld or (not typing and (UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E)))
				local down = downHeld or (not typing and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.Q)))
				dir = dir + Vector3.new(0, (up and 1 or 0) - (down and 1 or 0), 0)
				if dir.Magnitude > 1 then dir = dir.Unit end
			end

			-- bay xuong cham dat -> tu ha canh + tiep dat
			if grounded and not takeT and dir.Y < -0.15 and vel.Y <= 0.5 and flySet then
				flySet(false)
				return
			end

			local speed = flySpeed
			vel = vel:Lerp(dir * speed, 1 - math.exp(-dt * 5)) -- tang/giam toc mem
			vel = collide(vel, dt, gRes)
			local idleF = 1 - clamp(vel.Magnitude / 6, 0, 1)
			local bob = Vector3.new(0, math.sin(t * 1.6) * 0.4 * idleF, 0) -- lo lung nhe khi dung yen

			-- xoay nhan vat ve huong bay (muot)
			local flatV = Vector3.new(vel.X, 0, vel.Z)
			local oldYaw = yaw
			if flatV.Magnitude > 3 then
				local ty = math.atan2(-flatV.X, -flatV.Z)
				yaw = yaw + angDiff(yaw, ty) * (1 - math.exp(-dt * 9))
			end
			local yawRate = angDiff(oldYaw, yaw) / math.max(dt, 1e-3)

			local a = 1 - math.exp(-dt * 8)
			local fastT = clamp(vel.Magnitude / speed, 0, 1)
			local hfT = clamp(flatV.Magnitude / speed, 0, 1)
			K.fast = K.fast + (fastT - K.fast) * a
			K.hf = K.hf + (hfT - K.hf) * a
			K.vy = K.vy + ((vel.Y / speed) - K.vy) * a
			K.yawRate = K.yawRate + (yawRate - K.yawRate) * (1 - math.exp(-dt * 8))
			-- gia toc thuc te theo truc cua nhan vat (X = phai, Y = tren, -Z = truoc)
			local lvel = CFrame.Angles(0, yaw, 0):VectorToObjectSpace(vel)
			local fN, rN, uN = -lvel.Z, lvel.X, lvel.Y
			local ka = 1 - math.exp(-dt * 10)
			local idt = 1 / math.max(dt, 1e-3)
			K.aF = K.aF + (((fN - K.pF) * idt) - K.aF) * ka
			K.aR = K.aR + (((rN - K.pR) * idt) - K.aR) * ka
			K.aU = K.aU + (((uN - K.pU) * idt) - K.aU) * ka
			K.pF, K.pR, K.pU = fN, rN, uN

			root.AssemblyLinearVelocity = vel + bob
			root.AssemblyAngularVelocity = Vector3.zero
			root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
			pose(dt, speed)
		end

		-- nut UP / DOWN tren man hinh (cho dien thoai)
		local pad = Instance.new("Frame")
		pad.Name = "FlyPad"
		pad.Size = UDim2.new(0, 60, 0, 128)
		pad.AnchorPoint = Vector2.new(1, 0.5)
		pad.Position = UDim2.new(1, -16, 0.42, 0) -- nam tren nut nhay cua Roblox, khong de len nhau
		pad.BackgroundTransparency = 1
		pad.Visible = false
		pad.ZIndex = 5
		pad.Parent = gui
		local padScale = newScale(pad, 1)

		local function padBtn(text, y, setHeld)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, 0, 0, 60)
			b.Position = UDim2.new(0, 0, 0, y)
			b.BackgroundColor3 = Color3.fromRGB(34, 34, 40)
			b.BackgroundTransparency = 0.1
			reg(function() b.Text = tr(text) end)
			b.TextColor3 = WHITE
			b.Font = Enum.Font.GothamBold
			b.TextSize = 14
			b.AutoButtonColor = false
			b.ZIndex = 5
			b.Parent = pad
			corner(b, UDim.new(0, 10))
			stroke(b, ACCENT, 1.5)
			local sc = newScale(b, 1)
			b.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					setHeld(true)
					tween(sc, { Scale = 0.9 }, 0.08)
					tween(b, { BackgroundColor3 = ACCENT:Lerp(Color3.fromRGB(20, 20, 24), 0.55) }, 0.1)
				end
			end)
			b.InputEnded:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					setHeld(false)
					tween(sc, { Scale = 1 }, 0.2, Enum.EasingStyle.Back)
					tween(b, { BackgroundColor3 = Color3.fromRGB(34, 34, 40) }, 0.15)
				end
			end)
			return b
		end
		padBtn("UP", 0, function(v) upHeld = v end)
		padBtn("DOWN", 68, function(v) downHeld = v end)

		local function setFly(on)
			flyOn = on
			flyActiveShared = on
			upHeld, downHeld = false, false
			if on then
				cancelLanding()
				pad.Visible = true
				padScale.Scale = 0.7
				tween(padScale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
				if not flyConn then flyConn = RunService.RenderStepped:Connect(step) end
			else
				pad.Visible = false
				if flyConn then flyConn:Disconnect() flyConn = nil end
				release()
			end
		end

		gui.Destroying:Connect(function()
			if flyConn then flyConn:Disconnect() flyConn = nil end
			release(true)
			cancelLanding()
		end)

		addLabel("Player", "Flight")
		local _flyBtn
		_flyBtn, flySet = addToggle("Player", "Fly", setFly)
		addQuickToggle("Player", "Fly")
		-- hang toc do bay: [ - ]  Toc Do Bay: N  [ + ]  (moi lan bam doi 15, khong gioi han)
		do
			local pgP = pages["Player"]
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -4, 0, 37)
			row.BackgroundTransparency = 1
			row.Parent = pgP

			local function mkBtn(text, xs, xo)
				local wrap, face = make3D(row, 34, C_FACE)
				wrap.Size = UDim2.new(0, 46, 0, 37)
				wrap.Position = UDim2.new(xs, xo, 0, 0)
				face.Text = text
				face.TextColor3 = ACCENT
				face.Font = Enum.Font.GothamBlack
				face.TextSize = 22
				return face
			end
			local minus = mkBtn("-", 0, 0)
			local plus = mkBtn("+", 1, -46)

			local mid = Instance.new("TextLabel")
			mid.Size = UDim2.new(1, -104, 1, -3)
			mid.Position = UDim2.new(0, 52, 0, 0)
			mid.BackgroundColor3 = C_SURF
			mid.BorderSizePixel = 0
			mid.TextColor3 = TEXT
			mid.Font = Enum.Font.GothamMedium
			mid.Parent = row
			corner(mid, UDim.new(0, 9))
			stroke(mid, C_LINE, 1)
			fitText(mid, 13)
			local function refreshSpeed() mid.Text = tr("Fly Speed") .. ": " .. flySpeed end
			reg(refreshSpeed)

			minus.MouseButton1Click:Connect(function()
				flySpeed = math.max(FLY_MIN, flySpeed - FLY_STEP)
				refreshSpeed()
			end)
			plus.MouseButton1Click:Connect(function()
				flySpeed = flySpeed + FLY_STEP
				refreshSpeed()
			end)
		end
	end

	--==================== ANTI FLING ====================
	-- 1) Tat va cham voi nguoi choi khac (chi o may ban)  2) Neu bi quang bat thuong thi dung lai va tra ve cho cu
	do
		local AF_SPEED_LIMIT = 150    -- toc do ngang toi da cho phep (studs/s)
		local AF_SPIN_LIMIT = 50      -- toc do xoay toi da cho phep
		local afOn = false
		local origCollide = {}        -- nho lai CanCollide goc de tra khi tat
		local lastSafe, lastStamp = nil, 0

		local function restoreCollide()
			for part, v in pairs(origCollide) do
				if part and part.Parent then part.CanCollide = v end
			end
			origCollide = {}
		end

		local afStepped, afBeat
		afStepped = RunService.Stepped:Connect(function()
			if not gui.Parent then
				afStepped:Disconnect()
				return
			end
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
		end)

		afBeat = RunService.Heartbeat:Connect(function()
			if not gui.Parent then
				afBeat:Disconnect()
				return
			end
			if not afOn then return end
			if flyActiveShared then lastSafe = nil return end
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not hrp then
				lastSafe = nil
				return
			end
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
		end)

		local function setAF(on)
			afOn = on
			lastSafe = nil
			if not on then restoreCollide() end
		end

		addLabel("Player", "Protection")
		addToggle("Player", "Anti Fling", setAF, true) -- true = tu bat khi chay script
		addQuickToggle("Player", "Anti Fling")
	end

	--==================== MENU: SLIDER + CHUC NANG CO BAN ====================
	-- addSlider: thanh keo + o nhap so + nut chon so co san. Callback nhan gia tri moi.
	do
		local RS = game:GetService("RunService")
		local TeleportService = game:GetService("TeleportService")
		local HttpService = game:GetService("HttpService")
		local Lighting = game:GetService("Lighting")
		local VirtualUser = game:GetService("VirtualUser")

		local cons, restores = {}, {}
		local function keep(c) cons[#cons + 1] = c return c end
		gui.Destroying:Connect(function()
			for _, c in ipairs(cons) do pcall(function() c:Disconnect() end) end
			for _, f in ipairs(restores) do pcall(f) end
		end)

		local function safe(name, fn)
			local ok2, e2 = pcall(fn)
			if not ok2 then warn("[Puhz Menu] Loi muc " .. name .. ": " .. tostring(e2)) end
		end

		local function getHum()
			local c = player.Character
			return c and c:FindFirstChildOfClass("Humanoid")
		end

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

		local function flash(b, key, t)
			if not b then return end
			b.Text = tr(key)
			delay_(t or 1.5, function()
				local r = refreshOf[b]
				if b and b.Parent and r then r() end
			end)
		end

		-- ===================== PLAYER: DI CHUYEN (chay that) =====================
		addLabel("Player", "Movement")

		safe("Speed/Jump", function()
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

			keep(RS.Heartbeat:Connect(function()
				local h = getHum()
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
			restores[#restores + 1] = function()
				speedOn, jumpOn = false, false
				restoreMove()
			end

			addToggle("Player", "Speed", function(on)
				speedOn = on
				if on then
					local h = getHum()
					if h and h == cur then oWS = h.WalkSpeed end
				else
					restoreMove()
				end
			end)
			addQuickToggle("Player", "Speed")
			speedS = addSlider("Player", "Walk Speed", 16, 300, 50, 1, { 16, 50, 100, 200 })

			addToggle("Player", "Jump Power", function(on)
				jumpOn = on
				if on then
					local h = getHum()
					if h and h == cur then oJP, oUJP = h.JumpPower, h.UseJumpPower end
				else
					restoreMove()
				end
			end)
			addQuickToggle("Player", "Jump Power")
			jumpS = addSlider("Player", "Jump Power", 50, 350, 100, 1, { 50, 100, 150, 250 })
		end)

		safe("InfiniteJump", function()
			local ijOn = false
			keep(UIS.JumpRequest:Connect(function()
				if not ijOn then return end
				local h = getHum()
				if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
			end))
			addToggle("Player", "Infinite Jump", function(on) ijOn = on end)
			addQuickToggle("Player", "Infinite Jump")
		end)

		safe("Noclip", function()
			-- Xuyen tuong nhung van di bo tren dat, khong roi void, nhan vat phat sang cyan khi dang bat
			local ncOn, changed = false, {}
			local lastY, lastChar
			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Exclude

			local function removeGlow()
				local c = player.Character
				local g = c and c:FindFirstChild("NoclipGlow")
				if g then g:Destroy() end
			end

			keep(RS.Stepped:Connect(function()
				if not ncOn then return end
				local c = player.Character
				if not c then return end
				local hum = c:FindFirstChildOfClass("Humanoid")
				local hrp = c:FindFirstChild("HumanoidRootPart")
				if not (hum and hrp) then return end

				if c ~= lastChar then -- hoi sinh: reset do cao cu
					lastChar, lastY = c, nil
					rayParams.FilterDescendantsInstances = { c }
				end

				-- phat sang de biet dang noclip
				if not c:FindFirstChild("NoclipGlow") then
					local hl = Instance.new("Highlight")
					hl.Name = "NoclipGlow"
					hl.FillColor = Color3.fromRGB(0, 255, 255)
					hl.FillTransparency = 0.5
					hl.OutlineColor = WHITE
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.Parent = c
				end

				for _, p in ipairs(c:GetDescendants()) do
					if p:IsA("BasePart") and p.CanCollide then
						changed[p] = true
						p.CanCollide = false
					end
				end

				-- giu tren mat dat: raycast xuong tim san
				local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -60, 0), rayParams)
				local standY
				if hit then
					standY = hit.Position.Y + hum.HipHeight + hrp.Size.Y / 2
					lastY = standY
				else
					standY = lastY -- khong co san: giu do cao cu, khong roi void
				end
				if not standY then return end

				local vel = hrp.AssemblyLinearVelocity
				if hrp.Position.Y <= standY + 0.3 and vel.Y <= 0 then
					hrp.AssemblyLinearVelocity = Vector3.new(vel.X, 0, vel.Z)
					local pos = hrp.Position
					hrp.CFrame = CFrame.new(pos.X, standY, pos.Z) * (hrp.CFrame - hrp.CFrame.Position)
				end
			end))

			local function undo()
				removeGlow()
				for p in pairs(changed) do
					if p and p.Parent then p.CanCollide = true end
				end
				changed = {}
				lastY, lastChar = nil, nil
			end
			restores[#restores + 1] = function() ncOn = false undo() end
			addToggle("Player", "Noclip", function(on)
				ncOn = on
				if not on then undo() end
			end)
			addQuickToggle("Player", "Noclip")
		end)

		safe("Gravity", function()
			local gOn, gOrig, gS = false, workspace.Gravity, nil
			restores[#restores + 1] = function()
				if gOn then workspace.Gravity = gOrig end
			end
			addToggle("Player", "Gravity", function(on)
				gOn = on
				if on then
					gOrig = workspace.Gravity
					workspace.Gravity = gS.get()
				else
					workspace.Gravity = gOrig
				end
			end)
			gS = addSlider("Player", "Gravity", 0, 400, 196, 1, { 196, 100, 50, 10 }, function(v)
				if gOn then workspace.Gravity = v end
			end)
		end)

		addLabel("Player", "Camera & Misc")

		safe("CameraFOV", function()
			local fovOn, fovOrig, fovS = false, 70, nil
			keep(RS.RenderStepped:Connect(function()
				if not fovOn then return end
				local cam = workspace.CurrentCamera
				if cam then cam.FieldOfView = fovS.get() end
			end))
			restores[#restores + 1] = function()
				local cam = workspace.CurrentCamera
				if fovOn and cam then cam.FieldOfView = fovOrig end
			end
			addToggle("Player", "Camera FOV", function(on)
				fovOn = on
				local cam = workspace.CurrentCamera
				if on then
					if cam then fovOrig = cam.FieldOfView end
				elseif cam then
					cam.FieldOfView = fovOrig
				end
			end)
			fovS = addSlider("Player", "Camera FOV", 30, 120, 90, 1, { 70, 90, 100, 120 })
		end)

		safe("AntiAFK", function()
			local afkOn = false
			keep(player.Idled:Connect(function()
				if not afkOn then return end
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new())
				end)
			end))
			addToggle("Player", "Anti AFK", function(on) afkOn = on end)
			addQuickToggle("Player", "Anti AFK")
		end)

		-- ===================== PLAYER: PORT TU CYBER HUB =====================
		addLabel("Player", "Extra Movement")
		safe("ExtraMove", function()
			local bhOn, csOn, spOn, hdOn = false, false, false, false
			local csS
			local spParams = RaycastParams.new()
			spParams.FilterType = Enum.RaycastFilterType.Exclude

			local function hidePlayers(v)
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= player and plr.Character then
						for _, part in ipairs(plr.Character:GetDescendants()) do
							if part:IsA("BasePart") then
								part.LocalTransparencyModifier = v
							elseif part:IsA("Decal") then
								pcall(function() part.LocalTransparencyModifier = v end)
							end
						end
					end
				end
			end

			keep(RS.RenderStepped:Connect(function(dt)
				if not (bhOn or csOn) then return end
				local ch = player.Character
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				if not (hum and hrp) then return end
				local moving = hum.MoveDirection.Magnitude > 0
				if bhOn and moving and hum.FloorMaterial ~= Enum.Material.Air then
					hum.Jump = true
				end
				if csOn and csS and moving then
					hrp.CFrame = hrp.CFrame + hum.MoveDirection * (csS.get() * dt)
				end
			end))

			keep(RS.Heartbeat:Connect(function()
				if not spOn then return end
				local ch = player.Character
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				if not hrp then return end
				spParams.FilterDescendantsInstances = { ch }
				if workspace:Raycast(hrp.Position, hrp.CFrame.LookVector * 2, spParams) then
					local v = hrp.AssemblyLinearVelocity
					hrp.AssemblyLinearVelocity = Vector3.new(v.X, 35, v.Z)
				end
			end))

			local acc = 0
			keep(RS.Heartbeat:Connect(function(dt)
				if not hdOn then return end
				acc = acc + dt
				if acc < 0.3 then return end
				acc = 0
				hidePlayers(1)
			end))

			restores[#restores + 1] = function()
				bhOn, csOn, spOn = false, false, false
				if hdOn then
					hdOn = false
					hidePlayers(0)
				end
			end

			addToggle("Player", "Bhop", function(on) bhOn = on end)
			addToggle("Player", "CFrame Speed", function(on) csOn = on end)
			csS = addSlider("Player", "CFrame Speed", 10, 300, 48, 1, { 48, 72, 120, 200 })
			addToggle("Player", "Wall Climb", function(on) spOn = on end)
			addToggle("Player", "Hide Other Players", function(on)
				hdOn = on
				if on then hidePlayers(1) else hidePlayers(0) end
			end)
		end)

		-- ===================== FIX LAG (chay that) =====================
		addLabel("Fix Lag", "Graphics")
		safe("muc-6", function()
			local shOrig, lowOrig = Lighting.GlobalShadows, nil
			addToggle("Fix Lag", "Disable Shadows", function(on)
				if on then shOrig = Lighting.GlobalShadows end
				if on then
					Lighting.GlobalShadows = false
				else
					Lighting.GlobalShadows = shOrig
				end
			end)
			addToggle("Fix Lag", "Low Graphics", function(on)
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
			local fb = {}
			addLabel("Fix Lag", "Lighting")
			addToggle("Fix Lag", "Fullbright", function(on)
				if on then
					fb = {
						Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd,
						OutdoorAmbient = Lighting.OutdoorAmbient, Ambient = Lighting.Ambient,
					}
					Lighting.Brightness = 2
					Lighting.ClockTime = 14
					Lighting.FogEnd = 100000
					Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 150)
					Lighting.Ambient = Color3.fromRGB(150, 150, 150)
				else
					for k, v in pairs(fb) do Lighting[k] = v end
				end
			end)
			addQuickToggle("Fix Lag", "Fullbright")
		end)

		-- ===================== FIX LAG: FPS BOOSTER (PORT TU CYBER HUB) =====================
		addLabel("Fix Lag", "Performance")
		safe("FPSBoost", function()
			local orig = setmetatable({}, { __mode = "k" })
			local on = false
			local function restore()
				for p, m in pairs(orig) do
					if p and p.Parent then pcall(function() p.Material = m end) end
				end
				orig = setmetatable({}, { __mode = "k" })
			end
			restores[#restores + 1] = function() on = false restore() end
			addToggle("Fix Lag", "FPS Booster", function(v)
				on = v
				if v then
					spawn_(function()
						local n = 0
						for _, p in ipairs(workspace:GetDescendants()) do
							if not on then break end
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
					restore()
				end
			end)
		end)

		-- ===================== SERVER / HOP SV (chay that) =====================
		addLabel("Server", "Hop Server")
		safe("muc-7", function()
			local busy = false
			local function serverList(order)
				local ok, body = pcall(function()
					return game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=" .. order .. "&limit=100")
				end)
				if not ok then return nil end
				local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
				if ok2 and data and data.data then return data.data end
				return nil
			end

			-- order: "Asc" = it nguoi truoc, "Desc" = dong nguoi truoc; random: chon ngau nhien trong danh sach
			local function hop(btn, order, random)
				if busy then return end
				busy = true
				if btn then btn.Text = tr("Searching servers...") end
				spawn_(function()
					local list = serverList(order)
					local picks = {}
					if list then
						for _, sv in ipairs(list) do
							if sv.id ~= game.JobId and sv.playing and sv.maxPlayers and sv.playing < sv.maxPlayers then
								picks[#picks + 1] = sv
							end
						end
					end
					if #picks == 0 then
						if btn then btn.Text = tr("No server found") end
						wait_(1.5)
					else
						local sv = random and picks[math.random(1, #picks)] or picks[1]
						if btn then btn.Text = tr("Teleporting...") end
						pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, sv.id, player) end)
						wait_(3)
					end
					if btn and btn.Parent and refreshOf[btn] then refreshOf[btn]() end
					busy = false
				end)
			end

			local b1, b2, b3
			b1 = addButton("Server", "Hop Server", function() hop(b1, "Asc", true) end)
			b2 = addButton("Server", "Hop Low Server", function() hop(b2, "Asc", false) end)
			b3 = addButton("Server", "Hop Full Server", function() hop(b3, "Desc", false) end)

			addButton("Server", "Rejoin Server", function()
				pcall(function()
					if #Players:GetPlayers() <= 1 then
						TeleportService:Teleport(game.PlaceId, player)
					else
						TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
					end
				end)
			end)

			local bc
			bc = addButton("Server", "Copy Job ID", function()
				if setclipboard then
					pcall(setclipboard, game.JobId)
					flash(bc, "Copied!")
				else
					flash(bc, "Not supported")
				end
			end)

			addLabel("Server", "Auto Hop")
			local autoOn = false
			local delayS
			addToggle("Server", "Auto Hop", function(on)
				autoOn = on
				if not on then return end
				spawn_(function()
					local t = 0
					while autoOn and gui.Parent do
						wait_(1)
						t = t + 1
						if t >= delayS.get() then
							t = 0
							hop(nil, "Asc", true)
						end
					end
				end)
			end)
			delayS = addSlider("Server", "Auto Hop Delay (s)", 10, 300, 60, 1, { 30, 60, 120, 300 })
		end)

		-- ===================== COMBAT / ESP: PORT TU CYBER HUB (T. Puhz) =====================
		-- Da noi code that: Hitbox, Aimbot, Team Check, FOV, Custom Targets/Teamers, Auto Clicker, Touch Teleport,
		-- Name/Health/Distance/Skeleton ESP. Muc con "TODO" la muc Cyber Hub khong co. Box ESP/Fly/Noclip giu nguyen.
		local PORT = { team = false, targets = "", teamers = "" }
		function PORT.match(plr, str)
			if not str or str == "" then return false end
			local u, d = plr.Name:lower(), plr.DisplayName:lower()
			for n in string.gmatch(str, "[^,%s]+") do
				n = n:lower()
				if u:find(n, 1, true) or d:find(n, 1, true) then return true end
			end
			return false
		end
		function PORT.isTeamer(plr)
			if PORT.match(plr, PORT.teamers) then return true end
			return PORT.team and player.Team ~= nil and plr.Team ~= nil and player.Team == plr.Team
		end

		safe("Combat-Port", function()
			local hbOn, hbSize = false, 2
			local hbOrig = setmetatable({}, { __mode = "k" })
			local aimOn, fovShow, fovSize = false, false, 100
			local acOn, ttOn = false, false

			-- vong FOV: Frame nam trong gui cua menu, khong chen gi vao game
			local fovRing = Instance.new("Frame")
			fovRing.Name = "AimFOV"
			fovRing.AnchorPoint = Vector2.new(0.5, 0.5)
			fovRing.Position = UDim2.new(0.5, 0, 0.5, 0)
			fovRing.Size = UDim2.fromOffset(fovSize * 2, fovSize * 2)
			fovRing.BackgroundTransparency = 1
			fovRing.BorderSizePixel = 0
			fovRing.Visible = false
			fovRing.Parent = gui
			corner(fovRing, UDim.new(1, 0))
			stroke(fovRing, Color3.fromRGB(0, 255, 255), 2)

			local function hbRestore()
				for hrp, o in pairs(hbOrig) do
					if hrp and hrp.Parent then
						hrp.Size, hrp.Transparency, hrp.CanCollide = o[1], o[2], o[3]
					end
				end
				hbOrig = setmetatable({}, { __mode = "k" })
			end

			keep(RS.Heartbeat:Connect(function()
				if not hbOn then return end
				for _, plr in ipairs(Players:GetPlayers()) do
					local ch = plr ~= player and plr.Character
					local hum = ch and ch:FindFirstChildOfClass("Humanoid")
					local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
					if hum and hrp then
						if hum.Health > 0 and not PORT.isTeamer(plr) then
							if not hbOrig[hrp] then hbOrig[hrp] = { hrp.Size, hrp.Transparency, hrp.CanCollide } end
							hrp.Size = Vector3.new(hbSize, hbSize, hbSize)
							hrp.Transparency = 0.7
							hrp.CanCollide = false
						elseif hbOrig[hrp] then
							local o = hbOrig[hrp]
							hrp.Size, hrp.Transparency, hrp.CanCollide = o[1], o[2], o[3]
							hbOrig[hrp] = nil
						end
					end
				end
			end))

			keep(RS.RenderStepped:Connect(function()
				if not aimOn then return end
				local c = workspace.CurrentCamera
				local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if not (c and me) then return end
				local mid = c.ViewportSize / 2
				local best, bestD = nil, math.huge
				for _, plr in ipairs(Players:GetPlayers()) do
					local ch = plr ~= player and plr.Character
					local hum = ch and ch:FindFirstChildOfClass("Humanoid")
					local head = ch and ch:FindFirstChild("Head")
					if hum and head and hum.Health > 0 and not PORT.isTeamer(plr)
						and (PORT.targets == "" or PORT.match(plr, PORT.targets)) then
						local p, on = c:WorldToViewportPoint(head.Position)
						if on then
							local d = (Vector2.new(p.X, p.Y) - mid).Magnitude
							if (not fovShow or d <= fovSize) and d < bestD then best, bestD = head, d end
						end
					end
				end
				if best then c.CFrame = CFrame.new(c.CFrame.Position, best.Position) end
			end))

			spawn_(function()
				while gui.Parent do
					wait_(0.1)
					if acOn and type(mouse1click) == "function" then pcall(mouse1click) end
				end
			end)

			local lastTap = 0
			keep(UIS.InputBegan:Connect(function(i, gp)
				if not ttOn or gp then return end
				if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
				local now = tick()
				if now - lastTap <= 0.35 then
					local ch = player.Character
					local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
					local c = workspace.CurrentCamera
					if hrp and c and hrp.AssemblyLinearVelocity.Magnitude < 1 then
						local mid = c.ViewportSize / 2
						local ray = c:ViewportPointToRay(mid.X, mid.Y)
						local rp = RaycastParams.new()
						rp.FilterType = Enum.RaycastFilterType.Exclude
						rp.FilterDescendantsInstances = { ch }
						local hit = workspace:Raycast(ray.Origin, ray.Direction * 1500, rp)
						if hit then hrp.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0)) end
					end
				end
				lastTap = now
			end))

			restores[#restores + 1] = function()
				aimOn, acOn, ttOn = false, false, false
				if hbOn then hbOn = false hbRestore() end
				pcall(function() fovRing:Destroy() end)
			end

			-- o nhap chu (Custom Targets / Custom Teamers)
			local function addInput(tab, key, onChange)
				local pg = pages[tab]
				if not pg then return end
				local wrap = Instance.new("Frame")
				wrap.Size = UDim2.new(1, -4, 0, 34)
				wrap.BackgroundColor3 = C_FACE
				wrap.BorderSizePixel = 0
				wrap.Parent = pg
				corner(wrap, UDim.new(0, 9))
				stroke(wrap, C_LINE, 1)
				local tb = Instance.new("TextBox")
				tb.Size = UDim2.new(1, -16, 1, 0)
				tb.Position = UDim2.new(0, 8, 0, 0)
				tb.BackgroundTransparency = 1
				tb.ClearTextOnFocus = false
				tb.Text = ""
				tb.TextColor3 = TEXT
				tb.PlaceholderColor3 = C_MUTED
				tb.Font = Enum.Font.GothamMedium
				tb.TextSize = 13
				tb.TextXAlignment = Enum.TextXAlignment.Left
				tb.Parent = wrap
				reg(function() tb.PlaceholderText = tr(key) end)
				tb:GetPropertyChangedSignal("Text"):Connect(function() onChange(tb.Text) end)
			end

			addLabel("Combat", "Hitbox")
			addToggle("Combat", "Hitbox", function(on)
				hbOn = on
				if not on then hbRestore() end
			end)
			addSlider("Combat", "Hitbox Size", 2, 50, 2, 1, { 2, 5, 10, 20 }, function(v) hbSize = v end)

			addLabel("Combat", "Aimbot")
			addToggle("Combat", "Aimbot", function(on) aimOn = on end)
			addToggle("Combat", "Team Check", function(on) PORT.team = on end)
			addToggle("Combat", "Wall Check", function(on) --[[ TODO ]] end)
			addToggle("Combat", "Show FOV Circle", function(on)
				fovShow = on
				fovRing.Visible = on
			end)
			addLabel("Combat", "Aim Settings")
			addSlider("Combat", "FOV Size", 10, 500, 100, 1, { 60, 100, 150, 250 }, function(v)
				fovSize = v
				fovRing.Size = UDim2.fromOffset(v * 2, v * 2)
			end)
			addSlider("Combat", "Smoothness", 1, 100, 20, 1, { 5, 20, 50, 100 }, function(v) --[[ TODO ]] end)
			addCycle("Combat", "Aim Part", { "Head", "Torso", "Random" }, 1, function(v) --[[ TODO ]] end)
			addCycle("Combat", "Target", { "Closest", "Lowest HP", "Closest to Crosshair" }, 1, function(v) --[[ TODO ]] end)
			addCycle("Combat", "Aim Mode", { "Auto", "Hold" }, 1, function(v) --[[ TODO ]] end)

			addLabel("Combat", "Targeting")
			addInput("Combat", "Custom Targets", function(s) PORT.targets = s end)
			addInput("Combat", "Custom Teamers", function(s) PORT.teamers = s end)

			addLabel("Combat", "Utility")
			addToggle("Combat", "Auto Clicker", function(on) acOn = on end)
			addToggle("Combat", "Touch Teleport", function(on) ttOn = on end)
		end)

		safe("ESP-Port", function()
			local nameOn, hpOn, distOn, skelOn = false, false, false, false
			local folder = Instance.new("Folder")
			folder.Name = "ESPInfo"
			folder.Parent = gui
			local labels, skel = {}, {}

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

			local function getLabel(plr)
				local l = labels[plr]
				if l then return l end
				l = Instance.new("TextLabel")
				l.Name = plr.Name
				l.AnchorPoint = Vector2.new(0.5, 1)
				l.Size = UDim2.fromOffset(180, 34)
				l.BackgroundTransparency = 1
				l.Font = Enum.Font.GothamBold
				l.TextSize = 12
				l.TextColor3 = Color3.fromRGB(255, 255, 120)
				l.TextStrokeTransparency = 0.4
				l.Visible = false
				l.Parent = folder
				labels[plr] = l
				return l
			end

			local function boneLine(plr, i)
				local t = skel[plr]
				if not t then
					t = {}
					skel[plr] = t
				end
				local f = t[i]
				if f then return f end
				f = Instance.new("Frame")
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.BackgroundColor3 = Color3.fromRGB(255, 0, 255)
				f.BorderSizePixel = 0
				f.Visible = false
				f.Parent = folder
				t[i] = f
				return f
			end

			local function hidePlayer(plr)
				local l = labels[plr]
				if l then l.Visible = false end
				local t = skel[plr]
				if t then
					for _, f in pairs(t) do f.Visible = false end
				end
			end

			local function hideAllIfOff()
				if nameOn or hpOn or distOn or skelOn then return end
				for plr in pairs(labels) do hidePlayer(plr) end
				for plr in pairs(skel) do hidePlayer(plr) end
			end

			keep(Players.PlayerRemoving:Connect(function(plr)
				local l = labels[plr]
				if l then l:Destroy() end
				labels[plr] = nil
				local t = skel[plr]
				if t then
					for _, f in pairs(t) do f:Destroy() end
				end
				skel[plr] = nil
			end))

			keep(RS.RenderStepped:Connect(function()
				if not (nameOn or hpOn or distOn or skelOn) then return end
				local c = workspace.CurrentCamera
				if not c then return end
				local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= player then
						local ch = plr.Character
						local hum = ch and ch:FindFirstChildOfClass("Humanoid")
						local head = ch and ch:FindFirstChild("Head")
						local root = ch and ch:FindFirstChild("HumanoidRootPart")
						if hum and head and root and hum.Health > 0 then
							-- ten / mau / khoang cach
							local l = getLabel(plr)
							if nameOn or hpOn or distOn then
								local p = c:WorldToViewportPoint(head.Position + Vector3.new(0, 1.6, 0))
								if p.Z > 0 then
									local first = {}
									if nameOn then first[#first + 1] = plr.Name end
									if distOn and me then
										first[#first + 1] = math.floor((root.Position - me.Position).Magnitude) .. "m"
									end
									local txt = (#first > 0) and ("[" .. table.concat(first, " | ") .. "]") or ""
									if hpOn then
										txt = txt .. ((txt ~= "") and "\n" or "") .. "HP: " .. math.floor(hum.Health)
									end
									l.Text = txt
									l.Position = UDim2.fromOffset(p.X, p.Y)
									l.Visible = true
								else
									l.Visible = false
								end
							else
								l.Visible = false
							end

							-- khung xuong
							local t = skel[plr]
							if skelOn then
								local bones = (ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("LowerTorso")) and R15 or R6
								for i, pair in ipairs(bones) do
									local f = boneLine(plr, i)
									local a, b = ch:FindFirstChild(pair[1]), ch:FindFirstChild(pair[2])
									if a and b then
										local pa = c:WorldToViewportPoint(a.Position)
										local pb = c:WorldToViewportPoint(b.Position)
										if pa.Z > 0 and pb.Z > 0 then
											local dx, dy = pb.X - pa.X, pb.Y - pa.Y
											f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 2)
											f.Position = UDim2.fromOffset((pa.X + pb.X) / 2, (pa.Y + pb.Y) / 2)
											f.Rotation = math.deg(math.atan2(dy, dx))
											f.Visible = true
										else
											f.Visible = false
										end
									else
										f.Visible = false
									end
								end
								t = skel[plr]
								for i = #bones + 1, #t do t[i].Visible = false end
							elseif t then
								for _, f in pairs(t) do f.Visible = false end
							end
						else
							hidePlayer(plr)
						end
					end
				end
			end))

			addLabel("ESP", "ESP Options")
			addToggle("ESP", "Name ESP", function(on) nameOn = on hideAllIfOff() end)
			addToggle("ESP", "Health ESP", function(on) hpOn = on hideAllIfOff() end)
			addToggle("ESP", "Distance ESP", function(on) distOn = on hideAllIfOff() end)
			addToggle("ESP", "Skeleton ESP", function(on) skelOn = on hideAllIfOff() end)
			addToggle("ESP", "Tracer", function(on) --[[ TODO ]] end)
			addToggle("ESP", "Chams", function(on) --[[ TODO ]] end)
			addToggle("ESP", "Team Color", function(on) --[[ TODO ]] end)
			addCycle("ESP", "ESP Color", { "White", "Red", "Green", "Blue", "Rainbow" }, 1, function(v) --[[ TODO ]] end)
		end)

		-- ===================== AUTO TELE (CHUA CO CHUC NANG: Cyber Hub khong co) =====================
		addLabel("Auto Tele", "Auto Teleport")
		addToggle("Auto Tele", "Auto Tele", function(on) --[[ TODO ]] end)
		addToggle("Auto Tele", "Loop Tele", function(on) --[[ TODO ]] end)
		addSlider("Auto Tele", "Tele Delay (s)", 0.1, 10, 1, 0.1, { 0.5, 1, 2, 5 }, function(v) --[[ TODO ]] end)
		addCycle("Auto Tele", "Target", { "Nearest", "Random", "Selected" }, 1, function(v) --[[ TODO ]] end)
		addLabel("Auto Tele", "Position")
		addButton("Auto Tele", "Tele to Player", function() --[[ TODO ]] end)
		addButton("Auto Tele", "Tele to Spawn", function() --[[ TODO ]] end)
		addButton("Auto Tele", "Save Position", function() --[[ TODO ]] end)
		addButton("Auto Tele", "Tele to Saved", function() --[[ TODO ]] end)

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
	end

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
