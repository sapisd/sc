-- S Mutasi Webhook (Delta) - UI ramai + splash loading + 1 pesan per akun + aktivitas + mutasi + diambil + online/offline + verifikasi
-- SFX dan gambar galaksi diambil dari repo ini
_G.SMGitHub = "https://raw.githubusercontent.com/sapisd/sc/main/"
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
local TINGGI_MIN = 5      -- pohon lebih pendek dari ini (stud) dianggap sudah dipotong
local JARAK_DEKAT = 30    -- jarak (stud) untuk peringatan pohon / buah bermutasi
local GALAKSI_SPLASH, GALAKSI_PANEL, GALAKSI_ORB = true, false, false -- efek galaksi (false = mati)
local MUTASI = {"Sugarplum","Shiny","Wet","Bloom","Electric","Chocolate","Gold","Toxic",
    "Candy Cane","Diamond","Rainbow","Volcanic","Dark Matter","Frozen","Void",
    "Astral","Nebula","Divine","Glitch","Jolly","Giant"}
local URUT = {}
for i, m in ipairs(MUTASI) do URUT[m] = i end
local EMOJI = {Sugarplum = "🍭", Glitch = "👾", Jolly = "🎄", Shiny = "✨", Wet = "💧", Bloom = "🌸", Electric = "⚡", Chocolate = "🍫",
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

cfg.buka = false -- mulai dari logo, menu dibuka kalau logo diketuk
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
gui.IgnoreGuiInset = true
pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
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

env.SMW, env.SMH = 390, 446 -- lebar & tinggi menu (field env, bukan local: batas 200)
local ORB = 56
local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
local inset = GuiService:GetGuiInset()
local layarX, layarY = vp.X, vp.Y - inset.Y
local skalaDasar = math.clamp(math.min((vp.Y - 36) / env.SMH, (vp.X - 36) / env.SMW), 0.5, 1.4)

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

-- SFX tebasan + gambar galaksi dari repo GitHub sendiri
task.spawn(function()
    local ambil = getcustomasset or getsynasset
    if not (ambil and writefile and isfile) then return end
    local url = tostring(_G.SMGitHub or "")
    if url:find("NAMAKAMU") then warn("SMutasi: alamat GitHub belum diganti, pakai suara lama") return end
    url = url:gsub("^https://github%.com/([^/]+/[^/]+)/[bt][lr][oe][be]/", "https://raw.githubusercontent.com/%1/")
    if url:sub(-1) ~= "/" then url = url .. "/" end
    for _, d in ipairs({{"tebas", "smutasi_tebas.ogg", "OggS"}, {"nebula", "smutasi_nebula.png", "\137PNG"}}) do
        local ok, err = pcall(function()
            if not isfile(d[2]) then
                local data = game:HttpGet(url .. d[2])
                assert(data:sub(1, 4) == d[3], "file tidak ditemukan di GitHub: " .. d[2])
                writefile(d[2], data)
            end
            env.SMSuara[d[1]] = ambil(d[2])
        end)
        if not ok then warn("SMutasi:", err) end
    end
end)

-- suara respawn (dari rekaman layar), disimpan sebagai base64
task.spawn(function()
    local ambil = getcustomasset or getsynasset
    if not (ambil and writefile and isfile) then return end
    local ok, err = pcall(function()
        local file = "SMSuara_respawn_v1.ogg"
        if not isfile(file) then
            local data = table.concat({
        "T2dnUwACAAAAAAAAAAC9b47YAAAAAMxTb7IBHgF2b3JiaXMAAAAAAQB9AAAAAAAAAPoAAAAAAAC4AU9nZ1MAAAAAAAAAAAAAvW+O2AEAAAD+kgeNDkD/////",
        "//////////8RA3ZvcmJpcw0AAABMYXZmNjAuMTYuMTAxAQAAAB8AAABlbmNvZGVyPUxhdmM2MC4zMS4xMDIgbGlidm9yYmlzAQV2b3JiaXMiQkNWAQBAAAAk",
        "cxgqRqVzFoQQGkJQGeMcQs5r7BlCTBGCHDJMW8slc5AhpKBCiFsogdCQVQAAQAAAh0F4FISKQQghhCU9WJKDJz0IIYSIOXgUhGlBCCGEEEIIIYQQQgghhEU5",
        "aJKDJ0EIHYTjMDgMg+U4+ByERTlYEIMnQegghA9CuJqDrDkIIYQkNUhQgwY56ByEwiwoioLEMLgWhAQ1KIyC5DDI1IMLQoiag0k1+BqEZ0F4FoRpQQghhCRB",
        "SJCDBkHIGIRGQViSgwY5uBSEy0GoGoQqOQgfhCA0ZBUAkAAAoKIoiqIoChAasgoAyAAAEEBRFMdxHMmRHMmxHAsIDVkFAAABAAgAAKBIiqRIjuRIkiRZkiVZ",
        "kiVZkuaJqizLsizLsizLMhAasgoASAAAUFEMRXEUBwgNWQUAZAAACKA4iqVYiqVoiueIjgiEhqwCAIAAAAQAABA0Q1M8R5REz1RV17Zt27Zt27Zt27Zt27Zt",
        "W5ZlGQgNWQUAQAAAENJpZqkGiDADGQZCQ1YBAAgAAIARijDEgNCQVQAAQAAAgBhKDqIJrTnfnOOgWQ6aSrE5HZxItXmSm4q5Oeecc87J5pwxzjnnnKKcWQya",
        "Ca0555zEoFkKmgmtOeecJ7F50JoqrTnnnHHO6WCcEcY555wmrXmQmo21OeecBa1pjppLsTnnnEi5eVKbS7U555xzzjnnnHPOOeec6sXpHJwTzjnnnKi9uZab",
        "0MU555xPxunenBDOOeecc84555xzzjnnnCA0ZBUAAAQAQBCGjWHcKQjS52ggRhFiGjLpQffoMAkag5xC6tHoaKSUOggllXFSSicIDVkFAAACAEAIIYUUUkgh",
        "hRRSSCGFFGKIIYYYcsopp6CCSiqpqKKMMssss8wyyyyzzDrsrLMOOwwxxBBDK63EUlNtNdZYa+4555qDtFZaa621UkoppZRSCkJDVgEAIAAABEIGGWSQUUgh",
        "hRRiiCmnnHIKKqiA0JBVAAAgAIAAAAAAT/Ic0REd0REd0REd0REd0fEczxElURIlURIt0zI101NFVXVl15Z1Wbd9W9iFXfd93fd93fh1YViWZVmWZVmWZVmW",
        "ZVmWZVmWIDRkFQAAAgAAIIQQQkghhRRSSCnGGHPMOegklBAIDVkFAAACAAgAAABwFEdxHMmRHEmyJEvSJM3SLE/zNE8TPVEURdM0VdEVXVE3bVE2ZdM1XVM2",
        "XVVWbVeWbVu2dduXZdv3fd/3fd/3fd/3fd/3fV0HQkNWAQASAAA6kiMpkiIpkuM4jiRJQGjIKgBABgBAAACK4iiO4ziSJEmSJWmSZ3mWqJma6ZmeKqpAaMgq",
        "AAAQAEAAAAAAAACKpniKqXiKqHiO6IiSaJmWqKmaK8qm7Lqu67qu67qu67qu67qu67qu67qu67qu67qu67qu67qu67quC4SGrAIAJAAAdCRHciRHUiRFUiRH",
        "coDQkFUAgAwAgAAAHMMxJEVyLMvSNE/zNE8TPdETPdNTRVd0gdCQVQAAIACAAAAAAAAADMmwFMvRHE0SJdVSLVVTLdVSRdVTVVVVVVVVVVVVVVVVVVVVVVVV",
        "VVVVVVVVVVVVVVVVVVVVTdM0TRMIDVkJAAABAMAchM4tqJBJCS2YiijEJOhSQQcp6M4wgqD3EjmDnMcUOUKQxpZJhJgGQkNWBABRAACAMcgxxBxyzlHqJEXO",
        "OSodpcY5R6mj1FFKsaYYM0oltlRr45yj1FHqKKUaS4sdpRRjirEAAIAABwCAAAuh0JAVAUAUAACBEFIKKYWUYs4p55BSyjHmHFKKOaecU845KJ2UyjkmnZMS",
        "KaWcY84p55yUzknlnJPSSSgAACDAAQAgwEIoNGRFABAnAOBwHM2TNE0UJU0TRU8UXdUTRdWVNM00NVFUVU0UTdVUVVkWTdWVJU0zTU0UVVMTRVUVVVOWTVWV",
        "Zc80bdlUVd0WVVW3ZVv2bVeWdd8zTdkWVdXWTVW1dVeWdd2Vbd2XNM00NVFUVU0UVddUVVs2VdW2NVF0XVFVZVlUVVl2Zde2VVfWdU0UXddTTdkVVVWWVdnV",
        "ZVWWdV90VV1XXdfXVVf2fdnWfV3WdWEYVdXWTdfVdVV2dV/Wbd+XdV1YJk0zTU0UXVUTRVU1VdW2TVWVbU0UXVdUVVkWTdWVVdn1ddV1bV0TRdcVVVWWRVWV",
        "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",
        "k3DTWxhmMUQx8zhcmguBydaopqZoKK1Qzwi3OkYAvihKqEPLVq3Bso2/6UlUeeofbE+fAb7cCRLC4CLFAUBnyWYsJRNi16A1H/qdIoR+ivbxRPu/Lg9PY9LS",
        "pSOUMlsXO4Uua77+ftqDsKYS3yLHrJ76EX+eXzbz6GocKqLwmGaMu4omO7z+TVi0xhW4mAkidQwaMkR0p4g6tjn07OfqikeRu+ojgiJhDk8LGQWzBWOLNWNs",
        "m2SuwpRpKsobngsMicxC7uBdJhdv8mMDzpXFaDmoloV4NUcqlvz9e5SUAMhIJCenIbEx7r6ykhVvSv5ezSYJxtWJ0gVjdpFkJH7nqbSC+sQvK/4MqDwj9+w5",
        "PZwTXD9MnNhzwhirSpIkSYyHvey1z3vvEX/xFiP6jn89jn+O73be/+1vVB/qsPNk9khz6rF3f3le3UyV4uqXNaqxYf0iGappSf7D6j/d3CrAGspmq8vq6vjq",
        "aUmB5+3Nent7e3t7i5inpqen9cX09PS0vi3J29vb29vbWwTUVp+enp7W52kJ7H35vL29vb29CVhMT09PT09PT0t4Il7f3t7e3t7eHOSLxfT09PT0tA5bvL29",
        "vb29vb1FWEhVmJ6enp6eXuiw3yKet7e31wiAWpg7pqen8wwansf5c1BuOgAAgAIAAAAAAADAHKoC",
            })
            local abjad = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
            local nilai, hasil, sisa, bit = {}, {}, 0, 0
            for i = 1, 64 do nilai[abjad:sub(i, i)] = i - 1 end
            for c in data:gmatch("[%w+/]") do
                sisa, bit = sisa * 64 + nilai[c], bit + 6
                if bit >= 8 then
                    bit = bit - 8
                    table.insert(hasil, string.char(sisa // 2 ^ bit))
                    sisa = sisa % 2 ^ bit
                end
            end
            writefile(file, table.concat(hasil))
        end
        env.SMSuara.respawn = ambil(file)
    end)
    if not ok then warn("SMutasi suara respawn:", err) end
end)

function env.SMSuara.putarRespawn()
    pcall(function()
        if not env.SMSuara.respawn then return end
        local snd = Instance.new("Sound")
        snd.SoundId, snd.Volume = env.SMSuara.respawn, env.SMSuara.volume
        snd.Parent = game:GetService("SoundService")
        snd.Ended:Connect(function() snd:Destroy() end)
        snd:Play()
    end)
end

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

-- Butiran putih jatuh di dalam sebuah kotak (tanpa transparan)
function env.SMSalju(induk, jumlah, z)
    local daftar = {}
    for i = 1, jumlah do
        local n = math.random(2, 4)
        local f = Instance.new("Frame")
        f.BorderSizePixel, f.BackgroundColor3, f.ZIndex = 0, Color3.new(1, 1, 1), z
        f.Size = UDim2.fromOffset(n, n)
        f.Parent = induk
        daftar[i] = {f = f, x = math.random(), y = math.random(), laju = 0.08 + math.random() * 0.18}
    end
    task.spawn(function()
        while aktif and induk.Parent do
            local t = os.clock()
            for _, k in ipairs(daftar) do
                k.f.Position = UDim2.fromScale(k.x, (k.y + t * k.laju) % 1.1 - 0.05)
            end
            task.wait(0.03)
        end
    end)
end

-- Notif kecil melayang di atas layar
local function toast(teks)
    if aktif and env.SMNotif then env.SMNotif(teks) end
end

;(function()
-- ===== Galaksi: cincin nebula berputar + lengan spiral + bintang berkelip =====
local GAL_BIRU = Color3.fromRGB(70, 130, 255)
local GAL_CYAN = Color3.fromRGB(130, 225, 255)
local GAL_PUTIH = Color3.fromRGB(228, 244, 255)
local GAL_UNGU = Color3.fromRGB(125, 85, 235)
local GAL_MERAH = Color3.fromRGB(150, 50, 90)
local POLA_LEBAR = {{0, 1}, {0.2, 0.15}, {0.42, 0.55}, {0.62, 0.08}, {0.82, 0.6}, {1, 1}}
local POLA_SEMPIT = {{0, 1}, {0.22, 1}, {0.3, 0.05}, {0.36, 1}, {0.62, 1}, {0.7, 0.1}, {0.74, 1}, {1, 1}}

local function urutanTransparan(pola, lemah)
    local k = {}
    for _, p in ipairs(pola) do
        table.insert(k, NumberSequenceKeypoint.new(p[1], lemah + (1 - lemah) * p[2]))
    end
    return NumberSequence.new(k)
end

-- induk  : tempat galaksi digambar
-- o      : diameter, pusat, cerah (0-1), ringan, lengan, titik, jari, bintang, meteor, masuk, berhenti
local function galaksi(induk, o)
    o = o or {}
    local D = o.diameter or 300
    local cerah = o.cerah or 1
    local ringan = o.ringan
    local berhenti = o.berhenti or function() return false end
    local function tr(t) return 1 - (1 - t) * cerah end

    -- bintang kecil berkelip di latar (di belakang galaksi)
    for _ = 1, (o.bintang or 0) do
        local u = math.random(1, 3)
        local b = buat("Frame", {Position = UDim2.fromScale(math.random(), math.random()),
            Size = UDim2.fromOffset(u, u),
            BackgroundColor3 = Color3.fromHSV(0.52 + math.random() * 0.2, math.random() * 0.35, 1),
            BackgroundTransparency = tr(math.random() * 0.4)}, induk)
        bulat(b)
        TS:Create(b, TweenInfo.new(0.8 + math.random() * 2, Enum.EasingStyle.Sine,
            Enum.EasingDirection.InOut, -1, true, math.random() * 2),
            {BackgroundTransparency = 0.95}):Play()
    end

    local akar = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5),
        Position = o.pusat or UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(D, D), BackgroundTransparency = 1}, induk)
    local skala = Instance.new("UIScale")
    skala.Scale = o.masuk and 0.05 or 1
    skala.Parent = akar

    local function lingkaran(ukuran)
        local f = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(ukuran, ukuran), BackgroundTransparency = 1}, akar)
        bulat(f)
        return f
    end

    local function putar(f, detik, arah, awal)
        awal = awal or 0
        f.Rotation = awal
        TS:Create(f, TweenInfo.new(detik, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
            {Rotation = awal + 360 * arah}):Play()
    end

    -- kabut nebula (awan warna lembut yang berputar)
    local function kabut(ukuran, w1, w2, detik, arah, dasar)
        local f = lingkaran(ukuran)
        f.BackgroundColor3 = PUTIH
        f.BackgroundTransparency = tr(dasar)
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new(w1, w2)
        g.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.35, 0),
            NumberSequenceKeypoint.new(0.65, 0.3),
            NumberSequenceKeypoint.new(1, 1),
        })
        g.Parent = f
        putar(f, detik, arah)
        return f
    end
    kabut(D * 1.18, GAL_BIRU, GAL_UNGU, 46, 1, 0.8)
    kabut(D * 0.98, GAL_CYAN, GAL_BIRU, 38, -1, 0.78)
    if not ringan then kabut(D * 0.8, GAL_UNGU, GAL_MERAH, 60, 1, 0.74) end

    -- lengan spiral dari titik-titik bintang
    local lengan = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(D * 1.8, D * 1.8), BackgroundTransparency = 1}, akar)
    local R = D * (o.jari or 0.9)
    local r0 = D * 0.24
    local nLengan = o.lengan or 3
    local nTitik = o.titik or 26
    for a = 0, nLengan - 1 do
        for i = 1, nTitik do
            local t = i / nTitik
            local r = r0 + (R - r0) * (t ^ 0.85)
            local th = t * 4.2 + a * (2 * math.pi / nLengan) + (math.random() - 0.5) * 0.4
            local u = math.max(1.5, 4.5 - 3 * t + math.random() * 1.2)
            local d = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, math.cos(th) * r, 0.5, math.sin(th) * r),
                Size = UDim2.fromOffset(u, u),
                BackgroundColor3 = GAL_PUTIH:Lerp(GAL_UNGU, t),
                BackgroundTransparency = tr(0.08 + 0.5 * t * math.random())}, lengan)
            bulat(d)
        end
    end
    -- debu bintang acak di antara lengan
    for _ = 1, math.floor(nLengan * nTitik * 0.6) do
        local th = math.random() * 2 * math.pi
        local r = r0 + (R - r0) * (math.random() ^ 1.4)
        local u = math.random(1, 2)
        local d = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, math.cos(th) * r, 0.5, math.sin(th) * r),
            Size = UDim2.fromOffset(u, u),
            BackgroundColor3 = GAL_CYAN:Lerp(GAL_UNGU, math.random()),
            BackgroundTransparency = tr(0.5 + math.random() * 0.35)}, lengan)
        bulat(d)
    end
    putar(lengan, 75, 1)

    -- cincin nebula berputar (busur terang yang berjalan mengelilingi lubang hitam)
    local function cincinNebula(ukuran, tebal, w1, w2, detik, arah, lemah, pola)
        local f = lingkaran(ukuran)
        local s = Instance.new("UIStroke")
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Thickness = tebal
        s.Color = PUTIH
        s.Transparency = 1 - cerah
        s.Parent = f
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new(w1, w2)
        g.Transparency = urutanTransparan(pola, lemah)
        g.Parent = s
        putar(f, detik, arah, math.random(0, 359))
        return f
    end
    cincinNebula(D * 1.00, 5, GAL_BIRU, GAL_UNGU, 38, 1, 0.35, POLA_LEBAR)
    cincinNebula(D * 0.92, 14, GAL_UNGU, GAL_BIRU, 52, -1, 0.82, POLA_LEBAR)
    cincinNebula(D * 0.84, 9, GAL_BIRU, GAL_CYAN, 30, 1, 0.55, POLA_LEBAR)
    cincinNebula(D * 0.76, 4, GAL_CYAN, GAL_PUTIH, 22, -1, 0.15, POLA_LEBAR)
    if not ringan then
        cincinNebula(D * 0.70, 2, GAL_PUTIH, GAL_CYAN, 16, 1, 0.0, POLA_SEMPIT)
        cincinNebula(D * 0.58, 8, GAL_BIRU, GAL_MERAH, 44, 1, 0.78, POLA_LEBAR)
        cincinNebula(D * 0.50, 3, GAL_CYAN, GAL_BIRU, 12, -1, 0.0, POLA_SEMPIT)
        cincinNebula(D * 0.44, 2, GAL_PUTIH, GAL_PUTIH, 9, 1, 0.2, POLA_SEMPIT)
    end

    -- sinar kilau yang berputar pelan
    if not ringan then
        for i = 1, 4 do
            local s = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(D * 1.6, 2), BackgroundColor3 = GAL_PUTIH,
                BackgroundTransparency = 0.78}, akar)
            local g = Instance.new("UIGradient")
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(1, 1),
            })
            g.Parent = s
            putar(s, 55 + i * 9, (i % 2 == 0) and -1 or 1, i * 45)
        end
    end

    -- lubang hitam di tengah: pinggirannya berdenyut
    local halo = lingkaran(D * 0.4)
    local sHalo = garis(halo, GAL_BIRU, 12, tr(0.65))
    TS:Create(sHalo, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {Transparency = tr(0.92)}):Play()
    local inti = lingkaran(D * 0.36)
    inti.BackgroundColor3 = Color3.fromRGB(1, 2, 8)
    inti.BackgroundTransparency = 0.02
    local sInti = garis(inti, GAL_CYAN, 3, tr(0.15))
    TS:Create(sInti, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {Thickness = 7}):Play()

    -- bintang jatuh
    if o.meteor then
        task.spawn(function()
            while true do
                task.wait(1.2 + math.random() * 2.5)
                if berhenti() then break end
                local ok = pcall(function()
                    local ukur = induk.AbsoluteSize
                    local W = ukur.X > 0 and ukur.X or 800
                    local H = ukur.Y > 0 and ukur.Y or 400
                    local sdt = math.rad(25)
                    local sx = math.random() * W * 0.6
                    local sy = math.random() * H * 0.45
                    local ex = sx + math.cos(sdt) * W * 0.55
                    local ey = sy + math.sin(sdt) * W * 0.55
                    local m = buat("Frame", {AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.fromOffset(sx, sy), Size = UDim2.fromOffset(90, 2), Rotation = 25,
                        BackgroundColor3 = GAL_PUTIH, BackgroundTransparency = 0, ZIndex = 0}, induk)
                    bulat(m)
                    local g = Instance.new("UIGradient")
                    g.Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(1, 0),
                    })
                    g.Parent = m
                    tween(m, 0.9, {Position = UDim2.fromOffset(ex, ey), BackgroundTransparency = 1},
                        Enum.EasingStyle.Quad)
                    task.delay(1, function() m:Destroy() end)
                end)
                if not ok then break end
            end
        end)
    end

    local h = {akar = akar, skala = skala}
    if o.masuk then
        tween(skala, o.masuk, {Scale = 1}, Enum.EasingStyle.Back)
    end
    function h.sedot(dur)
        tween(skala, dur, {Scale = 3.2}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    end
    return h
end

-- ===== Bola "S" (saat diminimize) =====
cfg.x, cfg.y = jepit(cfg.x, cfg.y,
    cfg.buka and env.SMW * skalaDasar or ORB, cfg.buka and env.SMH * skalaDasar or ORB)

local root = buat("Frame", {Position = UDim2.fromOffset(cfg.x, cfg.y),
    Size = UDim2.fromOffset(ORB, ORB), BackgroundTransparency = 1, Visible = false}, gui)

local orbWrap = buat("Frame", {Size = UDim2.fromOffset(ORB, ORB), BackgroundTransparency = 1,
    Visible = true}, root)

local skKotak = Instance.new("UIScale")
skKotak.Parent = orbWrap

local logo = buat("TextButton", {Size = UDim2.fromOffset(ORB, ORB), Text = "", AutoButtonColor = false,
    BackgroundColor3 = Color3.fromRGB(105, 195, 255)}, orbWrap)
sudut(logo, 11)
local gradLogo = Instance.new("UIGradient") -- tidak dipasang
garis(logo, Color3.fromRGB(0, 0, 0), 3).LineJoinMode = Enum.LineJoinMode.Round
local skLogo = animasi(logo, true)
env.SMSalju(logo, 16, 2)

-- bingkai dalam bergradasi hitam, seperti tombol Pertanian
do
    local dalam = buat("Frame", {Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8),
        BackgroundTransparency = 1, ZIndex = 4}, logo)
    local st = garis(dalam, Color3.new(0, 0, 0), 4)
    local g = Instance.new("UIGradient")
    g.Rotation = 90
    g.Transparency = NumberSequence.new(0.7, 0.3) -- atas tipis, bawah lebih gelap
    g.Parent = st
    -- ikuti bentuk sudut logo (kotak / bulat)
    local luar, dlm = logo:FindFirstChildOfClass("UICorner"), dalam:FindFirstChildOfClass("UICorner")
        or Instance.new("UICorner", dalam)
    if luar then
        local function samakan()
            local r = luar.CornerRadius
            dlm.CornerRadius = r.Scale > 0 and r or UDim.new(0, math.max(r.Offset - 4, 0))
        end
        table.insert(koneksi or {}, luar:GetPropertyChangedSignal("CornerRadius"):Connect(samakan))
        samakan()
    end
end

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
wadah = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(env.SMW, env.SMH), BackgroundTransparency = 1, Active = true,
    Visible = cfg.buka}, gui)
skPanel.Parent = wadah

local bingkai = buat("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = PUTIH}, wadah)
sudut(bingkai, 20)
local gradBingkai = Instance.new("UIGradient")
gradBingkai.Color = PELANGI
bingkai.BackgroundColor3 = Color3.fromRGB(179, 55, 62)
local garisBingkai = garis(bingkai, Color3.new(0, 0, 0), 5)
garisBingkai.LineJoinMode = Enum.LineJoinMode.Round

local panel = buat("Frame", {Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8),
    BackgroundColor3 = PUTIH}, wadah)
sudut(panel, 16)
local gradPanel = gradasi(panel, Color3.fromRGB(235, 121, 128), Color3.fromRGB(216, 84, 92), 90)

-- Bintang-bintang melayang di belakang isi
local partikel = buat("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    ClipsDescendants = true}, panel)

-- Latar biru bergradasi pixel
;(function()
    local KOL, BAR = 20, 30
    local warna = {Color3.fromRGB(235, 144, 150), Color3.fromRGB(230, 121, 127), Color3.fromRGB(223, 100, 108),
        Color3.fromRGB(212, 83, 91), Color3.fromRGB(197, 69, 76), Color3.fromRGB(179, 55, 62)}
    local latar = Instance.new("Frame")
    latar.BackgroundTransparency, latar.Size, latar.ZIndex = 1, UDim2.fromScale(1, 1), -1
    for y = 0, BAR - 1 do
        for x = 0, KOL - 1 do
            -- kotak paling pojok dilewati supaya sudut tetap bulat
            if not ((x == 0 or x == KOL - 1) and (y == 0 or y == BAR - 1)) then
                local t = y / (BAR - 1) * (#warna - 1)
                local i = math.floor(t)
                -- pola selang-seling di perbatasan warna
                local ambang = ({0.2, 0.6, 0.8, 0.4})[(x % 2) + (y % 2) * 2 + 1]
                if t - i > ambang then i = i + 1 end
                local f = Instance.new("Frame")
                f.BorderSizePixel, f.BackgroundColor3 = 0, warna[math.min(i + 1, #warna)]
                f.Position = UDim2.fromScale(x / KOL, y / BAR)
                f.Size = UDim2.new(1 / KOL, 1, 1 / BAR, 1)
                if x == KOL - 1 then f.Size = UDim2.new(1 / KOL, 0, f.Size.Y.Scale, f.Size.Y.Offset) end
                if y == BAR - 1 then f.Size = UDim2.new(f.Size.X.Scale, f.Size.X.Offset, 1 / BAR, 0) end
                f.Parent = latar
            end
        end
    end
    latar:Destroy() -- latar halus, tanpa kotak pixel
end)()
if false then
    local okG, errG = pcall(galaksi, partikel, {diameter = 300, pusat = UDim2.fromScale(0.5, 0.56),
        ringan = true, lengan = 3, titik = 12, cerah = 0.42})
    if not okG then warn("SMutasi galaksi panel:", errG) end
end
local SIMBOL = {"■", "▪"}


-- Header (menu terkunci di tengah)
local header = buat("Frame", {Position = UDim2.fromOffset(96, 0), Size = UDim2.new(1, -96, 0, 52), BackgroundColor3 = PUTIH, Active = true}, panel)
gradasi(header, Color3.fromRGB(207, 71, 79), Color3.fromRGB(170, 52, 59), 0)
sudut(header, 16)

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
    Text = "X", Font = Enum.Font.GothamBlack, TextSize = 20, TextColor3 = PUTIH,
    BackgroundColor3 = PUTIH, ZIndex = 3}, header)
gradasi(kecilkan, Color3.fromRGB(255, 110, 130), Color3.fromRGB(200, 50, 90), 90)
garis(kecilkan, PUTIH, 1.5, 0.5)
animasi(kecilkan)

-- Footer status
local status = buat("TextLabel", {Position = UDim2.fromOffset(106, 320), Size = UDim2.new(1, -116, 0, 22),
    BackgroundTransparency = 1, Text = "Siap", TextColor3 = Color3.fromRGB(221, 194, 196),
    Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd}, panel)
status:GetPropertyChangedSignal("Text"):Connect(function()
    status.TextTransparency = 0.85
    tween(status, 0.4, {TextTransparency = 0})
end)

-- Profil pemain di pojok kanan bawah: foto, nama, username
do
    local kartu = buat("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -6),
        Size = UDim2.fromOffset(110, 86), BackgroundColor3 = Color3.fromRGB(133, 41, 46)}, panel)
    garis(kartu, PUTIH, 1, 0.75)
    local foto = buat("ImageLabel", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4),
        Size = UDim2.fromOffset(48, 48), BackgroundColor3 = ABU,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"}, kartu)
    bulat(foto)
    garis(foto, Color3.fromRGB(235, 148, 153), 2, 0.1)
    buat("TextLabel", {Position = UDim2.fromOffset(4, 54), Size = UDim2.new(1, -8, 0, 15),
        BackgroundTransparency = 1, Text = player.DisplayName, TextColor3 = PUTIH,
        Font = Enum.Font.GothamBold, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd}, kartu)
    buat("TextLabel", {Position = UDim2.fromOffset(4, 69), Size = UDim2.new(1, -8, 0, 13),
        BackgroundTransparency = 1, Text = "@" .. player.Name, TextColor3 = Color3.fromRGB(184, 158, 159),
        Font = Enum.Font.Gotham, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd}, kartu)
end

-- Kolom bawah abu-abu + info sesi di sebelah profil
do
    local kolom = buat("Frame", {Position = UDim2.new(0, 4, 0, 352), Size = UDim2.new(1, -8, 1, -354),
        BackgroundColor3 = Color3.fromRGB(170, 52, 59), ZIndex = 0}, panel)
    sudut(kolom, 12)
    garis(kolom, PUTIH, 1, 0.8)

    local function baris(y)
        return buat("TextLabel", {Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -138, 0, 17),
            BackgroundTransparency = 1, Text = "", TextColor3 = PUTIH, Font = Enum.Font.GothamBold,
            TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left}, panel)
    end
    local lamaMain, fpsPing, jam = baris(375), baris(391), baris(407)
    local tanda = baris(424)
    tanda.Text, tanda.TextColor3 = "🎵 tt:@sapishaja1", Color3.fromRGB(235, 155, 160)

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
local tabBar = buat("Frame", {Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(88, 336),
    BackgroundColor3 = Color3.fromRGB(133, 41, 46)}, panel)
sudut(tabBar, 10)
local pilTab = buat("Frame", {Position = UDim2.fromOffset(2, 50), Size = UDim2.fromOffset(84, 34),
    BackgroundColor3 = PUTIH}, tabBar)
sudut(pilTab, 8)
local tabBtn = {}
for i, nama in ipairs({"🧬 Mutasi", "📊 Live", "⚙️ Setelan"}) do
    local b = buat("TextButton", {Position = UDim2.fromOffset(0, 50 + (i - 1) * 40), Size = UDim2.fromOffset(88, 34),
        BackgroundTransparency = 1, Text = nama, Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = Color3.fromRGB(184, 158, 159)}, tabBar)
    tabBtn[i] = b
    b.Activated:Connect(function() pilihTab(i) end)
end

buat("TextLabel", {Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(88, 30), BackgroundTransparency = 1,
    Text = "◆ S Studio", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = PUTIH}, tabBar)
-- Halaman
local halaman = buat("Frame", {Position = UDim2.fromOffset(106, 58), Size = UDim2.fromOffset(270, 254),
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
        BackgroundColor3 = Color3.fromRGB(166, 56, 63)}, daftarChip)
    gradasi(b, PUTIH, REDUP, 90)
    local sb = garis(b, Color3.fromRGB(68, 21, 24), 1.2, 0.3)
    local sk = animasi(b)
    table.insert(chipSk, sk)
    local function gambar(anim)
        local on = cfg.pilih[nama]
        b.Text = (on and "✓ " or "") .. (EMOJI[nama] or "•") .. " " .. nama
        local warna = on and Color3.fromRGB(46, 190, 110) or Color3.fromRGB(166, 56, 63)
        local wStroke = on and Color3.fromRGB(150, 255, 200) or Color3.fromRGB(68, 21, 24)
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
-- "Kosong" harus diketuk dua kali supaya tidak terhapus karena kepencet
do
    local siap = 0
    tombolKosong.Activated:Connect(function()
        if os.clock() < siap then
            siap = 0
            tombolKosong.Text = "Kosong"
            setSemua(false)
            return
        end
        local batas = os.clock() + 2.5
        siap = batas
        tombolKosong.Text = "Yakin?"
        task.delay(2.5, function()
            if siap == batas then tombolKosong.Text = "Kosong" end
        end)
    end)
