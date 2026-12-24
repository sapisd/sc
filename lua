-- S Mutasi Webhook (Delta) - UI ramai + splash loading + 1 pesan per akun + aktivitas + mutasi + diambil + online/offline + verifikasi
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local TCS = game:GetService("TextChatService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local kunciAkun = tostring(player.UserId)

local FILE = "S_MutasiWebhook.json"
local GIANT_MIN = 900     -- persen minimal agar dianggap Giant
local TARGET_POHON = 140  -- perkiraan jumlah pohon (untuk tampilan loading)
local JEDA = 1            -- detik menggabung perubahan sebelum pesan di-update
local JARAK_POHON = 20    -- jarak (stud) dianggap "dekat pohon"
local MUTASI = {"Shiny","Wet","Bloom","Electric","Chocolate","Gold","Toxic",
    "Candy Cane","Diamond","Rainbow","Volcanic","Dark Matter","Frozen","Void",
    "Astral","Nebula","Divine","Giant"}
local URUT = {}
for i, m in ipairs(MUTASI) do URUT[m] = i end
local EMOJI = {Shiny = "✨", Wet = "💧", Bloom = "🌸", Electric = "⚡", Chocolate = "🍫",
    Gold = "🥇", Toxic = "☣️", ["Candy Cane"] = "🍬", Diamond = "💎", Rainbow = "🌈",
    Volcanic = "🌋", ["Dark Matter"] = "🌑", Frozen = "❄️", Void = "🕳️",
    Astral = "🌌", Nebula = "🔮", Divine = "👼", Giant = "🦍"}

-- ===== Simpan / muat =====
local cfg = {webhook = "", pilih = {}, x = 20, y = 120, buka = true, pesanAkun = {}}
pcall(function()
    if isfile and isfile(FILE) then
        for k, v in pairs(Http:JSONDecode(readfile(FILE))) do cfg[k] = v end
    end
end)
if type(cfg.pesanAkun) ~= "table" then cfg.pesanAkun = {} end

-- Simpan; data pesan akun lain ikut dijaga supaya tidak saling menimpa
local function simpan()
    pcall(function()
        local ok, disk
        if isfile and isfile(FILE) then
            ok, disk = pcall(function() return Http:JSONDecode(readfile(FILE)) end)
            if ok and type(disk) == "table" and type(disk.pesanAkun) == "table" then
                for k, v in pairs(disk.pesanAkun) do
                    if k ~= kunciAkun then cfg.pesanAkun[k] = v end
                end
            end
        end
        if ok and type(disk) == "table" and type(disk.tempatAkun) == "table" then
                cfg.tempatAkun = cfg.tempatAkun or {}
                for k, v in pairs(disk.tempatAkun) do
                    if k ~= kunciAkun then cfg.tempatAkun[k] = v end
                end
            end
        writefile(FILE, Http:JSONEncode(cfg))
    end)
end

cfg.buka = true -- selalu tampil menu dulu, lalu menutup sendiri
local lama = cfg.pilih
cfg.pilih = {}
for _, m in ipairs(MUTASI) do cfg.pilih[m] = lama[m] end

-- Hentikan instance lama kalau script dijalankan ulang
local env = getgenv and getgenv() or _G
env.SMutasiRejoin = nil

-- ===== Pixel art (sapi & kapak) =====
env.SMSapi = {w=30, h=28,
    pal={{15,12,14},{226,205,160},{184,155,110},{120,95,85},{244,240,233},{52,40,38},{255,255,255},{150,120,105},{236,230,222},{214,128,135},{20,14,14},{208,200,192},{236,160,163},{250,190,190},{120,55,65},{150,75,85},{196,112,122}},
    px={5,0,1,1,24,0,1,1,4,1,1,1,5,1,1,2,6,1,1,1,23,1,1,1,24,1,1,2,25,1,1,1,4,2,1,1,5,2,2,2,7,2,1,1,22,2,1,1,23,2,2,2,25,2,1,1,3,3,1,1,4,3,1,2,5,3,1,3,6,3,2,2,8,3,1,1,21,3,1,1,22,3,2,2,24,3,1,3,25,3,1,2,26,3,1,1,3,4,1,1,4,4,1,2,5,4,1,3,6,4,2,2,8,4,1,1,15,4,1,1,21,4,1,1,22,4,2,2,24,4,1,3,25,4,1,2,26,4,1,1,4,5,1,1,5,5,1,3,6,5,3,2,9,5,6,1,15,5,1,4,16,5,5,1,21,5,3,2,24,5,1,3,25,5,1,1,4,6,1,1,5,6,1,2,6,6,1,3,7,6,2,2,9,6,2,5,11,6,1,6,12,6,1,7,13,6,1,4,14,6,2,7,16,6,1,4,17,6,1,7,18,6,3,5,21,6,2,2,23,6,1,3,24,6,1,2,25,6,1,1,5,7,1,1,6,7,1,3,7,7,1,2,8,7,2,5,10,7,3,6,13,7,1,5,14,7,2,8,16,7,3,5,19,7,1,6,20,7,2,5,22,7,1,2,23,7,1,3,24,7,1,1,1,8,5,1,6,8,1,6,7,8,1,5,8,8,6,6,14,8,5,5,19,8,2,6,21,8,2,5,23,8,1,9,24,8,5,1,0,9,1,1,1,9,5,6,6,9,2,5,8,9,6,6,14,9,4,5,18,9,5,6,23,9,1,5,24,9,5,9,29,9,1,1,0,10,1,1,1,10,2,6,3,10,3,10,6,10,2,5,8,10,5,6,13,10,6,5,19,10,4,6,23,10,1,5,24,10,3,10,27,10,2,9,29,10,1,1,1,11,1,1,2,11,2,6,4,11,2,10,6,11,1,5,7,11,2,6,9,11,4,4,13,11,4,5,17,11,4,4,21,11,2,6,23,11,1,5,24,11,2,10,26,11,2,9,28,11,1,1,1,12,1,1,2,12,3,6,5,12,2,10,7,12,3,6,10,12,1,7,11,12,1,11,12,12,1,6,13,12,5,5,18,12,1,7,19,12,1,11,20,12,2,5,22,12,1,6,23,12,2,10,25,12,3,9,28,12,1,1,2,13,2,1,4,13,6,6,10,13,2,11,12,13,1,6,13,13,5,5,18,13,2,11,20,13,1,5,21,13,1,12,22,13,1,5,23,13,3,9,26,13,2,1,4,14,1,1,5,14,1,6,6,14,1,1,7,14,7,6,14,14,7,5,21,14,1,12,22,14,1,5,23,14,1,1,24,14,1,9,25,14,1,1,5,15,2,1,7,15,1,5,8,15,6,6,14,15,7,5,21,15,1,12,22,15,1,5,23,15,2,1,6,16,1,1,7,16,1,5,8,16,5,6,13,16,7,5,20,16,1,12,21,16,2,5,23,16,1,1,7,17,1,1,8,17,3,6,11,17,8,13,19,17,1,5,20,17,1,12,21,17,1,5,22,17,1,1,7,18,1,1,8,18,1,5,9,18,1,13,10,18,10,14,20,18,1,13,21,18,1,5,22,18,1,1,6,19,1,1,7,19,16,13,23,19,1,1,6,20,1,1,7,20,3,13,10,20,2,15,12,20,6,13,18,20,2,15,20,20,3,13,23,20,1,1,5,21,1,1,6,21,4,13,10,21,2,15,12,21,6,13,18,21,2,15,20,21,4,13,24,21,1,1,5,22,1,1,6,22,4,13,10,22,2,15,12,22,6,13,18,22,2,15,20,22,4,13,24,22,1,1,6,23,1,1,7,23,16,13,23,23,1,1,6,24,1,1,7,24,5,13,12,24,6,16,18,24,5,13,23,24,1,1,7,25,2,1,9,25,12,17,21,25,2,1,9,26,2,1,11,26,8,13,19,26,2,1,11,27,8,1}}
env.SMKapak = {w=20, h=22,
    pal={{15,12,14},{180,190,202},{215,226,238},{190,128,70},{150,92,48},{105,62,32},{240,248,255},{90,98,112},{115,125,140},{70,45,30}},
    px={2,0,1,1,1,1,1,1,2,1,1,2,3,1,3,1,1,2,1,1,2,2,4,2,6,2,6,1,0,3,1,1,1,3,1,2,2,3,1,3,3,3,6,2,9,3,1,4,10,3,1,5,11,3,1,6,12,3,3,1,0,4,1,1,1,4,1,7,2,4,1,3,3,4,6,2,9,4,3,8,12,4,3,9,15,4,1,1,0,5,1,1,1,5,1,7,2,5,1,3,3,5,6,2,9,5,3,8,12,5,3,9,15,5,1,1,0,6,1,1,1,6,1,7,2,6,1,3,3,6,6,2,9,6,3,8,12,6,3,9,15,6,1,1,0,7,1,1,1,7,1,7,2,7,1,3,3,7,6,2,9,7,3,8,12,7,3,9,15,7,1,1,0,8,1,1,1,8,1,7,2,8,1,3,3,8,4,2,7,8,2,9,9,8,3,8,12,8,3,9,15,8,1,1,0,9,1,1,1,9,1,2,2,9,1,7,3,9,1,3,4,9,1,2,5,9,2,9,7,9,2,2,9,9,1,4,10,9,1,5,11,9,1,6,12,9,3,1,1,10,1,1,2,10,1,7,3,10,3,2,6,10,3,1,9,10,1,4,10,10,1,5,11,10,1,6,12,10,1,1,1,11,1,1,2,11,1,2,3,11,1,7,4,11,1,2,5,11,1,1,8,11,1,1,9,11,1,4,10,11,1,5,11,11,1,6,12,11,1,1,2,12,1,1,3,12,1,2,4,12,1,1,8,12,1,1,9,12,1,4,10,12,1,5,11,12,1,6,12,12,1,1,3,13,1,1,8,13,1,1,9,13,1,4,10,13,1,5,11,13,1,6,12,13,1,1,8,14,1,1,9,14,1,4,10,14,1,5,11,14,1,6,12,14,1,1,8,15,1,1,9,15,1,4,10,15,1,5,11,15,1,6,12,15,1,1,8,16,1,1,9,16,3,10,12,16,1,1,8,17,1,1,9,17,3,10,12,17,1,1,8,18,1,1,9,18,1,4,10,18,1,5,11,18,1,6,12,18,1,1,8,19,1,1,9,19,1,4,10,19,1,5,11,19,1,6,12,19,1,1,8,20,1,1,9,20,1,4,10,20,1,5,11,20,1,6,12,20,1,1,9,21,3,1}}
env.SMGambar = function(data, induk, s, z)
    local h = Instance.new("Frame")
    h.BackgroundTransparency, h.BorderSizePixel = 1, 0
    h.AnchorPoint, h.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
    h.Size, h.ZIndex = UDim2.fromOffset(data.w * s, data.h * s), z
    local d = data.px
    for i = 1, #d, 4 do
        local f, w = Instance.new("Frame"), data.pal[d[i + 3]]
        f.BorderSizePixel, f.ZIndex = 0, z
        f.Position = UDim2.fromOffset(d[i] * s, d[i + 1] * s)
        f.Size = UDim2.fromOffset(d[i + 2] * s, s)
        f.BackgroundColor3 = Color3.fromRGB(w[1], w[2], w[3])
        f.Parent = h
    end
    h.Parent = induk
    return h
end
if env.SMutasiStop then env.SMutasiStop() end
local aktif = true

-- Status online / offline
local statusOnline, sudahOffline, bekuPesan = true, false, false
local jamMasuk, jamKeluar = os.date("%H:%M:%S"), nil
local waktuMasuk, lamaOnline = os.time(), nil
local cachePemain = nil

-- Aktivitas akun
local aktivitasKode, aktivitasTeks, aktivitasSejak = "mulai", "⏳ Membaca aktivitas...", os.time()

-- Timer "Pohon baru di M:SS"
local timerDetik, timerWaktu = nil, 0

local perbaruiPesan -- diisi nanti (pesan render utama)

-- ===== Helper animasi =====
local function tween(o, dur, props, gaya, arah)
    local t = TS:Create(o, TweenInfo.new(dur, gaya or Enum.EasingStyle.Quad,
        arah or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- =====================================================================
-- ===== GUI =====
-- =====================================================================
local gui = Instance.new("ScreenGui")
gui.Name = "SMutasi"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = gethui and gethui() or game:GetService("CoreGui")

local GELAP, ABU, HIJAU, PUTIH = Color3.fromRGB(24,24,30), Color3.fromRGB(45,45,55),
    Color3.fromRGB(40,160,90), Color3.new(1,1,1)
local REDUP = Color3.fromRGB(200,200,200)
local UNGU = Color3.fromRGB(90, 110, 200)
local PELANGI = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 120)),
    ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 190, 60)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(70, 255, 170)),
    ColorSequenceKeypoint.new(0.75, Color3.fromRGB(80, 160, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 80, 120)),
})

local PANEL_W, PANEL_H, ORB = 290, 446, 56
local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
local inset = GuiService:GetGuiInset()
local layarX, layarY = vp.X, vp.Y - inset.Y
local skalaDasar = math.clamp((layarY - 16) / PANEL_H, 0.7, 1) * 0.8

local function jepit(x, y, w, h)
    return math.clamp(x, 0, math.max(0, layarX - w)), math.clamp(y, 0, math.max(0, layarY - h))
end

-- ===== Suara: Kenney Interface Sounds (CC0) dari GitHub =====
-- github.com/Calinou/kenney-interface-sounds
env.SMSuara = {
    volume = 0.7,
    daftar = {
        klik = {"click_001", "click_002", "click_003", "click_004", "click_005", "select_001", "select_002"},
        mulai = {"open_001", "open_002", "open_003", "open_004"},
        sedot = {"maximize_001", "maximize_002", "maximize_003"},
        ledak = {"glass_001", "glass_002", "glass_003", "glass_004"},
        selesai = {"confirmation_001", "confirmation_002", "confirmation_003", "confirmation_004"},
    },
    aset = {},    -- nama file -> aset yang sudah terunduh
    terakhir = {},
}

-- unduh sekali di latar belakang, lalu disimpan di folder workspace executor
task.spawn(function()
    local ambil = getcustomasset or getsynasset
    if not (ambil and writefile and isfile) then return end
    local URL = "https://raw.githubusercontent.com/Calinou/kenney-interface-sounds/master/addons/kenney_interface_sounds/"
    for _, daftar in pairs(env.SMSuara.daftar) do
        for _, nama in ipairs(daftar) do
            task.spawn(function()
                local ok, err = pcall(function()
                    local file = "SMSuara_" .. nama .. ".wav"
                    if not isfile(file) then
                        local data = game:HttpGet(URL .. nama .. ".wav")
                        assert(data:sub(1, 4) == "RIFF", "bukan file wav")
                        writefile(file, data)
                    end
                    env.SMSuara.aset[nama] = ambil(file)
                end)
                if not ok then warn("SMutasi suara " .. nama .. ":", err) end
            end)
        end
    end
end)

