-- S Mutasi Webhook (Delta) - UI ramai + splash loading + 1 pesan per akun + aktivitas + mutasi + diambil + online/offline + verifikasi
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

local lama = cfg.pilih
cfg.pilih = {}
for _, m in ipairs(MUTASI) do cfg.pilih[m] = lama[m] end

-- Hentikan instance lama kalau script dijalankan ulang
local env = getgenv and getgenv() or _G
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
local UNGU = Color3.fromRGB(125, 85, 255)
local PELANGI = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 120)),
    ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 190, 60)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(70, 255, 170)),
    ColorSequenceKeypoint.new(0.75, Color3.fromRGB(80, 160, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 80, 120)),
})

local PANEL_W, PANEL_H, ORB = 290, 384, 62
local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
local inset = GuiService:GetGuiInset()
local layarX, layarY = vp.X, vp.Y - inset.Y
local skalaDasar = math.clamp((layarY - 16) / PANEL_H, 0.7, 1)

local function jepit(x, y, w, h)
    return math.clamp(x, 0, math.max(0, layarX - w)), math.clamp(y, 0, math.max(0, layarY - h))
end

local function buat(kelas, props, parent)
    local o = Instance.new(kelas)
    for k, v in pairs(props) do o[k] = v end
    if o:IsA("GuiObject") then
        o.BorderSizePixel = 0
        Instance.new("UICorner", o).CornerRadius = UDim.new(0, 8)
    end
    o.Parent = parent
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
    c.CornerRadius = UDim.new(0.5, 0)
    c.Parent = r
    r.Parent = btn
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
            Position = UDim2.new(0.5, 0, 0, -60), Size = UDim2.fromOffset(300, 40),
            BackgroundColor3 = Color3.fromRGB(26, 22, 52), Text = teks, TextColor3 = PUTIH,
            Font = Enum.Font.GothamBold, TextSize = 14, ZIndex = 50}, gui)
        bulat(t)
        garis(t, warna or HIJAU, 2, 0.1)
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
gradBingkai.Parent = bingkai

local panel = buat("CanvasGroup", {Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4),
    BackgroundColor3 = PUTIH}, wadah)
sudut(panel, 18)
local gradPanel = gradasi(panel, Color3.fromRGB(58, 40, 128), Color3.fromRGB(14, 14, 32), 90)

-- Bintang-bintang melayang di belakang isi
local partikel = buat("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, panel)
local SIMBOL = {"✦", "✧", "·", "✨", "★"}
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
gradasi(header, Color3.fromRGB(110, 70, 220), Color3.fromRGB(40, 26, 96), 0)

local judul = buat("TextLabel", {Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -86, 0, 28),
    BackgroundTransparency = 1, Text = "✨ S MUTASI", TextColor3 = PUTIH, Font = Enum.Font.GothamBlack,
    TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left}, header)
local gradJudul = Instance.new("UIGradient")
gradJudul.Color = PELANGI
gradJudul.Parent = judul

local subJudul = buat("TextLabel", {Position = UDim2.fromOffset(12, 31), Size = UDim2.new(1, -86, 0, 16),
    BackgroundTransparency = 1, Text = "● memuat...", TextColor3 = Color3.fromRGB(120, 255, 170),
    Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left}, header)

-- Tombol minimize BESAR supaya gampang dipencet
local kecilkan = buat("TextButton", {Position = UDim2.new(1, -64, 0, 7), Size = UDim2.fromOffset(56, 38),
    Text = "—", Font = Enum.Font.GothamBlack, TextSize = 24, TextColor3 = PUTIH,
    BackgroundColor3 = PUTIH, ZIndex = 3}, header)
gradasi(kecilkan, Color3.fromRGB(255, 110, 130), Color3.fromRGB(200, 50, 90), 90)
garis(kecilkan, PUTIH, 1.5, 0.5)
animasi(kecilkan)