end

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
            BackgroundColor3 = Color3.fromRGB(37, 19, 20)}, f)
        sudut(bg, 3)
        isi = buat("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = PUTIH}, bg)
        sudut(isi, 3)
        gradasi(isi, Color3.fromRGB(120, 255, 190), Color3.fromRGB(235, 186, 189), 0)
    end
    return {frame = f, sk = sk, nilai = nilai, sub = sub, isi = isi}
end

local kStatus = buatKartu(0, 0, "STATUS", Color3.fromRGB(40, 150, 90), Color3.fromRGB(64, 27, 29), false)
local kAkt = buatKartu(1, 0, "AKTIVITAS", Color3.fromRGB(212, 98, 105), Color3.fromRGB(110, 43, 47), false)
local kPohon = buatKartu(0, 1, "POHON", Color3.fromRGB(230, 140, 40), Color3.fromRGB(120, 60, 20), true)
local kMutasi = buatKartu(1, 1, "MUTASI", Color3.fromRGB(225, 70, 120), Color3.fromRGB(110, 25, 70), false)
local kTimer = buatKartu(0, 2, "POHON BARU", Color3.fromRGB(212, 76, 84), Color3.fromRGB(110, 35, 39), false)
local kPemain = buatKartu(1, 2, "PEMAIN", Color3.fromRGB(166, 60, 66), Color3.fromRGB(83, 26, 30), false)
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
    BackgroundColor3 = Color3.fromRGB(133, 41, 46), TextColor3 = PUTIH,
    PlaceholderColor3 = Color3.fromRGB(166, 139, 141), Font = Enum.Font.Gotham, TextSize = 11,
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
        local target = UDim2.fromOffset((i - n) * 280, 0)
        if cepat then
            h.Position = target
        else
            tween(h, 0.4, {Position = target}, Enum.EasingStyle.Quint)
        end
    end
    local pos = UDim2.fromOffset(2, 50 + (n - 1) * 40)
    if cepat then
        pilTab.Position = pos
    else
        tween(pilTab, 0.4, {Position = pos}, Enum.EasingStyle.Back)
    end
    for i, b in ipairs(tabBtn) do
        tween(b, 0.2, {TextColor3 = i == n and Color3.fromRGB(95, 35, 35) or Color3.fromRGB(184, 158, 159)})
    end
    if not cepat then
        if n == 1 then munculChip() elseif n == 2 then animKartu() end
    end
end
pilihTab(2, true)
env.SMAnimKartu = animKartu

-- ===== Tombol menu terkunci di samping Pertanian =====
;(function()
    local function letak()
        local layar = gui.AbsoluteSize
        local pusat = {}
        for _, o in ipairs(player.PlayerGui:GetDescendants()) do
            if (o:IsA("TextLabel") or o:IsA("TextButton")) and (o.Text == "Pertanian" or o.Text == "Pangkalan")
                and o.AbsoluteSize.X > 2 then
                local c = o.AbsolutePosition - gui.AbsolutePosition + o.AbsoluteSize / 2
                if c.Y > 0 and c.Y < layar.Y * 0.3 then pusat[o.Text] = c end
            end
        end
        local a, b = pusat.Pangkalan, pusat.Pertanian
        if a and b and b.X - a.X >= 40 then
            local jarak = b.X - a.X
            local sisi = jarak * 0.36
            return layar.X / 2 + jarak + 9, b.Y - sisi / 2, sisi
        end
    end
    local function pasang(x, y, sisi)
        root.Position = UDim2.fromOffset(x, y)
        skKotak.Scale = sisi / ORB
    end
    task.spawn(function()
        local ketemu = false
        while aktif do
            local ok, x, y, sisi = pcall(letak)
            if ok and x then
                ketemu = true
                pasang(x, y, sisi)
            elseif not ketemu then -- perkiraan sebelum tombol game terbaca
                local v = gui.AbsoluteSize
                pasang(v.X * 0.646, v.Y * 0.028, v.Y * 0.113)
            end
            task.wait(0.5)
        end
    end)
end)()

-- ===== Kartu kaca (vid 4) =====
;(function()
    gradPanel.Color = ColorSequence.new(Color3.fromRGB(150, 112, 102), Color3.fromRGB(196, 108, 98))
    bingkai.BackgroundColor3 = Color3.fromRGB(120, 85, 80)
    garisBingkai.Color, garisBingkai.Thickness = Color3.fromRGB(235, 205, 195), 1.5
    header.BackgroundTransparency = 1
    local gh = header:FindFirstChildOfClass("UIGradient")
    if gh then gh:Destroy() end
    local function kaca(o, t)
        o.BackgroundColor3, o.BackgroundTransparency = Color3.new(1, 1, 1), t
        local gr = o:FindFirstChildOfClass("UIGradient")
        if gr then gr:Destroy() end
    end
    kaca(tabBar, 0.86)
    pilTab.BackgroundTransparency = 0.05
    for _, o in ipairs(panel:GetChildren()) do
        if o:IsA("Frame") and o.Position.Y.Offset == 352 then kaca(o, 0.84) end
    end
    -- kartu dashboard jadi kaca
    for _, o in ipairs(halLive:GetDescendants()) do
        if o:IsA("Frame") and o.Size.Y.Offset > 40 and o.BackgroundTransparency < 0.2 then
            o.BackgroundTransparency = 0.25
            local g = Instance.new("UIStroke")
            g.Color, g.Transparency, g.Parent = Color3.new(1, 1, 1), 0.55, o
        end
    end
end)()

-- ===== Buka / tutup menu: bertahap seperti tombol Auto Training =====
local versi = 0
local function bukaPanel(buka)
    -- delay anti-spam: ketukan diabaikan sampai animasi selesai
    if os.clock() < (env.SMKunci or 0) then return end
    env.SMKunci = os.clock() + (buka and 2.2 or 1.6)
    versi = versi + 1
    local v = versi
    cfg.buka = buka
    simpan()
    if env.SMBereskan then env.SMBereskan() end -- hentikan animasi sebelumnya

    local Q, K, B = Enum.EasingStyle.Quad, Enum.EasingStyle.Back, Enum.EasingStyle.Bounce
    local MASUK = Enum.EasingDirection.In
    local W, H = env.SMW * skalaDasar, env.SMH * skalaDasar
    local BULAT = 90 * skalaDasar

    -- isi menu yang dimunculkan satu per satu (latar penuh dan salju tidak ikut)
    local isi = {}
    for _, o in ipairs(panel:GetChildren()) do
        if o:IsA("GuiObject") and o.Visible and o.Size ~= UDim2.fromScale(1, 1) then
            table.insert(isi, {o = o, pos = o.Position})
        end
    end
    table.sort(isi, function(a, b) return a.pos.Y.Offset < b.pos.Y.Offset end)

    -- kulit animasi: lingkaran hitam, latar biru, sapi
    local kulit = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(0, 0), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 30}, gui)
    local sudutK = kulit:FindFirstChildOfClass("UICorner")
    garis(kulit, Color3.new(0, 0, 0), 5)
    local latar = buat("Frame", {Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 0),
        BackgroundColor3 = PUTIH, Visible = false, ZIndex = 31}, kulit)
    sudut(latar, 16)
    local g = Instance.new("UIGradient")
    g.Color, g.Rotation, g.Parent = gradPanel.Color, 90, latar
    local penuh = UDim2.new(1, -8, 1, -8)
    -- logo sapi menempel di latar, jadi geraknya selalu bareng
    latar.ClipsDescendants = true
    local sapi = env.SMGambar(env.SMSapi, latar, 4 * skalaDasar, 33)
    sapi.Position = UDim2.new(0.5, 0, 1, -(H / 2 - 4))

    env.SMBereskan = function()
        env.SMBereskan = nil
        kulit:Destroy()
        for _, k in ipairs(isi) do
            k.o.Position, k.o.Visible = k.pos, true
        end
    end

    -- tunggu; false kalau tombol sudah ditekan lagi
    local function jeda(t)
        task.wait(t)
        return v == versi and aktif
    end

    kulit:Destroy()
    env.SMKunci = os.clock() + (buka and 0.9 or 0.4)
    logo.Visible = not buka -- logo sapi tidak menimpa menu

    local function keluarHalus(x) x = math.clamp(x, 0, 1); return 1 - (1 - x) ^ 4 end
    local fx = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, ZIndex = 60}, gui)
    local function el(p)
        p.BorderSizePixel, p.AnchorPoint = 0, Vector2.new(0.5, 0.5)
        return buat("Frame", p, fx)
    end
    local function selesai()
        env.SMBereskan = nil
        fx:Destroy()
        for _, k in ipairs(isi) do k.o.Position, k.o.Visible = k.pos, true end
        skPanel.Scale = skalaDasar
        wadah.Visible = cfg.buka and root.Visible
    end
    env.SMBereskan = selesai

    local MERAH, PUTIHH = Color3.fromRGB(235, 40, 85), Color3.fromRGB(255, 240, 230)
    local jari, tebas = {}, nil
    tebas = el({Size = UDim2.fromOffset(0, 4), Rotation = -24, BackgroundColor3 = PUTIHH, ZIndex = 63})
    if buka then
        badgeN = 0
        badge.Visible = false
        wadah.Position, skPanel.Scale = UDim2.fromScale(0.5, 0.5), skalaDasar * 0.9
        wadah.Visible = root.Visible
        for i = 1, 30 do
            local sd = i / 30 * math.pi * 2 + math.random() * 0.2
            jari[i] = {a = sd, l = 40 + math.random() * 110, o = el({Rotation = math.deg(sd), BackgroundColor3 = PUTIHH, ZIndex = 62})}
        end
    end

    task.spawn(function()
        local t0, lama = os.clock(), buka and 0.75 or 0.28
        repeat
            if v ~= versi or not aktif then return end
            local t = os.clock() - t0
            if buka then
                local e = keluarHalus(t / 0.6)
                skPanel.Scale = skalaDasar * (0.9 + 0.1 * e)
                for _, j in ipairs(jari) do
                    local jauh = H * 0.15 + e * W * 0.62
                    local pj = j.l * math.sin(math.pi * math.clamp(t / 0.6, 0, 1))
                    j.o.Position = UDim2.fromOffset(math.cos(j.a) * jauh, math.sin(j.a) * jauh)
                    j.o.Size = UDim2.fromOffset(pj, 1 + 3 * (1 - e))
                    j.o.BackgroundColor3 = PUTIHH:Lerp(MERAH, e)
                    j.o.BackgroundTransparency = math.clamp((t - 0.2) / 0.4, 0, 1)
                end
                tebas.Size = UDim2.fromOffset(W * 1.5 * keluarHalus(t / 0.25), 4 * (1 - math.clamp((t - 0.2) / 0.35, 0, 1)))
                for i, k in ipairs(isi) do
                    local u = keluarHalus((t - 0.08 - i * 0.018) / 0.4)
                    k.o.Visible = t >= 0.08 + i * 0.018
                    k.o.Position = k.pos + UDim2.fromOffset(0, math.floor(18 * (1 - u) + 0.5))
                end
            else
                local u = math.clamp(t / lama, 0, 1)
                skPanel.Scale = skalaDasar * (1 - 0.18 * u * u)
                tebas.Size = UDim2.fromOffset(W * 1.3 * keluarHalus(u * 1.6), 5 * (1 - u))
            end
            RunService.RenderStepped:Wait()
        until os.clock() - t0 >= lama
        selesai()
        if buka and env.SMAnimKartu then env.SMAnimKartu() end
    end)
end

logo.Activated:Connect(function() bukaPanel(not cfg.buka) end)
kecilkan.Activated:Connect(function() bukaPanel(false) end)

-- Ganti tema: warna biru menu diubah ke warna tema
do
    local TEMA = { -- {nama, hue (nil = asli), pengali saturasi, pengali terang}
        {"Biru"}, {"Galaksi", 0.74, 1, 0.8}, {"Sakura", 0.92, 0.7, 1.05},
        {"Hutan", 0.37, 0.9, 0.75}, {"Lava", 0.01, 1, 0.85}, {"Malam", 0.65, 0.8, 0.42},
    }
    local tema = TEMA[1]
    local asli, pasang, dipantau = {}, {}, setmetatable({}, {__mode = "k"})
    local function ubah(c)
        if not tema[2] then return c end
        local _, sat, v = c:ToHSV()
        if sat < 0.15 then return c end -- putih, hitam, abu-abu dibiarkan
        -- warna terang selain biru = penanda aktif / dipilih, jangan ikut tema
        local h = c:ToHSV()
        if v >= 0.5 and not (h > 0.5 and h < 0.68) then return c end
        return Color3.fromHSV(tema[2], math.min(1, sat * tema[3]), math.min(1, v * tema[4]))
    end
    local function ubahDeret(deret)
        local titik = {}
        for _, k in ipairs(deret.Keypoints) do
            table.insert(titik, ColorSequenceKeypoint.new(k.Time, ubah(k.Value)))
        end
        return ColorSequence.new(titik)
    end
    local function sama(x, y)
        if typeof(x) == "Color3" then
            return math.abs(x.R - y.R) + math.abs(x.G - y.G) + math.abs(x.B - y.B) < 0.012
        end
        if #x.Keypoints ~= #y.Keypoints then return false end
        for i, k in ipairs(x.Keypoints) do
            if not sama(k.Value, y.Keypoints[i].Value) then return false end
        end
        return true
    end
    local function pantau(o)
        if dipantau[o] then return end
        local sifat, olah
        if o:IsA("GuiObject") then
            sifat, olah = "BackgroundColor3", ubah
        elseif o:IsA("UIGradient") and #o.Color.Keypoints <= 3 and not o.Parent:IsA("TextLabel") then
            sifat, olah = "Color", ubahDeret -- gradasi pelangi (banyak warna) tidak diubah
        else
            return
        end
        dipantau[o] = true
        local warnaAsli, terpasang = o[sifat], o[sifat]
        local function terapkan()
            -- kalau skrip mengganti warnanya (mis. dipilih / tidak), itu jadi warna asli baru
            if not sama(o[sifat], terpasang) then warnaAsli = o[sifat] end
            terpasang = olah(warnaAsli)
            if not sama(o[sifat], terpasang) then o[sifat] = terpasang end
        end
        table.insert(pasang, {o = o, f = terapkan})
        table.insert(koneksi, o:GetPropertyChangedSignal(sifat):Connect(function()
            if not sama(o[sifat], terpasang) then terapkan() end
        end))
        terapkan()
    end
    local function pakai(i)
        tema = TEMA[i] or TEMA[1]
        pantau(logo)
        for _, o in ipairs(wadah:GetDescendants()) do pantau(o) end
        for n = #pasang, 1, -1 do
            if pasang[n].o.Parent then pasang[n].f() else table.remove(pasang, n) end
        end
    end
    table.insert(koneksi, wadah.DescendantAdded:Connect(function(o) task.defer(pantau, o) end))

    local tb = buat("TextButton", {Position = UDim2.fromOffset(126, 398), Size = UDim2.fromOffset(32, 32),
        Text = "🎨", TextSize = 16, Font = Enum.Font.GothamBlack, TextColor3 = PUTIH,
        BackgroundColor3 = Color3.fromRGB(60, 60, 75), ZIndex = 3}, panel)
    animasi(tb)
    tb.Activated:Connect(function()
        cfg.tema = (cfg.tema or 1) % #TEMA + 1
        pakai(cfg.tema)
        simpan()
        tb.Text = TEMA[cfg.tema][1]
        tb.TextSize = 9
        task.delay(1.2, function() tb.Text, tb.TextSize = "🎨", 16 end)
    end)
    task.defer(function() pakai(cfg.tema or 1) end)
end

-- Lebarkan area potong daftar gulir 4px supaya garis tepi tombol utuh (isi tidak bergeser)
task.defer(function()
    for _, f in ipairs(wadah:GetDescendants()) do
        if f:IsA("ScrollingFrame") and not f:FindFirstChildOfClass("UIPadding") then
            local pad = Instance.new("UIPadding")
            local e = UDim.new(0, 4)
            pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = e, e, e, e
            pad.Parent = f
            f.Position = f.Position - UDim2.fromOffset(4, 4)
            f.Size = f.Size + UDim2.fromOffset(8, 8)
        end
    end
end)

-- Garis hitam halus di semua tombol dalam menu
do
    local function beriGaris(o)
        if not o:IsA("GuiButton") or o.BackgroundTransparency >= 0.9 then return end
        local st
        for _, c in ipairs(o:GetChildren()) do
            if c:IsA("UIStroke") and c.ApplyStrokeMode == Enum.ApplyStrokeMode.Border then st = c end
        end
        st = st or garis(o, Color3.new(0, 0, 0), 2)
        st.Color, st.Thickness, st.Transparency = Color3.new(0, 0, 0), 2, 0
        st.LineJoinMode = Enum.LineJoinMode.Round
    end
    table.insert(koneksi, wadah.DescendantAdded:Connect(function(o) task.defer(beriGaris, o) end))
    task.defer(function()
        for _, o in ipairs(wadah:GetDescendants()) do beriGaris(o) end
    end)
end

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

-- ===== Watermark transparan + tepi air seperti kolam =====
function env.SMWM()
    local sg = Instance.new("ScreenGui")
    sg.Name, sg.IgnoreGuiInset, sg.DisplayOrder, sg.ResetOnSpawn = "SMutasiWM", true, 990, false
    pcall(function() sg.ScreenInsets = Enum.ScreenInsets.None end)
    sg.Parent = gethui and gethui() or game:GetService("CoreGui")
    local AIR = Color3.fromRGB(90, 200, 255)
    local function kotak(props)
        local f = Instance.new("Frame")
        f.BorderSizePixel, f.BackgroundColor3, f.BackgroundTransparency = 0, AIR, 1
        for k, x in pairs(props) do f[k] = x end
        f.Parent = sg
        return f
    end
    -- salju pixel tipis di sekeliling layar
    local salju = {}
    for i = 1, 46 do
        local n = math.random(1, 3) * 2
        local x = math.random() * 0.2
        if i % 2 == 0 then x = 1 - x end
        if i % 7 == 0 then x = math.random() end
        local f = kotak({Size = UDim2.fromOffset(n, n), BackgroundColor3 = PUTIH,
            BackgroundTransparency = 0.15 + math.random() * 0.4})
        salju[i] = {f = f, x = x, y = math.random(), laju = 0.04 + n * 0.012 + math.random() * 0.03, fase = math.random() * 6}
    end
    task.spawn(function()
        while aktif do
            local t = os.clock()
            local v = workspace.CurrentCamera.ViewportSize
            for _, k in ipairs(salju) do
                local y = (k.y + t * k.laju) % 1.05 - 0.02
                local x = k.x * v.X + math.sin(t * 1.3 + k.fase) * 10
                -- posisi dibulatkan supaya jatuhnya terasa pixel
                k.f.Position = UDim2.fromOffset(math.floor(x / 2) * 2, math.floor(y * v.Y / 2) * 2)
            end
            task.wait(0.03)
        end
        sg:Destroy()
    end)
end

-- Masuk ke layar setelah splash selesai
local sudahMasuk = false
local function masukUI()
    if sudahMasuk then return end
    sudahMasuk = true
    root.Visible = true
    pcall(env.SMWM)
    if cfg.buka then
        skPanel.Scale = 0.4
        garisBingkai.Transparency = 1
        tween(skPanel, 0.7, {Scale = skalaDasar}, Enum.EasingStyle.Back)
        tween(garisBingkai, 0.45, {Transparency = 0.25})
        if tabAktif == 1 then munculChip() else animKartu() end
        task.delay(2.5, function()
            if aktif and versi == 0 then bukaPanel(false) end
        end)
    else
        orbWrap.Visible = false -- dimunculkan setelah tombol Auto Training
    end
end

-- Logo & menu ikut sembunyi bersama tombol Auto Training
function env.SMSembunyiMenu(sembunyi)
    if not sudahMasuk or root.Visible == not sembunyi then return end
    root.Visible = not sembunyi
    wadah.Visible = not sembunyi and cfg.buka
    if wadah.Visible then
        wadah.Position, skPanel.Scale = UDim2.fromScale(0.5, 0.5), skalaDasar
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

        -- intro: titik cahaya, cincin memancar, lalu tirai gelap melebar
        local function lingkar(warna, z, trans)
            local f = buat("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45),
                Size = UDim2.fromOffset(0, 0), BackgroundColor3 = warna, BackgroundTransparency = trans, ZIndex = z}, sg)
            return bulat(f)
        end
        local Q, S, O = Enum.EasingStyle.Quint, Enum.EasingStyle.Sine, Enum.EasingDirection.Out
        local titik = lingkar(Color3.fromRGB(215, 242, 255), 30, 0)
        local pendar = lingkar(Color3.fromRGB(90, 170, 255), 29, 0.7)
        tween(titik, 0.55, {Size = UDim2.fromOffset(18, 18)}, Enum.EasingStyle.Back)
        tween(pendar, 0.55, {Size = UDim2.fromOffset(60, 60)}, S)
        task.wait(0.55)
        for i = 1, 3 do
            local c = lingkar(PUTIH, 28, 1)
            local tepi = garis(c, Color3.fromRGB(120, 200, 255), 3, 0.1)
            tween(c, 1, {Size = UDim2.fromOffset(360 + i * 60, 360 + i * 60)}, Q, O)
            tween(tepi, 1, {Transparency = 1, Thickness = 0.5}, S)
            task.delay(1.1, function() c:Destroy() end)
            task.wait(0.14)
        end
        local lebar = math.sqrt(vp.X * vp.X + vp.Y * vp.Y) * 2.4
        local tabir = lingkar(Color3.fromRGB(8, 13, 36), 27, 0)
        tween(tabir, 0.75, {Size = UDim2.fromOffset(lebar, lebar)}, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
        tween(titik, 0.6, {Size = UDim2.fromOffset(2, 2), BackgroundTransparency = 1}, S)
        tween(pendar, 0.75, {Size = UDim2.fromOffset(320, 320), BackgroundTransparency = 1}, S)
        task.wait(0.78)

        local bg = buat("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = PUTIH, BackgroundTransparency = 0.18, Active = true}, sg)
        sudut(bg, 0)
        local gBg = gradasi(bg, Color3.fromRGB(14, 22, 60), Color3.fromRGB(2, 4, 14), 90)

        -- galaksi nebula: pusatnya tepat di belakang lencana sapi
        local galBerhenti = false
        local gal = {sedot = function() end}
        if GALAKSI_SPLASH then
            local D = math.clamp(math.min(vp.X, vp.Y) * 0.78, 260, 520)
            local okG, g = pcall(galaksi, bg, {diameter = D, pusat = UDim2.new(0.5, 0, 0.45, -61),
                bintang = 70, lengan = 3, titik = 30, meteor = true, masuk = 1.1,
                berhenti = function() return galBerhenti end})
            if okG and g then gal = g else warn("SMutasi galaksi splash:", g) end
        end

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
        local kartu = buat("Frame", {Position = UDim2.fromOffset(-10, 142), Size = UDim2.new(1, 20, 0, 126),
            BackgroundColor3 = Color3.fromRGB(8, 12, 26), BackgroundTransparency = 0.4, ZIndex = 0}, tengah)
        sudut(kartu, 16)
        garis(kartu, Color3.fromRGB(120, 190, 255), 1.5, 0.55)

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

        tween(tabir, 0.6, {BackgroundTransparency = 1}, S)
        task.delay(0.65, function() tabir:Destroy(); titik:Destroy(); pendar:Destroy() end)
        tween(skTengah, 0.7, {Scale = 1}, Enum.EasingStyle.Back)
        env.SMSuara.main("mulai")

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
        env.SMSuara.main("selesai")
        task.wait(0.25)

        -- keluar: galaksi menyedot semuanya, lalu memudar
        selesai = true
        galBerhenti = true
        gal.sedot(0.9)
        env.SMSuara.main("sedot")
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

env.SMBolehIntro, env.SMAutoMuncul, env.SMIkonLogo = false, false, nil
task.spawn(jalankanSplash)

task.spawn(function()
    while aktif and (splashGui or not sudahMasuk) do task.wait(0.1) end
    task.wait(0.8) -- jeda sedikit setelah loading
    env.SMBolehIntro = true
    -- tunggu animasi Auto Training selesai (maks. 5 detik kalau tombolnya sedang tersembunyi)
    local t0 = os.clock()
    while aktif and not env.SMAutoMuncul and os.clock() - t0 < 5 do task.wait(0.1) end
    task.wait(0.35)
    if not aktif or cfg.buka then orbWrap.Visible = true return end

    -- logo: lingkaran membesar, jadi kotak, lalu sapinya jatuh memantul
    local sudutLogo = logo:FindFirstChildOfClass("UICorner")
    local ikon = env.SMIkonLogo
    local posIkon = ikon and ikon.Position
    if ikon then ikon.Position = posIkon - UDim2.fromOffset(0, ORB + 10) end
    logo.AnchorPoint, logo.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
    logo.Size = UDim2.fromOffset(0, 0)
    sudutLogo.CornerRadius = UDim.new(0.5, 0)
    orbWrap.Visible = true
    tween(logo, 0.4, {Size = UDim2.fromOffset(ORB, ORB)}, Enum.EasingStyle.Back)
    task.wait(0.5)
    tween(sudutLogo, 0.3, {CornerRadius = UDim.new(0, 11)})
    task.wait(0.32)
    if ikon then tween(ikon, 0.65, {Position = posIkon}, Enum.EasingStyle.Bounce) end
    task.wait(0.66)
    logo.AnchorPoint, logo.Position = Vector2.new(0, 0), UDim2.fromOffset(0, 0)
end)
-- pengaman: kalau splash macet, UI tetap muncul
task.delay(14, function()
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
dikenal.glitched = "Glitch" -- game menulisnya "GLITCHED" di pengumuman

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
    item = item:gsub("[Gg][Ll][Ii][Tt][Cc][Hh][Ee][Dd]", "Glitch")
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

    local daftar = muncul[rapikan(itemA)]
    local e = daftar and table.remove(daftar, 1) or nil

    local judulBaris = "( " .. m:upper() .. " )" .. (buah ~= "" and (" " .. buah:upper()) or "")
    if e and e.zona then judulBaris = judulBaris .. " zona " .. e.zona end
    local labelAmbil = pengambil
    if pengambil:lower() == player.Name:lower() then labelAmbil = pengambil .. " (kamu)" end

    if env.SMAmbil then env.SMAmbil(pengambil, m, buah) end
    if not valid(cfg.webhook) then return end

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
    if #tanda == 0 then return end

    if chatTerakhir[bersih] and os.clock() - chatTerakhir[bersih] < 20 then return end
    chatTerakhir[bersih] = os.clock()
    if env.SMPopup then
        local z = #zona > 0 and table.concat(zona, ", ") or "?"
        for _, t in ipairs(tanda) do
            env.SMPopup((EMOJI[t[2]] or "🔔") .. " " .. t[2] .. " zona " .. z .. " (chat)")
        end
    end
    if not valid(cfg.webhook) then return end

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
local tombolRejoin, tombol = buatTombol(0, 270), buatTombol(116, 154)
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
tombol.Visible = false -- dipindah ke sebelah tombol Pertanian

function env.SMKlikLatih()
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
end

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

-- ===== Tombol respawn (portal nebula biru) =====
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

    -- ===== Tekstur portal nebula (dibuat sendiri, disimpan sebagai PNG) =====
    local UK = 512
    local function klem(x) return x < 0 and 0 or (x > 1 and 1 or x) end
    local function halus(a, b, x) x = klem((x - a) / (b - a)); return x * x * (3 - 2 * x) end
    local function fbm(x, y, z)
        return math.noise(x, y, z) + 0.5 * math.noise(x * 2.1, y * 2.1, z * 2.1)
            + 0.25 * math.noise(x * 4.3, y * 4.3, z * 4.3)
    end
    -- serat tipis: terang di garis tempat noise mendekati nol
    local function serat(u, r, f, g, z, tajam)
        return klem(1 - math.abs(fbm(math.cos(u) * f, math.sin(u) * f, r * g + z)) * 2.2) ^ tajam
    end

    local function abu(i, alfa) local c = klem(i) * 255; return c, c, c, alfa end
    -- garis-garis halus memancar, sedikit terpuntir
    local function jarum(x, y, r, a, f, puntir, z, ambang)
        local u = a + math.log(r + 0.02) * puntir
        local n = math.noise(math.cos(u) * f, math.sin(u) * f, r * 4.5 + z)
        return klem((n - ambang) * 4.5)
    end
    local LAPIS = {
        korona = function(x, y, r, a)
            local s = serat(a + math.log(r + 0.03) * 2.4, r, 14, 4, 1.7, 3)
            local s2 = serat(a + math.log(r + 0.03) * 1.6, r, 30, 6, 6.1, 3)
            local d = r - 0.27
            local e = math.exp(-(d / (d < 0 and 0.05 or 0.13)) ^ 2)
            local i = e * (0.28 + 0.8 * s + 0.6 * s2 + 0.25 * klem(x - y))
            return abu(i * 1.15, klem(i * 1.3))
        end,
        jarum = function(x, y, r, a)
            local i = jarum(x, y, r, a, 38, 0.9, 2.5, 0.38) + 0.7 * jarum(x, y, r, a, 60, 0.6, 8.5, 0.44)
            i = klem(i) * halus(0.2, 0.34, r) * (1 - halus(0.4, 1, r))
            return abu(0.35 + 0.55 * i, i * 0.8)
        end,
        kabut = function(x, y, r, a)
            local w = fbm(x * 2 + 4, y * 2, 3.3)
            local i = klem(fbm(x * 2.5 + w, y * 2.5 + w, 1.1)) * halus(0.25, 0.5, r) * (1 - halus(0.6, 1, r))
            return abu(0.75, i * 0.55)
        end,
        inti = function(x, y, r, a)
            local tepi = 0.215 + math.noise(math.cos(a) * 3, math.sin(a) * 3, 0.4) * 0.03
            local n = fbm(x * 7, y * 12, 4.4)
            local pecah = klem(1 - math.abs(n) * 6) * halus(-0.02, 0.14, x - y * 0.6) * (1 - halus(tepi, tepi + 0.05, r))
            local i = klem(pecah * 1.6)
            return abu(i, math.max(1 - halus(tepi - 0.01, tepi + 0.008, r), i))
        end,
        nebula = function(x, y, r, a)
            local wx, wy = fbm(x * 3, y * 3, 9.2), fbm(x * 3, y * 3, 2.9)
            local rr = r + wx * 0.07
            local R = 0.46 + 0.05 * math.cos(3 * a + 0.6) + 0.035 * math.sin(2 * a)
            local d = rr - R
            local rim = math.exp(-(d / 0.018) ^ 2) * klem(0.65 + fbm(x * 4, y * 4, 6.6))
            local bulu = serat(a + wy * 0.25, rr * 0.4, 16, 3, 2.2, 3) * math.exp(-((d + 0.06) / 0.06) ^ 2)
            local luar = math.exp(-(math.max(d, 0) / 0.16) ^ 2)
            local asap = klem(fbm(x * 4 + wx * 2, y * 4 + wy * 2, 0.7)) * math.exp(-(d / 0.2) ^ 2)
            local pusat = math.exp(-(r / 0.17) ^ 2)
            local bintik = klem((math.noise(x * 61.3, y * 59.7, 0.5) - 0.58) * 6)
            local i = 0.6 * rim + 0.35 * bulu + 0.35 * asap + (d < 0 and 0.45 or 0.45 * luar) + 0.65 * pusat + bintik
            local tepi = 1 - halus(0.72, 0.99, r)
            return abu(0.55 + 0.55 * i, klem(i) * tepi)
        end,
    }

    local CRC = {}
    for n = 0, 255 do
        local c = n
        for _ = 1, 8 do c = bit32.band(c, 1) == 1 and bit32.bxor(0xEDB88320, bit32.rshift(c, 1)) or bit32.rshift(c, 1) end
        CRC[n] = c
    end
    local function be(n) return string.char(bit32.extract(n, 24, 8), bit32.extract(n, 16, 8), bit32.extract(n, 8, 8), bit32.extract(n, 0, 8)) end
    local function potongan(jenis, data)
        local s, c = jenis .. data, 0xFFFFFFFF
        for i = 1, #s do
            c = bit32.bxor(CRC[bit32.band(bit32.bxor(c, string.byte(s, i)), 255)], bit32.rshift(c, 8))
            if i % 200000 == 0 then task.wait() end
        end
        return be(#data) .. s .. be(bit32.bxor(c, 0xFFFFFFFF))
    end
    local function buatPNG(fn, ukuran, penuh)
        local UK = ukuran or UK
        local baris = {}
        for py = 0, UK - 1 do
            local t = {"\0"}
            local y = (py + 0.5) / UK * 2 - 1
            for px = 0, UK - 1 do
                local x = (px + 0.5) / UK * 2 - 1
                local r = math.sqrt(x * x + y * y)
                local R, G, B, A = 0, 0, 0, 0
                if r < 1 or penuh then R, G, B, A = fn(x, y, r, math.atan2(y, x)) end
                -- dither supaya gradasi tidak bergaris
                local d = math.random() - 0.5
                t[px + 2] = string.char(klem((R + d) / 255) * 255, klem((G + d) / 255) * 255,
                    klem((B + d) / 255) * 255, klem(A + d / 255) * 255)
            end
            baris[py + 1] = table.concat(t)
            if py % 8 == 7 then task.wait() end
        end
        local data = table.concat(baris)
        local s1, s2 = 1, 0
        for i = 1, #data do
            s1 = (s1 + string.byte(data, i)) % 65521
            s2 = (s2 + s1) % 65521
            if i % 200000 == 0 then task.wait() end
        end
        local z = {"\120\1"}
        for i = 1, #data, 65535 do
            local p = string.sub(data, i, i + 65534)
            local n = #p
            table.insert(z, string.char(i + 65535 > #data and 1 or 0, n % 256, n // 256,
                255 - n % 256, 255 - n // 256) .. p)
        end
        table.insert(z, be(s2 * 65536 + s1))
        return "\137PNG\r\n\26\n" .. potongan("IHDR", be(UK) .. be(UK) .. "\8\6\0\0\0")
            .. potongan("IDAT", table.concat(z)) .. potongan("IEND", "")
    end
    env.SMBuatPNG = buatPNG
    local TEKS, teksSiap = {}, false
    task.spawn(function()
        while splashGui do task.wait(0.5) end -- supaya intro tidak patah-patah
        local ambil = getcustomasset or getsynasset
        if ambil and writefile then
            for nama, fn in pairs(LAPIS) do
                local ok, err = pcall(function()
                    local file = "SMutasi_gs_" .. nama .. "_v1.png"
                    if not (isfile and isfile(file)) then writefile(file, buatPNG(fn)) end
                    TEKS[nama] = ambil(file)
                end)
                if not ok then warn("SMutasi tekstur:", err) end
            end
        end
        teksSiap = true
    end)

    -- ===== Efek dreamy setelah bulatan putih =====
    function env.SMDreamy()
        local L = game:GetService("Lighting")
        local function efek(kelas, props)
            local e = Instance.new(kelas)
            e.Name = "SMDreamy"
            for k, v in pairs(props) do e[k] = v end
            e.Parent = L
            game:GetService("Debris"):AddItem(e, 4.5)
            return e
        end
        local blur = efek("BlurEffect", {Size = 22})
        local bloom = efek("BloomEffect", {Intensity = 1.1, Size = 40, Threshold = 0.8})
        local warna = efek("ColorCorrectionEffect", {Brightness = 0.12, Saturation = 0.15,
            TintColor = Color3.fromRGB(255, 222, 245)})
        local S = Enum.EasingStyle.Sine
        tween(blur, 3, {Size = 0}, S, Enum.EasingDirection.InOut)
        tween(bloom, 3.5, {Intensity = 0, Threshold = 2}, S, Enum.EasingDirection.InOut)
        tween(warna, 3.5, {Brightness = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1)}, S)

        local sg = Instance.new("ScreenGui")
        sg.Name, sg.IgnoreGuiInset, sg.DisplayOrder, sg.ResetOnSpawn = "SMutasiDreamy", true, 1999, false
        pcall(function() sg.ScreenInsets = Enum.ScreenInsets.None end)
        sg.Parent = gethui and gethui() or game:GetService("CoreGui")
        -- kabut pastel
        local kabut = Instance.new("Frame")
        kabut.BorderSizePixel, kabut.Size = 0, UDim2.fromScale(1, 1)
        kabut.BackgroundColor3, kabut.BackgroundTransparency = Color3.new(1, 1, 1), 0.45
        kabut.Parent = sg
        local g = Instance.new("UIGradient")
        g.Rotation = 35
        g.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 190, 230)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(205, 190, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 225, 255))})
        g.Parent = kabut
        tween(g, 3, {Rotation = 110}, S)
        tween(kabut, 2.8, {BackgroundTransparency = 1}, S, Enum.EasingDirection.InOut)
        -- gelembung cahaya melayang naik
        for i = 1, 34 do
            local n, x, y = math.random(8, 46), math.random(), 0.2 + math.random() * 0.9
            local o = Instance.new("Frame")
            o.BorderSizePixel, o.AnchorPoint = 0, Vector2.new(0.5, 0.5)
            o.Position, o.Size = UDim2.fromScale(x, y), UDim2.fromOffset(n, n)
            o.BackgroundColor3 = Color3.fromHSV(0.55 + math.random() * 0.4, 0.22, 1)
            o.BackgroundTransparency = 1
            Instance.new("UICorner", o).CornerRadius = UDim.new(0.5, 0)
            o.Parent = sg
            local dur = 2 + math.random()
            tween(o, dur, {Position = UDim2.fromScale(x + (math.random() - 0.5) * 0.12, y - 0.2 - math.random() * 0.2)}, S)
            tween(o, 0.5, {BackgroundTransparency = 0.5 + math.random() * 0.3}, S)
            task.delay(dur * 0.5, function()
                if o.Parent then tween(o, dur * 0.5, {BackgroundTransparency = 1}, S) end
            end)
        end
        task.delay(3.6, function() sg:Destroy() end)
    end

    local sibuk = false
    env.SMRespawn = function()
        if sibuk then return end
        sibuk = true
        if cfg.buka then -- tutup menu dulu (lewati delay anti-spam)
            env.SMKunci = 0
            bukaPanel(false)
        end
        env.SMSuara.main("mulai")
        env.SMSuara.putarRespawn()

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
            local tunggu = os.clock()
            while not teksSiap and os.clock() - tunggu < 20 do task.wait(0.1) end

            local gelap = bentuk(tirai, Color3.new(0, 0, 0), 1, 1)
            gelap.Size, gelap.Active = UDim2.fromScale(1.3, 1.3), true

            -- lapisan portal: {tekstur, ukuran, putaran derajat/detik, transparansi, z, sudut awal}
            local dasar = v.Y * 1.15
            local lapisan = {}
            for _, d in ipairs({
                {"kabut", 2.2, 7, 0.25, 2, 0},
                {"jarum", 2.1, 11, 0.15, 3, 0},
                {"jarum", 1.35, 19, 0.2, 3, 131},
                {"korona", 1.3, 42, 0, 4, 0},
                {"korona", 1.2, 68, 0.45, 5, 170},
                {"inti", 1.3, 9, 0, 6, 0},
            }) do
                if TEKS[d[1]] then
                    local g = Instance.new("ImageLabel")
                    g.BackgroundTransparency, g.BorderSizePixel = 1, 0
                    g.AnchorPoint, g.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
                    g.Image, g.ImageTransparency, g.ZIndex = TEKS[d[1]], 1, d[5]
                    g.Parent = tirai
                    table.insert(lapisan, {g = g, nama = d[1], n = d[2], laju = d[3], t = d[4], a = d[6]})
                end
            end
            -- cadangan kalau executor tidak punya getcustomasset: cincin gradasi
            local cadangan = {}
            if #lapisan == 0 then
                for i = 1, 14 do
                    local f = bentuk(tirai, Color3.new(0, 0, 0), 1, 3, true)
                    local s = garis(f, Color3.fromRGB(90, 90, 90):Lerp(PUTIH, 1 - i / 14), dasar * 0.012, 1)
                    local gr = Instance.new("UIGradient", s)
                    gr.Transparency = NumberSequence.new(0, 0.9)
                    cadangan[i] = {f = f, s = s, gr = gr, i = i}
                end
            end

            -- debu bintang yang berputar masuk ke portal
            local bintang = {}
            for i = 1, 130 do
                local f = bentuk(tirai, PUTIH, 1, 7, true)
                bintang[i] = {f = f, q = math.random(), a = math.random() * math.pi * 2,
                    p = 6 + math.random() * 22, laju = 0.12 + math.random() * 0.22}
            end

            local muncul, sedot, waktu, maju = 0, 0, 0, 0
            putar = RunService.RenderStepped:Connect(function(dt)
                waktu = waktu + dt
                local tarik = 2.6 + sedot * sedot * 12
                maju = maju + dt * tarik
                local e = muncul * muncul * (3 - 2 * muncul)
                -- portal membuka, berdenyut, lalu menelan layar
                local skala = (0.25 + 0.75 * e) * (1 + math.sin(waktu * 2.2) * 0.015) * (1 + sedot * sedot * 0.3)
                for _, k in ipairs(lapisan) do
                    local ukuran = dasar * k.n * skala
                    k.g.Size = UDim2.fromOffset(ukuran, ukuran)
                    k.g.Rotation = k.a + maju * k.laju
                    k.g.ImageTransparency = 1 - e * (1 - k.t)
                end
                for _, k in ipairs(cadangan) do
                    local d = dasar * (0.42 + k.i * 0.022) * skala
                    k.f.Size = UDim2.fromOffset(d, d)
                    k.gr.Rotation = maju * (30 + k.i * 5) + k.i * 47
                    k.s.Transparency = 1 - e * (1 - k.i / 16)
                end
                for _, k in ipairs(bintang) do
                    local q = (k.q + maju * k.laju) % 1
                    local r = dasar * (0.2 + q * q * 1.15)
                    local a = k.a + maju * 0.18 + q * 0.7
                    k.f.Position = UDim2.new(0.5, math.cos(a) * r, 0.5, math.sin(a) * r)
                    k.f.Size = UDim2.fromOffset(k.p * (0.3 + q), 1)
                    k.f.Rotation = math.deg(a) + 22
                    k.f.BackgroundTransparency = 1 - e * math.sin(q * math.pi) * 0.75
                end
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
            jalan(0.25, function(p) muncul = p * 0.6; gelap.BackgroundTransparency = 1 - p * 0.4 end)
            -- 2) gelap pekat
            jalan(0.22, function(p) muncul = 0.6 + p * 0.4; gelap.BackgroundTransparency = 0.6 * (1 - p) end)
            -- 3) respawn dimulai selagi layar gelap, bintang tersedot ke tengah
            local lama = player.Character
            local hum = lama and lama:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.Health = 0
                lama:BreakJoints()
            end
            env.SMSuara.main("sedot")
            jalan(0.35, function(p) sedot = p end)

            -- tunggu karakter baru (masih gelap, belum putih)
            if hum then
                local t0 = os.clock()
                while os.clock() - t0 < 12 do
                    local c = player.Character
                    if c and c ~= lama and c:FindFirstChild("HumanoidRootPart") then break end
                    task.wait(0.1)
                end
            end

            -- 4) nebula putih tumbuh perlahan dari tengah sambil berputar
            local function gambar(nama, z)
                local g = Instance.new("ImageLabel")
                g.BackgroundTransparency, g.AnchorPoint, g.Position = 1, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
                g.Image, g.ImageTransparency, g.ZIndex = TEKS[nama] or "", 1, z
                g.Parent = tirai
                return g
            end
            local n1, n2 = gambar("nebula", 10), gambar("nebula", 11)
            local cahaya = bentuk(tirai, PUTIH, 1, 12, true)
            local putarN = 0
            local function atur(skala, alfa, terang)
                putarN = os.clock() * 45
                local d1, d2 = dasar * 1.6 * skala, dasar * 1.15 * skala
                n1.Size, n2.Size = UDim2.fromOffset(d1, d1), UDim2.fromOffset(d2, d2)
                n1.Rotation, n2.Rotation = putarN, -putarN * 0.6 + 140
                n1.ImageTransparency, n2.ImageTransparency = 1 - alfa, 1 - alfa * 0.5
                cahaya.Size = UDim2.fromOffset(d2 * 0.16, d2 * 0.16)
                cahaya.BackgroundTransparency = 1 - terang
            end
            env.SMSuara.main("ledak")
            -- membesar sedikit, mengecil, lalu melesat menutup layar
            local function halus2(p) return p * p * (3 - 2 * p) end
            jalan(0.5, function(p)
                local h = 1 - (1 - p) ^ 3
                atur(0.04 + 0.41 * h, h, 0.5 * h)
            end)
            jalan(0.35, function(p) atur(0.45 - 0.2 * halus2(p), 1, 0.5 + 0.3 * p) end)
            local penuh = jari * 2.6
            jalan(0.55, function(p)
                local h = p * p * p
                atur(0.25 + 3 * h, 1, math.min(1, 0.8 + p))
                local d = dasar * 0.05 + (penuh - dasar * 0.05) * h
                cahaya.Size = UDim2.fromOffset(d, d)
            end)
            putar:Disconnect()
            for _, o in ipairs(tirai:GetChildren()) do
                if o ~= cahaya then o:Destroy() end
            end
            cahaya.Size, cahaya.BackgroundTransparency = UDim2.fromOffset(penuh, penuh), 0
            env.SMSuara.main("selesai")
            task.wait(0.12)
            local okD, errD = pcall(env.SMDreamy)
            if not okD then warn("SMutasi dreamy:", errD) end
            jalan(0.9, function(p) cahaya.BackgroundTransparency = halus2(p) end)
        end)
        if not ok then warn("SMutasi respawn:", err) end
        if putar then putar:Disconnect() end
        tirai:Destroy()
        -- kembalikan suara game
        for _, c in ipairs(pantau) do c:Disconnect() end
        for o, v in pairs(asli) do pcall(function() o.Volume = v end) end
        sibuk = false
    end
    b.Activated:Connect(function() env.SMRespawn() end)