function env.SMSuara.main(jenis)
    pcall(function()
        -- pilih varian acak, tidak sama dengan yang barusan
        local siap = {}
        for _, nama in ipairs(env.SMSuara.daftar[jenis]) do
            local id = env.SMSuara.aset[nama]
            if id and id ~= env.SMSuara.terakhir[jenis] then table.insert(siap, id) end
        end
        local id = siap[math.random(1, math.max(1, #siap))]
            or env.SMSuara.terakhir[jenis]
            or "rbxasset://sounds/clickfast.wav" -- cadangan kalau unduhan gagal
        env.SMSuara.terakhir[jenis] = id
        local s = Instance.new("Sound")
        s.Name, s.SoundId, s.Volume = "SMSuara", id, env.SMSuara.volume
        s.Parent = game:GetService("SoundService")
        s:Play()
        game:GetService("Debris"):AddItem(s, 5)
    end)
end

local function buat(kelas, props, parent)
    local o = Instance.new(kelas)
    for k, v in pairs(props) do o[k] = v end
    if o:IsA("GuiObject") then
        o.BorderSizePixel = 0
        Instance.new("UICorner", o).CornerRadius = UDim.new(0, 8)
    end
    o.Parent = parent
    if o:IsA("GuiButton") then
        o.Activated:Connect(function() env.SMSuara.main("klik") end)
    end
    return o
end

local function sudut(o, r)
    local c = o:FindFirstChildOfClass("UICorner")
    if not c then c = Instance.new("UICorner"); c.Parent = o end
    c.CornerRadius = UDim.new(0, r)
    return o
end

local function bulat(o)
    local c = o:FindFirstChildOfClass("UICorner")
    if not c then c = Instance.new("UICorner"); c.Parent = o end
    c.CornerRadius = UDim.new(0.5, 0)
    return o
end

local function gradasi(o, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 90
    g.Parent = o
    return g
end

local function garis(o, warna, tebal, trans)
    local s = Instance.new("UIStroke")
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Color = warna
    s.Thickness = tebal
    s.Transparency = trans or 0
    s.Parent = o
    return s
end

local wadah = nil
local skPanel = Instance.new("UIScale")
skPanel.Scale = skalaDasar

-- Efek riak air saat tombol ditekan
local function ripple(btn, input)
    local ukuran = btn.AbsoluteSize
    if ukuran.X < 2 or ukuran.Y < 2 then return end
    local rx, ry = ukuran.X / 2, ukuran.Y / 2
    pcall(function()
        local p = input.Position
        rx = math.clamp(p.X - btn.AbsolutePosition.X, 0, ukuran.X)
        ry = math.clamp(p.Y - btn.AbsolutePosition.Y, 0, ukuran.Y)
    end)
    local f = (wadah and btn:IsDescendantOf(wadah)) and skPanel.Scale or 1
    if f < 0.2 then f = 1 end
    local r = Instance.new("Frame")
    r.AnchorPoint = Vector2.new(0.5, 0.5)
    r.BackgroundColor3 = PUTIH
    r.BackgroundTransparency = 0.55
    r.BorderSizePixel = 0
    r.Size = UDim2.fromOffset(0, 0)
    r.Position = UDim2.fromScale(rx / ukuran.X, ry / ukuran.Y)
    r.ZIndex = btn.ZIndex + 1
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 0)
    c.Parent = r
    r.Parent = btn
    for i = 1, 8 do
        local px = Instance.new("Frame")
        px.BorderSizePixel = 0
        px.Size = UDim2.fromOffset(5, 5)
        px.Position = r.Position
        px.BackgroundColor3 = Color3.fromHSV(math.random(), 0.5, 1)
        px.ZIndex = btn.ZIndex + 2
        px.Parent = btn
        local a = i / 8 * math.pi * 2
        tween(px, 0.4, {Position = r.Position + UDim2.fromOffset(math.cos(a) * 30, math.sin(a) * 22),
            BackgroundTransparency = 1})
        task.delay(0.45, function() px:Destroy() end)
    end
    local d = math.max(ukuran.X, ukuran.Y) * 2.2 / f
    tween(r, 0.5, {Size = UDim2.fromOffset(d, d), BackgroundTransparency = 1})
    task.delay(0.55, function() r:Destroy() end)
end

-- Efek tekan: mengecil, riak, memantul balik
local function animasi(btn, tanpaRipple)
    btn.ClipsDescendants = true
    local sk = Instance.new("UIScale")
    sk.Parent = btn
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1 then
            tween(sk, 0.08, {Scale = 0.9})
            if not tanpaRipple then ripple(btn, i) end
        end
    end)
    btn.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1 then
            tween(sk, 0.4, {Scale = 1}, Enum.EasingStyle.Back)
        end
    end)
    return sk
end

local koneksi = {}

-- Notif kecil melayang di atas layar
local toastLama = nil
local function toast(teks, warna)
    if not aktif then return end
    task.spawn(function()
        if toastLama then pcall(function() toastLama:Destroy() end) end
        local t = buat("TextLabel", {AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, -60), Size = UDim2.fromOffset(230, 28), BackgroundTransparency = 0.4,
            BackgroundColor3 = Color3.fromRGB(26, 22, 52), Text = teks, TextColor3 = PUTIH,
            Font = Enum.Font.Arcade, TextSize = 11, TextScaled = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 50}, gui)
        sudut(t, 6)
        garis(t, warna or HIJAU, 1.5, 0.3)
        toastLama = t
        tween(t, 0.5, {Position = UDim2.new(0.5, 0, 0, 12)}, Enum.EasingStyle.Back)
        task.wait(2.6)
        if t.Parent then
            tween(t, 0.35, {Position = UDim2.new(0.5, 0, 0, -60), TextTransparency = 1,
                BackgroundTransparency = 1})
            task.wait(0.4)
            t:Destroy()
        end
    end)
end

-- ===== Bola "S" (saat diminimize) =====
cfg.x, cfg.y = jepit(cfg.x, cfg.y,
    cfg.buka and PANEL_W * skalaDasar or ORB, cfg.buka and PANEL_H * skalaDasar or ORB)

local root = buat("Frame", {Position = UDim2.fromOffset(cfg.x, cfg.y),
    Size = UDim2.fromOffset(ORB, ORB), BackgroundTransparency = 1, Visible = false}, gui)

local orbWrap = buat("Frame", {Size = UDim2.fromOffset(ORB, ORB), BackgroundTransparency = 1,
    Visible = not cfg.buka}, root)

local cincin = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(ORB, ORB), BackgroundTransparency = 1}, orbWrap)
bulat(cincin)
local sCincin = garis(cincin, Color3.fromRGB(170, 140, 255), 3, 0.2)
TS:Create(cincin, TweenInfo.new(1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1),
    {Size = UDim2.fromOffset(ORB + 44, ORB + 44)}):Play()
TS:Create(sCincin, TweenInfo.new(1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1),
    {Transparency = 1}):Play()

local logo = buat("TextButton", {Size = UDim2.fromOffset(ORB, ORB), Text = "S",
    Font = Enum.Font.GothamBlack, TextSize = 34, TextColor3 = PUTIH, BackgroundColor3 = UNGU}, orbWrap)
bulat(logo)
local gradLogo = gradasi(logo, PUTIH, Color3.fromRGB(190, 170, 255), 45)
garis(logo, PUTIH, 2, 0.35)
local skLogo = animasi(logo, true)
TS:Create(logo, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
    {Position = UDim2.fromOffset(0, -5)}):Play()

local badge = buat("TextLabel", {Position = UDim2.fromOffset(ORB - 22, -6), Size = UDim2.fromOffset(26, 26),
    BackgroundColor3 = Color3.fromRGB(255, 70, 90), Text = "1", TextColor3 = PUTIH,
    Font = Enum.Font.GothamBlack, TextSize = 13, Visible = false, ZIndex = 5}, orbWrap)
bulat(badge)
local skBadge = Instance.new("UIScale")
skBadge.Parent = badge
local badgeN = 0
local function tambahBadge()
    if wadah and wadah.Visible then return end
    badgeN = badgeN + 1
    badge.Text = badgeN > 9 and "9+" or tostring(badgeN)
    badge.Visible = true
    skBadge.Scale = 1.5
    tween(skBadge, 0.5, {Scale = 1}, Enum.EasingStyle.Elastic)
end

-- ===== Panel utama =====
wadah = buat("Frame", {Size = UDim2.fromOffset(PANEL_W, PANEL_H), BackgroundTransparency = 1,
    Visible = cfg.buka}, root)
skPanel.Parent = wadah

local bingkai = buat("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = PUTIH}, wadah)
sudut(bingkai, 20)
local gradBingkai = Instance.new("UIGradient")
gradBingkai.Color = PELANGI
bingkai.BackgroundTransparency = 1
local garisBingkai = garis(bingkai, PUTIH, 2, 0.25)
gradBingkai.Parent = garisBingkai

local panel = buat("CanvasGroup", {Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4),
    BackgroundColor3 = PUTIH}, wadah)
sudut(panel, 18)
local gradPanel = gradasi(panel, Color3.fromRGB(40, 52, 86), Color3.fromRGB(14, 18, 28), 90)

