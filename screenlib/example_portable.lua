-- Пример OriginPortable. Окно 420x300 справа сверху, две колонки и свободная панель.
local portable = loadstring(game:HttpGet("https://raw.githubusercontent.com/lexabrizhedstruykami/scripts/main/screenlib/OriginPortable.lua"))()

local window = portable:Window({
    Title = "My Script",
    Size = { 440, 320 },
    MinSize = { 360, 240 },
    Position = "topright",
    Buttons = { Minimize = true, Hide = true, Settings = true, Close = true },
})

-- Левая панель списком, правая сеткой в две колонки.
local left = window:Panel({ Title = "Farm", Pos = { 0, 0 }, Size = { 0.5, 1 }, Layout = "list" })
local farm = left:Toggle("Auto Farm", false, function(on) print("farm", on) end)
left:Slider("Range", 5, 50, 20, function(v) print("range", v) end)
left:Dropdown("Target", { "Nearest", "Lowest HP", "Boss" }, "Nearest", function(v) print(v) end)

local right = window:Panel({
    Title = "Actions", Pos = { 0.5, 0 }, Size = { 0.5, 1 }, Layout = "grid", Columns = 2, Gap = 6,
})
right:Button("Teleport", function() print("tp") end)
right:Button("Heal", function() print("heal") end)
right:Button("Reset", function() print("reset") end)
right:Button("Stop", function() farm.SetState(false) end)

-- Если нужен совсем свободный режим, ставьте элементы по координатам.
-- local free = window:Panel({ Title = "Free", Layout = "free", Size = { 1, 1 } })
-- free:Button({ Text = "Go", Pos = { 10, 10 }, Size = { 120, 32 } }, function() end)
-- free:At({ 10, 52 }, { 200, 30 }):Toggle("Speed", false, function(on) end)