end


-- ===== Efek spawn "layar rontgen" (hanya terlihat di layarmu) =====
-- Urutan: badan pecah -> latar kertas -> mode rontgen -> menyatu lagi -> kilat putih
;(function()
    env.SMEfekSpawn = "retakan" -- tombol Respawn: "retakan", "rontgen", atau "portal"
    local LAMA_TAHAN = 2.5      -- detik minimal gambar rontgen tampil
    local SERPIHAN = 48         -- kecilkan (mis. 20) kalau HP terasa patah-patah

    local function klem(x) return x < 0 and 0 or (x > 1 and 1 or x) end
    local function halus(a, b, x) x = klem((x - a) / (b - a)); return x * x * (3 - 2 * x) end

    -- ===== Tekstur PBR: albedo + tinggi (jadi normal) + roughness, dipanggang ke PNG =====
    local LX, LY, LZ = -0.45, -0.55, 0.70 -- lampu dari kiri atas
    do local m = math.sqrt(LX * LX + LY * LY + LZ * LZ); LX, LY, LZ = LX / m, LY / m, LZ / m end
    local HX, HY, HZ = LX, LY, LZ + 1     -- vektor tengah (GGX)
    do local m = math.sqrt(HX * HX + HY * HY + HZ * HZ); HX, HY, HZ = HX / m, HY / m, HZ / m end

    local function pbr(tinggi, bahan, x, y)
        local e = 0.008
        local h = tinggi(x, y)
        local nx, ny = -(tinggi(x + e, y) - h) / e, -(tinggi(x, y + e) - h) / e
        local m = math.sqrt(nx * nx + ny * ny + 1)
        local nz
        nx, ny, nz = nx / m, ny / m, 1 / m
        local r, g, b, kasar = bahan(x, y)
        local NL = math.max(nx * LX + ny * LY + nz * LZ, 0)
        local NH = math.max(nx * HX + ny * HY + nz * HZ, 0)
        local NV = math.max(nz, 0.05)
        local a2 = kasar ^ 4
        local d = NH * NH * (a2 - 1) + 1
        local D = a2 / (math.pi * d * d)
        local k = (kasar + 1) ^ 2 / 8
        local G = (NV / (NV * (1 - k) + k)) * (NL / (NL * (1 - k) + k))
        local F = 0.04 + 0.96 * (1 - HZ) ^ 5
        local kilap = math.min(D * F * G / (4 * NV + 0.001) * 3, 0.8)
        local terang = 0.38 + 0.82 * NL
        return klem(r * terang + kilap) * 255, klem(g * terang + kilap) * 255, klem(b * terang + kilap) * 255
    end

    -- alur berkelok seperti otak
    local function alur(x, y)
        local wx, wy = math.noise(x * 2.3, y * 2.3, 1.5), math.noise(x * 2.3, y * 2.3, 7.5)
        return klem(1 - math.abs(math.noise(x * 4 + wx * 1.7, y * 4 + wy * 1.7, 3.1)) * 4.5)
    end
    local function kubah(r, R) return math.sqrt(math.max(1 - (r / R) ^ 2, 0)) end

    local function tinggiOrgan(x, y)
        local r = math.sqrt(x * x + y * y)
        if r < 0.76 then return kubah(r, 0.8) * 0.4 - alur(x, y) * 0.05 end
        return kubah(r - 0.87, 0.12) * 0.09
    end
    local function bahanOrgan(x, y)
        local r = math.sqrt(x * x + y * y)
        if r > 0.95 or (r > 0.73 and r < 0.80) then return 0.05, 0.03, 0.07, 0.9 end -- garis tepi
        if r >= 0.80 then return 0.42, 0.38, 0.54, 0.55 end                          -- cangkang
        local gelap = 1 - 0.6 * alur(x, y)
        local j = klem((math.noise(x * 2.7, y * 2.7, 9.4) - 0.05) * 4)               -- bercak jingga
        return (0.68 + 0.22 * j) * gelap, (0.10 + 0.34 * j) * gelap, (0.25 - 0.05 * j) * gelap, 0.3
    end
    local function tinggiSendi(x, y) return kubah(math.sqrt(x * x + y * y), 0.85) * 0.5 end
    local function bahanSendi(x, y)
        if x * x + y * y > 0.62 then return 0.05, 0.03, 0.07, 0.9 end
        return 1, 0.56, 0.14, 0.25
    end
    local function tinggiKertas(x, y)
        return math.noise(x * 38, y * 38, 2.2) * 0.0022 + math.noise(x * 9, y * 9, 5.7) * 0.005
    end
    local function bahanKertas(x, y)
        local v = 0.48 + math.noise(x * 1.8, y * 1.8, 4.3) * 0.08 + math.noise(x * 6, y * 6, 8.1) * 0.035
        return v, v, v, 0.95
    end

    -- {ukuran piksel, isi penuh (bukan bulat), fungsi piksel}
    local RESEP = {
        organ = {256, false, function(x, y, r)
            local R, G, B = pbr(tinggiOrgan, bahanOrgan, x, y)
            return R, G, B, 255 * klem((1 - r) / 0.025)
        end},
        sendi = {96, false, function(x, y, r)
            local R, G, B = pbr(tinggiSendi, bahanSendi, x, y)
            return R, G, B, 255 * klem((1 - r) / 0.06)
        end},
        kertas = {256, true, function(x, y)
            local R, G, B = pbr(tinggiKertas, bahanKertas, x, y)
            return R, G, B, 255
        end},
    }
    local TEKS = {}
    task.spawn(function()
        while splashGui do task.wait(0.5) end
        local ambil = getcustomasset or getsynasset
        if not (ambil and writefile and env.SMBuatPNG) then return end
        for nama, d in pairs(RESEP) do
            local ok, err = pcall(function()
                local file = "SMutasi_rg_" .. nama .. "_v1.png"
                if not (isfile and isfile(file)) then writefile(file, env.SMBuatPNG(d[3], d[1], d[2])) end
                TEKS[nama] = ambil(file)
            end)
            if not ok then warn("SMutasi tekstur rontgen:", err) end
        end
    end)

    -- ===== Bantuan GUI =====
    local function bikin(kelas, props, induk)
        local o = Instance.new(kelas)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = induk
        return o
    end
    -- gambar bertekstur; kalau executor tidak punya getcustomasset, pakai warna polos
    local function ubin(induk, nama, warna, z, bulat)
        local g
        if TEKS[nama] then
            g = bikin("ImageLabel", {Image = TEKS[nama], BackgroundTransparency = 1}, induk)
        else
            g = bikin("Frame", {BackgroundColor3 = warna}, induk)
            if bulat then bikin("UICorner", {CornerRadius = UDim.new(0.5, 0)}, g) end
        end
        g.BorderSizePixel, g.AnchorPoint, g.ZIndex = 0, Vector2.new(0.5, 0.5), z
        return g
    end

    local function jadiRontgen(model)
        for _, o in ipairs(model:GetDescendants()) do
            if o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic") or o:IsA("BodyColors")
                or o:IsA("CharacterMesh") or o:IsA("Decal") or o:IsA("SurfaceAppearance") then
                o:Destroy()
            elseif o:IsA("BasePart") then
                o.Color, o.Material = Color3.fromRGB(92, 84, 120), Enum.Material.SmoothPlastic
                if o:IsA("MeshPart") then o.TextureID = "" end
            elseif o:IsA("SpecialMesh") then
                o.TextureId = ""
            end
        end
    end

    -- ===== Susun adegan (tanpa jeda, supaya badan disalin sebelum hancur) =====
    local function susun(kar, sg)
        local kamAsli = workspace.CurrentCamera
        local kamAwal, fov = kamAsli.CFrame, kamAsli.FieldOfView
        kar.Archivable = true
        local model = kar:Clone()
        if not model then return nil end
        for _, o in ipairs(model:GetDescendants()) do
            if o:IsA("LuaSourceContainer") or o:IsA("Sound") or o:IsA("Tool") or o:IsA("ForceField")
                or o:IsA("BillboardGui") or o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam")
                or o:IsA("JointInstance") or o:IsA("WeldConstraint") or o:IsA("Constraint") then
                o:Destroy()
            end
        end
        local akar = model:FindFirstChild("HumanoidRootPart")
        local semua = {}
        for _, o in ipairs(model:GetDescendants()) do
            if o:IsA("BasePart") then
                o.Anchored = true
                if o.Name ~= "HumanoidRootPart" and o.Transparency < 0.95 then table.insert(semua, o) end
            end
        end
        -- kelompok = bagian badan; aksesori ikut bagian terdekat
        local kelompok = {}
        for _, p in ipairs(semua) do
            if p.Parent == model then table.insert(kelompok, {utama = p, anggota = {}}) end
        end
        if #kelompok < 2 then
            kelompok = {}
            for i = 1, math.min(#semua, 24) do kelompok[i] = {utama = semua[i], anggota = {}} end
        end
        if #kelompok == 0 then return nil end
        for _, p in ipairs(semua) do
            local dekat, jarak
            for _, k in ipairs(kelompok) do
                if k.utama == p then dekat = k break end
                local d = (k.utama.Position - p.Position).Magnitude
                if not jarak or d < jarak then dekat, jarak = k, d end
            end
            table.insert(dekat.anggota, {p = p, rel = dekat.utama.CFrame:ToObjectSpace(p.CFrame)})
        end

        local pusat = akar and akar.Position or kelompok[1].utama.Position
        local hadap = akar and akar.CFrame.LookVector or -kamAwal.LookVector
        hadap = Vector3.new(hadap.X, 0, hadap.Z)
        hadap = hadap.Magnitude > 0.1 and hadap.Unit or Vector3.new(0, 0, 1)
        local depan = CFrame.lookAt(pusat + hadap, pusat)
        local kanan, atas = depan.RightVector, Vector3.new(0, 1, 0)

        local lebar, bawah, puncak = 1, 0, 0
        for _, k in ipairs(kelompok) do
            local cf, nama = k.utama.CFrame, k.utama.Name
            local d = cf.Position - pusat
            local x, y = d:Dot(kanan), d:Dot(atas)
            local j = math.sqrt(x * x + y * y)
            local ax, ay = 0, 1
            if j > 0.05 then ax, ay = x / j, y / j end
            local jauh = j * 1.7 + 0.9
            -- pose bintang seperti di video: kepala atas, badan bawah, tangan & kaki memancar
            local sudut, r0
            if nama:find("Arm") or nama:find("Hand") then
                sudut = x >= 0 and 22 or 158
            elseif nama:find("Leg") or nama:find("Foot") then
                sudut = x >= 0 and -40 or -140
            end
            if sudut then
                r0 = (nama:find("Hand") or nama:find("Foot")) and 4.6 or nama:find("Lower") and 3.65
                    or nama:find("Upper") and 2.3 or 3
            elseif nama == "Head" then sudut, r0 = 90, 2.4
            elseif nama == "UpperTorso" then sudut, r0 = -90, 1.5
            elseif nama == "LowerTorso" then sudut, r0 = -90, 2.9
            elseif nama == "Torso" then sudut, r0 = -90, 1.8
            end
            if sudut then
                ax, ay, jauh = math.cos(math.rad(sudut)), math.sin(math.rad(sudut)), r0
            end
            local rot = cf - cf.Position
            if nama:find("Arm") or nama:find("Leg") or nama:find("Hand") or nama:find("Foot") then
                -- tangan & kaki diputar memancar seperti kaki laba-laba
                local u = cf.UpVector
                local beda = math.atan2(-ay, -ax) - math.atan2(u:Dot(atas), u:Dot(kanan))
                rot = CFrame.fromAxisAngle(-depan.LookVector, beda) * rot
            end
            k.asal, k.kini = cf, cf
            k.tujuan = rot + (pusat + kanan * (ax * jauh) + atas * (ay * jauh))
            local r = k.utama.Size.Magnitude / 2 -- ruang yang dibutuhkan kamera
            lebar = math.max(lebar, math.abs(ax * jauh) + r)
            bawah, puncak = math.min(bawah, ay * jauh - r), math.max(puncak, ay * jauh + r)
        end

        -- lapisan layar
        local penuh = UDim2.fromScale(1, 1)
        local latar = ubin(sg, "kertas", Color3.fromRGB(126, 126, 128), 1)
        latar.AnchorPoint, latar.Size = Vector2.new(0, 0), penuh
        local lapisGaris = bikin("Frame", {Size = penuh, BackgroundTransparency = 1, ZIndex = 2}, sg)
        local vpf = bikin("ViewportFrame", {Size = penuh, BackgroundTransparency = 1, ZIndex = 3,
            Ambient = Color3.fromRGB(165, 165, 185), LightColor = Color3.fromRGB(255, 248, 238),
            LightDirection = (-hadap - atas).Unit}, sg)
        local lapisOrgan = bikin("Frame", {Size = penuh, BackgroundTransparency = 1, ZIndex = 4,
            Visible = false}, sg)
        local teks = bikin("TextLabel", {Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 1, -40),
            BackgroundTransparency = 1, Text = "ketuk di mana saja untuk lewati", Font = Enum.Font.GothamMedium,
            TextSize = 14, TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1, ZIndex = 5}, sg)
        local putih = bikin("Frame", {Size = penuh, BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 1, ZIndex = 10}, sg)
        local ketuk = bikin("TextButton", {Size = penuh, BackgroundTransparency = 1, Text = "", ZIndex = 11}, sg)
        local lewati = false
        ketuk.Activated:Connect(function() lewati = true end)
        if TEKS.kertas then latar.ImageTransparency = 1; latar.ScaleType = Enum.ScaleType.Crop
        else latar.BackgroundTransparency = 1 end

        local dunia = bikin("WorldModel", {}, vpf)
        model.Parent = dunia
        local kam = bikin("Camera", {FieldOfView = fov, CFrame = kamAwal}, vpf)
        vpf.CurrentCamera = kam

        -- kamera depan yang pas memuat semua bagian
        local function ukuranLayar()
            local s = vpf.AbsoluteSize
            if s.X < 1 then s = kamAsli.ViewportSize end
            return s.X, s.Y
        end
        local W, H = ukuranLayar()
        local t = math.tan(math.rad(fov) / 2)
        local fokus = pusat + atas * ((bawah + puncak) / 2)
        local jarakKam = math.max((puncak - bawah) / 2 / t, lebar / (t * W / H)) * 1.2
        local kamDepan = CFrame.lookAt(fokus + hadap * jarakKam, fokus)

        -- ===== Procedural instancing: 1 cetakan, digandakan lewat kode =====
        local serpihan = {}
        local contoh = model:FindFirstChild("Head") or kelompok[1].utama
        local cetakan = bikin("Part", {Size = Vector3.new(0.22, 0.22, 0.22), Anchored = true,
            Material = Enum.Material.SmoothPlastic, Color = contoh.Color}, nil)
        for i = 1, SERPIHAN do
            local s = cetakan:Clone()
            local sudut = i * 2.39996323 -- sudut emas: sebarannya rata
            local jauh = 1.2 + math.sqrt(i / SERPIHAN) * 4.5
            s.Size = cetakan.Size * (0.4 + math.random())
            s.Color = contoh.Color:Lerp(Color3.new(1, 1, 1), math.random() * 0.6)
            s.CFrame = CFrame.new(pusat)
            s.Parent = dunia
            serpihan[i] = {p = s, arah = kanan * (math.cos(sudut) * jauh) + atas * (math.sin(sudut) * jauh),
                px = math.random() * 6, py = math.random() * 6}
        end
        cetakan:Destroy()

        local garisK = {}
        for i = 1, #kelompok do
            garisK[i] = bikin("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0,
                BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1}, lapisGaris)
        end

        -- organ, sendi, dan duri (duri juga digandakan dari 1 cetakan)
        local hiasan, duri, perutDuri = {}, {}, nil
        local merah, jingga = Color3.fromRGB(170, 35, 70), Color3.fromRGB(250, 150, 45)
        for _, k in ipairs(kelompok) do
            local n, s = k.utama.Name, k.utama.Size
            if n:find("Torso") or n == "Head" then
                table.insert(hiasan, {k = k, w = s.X * 0.9, h = math.max(s.Y * 0.95, 0.7), geser = 0,
                    g = ubin(lapisOrgan, "organ", merah, 5, true)})
                if n == "UpperTorso" or n == "Torso" then perutDuri = hiasan[#hiasan] end
            else
                table.insert(hiasan, {k = k, w = s.X * 0.48, h = s.Y * 0.85, geser = 0,
                    g = ubin(lapisOrgan, "organ", merah, 5, true)})
                table.insert(hiasan, {k = k, w = s.X * 0.36, h = s.X * 0.36, geser = s.Y * 0.4,
                    g = ubin(lapisOrgan, "sendi", jingga, 6, true)})
            end
        end
        if perutDuri then
            local cetakDuri = bikin("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0,
                BackgroundColor3 = Color3.fromRGB(62, 54, 88), ZIndex = 4}, nil)
            bikin("UICorner", {CornerRadius = UDim.new(0.5, 0)}, cetakDuri)
            for i = 1, 12 do
                local d = cetakDuri:Clone()
                d.Parent = lapisOrgan
                duri[i] = {g = d, a = (i - 0.5) / 12 * math.pi * 2}
            end
            cetakDuri:Destroy()
        end

        local function proyeksi(p)
            local q = kam.CFrame:PointToObjectSpace(p)
            local skala = (H / 2) / (math.max(-q.Z, 0.1) * t) -- piksel per stud
            return W / 2 + q.X * skala, H / 2 - q.Y * skala, skala
        end

        local function perbarui(alfaGaris, denyut)
            W, H = ukuranLayar()
            local cx, cy = proyeksi(pusat)
            for i, k in ipairs(kelompok) do
                for _, a in ipairs(k.anggota) do a.p.CFrame = k.kini * a.rel end
                local x, y = proyeksi(k.kini.Position)
                local dx, dy = x - cx, y - cy
                local g = garisK[i]
                g.Position = UDim2.fromOffset((cx + x) / 2, (cy + y) / 2)
                g.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 2)
                g.Rotation = math.deg(math.atan2(dy, dx))
                g.BackgroundTransparency = 1 - alfaGaris
            end
            if not lapisOrgan.Visible then return end
            local r, u = kam.CFrame.RightVector, kam.CFrame.UpVector
            for _, o in ipairs(hiasan) do
                local cf = o.k.kini
                local naik = cf.UpVector
                local x, y, skala = proyeksi(cf.Position + naik * o.geser)
                o.g.Position = UDim2.fromOffset(x, y)
                o.g.Size = UDim2.fromOffset(o.w * skala * denyut, o.h * skala * denyut)
                o.g.Rotation = math.deg(math.atan2(naik:Dot(r), naik:Dot(u)))
                if o == perutDuri then
                    for _, d in ipairs(duri) do
                        local ex, ey = math.cos(d.a) * o.w * skala / 2, math.sin(d.a) * o.h * skala / 2
                        d.g.Position = UDim2.fromOffset(x + ex * 1.08, y + ey * 1.08)
                        d.g.Size = UDim2.fromOffset(skala * 0.34, skala * 0.11)
                        d.g.Rotation = math.deg(math.atan2(ey, ex))
                    end
                end
            end
        end

        local function jalan(dur, fn)
            local t0 = os.clock()
            repeat
                local p = math.min((os.clock() - t0) / dur, 1)
                fn(p)
                RunService.RenderStepped:Wait()
            until p >= 1
        end
        local function siap()
            local c = player.Character
            return c ~= nil and c ~= kar and c:FindFirstChild("HumanoidRootPart") ~= nil
        end
        local function sebar(e)
            for _, s in ipairs(serpihan) do
                s.p.CFrame = CFrame.new(pusat + s.arah * e) * CFrame.Angles(s.px * e, s.py * e, 0)
            end
        end

        -- badan asli disembunyikan di layarmu saja
        for _, o in ipairs(kar:GetDescendants()) do
            if o:IsA("BasePart") then o.LocalTransparencyModifier = 1 end
        end

        return function()
            env.SMSuara.main("sedot")
            -- 1) badan pecah, kamera berayun ke depan, latar kertas muncul
            jalan(0.9, function(p)
                local e, m = 1 - (1 - p) ^ 3, p * p * (3 - 2 * p)
                kam.CFrame = kamAwal:Lerp(kamDepan, m)
                for _, k in ipairs(kelompok) do k.kini = k.asal:Lerp(k.tujuan, e) end
                sebar(e)
                local a = halus(0.45, 1, p)
                if TEKS.kertas then latar.ImageTransparency = 1 - a else latar.BackgroundTransparency = 1 - a end
                perbarui(halus(0.2, 0.8, p), 1)
            end)
            -- 2) kilat singkat, ganti ke mode rontgen
            jalan(0.12, function(p) putih.BackgroundTransparency = 1 - p * 0.8 end)
            jadiRontgen(model)
            lapisOrgan.Visible = true
            env.SMSuara.main("ledak")
            jalan(0.3, function(p)
                putih.BackgroundTransparency = 0.2 + p * 0.8
                teks.TextTransparency = 1 - p
                perbarui(1, 0.6 + 0.4 * (1 - (1 - p) ^ 3))
            end)
            -- 3) tahan: melayang & berdenyut sampai karakter baru siap atau layar diketuk
            local t0 = os.clock()
            repeat
                local w = os.clock() - t0
                for i, k in ipairs(kelompok) do
                    k.kini = k.tujuan + atas * (math.sin(w * 2 + i) * 0.07)
                end
                perbarui(1, 1 + math.max(math.sin(w * 6), 0) ^ 4 * 0.07)
                RunService.RenderStepped:Wait()
            until lewati or w > 10 or (w >= LAMA_TAHAN and siap())
            -- 4) menyatu lagi
            teks.TextTransparency = 1
            local dari = {}
            for i, k in ipairs(kelompok) do dari[i] = k.kini end
            jalan(0.85, function(p)
                local m = p * p * (3 - 2 * p)
                for i, k in ipairs(kelompok) do k.kini = dari[i]:Lerp(k.asal, m) end
                sebar(1 - m)
                perbarui(1 - halus(0.5, 1, p), 1)
            end)
            -- 5) kilat putih, lalu kembali ke permainan
            jalan(0.18, function(p) putih.BackgroundTransparency = 1 - p end)
            latar.Visible, lapisGaris.Visible, lapisOrgan.Visible, vpf.Visible = false, false, false, false
            env.SMSuara.main("selesai")
            local tunggu = os.clock()
            while not siap() and os.clock() - tunggu < 6 do task.wait(0.1) end
            task.wait(0.15)
            jalan(0.6, function(p) putih.BackgroundTransparency = p end)
        end
    end

    local sibuk = false
    local function mainkan(kar)
        if sibuk or not kar or env.SMAdegan or env.SMEfekSpawn == "portal" then return end
        sibuk = true
        local sg = Instance.new("ScreenGui")
        sg.Name, sg.IgnoreGuiInset, sg.DisplayOrder, sg.ResetOnSpawn = "SMutasiRontgen", true, 2000, false
        sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        pcall(function() sg.ScreenInsets = Enum.ScreenInsets.None end)
        sg.Parent = gethui and gethui() or game:GetService("CoreGui")
        local ok, animasiAdegan = pcall(susun, kar, sg)
        if not ok or not animasiAdegan then
            if not ok then warn("SMutasi rontgen:", animasiAdegan) end
            sg:Destroy()
            sibuk = false
            return
        end
        task.spawn(function()
            local jalanOk, err = pcall(animasiAdegan)
            if not jalanOk then warn("SMutasi rontgen:", err) end
            sg:Destroy()
            sibuk = false
        end)
    end

    -- tombol Respawn memakai efek baru
    local portalLama = env.SMRespawn
    env.SMRespawn = function()
        if env.SMEfekSpawn ~= "rontgen" then return portalLama() end
        local kar = player.Character
        local hum = kar and kar:FindFirstChildOfClass("Humanoid")
        if sibuk or not hum or hum.Health <= 0 then return end
        mainkan(kar)
        hum.Health = 0
        kar:BreakJoints()
    end

    -- mati biasa / reset dari menu Roblox juga memunculkan efek
    local sambungMati
    local function pantauMati(kar)
        local hum = kar:WaitForChild("Humanoid", 10)
        if not hum then return end
        if sambungMati then sambungMati:Disconnect() end
        sambungMati = hum.Died:Connect(function()
            if aktif and env.SMEfekSpawn == "rontgen" then mainkan(kar) end
        end)
    end
    if player.Character then task.spawn(pantauMati, player.Character) end
    table.insert(koneksi, player.CharacterAdded:Connect(pantauMati))
end)()