-- Bintang-bintang melayang di belakang isi
local partikel = buat("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, panel)
local SIMBOL = {"■", "▪"}
for i = 1, 9 do
    local s = buat("TextLabel", {Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1,
        Text = SIMBOL[math.random(1, #SIMBOL)], TextSize = math.random(10, 18),
        TextColor3 = Color3.fromHSV(math.random(), 0.45, 1), TextTransparency = 1}, partikel)
    task.spawn(function()
        task.wait(math.random() * 3)
        while aktif do
            if wadah.Visible then
                local x = math.random(10, PANEL_W - 30)
                s.Position = UDim2.fromOffset(x, PANEL_H - 24)
                s.TextTransparency = 0.3
                local dur = 3 + math.random() * 3
                tween(s, dur, {Position = UDim2.fromOffset(x + math.random(-30, 30), 40),
                    TextTransparency = 1}, Enum.EasingStyle.Sine)
                task.wait(dur + math.random() * 1.5)
            else
                task.wait(1)
            end
        end
    end)
end

-- Header (tarik di sini untuk memindah panel)
local header = buat("Frame", {Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = PUTIH, Active = true}, panel)
gradasi(header, Color3.fromRGB(78, 92, 160), Color3.fromRGB(30, 40, 68), 0)

local judul = buat("TextLabel", {Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -86, 0, 28),
    BackgroundTransparency = 1, Text = "✨ S MUTASI", TextColor3 = PUTIH, Font = Enum.Font.Arcade,
    TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left}, header)
local gradJudul = Instance.new("UIGradient")
gradJudul.Color = PELANGI
gradJudul.Parent = judul

local subJudul = buat("TextLabel", {Position = UDim2.fromOffset(12, 31), Size = UDim2.new(1, -86, 0, 16),
    BackgroundTransparency = 1, Text = "● memuat...", TextColor3 = Color3.fromRGB(120, 255, 170),
    Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left}, header)

-- Tombol minimize BESAR supaya gampang dipencet
local kecilkan = buat("TextButton", {Position = UDim2.new(1, -64, 0, 7), Size = UDim2.fromOffset(56, 38),
    Text = "🔽", Font = Enum.Font.GothamBlack, TextSize = 20, TextColor3 = PUTIH,
    BackgroundColor3 = PUTIH, ZIndex = 3}, header)
gradasi(kecilkan, Color3.fromRGB(255, 110, 130), Color3.fromRGB(200, 50, 90), 90)
garis(kecilkan, PUTIH, 1.5, 0.5)
animasi(kecilkan)

-- Footer status
local status = buat("TextLabel", {Position = UDim2.fromOffset(12, 356), Size = UDim2.new(1, -138, 0, 22),
    BackgroundTransparency = 1, Text = "Siap", TextColor3 = Color3.fromRGB(210, 205, 240),
    Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd}, panel)
status:GetPropertyChangedSignal("Text"):Connect(function()
    status.TextTransparency = 0.85
    tween(status, 0.4, {TextTransparency = 0})
end)

-- Profil pemain di pojok kanan bawah: foto, nama, username
do
    local kartu = buat("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -6),
        Size = UDim2.fromOffset(110, 86), BackgroundColor3 = Color3.fromRGB(28, 24, 56),
        BackgroundTransparency = 0.2}, panel)
    garis(kartu, PUTIH, 1, 0.75)
    local foto = buat("ImageLabel", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4),
        Size = UDim2.fromOffset(48, 48), BackgroundColor3 = ABU,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"}, kartu)
    bulat(foto)
    garis(foto, Color3.fromRGB(170, 140, 255), 2, 0.1)
    buat("TextLabel", {Position = UDim2.fromOffset(4, 54), Size = UDim2.new(1, -8, 0, 15),
        BackgroundTransparency = 1, Text = player.DisplayName, TextColor3 = PUTIH,
        Font = Enum.Font.GothamBold, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd}, kartu)
    buat("TextLabel", {Position = UDim2.fromOffset(4, 69), Size = UDim2.new(1, -8, 0, 13),
        BackgroundTransparency = 1, Text = "@" .. player.Name, TextColor3 = Color3.fromRGB(170, 165, 200),
        Font = Enum.Font.Gotham, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd}, kartu)
end

-- Kolom bawah abu-abu + info sesi di sebelah profil
do
    local kolom = buat("Frame", {Position = UDim2.new(0, 4, 0, 352), Size = UDim2.new(1, -8, 1, -354),
        BackgroundColor3 = Color3.fromRGB(120, 122, 132), BackgroundTransparency = 0.6, ZIndex = 0}, panel)
    sudut(kolom, 12)
    garis(kolom, PUTIH, 1, 0.8)

    local function baris(y)
        return buat("TextLabel", {Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -138, 0, 17),
            BackgroundTransparency = 1, Text = "", TextColor3 = PUTIH, Font = Enum.Font.GothamBold,
            TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left}, panel)
    end
    local lamaMain, fpsPing, jam = baris(380), baris(398), baris(416)

    local mulai, frame = os.clock(), 0
    table.insert(koneksi, RunService.RenderStepped:Connect(function() frame = frame + 1 end))
    task.spawn(function()
        local terakhir = os.clock()
        while aktif do
            task.wait(1)
            local kini = os.clock()
            local fps = math.floor(frame / math.max(kini - terakhir, 0.001) + 0.5)
            frame, terakhir = 0, kini
            local d = math.floor(kini - mulai)
            local ping = 0
            pcall(function() ping = math.floor(player:GetNetworkPing() * 1000) end)
            lamaMain.Text = string.format("⏱️ Sesi %02d:%02d:%02d", d // 3600, d // 60 % 60, d % 60)
            fpsPing.Text = "📶 " .. fps .. " FPS · " .. ping .. " ms"
            jam.Text = "🕒 Jam " .. os.date("%H:%M")
        end
    end)
end

-- Tab bar
local pilihTab
local tabBar = buat("Frame", {Position = UDim2.fromOffset(8, 58), Size = UDim2.fromOffset(270, 32),
    BackgroundColor3 = Color3.fromRGB(28, 24, 56)}, panel)
sudut(tabBar, 10)
local pilTab = buat("Frame", {Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(86, 28),
    BackgroundColor3 = PUTIH}, tabBar)
sudut(pilTab, 8)
gradasi(pilTab, Color3.fromRGB(150, 100, 255), Color3.fromRGB(255, 100, 190), 0)
local tabBtn = {}
for i, nama in ipairs({"🧬 Mutasi", "📊 Live", "⚙️ Setelan"}) do
    local b = buat("TextButton", {Position = UDim2.fromOffset((i - 1) * 90, 0), Size = UDim2.fromOffset(90, 32),
        BackgroundTransparency = 1, Text = nama, Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = Color3.fromRGB(170, 165, 200)}, tabBar)
    tabBtn[i] = b
    b.Activated:Connect(function() pilihTab(i) end)
end

-- Halaman
local halaman = buat("Frame", {Position = UDim2.fromOffset(8, 96), Size = UDim2.fromOffset(270, 254),
    BackgroundTransparency = 1, ClipsDescendants = true}, panel)
local function buatHalaman()
    return buat("Frame", {Size = UDim2.fromOffset(270, 254), BackgroundTransparency = 1}, halaman)
end
local halMutasi, halLive, halSetelan = buatHalaman(), buatHalaman(), buatHalaman()

-- ---------- Halaman 1: Mutasi ----------
local ctr = buat("TextLabel", {Position = UDim2.fromOffset(4, 0), Size = UDim2.fromOffset(130, 28),
    BackgroundTransparency = 1, Text = "", TextColor3 = PUTIH, Font = Enum.Font.GothamBold,
    TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, halMutasi)

local tombolSemua = buat("TextButton", {Position = UDim2.fromOffset(138, 1), Size = UDim2.fromOffset(60, 26),
    Text = "Semua", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = PUTIH,
    BackgroundColor3 = Color3.fromRGB(46, 170, 110)}, halMutasi)
gradasi(tombolSemua, PUTIH, REDUP, 90)
animasi(tombolSemua)
local tombolKosong = buat("TextButton", {Position = UDim2.fromOffset(204, 1), Size = UDim2.fromOffset(60, 26),
    Text = "Kosong", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = PUTIH,
    BackgroundColor3 = Color3.fromRGB(190, 70, 90)}, halMutasi)
gradasi(tombolKosong, PUTIH, REDUP, 90)
animasi(tombolKosong)

local daftarChip = buat("ScrollingFrame", {Position = UDim2.fromOffset(0, 32), Size = UDim2.fromOffset(270, 222),
    BackgroundTransparency = 1, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()}, halMutasi)
buat("UIGridLayout", {CellSize = UDim2.fromOffset(130, 34), CellPadding = UDim2.fromOffset(8, 7)}, daftarChip)

local function hitungPilih()
    local n = 0
    for _, m in ipairs(MUTASI) do if cfg.pilih[m] then n = n + 1 end end
    return n
end
local function segarkanCtr()
    ctr.Text = "✅ Dipilih " .. hitungPilih() .. "/" .. #MUTASI
end

local chipSk, chipGambar = {}, {}
for _, nama in ipairs(MUTASI) do
    local b = buat("TextButton", {Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = PUTIH,
        BackgroundColor3 = Color3.fromRGB(52, 48, 84)}, daftarChip)
    gradasi(b, PUTIH, REDUP, 90)
    local sb = garis(b, Color3.fromRGB(90, 85, 130), 1.2, 0.3)
    local sk = animasi(b)
    table.insert(chipSk, sk)
    local function gambar(anim)
        local on = cfg.pilih[nama]
        b.Text = (on and "✓ " or "") .. (EMOJI[nama] or "•") .. " " .. nama
        local warna = on and Color3.fromRGB(46, 190, 110) or Color3.fromRGB(52, 48, 84)
        local wStroke = on and Color3.fromRGB(150, 255, 200) or Color3.fromRGB(90, 85, 130)
        if anim then
            tween(b, 0.25, {BackgroundColor3 = warna})
            tween(sb, 0.25, {Color = wStroke})
            sk.Scale = 1.12
            tween(sk, 0.5, {Scale = 1}, Enum.EasingStyle.Elastic)
        else
            b.BackgroundColor3 = warna
            sb.Color = wStroke
        end
    end
    chipGambar[nama] = gambar
    b.Activated:Connect(function()
        cfg.pilih[nama] = not cfg.pilih[nama] or nil
        gambar(true)
        segarkanCtr()
        simpan()
        if perbaruiPesan then perbaruiPesan() end
    end)
    gambar(false)
end
segarkanCtr()

local function setSemua(on)
    for _, m in ipairs(MUTASI) do
        cfg.pilih[m] = on and true or nil
        chipGambar[m](true)
    end
    segarkanCtr()
    simpan()
    if perbaruiPesan then perbaruiPesan() end
end
tombolSemua.Activated:Connect(function() setSemua(true) end)
tombolKosong.Activated:Connect(function() setSemua(false) end)

local function munculChip()
    for i, sk in ipairs(chipSk) do
        sk.Scale = 0
        task.delay(0.04 + i * 0.03, function()
            tween(sk, 0.45, {Scale = 1}, Enum.EasingStyle.Back)
        end)
    end
end

-- ---------- Halaman 2: Live (dashboard) ----------
local function buatKartu(kolom, baris, judulKartu, warnaA, warnaB, adaBar)
    local f = buat("Frame", {Position = UDim2.fromOffset(kolom * 139, baris * 82),
        Size = UDim2.fromOffset(131, 76), BackgroundColor3 = PUTIH}, halLive)
    gradasi(f, warnaA, warnaB, 45)
    garis(f, PUTIH, 1, 0.8)
    local sk = Instance.new("UIScale")
    sk.Parent = f
    buat("TextLabel", {Position = UDim2.fromOffset(8, 5), Size = UDim2.new(1, -16, 0, 14),
        BackgroundTransparency = 1, Text = judulKartu, TextColor3 = Color3.fromRGB(220, 220, 240),
        Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left}, f)
    local nilai = buat("TextLabel", {Position = UDim2.fromOffset(8, 19), Size = UDim2.new(1, -16, 0, 28),
        BackgroundTransparency = 1, Text = "-", TextColor3 = PUTIH, Font = Enum.Font.GothamBlack,
        TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left}, f)
    local batas = Instance.new("UITextSizeConstraint")
    batas.MaxTextSize = 20
    batas.MinTextSize = 8
    batas.Parent = nilai
    local sub = buat("TextLabel", {Position = UDim2.fromOffset(8, 48), Size = UDim2.new(1, -16, 0, 14),
        BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(235, 235, 250),
        Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd}, f)
    local isi = nil
    if adaBar then
        local bg = buat("Frame", {Position = UDim2.fromOffset(8, 65), Size = UDim2.new(1, -16, 0, 5),
            BackgroundColor3 = Color3.fromRGB(20, 16, 40)}, f)
        sudut(bg, 3)
        isi = buat("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = PUTIH}, bg)
        sudut(isi, 3)
        gradasi(isi, Color3.fromRGB(120, 255, 190), Color3.fromRGB(190, 230, 255), 0)
    end
    return {frame = f, sk = sk, nilai = nilai, sub = sub, isi = isi}
end

local kStatus = buatKartu(0, 0, "STATUS", Color3.fromRGB(40, 150, 90), Color3.fromRGB(20, 70, 60), false)
local kAkt = buatKartu(1, 0, "AKTIVITAS", Color3.fromRGB(120, 80, 230), Color3.fromRGB(60, 30, 120), false)
local kPohon = buatKartu(0, 1, "POHON", Color3.fromRGB(230, 140, 40), Color3.fromRGB(120, 60, 20), true)
local kMutasi = buatKartu(1, 1, "MUTASI", Color3.fromRGB(225, 70, 120), Color3.fromRGB(110, 25, 70), false)
local kTimer = buatKartu(0, 2, "POHON BARU", Color3.fromRGB(50, 130, 230), Color3.fromRGB(20, 50, 120), false)
local kPemain = buatKartu(1, 2, "PEMAIN", Color3.fromRGB(40, 170, 180), Color3.fromRGB(15, 70, 90), false)
local kartuList = {kStatus, kAkt, kPohon, kMutasi, kTimer, kPemain}

local function animKartu()
    for i, k in ipairs(kartuList) do
        k.sk.Scale = 0
        task.delay(0.05 + i * 0.07, function()
            tween(k.sk, 0.5, {Scale = 1}, Enum.EasingStyle.Back)
        end)
    end
end

-- ---------- Halaman 3: Setelan ----------
buat("TextLabel", {Position = UDim2.fromOffset(4, 0), Size = UDim2.fromOffset(262, 18),
    BackgroundTransparency = 1, Text = "🔗 Link Webhook Discord", TextColor3 = PUTIH,
    Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, halSetelan)

local kotak = buat("TextBox", {Position = UDim2.fromOffset(0, 22), Size = UDim2.fromOffset(270, 40),
    BackgroundColor3 = Color3.fromRGB(36, 32, 70), TextColor3 = PUTIH,
    PlaceholderColor3 = Color3.fromRGB(150, 145, 180), Font = Enum.Font.Gotham, TextSize = 11,
    PlaceholderText = "https://discord.com/api/webhooks/...", Text = cfg.webhook,
    ClearTextOnFocus = false, ClipsDescendants = true}, halSetelan)
local garisKotak = garis(kotak, Color3.fromRGB(150, 255, 200), 1.8, 1)
kotak.Focused:Connect(function() tween(garisKotak, 0.25, {Transparency = 0}) end)
kotak.FocusLost:Connect(function() tween(garisKotak, 0.25, {Transparency = 1}) end)

local tombolTes = buat("TextButton", {Position = UDim2.fromOffset(0, 72), Size = UDim2.fromOffset(270, 42),
    Text = "📨 Test Webhook", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = PUTIH,
    BackgroundColor3 = HIJAU}, halSetelan)
gradasi(tombolTes, PUTIH, REDUP, 90)
animasi(tombolTes)

local tombolTekan = buat("TextButton", {Position = UDim2.fromOffset(0, 122), Size = UDim2.fromOffset(270, 42),
    Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = PUTIH}, halSetelan)
gradasi(tombolTekan, PUTIH, REDUP, 90)
animasi(tombolTekan)

-- ---------- Pindah tab ----------
local halamanList = {halMutasi, halLive, halSetelan}
local tabAktif = 1
pilihTab = function(n, cepat)
    tabAktif = n
    for i, h in ipairs(halamanList) do
        local target = UDim2.fromOffset((i - n) * 270, 0)
        if cepat then
            h.Position = target
        else
            tween(h, 0.4, {Position = target}, Enum.EasingStyle.Quint)
        end
    end
    local pos = UDim2.fromOffset(2 + (n - 1) * 90, 2)
    if cepat then
        pilTab.Position = pos
    else
        tween(pilTab, 0.4, {Position = pos}, Enum.EasingStyle.Back)
    end
    for i, b in ipairs(tabBtn) do
        tween(b, 0.2, {TextColor3 = i == n and PUTIH or Color3.fromRGB(170, 165, 200)})
    end
    if not cepat then
        if n == 1 then munculChip() elseif n == 2 then animKartu() end
    end
end
pilihTab(1, true)

-- ===== Geser & buka/tutup =====
local seret, mulai, awal, bergeser
local function bisaSeret(obj)
    obj.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1 then
            seret, mulai, awal, bergeser = i, i.Position, root.Position, false
        end
    end)
end
bisaSeret(logo)
bisaSeret(header)

table.insert(koneksi, UIS.InputChanged:Connect(function(i)
    if seret and (i == seret or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local d = i.Position - mulai
        if d.Magnitude > 8 then bergeser = true end
        local w = wadah.Visible and PANEL_W * skalaDasar or ORB
        local h = wadah.Visible and PANEL_H * skalaDasar or ORB
        local x, y = jepit(awal.X.Offset + d.X, awal.Y.Offset + d.Y, w, h)
        root.Position = UDim2.fromOffset(x, y)
    end
end))
table.insert(koneksi, UIS.InputEnded:Connect(function(i)
    if seret and i.UserInputType == seret.UserInputType then
        seret = nil
        cfg.x, cfg.y = root.Position.X.Offset, root.Position.Y.Offset
        simpan()
    end
end))

local versi = 0
local function bukaPanel(buka)
    versi = versi + 1
    local v = versi
    cfg.buka = buka
    simpan()
    if buka then
        badgeN = 0
        badge.Visible = false
        -- logo langsung hilang, panel langsung muncul
        orbWrap.Visible = false
        -- jaga supaya panel tidak keluar layar
        local x, y = jepit(root.Position.X.Offset, root.Position.Y.Offset,
            PANEL_W * skalaDasar, PANEL_H * skalaDasar)
        tween(root, 0.3, {Position = UDim2.fromOffset(x, y)})
        cfg.x, cfg.y = x, y
        wadah.Visible = true
        skPanel.Scale = 0.35
        panel.GroupTransparency = 1
        garisBingkai.Transparency = 1
        tween(skPanel, 0.3, {Scale = skalaDasar}, Enum.EasingStyle.Back)
        tween(panel, 0.18, {GroupTransparency = 0})
        tween(garisBingkai, 0.35, {Transparency = 0.25})
        if tabAktif == 1 then munculChip() elseif tabAktif == 2 then animKartu() end
    else
        tween(skPanel, 0.17, {Scale = 0.05}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(panel, 0.22, {GroupTransparency = 1})
        tween(garisBingkai, 0.22, {Transparency = 1})
        task.delay(0.18, function()
            if v ~= versi then return end
            wadah.Visible = false
            orbWrap.Visible = true
            skLogo.Scale = 0.2
            tween(skLogo, 0.25, {Scale = 1}, Enum.EasingStyle.Back)
        end)
    end
end
logo.Activated:Connect(function()
    if bergeser then bergeser = false return end
    bukaPanel(true)
end)
kecilkan.Activated:Connect(function() bukaPanel(false) end)

-- Animasi terus-menerus: bingkai pelangi berputar, gradasi bergerak
do
    local akum = 0
    table.insert(koneksi, RunService.Heartbeat:Connect(function(dt)
        akum = akum + dt
        if akum < 0.04 then return end
        akum = 0
        if not root.Visible then return end
        local t = os.clock()
        if wadah.Visible then
            gradBingkai.Rotation = (t * 70) % 360
            gradPanel.Rotation = 90 + math.sin(t * 0.6) * 25
            gradJudul.Rotation = (t * 90) % 360
        end
        if orbWrap.Visible then
            gradLogo.Rotation = (t * 120) % 360
        end
    end))
end

-- Masuk ke layar setelah splash selesai
local sudahMasuk = false
local function masukUI()
    if sudahMasuk then return end
    sudahMasuk = true
    root.Visible = true
    if cfg.buka then
        skPanel.Scale = 0.4
        panel.GroupTransparency = 1
        garisBingkai.Transparency = 1
        tween(skPanel, 0.7, {Scale = skalaDasar}, Enum.EasingStyle.Back)
        tween(panel, 0.45, {GroupTransparency = 0})
        tween(garisBingkai, 0.45, {Transparency = 0.25})
        if tabAktif == 1 then munculChip() else animKartu() end
        task.delay(2.5, function()
            if aktif and versi == 0 then bukaPanel(false) end
        end)
    else
        skLogo.Scale = 0.2
        tween(skLogo, 0.8, {Scale = 1}, Enum.EasingStyle.Elastic)
    end
end

-- ===== Splash loading (menutupi layar) =====
local splashGui = nil
local function jalankanSplash()
    local ok, err = pcall(function()
        local sg = Instance.new("ScreenGui")
        sg.Name = "SMutasiSplash"
        sg.ResetOnSpawn = false
        sg.IgnoreGuiInset = true
        sg.DisplayOrder = 1000
        sg.Parent = gethui and gethui() or game:GetService("CoreGui")
        splashGui = sg

        local bg = buat("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = PUTIH, BackgroundTransparency = 0.65, Active = true}, sg)
        sudut(bg, 0)
        local gBg = gradasi(bg, Color3.fromRGB(30, 44, 70), Color3.fromRGB(8, 10, 18), 90)

        -- bintang melayang
        local langit = buat("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, bg)
        local selesai = false
        for i = 1, 26 do
            local s = buat("TextLabel", {Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1,
                Text = SIMBOL[math.random(1, #SIMBOL)], TextSize = math.random(12, 24),
                TextColor3 = Color3.fromHSV(math.random(), 0.45, 1), TextTransparency = 1}, langit)
            task.spawn(function()
                task.wait(math.random() * 2)
                while not selesai and s.Parent do
                    local x = math.random()
                    s.Position = UDim2.fromScale(x, 1.05)
                    s.TextTransparency = 0.2
                    local dur = 2 + math.random() * 2.5
                    tween(s, dur, {Position = UDim2.fromScale(math.clamp(x + (math.random() - 0.5) * 0.2, 0, 1), -0.05),
                        TextTransparency = 1}, Enum.EasingStyle.Sine)
                    task.wait(dur)
                end
            end)
        end

        -- isi tengah
        local tengah = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45),
            Size = UDim2.fromOffset(300, 270), BackgroundTransparency = 1}, bg)
        local skTengah = Instance.new("UIScale")
        skTengah.Scale = 0.2
        skTengah.Parent = tengah
        local kartu = buat("Frame", {Position = UDim2.fromOffset(-10, -8), Size = UDim2.new(1, 20, 1, 16),
            BackgroundColor3 = Color3.fromRGB(22, 28, 42), BackgroundTransparency = 0.25, ZIndex = 0}, tengah)
        sudut(kartu, 18)
        garis(kartu, PUTIH, 1.5, 0.6)

        local lencana = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 74),
            Size = UDim2.fromOffset(112, 112), BackgroundTransparency = 0.3, BackgroundColor3 = Color3.fromRGB(70, 100, 170)}, tengah)
        bulat(lencana)
        garis(lencana, Color3.fromRGB(12, 12, 16), 4)
        env.SMGambar(env.SMSapi, lencana, 3, 2)

        local judulS = buat("TextLabel", {Position = UDim2.fromOffset(0, 150), Size = UDim2.fromOffset(300, 36),
            BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBlack, TextSize = 28,
            TextColor3 = PUTIH}, tengah)
        local gradJ = Instance.new("UIGradient")
        gradJ.Color = PELANGI
        gradJ.Parent = judulS

        local subS = buat("TextLabel", {Position = UDim2.fromOffset(0, 188), Size = UDim2.fromOffset(300, 20),
            BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextSize = 13,
            TextColor3 = Color3.fromRGB(190, 180, 255)}, tengah)

        local barBg = buat("Frame", {Position = UDim2.fromOffset(20, 218), Size = UDim2.fromOffset(260, 12),
            BackgroundColor3 = Color3.fromRGB(26, 22, 56)}, tengah)
        bulat(barBg)
        garis(barBg, PUTIH, 1, 0.75)
        local isiBar = buat("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = PUTIH}, barBg)
        bulat(isiBar)
        local gradBar = Instance.new("UIGradient")
        gradBar.Color = PELANGI
        gradBar.Parent = isiBar

        local persenL = buat("TextLabel", {Position = UDim2.fromOffset(0, 236), Size = UDim2.fromOffset(300, 20),
            BackgroundTransparency = 1, Text = "0%", Font = Enum.Font.GothamBlack, TextSize = 14,
            TextColor3 = PUTIH}, tengah)

        buat("TextLabel", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16),
            Size = UDim2.fromOffset(300, 18), BackgroundTransparency = 1, Text = "ketuk layar untuk lewati",
            Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(150, 145, 190)}, bg)

        local rot = RunService.Heartbeat:Connect(function()
            local t = os.clock()
            gradJ.Rotation = (t * 60) % 360
            gradBar.Rotation = 0
            gBg.Rotation = 90 + math.sin(t * 1.2) * 25
        end)

        local lewati = false
        bg.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch
            or i.UserInputType == Enum.UserInputType.MouseButton1 then
                lewati = true
            end
        end)

        tween(skTengah, 0.7, {Scale = 1}, Enum.EasingStyle.Back)

        -- judul diketik huruf demi huruf
        local teksJudul = "S MUTASI"
        task.spawn(function()
            for n = 1, #teksJudul do
                if lewati then break end
                judulS.Text = teksJudul:sub(1, n)
                task.wait(0.07)
            end
            judulS.Text = teksJudul
        end)

        -- progress
        local DURASI = 2.8
        local langkah = {"Memuat modul...", "Menyiapkan webhook...", "Memindai pohon...",
            "Menyalakan animasi...", "Siap!"}
        task.wait(0.5)
        tween(isiBar, DURASI, {Size = UDim2.fromScale(1, 1)}, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
        local mulaiT = os.clock()
        while not lewati do
            local p = math.clamp((os.clock() - mulaiT) / DURASI, 0, 1)
            persenL.Text = math.floor(p * 100) .. "%"
            local idx = math.min(#langkah, math.floor(p * #langkah) + 1)
            if subS.Text ~= langkah[idx] then
                subS.Text = langkah[idx]
                subS.TextTransparency = 0.7
                tween(subS, 0.3, {TextTransparency = 0})
            end
            if p >= 1 then break end
            task.wait(0.05)
        end
        tween(isiBar, 0.15, {Size = UDim2.fromScale(1, 1)})
        persenL.Text = "100%"
        subS.Text = "Siap!"
        task.wait(0.25)

        -- ledakan keluar: logo membesar, semua memudar
        selesai = true
        tween(skTengah, 0.55, {Scale = 0.1}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        for _, d in ipairs(bg:GetDescendants()) do
            if d:IsA("TextLabel") then
                tween(d, 0.6, {TextTransparency = 1})
            elseif d:IsA("Frame") then
                tween(d, 0.6, {BackgroundTransparency = 1})
            elseif d:IsA("UIStroke") then
                tween(d, 0.6, {Transparency = 1})
            end
        end
        task.delay(0.3, masukUI)
        tween(bg, 0.8, {BackgroundTransparency = 1})
        task.wait(0.85)
        rot:Disconnect()
        sg:Destroy()
        splashGui = nil
    end)
    if not ok then
        warn("SMutasi splash:", err)
        if splashGui then pcall(function() splashGui:Destroy() end) splashGui = nil end
        masukUI()
    end
end

task.spawn(jalankanSplash)
-- pengaman: kalau splash macet, UI tetap muncul
task.delay(10, function()
    if splashGui then
        pcall(function() splashGui:Destroy() end)
        splashGui = nil
    end
    masukUI()
end)

-- =====================================================================
-- ===== Webhook =====
-- =====================================================================
local kirimReq = request or http_request or (syn and syn.request)

local function valid(url)
    for _, host in ipairs({"discord.com", "discordapp.com", "ptb.discord.com", "canary.discord.com"}) do
        local awalan = "https://" .. host .. "/api/webhooks/"
        if url:sub(1, #awalan) == awalan then return true end
    end
    return false
end

local WARNA = {hijau = 0x2ECC71, biru = 0x3498DB, oranye = 0xF39C12, merah = 0xE74C3C,
    kuning = 0xF1C40F, ungu = 0x9B59B6}

local function embed(judulE, isi, warna, fields)
    return {
        title = judulE, description = isi, color = warna, fields = fields or {},
        footer = {text = "S Mutasi Webhook • " .. player.Name},
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
    }
end

-- Kirim pesan BARU (notif chat/layar, tes, offline, verifikasi, diambil)
local function kirim(e, teks)
    if not kirimReq then status.Text = "Executor tidak mendukung request" return false end
    local ok, res = pcall(kirimReq, {
        Url = cfg.webhook, Method = "POST",
        Headers = {["Content-Type"] = "application/json"},
        Body = Http:JSONEncode({username = "S Mutasi", content = teks, embeds = {e},
            allowed_mentions = {parse = {}}}),
    })
    local sukses = ok and res and (res.StatusCode == 200 or res.StatusCode == 204)
    status.Text = sukses and "Terkirim " .. os.date("%H:%M:%S") or "Gagal kirim, cek link"
    if sukses then
        toast("📨 Terkirim ke Discord", Color3.fromRGB(110, 255, 170))
        tambahBadge()
    else
        toast("⚠️ Gagal kirim, cek link webhook", Color3.fromRGB(255, 110, 110))
    end
    return sukses
end

local sedangTes = false
tombolTes.Activated:Connect(function()
    if sedangTes then return end
    cfg.webhook = kotak.Text:gsub("%s", "")
    if not valid(cfg.webhook) then status.Text = "Link webhook tidak valid" return end
    sedangTes = true
    status.Text = "Mengirim tes..."
    kirim(embed("🧪 Tes Webhook Berhasil",
        "Webhook tersambung ✅\n## -( " .. player.Name:upper() .. " )",
        WARNA.biru, {{name = "🕐 Jam", value = "`" .. os.date("%H:%M:%S") .. "`", inline = true}}))
    task.wait(2)
    sedangTes = false
end)

kotak:GetPropertyChangedSignal("Text"):Connect(function()
    cfg.webhook = kotak.Text:gsub("%s", "")
    simpan()
end)
kotak.FocusLost:Connect(function()
    if valid(cfg.webhook) then
        if perbaruiPesan then perbaruiPesan() end
    elseif cfg.webhook ~= "" then status.Text = "Link webhook tidak valid" end
end)

-- ===== Deteksi mutasi =====
local function rapikan(t)
    return (t:lower():gsub("<[^>]->", ""):gsub("[^%a%d]", ""))
end
local dikenal = {}
for _, m in ipairs(MUTASI) do dikenal[rapikan(m)] = m end

local function cocok(teks, hasil)
    teks = teks:gsub("<[^>]->", "")
    for angka in teks:gmatch("(%d[%d%.,]*)%s*%%") do
        local n = tonumber((angka:gsub(",", "")))
        if n and n >= GIANT_MIN then hasil.Giant = true end
    end
    local sebelum = ""
    for kata in teks:gmatch("[%a_]+") do
        for _, calon in ipairs({kata, sebelum .. kata}) do
            local m = dikenal[rapikan(calon)]
            if m then hasil[m] = true end
        end
        sebelum = kata
    end
end

local function bacaMutasi(pohon)
    local hasil = {}
    local isi = pohon:GetDescendants()
    table.insert(isi, pohon)
    for _, o in ipairs(isi) do
        for kunci, nilai in pairs(o:GetAttributes()) do
            if nilai == true then cocok(kunci, hasil)
            elseif type(nilai) == "string" then cocok(nilai, hasil)
            elseif type(nilai) == "number" and rapikan(kunci) == "giant" and nilai >= GIANT_MIN then
                hasil.Giant = true
            end
        end
        if o:IsA("StringValue") then
            cocok(o.Value, hasil)
        elseif o:IsA("BoolValue") and o.Value then
            cocok(o.Name, hasil)
        elseif o:IsA("TextLabel") and o.Visible and o:FindFirstAncestorWhichIsA("BillboardGui") then
            cocok(o.Text, hasil)
        end
    end
    return hasil
end

local function milikPemain(o)
    local a = o
    while a and a ~= workspace do
        if a:IsA("Model") and Players:GetPlayerFromCharacter(a) then return true end
        a = a.Parent
    end
    return false
end

local function adalahPohon(o)
    if not o:IsA("Model") then return false end
    local induk = o.Parent
    local ok = (induk and induk ~= workspace and induk.Name:lower():find("tree") ~= nil)
        or o.Name:lower():find("tree") ~= nil
    if not ok then return false end
    return not milikPemain(o)
end

local function zonaPohon(o)
    local a = o
    while a and a ~= workspace and a ~= game do
        for k, v in pairs(a:GetAttributes()) do
            local kk = k:lower()
            if kk == "zone" or kk == "zona" or kk == "zoneid" or kk == "zonenumber" or kk == "zonaid" then
                local n = tonumber(v) or tonumber(tostring(v):match("%d+"))
                if n then return n end
            end
        end
        local n = a.Name:lower():match("zon[ae][%s_:#%-]*(%d+)")
        if n then return tonumber(n) end
        a = a.Parent
    end
    return nil
end

local function zonaDariTeks(teks)
    local low = teks:lower()
    if not low:find("%f[%a]zon[ae]%f[%A]") then return nil end
    local daftar, ada = {}, {}
    for n in low:gmatch("zon[ae][%s:#%-]*k?e?[%s:#%-]*(%d+)") do
        local z = tonumber(n)
        if z and not ada[z] then ada[z] = true; table.insert(daftar, z) end
    end
    table.sort(daftar)
    return daftar
end

local function fieldServer()
    if game.JobId == "" then return nil end
    local link = "https://www.roblox.com/games/start?placeId=" .. game.PlaceId
        .. "&gameInstanceId=" .. game.JobId
    return {name = "🖥️ Server", value = "`" .. game.JobId .. "`\n[Klik untuk join](" .. link .. ")",
        inline = false}
end

local function rekap(per)
    local out = {}
    for _, m in ipairs(MUTASI) do
        if per[m] then
            table.insert(out, (EMOJI[m] or "•") .. " " .. m .. " ×" .. per[m])
        end
    end
    return #out > 0 and table.concat(out, "\n") or "-"
end

-- ===== Item bermutasi: MUNCUL -> DIAMBIL (hitung berapa detik) =====
local muncul = {}          -- muncul[kunci] = daftar {t, zona, area, jam}
local itemTerakhir = {}

local function teksDetik(d)
    d = math.max(0, math.floor(d))
    if d < 60 then return d .. " detik" end
    return math.floor(d / 60) .. " menit " .. (d % 60) .. " detik"
end

local function rapi(s)
    s = s:gsub("%s+", " ")
    s = s:gsub("^%s+", "")
    s = s:gsub("%s+$", "")
    return s
end

-- Cari mutasi terpilih di nama item, pisahkan dari nama buahnya
local function pisahItem(item)
    local padded = " " .. item .. " "
    local lowp = padded:lower()
    for _, m in ipairs(MUTASI) do
        if cfg.pilih[m] then
            local s, e = lowp:find(" " .. m:lower() .. " ", 1, true)
            if s then
                local sisa = padded:sub(1, s) .. padded:sub(e + 1)
                return m, rapi(sisa)
            end
        end
    end
    return nil
end

local POLA_AMBIL = {
    "(%S+)%s+took%s+(.-)%s*[!%.]*%s*$",
    "(%S+)%s+picked up%s+(.-)%s*[!%.]*%s*$",
    "(%S+)%s+mengambil%s+(.-)%s*[!%.]*%s*$",
}

local function urusItem(bersih)
    local sekarang = os.clock()

    -- 1) Item muncul: "A Astral Durian appeared in Zone 15 (Celestial Palace)!"
    local itemM, zM, areaM = bersih:match("[Aa]n?%s+(.-)%s+appeared%s+in%s+[Zz]one%s*(%d+)%s*%(?([^%)!]*)")
    if itemM then
        itemM = itemM:gsub("^[Aa]n?%s+", "")
        local m = pisahItem(itemM)
        if m then
            local dk = "M|" .. bersih
            if not (itemTerakhir[dk] and sekarang - itemTerakhir[dk] < 5) then
                itemTerakhir[dk] = sekarang
                local k = rapikan(itemM)
                local daftar = muncul[k] or {}
                muncul[k] = daftar
                for i = #daftar, 1, -1 do
                    if sekarang - daftar[i].t > 900 then table.remove(daftar, i) end
                end
                table.insert(daftar, {t = sekarang, zona = tonumber(zM),
                    area = rapi(areaM or ""), jam = os.date("%H:%M:%S")})
            end
        end
        return
    end

    -- 2) Item diambil: "whoop took a Astral Durian!"
    local pengambil, itemA
    for _, pola in ipairs(POLA_AMBIL) do
        pengambil, itemA = bersih:match(pola)
        if pengambil then break end
    end
    if not pengambil then return end
    itemA = itemA:gsub("^[Aa]n?%s+", "")
    local m, buah = pisahItem(itemA)
    if not m then return end

    local dk = "A|" .. bersih
    if itemTerakhir[dk] and sekarang - itemTerakhir[dk] < 5 then return end
    itemTerakhir[dk] = sekarang
    if not valid(cfg.webhook) then return end

    local daftar = muncul[rapikan(itemA)]
    local e = daftar and table.remove(daftar, 1) or nil

    local judulBaris = "( " .. m:upper() .. " )" .. (buah ~= "" and (" " .. buah:upper()) or "")
    if e and e.zona then judulBaris = judulBaris .. " zona " .. e.zona end
    local labelAmbil = pengambil
    if pengambil:lower() == player.Name:lower() then labelAmbil = pengambil .. " (kamu)" end

    local baris = {
        "## ✅ SUDAH DIAMBIL",
        "# " .. judulBaris,
        "### 👤 " .. labelAmbil .. " mengambil",
    }
    if e then
        table.insert(baris, "⏱️ Diambil **" .. teksDetik(sekarang - e.t) .. "** setelah notif mutasi muncul")
    else
        table.insert(baris, "⏱️ Waktu muncul tidak diketahui")
    end
    table.insert(baris, "## -( " .. player.Name:upper() .. " )")

    local fields = {}
    if e then
        table.insert(fields, {name = "🕐 Muncul", value = "`" .. e.jam .. "`", inline = true})
    end
    table.insert(fields, {name = "🕐 Diambil", value = "`" .. os.date("%H:%M:%S") .. "`", inline = true})
    if e and e.area ~= "" then
        table.insert(fields, {name = "📍 Lokasi", value = e.area, inline = true})
    end
    table.insert(fields, {name = "📝 Pesan", value = bersih:sub(1, 300), inline = false})
    local fs = fieldServer()
    if fs then table.insert(fields, fs) end

    task.spawn(function()
        kirim(embed("✅ Mutasi Sudah Diambil", table.concat(baris, "\n"), WARNA.ungu, fields))
    end)
end

-- ===== Notif dari chat sistem & layar: PESAN TERPISAH, hanya yang ada "zona" =====
local chatTerakhir = {}

local function dariChat(teks, pengirim, sumber)
    if not aktif or sudahOffline or type(teks) ~= "string" or teks == "" then return end
    if pengirim and pengirim ~= "" and Players:FindFirstChild(pengirim) then return end

    local bersih = teks:gsub("<[^>]->", "")

    -- catat item muncul / kirim notif item diambil
    local okItem, errItem = pcall(urusItem, bersih)
    if not okItem then warn("SMutasi item:", errItem) end

    local zona = zonaDariTeks(bersih)
    if not zona then return end

    local hasil = {}
    cocok(bersih, hasil)
    local tanda = {}
    for _, m in ipairs(MUTASI) do
        if hasil[m] and cfg.pilih[m] then table.insert(tanda, {nil, m}) end
    end
    if #tanda == 0 or not valid(cfg.webhook) then return end

    if chatTerakhir[bersih] and os.clock() - chatTerakhir[bersih] < 20 then return end
    chatTerakhir[bersih] = os.clock()

    -- ( VOID ) zona 4  lalu  -( NAMA PLAYER )  = akun yang ada di server itu
    local zt = #zona > 0 and table.concat(zona, ", ") or "?"
    local besar = #tanda <= 3 and "# " or "## "
    local baris = {}
    for _, t in ipairs(tanda) do
        table.insert(baris, besar .. "( " .. t[2]:upper() .. " ) zona " .. zt)
    end
    table.insert(baris, "## -( " .. player.Name:upper() .. " )")

    local fields = {
        {name = "🕐 Jam", value = "`" .. os.date("%H:%M:%S") .. "`", inline = true},
        {name = "📝 Pesan", value = bersih:sub(1, 500), inline = false},
    }
    local fs = fieldServer()
    if fs then table.insert(fields, fs) end
    task.spawn(function()
        kirim(embed("🔔 Mutasi Terdeteksi (" .. (sumber or "Chat") .. ")",
            table.concat(baris, "\n"), WARNA.biru, fields))
    end)
end

pcall(function()
    table.insert(koneksi, TCS.MessageReceived:Connect(function(msg)
        local src = msg.TextSource
        local nama = src and (Players:GetPlayerByUserId(src.UserId) or {}).Name or nil
        dariChat(msg.Text, nama, "Chat")
    end))
end)

pcall(function()
    local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
    local selesai = ev and ev:FindFirstChild("OnMessageDoneFiltering")
    if selesai then
        table.insert(koneksi, selesai.OnClientEvent:Connect(function(d)
            dariChat(d.Message, d.FromSpeaker, "Chat")
        end))
    end
end)

-- ===== Data pohon + pesan render utama =====
local pohonData, zonaData, sambungan, kotorSet = {}, {}, {}, {}
local lamaSet = {}
local resetTerakhir, resetJam = 0, nil
local fase, waktuSiap = "loading", nil
local jadwal, idleToken = false, 0

local function sama(a, b)
    for k in pairs(a) do if not b[k] then return false end end
    for k in pairs(b) do if not a[k] then return false end end
    return true
end

local function hitungStatus()
    local jumlah, total, pohonMut, per = 0, 0, 0, {}
    for o, hasil in pairs(pohonData) do
        if not lamaSet[o] then
            jumlah = jumlah + 1
            local punya = false
            for nama in pairs(hasil) do
                punya = true
                total = total + 1
                per[nama] = (per[nama] or 0) + 1
            end
            if punya then pohonMut = pohonMut + 1 end
        end
    end
    return jumlah, total, pohonMut, per
end

local function bangunGrup()
    local grup, urut = {}, {}
    for o, hasil in pairs(pohonData) do
        if not lamaSet[o] then
            local z = zonaData[o]
            for nama in pairs(hasil) do
                if cfg.pilih[nama] then
                    local k = nama .. "|" .. (z or 0)
                    if not grup[k] then
                        grup[k] = {nama = nama, z = z, c = 0}
                        table.insert(urut, grup[k])
                    end
                    grup[k].c = grup[k].c + 1
                end
            end
        end
    end
    table.sort(urut, function(a, b)
        if a.nama ~= b.nama then return URUT[a.nama] < URUT[b.nama] end
        return (a.z or 0) < (b.z or 0)
    end)
    return urut
end

local function bar(p)
    local n = math.floor(p * 12 + 0.5)
    return string.rep("▰", n) .. string.rep("▱", 12 - n)
end

-- Lama online: "kurang dari 1 menit" / "12 menit" / "1 jam 5 menit"
local function teksDurasi(detik)
    detik = math.max(0, math.floor(detik))
    local jam = math.floor(detik / 3600)
    local menit = math.floor((detik % 3600) / 60)
    if jam > 0 then return jam .. " jam " .. menit .. " menit" end
    if menit > 0 then return menit .. " menit" end
    return "kurang dari 1 menit"
end

-- Header online / offline + aktivitas
local function headerStatus()
    if statusOnline then
        local akt = aktivitasTeks
        if aktivitasKode ~= "afk" and aktivitasKode ~= "mulai" then
            local d = os.time() - aktivitasSejak
            if d >= 60 then akt = akt .. " (" .. teksDurasi(d) .. ")" end
        end
        return "## " .. player.Name .. " ❇️\n### 🟢 ONLINE 🟢\n🕐 Login " .. jamMasuk
            .. "\n⏱️ Online " .. teksDurasi(os.time() - waktuMasuk)
            .. "\n" .. akt
            .. "\n💪 Auto training: " .. (cfg.latih and "ON ✅" or "OFF")
            .. (timerDetik and ("\n🌳 Pohon baru <t:"
                .. (os.time() + math.floor((timerDetik - (os.clock() - timerWaktu)) % 300)) .. ":R>") or "")
    end
    return "## " .. player.Name .. " 🟥‼️\n### 🔴 OFFLINE 🔴\n🕐 Offline " .. (jamKeluar or os.date("%H:%M:%S"))
        .. "\n⏱️ Online selama " .. teksDurasi(lamaOnline or (os.time() - waktuMasuk))
        .. "\n🎯 Terakhir: " .. aktivitasTeks
end

-- Daftar pemain di server (paling bawah)
local function fieldPemain()
    if not statusOnline and cachePemain then return cachePemain end
    local semua = Players:GetPlayers()
    table.sort(semua, function(a, b) return a.Name:lower() < b.Name:lower() end)
    local baris, panjang = {}, 0
    for _, p in ipairs(semua) do
        local t = "• " .. p.Name .. (p == player and " (kamu)" or "")
        if panjang + #t + 1 > 950 then break end
        table.insert(baris, t)
        panjang = panjang + #t + 1
    end
    if #baris < #semua then
        table.insert(baris, "…dan " .. (#semua - #baris) .. " lainnya")
    end
    local f = {name = "👥 Pemain di Server (" .. #semua .. "/" .. Players.MaxPlayers .. ")",
        value = #baris > 0 and table.concat(baris, "\n") or "-", inline = false}
    cachePemain = f
    return f
end

local function buatEmbedUtama()
    local jumlah, _, _, per = hitungStatus()
    local head = headerStatus()
    local fields = {}

    if fase == "loading" and statusOnline then
        local p = math.min(jumlah / TARGET_POHON, 1)
        local isi = head .. "\n\n### ⏳ Memuat pohon...\n" .. bar(p) .. "  **" .. math.floor(p * 100) .. "%**\n"
            .. "**" .. jumlah .. " / " .. TARGET_POHON .. "** pohon"
        if resetJam then
            isi = isi .. "\nTimer reset `" .. resetJam .. "` • menunggu pohon spawn"
        end
        local fsL = fieldServer()
        if fsL then fsL.name = "🖥️ Server yang dimasuki (" .. jamMasuk .. ")"; table.insert(fields, fsL) end
        table.insert(fields, fieldPemain())
        return embed("⏳ Render Pohon", isi, WARNA.oranye, fields)
    end

    -- Teks besar ( NEBULA ) zona 7, hanya mutasi yang dipilih di menu
    local grup = bangunGrup()
    local besar = #grup <= 3 and "# " or "## "
    local baris = {}
    for i, g in ipairs(grup) do
        if i > 25 then
            table.insert(baris, "-# …dan " .. (#grup - 25) .. " lainnya")
            break
        end
        table.insert(baris, besar .. "( " .. g.nama:upper() .. " ) zona " .. (g.z or "?")
            .. (g.c > 1 and (" ×" .. g.c) or ""))
    end
    local isi = head .. "\n\n" .. (#baris > 0 and table.concat(baris, "\n")
        or "Belum ada mutasi pilihanmu di server ini.")

    local daftar = rekap(per)
    if daftar == "-" then daftar = "Belum ada mutasi" end
    table.insert(fields, {name = "📋 Mutasi yang Ada", value = daftar, inline = false})
    if env.SMKebun then table.insert(fields, {name = "🌱 Buah di Kebunku", value = env.SMKebun, inline = false}) end
    local fsS = fieldServer()
    if fsS then fsS.name = "🖥️ Server yang dimasuki (" .. jamMasuk .. ")"; table.insert(fields, fsS) end
    table.insert(fields, fieldPemain())

    local judulE = statusOnline and ("🌳 Render Selesai • " .. jumlah .. " pohon")
        or ("🌳 Render Terakhir • " .. jumlah .. " pohon")
    return embed(judulE, isi, statusOnline and WARNA.hijau or WARNA.merah, fields)
end

-- ===== Pesan utama: 1 pesan per akun =====
local pesanId, pesanHook = nil, nil
local antrianHapus = {}

-- Pesan dari sesi sebelumnya (akun ini) ikut dihapus setelah pesan baru terkirim
do
    local sisa = cfg.pesanAkun[kunciAkun]
    if type(sisa) == "table" and sisa.id and sisa.hook then
        table.insert(antrianHapus, {id = sisa.id, hook = sisa.hook})
    end
end

local function hapusPesanLama(base)
    local daftar = antrianHapus
    antrianHapus = {}
    for _, p in ipairs(daftar) do
        if p.hook == base and p.id ~= pesanId then
            local req = {Url = base .. "/messages/" .. p.id, Method = "DELETE", Headers = {}}
            local ok, res = pcall(kirimReq, req)
            if ok and res and res.StatusCode == 429 then
                task.wait(2)
                pcall(kirimReq, req)
            end
        end
    end
end

-- belum ada pesan -> POST baru, selanjutnya EDIT pesan itu
local function kirimPesanUtama()
    if not kirimReq then status.Text = "Executor tidak mendukung request" return end
    local base = cfg.webhook:gsub("%?.*$", "")
    local e = buatEmbedUtama()
    local jumlah, total = hitungStatus()
    local headers = {["Content-Type"] = "application/json"}

    if pesanId and pesanHook == base then
        local ok, res = pcall(kirimReq, {
            Url = base .. "/messages/" .. pesanId, Method = "PATCH", Headers = headers,
            Body = Http:JSONEncode({embeds = {e}, allowed_mentions = {parse = {}}}),
        })
        if ok and res then
            if res.StatusCode == 200 or res.StatusCode == 204 then
                status.Text = "Pohon " .. jumlah .. "/" .. TARGET_POHON .. " • Mutasi " .. total
                return
            elseif res.StatusCode == 429 then
                task.wait(2)
                return kirimPesanUtama()
            elseif res.StatusCode ~= 404 then
                status.Text = "Gagal update pesan (" .. tostring(res.StatusCode) .. ")"
                return
            end
        else
            status.Text = "Gagal update pesan"
            return
        end
        pesanId = nil -- pesan terhapus manual, buat baru
    end

    local ok, res = pcall(kirimReq, {
        Url = base .. "?wait=true", Method = "POST", Headers = headers,
        Body = Http:JSONEncode({username = "S Mutasi", embeds = {e}, allowed_mentions = {parse = {}}}),
    })
    if ok and res and res.StatusCode == 429 then
        task.wait(2)
        return kirimPesanUtama()
    end
    if ok and res and (res.StatusCode == 200 or res.StatusCode == 204) then
        local okj, data = pcall(function() return Http:JSONDecode(res.Body) end)
        if okj and type(data) == "table" and data.id then
            pesanId, pesanHook = tostring(data.id), base
            cfg.pesanAkun[kunciAkun] = {id = pesanId, hook = base}
            simpan()
            hapusPesanLama(base)
        end
        status.Text = "Pohon " .. jumlah .. "/" .. TARGET_POHON .. " • Mutasi " .. total
        toast("🌳 Pesan render dikirim", Color3.fromRGB(110, 255, 170))
    else
        status.Text = "Gagal kirim, cek link"
    end
end

local pesanSibuk, pesanUlang, pesanTerakhir = false, false, 0
perbaruiPesan = function()
    if not aktif or bekuPesan or not valid(cfg.webhook) then return end
    if pesanSibuk then pesanUlang = true return end
    pesanSibuk = true
    task.spawn(function()
        repeat
            pesanUlang = false
            local tunggu = 1.5 - (os.clock() - pesanTerakhir)
            if tunggu > 0 then task.wait(tunggu) end
            if not bekuPesan then
                local ok, err = pcall(kirimPesanUtama)
                if not ok then warn("SMutasi:", err) end
            end
            pesanTerakhir = os.clock()
        until not pesanUlang or not aktif or bekuPesan
        pesanSibuk = false
    end)
end

-- ===== Online / Offline =====
local function keluarOffline()
    if sudahOffline or not aktif or env.SMutasiRejoin then return end
    sudahOffline = true
    bekuPesan = true
    statusOnline = false
    jamKeluar = os.date("%H:%M:%S")
    lamaOnline = os.time() - waktuMasuk
    if kirimReq and valid(cfg.webhook) then
        -- 1) notif offline sebagai pesan BARU
        pcall(kirim, embed(nil, headerStatus(), WARNA.merah, {}),
            "🔴 " .. player.Name .. " OFFLINE")
        -- 2) pesan render diubah dari online ke offline
        local t0 = os.clock()
        while pesanSibuk and os.clock() - t0 < 3 do task.wait(0.1) end
        pcall(kirimPesanUtama)
    end
    status.Text = "OFFLINE " .. jamKeluar
    simpan()
end

local function setSiap()
    if fase ~= "siap" then
        fase = "siap"
        waktuSiap = os.clock()
    end
end

local function proses()
    jadwal = false
    if not aktif then return end
    local antri = kotorSet
    kotorSet = {}
    for obj in pairs(antri) do
        if pohonData[obj] then
            local baru = bacaMutasi(obj)
            if not sama(pohonData[obj], baru) then lamaSet[obj] = nil end
            pohonData[obj] = baru
            zonaData[obj] = zonaPohon(obj)
        end
    end

    if fase == "loading" then
        local jumlah = hitungStatus()
        if jumlah >= TARGET_POHON then
            setSiap()
        else
            idleToken = idleToken + 1
            local t = idleToken
            task.delay(6, function()
                if t == idleToken and aktif and fase == "loading" and hitungStatus() > 0 then
                    setSiap()
                    perbaruiPesan()
                end
            end)
        end
    end
    perbaruiPesan()
end

local function kotor(pohon)
    kotorSet[pohon] = true
    if not jadwal then
        jadwal = true
        task.delay(JEDA, proses)
    end
end

-- Timer reset: pesan lama masih loading -> dipakai ulang; sudah selesai -> pesan baru, yang lama dihapus
local function mulaiRonde()
    if sudahOffline then return end
    if pesanId then
        table.insert(antrianHapus, {id = pesanId, hook = pesanHook})
        pesanId = nil
    end
    resetTerakhir = os.clock()
    resetJam = os.date("%H:%M:%S")
    lamaSet = {}
    for o in pairs(pohonData) do lamaSet[o] = true end
    kotorSet = {}
    fase, waktuSiap = "loading", nil
    status.Text = "Reset! Menunggu pohon spawn..."
    toast("🔄 Reset! Pohon baru sedang muncul", Color3.fromRGB(255, 200, 60))
    perbaruiPesan()
    -- setelah pohon sempat muncul, baca ulang semuanya lalu selesaikan render
    local ronde = resetTerakhir
    task.delay(10, function()
        if not aktif or sudahOffline or ronde ~= resetTerakhir then return end
        for o in pairs(pohonData) do
            pohonData[o] = bacaMutasi(o)
            zonaData[o] = zonaPohon(o)
        end
        lamaSet = {}
        setSiap()
        perbaruiPesan()
    end)
end

-- Hemat: pemantau atribut hanya di pohon (akar) dan objek yang memang punya data
local function pantauObjek(pohon, o, kon, akar)
    if akar or o:IsA("ValueBase") or o:IsA("TextLabel") or next(o:GetAttributes()) ~= nil then
        table.insert(kon, o.AttributeChanged:Connect(function() kotor(pohon) end))
    end
    if o:IsA("StringValue") or o:IsA("BoolValue") then
        table.insert(kon, o.Changed:Connect(function() kotor(pohon) end))
    elseif o:IsA("TextLabel") then
        table.insert(kon, o:GetPropertyChangedSignal("Text"):Connect(function() kotor(pohon) end))
        table.insert(kon, o:GetPropertyChangedSignal("Visible"):Connect(function() kotor(pohon) end))
    end
end

local function daftarkan(o)
    if pohonData[o] or not o.Parent or not adalahPohon(o) then return end
    local kon = {}
    sambungan[o] = kon
    pohonData[o] = bacaMutasi(o)
    zonaData[o] = zonaPohon(o)
    pantauObjek(o, o, kon, true)
    for _, d in ipairs(o:GetDescendants()) do pantauObjek(o, d, kon) end
    table.insert(kon, o.DescendantAdded:Connect(function(d)
        pantauObjek(o, d, kon)
        kotor(o)
    end))
    table.insert(kon, o.DescendantRemoving:Connect(function() task.defer(kotor, o) end))
    kotor(o)
end

local function lepasPohon(o)
    for _, c in ipairs(sambungan[o] or {}) do c:Disconnect() end
    sambungan[o], pohonData[o], zonaData[o], kotorSet[o], lamaSet[o] = nil, nil, nil, nil, nil
end

table.insert(koneksi, workspace.DescendantAdded:Connect(function(o)
    task.defer(daftarkan, o)
end))
table.insert(koneksi, workspace.DescendantRemoving:Connect(function(o)
    if pohonData[o] then lepasPohon(o) end
end))

-- Daftar pemain ikut diperbarui saat ada yang masuk / keluar
table.insert(koneksi, Players.PlayerAdded:Connect(function()
    task.delay(0.3, function() perbaruiPesan() end)
end))

-- Mulai: pesan render baru (ONLINE + loading), lalu pohon dipindai
perbaruiPesan()
task.spawn(function()
    for n, o in ipairs(workspace:GetDescendants()) do
        if n % 20000 == 0 then task.wait() end
        daftarkan(o)
    end
end)

-- Lama online diperbarui tiap menit
task.spawn(function()
    while aktif and not sudahOffline do
        task.wait(60)
        if aktif and not sudahOffline then perbaruiPesan() end
    end
end)

-- ===== Auto tekan tombol x1-x5 =====
local function gambarTekan(anim)
    tombolTekan.Text = "🤖 Auto tekan x1-x5: " .. (cfg.tekan and "ON" or "OFF")
    local warna = cfg.tekan and HIJAU or ABU
    if anim then
        tween(tombolTekan, 0.25, {BackgroundColor3 = warna})
    else
        tombolTekan.BackgroundColor3 = warna
    end
end
tombolTekan.Activated:Connect(function()
    cfg.tekan = not cfg.tekan
    gambarTekan(true); simpan()
    toast(cfg.tekan and "🤖 Auto tekan NYALA" or "🤖 Auto tekan MATI",
        cfg.tekan and Color3.fromRGB(110, 255, 170) or Color3.fromRGB(200, 200, 215))
end)
gambarTekan(false)

local function terlihat(o)
    while o and not o:IsA("LayerCollector") do
        if o:IsA("GuiObject") then
            if not o.Visible then return false end
            local n = o.Name:lower()
            if n:find("hotbar") or n:find("backpack") or n:find("inventory") then return false end
        end
        o = o.Parent
    end
    return o ~= nil and o.Enabled
end

local function teksPas(o)
    if not (o:IsA("TextLabel") or o:IsA("TextButton")) then return false end
    local t = o.Text:gsub("<[^>]->", ""):gsub("%s", ""):lower()
    local angka = t:match("^x(%d[%.,]?%d*)$")
    local nilai = angka and tonumber((angka:gsub(",", ".")))
    return nilai ~= nil and nilai >= 1 and nilai <= 5
end

local function tekan(btn)
    if firesignal then
        firesignal(btn.MouseButton1Down)
        firesignal(btn.MouseButton1Click)
        firesignal(btn.Activated)
        firesignal(btn.MouseButton1Up)
    else
        local vim = game:GetService("VirtualInputManager")
        local p = btn.AbsolutePosition + btn.AbsoluteSize / 2
            + game:GetService("GuiService"):GetGuiInset()
        vim:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 0)
        task.wait(0.05)
        vim:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 0)
    end
end

task.spawn(function()
    while aktif do
        if cfg.tekan then
            local ok, err = pcall(function()
                local layar = workspace.CurrentCamera.ViewportSize.Y
                for _, o in ipairs(player.PlayerGui:GetDescendants()) do
                    if teksPas(o) then
                        local btn = o:IsA("GuiButton") and o or o:FindFirstAncestorWhichIsA("GuiButton")
                        if btn and terlihat(o) and btn.AbsolutePosition.Y < layar * 0.8 then
                            tekan(btn)
                        end
                    end
                end
            end)
            if not ok then warn("SMutasi tekan:", err) end
        end
        task.wait(0.3)
    end
end)

-- Bagian bawah dibungkus fungsi supaya tidak melewati batas 200 variabel lokal Luau
;(function()

-- ===== Auto training: JALAN KAKI ke tempat latihan (tanpa teleport) =====
local PFS = game:GetService("PathfindingService")
if type(cfg.tempatAkun) ~= "table" then cfg.tempatAkun = {} end

local function buatTombol(x, lebar)
    local b = buat("TextButton", {Position = UDim2.fromOffset(x, 172), Size = UDim2.fromOffset(lebar, 42),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = PUTIH, BackgroundColor3 = ABU}, halSetelan)
    gradasi(b, PUTIH, REDUP, 90)
    animasi(b)
    return b
end
local tombolRejoin, tombol = buatTombol(0, 110), buatTombol(116, 154)
if cfg.rejoin == nil then cfg.rejoin = true end

local function badan()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hum and hrp and hum.Health > 0 then return hum, hrp end
end

-- papan "Pelatihan": posisi latihan disimpan relatif terhadap papan, jadi tetap pas di server lain
local papanSemua, papan = {}, nil
local function daftarPapan(o)
    if not o:IsA("TextLabel") then return end
    local t = o.Text:gsub("<[^>]->", ""):gsub("%s", ""):lower()
    if #t > 30 or not (t:find("pelatihan") or t:find("training")) then return end
    local g = o:FindFirstAncestorWhichIsA("LayerCollector")
    if not g or not (g:IsA("SurfaceGui") or g:IsA("BillboardGui")) then return end
    local part = g.Adornee or g.Parent
    if part and part:IsA("Attachment") then part = part.Parent end
    if part and part:IsA("BasePart") then papanSemua[part] = true end
end

local function papanTerdekat(pos)
    local hasil, jarak = nil, math.huge
    for part in pairs(papanSemua) do
        if part:IsDescendantOf(workspace) then
            local d = (part.Position - pos).Magnitude
            if d < jarak then hasil, jarak = part, d end
        end
    end
    return hasil, jarak
end

env.SMDiLatihan = function(pos)
    local _, jarak = papanTerdekat(pos)
    return jarak <= 25
end

-- papan milikmu: tekan "Pangkalan", lalu ambil papan terdekat dari karakter
local pangkalanTerakhir = -100
local NAMA_PANGKALAN = {pangkalan = true, base = true, mybase = true, home = true, plot = true, myplot = true}

-- cari tombol lewat teks/nama; kalau gagal, lewat posisinya di layar (atas, sebelah kiri tengah)
local function tombolPangkalan()
    local v = workspace.CurrentCamera.ViewportSize
    local titik = Vector2.new(v.X * 0.427, v.Y * 0.07)
    local inset = GuiService:GetGuiInset()
    local dekat, jarak = nil, v.X * 0.06
    for _, o in ipairs(player.PlayerGui:GetDescendants()) do
        local teks = (o:IsA("TextLabel") or o:IsA("TextButton"))
            and o.Text:gsub("<[^>]->", ""):gsub("%s", ""):lower()
        local btn = o:IsA("GuiButton") and o or (teks and o:FindFirstAncestorWhichIsA("GuiButton"))
        if btn and terlihat(btn) then
            if (teks and NAMA_PANGKALAN[teks]) or NAMA_PANGKALAN[btn.Name:lower()] then return btn end
            local layer = btn:FindFirstAncestorWhichIsA("ScreenGui")
            if layer then
                local pos = btn.AbsolutePosition + btn.AbsoluteSize / 2
                if not layer.IgnoreGuiInset then pos = pos + inset end
                local d = (pos - titik).Magnitude
                if d < jarak then dekat, jarak = btn, d end
            end
        end
    end
    return dekat
end

local function kunciPapan()
    if papan and papan:IsDescendantOf(workspace) then return end
    if os.clock() - pangkalanTerakhir < 6 then return end
    pangkalanTerakhir = os.clock()
    local btn = tombolPangkalan()
    if not btn then return end
    tekan(btn)
    for _ = 1, 12 do
        task.wait(0.25)
        local _, hrp = badan()
        if hrp then
            local part, jarak = papanTerdekat(hrp.Position)
            if jarak <= 150 then
                task.wait(0.25)
                papan = papanTerdekat(hrp.Position)
                return
            end
        end
    end
end

local function tujuan()
    local t = cfg.tempatAkun[kunciAkun]
    local _, hrp = badan()
    if not t or not hrp then return end
    if t.job == game.JobId then return Vector3.new(t.x, t.y, t.z) end
    if not t.ox then return end
    local part = papan
    if part and part:IsDescendantOf(workspace) then return part.CFrame:PointToWorldSpace(Vector3.new(t.ox, t.oy, t.oz)) end
end

-- simpan otomatis: diam 5 detik di dekat papan Pelatihan
task.spawn(function()
    for _, akar in ipairs({workspace, player:WaitForChild("PlayerGui")}) do
        for n, o in ipairs(akar:GetDescendants()) do
            if n % 3000 == 0 then task.wait() end
            daftarPapan(o)
        end
        table.insert(koneksi, akar.DescendantAdded:Connect(function(o) task.delay(0.5, daftarPapan, o) end))
    end
    local posLalu, diam = nil, 0
    while aktif do
        task.wait(1)
        local _, hrp = badan()
        if hrp then
            diam = (posLalu and (hrp.Position - posLalu).Magnitude < 0.5) and diam + 1 or 0
            posLalu = hrp.Position
            local part, jarak = papanTerdekat(hrp.Position)
            -- kalau auto training ON dan posisi sudah ada, jangan ditimpa
            local t = cfg.tempatAkun[kunciAkun]
            if diam == 5 and part and jarak <= 25 and not (cfg.latih and t and t.ox) then
                local o = part.CFrame:PointToObjectSpace(hrp.Position)
                local q = hrp.Position
                cfg.tempatAkun[kunciAkun] = {ox = o.X, oy = o.Y, oz = o.Z,
                    x = q.X, y = q.Y, z = q.Z, job = game.JobId}
                simpan()
                toast("📍 Tempat latihan tersimpan otomatis")
            end
        end
    end
end)

local function jarakDatar(a, b)
    return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function gambar()
    tombol.Text = "💪 Auto training: " .. (cfg.latih and "ON" or "OFF")
    tombol.BackgroundColor3 = cfg.latih and HIJAU or ABU
end
gambar()

tombol.Activated:Connect(function()
    cfg.latih = not cfg.latih
    gambar()
    simpan()
    perbaruiPesan()
    local t = cfg.tempatAkun[kunciAkun]
    if cfg.latih and not (t and t.ox) then toast("Latihan manual sekali, posisinya disimpan otomatis") end
    if not cfg.latih then
        local hum, hrp = badan()
        if hum then hum:MoveTo(hrp.Position) end
    end
end)

local function masihJalan(t)
    local d = tujuan()
    return aktif and cfg.latih and not env.SMTahan and d ~= nil and (d - t).Magnitude < 1
end

-- jalan ke satu titik; batas waktu dihitung dari speed saat itu
local function langkah(titik, t, lompat)
    local hum, hrp = badan()
    if not hum or hum.WalkSpeed <= 0 then return false end
    if lompat then hum.Jump = true end
    hum:MoveTo(titik)
    local batas = os.clock() + jarakDatar(hrp.Position, titik) / hum.WalkSpeed + 1.5
    while os.clock() < batas do
        if not masihJalan(t) or not hrp.Parent then return false end
        if jarakDatar(hrp.Position, titik) <= math.max(3, hum.WalkSpeed * 0.05) then return true end
        task.wait()
    end
    hum.Jump = true -- kemungkinan tersangkut
    return false
end

local function keTempat(t)
    local _, hrp = badan()
    if not hrp then return end
    local path = PFS:CreatePath({AgentCanJump = true})
    local ok = pcall(function() path:ComputeAsync(hrp.Position, t) end)
    if ok and path.Status == Enum.PathStatus.Success then
        for i, w in ipairs(path:GetWaypoints()) do
            if i > 1 and not langkah(w.Position, t, w.Action == Enum.PathWaypointAction.Jump) then
                return
            end
        end
    else
        langkah(t, t, false)
    end
end

task.spawn(function()
    while aktif do
        local data = cfg.tempatAkun[kunciAkun]
        if cfg.latih and data and data.ox and data.job ~= game.JobId and badan() then
            local ok, err = pcall(kunciPapan)
            if not ok then warn("SMutasi pangkalan:", err) end
        end
        local t = cfg.latih and not env.SMTahan and tujuan()
        local _, hrp = badan()
        if t and hrp and jarakDatar(hrp.Position, t) > 4 then
            env.SMJalan = true
            local ok, err = pcall(keTempat, t)
            env.SMJalan = false
            if not ok then warn("SMutasi latih:", err) end
        end
        task.wait(0.5)
    end
end)

-- ===== Auto rejoin tiap 7 menit 30 detik =====
local JEDA_REJOIN = 450
local function gambarRejoin()
    tombolRejoin.Text = "🔁 Rejoin: " .. (cfg.rejoin and "ON" or "OFF")
    tombolRejoin.BackgroundColor3 = cfg.rejoin and HIJAU or ABU
end
local mulaiRejoin = os.clock()
tombolRejoin.Activated:Connect(function()
    cfg.rejoin = not cfg.rejoin
    mulaiRejoin = os.clock()
    gambarRejoin()
    simpan()
end)
gambarRejoin()

task.spawn(function()
    while aktif do
        task.wait(1)
        if cfg.rejoin and os.clock() - mulaiRejoin >= JEDA_REJOIN then
            env.SMutasiRejoin = true
            simpan()
            toast("🔁 Rejoin...")
            task.wait(2)
            pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId, player) end)
            task.wait(30) -- masih di sini berarti gagal, coba lagi
            env.SMutasiRejoin = nil
            mulaiRejoin = os.clock() - JEDA_REJOIN + 30
        end
    end
end)

-- ===== Tombol respawn (ledakan TNT pixel) =====
do
    judul.Size = UDim2.new(1, -122, 0, 28)
    subJudul.Size = UDim2.new(1, -122, 0, 16)
    local b = buat("TextButton", {Position = UDim2.new(1, -112, 0, 7), Size = UDim2.fromOffset(42, 38),
        Text = "🌌", Font = Enum.Font.GothamBlack, TextSize = 20, TextColor3 = PUTIH,
        BackgroundColor3 = Color3.fromRGB(100, 60, 190), ZIndex = 3}, header)
    garis(b, PUTIH, 1.5, 0.5)
    animasi(b)

    local function kotak(props)
        local f = Instance.new("Frame")
        f.BorderSizePixel = 0
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        for k, v in pairs(props) do f[k] = v end
        f.Parent = gui
        return f
    end

    local sibuk = false
    b.Activated:Connect(function()
        if sibuk then return end
        sibuk = true
        env.SMSuara.main("mulai")

        -- redam suara game selama respawn (suara skrip ini tidak ikut)
        local SISA = 0.15 -- 0.15 = tinggal 15%; 0 = senyap
        local asli, pantau = {}, {}
        local function redam(o)
            if o:IsA("Sound") and o.Name ~= "SMSuara" and not asli[o] then
                asli[o] = o.Volume
                o.Volume = o.Volume * SISA
            end
        end
        for _, akar in ipairs({workspace, game:GetService("SoundService"), player:FindFirstChildOfClass("PlayerGui")}) do
            pcall(function()
                table.insert(pantau, akar.DescendantAdded:Connect(function(o) task.defer(redam, o) end))
                for _, o in ipairs(akar:GetDescendants()) do redam(o) end
            end)
        end
        local tirai = Instance.new("ScreenGui")
        tirai.Name, tirai.IgnoreGuiInset, tirai.DisplayOrder = "SMutasiTirai", true, 2000
        tirai.ResetOnSpawn = false
        pcall(function() tirai.ScreenInsets = Enum.ScreenInsets.None end)
        tirai.Parent = gethui and gethui() or game:GetService("CoreGui")
        local putar

        local ok, err = pcall(function()
            local function bentuk(induk, warna, trans, z, bundar)
                local f = Instance.new("Frame")
                f.BorderSizePixel, f.AnchorPoint = 0, Vector2.new(0.5, 0.5)
                f.Position = UDim2.fromScale(0.5, 0.5)
                f.BackgroundColor3, f.BackgroundTransparency, f.ZIndex = warna, trans, z
                if bundar then Instance.new("UICorner", f).CornerRadius = UDim.new(0.5, 0) end
                f.Parent = induk
                return f
            end
            local v = workspace.CurrentCamera.ViewportSize
            local jari = math.sqrt(v.X * v.X + v.Y * v.Y) / 2

            local gelap = bentuk(tirai, Color3.fromRGB(4, 2, 14), 1, 1)
            gelap.Size, gelap.Active = UDim2.fromScale(1.3, 1.3), true

            -- kabut nebula: lingkaran bertumpuk yang sangat tipis
            local WARNA = {Color3.fromRGB(150, 90, 255), Color3.fromRGB(70, 140, 255),
                Color3.fromRGB(255, 90, 200), Color3.fromRGB(230, 235, 255)}
            local kabut = {}
            for i = 1, 22 do
                table.insert(kabut, {f = bentuk(tirai, WARNA[(i - 1) % 3 + 1], 1, 2, true),
                    r = (i % 4) * jari * 0.14, a = i * 1.7, n = jari * (0.25 + (i % 3) * 0.14)})
            end

            -- bintang berbentuk spiral 3 lengan
            local bintang = {}
            for i = 1, 420 do
                local t = math.random()
                local n = math.random(1, 100) > 92 and 4 or 2
                table.insert(bintang, {f = bentuk(tirai, WARNA[math.random(1, #WARNA)], 1, 3, true),
                    r = 20 + t * jari, a = (i % 5) * math.pi * 2 / 5 + t * 5 + (math.random() - 0.5) * 0.7,
                    n = n, laju = 0.35 + (1 - t) * 0.6})
            end
            local lubang = bentuk(tirai, Color3.new(0, 0, 0), 1, 4, true)

            -- bintang latar berkelap-kelip
            local kelip = {}
            for i = 1, 90 do
                local f = bentuk(tirai, WARNA[math.random(1, #WARNA)], 1, 2, true)
                f.Position = UDim2.fromScale(math.random(), math.random())
                local n = math.random(2, 4)
                f.Size = UDim2.fromOffset(n, n)
                kelip[i] = {f = f, fase = math.random() * 6, laju = 3 + math.random() * 6}
            end

            -- bintang jatuh
            local jatuh = {}
            for i = 1, 14 do
                local f = bentuk(tirai, WARNA[(i % #WARNA) + 1], 1, 3, true)
                f.Size, f.Rotation = UDim2.fromOffset(math.random(40, 90), 2), 25
                local ekor = Instance.new("UIGradient", f)
                ekor.Transparency = NumberSequence.new(1, 0)
                jatuh[i] = {f = f, x = math.random(), y = math.random() * 0.8, laju = 0.35 + math.random() * 0.6}
            end

            -- planet kecil mengorbit
            local planet = {}
            for i = 1, 7 do
                local f = bentuk(tirai, Color3.fromHSV(i / 7, 0.55, 1), 1, 5, true)
                local n = math.random(9, 20)
                f.Size = UDim2.fromOffset(n, n)
                Instance.new("UIGradient", f).Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(70, 60, 110))
                planet[i] = {f = f, r = jari * (0.2 + i * 0.09), a = i * 2.4, laju = 0.5 + math.random() * 0.8}
            end

            -- gelombang cincin memancar dari tengah
            local cincinG = {}
            for i = 1, 5 do
                local f = bentuk(tirai, Color3.new(0, 0, 0), 1, 3, true)
                cincinG[i] = {f = f, s = garis(f, WARNA[(i % #WARNA) + 1], 2, 1)}
            end
            local waktu = 0

            local muncul, sedot, sudut = 0, 0, 0
            putar = RunService.RenderStepped:Connect(function(dt)
                sudut = sudut + dt * (1 + sedot * sedot * 9)
                local sisa = 1 - sedot ^ 2.2
                for _, k in ipairs(bintang) do
                    local a = k.a + sudut * k.laju
                    local r = k.r * sisa
                    local x, y = math.cos(a) * r, math.sin(a) * r * 0.65
                    k.f.Position = UDim2.new(0.5, x, 0.5, y)
                    -- makin tersedot makin memanjang mengikuti arah putaran
                    k.f.Size = UDim2.fromOffset(k.n + sedot * 26, k.n)
                    k.f.Rotation = math.deg(a) + 90 - sedot * 55
                    k.f.BackgroundTransparency = 1 - muncul * 0.95
                end
                for _, k in ipairs(kabut) do
                    local a = k.a + sudut * 0.3
                    k.f.Position = UDim2.new(0.5, math.cos(a) * k.r * sisa, 0.5, math.sin(a) * k.r * sisa * 0.65)
                    local n = k.n * (0.15 + 0.85 * sisa)
                    k.f.Size = UDim2.fromOffset(n, n * 0.65)
                    k.f.BackgroundTransparency = 1 - muncul * 0.1
                end
                waktu = waktu + dt
                for _, k in ipairs(kelip) do
                    k.f.BackgroundTransparency = 1 - muncul * (0.5 + 0.5 * math.sin(waktu * k.laju + k.fase))
                end
                for _, k in ipairs(jatuh) do
                    local q = (k.x + waktu * k.laju) % 1.3
                    k.f.Position = UDim2.fromScale(q - 0.15, k.y + q * 0.25)
                    k.f.BackgroundTransparency = 1 - muncul * sisa
                end
                for _, k in ipairs(planet) do
                    local a = k.a + sudut * k.laju
                    k.f.Position = UDim2.new(0.5, math.cos(a) * k.r * sisa, 0.5, math.sin(a) * k.r * sisa * 0.65)
                    k.f.BackgroundTransparency = 1 - muncul
                end
                for i, k in ipairs(cincinG) do
                    local q = (waktu * 0.45 + i / 5) % 1
                    local d = q * jari * 2 * sisa
                    k.f.Size = UDim2.fromOffset(d, d)
                    k.s.Transparency = 1 - muncul * (1 - q) * 0.6
                end
                local n = 10 + muncul * 40 + sedot * 90
                lubang.Size = UDim2.fromOffset(n, n)
                lubang.BackgroundTransparency = 1 - muncul
            end)

            local function jalan(dur, fn)
                local t0 = os.clock()
                repeat
                    local p = math.clamp((os.clock() - t0) / dur, 0, 1)
                    fn(p)
                    task.wait()
                until p >= 1
            end

            -- 1) transparan, gelap tipis
            jalan(1.6, function(p) muncul = p * 0.6; gelap.BackgroundTransparency = 1 - p * 0.4 end)
            -- 2) gelap pekat
            jalan(1.6, function(p) muncul = 0.6 + p * 0.4; gelap.BackgroundTransparency = 0.6 * (1 - p) end)
            -- 3) respawn dimulai selagi layar gelap, bintang tersedot ke tengah
            local lama = player.Character
            local hum = lama and lama:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.Health = 0
                lama:BreakJoints()
            end
            env.SMSuara.main("sedot")
            jalan(1.7, function(p) sedot = p end)

            -- tunggu karakter baru (masih gelap, belum putih)
            if hum then
                local t0 = os.clock()
                while os.clock() - t0 < 12 do
                    local c = player.Character
                    if c and c ~= lama and c:FindFirstChild("HumanoidRootPart") then break end
                    task.wait(0.1)
                end
            end

            -- 4) kilatan putih singkat
            env.SMSuara.main("ledak")
            local putih = bentuk(tirai, Color3.new(1, 1, 1), 0, 10, true)
            putih.Size = UDim2.fromOffset(8, 8)
            tween(putih, 0.25, {Size = UDim2.fromOffset(jari * 2.6, jari * 2.6)},
                Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            task.wait(0.28)
            putar:Disconnect()
            for _, o in ipairs(tirai:GetChildren()) do
                if o ~= putih then o:Destroy() end
            end

            -- 5) putih hilang cepat
            env.SMSuara.main("selesai")
            tween(putih, 0.4, {BackgroundTransparency = 1}, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
            task.wait(0.45)
        end)
        if not ok then warn("SMutasi respawn:", err) end
        if putar then putar:Disconnect() end
        tirai:Destroy()
        -- kembalikan suara game
        for _, c in ipairs(pantau) do c:Disconnect() end
        for o, v in pairs(asli) do pcall(function() o.Volume = v end) end
        sibuk = false
    end)
end

-- ===== Gelembung saat tombol auto x1-x5 dipencet =====
tombolTekan.Activated:Connect(function()
    for _ = 1, 18 do
        local n = math.random(8, 22)
        local x, y = math.random(10, 250), math.random(130, 160)
        local g = buat("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(n, n),
            BackgroundColor3 = Color3.fromRGB(150, 220, 255), BackgroundTransparency = 0.6, ZIndex = 8}, halSetelan)
        bulat(g)
        local tepi = garis(g, PUTIH, 1.5, 0.2)
        local dur = 0.8 + math.random() * 0.8
        tween(g, dur, {Position = UDim2.fromOffset(x + math.random(-25, 25), y - math.random(60, 130)),
            BackgroundTransparency = 1})
        tween(tepi, dur, {Transparency = 1})
        task.delay(dur, function() g:Destroy() end)
    end
end)

-- ===== Kapak memahat di sebelah tombol setting =====
do
    local lapis = Instance.new("ScreenGui")
    lapis.Name, lapis.IgnoreGuiInset, lapis.DisplayOrder = "SMutasiKapak", true, 998
    lapis.ResetOnSpawn = false
    pcall(function() lapis.ScreenInsets = Enum.ScreenInsets.None end)
    lapis.Parent = gethui and gethui() or game:GetService("CoreGui")

    local bola = buat("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(270, 34),
        Size = UDim2.fromOffset(40, 40), BackgroundColor3 = Color3.fromRGB(10, 10, 12),
        BackgroundTransparency = 0.15, Visible = false}, lapis)
    bulat(bola)
    local kapak = env.SMGambar(env.SMKapak, bola, 2, 3)
    Instance.new("UIScale", kapak).Scale = 0.65

    -- cari ujung kanan deretan tombol di kiri atas
    local function letakkan()
        local v = workspace.CurrentCamera.ViewportSize
        local asal = lapis.AbsolutePosition
        local kanan, tengah = 0, 34
        pcall(function()
            local r = GuiService.TopbarInset
            if r.Height > 0 then kanan, tengah = r.Min.X, r.Min.Y + r.Height / 2 end
        end)
        for _, o in ipairs(player.PlayerGui:GetDescendants()) do
            if o:IsA("GuiButton") and terlihat(o) then
                local u, q = o.AbsoluteSize, o.AbsolutePosition - asal
                local x, y = q.X + u.X / 2, q.Y + u.Y / 2
                if u.X > 20 and u.X < 90 and u.Y < 90 and y < v.Y * 0.16
                    and x < v.X * 0.34 and q.X + u.X > kanan then
                    kanan, tengah = q.X + u.X, y
                end
            end
        end
        bola.Position = UDim2.fromOffset(kanan + 8, tengah)
    end

    task.spawn(function()
        local hitung = 0
        while aktif do
            bola.Visible = cfg.latih == true
            if cfg.latih then
                if hitung % 8 == 0 then pcall(letakkan) end
                hitung = hitung + 1
                tween(kapak, 0.25, {Rotation = -40})
                task.wait(0.27)
                tween(kapak, 0.1, {Rotation = 20}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                task.wait(0.1)
                for _ = 1, 4 do
                    local px = Instance.new("Frame")
                    px.BorderSizePixel, px.Size = 0, UDim2.fromOffset(3, 3)
                    px.Position = UDim2.fromOffset(12, 26)
                    px.BackgroundColor3 = Color3.fromRGB(255, 200, 110)
                    px.ZIndex = 5
                    px.Parent = bola
                    tween(px, 0.3, {Position = px.Position + UDim2.fromOffset(math.random(-12, 6), math.random(-8, 10)),
                        BackgroundTransparency = 1})
                    task.delay(0.35, function() px:Destroy() end)
                end
                task.wait(0.2)
            else
                task.wait(0.5)
            end
        end
        lapis:Destroy()
    end)
end

-- ===== Tampilan kaca: tembus pandang tapi tetap berwarna =====
panel.BackgroundTransparency = 0.45
for _, o in ipairs(panel:GetDescendants()) do
    if o:IsA("GuiObject") and o.BackgroundTransparency == 0 then
        o.BackgroundTransparency = 0.3
    end
end
logo.BackgroundTransparency = 0.35
logo.Text = ""
cincin.Visible = false
do
    local sapi = env.SMGambar(env.SMSapi, logo, 2, 3)
    Instance.new("UIScale", sapi).Scale = 0.75
    for _, f in ipairs(sapi:GetChildren()) do
        if f:IsA("Frame") then f.BackgroundTransparency = 0.2 end
    end
end

-- ===== Popup verifikasi manusia ("Keamanan" / "Tekan & Tahan") =====
local KATA_KUAT = {"mengonfirmasi bahwa kamu manusia", "kamu manusia", "bahwa kamu manusia",
    "confirm you are human", "confirm that you are human", "verify you are human",
    "you are human", "captcha", "bukan robot", "not a robot"}
local KATA_LEMAH = {"tekan & tahan", "tekan dan tahan", "press & hold", "press and hold"}
local verifObj = nil

local function adaKata(low, daftar)
    for _, k in ipairs(daftar) do
        if low:find(k, 1, true) then return true end
    end
    return false
end

-- Kata lemah dianggap verifikasi hanya kalau satu layar yang sama juga punya kata kuat
local function layerPunyaKuat(o)
    local l = o
    while l and not l:IsA("LayerCollector") do l = l.Parent end
    if not l then return false end
    for _, d in ipairs(l:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            local low = (d.Text:lower():gsub("<[^>]->", ""):gsub("&amp;", "&"))
            if adaKata(low, KATA_KUAT) then return true end
        end
    end
    return false
end

local verifTerakhir = -1000
local function laporVerifikasi(teks)
    if not aktif or sudahOffline or not valid(cfg.webhook) then return end
    if os.clock() - verifTerakhir < 180 then return end
    verifTerakhir = os.clock()
    toast("⚠️ Popup verifikasi terdeteksi!", Color3.fromRGB(255, 200, 60))
    local fields = {
        {name = "🕐 Jam", value = "`" .. os.date("%H:%M:%S") .. "`", inline = true},
        {name = "📝 Teks Popup", value = ((teks:gsub("<[^>]->", ""))):sub(1, 300), inline = false},
    }
    local fs = fieldServer()
    if fs then table.insert(fields, fs) end
    task.spawn(function()
        kirim(embed("⚠️ Verifikasi Manusia Terdeteksi",
            "## ⚠️ POPUP VERIFIKASI ⚠️\n## -( " .. player.Name:upper() .. " )\n"
                .. "Akun ini diminta **Tekan & Tahan**. Buka akun dan selesaikan secara manual.",
            WARNA.kuning, fields), "⚠️ " .. player.Name .. " butuh verifikasi manusia")
    end)
end

local function cekVerif(o)
    if not aktif or sudahOffline then return end
    if not (o:IsA("TextLabel") or o:IsA("TextButton")) then return end
    if o:IsDescendantOf(gui) then return end
    if splashGui and o:IsDescendantOf(splashGui) then return end
    local t = o.Text
    if t == "" or #t > 400 then return end
    local low = (t:lower():gsub("<[^>]->", ""):gsub("&amp;", "&"))
    local kena = adaKata(low, KATA_KUAT) or (adaKata(low, KATA_LEMAH) and layerPunyaKuat(o))
    if not kena then return end
    task.delay(0.2, function()
        if o.Parent and terlihat(o) then
            verifObj = o
            laporVerifikasi(t)
        end
    end)
end

-- ===== Deteksi notif layar (zona / muncul / diambil) + timer "Pohon baru di M:SS" =====
local function parseWaktu(t)
    t = t:gsub("<[^>]->", ""):lower()
    local pohonBaru = t:find("pohon baru") ~= nil
    if not (pohonBaru or t:find("menit") or t:find("min")) then return nil end
    local m, s = t:match("(%d+)%s*:%s*(%d+)")
    if m then return tonumber(m) * 60 + tonumber(s) end
    local mm = t:match("(%d+)%s*menit") or t:match("(%d+)%s*min")
    local dd = t:match("(%d+)%s*detik") or t:match("(%d+)%s*sec")
    if not (mm or dd) then return nil end
    return (tonumber(mm) or 0) * 60 + (tonumber(dd) or 0)
end

local waktuTerakhir = setmetatable({}, {__mode = "k"})
local function cekTimer(o, teks)
    local s = parseWaktu(teks)
    if not s then return end
    if teks:lower():find("pohon baru") then
        timerDetik, timerWaktu = s, os.clock()
    end
    local sebelumnya = waktuTerakhir[o]
    waktuTerakhir[o] = s
    if sebelumnya and s > sebelumnya + 1 and os.clock() - resetTerakhir > 20 then
        mulaiRonde()
    end
end

local function bukanChat(o)
    return o:FindFirstAncestor("Chat") == nil and o:FindFirstAncestor("BubbleChat") == nil
end

local function cekLayar(o)
    if not aktif or not (o:IsA("TextLabel") or o:IsA("TextButton")) then return end
    local t0 = o.Text
    if t0 == "" or #t0 > 400 then return end
    cekVerif(o)
    if #t0 > 300 then return end
    local low = t0:lower()
    local adaZona = low:find("zon[ae]") ~= nil
    local adaTimer = low:find("min") ~= nil or low:find("pohon baru") ~= nil
    local adaItem = low:find(" took ", 1, true) ~= nil or low:find("appeared in", 1, true) ~= nil
    if not (adaZona or adaTimer or adaItem) then return end
    task.delay(0.15, function()
        if o.Parent and terlihat(o) and bukanChat(o) then
            local t = o.Text
            cekTimer(o, t)
            dariChat(t, nil, "Layar")
        end
    end)
end

local function pantauLayar(o)
    if not (o:IsA("TextLabel") or o:IsA("TextButton")) then return end
    cekLayar(o)
    table.insert(koneksi, o:GetPropertyChangedSignal("Text"):Connect(function() cekLayar(o) end))
    table.insert(koneksi, o:GetPropertyChangedSignal("Visible"):Connect(function() cekLayar(o) end))
end

local pg = player:WaitForChild("PlayerGui")
table.insert(koneksi, pg.DescendantAdded:Connect(pantauLayar))
task.spawn(function()
    task.wait(1)
    for n, o in ipairs(pg:GetDescendants()) do
        if n % 2000 == 0 then task.wait() end
        pantauLayar(o)
    end
end)

-- Popup verifikasi juga dicari di CoreGui
task.spawn(function()
    pcall(function()
        local cg = game:GetService("CoreGui")
        local function pantauCG(o)
            if o:IsA("TextLabel") or o:IsA("TextButton") then
                cekVerif(o)
                table.insert(koneksi, o:GetPropertyChangedSignal("Text"):Connect(function() cekVerif(o) end))
                table.insert(koneksi, o:GetPropertyChangedSignal("Visible"):Connect(function() cekVerif(o) end))
            end
        end
        table.insert(koneksi, cg.DescendantAdded:Connect(pantauCG))
        for n, o in ipairs(cg:GetDescendants()) do
            if n % 2000 == 0 then task.wait() end
            pantauCG(o)
        end
    end)
end)

-- ===== Aktivitas akun (lagi ngapain) =====
local posLama, terakhirGerak = nil, os.clock()

local function sampel()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not (hum and hrp) or hum.Health <= 0 then
        posLama = nil
        return "mati", "☠️ Karakter mati / memuat ulang"
    end
    if verifObj and verifObj.Parent and terlihat(verifObj) then
        return "verif", "⚠️ Menunggu verifikasi manusia"
    end

    -- gerak dan lompat
    local pos = hrp.Position
    local laju = hrp.AssemblyLinearVelocity
    local keadaan = hum:GetState()
    local lompat = keadaan == Enum.HumanoidStateType.Jumping
        or keadaan == Enum.HumanoidStateType.Freefall or math.abs(laju.Y) > 10
    local bergerak = Vector3.new(laju.X, 0, laju.Z).Magnitude > 2
        or (posLama ~= nil and (pos - posLama).Magnitude > 1.5)
    if bergerak or lompat then terakhirGerak = os.clock() end
    posLama = pos
    local diamDetik = os.clock() - terakhirGerak

    -- alat di tangan
    local alat = char:FindFirstChildOfClass("Tool")
    local namaAlat = alat and alat.Name or nil

    -- animasi aksi (ayun alat, dll)
    local aksi = false
    pcall(function()
        local animator = hum:FindFirstChildOfClass("Animator")
        local tracks = animator and animator:GetPlayingAnimationTracks() or hum:GetPlayingAnimationTracks()
        for _, tr in ipairs(tracks) do
            local pn = tr.Priority.Name
            local nama = ((tr.Animation and tr.Animation.Name) or tr.Name or ""):lower()
            if pn:sub(1, 6) == "Action" or nama:find("chop") or nama:find("swing")
                or nama:find("axe") or nama:find("tebang") or nama:find("harvest") then
                aksi = true
                break
            end
        end
    end)

    -- pohon terdekat
    local terdekat, jarak = nil, math.huge
    for o in pairs(pohonData) do
        if o.Parent then
            local d = (o:GetPivot().Position - pos).Magnitude
            if d < jarak then terdekat, jarak = o, d end
        end
    end
    local dekat = terdekat ~= nil and jarak <= JARAK_POHON
    local zona = dekat and zonaData[terdekat] or nil
    local namaPohon = dekat and terdekat.Name or nil
    local zonaTeks = zona and (" • Zona " .. zona) or ""

    if lompat then
        return "lompat", "🦘 Melompat" .. zonaTeks
    end
    if bergerak then
        return "jalan", "🚶 Berjalan" .. zonaTeks
    end
    if env.SMDiLatihan and env.SMDiLatihan(pos) then
        return "latihan", "💪 Latihan"
    end
    if dekat and (aksi or cfg.tekan or namaAlat) then
        return "tebang", "🪓 Menebang " .. namaPohon .. zonaTeks
    end
    if aksi then
        return "aksi", "🔨 Beraksi" .. (namaAlat and (" (" .. namaAlat .. ")") or "") .. zonaTeks
    end
    if diamDetik >= 120 then
        return "afk", "😴 Diam / AFK " .. teksDurasi(diamDetik) .. zonaTeks
    end
    return "berdiri", "🧍 Berdiri" .. zonaTeks
end

task.spawn(function()
    local kodeCalon, hitung, editAkt = nil, 0, -1000
    task.wait(3)
    while aktif and not sudahOffline do
        local ok, kode, teks = pcall(sampel)
        if ok and kode then
            if kode == aktivitasKode then
                aktivitasTeks = teks -- teks (pohon / zona) boleh berubah tanpa ganti status
            else
                -- status baru harus bertahan 2 kali cek (sekitar 8 detik) supaya tidak berkedip
                if kode == kodeCalon then hitung = hitung + 1 else kodeCalon, hitung = kode, 1 end
                if hitung >= 2 or kode == "lompat" then
                    aktivitasKode, aktivitasTeks, aktivitasSejak = kode, teks, os.time()
                    kodeCalon, hitung = nil, 0
                    if os.clock() - editAkt >= 15 then
                        editAkt = os.clock()
                        perbaruiPesan()
                    end
                end
            end
        elseif not ok then
            warn("SMutasi aktivitas:", kode)
        end
        task.wait(0.5)
    end
end)

-- ===== Dashboard live di panel (tab Live) =====
local function fmtWaktu(d)
    d = math.max(0, math.floor(d))
    local j = math.floor(d / 3600)
    local m = math.floor((d % 3600) / 60)
    local s = d % 60
    if j > 0 then return string.format("%d:%02d:%02d", j, m, s) end
    return string.format("%d:%02d", m, s)
end

local function setKartu(k, nilaiTeks, subTeks)
    if k.nilai.Text ~= nilaiTeks then
        k.nilai.Text = nilaiTeks
        k.sk.Scale = 1.09
        tween(k.sk, 0.4, {Scale = 1}, Enum.EasingStyle.Back)
    end
    if subTeks and k.sub.Text ~= subTeks then k.sub.Text = subTeks end
end

local function perbaruiDash()
    if not root.Visible then return end

    -- warna bola ikut status
    logo.BackgroundColor3 = statusOnline and UNGU or Color3.fromRGB(210, 60, 70)

    if not wadah.Visible then return end

    -- subjudul di header
    local webhookOk = valid(cfg.webhook)
    if statusOnline then
        subJudul.Text = "● ONLINE  •  " .. (webhookOk and "webhook siap" or "isi link webhook")
        subJudul.TextColor3 = webhookOk and Color3.fromRGB(120, 255, 170) or Color3.fromRGB(255, 210, 100)
    else
        subJudul.Text = "● OFFLINE"
        subJudul.TextColor3 = Color3.fromRGB(255, 110, 110)
    end
    subJudul.TextTransparency = 0.5
    tween(subJudul, 0.9, {TextTransparency = 0}, Enum.EasingStyle.Sine)

    local jumlah, total, pohonMut = hitungStatus()

    setKartu(kStatus, statusOnline and "🟢 ONLINE" or "🔴 OFFLINE",
        "⏱️ " .. fmtWaktu(statusOnline and (os.time() - waktuMasuk) or (lamaOnline or 0)))

    setKartu(kAkt, aktivitasTeks, "sejak " .. fmtWaktu(os.time() - aktivitasSejak))

    setKartu(kPohon, jumlah .. "/" .. TARGET_POHON, fase == "loading" and "⏳ memuat..." or "✅ selesai")
    if kPohon.isi then
        tween(kPohon.isi, 0.6, {Size = UDim2.fromScale(math.clamp(jumlah / TARGET_POHON, 0, 1), 1)},
            Enum.EasingStyle.Quint)
    end

    setKartu(kMutasi, tostring(total), pohonMut .. " pohon • dipilih " .. hitungPilih())

    if timerDetik then
        local sisa = (timerDetik - (os.clock() - timerWaktu)) % 300
        setKartu(kTimer, fmtWaktu(sisa), "menuju pohon baru")
    else
        setKartu(kTimer, "-", "timer belum terbaca")
    end

    setKartu(kPemain, #Players:GetPlayers() .. "/" .. Players.MaxPlayers, "pemain di server")
end

task.spawn(function()
    while aktif do
        local ok, err = pcall(perbaruiDash)
        if not ok then warn("SMutasi dash:", err) end
        task.wait(1)
    end
end)

-- ===== Deteksi keluar permainan / terputus =====
table.insert(koneksi, Players.PlayerRemoving:Connect(function(p)
    if p == player then
        simpan()
        keluarOffline()
    else
        task.delay(0.3, function() perbaruiPesan() end)
    end
end))

pcall(function()
    table.insert(koneksi, GuiService.ErrorMessageChanged:Connect(function()
        local ok, pesan = pcall(function() return GuiService:GetErrorMessage() end)
        if ok and pesan and pesan ~= "" then keluarOffline() end
    end))
end)

pcall(function()
    table.insert(koneksi, player.OnTeleport:Connect(function(state)
        if state == Enum.TeleportState.InProgress then keluarOffline() end
    end))
end)

pcall(function()
    local nc = game:GetService("NetworkClient")
    table.insert(koneksi, nc.ChildRemoved:Connect(function() keluarOffline() end))
end)

task.spawn(function()
    pcall(function()
        local prompt = game:GetService("CoreGui"):WaitForChild("RobloxPromptGui", 10)
        local overlay = prompt and prompt:WaitForChild("promptOverlay", 10)
        if overlay then
            table.insert(koneksi, overlay.ChildAdded:Connect(function(c)
                if c.Name == "ErrorPrompt" then keluarOffline() end
            end))
        end
    end)
end)

-- ===== Popup zona latihan + deteksi buah di kebun sendiri =====
env.SMTahan, env.SMJalan, env.SMKebun = false, false, nil
;(function()
    local RADIUS = 25 -- jari-jari zona latihan (stud)

    local lapis = buat("ScreenGui", {Name = "SMutasiZona", ResetOnSpawn = false, DisplayOrder = 1001},
        gethui and gethui() or game:GetService("CoreGui"))
    local popup, nomor = nil, 0

    local function tutup()
        if popup then popup:Destroy() popup = nil end
        env.SMTahan = false
    end

    local function atur(nyala)
        cfg.latih = nyala
        gambar()
        simpan()
        perbaruiPesan()
        if not nyala then
            local hum, hrp = badan()
            if hum then hum:MoveTo(hrp.Position) end
        end
        toast(nyala and "💪 Auto training NYALA" or "🛑 Auto training MATI")
    end

    local function tanya(judulZ, masuk)
        tutup()
        nomor = nomor + 1
        -- sudah ON dan balik ke zona: tidak perlu popup
        if masuk and cfg.latih then return end
        local n = nomor
        env.SMTahan = true
        local hum, hrp = badan()
        if hum and env.SMJalan then hum:MoveTo(hrp.Position) end

        -- kecil di pojok kanan atas
        popup = buat("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 56),
            Size = UDim2.fromOffset(150, 66), BackgroundColor3 = GELAP, BackgroundTransparency = 0.15}, lapis)
        garis(popup, PUTIH, 1, 0.6)
        buat("TextLabel", {Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 0, 28),
            BackgroundTransparency = 1, TextWrapped = true, TextColor3 = PUTIH,
            Font = Enum.Font.GothamBold, TextSize = 10,
            Text = judulZ .. "\nAuto training: " .. (cfg.latih and "ON" or "OFF")}, popup)

        -- satu tombol saja, sesuai keadaan sekarang
        local nyala = not cfg.latih
        local b = buat("TextButton", {Position = UDim2.fromOffset(8, 36), Size = UDim2.new(1, -16, 0, 24),
            Text = nyala and "NYALAKAN" or "MATIKAN", Font = Enum.Font.GothamBlack, TextSize = 11,
            TextColor3 = PUTIH,
            BackgroundColor3 = nyala and Color3.fromRGB(40, 170, 80) or Color3.fromRGB(215, 55, 60)}, popup)
        b.Activated:Connect(function()
            tutup()
            atur(nyala)
        end)

        -- tidak dipilih 10 detik: popup ditutup, pengaturan tetap
        task.delay(10, function()
            if n == nomor then tutup() end
        end)
    end

    task.spawn(function()
        local diDalam = nil
        while aktif do
            task.wait(0.3)
            local t = tujuan()
            local _, hrp = badan()
            if t and hrp then
                local d = jarakDatar(hrp.Position, t)
                if diDalam == nil then
                    diDalam = d <= RADIUS
                elseif diDalam and d > RADIUS + 5 then
                    diDalam = false
                    tanya("🚪 KELUAR zona latihan")
                elseif not diDalam and d <= RADIUS then
                    diDalam = true
                    -- kalau bot sendiri yang berjalan masuk, tidak perlu bertanya
                    if not env.SMJalan then tanya("📍 MASUK zona latihan", true) end
                end
            else
                diDalam = nil -- mati / posisi belum diketahui
            end
        end
        lapis:Destroy()
    end)

    -- ----- Kebun sendiri: cari objek yang pemiliknya akun ini -----
    local namaKu, tampilKu = player.Name:lower(), player.DisplayName:lower()

    local function sayaKah(v)
        if v == player or v == player.UserId then return true end
        if type(v) ~= "string" then return false end
        v = v:lower()
        return v == namaKu or v == kunciAkun
    end

    local function kunciPemilik(k)
        k = k:lower()
        return k:find("owner") ~= nil or k:find("pemilik") ~= nil or k == "userid" or k == "plantedby"
    end

    -- papan nama di dunia: "nama", "@nama", "nama's plot", "kebun nama"
    local function papanNamaKu(o)
        if not o:IsA("TextLabel") or milikPemain(o) then return false end
        local g = o:FindFirstAncestorWhichIsA("LayerCollector")
        if not g or not (g:IsA("SurfaceGui") or g:IsA("BillboardGui")) then return false end
        local jalur = o:GetFullName():lower()
        if jalur:find("leaderboard") or jalur:find("rank") or jalur:find("top") then return false end
        local t = o.ContentText:lower():gsub("^%s*@?", ""):gsub("%s+$", "")
        for _, n in ipairs({namaKu, tampilKu}) do
            if t == n or t:sub(1, #n + 2) == n .. "'s" or t == "kebun " .. n then return true end
        end
        return false
    end

    -- naik sampai model plot (anak langsung dari Folder / workspace)
    local function akarPlot(o)
        local a = o
        while a.Parent and a.Parent ~= workspace and not a.Parent:IsA("Folder") do a = a.Parent end
        return a
    end

    local function cariKebun()
        local akar = {}
        for n, o in ipairs(workspace:GetDescendants()) do
            if n % 4000 == 0 then task.wait() end
            if not milikPemain(o) then
                for k, v in pairs(o:GetAttributes()) do
                    if kunciPemilik(k) and sayaKah(v) then akar[o] = true end
                end
                if o:IsA("ValueBase") and kunciPemilik(o.Name) and sayaKah(o.Value) then
                    akar[o.Parent] = true
                elseif papanNamaKu(o) then
                    akar[akarPlot(o)] = true
                end
            end
        end
        return akar
    end

    local function namaBuah(o)
        for _, k in ipairs({"FruitName", "Fruit", "FruitType", "PlantName", "SeedName", "Seed", "Plant", "Type"}) do
            local v = o:GetAttribute(k)
            if type(v) == "string" and v ~= "" then return v end
            local c = o:FindFirstChild(k)
            if c and c:IsA("StringValue") and c.Value ~= "" then return c.Value end
        end
        local c = o:FindFirstChildWhichIsA("Model")
        return c and c.Name or "Buah"
    end

    local function bacaData(o, hasil)
        for k, v in pairs(o:GetAttributes()) do
            if not kunciPemilik(k) then
                local m = dikenal[rapikan(k)]
                if v == true then cocok(k, hasil)
                elseif type(v) == "string" then cocok(v, hasil)
                elseif type(v) == "number" and m and v > 0 and (m ~= "Giant" or v >= GIANT_MIN) then
                    hasil[m] = true
                end
            end
        end
        if o:IsA("StringValue") and not kunciPemilik(o.Name) then
            cocok(o.Value, hasil)
        elseif o:IsA("BoolValue") and o.Value then
            cocok(o.Name, hasil)
        elseif o:IsA("TextLabel") and o.Visible then
            cocok(o.ContentText, hasil)
        end
        -- folder "Mutations" berisi anak bernama mutasi
        local induk = o.Parent and o.Parent.Name:lower() or ""
        if induk:find("mutation") or induk:find("mutasi") then cocok(o.Name, hasil) end
    end

    -- hanya objek PlantedFruit; teks papan "Garden" tidak dihitung sebagai buah
    local function cariBuah(akar)
        local unit = {}
        for a in pairs(akar) do
            if a.Parent then
                local isi = a:GetDescendants()
                table.insert(isi, a)
                for n, o in ipairs(isi) do
                    if n % 4000 == 0 then task.wait() end
                    if o.Name:lower():find("plantedfruit") and not o:IsA("Folder") then unit[o] = true end
                end
            end
        end
        return unit
    end

    local function bacaBuah(akar)
        local unit, buah = cariBuah(akar), {}
        for o in pairs(unit) do
            local hasil = {}
            bacaData(o, hasil)
            for _, d in ipairs(o:GetDescendants()) do bacaData(d, hasil) end
            buah[o] = hasil
        end
        -- label yang disimpan di PlayerGui tapi menempel ke buah
        for _, g in ipairs(player.PlayerGui:GetDescendants()) do
            if g:IsA("BillboardGui") and g.Enabled and g.Adornee then
                local a = g.Adornee
                while a and not unit[a] do a = a.Parent end
                if a then
                    for _, d in ipairs(g:GetDescendants()) do bacaData(d, buah[a]) end
                end
            end
        end
        return buah
    end

    task.spawn(function()
        local akar, cariLagi = {}, 0
        local tercatat = {}   -- tanda buah -> {jumlah yang sudah dicatat, sejak berkurang}
        local antre, kirimTerakhir, mulaiBaca = {}, 0, nil
        while aktif do
            local ok, err = pcall(function()
                if os.clock() >= cariLagi then
                    akar = cariKebun()
                    cariLagi = os.clock() + (next(akar) and 45 or 15)
                end
                if not next(akar) then env.SMKebun = "Kebun belum ditemukan" return end

                local jumlah, info, total = {}, {}, 0
                for o, hasil in pairs(bacaBuah(akar)) do
                    total = total + 1
                    local semua, dipilih = {}, false
                    for _, m in ipairs(MUTASI) do
                        if hasil[m] then
                            table.insert(semua, (EMOJI[m] or "•") .. " " .. m)
                            if cfg.pilih[m] then dipilih = true end
                        end
                    end
                    if #semua > 0 then
                        local tanda = namaBuah(o) .. ": " .. table.concat(semua, " + ")
                        jumlah[tanda] = (jumlah[tanda] or 0) + 1
                        info[tanda] = dipilih
                    end
                end
                if total == 0 then env.SMKebun = "PlantedFruit belum ditemukan" return end

                -- 20 detik pertama hanya mencatat (buah masih dimuat)
                mulaiBaca = mulaiBaca or os.clock()
                local diam = os.clock() - mulaiBaca < 20

                local daftar = {}
                for tanda, n in pairs(jumlah) do
                    table.insert(daftar, "• " .. tanda .. (n > 1 and (" ×" .. n) or ""))
                    local c = tercatat[tanda] or {n = 0}
                    tercatat[tanda] = c
                    if n > c.n then
                        if not diam and info[tanda] then antre[tanda] = (antre[tanda] or 0) + n - c.n end
                        c.n = n
                    end
                end
                -- catatan baru diturunkan kalau buah hilang lebih dari 2 menit (dipanen)
                for tanda, c in pairs(tercatat) do
                    local n = jumlah[tanda] or 0
                    if n >= c.n then
                        c.sejak = nil
                    else
                        c.sejak = c.sejak or os.clock()
                        if os.clock() - c.sejak > 120 then c.n, c.sejak = n, nil end
                    end
                end
                table.sort(daftar)
                env.SMKebun = #daftar > 0 and table.concat(daftar, "\n"):sub(1, 1000) or "Belum ada buah bermutasi"

                -- gabungkan jadi satu pesan, paling cepat tiap 30 detik
                if next(antre) and os.clock() - kirimTerakhir >= 30 and valid(cfg.webhook) then
                    local baris = {}
                    for tanda, n in pairs(antre) do
                        table.insert(baris, "• " .. tanda .. (n > 1 and (" ×" .. n) or ""))
                    end
                    table.sort(baris)
                    antre, kirimTerakhir = {}, os.clock()
                    toast("🌱 Mutasi baru di kebunmu!")
                    kirim(embed("🌱 Mutasi Baru di Kebunku",
                        "## Wilayah: " .. player.Name .. "\n" .. table.concat(baris, "\n"):sub(1, 3800),
                        WARNA.hijau, {}))
                    perbaruiPesan()
                end
            end)
            if not ok then warn("SMutasi kebun:", err) end
            task.wait(5)
        end
    end)

    -- ----- Tombol diagnosa: simpan struktur teks mutasi di dunia ke file -----
    local diag = buat("TextButton", {Position = UDim2.fromOffset(0, 220), Size = UDim2.fromOffset(270, 32),
        Text = "🔍 Diagnosa kebun", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = PUTIH,
        BackgroundColor3 = UNGU}, halSetelan)
    animasi(diag)
    diag.Activated:Connect(function()
        local baris = {"Akun: " .. player.Name}
        for _, o in ipairs(workspace:GetDescendants()) do
            if #baris > 400 then break end
            for k, v in pairs(o:GetAttributes()) do
                if kunciPemilik(k) then
                    table.insert(baris, "PEMILIK " .. o:GetFullName() .. " | " .. k .. "=" .. tostring(v))
                end
            end
            if o:IsA("TextLabel") and not milikPemain(o) then
                local h = {}
                cocok(o.ContentText, h)
                if next(h) or papanNamaKu(o) then
                    table.insert(baris, "TEKS " .. o:GetFullName() .. " | " .. o.ContentText)
                end
            end
        end
        local contoh = 0
        for o in pairs(cariBuah(cariKebun())) do
            contoh = contoh + 1
            if contoh > 8 then break end
            local isi = o:GetDescendants()
            table.insert(isi, 1, o)
            for i, d in ipairs(isi) do
                if i > 60 then break end
                local t = "BUAH " .. d:GetFullName() .. " [" .. d.ClassName .. "]"
                for k, v in pairs(d:GetAttributes()) do t = t .. " | " .. k .. "=" .. tostring(v) end
                if d:IsA("TextLabel") then t = t .. " | teks=" .. d.ContentText end
                if d:IsA("ValueBase") then t = t .. " | nilai=" .. tostring(d.Value) end
                table.insert(baris, t)
            end
        end
        local ok = pcall(writefile, "S_Kebun_Diagnosa.txt", table.concat(baris, "\n"))
        toast(ok and "Tersimpan: S_Kebun_Diagnosa.txt" or "Gagal menyimpan file")
    end)
end)()

end)()

-- ===== Timer "Pohon baru" dari pojok kanan bawah =====
task.spawn(function()
    local label, cariLagi = nil, 0
    local function baca(o)
        local t = o.ContentText:lower()
        if t:find("%d+:%d+:%d+") then return nil end
        local m, d = t:match("(%d+):(%d%d)")
        if not m then return nil end
        local total = tonumber(m) * 60 + tonumber(d)
        if total <= 300 then return total, t end
    end
    local function cari()
        local v = workspace.CurrentCamera.ViewportSize
        local cadangan = nil
        for _, o in ipairs(player.PlayerGui:GetDescendants()) do
            if o:IsA("TextLabel") and terlihat(o) then
                local total, t = baca(o)
                if total then
                    if t:find("pohon") or t:find("tree") then return o end
                    local p = o.AbsolutePosition + o.AbsoluteSize / 2
                    if p.X > v.X * 0.65 and p.Y > v.Y * 0.75 then cadangan = o end
                end
            end
        end
        return cadangan
    end
    while aktif do
        local ok, err = pcall(function()
            if not (label and label.Parent and terlihat(label) and baca(label)) and os.clock() >= cariLagi then
                label, cariLagi = cari(), os.clock() + 3
            end
            local total = label and label.Parent and baca(label)
            if not total then return end
            local lama = timerDetik and (timerDetik - (os.clock() - timerWaktu))
            timerDetik, timerWaktu = total, os.clock()
            if not lama then
                perbaruiPesan()
            elseif total > lama % 300 + 60 then
                if os.clock() - resetTerakhir > 20 then mulaiRonde() else perbaruiPesan() end
            end
        end)
        if not ok then warn("SMutasi timer:", err) end
        task.wait(1)
    end
end)

env.SMutasiStop = function()
    aktif = false
    simpan()
    for _, c in ipairs(koneksi) do c:Disconnect() end
    for _, daftar in pairs(sambungan) do
        for _, c in ipairs(daftar) do c:Disconnect() end
    end
    if splashGui then pcall(function() splashGui:Destroy() end) end
    gui:Destroy()
end