-- Footer status
local status = buat("TextLabel", {Position = UDim2.fromOffset(12, 356), Size = UDim2.new(1, -24, 0, 22),
    BackgroundTransparency = 1, Text = "Siap", TextColor3 = Color3.fromRGB(210, 205, 240),
    Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd}, panel)
status:GetPropertyChangedSignal("Text"):Connect(function()
    status.TextTransparency = 0.85
    tween(status, 0.4, {TextTransparency = 0})
end)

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

buat("TextLabel", {Position = UDim2.fromOffset(4, 220), Size = UDim2.fromOffset(262, 34),
    BackgroundTransparency = 1, TextWrapped = true, TextColor3 = Color3.fromRGB(170, 165, 200),
    Text = "💡 Tarik bagian judul untuk memindah panel.\nTekan tombol merah — untuk minimize jadi bola S.",
    Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top}, halSetelan)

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
        -- bola mengecil, panel meledak keluar
        tween(skLogo, 0.18, {Scale = 0}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.18, function()
            if v ~= versi then return end
            orbWrap.Visible = false
        end)
        -- jaga supaya panel tidak keluar layar
        local x, y = jepit(root.Position.X.Offset, root.Position.Y.Offset,
            PANEL_W * skalaDasar, PANEL_H * skalaDasar)
        tween(root, 0.3, {Position = UDim2.fromOffset(x, y)})
        cfg.x, cfg.y = x, y
        wadah.Visible = true
        skPanel.Scale = 0.35
        panel.GroupTransparency = 1
        bingkai.BackgroundTransparency = 1
        tween(skPanel, 0.55, {Scale = skalaDasar}, Enum.EasingStyle.Back)
        tween(panel, 0.35, {GroupTransparency = 0})
        tween(bingkai, 0.35, {BackgroundTransparency = 0})
        if tabAktif == 1 then munculChip() elseif tabAktif == 2 then animKartu() end
    else
        tween(skPanel, 0.25, {Scale = 0.05}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(panel, 0.22, {GroupTransparency = 1})
        tween(bingkai, 0.22, {BackgroundTransparency = 1})
        task.delay(0.27, function()
            if v ~= versi then return end
            wadah.Visible = false
            orbWrap.Visible = true
            skLogo.Scale = 0.2
            tween(skLogo, 0.6, {Scale = 1}, Enum.EasingStyle.Elastic)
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
        bingkai.BackgroundTransparency = 1
        tween(skPanel, 0.7, {Scale = skalaDasar}, Enum.EasingStyle.Back)
        tween(panel, 0.45, {GroupTransparency = 0})
        tween(bingkai, 0.45, {BackgroundTransparency = 0})
        if tabAktif == 1 then munculChip() else animKartu() end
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

        local bg = buat("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = PUTIH, Active = true}, sg)
        sudut(bg, 0)
        local gBg = gradasi(bg, Color3.fromRGB(46, 24, 110), Color3.fromRGB(8, 8, 22), 90)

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

        local cincinBesar = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10),
            Size = UDim2.fromOffset(130, 130), BackgroundTransparency = 1}, tengah)
        bulat(cincinBesar)
        local strokeA = Instance.new("UIStroke")
        strokeA.Thickness = 7
        strokeA.Color = PUTIH
        strokeA.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        strokeA.Parent = cincinBesar
        local gradA = Instance.new("UIGradient")
        gradA.Color = PELANGI
        gradA.Parent = strokeA

        local cincinKecil = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 75),
            Size = UDim2.fromOffset(100, 100), BackgroundTransparency = 1}, tengah)
        bulat(cincinKecil)
        local strokeB = Instance.new("UIStroke")
        strokeB.Thickness = 3
        strokeB.Color = PUTIH
        strokeB.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        strokeB.Parent = cincinKecil
        local gradB = Instance.new("UIGradient")
        gradB.Color = PELANGI
        gradB.Parent = strokeB

        local hurufS = buat("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 75),
            Size = UDim2.fromOffset(100, 100), BackgroundTransparency = 1, Text = "S",
            Font = Enum.Font.GothamBlack, TextSize = 70, TextColor3 = PUTIH}, tengah)
        local skS = Instance.new("UIScale")
        skS.Parent = hurufS
        local gradS = Instance.new("UIGradient")
        gradS.Color = PELANGI
        gradS.Parent = hurufS
        TS:Create(skS, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
            {Scale = 1.14}):Play()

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
            gradA.Rotation = (t * 220) % 360
            gradB.Rotation = (-t * 300) % 360
            gradS.Rotation = (t * 90) % 360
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
        tween(skTengah, 0.7, {Scale = 2.4}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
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
        "# ( NEBULA ) zona 7\n## -( " .. player.Name:upper() .. " )",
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
    if sudahOffline or not aktif then return end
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
    if fase == "siap" and pesanId then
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
local tombolSimpan, tombol = buatTombol(0, 110), buatTombol(116, 154)
tombolSimpan.Text = "📍 Simpan tempat"

local function badan()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hum and hrp and hum.Health > 0 then return hum, hrp end
end

-- posisi hanya berlaku di server tempat disimpan (lahan bisa beda tiap server)
local function tujuan()
    local t = cfg.tempatAkun[kunciAkun]
    if t and t.job == game.JobId then return Vector3.new(t.x, t.y, t.z) end
end

local function jarakDatar(a, b)
    return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function gambar()
    tombol.Text = "💪 Auto training: " .. (cfg.latih and "ON" or "OFF")
    tombol.BackgroundColor3 = cfg.latih and HIJAU or ABU
end
gambar()

tombolSimpan.Activated:Connect(function()
    local _, hrp = badan()
    if not hrp then return end
    local p = hrp.Position
    cfg.tempatAkun[kunciAkun] = {x = p.X, y = p.Y, z = p.Z, job = game.JobId}
    simpan()
    toast("📍 Tempat latihan disimpan")
end)
tombol.Activated:Connect(function()
    if not cfg.latih and not tujuan() then
        toast("Berdiri di tempat latihan lalu tekan Simpan tempat")
        return
    end
    cfg.latih = not cfg.latih
    gambar()
    simpan()
    if not cfg.latih then
        local hum, hrp = badan()
        if hum then hum:MoveTo(hrp.Position) end
    end
end)

local function masihJalan(t)
    local d = tujuan()
    return aktif and cfg.latih and d ~= nil and (d - t).Magnitude < 1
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
        local t = cfg.latih and tujuan()
        local _, hrp = badan()
        if t and hrp and jarakDatar(hrp.Position, t) > 4 then
            local ok, err = pcall(keTempat, t)
            if not ok then warn("SMutasi latih:", err) end
        end
        task.wait(0.5)
    end
end)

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

    -- gerak
    local pos = hrp.Position
    if posLama and (pos - posLama).Magnitude > 1.5 then terakhirGerak = os.clock() end
    posLama = pos
    local diamDetik = os.clock() - terakhirGerak
    local bergerak = diamDetik < 6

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

    if dekat and (aksi or cfg.tekan) then
        return "tebang", "🪓 Menebang " .. namaPohon .. zonaTeks
    end
    if aksi then
        return "aksi", "🔨 Beraksi" .. (namaAlat and (" (" .. namaAlat .. ")") or "") .. zonaTeks
    end
    if bergerak then
        return "jalan", "🚶 Berjalan" .. zonaTeks
    end
    if dekat and namaAlat then
        return "dekat", "🪓 Di dekat " .. namaPohon .. " (pegang " .. namaAlat .. ")" .. zonaTeks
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
                if hitung >= 2 then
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
        task.wait(4)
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
        local sisa = math.max(0, timerDetik - (os.clock() - timerWaktu))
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

end)()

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