-- ===== Adegan sinematik "tebasan retakan" (hanya terlihat di layarmu) =====
-- kamera samping -> tebas pedang -> retakan putih melebar -> karakter masuk -> silau
;(function()
    local RESPAWN = true -- false = adegannya saja, karaktermu tidak ikut mati
    local JARAK = 15     -- jarak karakter ke retakan (stud)
    -- detik tiap babak: angkat pedang, tebas, retakan muncul, mulai jalan, putih penuh
    local T_ANGKAT, T_TEBAS, T_KENA, T_JALAN, T_PUTIH = 0.75, 1.35, 2.7, 8.0, 11.6

    env.SMAdegan = false
    local Lighting = game:GetService("Lighting")
    local ATAS = Vector3.new(0, 1, 0)
    local TERANG, BIRU = Color3.new(1, 1, 1), Color3.fromRGB(150, 215, 255)

    local function klem(x) return x < 0 and 0 or (x > 1 and 1 or x) end
    local function halus(a, b, t) local x = klem((t - a) / (b - a)); return x * x * (3 - 2 * x) end
    local function campur(a, b, k) return a + (b - a) * k end

    local function bikin(kelas, props, induk)
        local o = Instance.new(kelas)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = induk
        return o
    end
    local function bagian(induk, warna, bahan, kelas)
        return bikin(kelas or "Part", {Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
            CastShadow = false, Color = warna, Material = bahan or Enum.Material.Neon,
            Size = Vector3.new(0.05, 0.05, 0.05), Transparency = 1}, induk)
    end

    -- segitiga 3D dari 2 WedgePart (w = {baji1, baji2})
    local function segitiga(w, a, b, c, trans)
        local ab, ac, bc = b - a, c - a, c - b
        local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
        if abd > acd and abd > bcd then c, a = a, c
        elseif acd > bcd and acd > abd then a, b = b, a end
        ab, ac, bc = b - a, c - a, c - b
        local n = ac:Cross(ab)
        if n.Magnitude < 0.002 then w[1].Transparency, w[2].Transparency = 1, 1 return end
        local kanan = n.Unit
        local atas, belakang = bc:Cross(kanan).Unit, bc.Unit
        local h = math.abs(ab:Dot(atas))
        w[1].Size = Vector3.new(0.05, h, math.abs(ab:Dot(belakang)))
        w[1].CFrame = CFrame.fromMatrix((a + b) / 2, kanan, atas, belakang)
        w[2].Size = Vector3.new(0.05, h, math.abs(ac:Dot(belakang)))
        w[2].CFrame = CFrame.fromMatrix((a + c) / 2, -kanan, atas, -belakang)
        w[1].Transparency, w[2].Transparency = trans, trans
    end
    local function duaBaji(folder) return {bagian(folder, TERANG, nil, "WedgePart"), bagian(folder, TERANG, nil, "WedgePart")} end
    local function ruas(p, a, b, tebal, trans)
        local d = (b - a).Magnitude
        if d < 0.02 or trans >= 1 then p.Transparency = 1 return end
        p.Size = Vector3.new(tebal, tebal, d)
        p.CFrame = CFrame.lookAt((a + b) / 2, b)
        p.Transparency = trans
    end

    local PENDAR -- tekstur cahaya lembut, dibuat sekali lalu disimpan
    task.spawn(function()
        while splashGui do task.wait(0.5) end
        local ambil = getcustomasset or getsynasset
        if not (ambil and writefile and env.SMBuatPNG) then return end
        local ok, err = pcall(function()
            local file = "SMutasi_rt_pendar_v1.png"
            if not (isfile and isfile(file)) then
                writefile(file, env.SMBuatPNG(function(_, _, r)
                    return 225 + 30 * (1 - r), 240 + 15 * (1 - r), 255, 255 * (1 - r) ^ 2
                end, 256))
            end
            PENDAR = ambil(file)
        end)
        if not ok then warn("SMutasi pendar:", err) end
    end)

    -- ===== Gerakan: sudut sendi {angkat ke depan, putar ke kiri, miring} dalam derajat =====
    local PERAN = {
        LowerTorso = "Root", UpperTorso = "Waist", Torso = "Waist", Head = "Neck",
        RightFoot = "RightAnkle", LeftFoot = "LeftAnkle", LeftHand = "LeftWrist",
        RightUpperArm = "RightShoulder", RightLowerArm = "RightElbow", RightHand = "RightWrist",
        LeftUpperArm = "LeftShoulder", LeftLowerArm = "LeftElbow",
        RightUpperLeg = "RightHip", RightLowerLeg = "RightKnee", LeftUpperLeg = "LeftHip", LeftLowerLeg = "LeftKnee",
        ["Right Arm"] = "RightShoulder", ["Left Arm"] = "LeftShoulder", ["Right Leg"] = "RightHip", ["Left Leg"] = "LeftHip",
    }
    local DAFTAR = {"Waist", "Neck", "RightShoulder", "RightElbow", "RightWrist", "LeftShoulder", "LeftElbow",
        "RightHip", "RightKnee", "LeftHip", "LeftKnee",
        "Root", "RightAnkle", "LeftAnkle", "LeftWrist"}
    local SIAP = {Root = {-4, 10}, Waist = {-8, 8}, Neck = {4, -14}, RightShoulder = {25, 10, 14}, RightElbow = {55},
        RightWrist = {-15}, LeftShoulder = {20, -10, -12}, LeftElbow = {50}, RightHip = {-16, 0, 8}, RightKnee = {-20},
        RightAnkle = {12}, LeftHip = {30, 0, -8}, LeftKnee = {-36}, LeftAnkle = {8}}
    -- ancang-ancang: pinggang memutar ke kanan, pedang ditarik rendah ke belakang
    local ANGKAT = {Root = {-10, -28}, Waist = {-14, -38}, Neck = {10, 52}, RightShoulder = {52, -105, 10},
        RightElbow = {55}, RightWrist = {-25}, LeftShoulder = {62, -40, -10}, LeftElbow = {70},
        RightHip = {-30, -15, 14}, RightKnee = {-42}, RightAnkle = {20}, LeftHip = {55, 0, -10},
        LeftKnee = {-70}, LeftAnkle = {16}}
    -- tebasan: lengan menyapu mendatar, badan ikut terbawa
    local TEBAS = {Root = {-14, 30}, Waist = {-12, 42}, Neck = {8, -58}, RightShoulder = {74, 58, 0},
        RightElbow = {6}, RightWrist = {-10}, LeftShoulder = {-30, -20, -45}, LeftElbow = {20},
        RightHip = {-42, 10, 10}, RightKnee = {-22}, RightAnkle = {22}, LeftHip = {62, 0, -12},
        LeftKnee = {-72}, LeftAnkle = {12}}
    local LANJUT = {Root = {-12, 36}, Waist = {-16, 52}, Neck = {10, -70}, RightShoulder = {55, 88, -8},
        RightElbow = {22}, RightWrist = {-20}, LeftShoulder = {-36, -20, -50}, LeftElbow = {28},
        RightHip = {-40, 10, 10}, RightKnee = {-24}, RightAnkle = {22}, LeftHip = {60, 0, -12},
        LeftKnee = {-70}, LeftAnkle = {12}}
    local TURUN = {Neck = {4}, Waist = {-3}, RightShoulder = {14, 0, 8}, RightElbow = {24}, RightWrist = {-20},
        LeftShoulder = {4, 0, -8}, LeftElbow = {14}}

    local function antara(a, b, k)
        local h = {}
        for _, n in ipairs(DAFTAR) do
            local x, y = a[n] or {}, b[n] or {}
            h[n] = {campur(x[1] or 0, y[1] or 0, k), campur(x[2] or 0, y[2] or 0, k), campur(x[3] or 0, y[3] or 0, k)}
        end
        return h
    end
    local function spline(a, b, c, d, u)
        return 0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u * u * u)
    end
    local function lintasan(kunci, t)
        local i = 1
        while i < #kunci - 1 and kunci[i + 1][1] <= t do i = i + 1 end
        local a, b = kunci[i], kunci[i + 1]
        local u = klem((t - a[1]) / (b[1] - a[1]))
        u = u * u * (3 - 2 * u)
        local p0, p3 = kunci[i - 1] or a, kunci[i + 2] or b
        local h = {}
        for _, n in ipairs(DAFTAR) do
            local v = {}
            for k = 1, 3 do
                v[k] = spline((p0[2][n] or {})[k] or 0, (a[2][n] or {})[k] or 0,
                    (b[2][n] or {})[k] or 0, (p3[2][n] or {})[k] or 0, u)
            end
            h[n] = v
        end
        return h
    end
    local TEBASAN = {{0, SIAP}, {0.35, SIAP}, {T_TEBAS - 0.12, ANGKAT}, {T_TEBAS, ANGKAT},
        {T_TEBAS + 0.17, TEBAS}, {T_KENA + 0.25, LANJUT}, {T_KENA + 0.75, LANJUT}, {T_JALAN - 0.15, TURUN}, {T_JALAN, TURUN}}
    local function poseWaktu(t, q)
        if t < T_JALAN then return lintasan(TEBASAN, t) end
        local s, c = math.sin(q), math.cos(q)
        local jalan = {Root = {-3, 5 * s}, Waist = {-4, -9 * s}, Neck = {3, 4 * s},
            RightShoulder = {14 - 12 * s, 0, 8}, RightElbow = {24}, RightWrist = {-20},
            LeftShoulder = {30 * s, 0, -7}, LeftElbow = {18 + 14 * math.max(s, 0)},
            RightHip = {32 * s}, RightKnee = {-6 - 48 * math.max(c, 0)}, RightAnkle = {-10 * s},
            LeftHip = {-32 * s}, LeftKnee = {-6 - 48 * math.max(-c, 0)}, LeftAnkle = {10 * s}}
        return antara(TURUN, jalan, halus(T_JALAN, T_JALAN + 0.6, t))
    end

    -- pegas per sendi: ujung tubuh menyusul belakangan, jadi tidak patah-patah
    local KAKU = {Root = 260, Waist = 230, Neck = 110, RightShoulder = 420, RightElbow = 260, RightWrist = 180,
        LeftShoulder = 190, LeftElbow = 130, LeftWrist = 110}
    local function lentur(simpan, tuju, dt, t)
        local h = {}
        for _, n in ipairs(DAFTAR) do
            local k = KAKU[n] or 300
            local j = simpan[n]
            local x = tuju[n] or {}
            if not j then
                j = {x = {x[1] or 0, x[2] or 0, x[3] or 0}, v = {0, 0, 0}}
                simpan[n] = j
            end
            local sisa = dt
            while sisa > 0 do
                local d = math.min(sisa, 1 / 120)
                for i = 1, 3 do
                    j.v[i] = j.v[i] + (((x[i] or 0) - j.x[i]) * k - j.v[i] * 1.7 * math.sqrt(k)) * d
                    j.x[i] = j.x[i] + j.v[i] * d
                end
                sisa = sisa - d
            end
            h[n] = {j.x[1], j.x[2], j.x[3]}
        end
        local napas = math.sin(t * 2.3)
        h.Waist[1] = h.Waist[1] + 1.6 * napas
        h.RightShoulder[3] = h.RightShoulder[3] + 1.2 * napas
        h.LeftShoulder[3] = h.LeftShoulder[3] - 1.2 * napas
        return h
    end

    -- titik terendah kaki, supaya telapak selalu menapak tanah
    local function dasarKaki(rangka)
        local y = math.huge
        for _, n in ipairs(rangka.urutan) do
            if n.peran and (n.peran:find("Ankle") or n.peran:find("Knee") or n.peran:find("Hip")) then
                local cf, u = n.part.CFrame, n.part.Size / 2
                local tinggi = math.abs(cf.RightVector.Y) * u.X + math.abs(cf.UpVector.Y) * u.Y + math.abs(cf.LookVector.Y) * u.Z
                y = math.min(y, cf.Position.Y - tinggi)
            end
        end
        return y
    end
    local function tapakkan(rangka, lantai)
        local y = dasarKaki(rangka)
        if y == math.huge then return end
        local g = Vector3.new(0, lantai - y, 0)
        rangka.akar.cf = rangka.akar.cf + g
        rangka.akar.part.CFrame = rangka.akar.cf
        for _, n in ipairs(rangka.urutan) do
            n.cf = n.cf + g
            n.part.CFrame = n.cf
        end
    end

    -- rangka karakter: mendukung Motor6D (lama) dan AnimationConstraint (Avatar Joint Upgrade)
    local function susunRangka(model, akar)
        local sambung, las = {}, {}
        for _, o in ipairs(model:GetDescendants()) do
            if o:IsA("Motor6D") then
                if o.Part0 and o.Part1 then table.insert(sambung, {o.Part0, o.Part1, o.C0, o.C1}) end
            elseif o:IsA("AnimationConstraint") then
                local a0, a1 = o.Attachment0, o.Attachment1
                if a0 and a1 then table.insert(sambung, {a0.Parent, a1.Parent, a0.CFrame, a1.CFrame}) end
            elseif o:IsA("Weld") or o:IsA("ManualWeld") or o:IsA("WeldConstraint") then
                if o.Part0 and o.Part1 then table.insert(las, {o.Part0, o.Part1}) end
            elseif o:IsA("RigidConstraint") then
                local a0, a1 = o.Attachment0, o.Attachment1
                if a0 and a1 then table.insert(las, {a0.Parent, a1.Parent}) end
            end
        end
        local rangka = {akar = {part = akar, dasar = CFrame.new(), cf = akar.CFrame}, urutan = {}}
        local simpul, antre, i = {[akar] = rangka.akar}, {akar}, 1
        while antre[i] do
            local p = antre[i]
            i += 1
            for _, s in ipairs(sambung) do
                local a, b, c0, c1 = s[1], s[2], s[3], s[4]
                if b == p then a, b, c0, c1 = b, a, c1, c0 end
                if a == p and not simpul[b] then
                    local rel = c0 * c1:Inverse()
                    local n = {part = b, induk = simpul[p], pivot = c0.Position, rel = rel,
                        dasar = simpul[p].dasar * (rel - rel.Position), peran = PERAN[b.Name]}
                    simpul[b] = n
                    table.insert(rangka.urutan, n)
                    table.insert(antre, b)
                end
            end
        end
        -- bagian yang hanya dilas (rambut, topi, dll.)
        local function tempel(part, induk)
            local n = {part = part, induk = induk, rel = induk.part.CFrame:ToObjectSpace(part.CFrame), dasar = induk.dasar}
            simpul[part] = n
            table.insert(rangka.urutan, n)
        end
        local berubah = true
        while berubah do
            berubah = false
            for _, w in ipairs(las) do
                if simpul[w[1]] and not simpul[w[2]] then tempel(w[2], simpul[w[1]]); berubah = true
                elseif simpul[w[2]] and not simpul[w[1]] then tempel(w[1], simpul[w[2]]); berubah = true end
            end
        end
        for _, p in ipairs(model:GetDescendants()) do
            if p:IsA("BasePart") and not simpul[p] then
                local dekat, jarak = rangka.akar, math.huge
                for q, n in pairs(simpul) do
                    local d = (q.Position - p.Position).Magnitude
                    if d < jarak then dekat, jarak = n, d end
                end
                tempel(p, dekat)
            end
        end
        return rangka
    end

    local function pasangPose(rangka, cfAkar, pose)
        rangka.akar.cf, rangka.akar.part.CFrame = cfAkar, cfAkar
        for _, n in ipairs(rangka.urutan) do
            local s = n.peran and pose[n.peran]
            if s then
                local R = CFrame.Angles(0, math.rad(s[2] or 0), 0) * CFrame.Angles(math.rad(s[1] or 0), 0, 0)
                    * CFrame.Angles(0, 0, math.rad(s[3] or 0))
                local P = n.induk.dasar
                n.cf = n.induk.cf * CFrame.new(n.pivot) * (P:Inverse() * R * P) * CFrame.new(-n.pivot) * n.rel
            else
                n.cf = n.induk.cf * n.rel
            end
            n.part.CFrame = n.cf
        end
    end

    -- ===== Pedang (dibuat skrip, jadi tidak perlu punya pedang di game) =====
    local function buatPedang(folder)
        local daftar = {}
        local function p(ukuran, cf, warna, bahan, kelas)
            local x = bagian(folder, warna, bahan, kelas)
            x.Size, x.Transparency = ukuran, 0
            table.insert(daftar, {part = x, rel = cf})
            return x
        end
        local perak, Logam = Color3.fromRGB(205, 215, 228), Enum.Material.Metal
        local bilah = p(Vector3.new(0.12, 0.45, 3.6), CFrame.new(0, 0, -2.3), perak, Logam)
        p(Vector3.new(0.22, 0.22, 1), CFrame.new(0, 0, 0.15), Color3.fromRGB(45, 30, 28), Enum.Material.Fabric)
        p(Vector3.new(0.3, 1.1, 0.22), CFrame.new(0, 0, -0.42), Color3.fromRGB(230, 180, 60), Logam)
        p(Vector3.new(0.14, 0.07, 3.6), CFrame.new(0, 0.26, -2.3), BIRU)
        p(Vector3.new(0.12, 0.225, 0.45), CFrame.new(0, 0.1125, -4.325), perak, Logam, "WedgePart")
        p(Vector3.new(0.12, 0.225, 0.45), CFrame.new(0, -0.1125, -4.325) * CFrame.Angles(0, 0, math.pi), perak, Logam, "WedgePart")
        local a0 = bikin("Attachment", {Position = Vector3.new(0, 0, 1.6)}, bilah)
        local a1 = bikin("Attachment", {Position = Vector3.new(0, 0, -2.1)}, bilah)
        local jejak = bikin("Trail", {Attachment0 = a0, Attachment1 = a1, Lifetime = 0.22, LightEmission = 1,
            Enabled = false, MinLength = 0.05, Color = ColorSequence.new(TERANG, BIRU),
            Transparency = NumberSequence.new(0.1, 1)}, bilah)
        return daftar, jejak
    end

    -- ===== Retakan: isi putih, tepi gelap, retak rambut, pendar, percikan =====
    local N = 16
    local function buatRetakan(folder)
        local r = {titik = {}, isi = {}, tepi = {}, rambut = {}}
        for i = 0, N do
            local ujung = i == 0 or i == N
            r.titik[i] = {x = ujung and 0 or (math.random() - 0.5) * 1.2, ki = 0.5 + math.random(), ka = 0.5 + math.random()}
        end
        local gelap = Color3.fromRGB(28, 12, 46)
        for i = 1, N do
            r.isi[i] = {duaBaji(folder), duaBaji(folder)}
            r.tepi[i] = {bagian(folder, gelap, Enum.Material.SmoothPlastic), bagian(folder, gelap, Enum.Material.SmoothPlastic)}
        end
        for i = 1, 12 do
            local c = {i = math.random(2, N - 2), sisi = i % 2 == 0 and 1 or -1, ruas = {}}
            local x, y = 0, 0
            for j = 1, 3 do
                local nx, ny = x + c.sisi * (0.35 + math.random() * 0.7), y + (math.random() - 0.5) * 1.4
                c.ruas[j] = {x0 = x, y0 = y, x1 = nx, y1 = ny, p = bagian(folder, TERANG)}
                x, y = nx, ny
            end
            r.rambut[i] = c
        end
        r.halo = {bagian(folder, TERANG), bagian(folder, TERANG)}
        for _, h in ipairs(r.halo) do bikin("SpecialMesh", {MeshType = Enum.MeshType.Sphere}, h) end
        r.sumber = bagian(folder, TERANG)
        if PENDAR then
            local papan = bikin("BillboardGui", {LightInfluence = 0, Size = UDim2.fromScale(1, 1)}, r.sumber)
            r.pendar = bikin("ImageLabel", {Image = PENDAR, BackgroundTransparency = 1, ImageTransparency = 1,
                Size = UDim2.fromScale(1, 1)}, papan)
        end
        r.lampu = bikin("PointLight", {Range = 36, Brightness = 0, Color = TERANG}, r.sumber)
        r.percik = bikin("ParticleEmitter", {Rate = 0, Lifetime = NumberRange.new(0.5, 1.1), Speed = NumberRange.new(2, 7),
            SpreadAngle = Vector2.new(180, 180), LightEmission = 1, Color = ColorSequence.new(TERANG, BIRU),
            Size = NumberSequence.new(0.45, 0)}, r.sumber)
        return r
    end

    local function lebarRetak(t)
        if t < T_KENA then return 0, 0, 1 end
        local w = 0.05
            + 0.35 * halus(T_KENA + 0.4, T_KENA + 0.55, t) -- melebar sedikit demi sedikit
            + 0.45 * halus(T_KENA + 0.9, T_KENA + 1.05, t)
            + 0.55 * halus(T_KENA + 1.4, T_KENA + 1.55, t)
            + 0.9 * halus(T_JALAN, T_PUTIH - 1.2, t)
            + 7 * halus(T_PUTIH - 1.2, T_PUTIH, t) ^ 2     -- menelan layar
        return w, halus(T_KENA, T_KENA + 0.22, t), 1 + 0.5 * halus(T_PUTIH - 1.6, T_PUTIH, t)
    end

    local function aturRetakan(r, pusat, normal, w, muncul, tinggi, t)
        local kanan = ATAS:Cross(normal).Unit
        local H, ada = 7.5 * tinggi, muncul > 0
        local L, R = {}, {}
        for i = 0, N do
            local u = 0.5 + math.max(-muncul / 2, math.min(muncul / 2, i / N - 0.5))
            local profil = math.abs(math.sin(math.pi * u)) ^ 0.7
            local p = r.titik[i]
            local getar = 1 + 0.25 * math.noise(i * 1.7, t * 9)
            local tengah = pusat + kanan * (p.x * math.min(1, 0.35 + w)) + ATAS * ((u - 0.5) * H)
            L[i] = tengah - kanan * (w * profil * p.ki * getar)
            R[i] = tengah + kanan * (w * profil * p.ka * getar)
        end
        local mundur, lebih = normal * -0.05, kanan * 0.1
        for i = 1, N do
            if ada then
                segitiga(r.isi[i][1], L[i - 1], R[i - 1], R[i], 0)
                segitiga(r.isi[i][2], L[i - 1], R[i], L[i], 0)
            end
            ruas(r.tepi[i][1], L[i - 1] - lebih + mundur, L[i] - lebih + mundur, 0.17, ada and 0 or 1)
            ruas(r.tepi[i][2], R[i - 1] + lebih + mundur, R[i] + lebih + mundur, 0.17, ada and 0 or 1)
        end
        local panjang = klem((w - 0.1) / 1.4) * muncul
        for _, c in ipairs(r.rambut) do
            local pangkal = c.sisi > 0 and R[c.i] or L[c.i]
            for j, s in ipairs(c.ruas) do
                local k = klem(panjang * 3 - (j - 1))
                local a = pangkal + kanan * s.x0 + ATAS * s.y0
                local b = a:Lerp(pangkal + kanan * s.x1 + ATAS * s.y1, k)
                ruas(s.p, a, b, 0.11 - j * 0.025, k > 0 and 0 or 1)
            end
        end
        for i, h in ipairs(r.halo) do
            h.Size = Vector3.new(w * (i == 1 and 3 or 5.5) + 0.6, H * (i == 1 and 1.05 or 1.3) * muncul + 0.1, 0.1)
            h.CFrame = CFrame.lookAt(pusat - normal * (0.3 + i * 0.1), pusat + normal)
            h.Transparency = ada and not r.pendar and (i == 1 and 0.85 or 0.93) or 1
        end
        if r.pendar then
            r.pendar.Parent.Size = UDim2.fromScale(w * 6 + 4, H * 1.5 * muncul + 0.1)
            r.pendar.ImageTransparency = ada and 1 - 0.85 * klem(0.3 + w) or 1
        end
        r.sumber.Size = Vector3.new(0.4, math.max(H * muncul * 0.8, 0.05), 0.4)
        r.sumber.CFrame = CFrame.lookAt(pusat, pusat + normal)
        r.lampu.Brightness = ada and 1 + 5 * klem(w / 2) or 0
        r.percik.Rate = ada and 12 + 60 * klem(w / 2.5) or 0
    end

    -- gelombang tebasan berbentuk bulan sabit, melesat ke titik retakan
    local function aturGelombang(g, ctx, t)
        local k = (t - T_TEBAS - 0.1) / (T_KENA - T_TEBAS - 0.1)
        if k <= 0 or k >= 1 then
            for _, s in ipairs(g) do
                for _, w in ipairs(s) do w[1].Transparency, w[2].Transparency = 1, 1 end
            end
            return
        end
        local F = ctx.F
        local pusat = (ctx.awal + F * 2 + ATAS * 0.2):Lerp(ctx.retak, k * k)
        local KANAN = F:Cross(ATAS).Unit
        local R = 2 + 2.6 * k
        local luar, dalam = {}, {}
        for i = 0, #g do
            local a = math.rad(-80 + i * 160 / #g)
            luar[i] = pusat + F * (math.cos(a) * R * 0.55) + KANAN * (math.sin(a) * R) + ATAS * (math.sin(a) * R * 0.18)
            dalam[i] = luar[i] - F * (1.4 * math.max(math.cos(a * 9 / 7), 0))
        end
        for i, s in ipairs(g) do
            segitiga(s[1], luar[i - 1], dalam[i - 1], dalam[i], 0.15)
            segitiga(s[2], luar[i - 1], dalam[i], luar[i], 0.15)
        end
    end

    -- ===== Lapisan layar: pendar, sinar, bar sinematik, kilat putih =====
    local function buatLayar()
        local sg = Instance.new("ScreenGui")
        sg.Name, sg.IgnoreGuiInset, sg.DisplayOrder, sg.ResetOnSpawn = "SMutasiRetakan", true, 2001, false
        sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        pcall(function() sg.ScreenInsets = Enum.ScreenInsets.None end)
        sg.Parent = gethui and gethui() or game:GetService("CoreGui")
        local function kotak(z, warna, trans, jangkar)
            return bikin("Frame", {BorderSizePixel = 0, AnchorPoint = jangkar or Vector2.new(0.5, 0.5),
                BackgroundColor3 = warna, BackgroundTransparency = trans, ZIndex = z}, sg)
        end
        local l = {sg = sg, bulat = {}, sinar = {}}
        for i = 1, PENDAR and 2 or 4 do
            if PENDAR then
                l.bulat[i] = bikin("ImageLabel", {Image = PENDAR, BackgroundTransparency = 1, ImageTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 2}, sg)
            else
                l.bulat[i] = kotak(2, TERANG, 1)
                bikin("UICorner", {CornerRadius = UDim.new(0.5, 0)}, l.bulat[i])
            end
        end
        for i = 1, 12 do
            l.sinar[i] = kotak(3, TERANG, 1)
            bikin("UIGradient", {Transparency = NumberSequence.new(0, 1)}, l.sinar[i])
        end
        l.putih = kotak(10, TERANG, 1, Vector2.new(0, 0))
        l.putih.Size = UDim2.fromScale(1, 1)
        l.barAtas = kotak(12, Color3.new(0, 0, 0), 0, Vector2.new(0, 0))
        l.barBawah = kotak(12, Color3.new(0, 0, 0), 0, Vector2.new(0, 1))
        l.barBawah.Position = UDim2.fromScale(0, 1)
        l.teks = bikin("TextLabel", {AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
            BackgroundTransparency = 1, Text = "ketuk untuk lewati", Font = Enum.Font.GothamMedium,
            TextSize = 13, TextColor3 = Color3.fromRGB(170, 170, 180), ZIndex = 13}, sg)
        l.ketuk = bikin("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 14}, sg)
        return l
    end
    local function aturBar(l, tinggi)
        l.barAtas.Size, l.barBawah.Size = UDim2.new(1, 0, 0, tinggi), UDim2.new(1, 0, 0, tinggi)
        l.teks.Size = UDim2.new(1, 0, 0, tinggi)
    end
    local function aturLayar(l, kam, pusat, w, muncul, t)
        local besar = l.sg.AbsoluteSize
        if besar.X < 1 then besar = kam.ViewportSize end
        local v = kam:WorldToViewportPoint(pusat)
        local sisi = math.min(besar.X, besar.Y)
        local kuat = (v.Z > 0 and muncul > 0) and klem(0.12 + w / 2.6) or 0
        for i, o in ipairs(l.bulat) do
            local tekstur = o:IsA("ImageLabel")
            local d = sisi * (tekstur and (i == 1 and 0.75 or 1.6) or 0.12 + 0.17 * i) * (0.5 + kuat)
            o.Position, o.Size = UDim2.fromOffset(v.X, v.Y), UDim2.fromOffset(d * 0.7, d)
            if tekstur then
                o.ImageTransparency = 1 - (i == 1 and 0.45 or 0.3) * kuat
            else
                o.BackgroundTransparency = 1 - 0.09 * kuat
            end
        end
        local dekat = halus(T_JALAN + 0.1, T_JALAN + 1.7, t) -- sinar diredam saat karakter di depan
        for i, o in ipairs(l.sinar) do
            local a = math.rad(i * 30 + t * 9)
            local pjg = sisi * (0.25 + 0.55 * kuat) * (0.7 + 0.6 * math.abs(math.noise(i * 2.3, t * 1.7)))
            local jari = sisi * 0.07 + pjg / 2
            o.Position = UDim2.fromOffset(v.X + math.cos(a) * jari, v.Y + math.sin(a) * jari)
            o.Size = UDim2.fromOffset(pjg, 2 + 9 * kuat * (i % 3 + 1) / 3)
            o.Rotation = math.deg(a)
            o.BackgroundTransparency = 1 - 0.5 * kuat * (1 - 0.6 * dekat)
        end
        local kilat = t >= T_KENA and math.exp(-(t - T_KENA) * 9) * 0.75 or 0
        l.putih.BackgroundTransparency = 1 - math.max(kilat, halus(T_PUTIH - 0.9, T_PUTIH, t))
        aturBar(l, besar.Y * 0.1 * halus(0, 0.5, t))
    end

    -- ===== Kamera: samping (karakter kanan, retakan kiri) -> belakang (keduanya di tengah) =====
    local function guncang(t)
        local g = 0.12 * halus(T_PUTIH - 1.4, T_PUTIH, t)
        for i, s in ipairs({T_KENA, T_KENA + 0.4, T_KENA + 0.9, T_KENA + 1.4}) do
            if t >= s then g += math.exp(-(t - s) * 10) * (i == 1 and 0.7 or 0.35) end
        end
        return g
    end
    local function kameraWaktu(ctx, t, s)
        local c = ctx.awal + ctx.F * math.min(s, JARAK - 2.5)
        local m = halus(T_JALAN - 0.3, T_JALAN + 1.8, t)
        local a = m * math.pi / 2
        local arah = ctx.sisi * math.cos(a) - ctx.F * math.sin(a)
        local pivot = ctx.fokus:Lerp(c + ATAS * 0.5, m)
        local dekat = 1 - 0.18 * halus(T_KENA + 1, T_JALAN - 1, t) * (1 - m)
        local pos = pivot + arah * (campur(ctx.d, ctx.dBelakang, m) * dekat) + ATAS * campur(1.2, 2, m)
        local lihat = ctx.fokus:Lerp(c + ATAS * 0.6, m)
        -- saat diayun: sudut rendah mendongak ke sabit
        local r = 1 - halus(T_TEBAS + 0.5, T_TEBAS + 1.3, t)
        if r > 0 then
            pos = pos:Lerp(ctx.awal + ctx.sisi * 9 - ctx.F * 3 - ATAS * 1.5, r)
            lihat = lihat:Lerp(ctx.awal + ATAS * 3.5, r)
        end
        return CFrame.lookAt(pos, lihat), campur(ctx.fov, 52, m)
    end

    local function terhalang(dari, ke, params)
        for _ = 1, 6 do
            local kena = workspace:Raycast(dari, ke - dari, params)
            if not kena then return false end
            if kena.Instance.Transparency < 0.9 then return true end
            params:AddToFilter(kena.Instance) -- lewati kotak zona yang tak terlihat
        end
        return true
    end
    -- cari arah yang lapang untuk retakan dan kamera
    local function pilihArah(akar, kar, d)
        local lihat = akar.CFrame.LookVector
        lihat = Vector3.new(lihat.X, 0, lihat.Z)
        lihat = lihat.Magnitude > 0.1 and lihat.Unit or Vector3.new(0, 0, -1)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {kar}
        local asal = akar.Position + ATAS * 1.5
        for _, sudut in ipairs({0, 45, -45, 90, -90, 135, -135, 180}) do
            local F = CFrame.Angles(0, math.rad(sudut), 0) * lihat
            local fokus = asal + F * (JARAK / 2)
            if not terhalang(asal, asal + F * (JARAK + 1), params)
                and not terhalang(fokus, fokus + ATAS:Cross(F) * d, params) then
                return F
            end
        end
        return lihat
    end

    -- ===== Karakter asli: disembunyikan di layarmu selama adegan =====
    -- ===== Hewan tunggangan: tidak ikut disalin, disembunyikan selama adegan =====
    local BADAN = {}
    for _, n in ipairs({"HumanoidRootPart", "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg",
        "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm",
        "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot"}) do
        BADAN[n] = true
    end
    local function cariTunggangan(kar)
        local hasil, sudah = {}, {}
        local function tambah(o)
            if o and not sudah[o] then sudah[o] = true; table.insert(hasil, o) end
        end
        local function kecil(m) return m:GetExtentsSize().Magnitude < 40 end
        local function dariLuar(part)
            if not part or part:IsDescendantOf(kar) then return end
            local m = part:FindFirstAncestorWhichIsA("Model")
            if m and m ~= workspace and kecil(m) then
                while m.Parent and m.Parent ~= workspace and m.Parent:IsA("Model") and kecil(m.Parent) do m = m.Parent end
                if not game:GetService("Players"):GetPlayerFromCharacter(m) then tambah(m) end
            elseif not part.Anchored then
                tambah(part)
            end
        end
        -- 1) model di dalam karakter
        for _, o in ipairs(kar:GetChildren()) do
            if o:IsA("Model") and o:FindFirstChildWhichIsA("BasePart", true) and o:GetExtentsSize().Magnitude > 3 then
                tambah(o)
            end
        end
        local akar = kar:FindFirstChild("HumanoidRootPart")
        if not akar then return hasil end
        -- 2) tersambung weld / motor, atau sedang diduduki
        for _, p in ipairs(akar:GetConnectedParts(true)) do dariLuar(p) end
        local hum = kar:FindFirstChildOfClass("Humanoid")
        if hum then dariLuar(hum.SeatPart) end
        -- 3) tidak tersambung: model hewan yang ada tepat di bawah badan
        local saring = OverlapParams.new()
        saring.FilterType, saring.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, {kar}
        for _, p in ipairs(workspace:GetPartBoundsInBox(akar.CFrame * CFrame.new(0, -2, 0), Vector3.new(2, 3, 2), saring)) do
            local m = p:FindFirstAncestorWhichIsA("Model")
            if m and m ~= workspace and (m:FindFirstChildWhichIsA("Humanoid", true)
                or m:FindFirstChildWhichIsA("AnimationController", true)) then
                dariLuar(p)
            end
        end
        return hasil
    end
    local function buangTunggangan(model)
        for _, o in ipairs(model:GetChildren()) do
            if (o:IsA("BasePart") and not BADAN[o.Name])
                or (o:IsA("Model") and o:FindFirstChildWhichIsA("BasePart", true) and o:GetExtentsSize().Magnitude > 3) then
                o:Destroy()
            end
        end
    end

    local function sembunyiAsli(ctx)
        local k = player.Character
        if not k then return end
        if k ~= ctx.kCache or os.clock() > ctx.segar then
            ctx.kCache, ctx.segar, ctx.asliPart = k, os.clock() + 0.5, {}
            for _, o in ipairs(k:GetDescendants()) do
                if o:IsA("BasePart") or o:IsA("Decal") then table.insert(ctx.asliPart, o) end
            end
            local h = k:FindFirstChildOfClass("Humanoid")
            if h and ctx.nama[h] == nil then
                ctx.nama[h] = h.DisplayDistanceType
                h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            end
        end
        for _, o in ipairs(ctx.asliPart) do o.LocalTransparencyModifier = 1 end
        if os.clock() > (ctx.cekHewan or 0) then
            ctx.cekHewan, ctx.hewan = os.clock() + 0.25, ctx.hewan or {}
            for _, m in ipairs(cariTunggangan(k)) do
                if m:IsA("BasePart") then ctx.hewan[m] = true end
                for _, o in ipairs(m:GetDescendants()) do
                    if o:IsA("BasePart") or o:IsA("Decal") then ctx.hewan[o] = true end
                end
            end
        end
        for o in pairs(ctx.hewan) do o.LocalTransparencyModifier = 1 end
    end
    local function sembunyiGui(ctx)
        ctx.gui = ctx.gui or {}
        local function tutup(induk, semua)
            if not induk then return end
            for _, o in ipairs(induk:GetChildren()) do
                if o:IsA("ScreenGui") and o.Enabled and o.Name ~= "SMutasiRetakan" and (semua or o.Name:sub(1, 7) == "SMutasi") then
                    o.Enabled = false
                    table.insert(ctx.gui, o)
                end
            end
        end
        tutup(player:FindFirstChildOfClass("PlayerGui"), true)
        tutup(gethui and gethui() or game:GetService("CoreGui"), false)
    end

    local function matikan(ctx)
        if not RESPAWN or ctx.mati then return end
        ctx.mati = true
        local h = ctx.kar:FindFirstChildOfClass("Humanoid")
        if h and h.Health > 0 then
            h.Health = 0
            ctx.kar:BreakJoints()
        end
    end

    local function jarakJalan(t)
        local maju = 0.9 * halus(T_TEBAS, T_TEBAS + 0.25, t)
        local u = klem((t - T_JALAN) / (T_PUTIH - 0.15 - T_JALAN))
        return maju + (u + u * u * (3 - 2 * u)) / 2 * (JARAK + 1.5 - 0.9)
    end

    -- ===== Pembuka: bilah energi berlapis, lingkaran rune, lalu tersedot ke pedang =====
    local PRA = 5.6
    -- {muncul, kanan, tinggi, belakang, panjang, lebar, miring}
    local BILAH = {{0.5, 5.5, 6.0, 1, 5.5, 0.85, -68}, {1.0, -4.8, 6.2, 2, 8, 1.2, 40}, {1.5, 6.2, 1.8, 1, 6.5, 0.95, 28},
        {1.9, -6.5, 2.2, 0, 6, 0.9, -68}, {2.3, 2.8, 4.8, 5, 4, 0.65, -75}, {2.8, -0.5, 9.0, 3, 15, 1.9, -6}}
    local UNGUE, ROSA = Color3.fromRGB(135, 45, 255), Color3.fromRGB(255, 35, 90)
    local N = 10

    local function susunPra(ctx)
        local f = bikin("Folder", {Name = "Pra"}, ctx.folder)
        local d = (ctx.F * 0.85 + ctx.sisi * 0.5).Unit
        local p = {f = f, d = d, kanan = (-d):Cross(ATAS).Unit, bilah = {}, serpih = {}, rune = {}, kejut = {}, percik = {}}
        local function garisNeon(warna) return bagian(f, warna) end
        for i, b in ipairs(BILAH) do
            local o = {data = b, pendar = {}, isi = {}, tepi = {}, arus = {}, kunci = ""}
            for n = 1, N * 2 do
                o.pendar[n] = {bagian(f, ROSA, nil, "WedgePart"), bagian(f, ROSA, nil, "WedgePart")}
                o.isi[n] = {bagian(f, Color3.fromRGB(38, 0, 32), Enum.Material.SmoothPlastic, "WedgePart"),
                    bagian(f, Color3.fromRGB(38, 0, 32), Enum.Material.SmoothPlastic, "WedgePart")}
                o.tepi[n] = garisNeon(Color3.fromRGB(255, 120, 150))
            end
            for n, warna in ipairs({UNGUE, ROSA, Color3.fromRGB(255, 220, 240)}) do
                o.arus[n] = {}
                for m = 1, N do o.arus[n][m] = garisNeon(warna) end
            end
            p.bilah[i] = o
        end
        for i = 1, 56 do p.serpih[i] = {p = garisNeon(i % 3 == 0 and ROSA or UNGUE), a = math.random() * 6.28,
            r = 2.5 + math.random() * 8, y = math.random() * 8 - 2.5, q = math.random(), u = 0.15 + math.random() * 0.35} end
        for i = 1, 72 do p.rune[i] = garisNeon(i <= 48 and ROSA or UNGUE) end
        for i = 1, 28 do p.kejut[i] = garisNeon(Color3.fromRGB(255, 190, 215)) end
        for i = 1, 24 do p.percik[i] = {p = garisNeon(i % 2 == 0 and TERANG or ROSA),
            d = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5).Unit, l = 1.5 + math.random() * 4} end
        local lampu = bagian(f, ROSA)
        p.lampu = bikin("PointLight", {Color = ROSA, Range = 18, Brightness = 0}, lampu)
        lampu.Position = ctx.awal - ctx.F * 0.5 + ATAS * 2
        ctx.pra = p
    end

    -- bentuk satu bilah: k = besar (0..1), tarik = tersedot ke pedang (0..1)
    local function bentukBilah(ctx, o, i, k, tarik, t)
        local p, b = ctx.pra, o.data
        local pusat = ctx.awal + p.kanan * b[2] + ATAS * (b[3] + math.sin(t * 1.7 + i) * 0.18 * (1 - tarik)) - p.d * b[4]
        pusat = pusat:Lerp(ctx.tangan.cf.Position, tarik)
        local a = math.rad(b[7] + tarik * 220)
        local u = p.kanan * math.cos(a) + ATAS * math.sin(a)
        local v = ATAS * math.cos(a) - p.kanan * math.sin(a)
        local ukur = k * (1 - tarik)
        local function titik(x, arah, maju)
            local lengkung = math.sin(math.pi * klem(x))
            return pusat + u * ((x - 0.5) * b[5] * ukur) + v * (lengkung * b[6] * ukur * (0.4 + arah)) + p.d * (maju or 0)
        end
        local ada = ukur > 0.03
        -- badan hanya dihitung ulang saat bentuknya berubah (hemat di HP)
        local kunci = string.format("%.2f %.2f", ukur, pusat.Y)
        if kunci ~= o.kunci then
            o.kunci = kunci
            for n = 0, N - 1 do
                local x0, x1 = n / N, (n + 1) / N
                for sisi = 1, 2 do
                    local arah = sisi == 1 and 1 or -1
                    local j = n * 2 + sisi
                    local m0, m1 = titik(x0, 0), titik(x1, 0)
                    local e0, e1 = titik(x0, arah), titik(x1, arah)
                    local l0, l1 = titik(x0, arah * 1.45, -0.12), titik(x1, arah * 1.45, -0.12)
                    segitiga(o.isi[j], m0, m1, sisi == 1 and e0 or e1, ada and 0 or 1)
                    segitiga(o.pendar[j], e0, e1, sisi == 1 and l0 or l1, ada and 0.72 or 1)
                    ruas(o.tepi[j], e0, e1, 0.1, ada and 0 or 1)
                end
            end
        end
        -- arus energi mengalir di dalam bilah
        for s, daftar in ipairs(o.arus) do
            local geser = t * (0.9 + s * 0.35) + s * 2.1 + i
            for n = 1, N do
                local x0, x1 = (n - 1) / N, n / N
                local function y(x) return math.sin(x * (5 + s) - geser * 3) * 0.5 end
                local nyala = math.sin(x0 * 6.28 - geser * 4)
                ruas(daftar[n], titik(x0, y(x0), 0.1), titik(x1, y(x1), 0.1), s == 3 and 0.04 or 0.11,
                    (ada and nyala > -0.3) and (0.1 + 0.5 * (1 - klem(nyala))) or 1)
            end
        end
    end

    local function lingkar(daftar, dari, n, pusat, r, putar, tebal, trans, lewat)
        for i = 1, n do
            local a0 = putar + (i - 1) / n * 6.2832
            local a1 = a0 + 6.2832 / n * (lewat or 1)
            ruas(daftar[dari + i], pusat + Vector3.new(math.cos(a0) * r, 0, math.sin(a0) * r),
                pusat + Vector3.new(math.cos(a1) * r, 0, math.sin(a1) * r), tebal, trans)
        end
    end

    local function bingkaiPra(ctx, t, kam)
        local p = ctx.pra
        local sedot = halus(4.1, 5.15, t)
        for i, o in ipairs(p.bilah) do
            local m = o.data[1]
            local muncul = halus(m, m + 0.35, t)
            local lentur = muncul + math.sin(math.pi * klem((t - m) / 0.5)) * 0.16
            bentukBilah(ctx, o, i, lentur, halus(4.1 + i * 0.09, 4.75 + i * 0.09, t), t)
        end
        -- lingkaran rune di lantai
        local tanah = Vector3.new(ctx.awal.X, ctx.lantai + 0.08, ctx.awal.Z)
        local buka = halus(0.1, 0.9, t)
        local tr = klem(1 - buka * (1 - halus(4.9, 5.5, t)))
        lingkar(p.rune, 0, 32, tanah, 6 * buka, t * 0.6, 0.12, tr)
        lingkar(p.rune, 32, 16, tanah, 4.6 * buka, -t * 1.1, 0.28, tr, 0.45)
        lingkar(p.rune, 48, 24, tanah, 7.4 * buka, -t * 0.35, 0.07, tr, 0.6)
        -- gelombang kejut tiap bilah muncul
        local umur = 1
        for _, b in ipairs(BILAH) do
            if t >= b[1] then umur = (t - b[1]) / 0.45 end
        end
        if t >= 5.15 then umur = (t - 5.15) / 0.45 end
        local q = klem(umur)
        lingkar(p.kejut, 0, 28, tanah + ATAS * 0.1, 1 + 13 * (1 - (1 - q) ^ 3), 0, 0.3 * (1 - q) + 0.02, q)
        -- serpihan energi naik berputar, lalu tersedot ke pedang
        local tangan = ctx.tangan.cf.Position
        for _, h in ipairs(p.serpih) do
            local naik = (h.q + t * h.u) % 1
            local a = h.a + t * 0.5 + sedot * 3
            local pos = ctx.awal + Vector3.new(math.cos(a) * h.r, h.y + naik * 4, math.sin(a) * h.r)
            pos = pos:Lerp(tangan, sedot * sedot)
            local arah = sedot > 0.05 and (tangan - pos) or ATAS
            arah = arah.Magnitude > 0.05 and arah.Unit or ATAS
            ruas(h.p, pos, pos + arah * (0.35 + h.u * 1.6), 0.07, t > 5.15 and 1 or klem(1 - math.sin(math.pi * naik)))
        end
        -- percikan saat pedang dicabut
        local x = klem((t - 5.15) / 0.4)
        for _, h in ipairs(p.percik) do
            local jauh = h.l * (1 - (1 - x) ^ 3)
            ruas(h.p, tangan + h.d * jauh * 0.4, tangan + h.d * jauh, 0.09 * (1 - x) + 0.01, t >= 5.15 and x or 1)
        end
        p.lampu.Brightness = 1 + 3 * sedot

        local layar = kam.ViewportSize
        local jauh = 15 * math.max(1, 0.8 / (layar.X / math.max(layar.Y, 1)))
        local dekat = halus(4.0, 5.3, t)
        local arah = CFrame.Angles(0, math.rad(campur(-22, 12, halus(0, 4.6, t))), 0) * p.d
        local pos = ctx.awal + arah * campur(jauh - t * 0.35, 7.5, dekat) + ATAS * campur(-0.5, 0.9, dekat)
        local g = t >= 5.15 and math.exp(-(t - 5.15) * 9) * 0.25 or 0
        local mulus = halus(0, 0.6, t)
        local cf = CFrame.lookAt(pos, ctx.awal + ATAS * campur(2.6, 0.4, dekat))
            * CFrame.new(math.noise(t * 25, 1) * g, math.noise(t * 25, 7) * g, 0)
        kam.CameraType = Enum.CameraType.Scriptable
        kam.CFrame = ctx.kamAsal:Lerp(cf, mulus)
        kam.FieldOfView = campur(ctx.fovAsal, campur(62, 48, dekat), mulus)
        local gelap = halus(0.2, 1.2, t)
        ctx.warna.Brightness = -0.07 * gelap
        ctx.warna.Contrast = 0.12 * gelap
        ctx.warna.TintColor = TERANG:Lerp(Color3.fromRGB(220, 200, 255), gelap)
        ctx.bloom.Intensity = 0.5 + 0.4 * sedot
    end

    -- ===== Goresan diagonal (vid 1) =====
    local GELAP, DARAH = Color3.fromRGB(42, 0, 22), Color3.fromRGB(255, 30, 75)
    local function baji(f, warna, bahan)
        return {bagian(f, warna, bahan, "WedgePart"), bagian(f, warna, bahan, "WedgePart")}
    end
    local function susunGores(ctx)
        local f = bikin("Folder", {Name = "Gores"}, ctx.folder)
        local g = {isi = {}, buka = {}, tepi = {}, duri = {}, asap = {}, sabit = {}}
        for i = 1, 40 do g.isi[i] = baji(f, GELAP, Enum.Material.SmoothPlastic) end
        for i = 1, 40 do g.buka[i] = baji(f, TERANG) end
        for i = 1, 40 do g.tepi[i] = bagian(f, DARAH) end
        for i = 1, 26 do
            g.duri[i] = {w = baji(f, Color3.fromRGB(75, 0, 30), Enum.Material.SmoothPlastic), x = math.random() * 0.5 + 0.25,
                s = i % 3 == 0 and -1 or 1, p = 1 + math.random() * 3.5, d = math.random()}
        end
        for i = 1, 36 do
            local o = bagian(f, Color3.fromRGB(22, 4, 24), Enum.Material.SmoothPlastic)
            o.Shape = Enum.PartType.Ball
            g.asap[i] = {o = o, x = math.random() * 0.5 + 0.25, y = math.random() * 2 - 1, z = 0.5 + math.random() * 1.6, q = math.random()}
        end
        for i = 1, 36 do g.sabit[i] = baji(f, GELAP, Enum.Material.SmoothPlastic) end
        g.sabitTepi = {}
        for i = 1, 36 do g.sabitTepi[i] = bagian(f, DARAH) end
        g.masuk = {}
        for i = 1, 40 do g.masuk[i] = {p = bagian(f, i % 2 == 0 and TERANG or DARAH),
            y = math.random() * 9 - 2, z = math.random() * 14 - 7, q = math.random()} end
        ctx.gores = g
    end

    local function aturGores(ctx, t, n)
        local g = ctx.gores
        local kanan = ATAS:Cross(n).Unit
        -- sabit besar saat pedang diayun, lalu melesat ke arah goresan
        local ks = halus(T_TEBAS, T_TEBAS + 0.22, t)
        local pergi = halus(T_TEBAS + 0.55, T_KENA - 0.05, t)
        local ada = t >= T_TEBAS and t < T_KENA
        local pusat = (ctx.awal + ATAS * 2):Lerp(ctx.retak, pergi)
        local arahF = ctx.F:Dot(kanan) >= 0 and 1 or -1
        local function busur(x, r)
            local a = math.rad(campur(165, -35, x * ks))
            return pusat + kanan * (math.cos(a) * r * arahF) + ATAS * (math.sin(a) * r)
        end
        for i = 1, 18 do
            local x0, x1 = (i - 1) / 18, i / 18
            local r = 7 * (1 - 0.3 * pergi)
            local l0, l1 = math.sin(math.pi * x0) * 1.9 * (1 - pergi), math.sin(math.pi * x1) * 1.9 * (1 - pergi)
            local a0, a1, b0, b1 = busur(x0, r + l0), busur(x1, r + l1), busur(x0, r - l0), busur(x1, r - l1)
            local tr = ada and 0 or 1
            segitiga(g.sabit[i * 2 - 1], a0, a1, b0, tr)
            segitiga(g.sabit[i * 2], a1, b1, b0, tr)
            ruas(g.sabitTepi[i * 2 - 1], a0, a1, 0.18, tr)
            ruas(g.sabitTepi[i * 2], b0, b1, 0.18, tr)
        end
        -- garis tipis putih -> merah muda -> merah, lalu melebar jadi robekan
        local k = t - T_KENA
        local sudut = math.rad(30)
        local u = kanan * math.cos(sudut) + ATAS * math.sin(sudut)
        local v = ATAS * math.cos(sudut) - kanan * math.sin(sudut)
        local skl = ctx.skala or 1
        local panjang = 56 * skl * halus(0, 0.3, k)
        local lebar = 0.04 + 0.45 * halus(1.2, 1.8, k) + 0.9 * halus(2.2, 2.9, k) + 1.3 * halus(3.0, 4.6, k)
            + 1.5 * halus(T_JALAN - T_KENA + 1.4, T_PUTIH - T_KENA, k)
        lebar *= skl
        local buka = halus(T_JALAN - T_KENA - 1, T_JALAN - T_KENA, k) -- putih terbuka sebelum dimasuki
        local warna = TERANG:Lerp(Color3.fromRGB(255, 130, 165), halus(0.6, 0.9, k)):Lerp(DARAH, halus(0.9, 1.2, k))
        local function titik(x, sisi, l, maju)
            local bentuk = math.sin(math.pi * x) ^ 0.8
            local gerigi = 1 + 0.22 * math.noise(x * 19, sisi * 3, math.floor(t * 12) * 0.37) * halus(2.4, 3.4, k)
            return ctx.retak + u * ((x - 0.5) * panjang) + v * (sisi * l * bentuk * gerigi) + n * maju
        end
        for i = 1, 20 do
            local x0, x1 = (i - 1) / 20, i / 20
            local tr = k >= 0 and 0 or 1
            local a0, a1, b0, b1 = titik(x0, 1, lebar, 0), titik(x1, 1, lebar, 0), titik(x0, -1, lebar, 0), titik(x1, -1, lebar, 0)
            local td = (k >= 1.2) and tr or 1
            segitiga(g.isi[i * 2 - 1], a0, a1, b0, td)
            segitiga(g.isi[i * 2], a1, b1, b0, td)
            g.tepi[i * 2 - 1].Color, g.tepi[i * 2].Color = warna, warna
            ruas(g.tepi[i * 2 - 1], a0, a1, 0.09 + 0.07 * halus(1, 2, k), tr)
            ruas(g.tepi[i * 2], b0, b1, 0.09 + 0.07 * halus(1, 2, k), tr)
            local l = lebar * 0.75 * buka
            local c0, c1, d0, d1 = titik(x0, 1, l, 0.2), titik(x1, 1, l, 0.2), titik(x0, -1, l, 0.2), titik(x1, -1, l, 0.2)
            local tb = buka > 0.01 and 0 or 1
            segitiga(g.buka[i * 2 - 1], c0, c1, d0, tb)
            segitiga(g.buka[i * 2], c1, d1, d0, tb)
        end
        for _, h in ipairs(g.duri) do
            local m = halus(2.5 + h.d * 1.2, 2.9 + h.d * 1.2, k)
            local a, b = titik(h.x - 0.018, h.s, lebar * 0.9, 0.1), titik(h.x + 0.018, h.s, lebar * 0.9, 0.1)
            local ujung = titik(h.x + 0.02, h.s, lebar, 0.1) + v * (h.s * h.p * skl * m) + u * (h.p * skl * 0.35 * m)
            segitiga(h.w, a, b, ujung, m > 0.02 and 0 or 1)
        end
        for _, h in ipairs(g.masuk) do
            local q = (h.q + t * 1.3) % 1
            local dari = ctx.retak - ctx.F * (13 * (1 - q)) + (kanan * h.z + ATAS * h.y) * (1 - q * 0.9)
            ruas(h.p, dari, dari + (ctx.retak - dari) * 0.18, 0.08, (buka > 0.05 and not ctx.skala) and 1 - q or 1)
        end
        local asap = halus(3.0, 4.2, k) * (1 - 0.7 * buka)
        for _, h in ipairs(g.asap) do
            local naik = (h.q + t * 0.22) % 1
            h.o.Position = titik(h.x, h.y >= 0 and 1 or -1, lebar, 0.4) + v * (h.y * naik * 2.2) + u * (naik * 1.5)
            local z = h.z * (0.5 + naik) * asap * skl
            h.o.Size = Vector3.new(z, z, z)
            h.o.Transparency = asap > 0.02 and (0.25 + 0.7 * naik) or 1
        end
    end

    local function bingkai(ctx)
        local t = os.clock() - ctx.t0 - PRA
        local kam = workspace.CurrentCamera
        if t < 0 then
            sembunyiAsli(ctx)
            local tp = t + PRA
            local dt = math.min(math.max(tp - (ctx.tPra or tp), 0), 1 / 20)
            ctx.tPra = tp
            pasangPose(ctx.rangka, CFrame.lookAt(ctx.awal, ctx.awal + ctx.F), lentur(ctx.pegas, poseWaktu(0, 0), dt, tp))
            tapakkan(ctx.rangka, ctx.lantai)
            for _, x in ipairs(ctx.pedang) do x.part.CFrame = ctx.tangan.cf * ctx.genggam * x.rel end
            ctx.jejak.Enabled = false
            bingkaiPra(ctx, tp, kam)
            return
        end
        if ctx.pra then
            ctx.pra.f:Destroy()
            ctx.pra = nil
            ctx.warna.TintColor = TERANG
        end
        if t >= T_JALAN then matikan(ctx) end
        sembunyiAsli(ctx)
        -- karakter salinan
        local s = jarakJalan(t)
        local q = (s - 0.9) * (2 * math.pi / 4.4)
        local pos = ctx.awal + ctx.F * s
        if t > T_JALAN then pos += ATAS * (math.abs(math.cos(q)) * 0.15) end
        local dt = math.min(math.max(t - (ctx.tLalu or t), 0), 1 / 20)
        ctx.tLalu = t
        pasangPose(ctx.rangka, CFrame.lookAt(pos, pos + ctx.F), lentur(ctx.pegas, poseWaktu(t, q), dt, t))
        tapakkan(ctx.rangka, ctx.lantai)
        local genggam = ctx.tangan.cf * ctx.genggam
        -- saat menebas, bilah diluruskan dengan lengan dan dibuat mendatar
        if ctx.bahu then
            local lurus = halus(0.3, T_TEBAS - 0.2, t) * (1 - halus(T_KENA + 0.7, T_JALAN, t))
            local lengan = genggam.Position - ctx.bahu.cf.Position
            local arah = Vector3.new(lengan.X, lengan.Y * 0.25, lengan.Z)
            if lurus > 0 and arah.Magnitude > 0.1 then
                genggam = genggam:Lerp(CFrame.lookAt(genggam.Position, genggam.Position + arah.Unit), lurus)
            end
        end
        for _, p in ipairs(ctx.pedang) do p.part.CFrame = genggam * p.rel end
        ctx.jejak.Enabled = t >= T_TEBAS - 0.02 and t <= T_TEBAS + 0.28
        -- badan "lenyap ke dalam cahaya" saat melewati retakan
        if t > T_JALAN then
            for _, o in ipairs(ctx.pudar) do
                local lewat = (o.induk.Position - ctx.retak):Dot(ctx.F)
                o.obj.Transparency = o.asli + (1 - o.asli) * klem((lewat + 1.4) / 1.8)
            end
        end
        local cf, fov = kameraWaktu(ctx, t, s)
        -- kamera dibuat halus: mengejar posisi tujuan, tanpa guncangan dan tanpa loncat
        local k = 1 - math.exp(-dt * 5.5)
        cf = kam.CFrame:Lerp(cf, k)
        fov = campur(kam.FieldOfView, fov, k)
        kam.CameraType = Enum.CameraType.Scriptable
        kam.CFrame, kam.FieldOfView = cf, fov
        local n = cf.Position - ctx.retak
        n = Vector3.new(n.X, 0, n.Z).Unit
        aturGores(ctx, t, n)
        aturLayar(ctx.layar, kam, ctx.retak, 0, 0, t)
        ctx.layar.putih.BackgroundTransparency = 1
        local gelap = halus(T_KENA + 2.5, T_KENA + 4, t)
        ctx.warna.Brightness = -0.05 * gelap
        ctx.warna.TintColor = TERANG:Lerp(Color3.fromRGB(225, 195, 240), gelap)
        ctx.bloom.Intensity = 0.55
    end

    local function susun(ctx)
        local kar, akar = ctx.kar, ctx.akarAsli
        local hum = kar:FindFirstChildOfClass("Humanoid")
        local layar = workspace.CurrentCamera.ViewportSize
        local aspek = layar.X / math.max(layar.Y, 1)
        local fov = 60
        local d = JARAK / (math.tan(math.rad(fov / 2)) * aspek)
        if d > 40 then d, fov = 40, math.deg(2 * math.atan(JARAK / (40 * aspek))) end
        ctx.d, ctx.fov = math.max(d, 10), fov
        ctx.dBelakang = 10 * math.max(1, 0.75 / aspek) -- layar tegak: kamera belakang lebih jauh

        ctx.F = pilihArah(akar, kar, ctx.d)
        ctx.awal = akar.Position
        -- kalau tombol ditekan saat melompat, adegan tetap di tanah
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local abaikan = {kar, table.unpack(cariTunggangan(kar))}
        params.FilterDescendantsInstances = abaikan
        local tanah = workspace:Raycast(akar.Position, ATAS * -20, params)
        if tanah then
            local pinggul = #abaikan > 1 and math.min(hum.HipHeight, 2.2) or hum.HipHeight
            local tinggiAkar = hum.RigType == Enum.HumanoidRigType.R15 and pinggul + akar.Size.Y / 2 or 3
            local y = tanah.Position.Y + tinggiAkar
            if ctx.awal.Y - y > 1 then ctx.awal = Vector3.new(ctx.awal.X, y, ctx.awal.Z) end
        end
        ctx.sisi = ATAS:Cross(ctx.F)
        ctx.fokus = ctx.awal + ctx.F * (JARAK / 2) + ATAS * 0.6
        ctx.retak = ctx.awal + ctx.F * JARAK + ATAS * 0.6

        -- salinan karakter: dibuat di perangkatmu, jadi pemain lain tidak melihatnya
        kar.Archivable = true
        local model = assert(kar:Clone(), "karakter tidak bisa disalin")
        local hewan = cariTunggangan(kar)
        if #hewan > 0 then buangTunggangan(model) end
        local hm = model:FindFirstChildOfClass("Humanoid")
        if hm then
            hm.RequiresNeck, hm.BreakJointsOnDeath = false, false
            hm.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            hm.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
            pcall(function() hm.EvaluateStateMachine = false end)
        end
        for _, o in ipairs(model:GetDescendants()) do
            if o:IsA("LuaSourceContainer") or o:IsA("Sound") or o:IsA("Tool") or o:IsA("ForceField")
                or o:IsA("BillboardGui") or o:IsA("Animator") then
                o:Destroy()
            end
        end
        ctx.rangka = susunRangka(model, assert(model:FindFirstChild("HumanoidRootPart"), "tidak ada HumanoidRootPart"))
        for _, o in ipairs(model:GetDescendants()) do
            if o:IsA("JointInstance") or o:IsA("WeldConstraint") or o:IsA("Constraint") then o:Destroy() end
        end
        ctx.pudar = {}
        for _, o in ipairs(model:GetDescendants()) do
            if o:IsA("BasePart") then
                o.Anchored, o.CanCollide, o.CanQuery, o.CanTouch = true, false, false, false
                o.CastShadow = o.Name ~= "HumanoidRootPart"
                o.LocalTransparencyModifier = 0
                table.insert(ctx.pudar, {obj = o, induk = o, asli = o.Transparency})
            elseif o:IsA("Decal") and o.Parent:IsA("BasePart") then
                table.insert(ctx.pudar, {obj = o, induk = o.Parent, asli = o.Transparency})
            end
        end

        local folder = bikin("Folder", {Name = "SMRetakan"}, nil)
        ctx.folder = folder
        model.Parent = folder
        ctx.pedang, ctx.jejak = buatPedang(folder)
        for _, p in ipairs(ctx.pedang) do p.part.CastShadow = true end
        ctx.pegas = {}
        for _, n in ipairs(ctx.rangka.urutan) do
            if n.part.Name == "RightUpperArm" or n.part.Name == "Right Arm" then ctx.bahu = n end
        end
        pasangPose(ctx.rangka, CFrame.lookAt(ctx.awal, ctx.awal + ctx.F), {})
        ctx.lantai = dasarKaki(ctx.rangka)
        if ctx.lantai == math.huge then ctx.lantai = ctx.awal.Y - 3 end
        for _, p in ipairs(ctx.pedang) do table.insert(ctx.pudar, {obj = p.part, induk = p.part, asli = 0}) end
        -- letak genggaman di tangan kanan
        local tangan, titik = ctx.rangka.akar, Vector3.new(1.5, -0.2, -0.5)
        for _, n in ipairs(ctx.rangka.urutan) do
            if n.part.Name == "RightHand" then tangan, titik = n, Vector3.new(0, -0.1, 0) break end
            if n.part.Name == "Right Arm" then tangan, titik = n, Vector3.new(0, -0.9, 0) break end
        end
        local balik = tangan.dasar:Inverse()
        ctx.tangan = tangan
        ctx.genggam = CFrame.lookAt(titik, titik + balik * Vector3.new(0, -0.3, -1).Unit, balik * ATAS)
        ctx.retakan = buatRetakan(folder)
        ctx.gelombang = {}
        for i = 1, 10 do ctx.gelombang[i] = {duaBaji(folder), duaBaji(folder)} end

        ctx.bloom = bikin("BloomEffect", {Name = "SMRetakan", Intensity = 0.4, Size = 32, Threshold = 1.1}, Lighting)
        ctx.warna = bikin("ColorCorrectionEffect", {Name = "SMRetakan"}, Lighting)
        ctx.layar = buatLayar()
        ctx.layar.putih.BackgroundColor3 = Color3.new(0, 0, 0)
        ctx.layar.ketuk.Activated:Connect(function() ctx.lewati = true end)
        sembunyiGui(ctx)
        if RESPAWN then
            for _, o in ipairs(kar:GetDescendants()) do
                if o:IsA("Sound") then o.Volume = 0 end -- suara "mati" tidak merusak adegan
            end
        end
        akar.Anchored = true
        susunPra(ctx)
        susunGores(ctx)
        ctx.t0 = os.clock()
        folder.Parent = workspace
        bingkai(ctx)
    end

    local function bereskan(ctx)
        if ctx.bersih then return end
        ctx.bersih = true
        RunService:UnbindFromRenderStep("SMRetakan")
        RunService:UnbindFromRenderStep("SMGetar")
        if ctx.folder then ctx.folder:Destroy() end
        if ctx.bloom then ctx.bloom:Destroy() end
        if ctx.warna then ctx.warna:Destroy() end
        for _, o in ipairs(ctx.gui or {}) do pcall(function() o.Enabled = true end) end
        for o in pairs(ctx.hewan or {}) do o.LocalTransparencyModifier = 0 end
        for h, tipe in pairs(ctx.nama) do pcall(function() h.DisplayDistanceType = tipe end) end
        local k = player.Character
        if k then
            for _, o in ipairs(k:GetDescendants()) do
                if o:IsA("BasePart") or o:IsA("Decal") then o.LocalTransparencyModifier = 0 end
            end
        end
        if not ctx.mati and ctx.akarAsli.Parent then ctx.akarAsli.Anchored = ctx.jangkarAsal end
        local kam = workspace.CurrentCamera
        if not ctx.mati then kam.CFrame = ctx.kamAsal end
        kam.FieldOfView, kam.CameraType = ctx.fovAsal, ctx.tipeAsal
        local h = ctx.mati and k and k:FindFirstChildOfClass("Humanoid")
        if h then kam.CameraSubject = h end
    end

    -- ===== Turun dari langit ke tempat respawn: badai, hujan, lantai basah =====
    local JATUH = {Root = {-6}, Waist = {10}, Neck = {-18}, RightShoulder = {20, 0, 75}, RightElbow = {25},
        LeftShoulder = {35, 0, -80}, LeftElbow = {30}, RightHip = {35, 0, 6}, RightKnee = {-65}, RightAnkle = {-20},
        LeftHip = {-8, 0, -6}, LeftKnee = {-30}, LeftAnkle = {-25}}
    local DARAT = {Root = {-22}, Waist = {-24}, Neck = {28}, RightShoulder = {-25, 0, 45}, RightElbow = {20},
        LeftShoulder = {55, 0, -12}, LeftElbow = {35}, RightHip = {92, 0, 10}, RightKnee = {-112}, RightAnkle = {22},
        LeftHip = {12, 0, -14}, LeftKnee = {-108}, LeftAnkle = {40}}
    local TEGAK = {Neck = {2}, RightShoulder = {6, 0, 8}, RightElbow = {14}, LeftShoulder = {4, 0, -8}, LeftElbow = {12}}
    local LAMA_TURUN = {{0, JATUH}, {2.3, JATUH}, {2.75, DARAT}, {3.7, DARAT}, {5.1, TEGAK}, {7, TEGAK}}

    -- ===== Spawn: tebasan iaido + retakan langit + dunia galaksi =====
    local I_SIAP = {Neck = {4}, RightShoulder = {20, 0, 40}, RightElbow = {20}, LeftShoulder = {5, 0, -12},
        LeftElbow = {15}, RightHip = {0, 0, 6}, LeftHip = {0, 0, -6}}
    local I_TARIK = {Root = {-8, 35}, Waist = {-10, 20}, Neck = {6, -40}, RightShoulder = {55, 0, -45}, RightElbow = {60},
        LeftShoulder = {30, 0, -20}, LeftElbow = {70}, RightHip = {35, 0, 8}, RightKnee = {-45},
        LeftHip = {-15, 0, -10}, LeftKnee = {-30}}
    local I_KUDA = {Root = {-18, 40}, Waist = {-28, 20}, Neck = {30, -50}, RightShoulder = {60, 0, -50}, RightElbow = {75},
        LeftShoulder = {40, 0, -25}, LeftElbow = {80}, RightHip = {85, 0, 12}, RightKnee = {-100}, RightAnkle = {15},
        LeftHip = {-25, 0, -18}, LeftKnee = {-70}, LeftAnkle = {20}}
    local I_TEBAS = {Root = {-15, -35}, Waist = {-18, -20}, Neck = {20, 40}, RightShoulder = {35, 0, 95}, RightElbow = {5},
        LeftShoulder = {-35, 0, -45}, LeftElbow = {30}, RightHip = {75, 0, 22}, RightKnee = {-85}, RightAnkle = {10},
        LeftHip = {-35, 0, -22}, LeftKnee = {-40}, LeftAnkle = {30}}
    local I_SARUNG = {Root = {-10, 10}, Waist = {-8}, Neck = {-5}, RightShoulder = {45, 0, -35}, RightElbow = {55},
        LeftShoulder = {25, 0, -15}, LeftElbow = {60}, RightHip = {30, 0, 8}, RightKnee = {-40},
        LeftHip = {-10, 0, -10}, LeftKnee = {-20}}
    local I_JURUS = {{0, I_SIAP}, {1.2, I_SIAP}, {1.7, I_TARIK}, {2.1, I_KUDA}, {2.36, I_KUDA}, {2.48, I_TEBAS}, {3.8, I_TEBAS},
        {5.0, I_TEBAS}, {6.1, I_SARUNG}, {6.7, TEGAK}, {9, TEGAK}, {14, TEGAK}}
    -- arah bilah: {waktu, kanan, atas, depan}
    local I_BILAH = {{0, 0.9, -0.25, 0.3}, {1.2, 0.9, -0.25, 0.3}, {1.8, -0.5, -0.15, -0.85}, {2.36, -0.5, -0.15, -0.85},
        {2.48, 1, 0.05, 0.2}, {5.0, 1, 0.05, 0.2}, {5.7, 0.5, -0.6, 0.6}, {6.3, -0.3, -0.55, -0.75},
        {7.1, 0.25, -0.95, 0.1}, {14, 0.25, -0.95, 0.1}}
    -- kamera: {waktu, mata (kanan, atas, depan), lihat (kanan, atas, depan), fov}; waktu sama = pindah langsung
    local I_KAMERA = {
        {0, 0, -1, 13, 0, 0, 0, 55}, {1.3, 0.5, -0.5, 11, 0, -0.3, 0, 55}, {2.38, 2, -1, 7, 0, -0.8, 0, 55},
        {2.38, 0, -1, 12, 0, -0.5, 0, 55}, {2.62, 0, -1, 11.5, 0, -0.5, 0, 55},
        {2.62, -2, -0.8, 13, 0, 1.5, 0, 64}, {3.8, -1.2, -0.8, 12, 0, 1.3, 0, 64},
        {3.8, 2.2, -1.6, 5.8, 0, -0.4, 0, 52}, {5.0, 1.4, -1.5, 5, 0, -0.4, 0, 52},
        {5.0, -1.5, -0.8, 13.5, 0, 2, 0, 64}, {6.72, -0.5, -0.6, 12, 0, 1.8, 0, 64},
        {6.72, 0, 0, 9, 0, 0, 0, 50}, {7.2, 0, 0, 11, 0, 0, 0, 50},
        {7.2, 0, 0.6, -13, 0, 1.2, 0, 58}, {9.0, 0, 0.8, -10, 0, 1.2, 0, 58},
        {9.0, 0.6, 0.2, 5.6, 0, 0.7, 0, 50}, {10.8, 0.2, 0.5, 4.5, 0, 0.9, 0, 50},
        {10.8, 0, 0.8, -7, 0, 0.8, 0, 55}, {12.5, 0, 2.2, -18, 0, 1.2, 0, 58},
    }
    local LAMA_TEBAS = 12.5

    local function I_sela(kunci, t)
        local i = 1
        while i < #kunci - 1 and kunci[i + 1][1] <= t do i = i + 1 end
        local a, b = kunci[i], kunci[i + 1]
        local u = b[1] > a[1] and klem((t - a[1]) / (b[1] - a[1])) or 1
        u = u * u * (3 - 2 * u)
        local h = {}
        for k = 2, #a do h[k - 1] = a[k] + (b[k] - a[k]) * u end
        return h
    end

    local function turun(ctx)
        local batas = os.clock() + 4
        while not player:HasAppearanceLoaded() and os.clock() < batas do task.wait(0.1) end
        local kar = player.Character
        local akar = kar and kar:WaitForChild("HumanoidRootPart", 5)
        if not akar then return end
        task.wait(0.3)
        sembunyiGui(ctx)
        ctx.lewati = false

        kar.Archivable = true
        local model = kar:Clone()
        if #cariTunggangan(kar) > 0 then buangTunggangan(model) end
        for _, o in ipairs(model:GetDescendants()) do
            if o:IsA("LuaSourceContainer") or o:IsA("Sound") or o:IsA("Tool") or o:IsA("ForceField")
                or o:IsA("BillboardGui") or o:IsA("Animator") then o:Destroy() end
        end
        local hm = model:FindFirstChildOfClass("Humanoid")
        if hm then
            hm.RequiresNeck, hm.BreakJointsOnDeath = false, false
            hm.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        end
        local rangka = susunRangka(model, model:FindFirstChild("HumanoidRootPart"))
        for _, o in ipairs(model:GetDescendants()) do
            if o:IsA("JointInstance") or o:IsA("WeldConstraint") or o:IsA("Constraint") then o:Destroy()
            elseif o:IsA("BasePart") then
                o.Anchored, o.CanCollide, o.CanQuery, o.CanTouch = true, false, false, false
                o.LocalTransparencyModifier = 0
            elseif o:IsA("Decal") then o.LocalTransparencyModifier = 0 end
        end

        local maju = Vector3.new(akar.CFrame.LookVector.X, 0, akar.CFrame.LookVector.Z).Unit
        local samping = ATAS:Cross(maju)
        local kanan = -samping
        -- panggung dibuat tinggi di langit supaya peta tidak ikut terlihat
        local awal = akar.Position + ATAS * 600
        local function arah(x, y, f) return kanan * x + ATAS * y + maju * f end
        local folder = bikin("Folder", {Name = "SMTurun"}, nil)
        model.Parent = folder
        pasangPose(rangka, CFrame.lookAt(awal, awal + maju), {})
        local lantai = dasarKaki(rangka)
        if lantai == math.huge then lantai = awal.Y - 3 end
        local pijak = Vector3.new(awal.X, lantai, awal.Z)

        local tanahLangit = bagian(folder, Color3.fromRGB(150, 200, 222), Enum.Material.SmoothPlastic)
        tanahLangit.Size, tanahLangit.Reflectance = Vector3.new(700, 1, 700), 0.15
        tanahLangit.CFrame, tanahLangit.Transparency = CFrame.new(pijak - ATAS * 0.5), 0

        -- dinding keliling: layar polos untuk kilatan siluet, lalu galaksi
        local dinding = {}
        local function layarDi(cf, ukuran, muka)
            local p = bagian(folder, Color3.new(), Enum.Material.SmoothPlastic)
            p.Size, p.CFrame = ukuran, cf
            local sg = bikin("SurfaceGui", {Face = muka, LightInfluence = 0, CanvasSize = Vector2.new(256, 768),
                Enabled = false, Adornee = p}, p)
            local f = bikin("Frame", {Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
                BackgroundColor3 = Color3.new()}, sg)
            table.insert(dinding, {p = p, sg = sg, f = f})
            return f
        end
        local gradasi, gambar = {}, {}
        for i = 0, 11 do
            local a = i / 12 * 6.2832
            local pos = pijak + Vector3.new(math.cos(a) * 60, 20, math.sin(a) * 60)
            local f = layarDi(CFrame.lookAt(pos, Vector3.new(awal.X, pos.Y, awal.Z)), Vector3.new(32.4, 96, 0.2),
                Enum.NormalId.Front)
            local g = bikin("UIGradient", {Rotation = 90, Enabled = false, Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 6, 60)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(190, 50, 235)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 15, 160))})}, f)
            table.insert(gradasi, g)
            if env.SMSuara.nebula then
                table.insert(gambar, bikin("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
                    Image = env.SMSuara.nebula, ImageRectSize = Vector2.new(1024 / 6, 512),
                    ImageRectOffset = Vector2.new((i % 6) * 1024 / 6, 0), Visible = false}, f))
            else
                for _ = 1, 25 do
                    local z = math.random(2, 5)
                    table.insert(gambar, bikin("Frame", {Size = UDim2.fromOffset(z, z), BorderSizePixel = 0,
                        Position = UDim2.fromScale(math.random(), math.random() * 0.8),
                        BackgroundColor3 = Color3.new(1, 1, 1), Visible = false}, f))
                end
            end
        end
        layarDi(CFrame.new(pijak + ATAS * 68), Vector3.new(130, 0.2, 130), Enum.NormalId.Bottom)
        local function aturDinding(warna, galaksi)
            for _, d in ipairs(dinding) do
                d.sg.Enabled = warna ~= nil
                d.p.Transparency = warna and 0 or 1
                if warna then d.p.Color, d.f.BackgroundColor3 = warna, warna end
            end
            for _, g in ipairs(gradasi) do
                g.Enabled = galaksi and not env.SMSuara.nebula
                if g.Enabled then g.Parent.BackgroundColor3 = Color3.new(1, 1, 1) end
            end
            for _, o in ipairs(gambar) do o.Visible = galaksi end
        end
        local sorot = bikin("Highlight", {Adornee = model, Enabled = false, OutlineTransparency = 1}, model)
        local function aturSorot(warna, tembus)
            sorot.Enabled = warna ~= nil
            if warna then
                sorot.FillColor, sorot.FillTransparency = warna, tembus
                sorot.DepthMode = tembus == 0 and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
            end
        end

        -- katana
        local function baja(warna, bahan)
            local p = bagian(model, warna, bahan)
            p.Name = "Katana"
            return p
        end
        local bilah = baja(Color3.fromRGB(120, 40, 230))
        local mata = baja(Color3.fromRGB(240, 215, 255))
        local gagang = baja(Color3.fromRGB(25, 20, 40), Enum.Material.SmoothPlastic)
        local pelindung = baja(Color3.fromRGB(70, 60, 100), Enum.Material.Metal)
        local sarung = baja(Color3.fromRGB(45, 15, 85), Enum.Material.SmoothPlastic)
        local tangan = model:FindFirstChild("RightHand") or model:FindFirstChild("Right Arm")
        local pinggang = model:FindFirstChild("LowerTorso") or model:FindFirstChild("Torso")
        local function aturPedang(t)
            if not (tangan and pinggang) then return end
            local v = I_sela(I_BILAH, t)
            local d = arah(v[1], v[2], v[3]).Unit
            local genggam = tangan.Name == "RightHand" and tangan.Position or (tangan.CFrame * CFrame.new(0, -0.9, 0)).Position
            local cf = pinggang.CFrame
            local mulut, ujung = (cf * CFrame.new(-1.1, -0.1, -0.7)).Position, (cf * CFrame.new(-1.15, -0.8, 3)).Position
            ruas(sarung, mulut, ujung, 0.3, 0)
            local tersarung = t >= 6.4 and t < 7.2
            local pangkal, ke = genggam, d
            if tersarung then ke = (mulut - ujung).Unit; pangkal = mulut + ke * 0.9 end
            ruas(gagang, pangkal - d * (tersarung and 0 or 0.8), tersarung and mulut or pangkal + d * 0.45, 0.24, 0)
            local dasar = tersarung and mulut or pangkal + ke * 0.5
            ruas(pelindung, dasar - ke * 0.07, dasar + ke * 0.07, 0.6, 0)
            ruas(bilah, dasar, dasar + ke * 4.4, 0.2, tersarung and 1 or 0)
            ruas(mata, dasar + ATAS * 0.11, dasar + ATAS * 0.11 + ke * 4.6, 0.06, tersarung and 1 or 0)
        end

        -- sabetan melingkar dan retakan ungu di langit
        local sabet = {}
        for i = 1, 40 do sabet[i] = bagian(folder, i <= 20 and Color3.fromRGB(240, 220, 255) or Color3.fromRGB(150, 80, 255)) end
        local retakan = {}
        for i = 1, 150 do
            local o = bagian(folder, Color3.fromRGB(28 + math.random(0, 22), 6, 52 + math.random(0, 35)),
                Enum.Material.SmoothPlastic)
            o.Shape = Enum.PartType.Ball
            retakan[i] = {p = o, u = (i - 0.5) / 75 - 1 + (math.random() - 0.5) * 0.03, r = math.random(),
                y = math.random() - 0.5, z = math.random() - 0.5}
        end
        local sumbu = (samping + ATAS * 0.12).Unit
        local tengah = awal + ATAS * 7.5 - maju * 5

        local kam = workspace.CurrentCamera
        local pegas, t0, lalu, sudah = {}, os.clock(), 0, {}
        local tinggiBar = ctx.layar.barAtas.Size.Y.Offset
        local lagu
        local function bunyi(nama, waktu, t)
            if not lagu and not sudah[nama .. waktu] and t >= waktu then
                sudah[nama .. waktu] = true; env.SMSuara.main(nama)
            end
        end

        local function bingkaiSpawn()
            local t = os.clock() - t0
            local dt = math.min(t - lalu, 1 / 20)
            lalu = t
            sembunyiAsli(ctx)
            ctx.layar.putih.BackgroundColor3 = Color3.new(1, 1, 1)
            ctx.layar.putih.BackgroundTransparency = halus(0, 0.35, t)
            bunyi("sedot", 1.3, t); bunyi("ledak", 2.4, t); bunyi("ledak", 6.72, t); bunyi("selesai", 7.2, t)

            pasangPose(rangka, CFrame.lookAt(awal, awal + maju), lentur(pegas, lintasan(I_JURUS, t), dt, t))
            tapakkan(rangka, lantai)
            aturPedang(t)

            -- kilatan siluet dan dunia galaksi
            if t >= 2.38 and t < 2.62 then
                aturDinding(Color3.fromRGB(232, 212, 255), false); aturSorot(Color3.new(), 0)
            elseif t >= 6.72 and t < 7.2 then
                aturDinding(Color3.new(), false); aturSorot(Color3.new(1, 1, 1), 0)
            elseif t >= 7.2 then
                aturDinding(Color3.fromRGB(22, 10, 100), true); aturSorot(Color3.fromRGB(70, 25, 220), 0.6)
                -- langit-langit tetap polos
                local atap = dinding[#dinding]
                atap.p.Color, atap.f.BackgroundColor3 = Color3.fromRGB(12, 6, 60), Color3.fromRGB(12, 6, 60)
            else
                aturDinding(nil, false); aturSorot(nil)
            end
            tanahLangit.Color = t >= 7.2 and Color3.fromRGB(28, 12, 120)
                or (t >= 6.72 and Color3.new()) or Color3.fromRGB(150, 200, 222)
            tanahLangit.Transparency = (t >= 2.38 and t < 2.62) and 1 or 0
            tanahLangit.Reflectance = t >= 6.72 and 0 or 0.15

            local buka = klem((t - 2.5) / 0.2)
            local pudar = klem((t - 2.75) / 0.6)
            for i = 1, 40 do
                local n = (i - 1) % 20
                local r = i <= 20 and 6.5 or 5.6
                local function titik(m)
                    local a = math.rad(campur(150, -40, m / 20 * buka))
                    return awal + arah(math.cos(a) * r * 1.2, -0.4 + math.cos(a) * 0.6, math.sin(a) * r * 0.7)
                end
                local tebal = math.sin(math.pi * (n + 0.5) / 20) * (i <= 20 and 0.25 or 0.8) * (1 - pudar) + 0.02
                ruas(sabet[i], titik(n), titik(n + 1), tebal, (t >= 2.5 and pudar < 1) and pudar or 1)
            end

            local panjang = 34 * halus(2.62, 3.6, t)
            local lebar = 0.7 + 0.5 * halus(3.6, 5, t) + 2.8 * halus(5, 6.5, t)
            for _, b in ipairs(retakan) do
                if t >= 2.62 and t < 6.72 and math.abs(b.u) * 17 <= panjang / 2 then
                    local z = (0.35 + b.r * 0.65) * lebar
                    b.p.Size = Vector3.new(z, z, z)
                    b.p.Position = tengah + sumbu * (b.u * 17) + (ATAS * b.y + maju * b.z) * (lebar * 1.6 * (1 - 0.7 * b.u * b.u))
                    b.p.Transparency = 0.05 + b.r * 0.3
                else b.p.Transparency = 1 end
            end

            local c = I_sela(I_KAMERA, t)
            local getar = math.exp(-t * 5) * 0.8
            for _, w in ipairs({2.38, 6.72}) do
                if t >= w then getar = getar + math.exp(-(t - w) * 7) * 0.9 end
            end
            getar = getar + halus(5, 6.6, t) * (t < 6.72 and 0.2 or 0)
            kam.CameraType = Enum.CameraType.Scriptable
            kam.CFrame = CFrame.lookAt(awal + arah(c[1], c[2], c[3]), awal + arah(c[4], c[5], c[6]))
                * CFrame.new(math.noise(t * 24, 1) * getar, math.noise(t * 24, 8) * getar, 0)
            kam.FieldOfView = c[7]

            if ctx.warna then
                local gelap = halus(5, 6.6, t) * (t < 6.72 and 1 or 0)
                ctx.warna.Brightness, ctx.warna.Contrast, ctx.warna.Saturation = -0.22 * gelap, 0.2 * gelap, 0
                ctx.warna.TintColor = Color3.new(1, 1, 1)
            end
        end

        RunService:UnbindFromRenderStep("SMGetar")
        if ctx.folder then ctx.folder:Destroy() end
        folder.Parent = workspace
        ctx.layar.teks.Visible = true
        if env.SMSuara.tebas then
            lagu = bikin("Sound", {Name = "SMSuara", SoundId = env.SMSuara.tebas, Volume = env.SMSuara.volume},
                game:GetService("SoundService"))
            lagu:Play()
        end
        t0 = os.clock()
        local galat
        RunService:BindToRenderStep("SMTurun", Enum.RenderPriority.Camera.Value + 2, function()
            local ok, err = pcall(bingkaiSpawn)
            if not ok then galat = err end
        end)
        repeat RunService.RenderStepped:Wait() until os.clock() - t0 >= LAMA_TEBAS or ctx.lewati or galat or not aktif
        RunService:UnbindFromRenderStep("SMTurun")
        if lagu then lagu:Destroy() end
        folder:Destroy()
        ctx.layar.putih.BackgroundTransparency = 1
        aturBar(ctx.layar, tinggiBar)
        if galat then warn("SMutasi spawn:", galat) else ctx.sudahSpawn = true end
    end

    -- ===== Getaran selagi menunggu respawn (pengganti layar hitam) =====
    local function getaran(ctx)
        local kam = workspace.CurrentCamera
        local cf0, fov0 = kam.CFrame, kam.FieldOfView
        local s = jarakJalan(T_PUTIH)
        local mulai, lalu = os.clock(), 0
        ctx.layar.teks.Visible = false
        RunService:BindToRenderStep("SMGetar", Enum.RenderPriority.Camera.Value + 2, function()
            pcall(function()
                local t = os.clock() - mulai
                local k = 1 - math.exp(-math.min(t - lalu, 1 / 20) * 5.5)
                lalu = t
                sembunyiAsli(ctx)
                sembunyiGui(ctx) -- GUI yang muncul lagi saat respawn ikut disembunyikan
                local cf, fov = kameraWaktu(ctx, T_PUTIH, s)
                cf0, fov0 = cf0:Lerp(cf, k), campur(fov0, fov, k)
                local kuat = 0.35 + 0.65 * klem(t / 1.5) -- makin lama makin kencang
                local function acak(n) return math.noise(t * 22, n + 0.37) * kuat end
                kam.CameraType = Enum.CameraType.Scriptable
                kam.FieldOfView = fov0
                kam.CFrame = cf0 * CFrame.new(acak(1) * 0.8, acak(8) * 0.8, 0)
                    * CFrame.Angles(acak(15) * 0.06, acak(22) * 0.06, acak(29) * 0.08)
                local n = cf0.Position - ctx.retak
                aturGores(ctx, T_PUTIH + t, Vector3.new(n.X, 0, n.Z).Unit)
            end)
        end)
    end

    local function jalankan(ctx)
        RunService:BindToRenderStep("SMRetakan", Enum.RenderPriority.Camera.Value + 1, function()
            if ctx.galat then return end
            local ok, err = pcall(bingkai, ctx)
            if not ok then ctx.galat = err end
        end)
        env.SMSuara.main("mulai")
        local sudah = {}
        repeat
            RunService.RenderStepped:Wait()
            local t = os.clock() - ctx.t0 - PRA
            if ctx.lewati and t < T_PUTIH - 0.35 then ctx.t0 = os.clock() - PRA - (T_PUTIH - 0.35) end
            if not sudah.tebas and t >= T_TEBAS then
                sudah.tebas = true
                env.SMSuara.main("sedot")
            end
            if not sudah.pecah and t >= T_KENA then sudah.pecah = true; env.SMSuara.main("ledak") end
        until os.clock() - ctx.t0 - PRA >= T_PUTIH or ctx.galat or not aktif or os.clock() - ctx.mulai > 40
        if ctx.galat then error(ctx.galat, 0) end
        RunService:UnbindFromRenderStep("SMRetakan")
        if not aktif then return end
        matikan(ctx)
        getaran(ctx)
        if ctx.mati then
            local batas = os.clock() + 10
            repeat
                task.wait(0.1)
                local c = player.Character
            until (c and c ~= ctx.kar and c:FindFirstChild("HumanoidRootPart")) or os.clock() > batas
            task.wait(0.2)
        end
        local okT, errT = pcall(turun, ctx)
        RunService:UnbindFromRenderStep("SMGetar")
        RunService:UnbindFromRenderStep("SMTurun")
        if not okT then warn("SMutasi spawn:", errT) end
        bereskan(ctx)
        env.SMSuara.main("selesai")
        local tinggi = ctx.layar.barAtas.Size.Y.Offset
        local t1 = os.clock()
        repeat
            local k = klem((os.clock() - t1) / 0.4)
            ctx.layar.putih.BackgroundTransparency = 1
            aturBar(ctx.layar, tinggi * (1 - k))
            RunService.RenderStepped:Wait()
        until k >= 1
    end

    local sibuk = false
    local function mainkan()
        if sibuk then return end
        local kar = player.Character
        local hum = kar and kar:FindFirstChildOfClass("Humanoid")
        local akar = kar and kar:FindFirstChild("HumanoidRootPart")
        if not hum or not akar or hum.Health <= 0 then return end
        sibuk, env.SMAdegan = true, true
        local kam = workspace.CurrentCamera
        local ctx = {kar = kar, akarAsli = akar, jangkarAsal = akar.Anchored, nama = {}, segar = 0, mulai = os.clock(),
            kamAsal = kam.CFrame, fovAsal = kam.FieldOfView, tipeAsal = kam.CameraType}
        local function tamat()
            local ok, err = pcall(bereskan, ctx)
            if not ok then warn("SMutasi retakan:", err) end
            if ctx.layar then ctx.layar.sg:Destroy() end
            sibuk, env.SMAdegan = false, false
        end
        local ok, err = pcall(susun, ctx)
        if not ok then
            warn("SMutasi retakan:", err)
            tamat()
            return
        end
        task.spawn(function()
            local jalanOk, galat = pcall(jalankan, ctx)
            if not jalanOk then warn("SMutasi retakan:", galat) end
            tamat()
        end)
    end

    -- kilau pelindung spawn bawaan Roblox disembunyikan (di layarmu)
    local function tanpaKilau(kar)
        local function cek(o) if o:IsA("ForceField") then o.Visible = false end end
        for _, o in ipairs(kar:GetChildren()) do cek(o) end
        table.insert(koneksi, kar.ChildAdded:Connect(cek))
    end
    if player.Character then tanpaKilau(player.Character) end
    table.insert(koneksi, player.CharacterAdded:Connect(tanpaKilau))

    local sebelumnya = env.SMRespawn
    env.SMRespawn = function()
        if env.SMEfekSpawn ~= "retakan" then return sebelumnya() end
        mainkan()
    end
end)()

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

-- ===== Deteksi buah yang sedang dibawa + ESP pemain =====
;(function()
    env.SMESP = false
    local jejak = setmetatable({}, {__mode = "k"})  -- calon buah yang belum pasti ikut bergerak
    local zonaBuah = setmetatable({}, {__mode = "k"})

    local function miripBuah(m)
        local n = m.Name:lower()
        if n:find("fruit") or n:find("buah") then return true end
        for k in pairs(m:GetAttributes()) do
            local kk = k:lower()
            if kk:find("fruit") or kk:find("mutat") or kk:find("mutasi") then return true end
        end
        return next(bacaMutasi(m)) ~= nil
    end

    -- benda (bukan aksesori / alat) yang dipegang di atas kepala
    function env.SMDibawa(plr)
        local c = plr.Character
        local kepala = c and c:FindFirstChild("Head")
        local root = c and c:FindFirstChild("HumanoidRootPart")
        if not (kepala and root) then return nil end
        local function diAtas(part)
            local d = part.Position - kepala.Position
            return d.Y > 1.2 and d.Y < 12 and Vector2.new(d.X, d.Z).Magnitude < 5
        end
        -- 1) tersambung (weld) ke badan
        for _, part in ipairs(root:GetConnectedParts(true)) do
            if diAtas(part) and not part:FindFirstAncestorWhichIsA("Accessory")
                and not part:FindFirstAncestorWhichIsA("Tool") then
                local m = part:FindFirstAncestorWhichIsA("Model")
                if m == c or not m then m = part end
                return m
            end
        end
        -- 2) tidak di-weld: harus mirip buah DAN ikut bergerak bersama pemain
        local saring = OverlapParams.new()
        saring.FilterType, saring.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, {c}
        for _, part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(kepala.Position + Vector3.new(0, 4, 0)),
            Vector3.new(6, 6, 6), saring)) do
            local m = part:FindFirstAncestorWhichIsA("Model")
            if m and diAtas(part) and not pohonData[m] and m:GetExtentsSize().Magnitude < 16 and miripBuah(m) then
                local beda = m:GetPivot().Position - root.Position
                local j = jejak[m]
                if not j then
                    jejak[m] = {beda = beda, pos = root.Position}
                elseif (beda - j.beda).Magnitude > 2 then
                    jejak[m] = {beda = beda, pos = root.Position}
                elseif j.ikut or (root.Position - j.pos).Magnitude > 4 then
                    j.ikut = true
                    return m
                end
            end
        end
        return nil
    end

    local function zonaTerdekat(posisi)
        local z, jarak = nil, 40
        for o, n in pairs(zonaData) do
            if o.Parent then
                local ok, p = pcall(function() return o:GetPivot().Position end)
                if ok and (p - posisi).Magnitude < jarak then z, jarak = n, (p - posisi).Magnitude end
            end
        end
        return z
    end

    local wadahEsp = Instance.new("Folder")
    wadahEsp.Name = "SMEsp"
    wadahEsp.Parent = gui
    local pasang = {}

    local function hapus(plr)
        local e = pasang[plr]
        if e then
            for _, o in ipairs({e.garis, e.kotak, e.papan}) do o:Destroy() end
            pasang[plr] = nil
        end
    end

    local function buatEsp(c, kepala, root)
        local garisBadan = Instance.new("Highlight")
        garisBadan.FillTransparency, garisBadan.OutlineColor = 1, Color3.new(1, 1, 1)
        garisBadan.DepthMode, garisBadan.Adornee = Enum.HighlightDepthMode.AlwaysOnTop, c
        garisBadan.Parent = wadahEsp

        local function papanBaru(adornee, ukuran, geser)
            local b = Instance.new("BillboardGui")
            b.Adornee, b.Size, b.AlwaysOnTop, b.StudsOffsetWorldSpace = adornee, ukuran, true, geser
            b.Parent = wadahEsp
            return b
        end
        local kotak = papanBaru(root, UDim2.fromScale(4.5, 6), Vector3.new(0, 0, 0))
        local bingkaiKotak = Instance.new("Frame")
        bingkaiKotak.Size, bingkaiKotak.BackgroundTransparency = UDim2.new(1, -4, 1, -4), 1
        bingkaiKotak.Position, bingkaiKotak.Parent = UDim2.fromOffset(2, 2), kotak
        garis(bingkaiKotak, Color3.new(1, 1, 1), 1.5)

        local papan = papanBaru(root, UDim2.fromOffset(150, 130), Vector3.new(0, 2.2, 0))
        papan.SizeOffset = Vector2.new(0, 0.5) -- bagian bawah papan menempel di atas kotak
        local teks = Instance.new("TextLabel")
        teks.AnchorPoint, teks.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -2)
        teks.AutomaticSize, teks.Size = Enum.AutomaticSize.XY, UDim2.fromOffset(0, 0)
        teks.BackgroundColor3, teks.BackgroundTransparency = Color3.new(0, 0, 0), 0.45
        teks.Font, teks.TextSize, teks.TextColor3 = Enum.Font.GothamBold, 11, Color3.new(1, 1, 1)
        teks.Parent = papan
        local tepiTeks = Instance.new("UIPadding", teks)
        tepiTeks.PaddingLeft, tepiTeks.PaddingRight = UDim.new(0, 5), UDim.new(0, 5)
        tepiTeks.PaddingTop, tepiTeks.PaddingBottom = UDim.new(0, 2), UDim.new(0, 2)
        garis(teks, Color3.new(1, 1, 1), 1)
        local tali = Instance.new("Frame")
        tali.BorderSizePixel, tali.BackgroundColor3 = 0, Color3.new(1, 1, 1)
        tali.AnchorPoint, tali.Position = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 1)
        tali.Parent = papan
        return {c = c, garis = garisBadan, kotak = kotak, papan = papan, teks = teks, tali = tali}
    end

    local function segarkan(plr)
        local c = plr.Character
        local kepala = c and c:FindFirstChild("Head")
        local root = c and c:FindFirstChild("HumanoidRootPart")
        if not (kepala and root) then hapus(plr) return end
        local e = pasang[plr]
        if not e or e.c ~= c then
            hapus(plr)
            e = buatEsp(c, kepala, root)
            pasang[plr] = e
        end
        local isi = plr.DisplayName
        local buah = env.SMDibawa(plr)
        if buah then
            zonaBuah[buah] = zonaBuah[buah] or zonaPohon(buah) or zonaTerdekat(root.Position)
            local mutasi = {}
            for nama in pairs(bacaMutasi(buah)) do table.insert(mutasi, nama) end
            isi = isi .. "\n(" .. (#mutasi > 0 and table.concat(mutasi, ", ") or "tanpa mutasi") .. ")"
                .. "\n(zona " .. (zonaBuah[buah] or "?") .. ")"
        end
        e.teks.Text = isi
        -- makin dekat, garisnya makin panjang (nama makin tinggi)
        local jarak = (workspace.CurrentCamera.CFrame.Position - root.Position).Magnitude
        local panjang = math.floor(math.clamp(70 - (jarak - 15) * 1.2, 22, 70))
        e.tali.Size = UDim2.fromOffset(2, panjang)
        e.teks.Position = UDim2.new(0.5, 0, 1, -panjang)
    end

    env.SMFruit = false
    local tandaBuah = {}
    local function hapusBuah(o)
        local e = tandaBuah[o]
        if e then
            e.garis:Destroy()
            e.papan:Destroy()
            for _, g in pairs(e.buah) do g:Destroy() end
            tandaBuah[o] = nil
        end
    end
    -- buah bermutasi di dalam / di sekitar pohon (disimpan 1,5 detik supaya ringan)
    local cacheBuah = setmetatable({}, {__mode = "k"})
    local function buahPohon(o)
        local c = cacheBuah[o]
        if c and os.clock() - c.t < 1.5 then return c.daftar end
        local daftar, sudah = {}, {}
        local cf, ukuran = o:GetBoundingBox()
        for _, part in ipairs(workspace:GetPartBoundsInBox(cf, ukuran + Vector3.new(6, 6, 6))) do
            local m = part:FindFirstAncestorWhichIsA("Model")
            if m and m ~= o and not sudah[m] then
                sudah[m] = true
                if not milikPemain(m) and m:GetExtentsSize().Magnitude < 16 and miripBuah(m) then
                    local hasil = bacaMutasi(m)
                    if next(hasil) then table.insert(daftar, {obj = m, hasil = hasil}) end
                end
            end
        end
        cacheBuah[o] = {t = os.clock(), daftar = daftar}
        return daftar
    end

    -- objek pohon yang berada di dalam pohon lain digabung ke induknya
    local function anakPohon(o)
        local a = o.Parent
        while a and a ~= workspace do
            if pohonData[a] then return true end
            a = a.Parent
        end
        return false
    end

    local sudahDiingatkan = setmetatable({}, {__mode = "k"})

    -- semua label melayang di dunia / PlayerGui, dipakai untuk menemukan buahnya
    local papanDunia = setmetatable({}, {__mode = "k"})
    local function catatPapan(o)
        if o:IsA("BillboardGui") then papanDunia[o] = true end
    end
    for _, akar in ipairs({workspace, player:WaitForChild("PlayerGui")}) do
        table.insert(koneksi, akar.DescendantAdded:Connect(catatPapan))
        task.spawn(function()
            for n, o in ipairs(akar:GetDescendants()) do
                if n % 4000 == 0 then task.wait() end
                catatPapan(o)
            end
        end)
    end

    local function objekBuah(g)
        local a = g.Adornee or g.Parent
        if a and a:IsA("Attachment") then a = a.Parent end
        if not a then return nil end
        local m = a:IsA("Model") and a or a:FindFirstAncestorWhichIsA("Model")
        if m and not pohonData[m] and m:GetExtentsSize().Magnitude < 60 then return m end
        if a:IsA("BasePart") or a:IsA("Model") then return a end
    end

    local tandaLangsung = {}
    local ingatBuah = {} -- buah bermutasi yang pernah terlihat
    env.SMDiambil = setmetatable({}, {__mode = "k"})
    local tinggiMaks = setmetatable({}, {__mode = "k"})
    -- tinggi bagian yang masih terlihat; 0 = sudah tidak terlihat
    local function tinggiTampak(obj)
        local bawah, atas = math.huge, -math.huge
        local isi = obj:GetDescendants()
        table.insert(isi, obj)
        for _, d in ipairs(isi) do
            if d:IsA("BasePart") and d.Transparency < 0.95 then
                local cf, u = d.CFrame, d.Size
                local h = (math.abs(cf.RightVector.Y) * u.X + math.abs(cf.UpVector.Y) * u.Y
                    + math.abs(cf.LookVector.Y) * u.Z) / 2
                bawah, atas = math.min(bawah, d.Position.Y - h), math.max(atas, d.Position.Y + h)
            end
        end
        return atas > bawah and atas - bawah or 0
    end
    local function masihBerdiri(o)
        local h = tinggiTampak(o)
        tinggiMaks[o] = math.max(tinggiMaks[o] or 0, h)
        return h >= TINGGI_MIN and h >= tinggiMaks[o] * 0.5
    end
    local function segarkanLangsung(hrp)
        for g in pairs(papanDunia) do
            if g.Parent and g.Enabled then
                local hasil, nama, papanInfo = {}, nil, false
                for _, t in ipairs(g:GetDescendants()) do
                    if t:IsA("TextLabel") and t.Visible then
                        local teks = t.ContentText
                        -- papan telur / jadwal mutasi bukan buah
                        if teks:find("XP") or teks:find("Mutasi") or teks:find("berikutnya") then papanInfo = true end
                        local h = {}
                        cocok(teks, h)
                        for m in pairs(h) do hasil[m] = true end
                        if not nama and not next(h) and teks:find("%a") then nama = teks end
                    end
                end
                local daftarM = {}
                for _, m in ipairs(MUTASI) do
                    if hasil[m] and cfg.pilih[m] then table.insert(daftarM, m) end
                end
                local obj = not papanInfo and #daftarM > 0 and objekBuah(g)
                if obj and obj:IsDescendantOf(workspace) and not milikPemain(obj) then
                    local lama = ingatBuah[obj]
                    ingatBuah[obj] = {m = daftarM, nama = nama or "Buah",
                        z = (lama and lama.z) or zonaPohon(obj) or zonaTerdekat(obj:GetPivot().Position)}
                end
            end
        end

        local urut = {}
        for obj, d in pairs(ingatBuah) do
            if not obj:IsDescendantOf(workspace) or env.SMDiambil[obj] or milikPemain(obj)
                or tinggiTampak(obj) == 0 then
                ingatBuah[obj] = nil
            else
                local jarak = hrp and (obj:GetPivot().Position - hrp.Position).Magnitude or math.huge
                table.insert(urut, {obj = obj, d = d, jarak = jarak})
            end
        end
        table.sort(urut, function(a, b) return a.jarak < b.jarak end)

        local ada = {}
        for i, c in ipairs(urut) do
            if env.SMFruit and i <= 12 then
                local obj = c.obj
                ada[obj] = true
                local e = tandaLangsung[obj]
                if not e then
                    local hl = Instance.new("Highlight")
                    hl.DepthMode, hl.Adornee, hl.Parent = Enum.HighlightDepthMode.AlwaysOnTop, obj, wadahEsp
                    local b = Instance.new("BillboardGui")
                    b.Adornee, b.Size, b.AlwaysOnTop = obj, UDim2.fromOffset(190, 34), true
                    b.Parent = wadahEsp
                    local t = Instance.new("TextLabel")
                    t.BackgroundTransparency, t.Size = 1, UDim2.fromScale(1, 1)
                    t.Font, t.TextSize, t.TextStrokeTransparency, t.Parent = Enum.Font.GothamBold, 12, 0, b
                    e = {garis = hl, papan = b, teks = t}
                    tandaLangsung[obj] = e
                end
                local warna = c.jarak <= JARAK_DEKAT and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(255, 220, 60)
                e.garis.OutlineColor, e.garis.FillColor, e.garis.FillTransparency = warna, warna, 0.6
                e.teks.TextColor3 = warna
                e.teks.Text = "🍎 " .. c.d.nama .. " " .. table.concat(c.d.m, ", ")
                    .. (c.jarak < math.huge and ("\n" .. math.floor(c.jarak) .. " stud") or "")
            end
        end
        for obj, e in pairs(tandaLangsung) do
            if not ada[obj] then
                e.garis:Destroy()
                e.papan:Destroy()
                tandaLangsung[obj] = nil
            end
        end
    end

    -- zona tempat kita berdiri (dari pohon terdekat)
    local zonaSaya
    local function bacaZonaSaya(hrp)
        local jarak = 80
        for o, n in pairs(zonaData) do
            if o.Parent then
                local d = o:GetPivot().Position - hrp.Position
                local datar = Vector2.new(d.X, d.Z).Magnitude
                if datar < jarak then zonaSaya, jarak = n, datar end
            end
        end
    end

    -- popup: daftar mutasi + zona + sisa zona; peringatan mulai 3 zona sebelumnya
    local dilihat, diingatkan = {}, {}
    local function segarkanPopup(calon, hrp)
        if hrp then bacaZonaSaya(hrp) end
        local daftar, ada = {}, {}
        local function tambahkan(m, z)
            local k = m .. "|" .. tostring(z)
            if ada[k] or not z then return end
            ada[k] = true
            local selisih = zonaSaya and (z - zonaSaya)
            local teks = (EMOJI[m] or "•") .. " " .. m .. " zona " .. z
            local dekat = selisih ~= nil and math.abs(selisih) <= 3
            if selisih == 0 then
                teks = teks .. " (zona ini)"
            elseif selisih then
                teks = teks .. (selisih > 0 and " kurang " or " mundur ") .. math.abs(selisih) .. " zona"
            end
            if dekat then teks = "⚠️ " .. teks end
            table.insert(daftar, {k = k, teks = teks, dekat = dekat, jauh = selisih and math.abs(selisih) or 999})
        end
        for _, c in ipairs(calon) do
            for _, label in ipairs(c.m) do
                for _, m in ipairs(MUTASI) do
                    if label == (EMOJI[m] or "") .. " " .. m then tambahkan(m, zonaData[c.o]) end
                end
            end
        end
        for _, d in pairs(ingatBuah) do
            for _, m in ipairs(d.m) do tambahkan(m, d.z) end
        end
        table.sort(daftar, function(a, b)
            if a.jauh ~= b.jauh then return a.jauh < b.jauh end
            return a.k < b.k
        end)
        if not env.SMPopup or os.clock() < (env.SMTahanIngat or 0) then return end

        local bunyi, baru = false, {}
        for _, d in ipairs(daftar) do
            local peringatanBaru = d.dekat and not diingatkan[d.k]
            if peringatanBaru then diingatkan[d.k], bunyi = true, true end
            if peringatanBaru or not dilihat[d.k] then table.insert(baru, d.teks) end
            dilihat[d.k] = true
        end
        for k in pairs(dilihat) do
            if not ada[k] then dilihat[k], diingatkan[k] = nil, nil end
        end
        if bunyi then env.SMSuara.main("selesai") end

        if env.SMZona then -- permanen selama di zona pertanian
            local isi = {}
            for i, d in ipairs(daftar) do
                if i == 5 and #daftar > 5 then
                    table.insert(isi, "+" .. (#daftar - 4) .. " mutasi lainnya")
                    break
                end
                table.insert(isi, d.teks)
            end
            env.SMSet(isi)
        else -- di luar zona hanya sebentar
            for i = 1, math.min(#baru, 5) do env.SMPopup(baru[i]) end
        end
    end

    local function segarkanBuah()
        local ada, calon = {}, {}
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        for o, hasil in pairs(pohonData) do
            if o.Parent and not lamaSet[o] and not anakPohon(o) then
                local buah = buahPohon(o)
                local gabung = {}
                for m in pairs(hasil) do gabung[m] = true end
                for _, f in ipairs(buah) do
                    for m in pairs(f.hasil) do gabung[m] = true end
                end
                local daftarM = {}
                for _, m in ipairs(MUTASI) do
                    if gabung[m] and cfg.pilih[m] then table.insert(daftarM, (EMOJI[m] or "") .. " " .. m) end
                end
                if #daftarM > 0 and masihBerdiri(o) then -- hemat: cek tinggi hanya pohon bermutasi
                    -- jarak ke buah terdekat; kalau tidak ada buah, ke pohonnya
                    local target, jarak = o, math.huge
                    if hrp then
                        for _, f in ipairs(buah) do
                            local d = (f.obj:GetPivot().Position - hrp.Position).Magnitude
                            if d < jarak then target, jarak = f.obj, d end
                        end
                        local d = o:GetPivot().Position - hrp.Position
                        jarak = math.min(jarak, Vector2.new(d.X, d.Z).Magnitude)
                    elseif buah[1] then
                        target = buah[1].obj
                    end
                    table.insert(calon, {o = o, m = daftarM, target = target, jarak = jarak, buah = #buah})
                end
            end
        end
        table.sort(calon, function(a, b) return a.jarak < b.jarak end) -- yang terdekat diutamakan

        for i, c in ipairs(calon) do
            local o = c.o
            local dekat = c.jarak <= JARAK_DEKAT
            if env.SMFruit and i <= 18 then -- Roblox membatasi jumlah Highlight
                ada[o] = true
                local e = tandaBuah[o]
                if not e then
                    local g = Instance.new("Highlight")
                    g.DepthMode, g.Adornee, g.Parent = Enum.HighlightDepthMode.AlwaysOnTop, o, wadahEsp
                    local b = Instance.new("BillboardGui")
                    b.Size, b.AlwaysOnTop = UDim2.fromOffset(190, 56), true
                    b.StudsOffsetWorldSpace, b.Parent = Vector3.new(0, 4, 0), wadahEsp
                    local t = Instance.new("TextLabel")
                    t.BackgroundTransparency, t.Size = 1, UDim2.fromScale(1, 1)
                    t.Font, t.TextSize = Enum.Font.GothamBold, 11
                    t.TextStrokeTransparency, t.Parent = 0, b
                    e = {garis = g, papan = b, teks = t, buah = {}}
                    tandaBuah[o] = e
                end
                local warna = dekat and Color3.fromRGB(255, 60, 60) or Color3.new(1, 1, 1)
                e.garis.OutlineColor, e.garis.FillColor = warna, warna
                e.garis.FillTransparency = dekat and 0.6 or 1
                e.teks.TextColor3 = warna
                e.papan.Adornee = c.target -- label menempel di buahnya

                -- buah yang terpisah dari model pohon ikut diberi garis warna sama
                local pakai = {}
                for _, f in ipairs(buahPohon(o)) do
                    if not f.obj:IsDescendantOf(o) and f.obj.Parent then
                        pakai[f.obj] = true
                        local g = e.buah[f.obj]
                        if not g then
                            g = Instance.new("Highlight")
                            g.DepthMode, g.Adornee = Enum.HighlightDepthMode.AlwaysOnTop, f.obj
                            g.FillTransparency, g.Parent = 1, wadahEsp
                            e.buah[f.obj] = g
                        end
                        g.OutlineColor = warna
                    end
                end
                for obj, g in pairs(e.buah) do
                    if not pakai[obj] then g:Destroy() e.buah[obj] = nil end
                end

                e.teks.Text = (dekat and "⚠️ SUDAH DEKAT ⚠️\n" or "")
                    .. table.concat(c.m, ", ")
                    .. "\n" .. (c.buah > 0 and ("🍎 " .. c.buah .. " buah + 🌳 ") or "🌳 ") .. o.Name
                    .. "\nzona " .. (zonaData[o] or "?")
                    .. (c.jarak < math.huge and (" • " .. math.floor(c.jarak) .. " stud") or "")
            end
        end
        for o in pairs(tandaBuah) do
            if not ada[o] then hapusBuah(o) end
        end
        segarkanLangsung(hrp)
        segarkanPopup(calon, hrp)
    end

    task.spawn(function()
        while aktif do
            task.wait(0.7)
            local ok, err = pcall(function()
                for _, plr in ipairs(Players:GetPlayers()) do
                    local buah = env.SMDibawa(plr)
                    if buah and env.SMAmbil then
                        env.SMDiambil[buah] = true
                        local hasil = bacaMutasi(buah)
                        local nama = buah.Name
                        for _, t in ipairs(buah:GetDescendants()) do
                            if t:IsA("TextLabel") and t:FindFirstAncestorWhichIsA("BillboardGui") then
                                local h = {}
                                cocok(t.ContentText, h)
                                for m in pairs(h) do hasil[m] = true end
                                if not next(h) and t.ContentText:find("%a") and nama == buah.Name then
                                    nama = t.ContentText
                                end
                            end
                        end
                        local daftarM = {}
                        for _, m in ipairs(MUTASI) do
                            if hasil[m] and cfg.pilih[m] then table.insert(daftarM, m) end
                        end
                        if #daftarM > 0 then env.SMAmbil(plr.Name, table.concat(daftarM, ", "), nama) end
                    end
                end
            end)
            if not ok then warn("SMutasi ambil:", err) end
        end
    end)

    task.spawn(function()
        while aktif do
            task.wait(0.4)
            local okF, errF = pcall(segarkanBuah)
            if not okF then warn("SMutasi esp buah:", errF) end
            if env.SMESP then
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= player then
                        local ok, err = pcall(segarkan, plr)
                        if not ok then warn("SMutasi esp:", err) end
                    end
                end
            end
            for plr in pairs(pasang) do
                if not env.SMESP or not plr.Parent then hapus(plr) end
            end
        end
        wadahEsp:Destroy()
    end)
end)()

-- ===== Tombol Auto Training kayu di sebelah Pertanian =====
;(function()
local induk = gethui and gethui() or game:GetService("CoreGui")
local lama = induk:FindFirstChild("SMUjiKapak")
if lama then lama:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "SMutasiKapak", true, 998, false
pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
gui.Parent = induk
local function baru(kelas, p, parent)
    local o = Instance.new(kelas)
    for k, v in pairs(p) do o[k] = v end
    o.Parent = parent
    return o
end
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local P = 4 -- ukuran satu "pixel"
local function px(parent, x, y, w, h, warna, z)
    return baru("Frame", {Position = UDim2.fromOffset(x * P, y * P), Size = UDim2.fromOffset(w * P, h * P),
        BackgroundColor3 = warna, BorderSizePixel = 0, ZIndex = z or 1}, parent)
end
local function lapis(parent, w, h, z)
    return baru("CanvasGroup", {Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, ZIndex = z}, parent)
end


local badanTombol = baru("TextButton", {Position = UDim2.new(0.68, 0, 0, 10), Size = UDim2.fromOffset(120, 45), BackgroundColor3 = rgb(150, 96, 50),
    BorderSizePixel = 0, Text = "", AutoButtonColor = false}, gui)
baru("UICorner", {CornerRadius = UDim.new(0, 11)}, badanTombol)
baru("UIStroke", {Color = rgb(0, 0, 0), Thickness = 3, LineJoinMode = Enum.LineJoinMode.Round, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, badanTombol)
local skala = baru("UIScale", {}, badanTombol)
-- latar pixel: matahari terbenam, gunung, hutan, rumput
local papan = baru("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0}, badanTombol)
baru("UICorner", {CornerRadius = UDim.new(0, 11)}, papan)
baru("UIGradient", {Rotation = 90, Color = ColorSequence.new({ColorSequenceKeypoint.new(0, rgb(86, 68, 110)),
    ColorSequenceKeypoint.new(0.3, rgb(214, 66, 44)), ColorSequenceKeypoint.new(0.62, rgb(255, 150, 38)),
    ColorSequenceKeypoint.new(1, rgb(255, 170, 50))})}, papan)
-- dasar rumput membulat, supaya sudut bawah sehalus sudut atas
baru("UICorner", {CornerRadius = UDim.new(0, 11)}, baru("Frame", {Position = UDim2.new(0, 0, 1, -22),
    Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = rgb(58, 100, 34), BorderSizePixel = 0}, papan))
local function blokPx(x, y, w, h, warna) -- kisi 40 x 15
    w, h = math.min(w, 40 - x), math.min(h, 15 - y) -- jangan keluar tepi
    if y + h > 11 then -- baris bawah tidak boleh masuk ke lengkungan sudut
        local kanan = math.min(x + w, 36)
        x = math.max(x, 4)
        w = kanan - x
        if w <= 0 then return end
    end
    baru("Frame", {Position = UDim2.fromScale(x / 40, y / 15), Size = UDim2.fromScale(w / 40, h / 15),
        BackgroundColor3 = warna, BorderSizePixel = 0}, papan)
end
for i = 0, 13 do
    blokPx((i * 11) % 37, 1 + (i * 3) % 5, 3 + i % 3, 0.5, i < 7 and rgb(214, 66, 44) or rgb(255, 176, 56))
end
blokPx(10, 6, 4, 4, rgb(255, 200, 62))
blokPx(9, 7, 6, 3, rgb(255, 200, 62))
for x = 0, 39 do
    local jauh = 9.5 - math.max(0, 2 - math.abs(x - 6) * 0.45)
    blokPx(x, jauh, 1.1, 15 - jauh, rgb(84, 70, 106))
    local tinggi = math.max(0, 6.5 - math.abs(x - 25) * 0.55)
    local y = 11 - tinggi
    blokPx(x, y, 1.1, 15 - y, rgb(46, 56, 90))
    if x < 25 and tinggi > 2 then blokPx(x, y, 1.1, 1.2, rgb(226, 74, 40)) end
    blokPx(x, 11 - (x * 7 % 3) * 0.4, 1.1, 2, rgb(20, 48, 40))
end
blokPx(0, 12.3, 40, 2.7, rgb(58, 100, 34))
for x = 0, 39, 2 do blokPx(x + x % 3 * 0.3, 13.2 + (x % 5) * 0.2, 0.7, 1.8, rgb(28, 66, 30)) end
local function tulisan(y, h, ukuran)
    local l = baru("TextLabel", {Position = UDim2.new(0, 46, y, 0), Size = UDim2.new(1, -50, h, 0), BackgroundTransparency = 1,
        Font = Enum.Font.FredokaOne, TextScaled = true, TextColor3 = rgb(255, 255, 255), ZIndex = 3}, badanTombol)
    baru("UITextSizeConstraint", {MaxTextSize = ukuran}, l)
    baru("UIStroke", {Color = rgb(30, 18, 10), Thickness = 1.8}, l)
    return l
end
local judul = tulisan(0.08, 0.5, 15)
judul.Text = "Auto Training"
local keadaan = tulisan(0.56, 0.36, 12)
local bingkai = baru("CanvasGroup", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(0, 0, 0), BorderSizePixel = 0}, badanTombol)
local sudutBingkai = baru("UICorner", {CornerRadius = UDim.new(0, 11)}, bingkai)
papan.Parent = bingkai
-- bingkai dalam, meniru tombol Pangkalan / Pertanian
local dalam = baru("Frame", {Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), BackgroundTransparency = 1,
    ZIndex = 2, Visible = false}, badanTombol)
baru("UICorner", {CornerRadius = UDim.new(0, 9)}, dalam)
baru("UIStroke", {Color = rgb(150, 92, 44), Thickness = 2, Transparency = 0.15}, dalam)
badanTombol.BackgroundColor3 = rgb(0, 0, 0)
badanTombol.Visible = false
local merah = baru("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(130, 14, 14), BackgroundTransparency = 0.2,
    BorderSizePixel = 0, Visible = false, ZIndex = 2}, bingkai)
-- pancaran merah di LUAR tombol (latar tombol tetap gambar asli)
local aura = baru("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false}, badanTombol)
local cincin = {}
for i = 1, 4 do
    local f = baru("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, i * 7, 1, i * 7), BackgroundTransparency = 1}, aura)
    baru("UICorner", {CornerRadius = UDim.new(0, 11 + i * 3)}, f)
    cincin[i] = baru("UIStroke", {Color = rgb(255, 30, 30), Thickness = 4}, f)
end
local pancar = {}
for i = 1, 90 do
    local f = baru("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, ZIndex = 2,
        BackgroundColor3 = i % 5 == 0 and rgb(255, 190, 60) or (i % 2 == 0 and rgb(255, 40, 30) or rgb(255, 90, 70))}, aura)
    pancar[i] = {f = f, a = i / 90 * math.pi * 2, q = (i * 37 % 90) / 90, laju = 0.7 + (i % 7) * 0.12}
end

local kartu = baru("Frame", {Size = UDim2.fromOffset(56, 56), AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 2, 0.5, 0), BackgroundTransparency = 1, ZIndex = 3}, bingkai)
local ikonSkala = baru("UIScale", {Scale = 0.75}, kartu)
local KULIT, GELAP, TERANG, ISI = rgb(132, 86, 48), rgb(86, 54, 30), rgb(170, 116, 66), rgb(232, 192, 128)
local function batang(parent, y, h)
    px(parent, 8.5, y, 3, h, KULIT)
    px(parent, 8.5, y, 0.75, h, GELAP)
    px(parent, 10.5, y, 0.5, h, TERANG)
end
local bawah = lapis(kartu, 56, 56, 2)
batang(bawah, 9, 4.5)
px(bawah, 7.5, 12.5, 5, 1, GELAP)
local atas = lapis(kartu, 56, 56, 3)
batang(atas, 3.5, 5.5)
-- daun kotak-kotak seperti pohon di game
for _, d in ipairs({{7, 0, 6, 1}, {6, 1, 8, 3}, {5.5, 2, 1, 1.5}, {7, 4, 6, 1}}) do
    px(atas, d[1], d[2], d[3], d[4], rgb(72, 150, 52))
end
for i = 0, 27 do
    local x, y = 6 + (i * 5 % 15) * 0.5, 0.5 + (i * 7 % 8) * 0.5
    px(atas, x, y, 0.75, 0.75, i % 3 == 0 and rgb(124, 196, 74) or rgb(46, 112, 40), 2)
end
px(atas, 12, 3, 1, 1, rgb(200, 52, 48), 3)

-- orang penebang
local orang = lapis(kartu, 56, 56, 5)
local KAUS, CELANA, MUKA = rgb(196, 52, 52), rgb(52, 70, 130), rgb(236, 184, 138)
px(orang, 1.5, 5.5, 2.5, 2.25, MUKA)
px(orang, 1.25, 5, 3, 1, rgb(240, 196, 60))
px(orang, 3.25, 6.5, 0.4, 0.5, GELAP, 2)
px(orang, 1.5, 7.75, 2.5, 3, KAUS)
px(orang, 1.5, 10.5, 1, 2.5, CELANA)
px(orang, 3, 10.5, 1, 2.5, CELANA)
px(orang, 1.25, 12.75, 1.5, 0.75, GELAP)
px(orang, 3, 12.75, 1.5, 0.75, GELAP)

-- wajah marah (hanya saat auto ON lalu keluar zona)
local wajahMarah = {
    px(orang, 1.5, 6, 2.5, 1.75, rgb(232, 70, 50), 3),
    px(orang, 2.4, 6.1, 0.6, 0.35, rgb(20, 8, 8), 4), px(orang, 2.9, 6.4, 0.5, 0.35, rgb(20, 8, 8), 4),
    px(orang, 3.7, 6.1, 0.4, 0.35, rgb(20, 8, 8), 4), px(orang, 3.35, 6.4, 0.45, 0.35, rgb(20, 8, 8), 4),
    px(orang, 3.3, 6.8, 0.4, 0.45, rgb(255, 255, 255), 4),
    px(orang, 2.6, 7.3, 1.3, 0.35, rgb(60, 8, 8), 4),
    px(orang, 4.3, 4.2, 0.5, 1.5, rgb(255, 60, 50), 4), px(orang, 3.8, 4.7, 1.5, 0.5, rgb(255, 60, 50), 4),
}
for _, f in ipairs(wajahMarah) do f.Visible = false end

-- takik bekas tebasan
local takik = {}
for i = 1, 4 do
    local f = lapis(kartu, 56, 56, 4)
    px(f, 8.5, 8.6 - i * 0.3, i * 0.6, 0.4 + i * 0.6, ISI)
    f.Visible = false
    takik[i] = f
end

-- tangan dan kapak; titik putar di bahu
local function buatKapak(z)
    local k = lapis(kartu, 48, 56, z)
    k.AnchorPoint, k.Position = Vector2.new(0.5, 0.5), UDim2.fromOffset(12, 35)
    px(k, 5.6, 1.5, 0.8, 6, rgb(214, 158, 92))
    px(k, 4.75, 2, 0.9, 1.5, rgb(96, 104, 120))
    px(k, 6.4, 1.5, 1.4, 2.5, rgb(178, 188, 204))
    px(k, 7.8, 1, 0.8, 3.5, rgb(232, 240, 250))
    px(k, 5.4, 5.25, 1.2, 2.25, KAUS, 2)
    px(k, 5.4, 4.75, 1.2, 1, MUKA, 3)
    return k
end
local bayang, kapak = buatKapak(6), buatKapak(7)
bayang.Visible = false -- salinan bayangan ini yang membuat kapak tampak dobel

local kilat = baru("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(34, 32),
    BackgroundColor3 = rgb(255, 244, 200), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 9, Rotation = 45}, kartu)

-- ===== Suasana tidur (auto OFF) dan marah (ON lalu keluar zona) =====
local malam = baru("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0,
    ZIndex = 2, Visible = false}, bingkai)
baru("UICorner", {CornerRadius = UDim.new(0, 11)}, malam)
baru("UIGradient", {Rotation = 90, Color = ColorSequence.new(rgb(10, 14, 44), rgb(42, 52, 104))}, malam)
local function titik(x, y, w, h, warna) -- posisi skala supaya ikut ukuran tombol
    local f = baru("Frame", {Position = UDim2.fromScale(x, y), Size = UDim2.fromOffset(w, h), BorderSizePixel = 0,
        BackgroundColor3 = warna}, malam)
    return f
end
local bintang = {}
for i = 1, 14 do
    bintang[i] = titik(0.04 + (i * 37 % 91) / 100, 0.06 + (i * 23 % 40) / 100, 2, 2, rgb(255, 248, 210))
end
local bulan = titik(0.86, 0.52, 13, 13, rgb(255, 236, 160))
baru("UICorner", {CornerRadius = UDim.new(0.5, 0)}, bulan)
local gigit = baru("Frame", {Position = UDim2.fromOffset(-4, -2), Size = UDim2.fromOffset(12, 12), BorderSizePixel = 0,
    BackgroundColor3 = rgb(32, 40, 88)}, bulan)
baru("UICorner", {CornerRadius = UDim.new(0.5, 0)}, gigit)
baru("UICorner", {CornerRadius = UDim.new(0, 11)}, baru("Frame", {Position = UDim2.new(0, 0, 1, -22),
    Size = UDim2.new(1, 0, 0, 22), BorderSizePixel = 0, BackgroundColor3 = rgb(24, 58, 48)}, malam))

local tidur = lapis(kartu, 56, 56, 6)
px(tidur, 0.5, 11.75, 2, 1, rgb(232, 232, 244))                 -- bantal
px(tidur, 1, 9.75, 2.25, 2.25, rgb(236, 184, 138))              -- kepala
px(tidur, 0.75, 9.25, 2.75, 0.9, rgb(240, 196, 60))             -- topi
px(tidur, 1.75, 10.9, 0.55, 0.2, rgb(40, 26, 18), 2)            -- mata terpejam
px(tidur, 2.6, 10.9, 0.55, 0.2, rgb(40, 26, 18), 2)
local selimut = px(tidur, 3, 10.5, 4.5, 2.25, rgb(196, 52, 52), 2)
px(tidur, 7.25, 11.5, 1.75, 1.25, rgb(52, 70, 130), 2)          -- kaki
px(tidur, 8.75, 11.25, 0.75, 1.5, rgb(60, 36, 20), 3)
tidur.Visible = false

local function huruf(teks, warna)
    local l = baru("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1,
        Text = teks, Font = Enum.Font.FredokaOne, TextSize = 13, TextColor3 = warna, ZIndex = 9, Visible = false}, kartu)
    baru("UIStroke", {Color = rgb(20, 14, 30), Thickness = 1.2}, l)
    return l
end
local zzz = {}
for i = 1, 3 do zzz[i] = huruf("Z", rgb(180, 214, 255)) end

local adegan = {}
do
    local function panggung()
        local f = baru("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
            Size = UDim2.fromOffset(44, 42), BackgroundTransparency = 1, Visible = false, ZIndex = 2}, badanTombol)
        return f, baru("UIScale", {}, f)
    end
    local function k(induk, x, y, w, h, warna, z)
        return baru("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
            BackgroundColor3 = warna, BorderSizePixel = 0, ZIndex = z or 1}, induk)
    end
    local function tulis(induk, teks, ukuran, warna)
        local l = baru("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(18, 18),
            BackgroundTransparency = 1, Text = teks, Font = Enum.Font.FredokaOne, TextSize = ukuran,
            TextColor3 = warna, ZIndex = 9}, induk)
        baru("UIStroke", {Color = rgb(20, 14, 30), Thickness = 1.5}, l)
        return l
    end
    local kulit, topi, baju = rgb(236, 184, 138), rgb(240, 196, 60), rgb(196, 52, 52)
    local hitam, kayu = rgb(30, 20, 14), rgb(132, 86, 48)

    -- TIDUR di kasur
    adegan.tidur, adegan.skalaTidur = panggung()
    local T = adegan.tidur
    k(T, 1, 22, 4, 19, kayu)                 -- sandaran kasur
    k(T, 1, 34, 42, 4, kayu)                 -- rangka
    k(T, 39, 37, 4, 5, kayu)
    k(T, 5, 30, 37, 4, rgb(225, 225, 238))   -- kasur
    k(T, 5, 26, 13, 5, rgb(255, 255, 255))   -- bantal
    k(T, 7, 18, 11, 10, kulit, 2)            -- kepala
    k(T, 6, 15, 13, 4, topi, 3)
    k(T, 9, 22, 3, 1, hitam, 3)              -- mata terpejam
    k(T, 14, 22, 3, 1, hitam, 3)
    k(T, 11, 25, 3, 2, rgb(150, 70, 60), 3)  -- mulut
    adegan.selimut = k(T, 17, 23, 24, 11, baju, 4)
    adegan.lipat = k(T, 17, 23, 4, 11, rgb(240, 240, 240), 5)
    adegan.z = {}
    for i = 1, 3 do adegan.z[i] = tulis(T, "Z", 10, rgb(180, 214, 255)) end

    -- BERTANYA: penebang menghadap depan, garuk kepala, tanda tanya
    adegan.tanya, adegan.skalaTanya = panggung()
    local Q = adegan.tanya
    k(Q, 11, 37, 7, 4, hitam)                -- sepatu
    k(Q, 22, 37, 7, 4, hitam)
    k(Q, 12, 30, 6, 8, rgb(52, 70, 130))     -- kaki
    k(Q, 22, 30, 6, 8, rgb(52, 70, 130))
    k(Q, 11, 21, 18, 11, baju)               -- badan
    k(Q, 7, 22, 4, 10, baju)                 -- tangan kiri
    k(Q, 7, 31, 4, 3, kulit)
    adegan.lengan = k(Q, 29, 12, 4, 12, baju, 3) -- tangan kanan terangkat
    adegan.jari = k(Q, 27, 9, 6, 4, kulit, 4)
    k(Q, 12, 9, 16, 12, kulit, 2)            -- kepala
    k(Q, 10, 6, 20, 4, topi, 3)
    k(Q, 13, 3, 14, 4, topi, 3)
    adegan.mata = {k(Q, 15, 13, 3, 3, hitam, 3), k(Q, 22, 13, 3, 3, hitam, 3)}
    k(Q, 14, 11, 5, 1, hitam, 3)             -- alis terangkat sebelah
    k(Q, 21, 10, 5, 1, hitam, 3)
    k(Q, 18, 18, 4, 2, rgb(120, 50, 45), 3)  -- mulut
    adegan.q = tulis(Q, "?", 20, rgb(255, 236, 90))
    adegan.q2 = tulis(Q, "?", 12, rgb(255, 255, 255))
end

local offSejak
local function suasana()
    local t = os.clock()
    local marah = cfg.latih and env.SMPeringatan == "Keluar Zona!"
    -- baru tertidur setelah 20 detik OFF
    if cfg.latih then offSejak = nil else offSejak = offSejak or t end
    local ajak = not cfg.latih and env.SMPeringatan == "Masuk Zona!"
    local lelap = not ajak and offSejak ~= nil and t - offSejak >= 20

    aura.Visible, malam.Visible, tidur.Visible = marah, lelap, false
    adegan.tidur.Visible, adegan.tanya.Visible = lelap, ajak
    kartu.Visible = not (lelap or ajak)
    local sk = math.max(0.6, badanTombol.Size.Y.Offset / 45)
    adegan.skalaTidur.Scale, adegan.skalaTanya.Scale = sk, sk
    if lelap then
        local napas = math.floor(math.sin(t * 2) * 1.5 + 0.5)
        adegan.selimut.Position = UDim2.fromOffset(17, 23 - napas)
        adegan.selimut.Size = UDim2.fromOffset(24, 11 + napas)
        adegan.lipat.Position, adegan.lipat.Size = adegan.selimut.Position, UDim2.fromOffset(4, 11 + napas)
        for i, l in ipairs(adegan.z) do
            local q = (t * 0.45 + i / 3) % 1
            l.Position = UDim2.fromOffset(20 + q * 20, 20 - q * 16)
            l.TextSize = 7 + q * 8
            l.TextTransparency = q * q
        end
    elseif ajak then
        local garuk = math.floor(math.sin(t * 14) * 1.5 + 0.5)
        adegan.jari.Position = UDim2.fromOffset(27 + garuk, 9)
        local kedip = (t % 2.6) < 0.12 and 1 or 3
        for _, m in ipairs(adegan.mata) do m.Size = UDim2.fromOffset(3, kedip) end
        adegan.q.Position = UDim2.fromOffset(39, 9 + math.sin(t * 5) * 3)
        adegan.q.Rotation = math.sin(t * 3) * 18
        adegan.q2.Position = UDim2.fromOffset(4, 10 - math.sin(t * 5) * 2)
    end
    orang.Visible, kapak.Visible = not lelap, not lelap
    if lelap then bayang.GroupTransparency = 1 end
    for _, f in ipairs(wajahMarah) do f.Visible = marah end
    judul.Text = marah and "Keluar Zona!" or (ajak and "Mau latihan?" or (lelap and "Tidur dulu..." or "Auto Training"))

    for i, l in ipairs(zzz) do
        l.Visible = lelap
        local q = (t * 0.45 + i / 3) % 1
        l.Position = UDim2.fromOffset(11 + q * 24 + math.sin(q * 6) * 3, 36 - q * 30)
        l.TextSize = 8 + q * 9
        l.TextTransparency = q * q
    end
    if lelap then
        for i, f in ipairs(bintang) do f.BackgroundTransparency = 0.35 + 0.35 * math.sin(t * 2.5 + i * 1.7) end
        selimut.Size = UDim2.fromOffset(18, 9 + math.sin(t * 2) * 1.2) -- napas
        selimut.Position = UDim2.fromOffset(12, 42 - math.sin(t * 2) * 1.2)
    end
    local tepiLuar = badanTombol:FindFirstChildOfClass("UIStroke")
    if marah then
        local denyut = (math.sin(t * 10) + 1) / 2
        tepiLuar.Color = rgb(255, 25, 25):Lerp(rgb(255, 110, 60), denyut)
        tepiLuar.Thickness = 3 + denyut * 2
        for i, c in ipairs(cincin) do
            c.Transparency = math.clamp(0.15 + i * 0.18 - denyut * 0.15, 0, 1)
        end
        local w, h = badanTombol.Size.X.Offset, badanTombol.Size.Y.Offset
        for _, k in ipairs(pancar) do
            local q = (k.q + t * k.laju) % 1
            -- mulai dari tepi tombol lalu menyembur keluar
            local cx, cy = math.cos(k.a), math.sin(k.a)
            local tepiK = 1 / math.max(math.abs(cx) / (w / 2), math.abs(cy) / (h / 2), 0.001)
            local r = tepiK + 4 + q * 34
            local n = 2 + math.floor((1 - q) * 3) * 2
            k.f.Position = UDim2.new(0.5, math.floor(cx * r), 0.5, math.floor(cy * r))
            k.f.Size = UDim2.fromOffset(n, n)
            k.f.BackgroundTransparency = q * q
        end
        orang.Position = UDim2.fromOffset(math.sin(t * 45) * 1.5, 0) -- gemetar marah
        orang.Rotation = math.sin(t * 30) * 4
        kapak.Rotation = -35 + math.sin(t * 22) * 14 -- kapak diacung-acungkan
        bayang.GroupTransparency = 1
    else
        orang.Position, orang.Rotation = UDim2.fromOffset(0, 0), 0
        tepiLuar.Color, tepiLuar.Thickness = rgb(0, 0, 0), 3
    end
    return marah
end

local serpih = {}
local function semburan(n)
    for _ = 1, n do
        local s = math.random(2, 4)
        local f = baru("Frame", {Size = UDim2.fromOffset(s, s), BorderSizePixel = 0, ZIndex = 7,
            BackgroundColor3 = math.random() < 0.5 and ISI or TERANG}, kartu)
        table.insert(serpih, {f = f, x = 31, y = 31, vx = -math.random(20, 80), vy = -math.random(20, 100), umur = 0})
    end
end

-- {waktu, sudut, jenis gerak}: angkat, tahan, tebas, pantul, kembali
local KUNCI = {{0, 0}, {0.42, -55, "keluar"}, {0.52, -62, "halus"}, {0.64, 78, "masuk"},
    {0.75, 58, "keluar"}, {0.84, 68, "halus"}, {1.15, 0, "halus"}}
local function sudut(t)
    for i = 2, #KUNCI do
        local a, b = KUNCI[i - 1], KUNCI[i]
        if t <= b[1] then
            local p = math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1)
            if b[3] == "masuk" then p = p * p * p
            elseif b[3] == "keluar" then p = 1 - (1 - p) ^ 3
            else p = p * p * (3 - 2 * p) end
            return a[2] + (b[2] - a[2]) * p
        end
    end
    return 0
end

local t, pukul, kena, goyang, tumbang = 0, 0, false, 9, nil

local function langkah(dt)
    dt = math.min(dt, 0.05)
    goyang = goyang + dt
    if tumbang then
        -- pohon roboh, lalu tumbuh lagi
        tumbang = tumbang + dt
        local p = math.min(1, tumbang / 0.8)
        atas.Rotation = 80 * p * p
        atas.Position = UDim2.fromOffset(26 * p * p, 22 * p * p)
        atas.GroupTransparency = math.clamp((p - 0.6) / 0.4, 0, 1)
        kapak.Rotation = kapak.Rotation * (1 - math.min(1, dt * 8))
        bayang.GroupTransparency = 1
        if tumbang > 1.1 then
            local q = math.min(1, (tumbang - 1.1) / 0.5)
            atas.Rotation, atas.GroupTransparency = 0, 1 - q
            atas.Position = UDim2.fromOffset(0, -30 * (1 - q) ^ 3)
            for _, f in ipairs(takik) do f.Visible = false end
            if q >= 1 then tumbang, t, pukul, kena = nil, 0, 0, false end
        end
    else
        t = t + dt
        if t > 1.15 then t, kena = 0, false end
        kapak.Rotation = sudut(t)
        orang.Rotation = sudut(t) * 0.06
        bayang.Rotation = sudut(math.max(0, t - 0.035))
        bayang.GroupTransparency = (t > 0.54 and t < 0.68) and 0.55 or 1
        if t >= 0.64 and not kena then
            kena, goyang, pukul = true, 0, pukul + 1
            for i, f in ipairs(takik) do f.Visible = i == pukul end
            semburan(pukul == 4 and 16 or 8)
            if pukul >= 4 then tumbang = 0 end
        end
    end
    local geser = math.sin(goyang * 55) * 3 * math.exp(-goyang * 11)
    bawah.Position = UDim2.fromOffset(geser * 0.4, 0)
    if not tumbang then atas.Position = UDim2.fromOffset(geser, 0) end
    local k = math.max(0, 1 - goyang / 0.14)
    kilat.Size = UDim2.fromOffset(4 + 14 * (1 - k), 4 + 14 * (1 - k))
    kilat.BackgroundTransparency = 1 - k
    for i = #serpih, 1, -1 do
        local s = serpih[i]
        s.umur, s.vy = s.umur + dt, s.vy + 260 * dt
        s.x, s.y = s.x + s.vx * dt, s.y + s.vy * dt
        s.f.Position = UDim2.fromOffset(s.x, s.y)
        s.f.Rotation = s.f.Rotation + s.vx * dt * 8
        s.f.BackgroundTransparency = math.clamp((s.umur - 0.35) / 0.25, 0, 1)
        if s.umur > 0.6 then s.f:Destroy() table.remove(serpih, i) end
    end
end

badanTombol.Activated:Connect(function()
    skala.Scale = 0.9
    game:GetService("TweenService"):Create(skala, TweenInfo.new(0.3, Enum.EasingStyle.Back), {Scale = 1}):Play()
    local tekanLatih = env.SMTekanLatih or env.SMKlikLatih
    tekanLatih()
end)

-- cari tombol Pertanian, ikuti ukuran dan posisinya
local function letakkan()
    local asal, layar = gui.AbsolutePosition, gui.AbsoluteSize
    local pusat = {}
    for _, o in ipairs(player.PlayerGui:GetDescendants()) do
        if (o:IsA("TextLabel") or o:IsA("TextButton")) and (o.Text == "Pertanian" or o.Text == "Pangkalan") and terlihat(o) then
            local c = o.AbsolutePosition - asal + o.AbsoluteSize / 2
            if c.Y > 0 and c.Y < layar.Y * 0.3 and o.TextTransparency < 0.9 and o.AbsoluteSize.X > 20 then pusat[o.Text] = c end
        end
    end
    local a, b = pusat.Pangkalan, pusat.Pertanian
    if not (a and b) or b.X - a.X < 40 then return nil end -- tersembunyi: pakai posisi terakhir
    -- kedua tombol game simetris di tengah layar, jadi lebar satu tombol = jarak keduanya
    local jarak = b.X - a.X
    local w, h = jarak - 4, jarak * 0.375
    -- di tengah layar (titik tengah kedua tombol), tepat di bawahnya
    local x, y = layar.X / 2 - w / 2, b.Y + h / 2 + 6
    return x, y, w, h
end

local introMulai, introSelesai = false, false
local function intro(x, y, w, h)
    introMulai = true
    local TS = game:GetService("TweenService")
    local function geser(o, dur, goal, gaya, arah)
        TS:Create(o, TweenInfo.new(dur, gaya or Enum.EasingStyle.Quad, arah or Enum.EasingDirection.Out), goal):Play()
    end
    local sudutLuar = badanTombol:FindFirstChildOfClass("UICorner")
    local teks = {}
    for _, o in ipairs(badanTombol:GetChildren()) do
        if o:IsA("TextLabel") then o.Visible = false table.insert(teks, o) end
    end
    papan.Position = UDim2.fromScale(0, -1.05)
    atas.Position, bawah.Position = UDim2.fromOffset(0, 60), UDim2.fromOffset(0, 60)
    orang.Position = UDim2.fromOffset(-34, 0)
    kapak.Position, bayang.Position = UDim2.fromOffset(-22, 35), UDim2.fromOffset(-22, 35)
    bayang.GroupTransparency = 1
    -- a) lingkaran hitam bergaris
    sudutLuar.CornerRadius, sudutBingkai.CornerRadius = UDim.new(0.5, 0), UDim.new(0.5, 0)
    badanTombol.AnchorPoint = Vector2.new(0.5, 0.5)
    badanTombol.Position, badanTombol.Size = UDim2.fromOffset(x + w / 2, y + h / 2), UDim2.fromOffset(0, 0)
    badanTombol.Visible = true
    geser(badanTombol, 0.35, {Size = UDim2.fromOffset(h, h)}, Enum.EasingStyle.Back)
    task.wait(0.45)
    geser(badanTombol, 0.3, {Size = UDim2.fromOffset(w, h)})
    geser(sudutLuar, 0.3, {CornerRadius = UDim.new(0, 11)})
    geser(sudutBingkai, 0.3, {CornerRadius = UDim.new(0, 11)})
    task.wait(0.32)
    badanTombol.AnchorPoint, badanTombol.Position = Vector2.new(0, 0), UDim2.fromOffset(x, y)
    -- b) latar turun dari atas lalu memantul
    geser(papan, 0.65, {Position = UDim2.fromScale(0, 0)}, Enum.EasingStyle.Bounce)
    task.wait(0.68)
    for _, o in ipairs(teks) do o.Visible = true end
    -- c) pohon naik dari bawah
    geser(atas, 0.45, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Back)
    geser(bawah, 0.45, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Back)
    task.wait(0.48)
    -- d) orang berjalan dari kiri
    local t0 = os.clock()
    repeat
        local p = math.min(1, (os.clock() - t0) / 0.9)
        local dx, naik = -34 * (1 - p), -math.abs(math.sin(p * math.pi * 4)) * 3
        orang.Position = UDim2.fromOffset(dx, naik)
        orang.Rotation = math.sin(p * math.pi * 8) * 4 * (1 - p)
        kapak.Position, bayang.Position = UDim2.fromOffset(12 + dx, 35 + naik), UDim2.fromOffset(12 + dx, 35 + naik)
        task.wait()
    until p >= 1
    introSelesai = true
end

-- kebalikan animasi muncul: orang pergi, pohon turun, latar naik, lalu jadi lingkaran dan hilang
local function keluar()
    introSelesai = false
    local TS = game:GetService("TweenService")
    local function geser(o, dur, goal, gaya)
        TS:Create(o, TweenInfo.new(dur * 0.4, gaya or Enum.EasingStyle.Quad, Enum.EasingDirection.In), goal):Play()
    end
    aura.Visible, malam.Visible, tidur.Visible = false, false, false
    adegan.tidur.Visible, adegan.tanya.Visible, kartu.Visible = false, false, true
    local tepiL = badanTombol:FindFirstChildOfClass("UIStroke")
    tepiL.Color, tepiL.Thickness = rgb(0, 0, 0), 3
    orang.Visible, kapak.Visible, bayang.GroupTransparency = true, true, 1
    for _, f in ipairs(wajahMarah) do f.Visible = false end
    for _, o in ipairs(kartu:GetChildren()) do if o:IsA("TextLabel") then o.Visible = false end end
    local x, y = badanTombol.Position.X.Offset, badanTombol.Position.Y.Offset
    local w, h = badanTombol.Size.X.Offset, badanTombol.Size.Y.Offset
    geser(orang, 0.35, {Position = UDim2.fromOffset(-34, 0)})
    geser(kapak, 0.35, {Position = UDim2.fromOffset(-22, 35)})
    task.wait(0.144)
    geser(atas, 0.25, {Position = UDim2.fromOffset(0, 60)}, Enum.EasingStyle.Back)
    geser(bawah, 0.25, {Position = UDim2.fromOffset(0, 60)}, Enum.EasingStyle.Back)
    task.wait(0.104)
    for _, o in ipairs(badanTombol:GetChildren()) do if o:IsA("TextLabel") then o.Visible = false end end
    geser(papan, 0.3, {Position = UDim2.fromScale(0, -1.05)})
    task.wait(0.124)
    local luar = badanTombol:FindFirstChildOfClass("UICorner")
    badanTombol.AnchorPoint = Vector2.new(0.5, 0.5)
    badanTombol.Position = UDim2.fromOffset(x + w / 2, y + h / 2)
    geser(badanTombol, 0.22, {Size = UDim2.fromOffset(h, h)})
    geser(luar, 0.22, {CornerRadius = UDim.new(0.5, 0)})
    geser(sudutBingkai, 0.22, {CornerRadius = UDim.new(0.5, 0)})
    task.wait(0.096)
    geser(badanTombol, 0.22, {Size = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Back)
    task.wait(0.096)
    badanTombol.Visible = false
    badanTombol.AnchorPoint, badanTombol.Position = Vector2.new(0, 0), UDim2.fromOffset(x, y)
    badanTombol.Size = UDim2.fromOffset(w, h)
end

-- harus sembunyi? hanya kalau zona tebang / Pasar tampil di layar, atau tombol HUD kiri hilang (menu terbuka)
local hudPernahAda = false; env.SMSebab = nil
local function harusSembunyi()
    local layar = gui.AbsoluteSize
    local hud, sembunyiKan, diZona = false, false, false
    local sebab
    for _, o in ipairs(player.PlayerGui:GetDescendants()) do
        if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.TextTransparency < 0.9 then
            local t = o.Text:gsub("<[^>]->", ""):lower():match("^%s*(.-)%s*$")
            local zona = t == "ayunan otomatis" or t == "auto swing"
            local pasar = false
            for _, k in ipairs({"pasar", "market", "jual hewan peliharaan", "sell pets", "jejak kecepatan",
                "speed trail", "trade", "trading", "perdagangan", "tukar"}) do
                if t == k or (#k > 6 and t:find(k, 1, true) == 1) then pasar = true end
            end
            if t:sub(1, 5) == "toko " then pasar = true end -- Toko Gunung dll.
            local kiri = t == "shop" or t == "indeks" or t == "index"
            if (zona or pasar or kiri) and terlihat(o) then
                local u = o.AbsoluteSize
                local c = o.AbsolutePosition + u / 2
                -- label yang digeser ke luar layar tidak dihitung
                if u.X > 2 and u.Y > 2 and c.X > 0 and c.X < layar.X and c.Y > -60 and c.Y < layar.Y then
                    if kiri then
                        if c.X < layar.X * 0.3 then hud = true end
                    elseif zona or (c.X > layar.X * 0.15 and c.X < layar.X * 0.85 and c.Y < layar.Y * 0.45) then
                        sembunyiKan, sebab = true, "teks " .. o.Text
                        if zona then diZona = true end
                    end
                end
            end
        end
    end
    if hud then hudPernahAda = true end
    env.SMZona = diZona
    return sembunyiKan or (hudPernahAda and not hud)
end

local jeda, tunggu, sibuk, cek, sembunyi = 9, 0, false, 0, false

-- di zona pertanian (ada "Ayunan Otomatis"): muncul tombol Respawn
local tombolRespawn = baru("TextButton", {Text = "", AutoButtonColor = false, Visible = false,
    BackgroundColor3 = rgb(126, 84, 214), Position = UDim2.new(0.5, -60, 0, 10),
    Size = UDim2.fromOffset(120, 45)}, gui)
local skalaRespawn = baru("UIScale", {}, tombolRespawn)
do
    local function sudutkan(o, r) baru("UICorner", {CornerRadius = UDim.new(0, r)}, o) end
    local function tepi(o, warna, tebal, mode)
        return baru("UIStroke", {Color = warna, Thickness = tebal, LineJoinMode = Enum.LineJoinMode.Round,
            ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border}, o)
    end
    sudutkan(tombolRespawn, 11)
    tepi(tombolRespawn, rgb(0, 0, 0), 3)
    -- isi terang di dalam bingkai gelap
    local isi = baru("Frame", {Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8),
        BackgroundColor3 = rgb(160, 118, 240), BorderSizePixel = 0, ClipsDescendants = true}, tombolRespawn)
    sudutkan(isi, 7)
    -- bintik-bintik kotak khas tombol game
    for y = 0, 4 do
        for x = 0, 13 do
            baru("Frame", {Position = UDim2.fromOffset(3 + x * 8, 3 + y * 8), Size = UDim2.fromOffset(5, 5),
                BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.82, BorderSizePixel = 0}, isi)
        end
    end
    -- ikon panah putar gaya pixel
    local PETA = {
        "...#####.#.",
        "..#######..",
        ".###...###.",
        ".##...####.",
        "###........",
        "##.......##",
        "........###",
        ".####...##.",
        ".###...###.",
        "..#######..",
        ".#.#####...",
    }
    local ikon = baru("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.05, 0, 0.5, 0),
        Size = UDim2.fromOffset(33, 33), BackgroundTransparency = 1, ZIndex = 2}, tombolRespawn)
    for lapis = 1, 2 do -- 1 = garis hitam, 2 = warna
        for y, b in ipairs(PETA) do
            for x = 1, #b do
                if b:sub(x, x) == "#" then
                    local o = lapis == 1 and 2 or 0
                    baru("Frame", {Position = UDim2.fromOffset((x - 1) * 3 - o, (y - 1) * 3 - o),
                        Size = UDim2.fromOffset(3 + o * 2, 3 + o * 2), BorderSizePixel = 0, ZIndex = lapis + 1,
                        BackgroundColor3 = lapis == 1 and rgb(0, 0, 0)
                            or (y <= 5 and rgb(150, 240, 255) or rgb(80, 190, 255))}, ikon)
                end
            end
        end
    end
    local teks = baru("TextLabel", {Position = UDim2.new(0.34, 0, 0, 0), Size = UDim2.new(0.63, 0, 1, 0),
        BackgroundTransparency = 1, Text = "Respawn", Font = Enum.Font.FredokaOne, TextScaled = true,
        TextColor3 = rgb(255, 255, 255), ZIndex = 4}, tombolRespawn)
    baru("UITextSizeConstraint", {MaxTextSize = 18}, teks)
    tepi(teks, rgb(30, 18, 40), 2, Enum.ApplyStrokeMode.Contextual)
    tombolRespawn.MouseButton1Down:Connect(function() skalaRespawn.Scale = 0.93 end)
    tombolRespawn.MouseButton1Up:Connect(function() skalaRespawn.Scale = 1 end)
    tombolRespawn.MouseLeave:Connect(function() skalaRespawn.Scale = 1 end)
end
local tombolEsp = tombolRespawn:Clone()
do
    local isi, label
    for _, o in ipairs(tombolEsp:GetChildren()) do
        if o:IsA("TextLabel") then label = o
        elseif o:IsA("Frame") and o.BackgroundTransparency == 1 then o:Destroy()
        elseif o:IsA("Frame") then isi = o end
    end
    label.Position, label.Size = UDim2.fromScale(0.05, 0), UDim2.fromScale(0.9, 1)
    local function warnai()
        label.Text = env.SMESP and "👁 ESP ON" or "👁 ESP OFF"
        tombolEsp.BackgroundColor3 = env.SMESP and rgb(30, 130, 60) or rgb(90, 94, 110)
        isi.BackgroundColor3 = env.SMESP and rgb(52, 180, 90) or rgb(125, 130, 148)
    end
    warnai()
    tombolEsp.Parent = gui
    tombolEsp.Activated:Connect(function()
        env.SMSuara.main("klik")
        env.SMESP = not env.SMESP
        warnai()
    end)
end
local tombolBuah = tombolRespawn:Clone()
do
    local isi, label, ikon
    for _, o in ipairs(tombolBuah:GetChildren()) do
        if o:IsA("TextLabel") then label = o
        elseif o:IsA("Frame") and o.BackgroundTransparency == 1 then ikon = o
        elseif o:IsA("Frame") then isi = o end
    end
    ikon:ClearAllChildren()
    local PETA = { -- apel pixel: d = tangkai, h = daun, r = buah, p = kilap
        ".....d.hh..",
        ".....dhhh..",
        "..rrrdrrr..",
        ".rrrrrrrrr.",
        "rrpprrrrrrr",
        "rrprrrrrrrr",
        "rrrrrrrrrrr",
        "rrrrrrrrrrr",
        ".rrrrrrrrr.",
        "..rrrrrrr..",
        "...rr.rr...",
    }
    local WARNA_IKON = {d = rgb(110, 70, 35), h = rgb(90, 210, 80), r = rgb(230, 60, 55), p = rgb(255, 170, 160)}
    for lapis = 1, 2 do -- 1 = garis hitam, 2 = warna
        for y, b in ipairs(PETA) do
            for x = 1, #b do
                local c = WARNA_IKON[b:sub(x, x)]
                if c then
                    local o = lapis == 1 and 2 or 0
                    baru("Frame", {Position = UDim2.fromOffset((x - 1) * 3 - o, (y - 1) * 3 - o),
                        Size = UDim2.fromOffset(3 + o * 2, 3 + o * 2), BorderSizePixel = 0, ZIndex = lapis + 1,
                        BackgroundColor3 = lapis == 1 and rgb(0, 0, 0) or c}, ikon)
                end
            end
        end
    end
    local function warnai()
        label.Text = env.SMFruit and "Fruit ON" or "Fruit"
        tombolBuah.BackgroundColor3 = env.SMFruit and rgb(176, 96, 20) or rgb(90, 94, 110)
        isi.BackgroundColor3 = env.SMFruit and rgb(240, 150, 45) or rgb(125, 130, 148)
    end
    warnai()
    tombolBuah.Parent = gui
    tombolBuah.Activated:Connect(function()
        env.SMSuara.main("klik")
        env.SMFruit = not env.SMFruit
        warnai()
    end)
end
local sedangBawa = false
local baris -- posisi baris Pangkalan / Pertanian terakhir yang terlihat
local barisHilang = false
tombolRespawn.Activated:Connect(function()
    env.SMSuara.main("klik")
    if env.SMRespawn then env.SMRespawn() end
end)
local sudahIntro = false
local sambung
sambung = RunService.RenderStepped:Connect(function(dt)
    if not aktif then
        sambung:Disconnect()
        gui:Destroy()
        return
    end
    jeda, tunggu, cek = jeda + dt, tunggu + dt, cek + dt
    if cek > 0.2 then
        cek = 0
        local ok, hasil = pcall(harusSembunyi)
        if ok then sembunyi = hasil and not env.SMPeringatan end
        if env.SMSembunyiMenu then pcall(env.SMSembunyiMenu, sembunyi) end
        local okB, bx = pcall(letakkan)
        barisHilang = baris ~= nil and not (okB and bx)
        local okD, buah = pcall(env.SMDibawa, player)
        sedangBawa = okD and buah ~= nil
    end
    if jeda > 0.5 and not sibuk then
        jeda = 0
        local ok, x, y, w, h = pcall(letakkan)
        if ok and x then
            -- tengah-tengah Pangkalan dan Pertanian, sebaris dengan keduanya
            baris = {x, y - h - 6, w, h}
            ikonSkala.Scale = (h - 3) / 56
            if introSelesai then badanTombol.Position, badanTombol.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h) end
        end
    end
    -- Respawn di tempat Pangkalan, ESP di tempat Pertanian
    local ganti = env.SMZona == true or sedangBawa or (barisHilang and not sembunyi)
    tombolRespawn.Visible, tombolEsp.Visible, tombolBuah.Visible = ganti, ganti, ganti
    if introSelesai then badanTombol.Visible = not ganti end
    if baris then
        local x, y, w, h = baris[1], baris[2], baris[3], baris[4]
        tombolRespawn.Position = UDim2.fromOffset(x - w / 2 - 2, y)
        tombolEsp.Position = UDim2.fromOffset(x + w / 2 + 2, y)
        tombolRespawn.Size, tombolEsp.Size = UDim2.fromOffset(w, h), UDim2.fromOffset(w, h)
        -- Fruit di baris bawah (tempat Auto Training yang sedang disembunyikan)
        tombolBuah.Position = UDim2.fromOffset(x, y + h + 6)
        tombolBuah.Size = UDim2.fromOffset(w, h)
    else
        tombolRespawn.Position = UDim2.new(0.5, -122, 0, 10)
        tombolEsp.Position = UDim2.new(0.5, 2, 0, 10)
        tombolBuah.Position = UDim2.new(0.5, -60, 0, 61)
    end
    -- muncul / menghilang sesuai keadaan layar
    if not sibuk and sembunyi == introSelesai then
        if sembunyi then -- langsung hilang
            introSelesai = false
            badanTombol.Visible = false
        elseif sudahIntro then -- muncul lagi dengan cepat
            introSelesai, jeda = true, 9
            badanTombol.Visible = true
            skala.Scale = 0.7
            game:GetService("TweenService"):Create(skala, TweenInfo.new(0.18, Enum.EasingStyle.Back),
                {Scale = 1}):Play()
        elseif env.SMBolehIntro then -- animasi lengkap hanya pertama kali, setelah loading
            sibuk = true
            task.spawn(function()
                local ok, x, y, w, h = pcall(letakkan)
                if not (ok and x) then
                    x, y, w, h = gui.AbsoluteSize.X / 2 - 60, 62, 119, 45
                end
                ikonSkala.Scale = (h - 3) / 56
                intro(x, y, w, h)
                sudahIntro, sibuk = true, false
                env.SMAutoMuncul = true
            end)
        end
    end
    keadaan.Text = cfg.latih and "ON" or "OFF"
    keadaan.TextColor3 = cfg.latih and rgb(130, 255, 120) or rgb(255, 120, 110)
    dalam.Visible = introSelesai
    if introSelesai then
        local marah = suasana()
        if cfg.latih and not marah then
            langkah(dt)
        elseif not cfg.latih then -- pohon tegak lagi saat OFF
            tumbang, t, pukul, kena = nil, 0, 0, false
            atas.Rotation, atas.Position, atas.GroupTransparency = 0, UDim2.fromOffset(0, 0), 0
            kapak.Rotation, bayang.GroupTransparency = 0, 1
            for _, f in ipairs(takik) do f.Visible = false end
        end
    end
end)
end)()

-- ===== Popup chat: tetesan air dari bawah, memanjang di samping bintang =====
;(function()
    local TCS = game:GetService("TextChatService")
    local Players = game:GetService("Players")
    local induk = gethui and gethui() or game:GetService("CoreGui")
    local lama = induk:FindFirstChild("SMutasiChat")
    if lama then lama:Destroy() end
    if env.PopupChatStop then env.PopupChatStop() env.PopupChatStop = nil end

    local gui = Instance.new("ScreenGui")
    gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "SMutasiChat", true, 1001, false
    pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
    gui.Parent = induk

    local HITAM = Color3.fromRGB(18, 18, 21) -- warna bar atas Roblox
    local POS_X, POS_Y, TINGGI, UJUNG_X = 0.166, 0.255, 0.1, 0.64

    local function baru(kelas, parent, props)
        local o = Instance.new(kelas)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function bulat(o) baru("UICorner", o, {CornerRadius = UDim.new(0.5, 0)}) end

    local bar = baru("Frame", gui, {BackgroundColor3 = HITAM, BackgroundTransparency = 0.08,
        BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Visible = false, ClipsDescendants = true})
    bulat(bar)
    local teks = baru("TextLabel", bar, {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -22, 1, 0), Font = Enum.Font.BuilderSansBold, TextSize = 13,
        TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, TextTransparency = 1, TextWrapped = true, Text = ""})
    local tetes = baru("Frame", gui, {BackgroundColor3 = HITAM, BackgroundTransparency = 0.08,
        BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false})
    bulat(tetes)
    local foto = baru("ImageLabel", tetes, {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.75, 0.75), ImageTransparency = 1})
    bulat(foto)

    local function geser(o, dur, goal, gaya, arah)
        TS:Create(o, TweenInfo.new(dur, gaya or Enum.EasingStyle.Quad,
            arah or Enum.EasingDirection.Out), goal):Play()
    end

    local nomor, tampil = 0, false
    foto.AnchorPoint, foto.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
    local function animasiChat(muncul)
        nomor = nomor + 1
        local n = nomor
        local function tunggu(t) task.wait(t) return n == nomor and aktif end
        local v = gui.AbsoluteSize
        local h = math.floor(v.Y * TINGGI)
        local x, y = v.X * POS_X, v.Y * POS_Y
        local bx = x + h / 2 + 4
        local w = math.min(v.X * UJUNG_X - bx, env.SMLebar or math.huge)
        local puncak = v.Y * 0.135 -- tepat di bawah bar chat Roblox
        local tinggi = y + h / 2 - puncak
        local ikon = UDim2.fromOffset(x, v.Y * 0.085)
        local kecil = UDim2.fromOffset(h * 0.3, h * 0.3)
        local kapsul = UDim2.fromOffset(x, puncak + tinggi / 2)
        local ukuranKapsul = UDim2.fromOffset(h, tinggi)
        local lingkar, posLingkar = UDim2.fromOffset(h, h), UDim2.fromOffset(x, y)
        task.spawn(function()
            if muncul then
                bar.Visible = false
                foto.ImageTransparency = 1
                foto.Size = UDim2.fromOffset(h * 0.75, h * 0.75)
                tetes.Position, tetes.Size, tetes.Visible = ikon, kecil, true
                -- 1) tetesan memanjang turun dari ikon chat
                geser(tetes, 0.65, {Position = kapsul, Size = ukuranKapsul}, Enum.EasingStyle.Sine,
                    Enum.EasingDirection.InOut)
                if not tunggu(0.68) then return end
                -- 2) lepas dan membulat
                geser(tetes, 0.45, {Position = posLingkar, Size = lingkar}, Enum.EasingStyle.Back)
                if not tunggu(0.35) then return end
                geser(foto, 0.3, {ImageTransparency = 0})
                -- 3) bar keluar ke kanan
                bar.Position = UDim2.fromOffset(x, y)
                bar.Size, bar.Visible = UDim2.fromOffset(h * 0.6, h * 0.8), true
                geser(bar, 0.6, {Position = UDim2.fromOffset(bx, y), Size = UDim2.fromOffset(w, h)},
                    Enum.EasingStyle.Back)
            else
                geser(bar, 0.3, {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(h * 0.6, h * 0.8)})
                if not tunggu(0.3) then return end
                bar.Visible = false
                geser(foto, 0.2, {ImageTransparency = 1})
                geser(tetes, 0.25, {Position = kapsul, Size = ukuranKapsul}, Enum.EasingStyle.Sine)
                if not tunggu(0.25) then return end
                geser(tetes, 0.3, {Position = ikon, Size = kecil},
                    Enum.EasingStyle.Sine, Enum.EasingDirection.In)
                if not tunggu(0.3) then return end
                tetes.Visible = false
            end
        end)
    end

    local daftar, terbuka, batas, jalan = {}, false, 0, false
    local sudutBar = bar:FindFirstChildOfClass("UICorner")
    teks.Visible = false

    local function ukuranBar()
        local v = gui.AbsoluteSize
        local h = math.floor(v.Y * TINGGI)
        local x, y = v.X * POS_X, v.Y * POS_Y
        local bx = x + h / 2 + 4
        local baris = math.floor(h * 0.72)
        local tinggi = h + math.max(0, #daftar - 1) * baris
        -- lebar mengikuti teks terpanjang
        local lebar = 0
        for _, l in ipairs(daftar) do
            lebar = math.max(lebar, game:GetService("TextService")
                :GetTextSize(l.Text, 12, Enum.Font.BuilderSansBold, Vector2.new(10000, 100)).X)
        end
        env.SMLebar = lebar + 34
        return h, baris, UDim2.fromOffset(bx, y + (tinggi - h) / 2),
            UDim2.fromOffset(math.min(v.X * UJUNG_X - bx, env.SMLebar), tinggi)
    end

    local function susun()
        local h, baris = ukuranBar()
        sudutBar.CornerRadius = UDim.new(0, math.floor(h / 2))
        for i, l in ipairs(daftar) do
            geser(l, 0.25, {Position = UDim2.fromOffset(12, (h - baris) / 2 + (i - 1) * baris)})
            l.Size = UDim2.new(1, -20, 0, baris)
        end
    end

    local function tambah(isi)
        local h, baris = ukuranBar()
        local l = teks:Clone()
        l.Text, l.Visible, l.TextTransparency, l.TextWrapped = isi, true, 1, false
        l.TextScaled, l.TextSize = true, 12
        Instance.new("UITextSizeConstraint", l).MaxTextSize = 12
        l.Position = UDim2.fromOffset(12, #daftar * baris + 10)
        l.Parent = bar
        table.insert(daftar, l)
        ukuranBar() -- hitung lebar sebelum animasi muncul
        if #daftar > 5 then table.remove(daftar, 1):Destroy() end
        susun()
        if terbuka then
            local _, _, pos, ukur = ukuranBar()
            geser(bar, 0.3, {Position = pos, Size = ukur}, Enum.EasingStyle.Back)
            geser(l, 0.25, {TextTransparency = 0})
        end
    end

    env.SMNotif = function() end -- notif lain tidak ditampilkan lagi
    env.SMPopup = function(isi)
        if not aktif then return end
        tambah(tostring(isi))
        batas = os.clock() + 7
        if jalan then return end
        jalan = true
        task.spawn(function()
            while aktif and splashGui do task.wait(0.3) end
            foto.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=60&h=60"
            tampil, terbuka = true, false
            animasiChat(true)
            task.wait(1.9) -- tunggu animasi tetesan selesai
            terbuka = true
            susun()
            local _, _, pos, ukur = ukuranBar()
            geser(bar, 0.3, {Position = pos, Size = ukur})
            for _, l in ipairs(daftar) do geser(l, 0.2, {TextTransparency = 0}) end
            batas = os.clock() + 7
            while aktif and #daftar > 0 and (env.SMZona or os.clock() < batas) do
                -- di zona pertanian tidak ditutup; setelah keluar, tutup 3 detik kemudian
                if env.SMZona then batas = os.clock() + 3 end
                task.wait(0.2)
            end
            terbuka, tampil = false, false
            local lama = daftar
            daftar = {}
            for _, l in ipairs(lama) do geser(l, 0.1, {TextTransparency = 1}) end
            animasiChat(false)
            task.wait(1)
            for _, l in ipairs(lama) do l:Destroy() end
            jalan = false
            if #daftar > 0 then -- ada notif masuk saat sedang menutup
                local sisa = daftar
                daftar = {}
                for _, l in ipairs(sisa) do
                    local t = l.Text
                    l:Destroy()
                    env.SMPopup(t)
                end
            end
        end)
    end
    local setTerakhir = "" -- supaya notif chat tidak langsung terhapus di zona
    function env.SMSet(isi)
        local kunci = table.concat(isi, "\n")
        if kunci == setTerakhir and (#daftar > 0 or #isi == 0) then return end
        setTerakhir = kunci
        for _, l in ipairs(daftar) do l:Destroy() end
        daftar = {}
        for _, t in ipairs(isi) do env.SMPopup(t) end
    end

    -- ada yang mengambil: hapus semua notif, ganti satu baris
    local ambilTerakhir = {}
    function env.SMAmbil(nama, mutasi, buah)
        local k = (nama .. "|" .. mutasi):lower()
        if ambilTerakhir[k] and os.clock() - ambilTerakhir[k] < 30 then return end
        ambilTerakhir[k] = os.clock()
        env.SMTahanIngat = os.clock() + 5
        for _, l in ipairs(daftar) do l:Destroy() end
        daftar = {}
        env.SMPopup(nama .. " SUDAH MENGAMBIL " .. mutasi .. " " .. buah)
    end
    task.spawn(function()
        while aktif do task.wait(1) end
        gui:Destroy()
    end)
end)()

-- ===== Gaya Shop: padat, tulisan bergaris hitam =====
;(function()
    local function tegas(o)
        if not (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) or o.Text == "" then return end
        local s = Instance.new("UIStroke")
        s.Color, s.Thickness = Color3.new(0, 0, 0), 1.2
        s.Parent = o
    end
    for _, o in ipairs(panel:GetDescendants()) do tegas(o) end
    panel.DescendantAdded:Connect(function(o) task.defer(tegas, o) end)
    local sapi = env.SMGambar(env.SMSapi, logo, 2, 3)
    env.SMIkonLogo = sapi
    Instance.new("UIScale", sapi).Scale = 0.75
end)()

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
    logo.BackgroundColor3 = statusOnline and Color3.fromRGB(105, 195, 255) or Color3.fromRGB(210, 60, 70)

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
env.SMTahan, env.SMJalan, env.SMKebun, env.SMPeringatan = false, false, nil, nil
;(function()
    local RADIUS = 25 -- jari-jari zona latihan (stud)

    local lapis = buat("ScreenGui", {Name = "SMutasiZona", ResetOnSpawn = false, DisplayOrder = 1001},
        gethui and gethui() or game:GetService("CoreGui"))
    local nomor = 0

    local function tutup()
        env.SMPeringatan = nil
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

    function env.SMTekanLatih()
        tutup()
        nomor = nomor + 1
        atur(not cfg.latih)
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

        -- peringatan tampil di tombol Auto Training (tanpa popup)
        env.SMPeringatan = judulZ
        -- beri 10 detik untuk mengetuk tombol sebelum karakter berjalan lagi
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
                    tanya("Keluar Zona!")
                elseif not diDalam and d <= RADIUS then
                    diDalam = true
                    -- kalau bot sendiri yang berjalan masuk, tidak perlu bertanya
                    if not env.SMJalan then tanya("Masuk Zona!", true) end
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
                    env.SMAkar = akar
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
    local diag = buat("TextButton", {Position = UDim2.fromOffset(0, 220), Size = UDim2.fromOffset(86, 32),
        Text = "🔍 Diagnosa", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = PUTIH,
        BackgroundColor3 = UNGU}, halSetelan)
    animasi(diag)
    -- ----- Server hop & server sepi -----
    local sedangPindah = false
    local function pindah(sepi)
        if sedangPindah then return end
        sedangPindah = true
        toast(sepi and "🏠 Mencari server sepi..." or "🔀 Mencari server lain...")
        task.spawn(function()
            local ok, err = pcall(function()
                local Http = game:GetService("HttpService")
                local calon, kursor = {}, ""
                for _ = 1, 3 do
                    local data = Http:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId
                        .. "/servers/Public?sortOrder=Asc&limit=100" .. kursor))
                    for _, sv in ipairs(data.data or {}) do
                        local n = sv.playing or 0
                        if sv.id ~= game.JobId and n >= 1 and n < sv.maxPlayers and (not sepi or n <= 3) then
                            table.insert(calon, sv)
                        end
                    end
                    if #calon > 0 or type(data.nextPageCursor) ~= "string" then break end
                    kursor = "&cursor=" .. data.nextPageCursor
                    task.wait(1)
                end
                if #calon == 0 then
                    toast(sepi and "Tidak ada server 1-3 pemain, coba lagi nanti" or "Server lain tidak ditemukan")
                    return
                end
                local sv = calon[math.random(1, #calon)]
                toast("Pindah ke server berisi " .. sv.playing .. " pemain...")
                env.SMutasiRejoin = true
                simpan()
                task.wait(1)
                game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, sv.id, player)
                task.wait(20) -- masih di sini berarti gagal
                env.SMutasiRejoin = nil
                toast("Gagal pindah, coba lagi")
            end)
            if not ok then
                env.SMutasiRejoin = nil
                warn("SMutasi server:", err)
                toast("Gagal ambil daftar server")
            end
            sedangPindah = false
        end)
    end
    for i, d in ipairs({{"🔀 Server Hop", false}, {"🏠 Server Sepi", true}}) do
        local t = buat("TextButton", {Position = UDim2.fromOffset(i * 92, 220), Size = UDim2.fromOffset(86, 32),
            Text = d[1], Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = PUTIH,
            BackgroundColor3 = UNGU}, halSetelan)
        animasi(t)
        t.Activated:Connect(function() pindah(d[2]) end)
    end

    -- ----- Deteksi sesama pengguna skrip -----
    -- tanda: animasi nyaris tak terlihat dengan kecepatan khusus, yang ikut tampil di HP pemain lain
    local ID_TANDA, LAJU_TANDA = "rbxassetid://507770453", 0.013
    task.spawn(function()
        local track, karakter
        local sudah = {}
        local function animator(ch)
            local h = ch and ch:FindFirstChildOfClass("Humanoid")
            return h and h:FindFirstChildOfClass("Animator")
        end
        while aktif do
            pcall(function()
                local a = animator(player.Character)
                if a and (karakter ~= player.Character or not track.IsPlaying) then
                    local anim = Instance.new("Animation")
                    anim.AnimationId = ID_TANDA
                    track = a:LoadAnimation(anim)
                    track.Priority, track.Looped = Enum.AnimationPriority.Core, true
                    track:Play(0.1, 0.001, LAJU_TANDA)
                    karakter = player.Character
                end
                for _, lain in ipairs(game:GetService("Players"):GetPlayers()) do
                    local la = lain ~= player and not sudah[lain.UserId] and animator(lain.Character)
                    if la then
                        for _, t in ipairs(la:GetPlayingAnimationTracks()) do
                            if t.Animation and t.Animation.AnimationId == ID_TANDA
                                and math.abs(t.Speed - LAJU_TANDA) < 0.002 then
                                sudah[lain.UserId] = true
                                toast("🐮 " .. lain.DisplayName .. " juga pakai S Mutasi!")
                                break
                            end
                        end
                    end
                end
            end)
            task.wait(4)
        end
        if track then pcall(function() track:Stop() end) end
    end)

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

end)()
