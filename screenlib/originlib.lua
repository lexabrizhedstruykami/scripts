--[[ ==========================================================================
                                 originLIB v5.10
                  UI-библиотека для Roblox: окна, вкладки, элементы,
                  уведомления, темы и автоматическая очистка ресурсов
     ==========================================================================

  ВОЗМОЖНОСТИ
    * Несколько независимых окон: у каждого своя тема, свои вкладки, свои
      тогглы и свой Unload (window:Unload() / originLIB:Unload()).
    * Элементы: Button, Toggle, Slider, TextBox, Keybind, ColorPicker,
      Dropdown, MultiDropdown, Paragraph, Section, Label, Divider, Notice.
    * Уведомления (originLIB:Notify) и вступительная плашка (ShowIntro).
    * Встроенная вкладка "GUI Settings": клавиша меню, ресайз окна, цвета
      темы, радиус скругления, курсор, тень, стекло, размытие экрана,
      предупреждение о качестве графики, кнопка выгрузки скрипта.
    * Автоочистка: Unload выключает тогглы, выполняет OnUnload-таски,
      отключает подключения и удаляет весь интерфейс и эффекты.

  БЫСТРЫЙ СТАРТ
    local originLIB = loadstring(game:HttpGet("URL"))()
    local window = originLIB:Window({ Title = "My Hub" })
    local tab = window:Tab("Main")
    tab:Toggle("Auto Farm", false, function(state) print(state) end)
    -- Пример с остальными элементами — в самом низу файла (закомментирован).

  ИСТОРИЯ ИЗМЕНЕНИЙ

  v5.10
    [CHANGE]  Enable Blur теперь использует объект UIBlur: блюр лежит на самом
              окне, работает поверх других меню, без бликов солнца и отставания
              при быстром движении. Слайдер Glass Y Offset и предупреждение про
              графику показываются только если в клиенте нет UIBlur. Новый
              список Blur Strength (Light, Medium, Heavy).
              Список Blur Type (UIBlur или Glass part) переключает на старое
              стекло вручную, калибровка Glass Y Offset нужна только ему.
              API: window:SetGlassStrength, GetGlassStrength, SetGlassMode, GetGlassMode.

  v5.9
    [FEATURE] Стили: список Style в настройках, стили лежат в styles.lua
              (Original и M3 Expressive). Для origin lib стиль задаёт цвета
              Background, TopBar, Element и радиус. API: SetStyle, GetStyle,
              GetStyles, OnStyleChange, RegisterStyle, LoadStyles. Ключ
              конфига style.

  v5.8
    [FEATURE] Безопасная зона: окно возвращается внутрь зоны, если его
              отпустили за краем. Зона двигается и меняет размер по сетке 5%,
              настраивается в GUI Settings (ключи keeponscreen, safezone
              в общем конфиге).
    [FEATURE] Режим стримера как флаг для скриптов: originLIB:SetStreamerMode,
              GetStreamerMode, OnStreamerMode, Mask. В самом меню скрывать
              нечего, ника и аватарки здесь нет.

  v5.7
    [FEATURE] Общие функции из functions.lua (tab:BindButton и другие),
              файл общий с origin new. См. блок ОБЩИЕ ФУНКЦИИ внизу файла.
    [FEATURE] Keybind: возвращает SetKey, четвёртый параметр onChange,
              клавиша Unknown показывается как None.

  v5.6
    [FEATURE] Выбор библиотеки интерфейса в GUI Settings ("UI lib":
              "origin lib" или "origin new"). Выбор сохраняется в файл
              originLIB_uilib.txt, после смены приходит уведомление
              "Restart the script to enable other ui lib".
    [FEATURE] originLIB:GetUILib() и originLIB:SetUILib(name).

  v5.5
    [FEATURE] Второй Notice в GUI Settings (под "Glass Y Offset"): про баги
              после обновлений и подстройку стекла под размер экрана.
    [FIX]     Обычная тень съезжала вверх (~58 px): позиция бралась из
              AbsolutePosition. Теперь тень повторяет Position/Size окна.
    [FIX]     Стекло ("Enable Blur"): положение считается из Position/Size
              окна и области ScreenGui, а не из AbsolutePosition.
    [FEATURE] Тоггл "Window Shadow" — window:SetShadowEnabled(bool).
    [CHANGE]  Тень больше не скрывается сама при включённом стекле.

  v5.4
    [FEATURE] Тоггл "Glass Darkness" (window:SetGlassDark) и слайдер
              "Glass Y Offset" (window:SetGlassOffsetY).
    [FEATURE] Предупреждение о качестве графики (шкала 1-10, порог 8),
              обновляется на лету. Новый элемент Tab:Notice(text, color).

  v5.3
    [CHANGE]  Курсор: если он уже свободен — не трогается вообще; действует
              только когда курсор реально закрыт (LockCenter или скрыт);
              состояние возвращается, только если его меняла библиотека.
    [FEATURE] "Auto Unlock Cursor" — originLIB:SetCursorUnlock(bool).
    [FEATURE] "Enable Blur": фон окна на 50% прозрачный + Part-стекло
              (Transparency 0.3, без коллизии) по размеру окна, следует за
              окном и камерой — window:SetGlassEnabled(bool).
    [CHANGE]  Прежние "Background Blur"/"Blur Intensity" переименованы в
              "Fullscreen Blur"/"Fullscreen Blur Intensity".

  v5.2
    [FEATURE] Размытие всего экрана (Lighting.BlurEffect) с настройкой
              интенсивности — originLIB:SetBlurEnabled / SetBlurSize.

  v5.1
    [FEATURE] Новый визуальный стиль: тень и свечение окна, градиент шапки,
              pill-переключатель Toggle, Slider с "ручкой", HEX-код в
              ColorPicker, анимированные Dropdown/MultiDropdown, hover-эффекты.
    [FIX]     Тень скрывается вместе с окном.
    [FIX]     Все символы интерфейса заменены на ASCII (в шрифте Gotham нет
              глифов для многих Unicode-знаков — рисовался "квадрат").
    [FIX]     Ctrl/Shift/Alt привязываются сразу в обе стороны (Left/Right).
    [FEATURE] Пока окно открыто, курсор мыши свободен.

  v5.0
    [FIX]     Toggle синхронизирует состояние с реестром Unload (раньше
              авто-выключение при Unload могло не сработать).
    [FIX]     Slider реагирует только на клик по самой полосе.
    [FIX]     Захват клавиши в Keybind можно отменить (Escape).
    [PERF]    Подключения к UserInputService централизованы: 3 на окно вместо
              одного на каждый элемент (раньше — утечка памяти).
    [PERF]    Keybind'ы диспатчатся через hash-map по KeyCode.
    [FEATURE] Несколько независимых окон; window:OnUnload / window:Unload;
              originLIB:UnloadAll().
    [FEATURE] Новые элементы: Label, Divider, MultiDropdown.
    [FEATURE] Dropdown закрывается при открытии другого в том же окне.
    [FIX]     Колбэки и OnUnload-таски вызываются через pcall.
    [FIX]     Библиотека не создаёт демо-интерфейс сама при loadstring.

  v4.0
    Первая версия: базовые элементы, уведомления, вступительная плашка,
    вкладка настроек, автоочистка.
============================================================================ ]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

-- Настройки "стеклянного" режима окна (кнопка "Enable Blur" в GUI Settings).
local GLASS_PART_TRANSPARENCY = 0.3    -- прозрачность парта-стекла ("тьма" включена)
local GLASS_CLEAR_TRANSPARENCY = 0.98  -- почти невидимое стекло ("тьма" выключена, блюр остаётся)
local GLASS_WINDOW_TRANSPARENCY = 0.5  -- прозрачность фона окна (наполовину)
local GLASS_DISTANCE = 0.001           -- отступ парта от плоскости камеры (studs)

local originLIB = {
    Version = "5.10",
    Name = "origin lib",
    Windows = {},            -- все живые окна (для UnloadAll / многооконности)
    GlobalUnloadTasks = {},  -- таски, зарегистрированные через originLIB:OnUnload
    NotificationHolder = nil,
    NotifGui = nil,
    _openWindowCount = 0,
    _nextWindowId = 0,
    -- Курсор
    _cursorUnlockEnabled = true, -- настройка "Auto Unlock Cursor"
    _cursorChanged = false,      -- меняли ли МЫ курсор (только тогда его восстанавливаем)
    _cursorConn = nil,           -- RenderStepped-проверка, живёт только пока открыто окно
    _savedMouseIconEnabled = nil,
    _savedMouseBehavior = nil,
    -- Полноэкранный блюр (Lighting.BlurEffect)
    _blurEnabled = false,
    _blurSize = 12,
    BlurEffect = nil,
    -- Стеклянный парт (общий DepthOfField на все окна с включённым стеклом)
    _glassUsers = 0,
    _glassDOF = nil,
}
originLIB.__index = originLIB

-- Выбор библиотеки интерфейса. Читает и пишет загрузчик (OriginLoader.lua).
local LIB_NAME = "origin lib"
local UI_LIB_NAMES = { "origin lib", "origin new" }
local UI_LIB_FILE = "originLIB_uilib.txt"
local CFG_FILE = "OriginNewGuiSettings.cfg" -- общий конфиг с origin new, здесь трогаем только строку lib
local RESTART_MESSAGE = "Restart the script to enable other ui lib"

local function normalizeUILib(value)
    if type(value) ~= "string" then return nil end
    value = value:lower():gsub("^%s+", ""):gsub("%s+$", "")
    for _, name in ipairs(UI_LIB_NAMES) do
        if name == value then return name end
    end
    return nil
end

-- Строка lib из конфига (или nil).
local function cfgGetLib()
    local choice
    pcall(function()
        if readfile and isfile and isfile(CFG_FILE) then
            for line in (readfile(CFG_FILE) .. "\n"):gmatch("(.-)\r?\n") do
                local key, value = line:match("^%s*([%w_]+)%s*:%s*(.-)%s*$")
                if key and key:lower() == "lib" then choice = normalizeUILib(value) end
            end
        end
    end)
    return choice
end

-- Меняет только строку lib, остальные строки конфига остаются как были.
local function cfgSetLib(name)
    local ok = false
    pcall(function()
        if not writefile then return end
        local lines, found = {}, false
        if readfile and isfile and isfile(CFG_FILE) then
            for line in (readfile(CFG_FILE) .. "\n"):gmatch("(.-)\r?\n") do
                if line ~= "" then
                    local key = line:match("^%s*([%w_]+)%s*:")
                    if key and key:lower() == "lib" then
                        line = "lib:" .. name
                        found = true
                    end
                    lines[#lines + 1] = line
                end
            end
        end
        if not found then lines[#lines + 1] = "lib:" .. name end
        writefile(CFG_FILE, table.concat(lines, "\n") .. "\n")
        ok = true
    end)
    return ok
end

-- Читает любой ключ из общего конфига (строка или nil).
local function cfgGetKey(key)
    local result
    pcall(function()
        if readfile and isfile and isfile(CFG_FILE) then
            for line in (readfile(CFG_FILE) .. "\n"):gmatch("(.-)\r?\n") do
                local k, value = line:match("^%s*([%w_]+)%s*:%s*(.-)%s*$")
                if k and k:lower() == key:lower() then result = value:gsub("%s+%(.*%)%s*$", "") end
            end
        end
    end)
    return result
end

-- Меняет одну строку конфига, остальные остаются как были.
local function cfgSetKey(key, value)
    pcall(function()
        if not writefile then return end
        local lines, found = {}, false
        if readfile and isfile and isfile(CFG_FILE) then
            for line in (readfile(CFG_FILE) .. "\n"):gmatch("(.-)\r?\n") do
                if line ~= "" then
                    local k = line:match("^%s*([%w_]+)%s*:")
                    if k and k:lower() == key:lower() then
                        line = key .. ":" .. tostring(value)
                        found = true
                    end
                    lines[#lines + 1] = line
                end
            end
        end
        if not found then lines[#lines + 1] = key .. ":" .. tostring(value) end
        writefile(CFG_FILE, table.concat(lines, "\n") .. "\n")
    end)
end

local function cfgBool(raw, default)
    if raw == nil then return default end
    raw = tostring(raw):lower()
    if raw == "true" or raw == "yes" or raw == "1" or raw == "on" then return true end
    if raw == "false" or raw == "no" or raw == "0" or raw == "off" then return false end
    return default
end

-- "x,y,w,h" из конфига (безопасная зона). Возвращает четыре числа или nil.
local function parseZone(raw)
    if type(raw) ~= "string" then return nil end
    local a, b, c, d = raw:match("^%s*(-?%d+%.?%d*)%s*,%s*(-?%d+%.?%d*)%s*,%s*(-?%d+%.?%d*)%s*,%s*(-?%d+%.?%d*)%s*$")
    if not a then return nil end
    return tonumber(a), tonumber(b), tonumber(c), tonumber(d)
end

-- Возвращает сохранённый выбор ("origin lib" или "origin new"), либо nil.
function originLIB:GetUILib()
    local choice = cfgGetLib()
    if not choice then
        pcall(function()
            if readfile and isfile and isfile(UI_LIB_FILE) then
                choice = normalizeUILib(readfile(UI_LIB_FILE))
            end
        end)
    end
    if not choice then
        pcall(function() choice = normalizeUILib(getgenv().originLIB_UILib) end)
    end
    return choice
end

-- Сохраняет выбор. Возвращает true, если удалось записать хотя бы куда-то.
function originLIB:SetUILib(name)
    name = normalizeUILib(name)
    if not name then return false end
    local saved = cfgSetLib(name)
    pcall(function()
        if writefile then
            writefile(UI_LIB_FILE, name)
            saved = true
        end
    end)
    pcall(function()
        getgenv().originLIB_UILib = name
        saved = true
    end)
    return saved
end

-- ==========================================
-- КУРСОР
-- Пока открыто хотя бы одно окно, курсор должен быть свободен, иначе по
-- интерфейсу не покликать. ВАЖНО: если курсор уже свободен — мы его вообще
-- не трогаем (не закрываем/открываем заново, ничего не сохраняем). Действуем
-- только когда он реально "закрыт": залочен по центру (шифтлок, первое лицо)
-- или скрыт. Исходное состояние восстанавливаем, только если МЫ его меняли.
-- LockCurrentPosition (вращение камеры зажатой ПКМ) намеренно не трогаем.
-- ==========================================
local function cursorIsClosed()
    return UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
        or not UserInputService.MouseIconEnabled
end

function originLIB:_unlockCursorIfClosed()
    if not cursorIsClosed() then return end

    if not self._cursorChanged then
        self._savedMouseBehavior = UserInputService.MouseBehavior
        self._savedMouseIconEnabled = UserInputService.MouseIconEnabled
        self._cursorChanged = true
    end

    UserInputService.MouseIconEnabled = true
    if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    end
end

function originLIB:_restoreCursor()
    if not self._cursorChanged then return end
    self._cursorChanged = false

    if self._savedMouseBehavior ~= nil then
        UserInputService.MouseBehavior = self._savedMouseBehavior
    end
    if self._savedMouseIconEnabled ~= nil then
        UserInputService.MouseIconEnabled = self._savedMouseIconEnabled
    end
    self._savedMouseBehavior = nil
    self._savedMouseIconEnabled = nil
end

function originLIB:_applyCursorState()
    local manage = self._cursorUnlockEnabled and self._openWindowCount > 0

    if manage then
        self:_unlockCursorIfClosed()
        -- Игра может залочить курсор обратно (шифтлок/прицел) — проверяем каждый
        -- кадр, но пишем в UserInputService только если он действительно закрыт.
        if not self._cursorConn then
            self._cursorConn = RunService.RenderStepped:Connect(function()
                self:_unlockCursorIfClosed()
            end)
        end
    else
        if self._cursorConn then
            self._cursorConn:Disconnect()
            self._cursorConn = nil
        end
        self:_restoreCursor()
    end
end

-- Включить/выключить автоматическое освобождение курсора (тоггл в GUI Settings).
function originLIB:SetCursorUnlock(state)
    self._cursorUnlockEnabled = state and true or false
    self:_applyCursorState()
end

-- Вызывается окнами при открытии (+1) / закрытии (-1). Счётчик, а не флаг,
-- чтобы всё работало при нескольких одновременно открытых окнах.
function originLIB:_adjustMouseCapture(delta)
    self._openWindowCount = math.max(0, self._openWindowCount + delta)
    self:_applyCursorState()
    -- Полноэкранный блюр гаснет вместе с последним закрытым окном.
    self:_applyBlurState()
end

local WindowClass = {}
WindowClass.__index = WindowClass

local TabClass = {}
TabClass.__index = TabClass

-- ==========================================
-- УТИЛИТЫ
-- ==========================================

-- FIX: "Ctrl не работает" почти всегда означает, что физически нажимается
-- ЛЕВЫЙ Control, а привязана только RightControl (Roblox различает их как
-- разные KeyCode). То же касается Shift/Alt. Регистрируя биндинг клавиши,
-- мы автоматически привязываем и её "пару", чтобы неважно было, какой именно
-- физический Ctrl/Shift/Alt нажал пользователь.
local PAIRED_KEYS = {
    [Enum.KeyCode.LeftControl] = Enum.KeyCode.RightControl,
    [Enum.KeyCode.RightControl] = Enum.KeyCode.LeftControl,
    [Enum.KeyCode.LeftShift] = Enum.KeyCode.RightShift,
    [Enum.KeyCode.RightShift] = Enum.KeyCode.LeftShift,
    [Enum.KeyCode.LeftAlt] = Enum.KeyCode.RightAlt,
    [Enum.KeyCode.RightAlt] = Enum.KeyCode.LeftAlt,
}

local function tween(object, properties, duration)
    local info = TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local anim = TweenService:Create(object, info, properties)
    anim:Play()
    return anim
end

local function protectUI(gui)
    -- Порядок: gethui, затем CoreGui, затем PlayerGui. На слабых executor-ах
    -- нет gethui или нет доступа к CoreGui, тогда интерфейс уходит в PlayerGui.
    pcall(function()
        if syn and syn.protect_gui then syn.protect_gui(gui) end
    end)
    local function try(getParent)
        local ok, parent = pcall(getParent)
        if not ok or typeof(parent) ~= "Instance" then return false end
        local set = pcall(function() gui.Parent = parent end)
        return set and gui.Parent == parent
    end
    if gethui and try(gethui) then return end
    if try(function() return CoreGui end) then return end
    try(function() return game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui", 5) end)
end

-- Безопасный вызов пользовательского колбэка: ошибка в нём не должна ронять UI
local function safeCall(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, err = pcall(fn, ...)
    if not ok then
        warn("[originLIB] Ошибка в колбэке: " .. tostring(err))
    end
end

-- ===== ВИЗУАЛЬНЫЕ ХЕЛПЕРЫ (v5.1 "Visual Overhaul") =====

-- Осветляет/затемняет цвет на amt (-1..1). Используется для hover-состояний.
local function shade(color, amt)
    amt = amt or 0.08
    return Color3.new(
        math.clamp(color.R + amt, 0, 1),
        math.clamp(color.G + amt, 0, 1),
        math.clamp(color.B + amt, 0, 1)
    )
end

-- Вешает единообразный hover-эффект (плавное осветление фона) на любой GuiObject.
-- getBaseColor — функция, возвращающая ТЕКУЩИЙ базовый цвет (а не застывший
-- снимок), чтобы hover корректно работал даже после смены темы в рантайме.
local function addHover(instance, getBaseColor, amt)
    instance.MouseEnter:Connect(function()
        tween(instance, {BackgroundColor3 = shade(getBaseColor(), amt or 0.07)}, 0.12)
    end)
    instance.MouseLeave:Connect(function()
        tween(instance, {BackgroundColor3 = getBaseColor()}, 0.12)
    end)
end

-- Rgb -> "#RRGGBB", для подписи выбранного цвета в ColorPicker.
local function toHex(color)
    return string.format("#%02X%02X%02X", color.R * 255, color.G * 255, color.B * 255)
end

-- Уровень графики игрока по шкале 1–10 (как ползунок в меню Roblox) или nil,
-- если прочитать не удалось. Если выбран режим "Automatic", берём фактический
-- Rendering.QualityLevel (1–21) и переводим в шкалу 1–10.
local function getGraphicsLevel()
    local ok, level = pcall(function()
        local saved = UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
        if saved and saved > 0 then
            return saved
        end
        local rendering = settings().Rendering.QualityLevel.Value
        if rendering and rendering > 0 then
            return math.clamp(math.floor((rendering + 1) / 2), 1, 10)
        end
        return nil
    end)
    if ok then return level end
    return nil
end

-- ==========================================
-- REALTIME GLASS BLUR
-- Единый на всю библиотеку Lighting.BlurEffect, создаётся лениво. Блюрит
-- весь экран позади интерфейса (у Roblox нет per-панельного backdrop-filter,
-- поэтому "стеклянный" эффект в реальном времени делается именно так —
-- этот способ работает на любом клиенте без внешних ассетов).
-- Работает как общий "рубильник": включён, пока настройка активна И открыто
-- хотя бы одно окно (см. originLIB:_adjustMouseCapture).
-- ==========================================
function originLIB:_applyBlurState()
    local shouldBlur = self._blurEnabled and self._openWindowCount > 0

    if shouldBlur and not self.BlurEffect then
        local blur = Instance.new("BlurEffect")
        blur.Name = "originLIB_GlassBlur"
        blur.Size = 0
        blur.Parent = Lighting
        self.BlurEffect = blur
    end

    if not self.BlurEffect then return end

    if shouldBlur then
        self.BlurEffect.Enabled = true
        tween(self.BlurEffect, {Size = self._blurSize}, 0.25)
    else
        local anim = tween(self.BlurEffect, {Size = 0}, 0.25)
        anim.Completed:Connect(function()
            if self.BlurEffect then
                self.BlurEffect.Enabled = false
            end
        end)
    end
end

-- Включить/выключить Realtime Glass Blur (вызывается тогглом в GUI Settings,
-- но доступен и напрямую, если нужно управлять им из своего кода).
function originLIB:SetBlurEnabled(state)
    self._blurEnabled = state and true or false
    self:_applyBlurState()
end

-- Изменить интенсивность блюра (0–24, как у стандартного Lighting.BlurEffect.Size).
function originLIB:SetBlurSize(size)
    self._blurSize = math.clamp(size, 0, 24)
    if self._blurEnabled and self.BlurEffect then
        tween(self.BlurEffect, {Size = self._blurSize}, 0.15)
    end
end

-- ==========================================
-- GLASS: общий DepthOfField для парта-стекла
-- Один эффект на всю библиотеку; считаем, сколько окон сейчас используют стекло.
-- Параметры — стандартный приём для блюра "за" околокамерным партом.
-- ==========================================
function originLIB:_acquireGlassDOF()
    self._glassUsers = self._glassUsers + 1
    if not self._glassDOF then
        local dof = Instance.new("DepthOfFieldEffect")
        dof.Name = "originLIB_GlassDOF"
        dof.FarIntensity = 0
        dof.FocusDistance = 0.05
        dof.InFocusRadius = 0.1
        dof.NearIntensity = 1
        dof.Parent = Lighting
        self._glassDOF = dof
    end
    self._glassDOF.Enabled = true
end

function originLIB:_releaseGlassDOF()
    self._glassUsers = math.max(0, self._glassUsers - 1)
    if self._glassUsers == 0 and self._glassDOF then
        self._glassDOF.Enabled = false
    end
end

-- ==========================================
-- 0. СИСТЕМА УВЕДОМЛЕНИЙ
-- Уведомления — общий, "глобальный" ресурс библиотеки, единый для всех окон.
-- ==========================================
function originLIB:InitNotifications()
    if self.NotificationHolder then return end

    local NotifGui = Instance.new("ScreenGui")
    NotifGui.Name = "originLIB_Notifications"
    NotifGui.ResetOnSpawn = false
    protectUI(NotifGui)

    local Holder = Instance.new("Frame")
    Holder.Size = UDim2.new(0, 300, 1, -20)
    Holder.Position = UDim2.new(1, -310, 0, 10)
    Holder.BackgroundTransparency = 1
    Holder.Parent = NotifGui

    local Layout = Instance.new("UIListLayout")
    Layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    Layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    Layout.Padding = UDim.new(0, 8)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = Holder

    self.NotificationHolder = Holder
    self.NotifGui = NotifGui
end

function originLIB:Notify(config)
    config = config or {}
    local title = config.Title or "Notification"
    local content = config.Content or ""
    local duration = config.Duration or 3
    local accentColor = config.Color or Color3.fromRGB(140, 100, 255)

    self:InitNotifications()

    local NotifCard = Instance.new("Frame")
    NotifCard.Size = UDim2.new(0, 0, 0, 65)
    NotifCard.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
    NotifCard.BorderSizePixel = 0
    NotifCard.ClipsDescendants = true
    NotifCard.Parent = self.NotificationHolder

    local CardCorner = Instance.new("UICorner")
    CardCorner.CornerRadius = UDim.new(0, 8)
    CardCorner.Parent = NotifCard

    local CardStroke = Instance.new("UIStroke")
    CardStroke.Color = Color3.fromRGB(45, 45, 60)
    CardStroke.Thickness = 1
    CardStroke.Parent = NotifCard

    -- Акцентная полоса слева — сразу видно "тип" уведомления по цвету,
    -- даже не читая текст.
    local AccentBar = Instance.new("Frame")
    AccentBar.Size = UDim2.new(0, 3, 1, -12)
    AccentBar.Position = UDim2.new(0, 0, 0, 6)
    AccentBar.BackgroundColor3 = accentColor
    AccentBar.BorderSizePixel = 0
    AccentBar.Parent = NotifCard

    local AccentBarCorner = Instance.new("UICorner")
    AccentBarCorner.CornerRadius = UDim.new(1, 0)
    AccentBarCorner.Parent = AccentBar

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, -28, 0, 22)
    TitleLabel.Position = UDim2.new(0, 16, 0, 6)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = title
    TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.TextSize = 13
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = NotifCard

    local ContentLabel = Instance.new("TextLabel")
    ContentLabel.Size = UDim2.new(1, -28, 0, 28)
    ContentLabel.Position = UDim2.new(0, 16, 0, 26)
    ContentLabel.BackgroundTransparency = 1
    ContentLabel.Text = content
    ContentLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
    ContentLabel.Font = Enum.Font.Gotham
    ContentLabel.TextSize = 11
    ContentLabel.TextWrapped = true
    ContentLabel.TextXAlignment = Enum.TextXAlignment.Left
    ContentLabel.TextYAlignment = Enum.TextYAlignment.Top
    ContentLabel.Parent = NotifCard

    local ProgressBar = Instance.new("Frame")
    ProgressBar.Size = UDim2.new(1, 0, 0, 2)
    ProgressBar.Position = UDim2.new(0, 0, 1, -2)
    ProgressBar.BackgroundColor3 = accentColor
    ProgressBar.BackgroundTransparency = 0.3
    ProgressBar.BorderSizePixel = 0
    ProgressBar.Parent = NotifCard

    tween(NotifCard, {Size = UDim2.new(1, 0, 0, 65)}, 0.25)
    tween(ProgressBar, {Size = UDim2.new(0, 0, 0, 3)}, duration)

    task.delay(duration, function()
        if not NotifCard or not NotifCard.Parent then return end
        local closeAnim = tween(NotifCard, {Size = UDim2.new(0, 0, 0, 65)}, 0.25)
        closeAnim.Completed:Connect(function()
            NotifCard:Destroy()
        end)
    end)
end

-- ==========================================
-- 1. INTRO
-- ==========================================
function originLIB:ShowIntro(text, duration)
    duration = duration or 2.5

    local SplashGui = Instance.new("ScreenGui")
    SplashGui.Name = "originLIB_Intro"
    SplashGui.ResetOnSpawn = false
    protectUI(SplashGui)

    local Card = Instance.new("Frame")
    Card.Size = UDim2.new(0, 280, 0, 65)
    Card.Position = UDim2.new(0.5, -140, 0.5, -32)
    Card.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    Card.BorderSizePixel = 0
    Card.ClipsDescendants = true
    Card.BackgroundTransparency = 1
    Card.Parent = SplashGui

    local CardCorner = Instance.new("UICorner")
    CardCorner.CornerRadius = UDim.new(0, 10)
    CardCorner.Parent = Card

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(140, 100, 255)
    Stroke.Thickness = 1.5
    Stroke.Transparency = 1
    Stroke.Parent = Card

    local MainText = Instance.new("TextLabel")
    MainText.Size = UDim2.new(1, 0, 0, 35)
    MainText.Position = UDim2.new(0, 0, 0, 5)
    MainText.BackgroundTransparency = 1
    MainText.Text = text or "originLIB"
    MainText.TextColor3 = Color3.fromRGB(255, 255, 255)
    MainText.TextSize = 16
    MainText.Font = Enum.Font.GothamBold
    MainText.TextTransparency = 1
    MainText.Parent = Card

    local PoweredText = Instance.new("TextLabel")
    PoweredText.Size = UDim2.new(1, 0, 0, 20)
    PoweredText.Position = UDim2.new(0, 0, 1, 5)
    PoweredText.BackgroundTransparency = 1
    PoweredText.Text = "Powered by originLIB"
    PoweredText.TextColor3 = Color3.fromRGB(140, 100, 255)
    PoweredText.TextSize = 11
    PoweredText.Font = Enum.Font.GothamMedium
    PoweredText.TextTransparency = 1
    PoweredText.Parent = Card

    tween(Card, {BackgroundTransparency = 0.05}, 0.3)
    tween(Stroke, {Transparency = 0}, 0.3)
    tween(MainText, {TextTransparency = 0}, 0.3)

    task.wait(0.2)
    tween(PoweredText, {Position = UDim2.new(0, 0, 0, 36), TextTransparency = 0}, 0.4)

    task.wait(duration)

    tween(PoweredText, {Position = UDim2.new(0, 0, 1, 5), TextTransparency = 1}, 0.3)
    task.wait(0.1)
    tween(Card, {BackgroundTransparency = 1}, 0.3)
    tween(Stroke, {Transparency = 1}, 0.3)
    local fadeOut = tween(MainText, {TextTransparency = 1}, 0.3)

    fadeOut.Completed:Connect(function()
        SplashGui:Destroy()
    end)
end

-- ==========================================
-- 2. ГЛОБАЛЬНЫЙ UNLOAD (совместим с v4.0)
-- ==========================================

-- Регистрирует "общескриптовую" функцию очистки, не привязанную к конкретному
-- окну (например, отключение RenderStepped, остановка циклов и т.д.)
function originLIB:OnUnload(taskFunc)
    if type(taskFunc) == "function" then
        table.insert(self.GlobalUnloadTasks, taskFunc)
    end
end

-- Полная выгрузка: сворачивает ВСЕ открытые окна + общескриптовые таски.
-- Поведение соответствует originLIB:Unload() из v4.0 (обратная совместимость).
function originLIB:Unload()
    -- Копия списка, т.к. Window:Unload() удаляет себя из originLIB.Windows
    local windowsSnapshot = table.clone(self.Windows)
    for _, window in ipairs(windowsSnapshot) do
        window:Unload()
    end

    for _, taskFunc in ipairs(self.GlobalUnloadTasks) do
        safeCall(taskFunc)
    end
    self.GlobalUnloadTasks = {}

    if self.NotifGui then
        self.NotifGui:Destroy()
        self.NotifGui = nil
        self.NotificationHolder = nil
    end

    -- Окна уже выгружены и сняли свои счётчики; на всякий случай гасим всё
    -- общее: возвращаем курсор, снимаем проверку RenderStepped, удаляем эффекты.
    self._openWindowCount = 0
    self:_applyCursorState()

    if self.BlurEffect then
        self.BlurEffect:Destroy()
        self.BlurEffect = nil
    end
    self._blurEnabled = false

    if self._glassDOF then
        self._glassDOF:Destroy()
        self._glassDOF = nil
    end
    self._glassUsers = 0
end

-- Явный алиас — то же самое, что originLIB:Unload(), но название однозначно
-- говорит о многооконном сценарии.
function originLIB:UnloadAll()
    self:Unload()
end

-- ==========================================
-- 3. СОЗДАНИЕ ОКНА
-- ==========================================
function originLIB:Window(config)
    local options = type(config) == "table" and config or { Title = tostring(config or "originLIB") }
    local window = setmetatable({}, WindowClass)

    -- Реестры конкретно этого окна (никакого шаринга между окнами)
    window.Toggles = {}
    window.UnloadTasks = {}
    window.Connections = {}
    window.Tabs = {}
    window.Dropdowns = {}          -- для автозакрытия открытых дропдаунов
    window.KeybindMap = {}         -- [Enum.KeyCode] = { callback, callback, ... }
    window.ListeningKeybind = nil  -- элемент, ожидающий нажатия клавиши (максимум один)
    window.DragState = nil         -- активный drag/slide прямо сейчас
    window.GlassEnabled = false    -- кнопка "Enable Blur" (стеклянный парт)
    window.GlassPart = nil
    window.ShadowEnabled = true    -- "Window Shadow": обычная тень под окном
    window.GlassDark = true        -- "Glass Darkness": тёмный оттенок стекла
    window.GlassOffsetY = 0        -- ручная подстройка по вертикали (px)
    window._glassActive = false

    originLIB._nextWindowId = originLIB._nextWindowId + 1
    window._id = originLIB._nextWindowId

    table.insert(originLIB.Windows, window)

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "originLIB_UI"
    ScreenGui.ResetOnSpawn = false
    -- Координаты GUI = координаты вьюпорта камеры (без верхнего инсета).
    -- Нужно, чтобы стеклянный парт точно ложился под окно.
    ScreenGui.IgnoreGuiInset = true
    -- В новых версиях Roblox инсет верхней панели задаётся ещё и ScreenInsets;
    -- свойства может не быть в старых клиентах — поэтому pcall.
    pcall(function() ScreenGui.ScreenInsets = Enum.ScreenInsets.None end)
    protectUI(ScreenGui)

    window.Theme = {
        Accent = Color3.fromRGB(140, 100, 255),
        Background = Color3.fromRGB(18, 18, 24),
        TopBar = Color3.fromRGB(25, 25, 34),
        Element = Color3.fromRGB(28, 28, 38)
    }
    window.ThemeElements = { Accent = {}, Background = {}, TopBar = {}, Element = {}, Corners = {} }

    local defaultSize = Vector2.new(520, 340)
    local currentSize = defaultSize

    -- Мягкая "тень" под окном (чистые GUI-объекты, без внешних asset id —
    -- рендерится одинаково на любом executor'е). Лежит НИЖЕ MainFrame по ZIndex.
    local ShadowFrame = Instance.new("Frame")
    ShadowFrame.Size = UDim2.new(0, currentSize.X + 16, 0, currentSize.Y + 16)
    ShadowFrame.Position = UDim2.new(0.5, -(currentSize.X + 16)/2, 0.5, -(currentSize.Y + 16)/2 + 4)
    ShadowFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    ShadowFrame.BackgroundTransparency = 0.45
    ShadowFrame.BorderSizePixel = 0
    ShadowFrame.ZIndex = 0
    ShadowFrame.Parent = ScreenGui

    local ShadowCorner = Instance.new("UICorner")
    ShadowCorner.CornerRadius = UDim.new(0, 14)
    ShadowCorner.Parent = ShadowFrame

    local ShadowGradient = Instance.new("UIGradient")
    ShadowGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.35),
        NumberSequenceKeypoint.new(0.5, 0.55),
        NumberSequenceKeypoint.new(1, 0.85),
    })
    ShadowGradient.Rotation = 90
    ShadowGradient.Parent = ShadowFrame

    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, currentSize.X, 0, currentSize.Y)
    MainFrame.Position = UDim2.new(0.5, -currentSize.X/2, 0.5, -currentSize.Y/2)
    MainFrame.BackgroundColor3 = window.Theme.Background
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true
    MainFrame.ZIndex = 1
    MainFrame.Parent = ScreenGui
    table.insert(window.ThemeElements.Background, MainFrame)

    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 10)
    MainCorner.Parent = MainFrame

    -- Тонкое акцентное свечение по контуру окна (полупрозрачная обводка).
    local GlowStroke = Instance.new("UIStroke")
    GlowStroke.Color = window.Theme.Accent
    GlowStroke.Thickness = 1
    GlowStroke.Transparency = 0.55
    GlowStroke.Parent = MainFrame
    table.insert(window.ThemeElements.Accent, GlowStroke)

    -- Тень всегда следует за размером/позицией MainFrame (drag, resize, minimize).
    --
    -- FIX (тень "съехала высоко"): раньше позиция тени бралась из
    -- MainFrame.AbsolutePosition, а в некоторых клиентах (инсет верхней панели,
    -- gethui/CoreGui) эта величина не совпадает с тем, где GUI реально рисуется,
    -- и тень уезжала на ~58 px вверх. Теперь тень зеркалит UDim2-свойства
    -- Position/Size самого окна: оба объекта лежат в одном ScreenGui, поэтому
    -- взаимное положение гарантированно верное при любом инсете.
    local function syncShadow()
        local p, s = MainFrame.Position, MainFrame.Size
        ShadowFrame.Size = UDim2.new(s.X.Scale, s.X.Offset + 16, s.Y.Scale, s.Y.Offset + 16)
        ShadowFrame.Position = UDim2.new(p.X.Scale, p.X.Offset - 8, p.Y.Scale, p.Y.Offset - 4)
    end
    MainFrame:GetPropertyChangedSignal("Size"):Connect(syncShadow)
    MainFrame:GetPropertyChangedSignal("Position"):Connect(syncShadow)
    syncShadow()

    -- FIX: тень — отдельный Frame, лежащий рядом с MainFrame в ScreenGui (а не
    -- внутри него), поэтому скрытие окна (CloseBtn или window:Toggle()) не
    -- скрывало её автоматически. Теперь видимость тени всегда зеркалит
    -- видимость MainFrame.
    --
    -- FEATURE: та же подписка следит, чтобы курсор мыши был виден и свободен,
    -- пока это окно открыто (см. originLIB:_adjustMouseCapture выше).
    window.ShadowFrame = ShadowFrame
    MainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
        window:_refreshGlass() -- заодно синхронизирует видимость тени
        originLIB:_adjustMouseCapture(MainFrame.Visible and 1 or -1)
    end)

    -- Окно создаётся уже открытым (MainFrame.Visible = true по умолчанию),
    -- поэтому сразу учитываем это в счётчике "открытых окон".
    originLIB:_adjustMouseCapture(1)

    -- Шапка
    local TopBar = Instance.new("Frame")
    TopBar.Size = UDim2.new(1, 0, 0, 35)
    TopBar.BackgroundColor3 = window.Theme.TopBar
    TopBar.BorderSizePixel = 0
    TopBar.Parent = MainFrame
    table.insert(window.ThemeElements.TopBar, TopBar)

    -- Лёгкий вертикальный градиент — добавляет шапке глубины вместо плоской заливки.
    local TopBarGradient = Instance.new("UIGradient")
    TopBarGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(210, 210, 210)),
    })
    TopBarGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.94),
        NumberSequenceKeypoint.new(1, 1),
    })
    TopBarGradient.Rotation = 90
    TopBarGradient.Parent = TopBar

    -- Тонкая линия-разделитель между шапкой и остальным окном.
    local TopBarLine = Instance.new("Frame")
    TopBarLine.Size = UDim2.new(1, 0, 0, 1)
    TopBarLine.Position = UDim2.new(0, 0, 1, -1)
    TopBarLine.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    TopBarLine.BackgroundTransparency = 0.7
    TopBarLine.BorderSizePixel = 0
    TopBarLine.Parent = TopBar

    -- Маленькая акцентная точка перед заголовком — простой, но узнаваемый штрих.
    local TitleDot = Instance.new("Frame")
    TitleDot.Size = UDim2.new(0, 6, 0, 6)
    TitleDot.Position = UDim2.new(0, 12, 0.5, -3)
    TitleDot.BackgroundColor3 = window.Theme.Accent
    TitleDot.BorderSizePixel = 0
    TitleDot.Parent = TopBar
    table.insert(window.ThemeElements.Accent, TitleDot)

    local TitleDotCorner = Instance.new("UICorner")
    TitleDotCorner.CornerRadius = UDim.new(1, 0)
    TitleDotCorner.Parent = TitleDot

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(0.6, 0, 1, 0)
    Title.Position = UDim2.new(0, 26, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = options.Title or "originLIB"
    Title.TextColor3 = Color3.fromRGB(240, 240, 240)
    Title.TextSize = 14
    Title.Font = Enum.Font.GothamBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = TopBar

    local Controls = Instance.new("Frame")
    Controls.Size = UDim2.new(0, 90, 1, 0)
    Controls.Position = UDim2.new(1, -90, 0, 0)
    Controls.BackgroundTransparency = 1
    Controls.Parent = TopBar

    -- Круглые кнопки с мягкой подсветкой фона при наведении вместо "голого" текста.
    local function makeTopBtn(txt, pos, hoverColor)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 24, 0, 24)
        btn.Position = UDim2.new(0, pos, 0.5, -12)
        btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        btn.BackgroundTransparency = 1
        btn.Text = txt
        btn.TextColor3 = Color3.fromRGB(190, 190, 190)
        btn.TextSize = 14
        btn.Font = Enum.Font.GothamBold
        btn.AutoButtonColor = false
        btn.Parent = Controls

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(1, 0)
        btnCorner.Parent = btn

        btn.MouseEnter:Connect(function()
            tween(btn, {BackgroundTransparency = 0.85}, 0.12)
            if hoverColor then tween(btn, {TextColor3 = hoverColor}, 0.12) end
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, {BackgroundTransparency = 1}, 0.12)
            if hoverColor then tween(btn, {TextColor3 = Color3.fromRGB(190, 190, 190)}, 0.12) end
        end)

        return btn
    end

    -- Используем только ASCII-символы: шрифт Gotham, который Roblox грузит
    -- по умолчанию, не содержит глифов для многих Unicode-символов (✕, ‹, ›,
    -- – и т.д.) — вместо них рендерится "квадрат-заглушка" (tofu).
    local ToggleTabsBtn = makeTopBtn("<", 6)
    local MinimizeBtn   = makeTopBtn("-", 33)
    local CloseBtn      = makeTopBtn("X", 60, Color3.fromRGB(255, 90, 90))

    -- Боковая панель вкладок
    local TabBar = Instance.new("Frame")
    TabBar.Size = UDim2.new(0, 130, 1, -35)
    TabBar.Position = UDim2.new(0, 0, 0, 35)
    TabBar.BackgroundColor3 = window.Theme.TopBar
    TabBar.BorderSizePixel = 0
    TabBar.ClipsDescendants = true
    TabBar.Parent = MainFrame
    table.insert(window.ThemeElements.TopBar, TabBar)

    local TabScroll = Instance.new("ScrollingFrame")
    TabScroll.Size = UDim2.new(1, 0, 1, -25)
    TabScroll.BackgroundTransparency = 1
    TabScroll.ScrollBarThickness = 0
    TabScroll.Parent = TabBar

    local TabLayout = Instance.new("UIListLayout")
    TabLayout.Padding = UDim.new(0, 4)
    TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabLayout.Parent = TabScroll

    local Footer = Instance.new("TextLabel")
    Footer.Size = UDim2.new(1, 0, 0, 20)
    Footer.Position = UDim2.new(0, 0, 1, -20)
    Footer.BackgroundTransparency = 1
    Footer.Text = "originLIB v" .. originLIB.Version
    Footer.TextColor3 = Color3.fromRGB(100, 100, 130)
    Footer.TextSize = 10
    Footer.Font = Enum.Font.GothamMedium
    Footer.Parent = TabBar

    -- Контейнер страниц
    local PagesFolder = Instance.new("Frame")
    PagesFolder.Size = UDim2.new(1, -140, 1, -45)
    PagesFolder.Position = UDim2.new(0, 135, 0, 40)
    PagesFolder.BackgroundTransparency = 1
    PagesFolder.ClipsDescendants = true
    PagesFolder.Parent = MainFrame

    -- Уголок изменения размера
    local ResizeHandle = Instance.new("ImageButton")
    ResizeHandle.Size = UDim2.new(0, 12, 0, 12)
    ResizeHandle.Position = UDim2.new(1, -12, 1, -12)
    ResizeHandle.BackgroundTransparency = 1
    ResizeHandle.Image = "rbxassetid://3926307971"
    ResizeHandle.ImageRectOffset = Vector2.new(284, 364)
    ResizeHandle.ImageRectSize = Vector2.new(36, 36)
    ResizeHandle.ImageColor3 = Color3.fromRGB(120, 120, 150)
    ResizeHandle.Visible = false
    ResizeHandle.Parent = MainFrame

    local allowResizeSetting = false
    local isMinimized = false

    -- ===== Централизованный ввод (PERF + FIX) =====
    -- Вместо того чтобы каждый Slider/ColorPicker/Keybind вешал свои собственные
    -- постоянные подключения к UserInputService (утечка), окно держит РОВНО
    -- три подключения на весь свой жизненный цикл и диспатчит события сама.
    -- Любой элемент, которому нужно "потаскать мышью", просто кладёт в
    -- window.DragState таблицу вида {Update = function(input) ... end}
    -- в момент начала перетаскивания (через свой ЛОКАЛЬНЫЙ InputBegan —
    -- он самоочищается вместе с инстансом и утечки не создаёт).

    local function track(conn)
        table.insert(window.Connections, conn)
        return conn
    end

    track(UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and window.DragState then
            window.DragState.Update(input)
        end
    end))

    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local state = window.DragState
            window.DragState = nil
            if state and state.Release then safeCall(state.Release) end
        end
    end))

    track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

        -- Режим захвата новой клавиши для Keybind-элемента
        if window.ListeningKeybind then
            if input.KeyCode == Enum.KeyCode.Escape then
                window.ListeningKeybind.Cancel()
            else
                window.ListeningKeybind.Bind(input.KeyCode)
            end
            window.ListeningKeybind = nil
            return
        end

        if gameProcessed then return end

        local bucket = window.KeybindMap[input.KeyCode]
        if bucket then
            for _, callback in ipairs(bucket) do
                safeCall(callback, input.KeyCode)
            end
        end
    end))

    -- Dragging окна за шапку
    local dragStartPos, dragStartFramePos
    track(TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragStartPos = input.Position
            dragStartFramePos = MainFrame.Position
            window.DragState = {
                Update = function(inp)
                    local delta = inp.Position - dragStartPos
                    MainFrame.Position = UDim2.new(
                        dragStartFramePos.X.Scale, dragStartFramePos.X.Offset + delta.X,
                        dragStartFramePos.Y.Scale, dragStartFramePos.Y.Offset + delta.Y
                    )
                end,
                Release = function() window:KeepOnScreen(true) end,
            }
        end
    end))

    -- Resizing за уголок
    track(ResizeHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not isMinimized then
            local resizeStart = input.Position
            local startSize = MainFrame.AbsoluteSize
            window.DragState = {
                Update = function(inp)
                    local delta = inp.Position - resizeStart
                    local newX = math.max(400, startSize.X + delta.X)
                    local newY = math.max(250, startSize.Y + delta.Y)
                    currentSize = Vector2.new(newX, newY)
                    MainFrame.Size = UDim2.new(0, currentSize.X, 0, currentSize.Y)
                end,
                Release = function() window:KeepOnScreen(true) end,
            }
        end
    end))

    MinimizeBtn.MouseButton1Click:Connect(function()
        isMinimized = not isMinimized
        if isMinimized then
            ResizeHandle.Visible = false
            tween(MainFrame, {Size = UDim2.new(0, currentSize.X, 0, 35)})
        else
            if allowResizeSetting then ResizeHandle.Visible = true end
            tween(MainFrame, {Size = UDim2.new(0, currentSize.X, 0, currentSize.Y)})
            task.delay(0.25, function() window:KeepOnScreen(true) end)
        end
    end)

    local tabsHidden = false
    ToggleTabsBtn.MouseButton1Click:Connect(function()
        tabsHidden = not tabsHidden
        if tabsHidden then
            ToggleTabsBtn.Text = ">"
            tween(TabBar, {Position = UDim2.new(0, -130, 0, 35)})
            tween(PagesFolder, {Position = UDim2.new(0, 10, 0, 40), Size = UDim2.new(1, -20, 1, -45)})
        else
            ToggleTabsBtn.Text = "<"
            tween(TabBar, {Position = UDim2.new(0, 0, 0, 35)})
            tween(PagesFolder, {Position = UDim2.new(0, 135, 0, 40), Size = UDim2.new(1, -140, 1, -45)})
        end
    end)

    CloseBtn.MouseButton1Click:Connect(function()
        MainFrame.Visible = false
    end)

    function window:Toggle()
        MainFrame.Visible = not MainFrame.Visible
        if MainFrame.Visible then window:KeepOnScreen(false) end
    end

    window.ScreenGui = ScreenGui
    window.MainFrame = MainFrame
    ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        window:KeepOnScreen(false)
    end)
    window.TabScroll = TabScroll
    window.PagesFolder = PagesFolder
    window.ResizeHandle = ResizeHandle
    window.SetAllowResize = function(val)
        allowResizeSetting = val
        if not isMinimized then ResizeHandle.Visible = val end
    end

    if not options.DisableSettings and not options.disablesettings then
        window:BuildSettingsTab()
    end

    return window
end

function WindowClass:UpdateThemeColor(category, color)
    self.Theme[category] = color
    if category == "Background" and self.GlassPart then
        self.GlassPart.Color = color
    end
    if self.ThemeElements[category] then
        for _, obj in ipairs(self.ThemeElements[category]) do
            if obj:IsA("UIStroke") then
                tween(obj, {Color = color})
            elseif obj:IsA("TextLabel") or obj:IsA("TextButton") then
                if category == "Accent" and obj:GetAttribute("IsActiveTab") then
                    tween(obj, {BackgroundColor3 = color})
                end
            else
                tween(obj, {BackgroundColor3 = color})
            end
        end
    end
end


-- ==========================================
-- UIBLUR: размытие прямо под окном
-- Новый объект Roblox. Лежит внутри окна, блюрит всё, что нарисовано позади
-- него, работает поверх других меню и не зависит от камеры, поэтому нет
-- бликов от солнца, отставания при движении и калибровки. Если в клиенте
-- класса UIBlur ещё нет, остаётся прежнее стекло из парта.
-- ==========================================
local UIBLUR_SUPPORTED = (function()
    local ok, obj = pcall(Instance.new, "UIBlur")
    if ok and obj then
        pcall(function() obj:Destroy() end)
        return true
    end
    return false
end)()
local GLASS_STRENGTHS = { "Light", "Medium", "Heavy" }
local GLASS_MODES = { "UIBlur", "Glass part" }
local function glassModeKey(name)
    local key = tostring(name or ""):lower()
    if key:find("part", 1, true) then return "part" end
    if key:find("backdrop", 1, true) then return "backdrop" end
    return "uiblur"
end

-- Strength это перечисление. Точное имя enum проверить негде, поэтому ищем
-- его по слову Blur среди enum клиента и берём пункт Light, Medium или Heavy.
local function blurStrengthItem(name)
    local found
    pcall(function()
        for _, enum in ipairs(Enum:GetEnums()) do
            if tostring(enum):find("Blur") then
                for _, item in ipairs(enum:GetEnumItems()) do
                    if item.Name == name then found = item return end
                end
            end
        end
    end)
    return found or name
end

-- ==========================================
-- GLASS: стеклянный парт под окном ("Enable Blur")
-- Включённый режим:
--  * фон окна (MainFrame, шапка, панель вкладок) становится прозрачным на 50%;
--  * создаётся Part (Material=Glass, Transparency=0.3, без коллизии) ровно по
--    размеру окна: каждый кадр его углы проецируются через камеру на область
--    окна на экране, поэтому он двигается и масштабируется вместе с окном
--    (перетаскивание, ресайз, сворачивание) и следует за камерой;
--  * на время работы включается общий DepthOfField (см. _acquireGlassDOF).
-- Парт лежит в Workspace.CurrentCamera — вне игрового мира, его не видят
-- рейкасты игры, он не сталкивается и не триггерит Touched.
-- ==========================================
function WindowClass:_updateGlass()
    local part = self.GlassPart
    local cam = Workspace.CurrentCamera
    if not part or not cam or not self.MainFrame then return end

    if part.Parent ~= cam then
        part.Parent = cam -- камеру могли пересоздать
    end

    -- FIX (стекло "съехало вверх"): раньше брали MainFrame.AbsolutePosition,
    -- а она в этом клиенте не совпадает с реальным положением GUI на экране
    -- (тот же сдвиг, что был у тени). Теперь положение считается из UDim2
    -- Position/Size самого окна и из области ScreenGui — это ровно те значения,
    -- по которым окно рисуется:
    --   экранная точка = начало ScreenGui + Scale * размер ScreenGui + Offset.
    -- Если ScreenGui не отдал размер, берём весь вьюпорт камеры.
    local guiPos = { X = 0, Y = 0 }
    local guiSize = cam.ViewportSize
    local gui = self.ScreenGui
    if gui then
        local gs, gp = gui.AbsoluteSize, gui.AbsolutePosition
        if gs.X > 0 and gs.Y > 0 then
            guiSize, guiPos = gs, gp
        end
    end

    local p, s = self.MainFrame.Position, self.MainFrame.Size
    local posX = guiPos.X + p.X.Scale * guiSize.X + p.X.Offset
    -- GlassOffsetY — ручная подстройка (слайдер "Glass Y Offset"), запасной вариант.
    local posY = guiPos.Y + p.Y.Scale * guiSize.Y + p.Y.Offset + self.GlassOffsetY
    local sizeX = s.X.Scale * guiSize.X + s.X.Offset
    local sizeY = s.Y.Scale * guiSize.Y + s.Y.Offset

    local function pointAt(x, y)
        local ray = cam:ViewportPointToRay(x, y, 0)
        return ray.Origin + ray.Direction * GLASS_DISTANCE
    end

    local topLeft = pointAt(posX, posY)
    local topRight = pointAt(posX + sizeX, posY)
    local bottomLeft = pointAt(posX, posY + sizeY)

    local center = (topRight + bottomLeft) / 2
    local width = math.max((topRight - topLeft).Magnitude, 0.001)
    local height = math.max((bottomLeft - topLeft).Magnitude, 0.001)

    part.Size = Vector3.new(width, height, 0.001)
    part.CFrame = CFrame.lookAt(center, center + cam.CFrame.LookVector)
end

function WindowClass:_setGlassActive(active)
    active = active and true or false
    if active == self._glassActive then return end
    self._glassActive = active

    local bindName = "originLIB_Glass_" .. tostring(self._id)

    if active and UIBLUR_SUPPORTED and self.GlassMode ~= "part" then
        local blur = Instance.new("UIBlur")
        blur.Name = "originLIB_UIBlur"
        pcall(function() blur.Enabled = true end)
        self.UIBlur = blur
        self:_applyBlurLook()
        blur.Parent = self.MainFrame
        pcall(function() print("[originLIB] UIBlur in " .. blur:GetFullName()) end)
    elseif active then
        local part = Instance.new("Part")
        part.Name = "originLIB_Glass"
        part.Material = Enum.Material.Glass
        part.Color = self.Theme.Background
        part.Transparency = self.GlassDark and GLASS_PART_TRANSPARENCY or GLASS_CLEAR_TRANSPARENCY
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.CastShadow = false
        part.Locked = true
        part.Size = Vector3.new(1, 1, 0.001)
        part.Parent = Workspace.CurrentCamera
        self.GlassPart = part

        originLIB:_acquireGlassDOF()

        -- После скрипта камеры, чтобы парт не отставал на кадр.
        RunService:BindToRenderStep(bindName, Enum.RenderPriority.Camera.Value + 1, function()
            self:_updateGlass()
        end)
        self:_updateGlass()
    elseif self.UIBlur then
        self.UIBlur:Destroy()
        self.UIBlur = nil
    else
        RunService:UnbindFromRenderStep(bindName)
        if self.GlassPart then
            self.GlassPart:Destroy()
            self.GlassPart = nil
        end
        originLIB:_releaseGlassDOF()
    end
end

-- Парт нужен, только пока включён режим И окно видимо.
function WindowClass:_refreshGlass()
    local visible = self.MainFrame and self.MainFrame.Visible
    self:_setGlassActive(self.GlassEnabled and visible)
    -- Тень видна, пока окно открыто и включён тоггл "Window Shadow".
    -- (Под полупрозрачным стеклом она просвечивает — при желании выключите её.)
    if self.ShadowFrame then
        self.ShadowFrame.Visible = (visible and self.ShadowEnabled) and true or false
    end
end

-- Обычная тень под окном (тоггл "Window Shadow" в GUI Settings).
function WindowClass:SetShadowEnabled(state)
    self.ShadowEnabled = state and true or false
    self:_refreshGlass()
end

-- "Тьма": тёмный оттенок стекла. Выключено — стекло почти прозрачное (парт
-- остаётся, поэтому размытие сохраняется, но фон не затемняется).
function WindowClass:SetGlassDark(state)
    self.GlassDark = state and true or false
    self:_applyBlurLook()
    if self.GlassPart then
        tween(self.GlassPart, {
            Transparency = self.GlassDark and GLASS_PART_TRANSPARENCY or GLASS_CLEAR_TRANSPARENCY
        }, 0.2)
    end
end

-- Ручная подстройка по вертикали на случай, если автокомпенсация не совпала
-- с вашим клиентом (положительное значение сдвигает стекло вниз).
function WindowClass:SetGlassOffsetY(px)
    self.GlassOffsetY = tonumber(px) or 0
end

-- Вид UIBlur: сила (Light, Medium, Heavy) и оттенок ("Glass Darkness").
function WindowClass:_applyBlurLook()
    local blur = self.UIBlur
    if not blur then return end
    pcall(function() blur.Strength = blurStrengthItem(self.GlassStrength or "Heavy") end)
    pcall(function()
        blur.Color = self.GlassDark and Color3.fromRGB(150, 150, 160) or Color3.fromRGB(255, 255, 255)
    end)
    pcall(function() blur.Transparency = 0 end)
end

function WindowClass:SetGlassStrength(name)
    name = tostring(name or "Heavy")
    local ok = false
    for _, item in ipairs(GLASS_STRENGTHS) do
        if item:lower() == name:lower() then name = item ok = true end
    end
    self.GlassStrength = ok and name or "Heavy"
    self:_applyBlurLook()
end

function WindowClass:GetGlassStrength()
    return self.GlassStrength or "Heavy"
end

-- Тип блюра: UIBlur на окне, UIBlur на отдельной подложке или стекло из парта.
function WindowClass:SetGlassMode(name)
    local mode = glassModeKey(name)
    if mode == "backdrop" and not false then mode = "uiblur" end
    if not UIBLUR_SUPPORTED then mode = "part" end
    if mode == self.GlassMode then return end
    self.GlassMode = mode
    if self._glassActive then
        self:_setGlassActive(false)
        self:_refreshGlass()
    end
end

function WindowClass:GetGlassMode()
    if self.GlassMode == "part" then return "Glass part" end
    if self.GlassMode == "backdrop" then return "UIBlur backdrop" end
    return "UIBlur"
end

function WindowClass:SetGlassEnabled(state)
    self.GlassEnabled = state and true or false

    local transparency = self.GlassEnabled and GLASS_WINDOW_TRANSPARENCY or 0
    for _, obj in ipairs(self.ThemeElements.Background) do
        tween(obj, {BackgroundTransparency = transparency})
    end
    for _, obj in ipairs(self.ThemeElements.TopBar) do
        tween(obj, {BackgroundTransparency = transparency})
    end

    self:_refreshGlass()
end

-- ==========================================
-- 4. UNLOAD ОКНА & GUI SETTINGS
-- ==========================================

-- Регистрирует функцию очистки, которая выполнится, когда закроется ИМЕННО
-- это окно (в отличие от originLIB:OnUnload, которая общая для всего скрипта).
function WindowClass:OnUnload(taskFunc)
    if type(taskFunc) == "function" then
        table.insert(self.UnloadTasks, taskFunc)
    end
end

-- Выгружает только это окно: выключает его тогглы, выполняет его собственные
-- OnUnload-таски, отключает все подключения UserInputService и уничтожает GUI.
-- Остальные открытые окна (если это многооконный скрипт) не затрагиваются.
function WindowClass:Unload()
    for _, toggleData in ipairs(self.Toggles) do
        if toggleData.IsOn() then
            toggleData.SetState(false)
        end
    end

    for _, taskFunc in ipairs(self.UnloadTasks) do
        safeCall(taskFunc)
    end

    for _, conn in ipairs(self.Connections) do
        if conn.Connected then
            conn:Disconnect()
        end
    end

    -- Destroy() не эмитит сигнал изменения Visible, поэтому если окно
    -- выгружается в открытом состоянии, счётчик "открытых окон" нужно
    -- уменьшить явно — иначе курсор мыши может остаться разлоченным навсегда.
    if self.MainFrame and self.MainFrame.Visible then
        originLIB:_adjustMouseCapture(-1)
    end

    -- Снимаем парт-стекло, привязку к RenderStep и счётчик DepthOfField.
    self:_setGlassActive(false)

    if self.ScreenGui then
        self.ScreenGui:Destroy()
    end

    for i, w in ipairs(originLIB.Windows) do
        if w == self then
            table.remove(originLIB.Windows, i)
            break
        end
    end
end

function WindowClass:BuildSettingsTab()
    local settingsTab = self:Tab("GUI Settings", 9999)

    settingsTab:Keybind("Menu Toggle Key", Enum.KeyCode.RightControl, function()
        self:Toggle()
    end)

    settingsTab:Toggle("Allow Window Resize", false, function(state)
        self.SetAllowResize(state)
    end)

    settingsTab:ColorPicker("Accent Color", self.Theme.Accent, function(col)
        self:UpdateThemeColor("Accent", col)
    end)

    settingsTab:ColorPicker("Background Color", self.Theme.Background, function(col)
        self:UpdateThemeColor("Background", col)
    end)

    settingsTab:ColorPicker("TopBar Color", self.Theme.TopBar, function(col)
        self:UpdateThemeColor("TopBar", col)
    end)

    settingsTab:ColorPicker("Element Background", self.Theme.Element, function(col)
        self:UpdateThemeColor("Element", col)
    end)

    settingsTab:Slider("Corner Radius", 0, 12, 6, function(val)
        self._radius = val
        for _, corner in ipairs(self.ThemeElements.Corners) do
            corner.CornerRadius = UDim.new(0, val)
        end
    end)

    settingsTab:Section("UI lib")

    settingsTab:Dropdown("UI lib", UI_LIB_NAMES, originLIB:GetUILib() or LIB_NAME, function(selected)
        local saved = originLIB:SetUILib(selected)
        if not saved then
            originLIB:Notify({
                Title = "UI lib",
                Content = "Could not save the choice. Your executor has no writefile.",
                Duration = 5,
            })
        elseif selected ~= LIB_NAME then
            originLIB:Notify({ Title = "UI lib", Content = RESTART_MESSAGE .. " (saved: " .. tostring(originLIB:GetUILib()) .. ")", Duration = 5 })
        end
    end)

    settingsTab:Section("Style")

    -- Стиль общий для всех окон: из конфига его берёт первое окно, следующие
    -- окна применяют уже выбранный.
    if not originLIB._styleInit then
        originLIB._styleInit = true
        local wanted = cfgGetKey("style")
        if wanted and originLIB.Styles[wanted] then
            originLIB._styleName = wanted
        elseif wanted then
            warn("[origin lib] style \"" .. tostring(wanted) .. "\" was not found, using " .. originLIB._styleName)
        end
    end
    if originLIB._styleName ~= "Original" then self:ApplyStyle(originLIB._styleName) end

    settingsTab:Dropdown("Style", originLIB:GetStyles(), originLIB._styleName, function(selected)
        originLIB:SetStyle(selected)
        cfgSetKey("style", selected)
    end)

    settingsTab:Section("Window position")

    local savedKeep = cfgBool(cfgGetKey("keeponscreen"), true)
    local savedX, savedY, savedW, savedH = parseZone(cfgGetKey("safezone"))
    self:SetKeepOnScreen(savedKeep)
    if savedX then self:SetSafeZone(savedX, savedY, savedW, savedH, true) end

    settingsTab:Toggle("Keep Window On Screen", savedKeep, function(state)
        self:SetKeepOnScreen(state)
        cfgSetKey("keeponscreen", tostring(state))
    end)

    local zoneInfo = settingsTab:Label("")
    local function refreshZoneInfo()
        local x, y, w, h = self:GetSafeZone()
        zoneInfo.Text = string.format("Safe zone: left %d%%, top %d%%, size %d%% x %d%%", x, y, w, h)
    end
    refreshZoneInfo()
    self._onZoneChanged = function(x, y, w, h)
        refreshZoneInfo()
        cfgSetKey("safezone", table.concat({ x, y, w, h }, ","))
    end

    settingsTab:Toggle("Show Safe Zone Grid", false, function(state)
        self:ShowSafeZone(state)
    end)

    local function zoneButton(label, action)
        settingsTab:Button(label, function()
            action()
            self:FlashSafeZone(2.5)
        end)
    end
    zoneButton("Move Zone Up", function() self:MoveSafeZone(0, -1) end)
    zoneButton("Move Zone Down", function() self:MoveSafeZone(0, 1) end)
    zoneButton("Move Zone Left", function() self:MoveSafeZone(-1, 0) end)
    zoneButton("Move Zone Right", function() self:MoveSafeZone(1, 0) end)
    zoneButton("Make Zone Bigger", function() self:ResizeSafeZone(1, 1) end)
    zoneButton("Make Zone Smaller", function() self:ResizeSafeZone(-1, -1) end)
    zoneButton("Reset Zone", function() self:ResetSafeZone() end)

    settingsTab:Section("Streamer")

    -- Режим стримера общий для всех окон: значение из конфига берёт только
    -- первое окно, следующие окна показывают то, что уже включено.
    if not originLIB._streamerInit then
        originLIB._streamerInit = true
        local savedName = cfgGetKey("streamername")
        if savedName then originLIB:SetStreamerName(savedName) end
        originLIB:SetStreamerMode(cfgBool(cfgGetKey("streamermode"), false))
    end
    local savedStreamer = originLIB._streamer

    settingsTab:Toggle("Streamer Mode", savedStreamer, function(state)
        originLIB:SetStreamerMode(state)
        cfgSetKey("streamermode", tostring(state))
    end)

    local nameBox = settingsTab:TextBox("Hidden Name", "Streamer", function(name)
        originLIB:SetStreamerName(name)
        cfgSetKey("streamername", originLIB:GetStreamerName())
    end)
    if nameBox and nameBox.Text ~= nil then nameBox.Text = originLIB:GetStreamerName() end

    settingsTab:Section("Курсор")

    -- Освобождает курсор, пока открыто окно. Если курсор уже свободен — ничего
    -- не делает (не закрывает и не открывает заново); если игра залочила его
    -- (шифтлок, первое лицо) — разлочивает и вернёт как было при закрытии окна.
    settingsTab:Toggle("Auto Unlock Cursor", true, function(state)
        originLIB:SetCursorUnlock(state)
    end)

    settingsTab:Section("Эффекты")

    if not UIBLUR_SUPPORTED then
        -- Предупреждение о качестве графики: Enable Blur (стекло) зависит от
        -- DepthOfField, который работает только на высоком качестве графики.
        -- Обновляется на лету, если игрок меняет графику, пока окно открыто.
        local graphicsNotice = settingsTab:Notice("", Color3.fromRGB(150, 150, 170))
        self.GraphicsNotice = graphicsNotice

        local function refreshGraphicsNotice()
            local level = getGraphicsLevel()
            if level == nil then
                graphicsNotice.Set("Graphics quality: unknown (could not read your graphic settings)",
                    Color3.fromRGB(150, 150, 170))
            elseif level >= 8 then
                graphicsNotice.Set("Warning: your graphic settings set more than 8 it's okay",
                    Color3.fromRGB(110, 210, 140))
            else
                graphicsNotice.Set("Warning your graphic settings is lower than 8, background blur won't work. use fullscreen blur",
                    Color3.fromRGB(255, 190, 80))
            end
        end
        refreshGraphicsNotice()

        pcall(function()
            local userGameSettings = UserSettings():GetService("UserGameSettings")
            table.insert(self.Connections,
                userGameSettings:GetPropertyChangedSignal("SavedQualityLevel"):Connect(refreshGraphicsNotice))
            table.insert(self.Connections,
                settings().Rendering:GetPropertyChangedSignal("QualityLevel"):Connect(refreshGraphicsNotice))
        end)
    end

    -- Стеклянный режим: фон окна на 50% прозрачный + Part-стекло (30%) ровно
    -- под размер окна, следует за окном на экране, без коллизии.
    settingsTab:Toggle("Enable Blur", false, function(state)
        self:SetGlassEnabled(state)
    end)

    -- Обычная тень под окном.
    settingsTab:Toggle("Window Shadow", true, function(state)
        self:SetShadowEnabled(state)
    end)

    -- Тьма: тёмный оттенок стекла (прозрачность 0.3). Выключить — останется
    -- почти прозрачное стекло с размытием.
    settingsTab:Toggle("Glass Darkness", true, function(state)
        self:SetGlassDark(state)
    end)

    if UIBLUR_SUPPORTED then
        -- UIBlur лежит на самом окне, калибровка не нужна.
        settingsTab:Dropdown("Blur Strength", GLASS_STRENGTHS, "Heavy", function(value)
            self:SetGlassStrength(value)
        end)
        settingsTab:Dropdown("Blur Type", GLASS_MODES, "UIBlur", function(value)
            self:SetGlassMode(value)
        end)
        settingsTab:Slider("Glass Y Offset (Glass part only)", -120, 120, 0, function(val)
            self:SetGlassOffsetY(val)
        end)
    else
        -- Запасной вариант, если стекло всё же не совпало с окном по вертикали.
        settingsTab:Slider("Glass Y Offset", -120, 120, 0, function(val)
            self:SetGlassOffsetY(val)
        end)

        -- Подсказка про баги и подстройку стекла под размер экрана.
        settingsTab:Notice(
            "[!] NOTICE :: every patch ships with fresh bugs (it's not a bug, it's a feature, jk). "
            .. "your monitor might be bigger than mine, so if the blur glass drifts UP or DOWN, "
            .. "just tweak Glass Y Offset until it snaps onto the window. gg ez.",
            Color3.fromRGB(120, 170, 255)
        )
    end

    -- Размытие всего экрана позади интерфейса (единый Lighting.BlurEffect на
    -- всю библиотеку, см. originLIB:_applyBlurState). Общее для всех окон.
    settingsTab:Toggle("Fullscreen Blur", false, function(state)
        originLIB:SetBlurEnabled(state)
    end)

    settingsTab:Slider("Fullscreen Blur Intensity", 0, 24, 12, function(val)
        originLIB:SetBlurSize(val)
    end)

    -- Кнопка выгружает ВЕСЬ скрипт целиком (все окна + глобальные таски),
    -- как и в v4.0 — для точечной выгрузки одного окна используйте window:Unload().
    settingsTab:Button("Unload Script", function()
        originLIB:Unload()
    end)
end

-- ==========================================
-- 5. ВКЛАДКИ (TABS)
-- ==========================================
function WindowClass:Tab(name, layoutOrder)
    local selfTab = setmetatable({}, TabClass)
    selfTab.Window = self

    local TabBtn = Instance.new("TextButton")
    TabBtn.Size = UDim2.new(1, -10, 0, 30)
    TabBtn.Position = UDim2.new(0, 5, 0, 0)
    TabBtn.BackgroundColor3 = self.Theme.Element
    TabBtn.Text = ""
    TabBtn.AutoButtonColor = false
    TabBtn.ClipsDescendants = true
    TabBtn.LayoutOrder = layoutOrder or #self.Tabs
    TabBtn.Parent = self.TabScroll
    table.insert(self.ThemeElements.Element, TabBtn)

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = TabBtn
    table.insert(self.ThemeElements.Corners, BtnCorner)
    if self._radius then BtnCorner.CornerRadius = UDim.new(0, self._radius) end

    -- Акцентная полоска слева, показывающая активную вкладку (вместо только
    -- смены фона) — плавно "выезжает" при активации, задвигается при уходе.
    local Indicator = Instance.new("Frame")
    Indicator.Size = UDim2.new(0, 0, 1, -10)
    Indicator.Position = UDim2.new(0, 0, 0, 5)
    Indicator.BackgroundColor3 = self.Theme.Accent
    Indicator.BorderSizePixel = 0
    Indicator.Parent = TabBtn
    table.insert(self.ThemeElements.Accent, Indicator)

    local IndicatorCorner = Instance.new("UICorner")
    IndicatorCorner.CornerRadius = UDim.new(1, 0)
    IndicatorCorner.Parent = Indicator

    local TabLabel = Instance.new("TextLabel")
    TabLabel.Size = UDim2.new(1, -18, 1, 0)
    TabLabel.Position = UDim2.new(0, 14, 0, 0)
    TabLabel.BackgroundTransparency = 1
    TabLabel.Text = name
    TabLabel.TextColor3 = Color3.fromRGB(160, 160, 180)
    TabLabel.Font = Enum.Font.Gotham
    TabLabel.TextSize = 12
    TabLabel.TextXAlignment = Enum.TextXAlignment.Left
    TabLabel.Parent = TabBtn

    addHover(TabBtn, function()
        return TabBtn:GetAttribute("IsActiveTab") and shade(self.Theme.Element, 0.06) or self.Theme.Element
    end, 0.05)

    local Page = Instance.new("ScrollingFrame")
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.Visible = false
    Page.ScrollBarThickness = 3
    Page.ScrollBarImageColor3 = self.Theme.Accent
    Page.ClipsDescendants = true
    Page.Parent = self.PagesFolder
    table.insert(self.ThemeElements.Accent, Page)

    local PagePadding = Instance.new("UIPadding")
    PagePadding.PaddingLeft = UDim.new(0, 6)
    PagePadding.PaddingRight = UDim.new(0, 6)
    PagePadding.PaddingTop = UDim.new(0, 4)
    PagePadding.PaddingBottom = UDim.new(0, 8)
    PagePadding.Parent = Page

    local PageLayout = Instance.new("UIListLayout")
    PageLayout.Padding = UDim.new(0, 8)
    PageLayout.Parent = Page

    PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Page.CanvasSize = UDim2.new(0, 0, 0, PageLayout.AbsoluteContentSize.Y + 16)
    end)

    local function activate()
        for _, t in pairs(self.Tabs) do
            t.Page.Visible = false
            t.Btn:SetAttribute("IsActiveTab", false)
            tween(t.Btn, {BackgroundColor3 = self.Theme.Element})
            tween(t.Label, {TextColor3 = Color3.fromRGB(160, 160, 180)})
            tween(t.Indicator, {Size = UDim2.new(0, 0, 1, -10)})
        end
        Page.Visible = true
        TabBtn:SetAttribute("IsActiveTab", true)
        -- Активная вкладка: чуть более светлый фон + акцентная полоска слева +
        -- белый текст. Не заливаем кнопку сплошным акцентом, иначе полоска
        -- индикатора попросту сольётся с фоном того же цвета.
        tween(TabBtn, {BackgroundColor3 = shade(self.Theme.Element, 0.06)})
        tween(TabLabel, {TextColor3 = Color3.fromRGB(255, 255, 255)})
        tween(Indicator, {Size = UDim2.new(0, 3, 1, -10)})
    end

    TabBtn.MouseButton1Click:Connect(activate)

    if #self.Tabs == 0 then
        activate()
    end

    table.insert(self.Tabs, {Btn = TabBtn, Page = Page, Label = TabLabel, Indicator = Indicator})

    selfTab.Page = Page
    return selfTab
end

-- ==========================================
-- 6. ЭЛЕМЕНТЫ УПРАВЛЕНИЯ
-- ==========================================

-- Закрывает все открытые Dropdown/MultiDropdown в этом окне, кроме `except`.
function WindowClass:CloseOtherDropdowns(except)
    for _, d in ipairs(self.Dropdowns) do
        if d ~= except then
            d.Close()
        end
    end
end

-- ---------- Button ----------
function TabClass:Button(text, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -5, 0, 32)
    Btn.BackgroundColor3 = self.Window.Theme.Element
    Btn.Text = text
    Btn.TextColor3 = Color3.fromRGB(230, 230, 230)
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 13
    Btn.Parent = self.Page
    table.insert(self.Window.ThemeElements.Element, Btn)

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Btn
    table.insert(self.Window.ThemeElements.Corners, Corner)
    if self.Window._radius then Corner.CornerRadius = UDim.new(0, self.Window._radius) end

    addHover(Btn, function() return self.Window.Theme.Element end)

    Btn.MouseButton1Click:Connect(function()
        tween(Btn, {BackgroundColor3 = self.Window.Theme.Accent}, 0.1)
        task.wait(0.1)
        tween(Btn, {BackgroundColor3 = self.Window.Theme.Element}, 0.1)
        safeCall(callback)
    end)

    return Btn
end

-- ---------- Toggle ----------
function TabClass:Toggle(text, default, callback)
    local state = default or false

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 32)
    Frame.BackgroundColor3 = self.Window.Theme.Element
    Frame.Parent = self.Page
    table.insert(self.Window.ThemeElements.Element, Frame)

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    table.insert(self.Window.ThemeElements.Corners, Corner)
    if self.Window._radius then Corner.CornerRadius = UDim.new(0, self.Window._radius) end

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(230, 230, 230)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    -- Pill-переключатель (track + скользящий круглый knob) вместо плоского
    -- квадратного индикатора — привычнее визуально и лучше читает состояние.
    local Track = Instance.new("Frame")
    Track.Size = UDim2.new(0, 34, 0, 18)
    Track.Position = UDim2.new(1, -44, 0.5, -9)
    Track.BackgroundColor3 = state and self.Window.Theme.Accent or Color3.fromRGB(50, 50, 65)
    Track.Parent = Frame
    if state then table.insert(self.Window.ThemeElements.Accent, Track) end

    local TrackCorner = Instance.new("UICorner")
    TrackCorner.CornerRadius = UDim.new(1, 0)
    TrackCorner.Parent = Track

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 14, 0, 14)
    Knob.AnchorPoint = Vector2.new(0, 0.5)
    Knob.Position = state and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
    Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Knob.Parent = Track

    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(1, 0)
    KnobCorner.Parent = Knob

    local Clicker = Instance.new("TextButton")
    Clicker.Size = UDim2.new(1, 0, 1, 0)
    Clicker.BackgroundTransparency = 1
    Clicker.Text = ""
    Clicker.Parent = Frame

    -- FIX: раньше в глобальный реестр Toggles клался статичный снимок состояния
    -- (State = state), который никогда не обновлялся после создания элемента,
    -- из-за чего Unload мог не выключить фактически включённый тоггл.
    -- Теперь IsOn() читает `state` через замыкание — значение всегда актуально.
    local function setState(newState)
        state = newState
        tween(Track, {BackgroundColor3 = state and self.Window.Theme.Accent or Color3.fromRGB(50, 50, 65)})
        tween(Knob, {Position = state and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)}, 0.15)
        safeCall(callback, state)
    end

    Clicker.MouseButton1Click:Connect(function()
        setState(not state)
    end)

    table.insert(self.Window.Toggles, {
        IsOn = function() return state end,
        SetState = setState
    })

    return { SetState = setState, IsOn = function() return state end }
end

-- ---------- Slider ----------
function TabClass:Slider(text, min, max, default, callback)
    local val = math.clamp(default or min, min, max)

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 42)
    Frame.BackgroundColor3 = self.Window.Theme.Element
    Frame.Parent = self.Page
    table.insert(self.Window.ThemeElements.Element, Frame)

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    table.insert(self.Window.ThemeElements.Corners, Corner)
    if self.Window._radius then Corner.CornerRadius = UDim.new(0, self.Window._radius) end

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.6, 0, 0.5, 0)
    Label.Position = UDim2.new(0, 10, 0, 2)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(230, 230, 230)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local ValLabel = Instance.new("TextLabel")
    ValLabel.Size = UDim2.new(0.3, 0, 0.5, 0)
    ValLabel.Position = UDim2.new(0.7, -10, 0, 2)
    ValLabel.BackgroundTransparency = 1
    ValLabel.Text = tostring(val)
    ValLabel.TextColor3 = Color3.fromRGB(160, 160, 180)
    ValLabel.Font = Enum.Font.Gotham
    ValLabel.TextSize = 13
    ValLabel.TextXAlignment = Enum.TextXAlignment.Right
    ValLabel.Parent = Frame

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(1, -20, 0, 6)
    Bar.Position = UDim2.new(0, 10, 0.78, -3)
    Bar.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    Bar.Parent = Frame

    local BarCorner = Instance.new("UICorner")
    BarCorner.CornerRadius = UDim.new(1, 0)
    BarCorner.Parent = Bar

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((val - min) / (max - min), 0, 1, 0)
    Fill.BackgroundColor3 = self.Window.Theme.Accent
    Fill.Parent = Bar
    table.insert(self.Window.ThemeElements.Accent, Fill)

    local FillCorner = Instance.new("UICorner")
    FillCorner.CornerRadius = UDim.new(1, 0)
    FillCorner.Parent = Fill

    -- Круглая "ручка" на конце заполненной части — привычный визуальный якорь
    -- для перетаскивания, а не просто край цветной полосы.
    local Thumb = Instance.new("Frame")
    Thumb.Size = UDim2.new(0, 13, 0, 13)
    Thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    Thumb.Position = UDim2.new((val - min) / (max - min), 0, 0.5, 0)
    Thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Thumb.ZIndex = 2
    Thumb.Parent = Bar

    local ThumbCorner = Instance.new("UICorner")
    ThumbCorner.CornerRadius = UDim.new(1, 0)
    ThumbCorner.Parent = Thumb

    local ThumbStroke = Instance.new("UIStroke")
    ThumbStroke.Color = self.Window.Theme.Accent
    ThumbStroke.Thickness = 2
    ThumbStroke.Parent = Thumb
    table.insert(self.Window.ThemeElements.Accent, ThumbStroke)

    local function update(input)
        local pos = math.clamp((input.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
        local value = math.floor(min + (max - min) * pos)
        Fill.Size = UDim2.new(pos, 0, 1, 0)
        Thumb.Position = UDim2.new(pos, 0, 0.5, 0)
        ValLabel.Text = tostring(value)
        safeCall(callback, value)
    end

    -- FIX: раньше слушался Frame.InputBegan (вся строка), из-за чего клик по
    -- подписи "Скорость бега" тоже двигал ползунок. Теперь — только сам Bar.
    -- PERF: перетаскивание диспатчится через единый window.DragState, а не
    -- через собственное подключение к UserInputService.InputChanged.
    Bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            update(input)
            self.Window.DragState = { Update = update }
        end
    end)

    return { GetValue = function() return math.floor(min + (max - min) * (Fill.Size.X.Scale)) end }
end

-- ---------- TextBox ----------
function TabClass:TextBox(text, placeholder, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 32)
    Frame.BackgroundColor3 = self.Window.Theme.Element
    Frame.Parent = self.Page
    table.insert(self.Window.ThemeElements.Element, Frame)

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    table.insert(self.Window.ThemeElements.Corners, Corner)
    if self.Window._radius then Corner.CornerRadius = UDim.new(0, self.Window._radius) end

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.5, 0, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(230, 230, 230)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Input = Instance.new("TextBox")
    Input.Size = UDim2.new(0.4, 0, 0.7, 0)
    Input.Position = UDim2.new(0.57, 0, 0.15, 0)
    Input.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    Input.Text = ""
    Input.PlaceholderText = placeholder or "Enter..."
    Input.TextColor3 = Color3.fromRGB(255, 255, 255)
    Input.Font = Enum.Font.Gotham
    Input.TextSize = 12
    Input.Parent = Frame

    local InputCorner = Instance.new("UICorner")
    InputCorner.CornerRadius = UDim.new(0, 4)
    InputCorner.Parent = Input

    Input.FocusLost:Connect(function(enter)
        if enter then safeCall(callback, Input.Text) end
    end)

    return Input
end

-- ---------- Keybind ----------
function TabClass:Keybind(text, defaultKey, callback, onChange)
    local currentKey = defaultKey or Enum.KeyCode.RightControl
    local window = self.Window

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 32)
    Frame.BackgroundColor3 = window.Theme.Element
    Frame.Parent = self.Page
    table.insert(window.ThemeElements.Element, Frame)

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    table.insert(window.ThemeElements.Corners, Corner)
    if window._radius then Corner.CornerRadius = UDim.new(0, window._radius) end

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.6, 0, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(230, 230, 230)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local BindBtn = Instance.new("TextButton")
    BindBtn.Size = UDim2.new(0, 90, 0, 22)
    BindBtn.Position = UDim2.new(1, -95, 0.5, -11)
    BindBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    BindBtn.TextColor3 = window.Theme.Accent
    BindBtn.Font = Enum.Font.GothamBold
    BindBtn.TextSize = 11
    BindBtn.Parent = Frame

    local BindCorner = Instance.new("UICorner")
    BindCorner.CornerRadius = UDim.new(0, 4)
    BindCorner.Parent = BindBtn

    addHover(BindBtn, function() return Color3.fromRGB(20, 20, 26) end)

    -- Для клавиш с "парой" (Ctrl/Shift/Alt) показываем общее имя без
    -- Left/Right — раз работают оба физических варианта, отдельно уточнять
    -- сторону только сбивает с толку.
    local FRIENDLY_NAMES = {
        [Enum.KeyCode.LeftControl] = "Control", [Enum.KeyCode.RightControl] = "Control",
        [Enum.KeyCode.LeftShift] = "Shift", [Enum.KeyCode.RightShift] = "Shift",
        [Enum.KeyCode.LeftAlt] = "Alt", [Enum.KeyCode.RightAlt] = "Alt",
        [Enum.KeyCode.Unknown] = "None",
    }
    local function friendlyKeyName(key)
        return FRIENDLY_NAMES[key] or key.Name
    end
    BindBtn.Text = friendlyKeyName(currentKey)

    -- PERF+FIX: раньше каждый Keybind вешал СВОЁ persistent-подключение к
    -- UserInputService.InputBegan (утечка) и не имел способа отменить захват
    -- клавиши. Теперь регистрация идёт в общий window.KeybindMap (O(1) диспатч
    -- по KeyCode), а захват клавиши обрабатывается единым обработчиком окна.
    --
    -- FIX: "Ctrl не работает" — привязывалась только RightControl, а на
    -- клавиатуре пользователя фактически нажимался LeftControl (или наоборот).
    -- Теперь при биндинге LeftControl/RightControl (и аналогично Shift/Alt)
    -- регистрируется СРАЗУ ОБА варианта — какой физически ни нажми, сработает.
    local function registerKey(key)
        window.KeybindMap[key] = window.KeybindMap[key] or {}
        table.insert(window.KeybindMap[key], callback)

        local pair = PAIRED_KEYS[key]
        if pair then
            window.KeybindMap[pair] = window.KeybindMap[pair] or {}
            table.insert(window.KeybindMap[pair], callback)
        end
    end

    local function unregisterKey(key)
        local function removeFrom(bucketKey)
            local bucket = window.KeybindMap[bucketKey]
            if not bucket then return end
            for i, cb in ipairs(bucket) do
                if cb == callback then
                    table.remove(bucket, i)
                    break
                end
            end
        end
        removeFrom(key)
        local pair = PAIRED_KEYS[key]
        if pair then removeFrom(pair) end
    end

    registerKey(currentKey)

    local function setKey(newKey)
        unregisterKey(currentKey)
        currentKey = newKey
        registerKey(currentKey)
        BindBtn.Text = friendlyKeyName(currentKey)
        safeCall(onChange, currentKey)
    end

    BindBtn.MouseButton1Click:Connect(function()
        if window.ListeningKeybind then
            -- если уже что-то слушаем (в т.ч. этот же элемент) — отменяем
            window.ListeningKeybind.Cancel()
        end
        BindBtn.Text = "Press key..."
        window.ListeningKeybind = {
            Bind = function(newKey)
                setKey(newKey)
            end,
            Cancel = function()
                BindBtn.Text = friendlyKeyName(currentKey)
            end
        }
    end)

    return {
        GetKey = function() return currentKey end,
        SetKey = setKey,
    }
end

-- ---------- ColorPicker (2D Square) ----------
function TabClass:ColorPicker(text, defaultColor, callback)
    local currentColor = defaultColor or Color3.fromRGB(140, 100, 255)
    local h, s, v = Color3.toHSV(currentColor)
    local window = self.Window

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 32)
    Frame.BackgroundColor3 = window.Theme.Element
    Frame.ClipsDescendants = true
    Frame.Parent = self.Page
    table.insert(window.ThemeElements.Element, Frame)

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    table.insert(window.ThemeElements.Corners, Corner)
    if window._radius then Corner.CornerRadius = UDim.new(0, window._radius) end

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.6, 0, 0, 32)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(230, 230, 230)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local HexLabel = Instance.new("TextLabel")
    HexLabel.Size = UDim2.new(0, 60, 0, 18)
    HexLabel.Position = UDim2.new(1, -112, 0, 7)
    HexLabel.BackgroundTransparency = 1
    HexLabel.Text = toHex(currentColor)
    HexLabel.TextColor3 = Color3.fromRGB(150, 150, 170)
    HexLabel.Font = Enum.Font.Code
    HexLabel.TextSize = 11
    HexLabel.TextXAlignment = Enum.TextXAlignment.Right
    HexLabel.Parent = Frame

    local ColorDisplay = Instance.new("TextButton")
    ColorDisplay.Size = UDim2.new(0, 35, 0, 18)
    ColorDisplay.Position = UDim2.new(1, -45, 0, 7)
    ColorDisplay.BackgroundColor3 = currentColor
    ColorDisplay.Text = ""
    ColorDisplay.Parent = Frame

    local DisplayCorner = Instance.new("UICorner")
    DisplayCorner.CornerRadius = UDim.new(0, 4)
    DisplayCorner.Parent = ColorDisplay

    local DisplayStroke = Instance.new("UIStroke")
    DisplayStroke.Color = Color3.fromRGB(255, 255, 255)
    DisplayStroke.Transparency = 0.75
    DisplayStroke.Thickness = 1
    DisplayStroke.Parent = ColorDisplay

    local PickerBox = Instance.new("Frame")
    PickerBox.Size = UDim2.new(1, -20, 0, 150)
    PickerBox.Position = UDim2.new(0, 10, 0, 35)
    PickerBox.BackgroundTransparency = 1
    PickerBox.Parent = Frame

    local SVBox = Instance.new("ImageLabel")
    SVBox.Size = UDim2.new(1, 0, 0, 115)
    SVBox.Position = UDim2.new(0, 0, 0, 0)
    SVBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
    SVBox.Image = "rbxassetid://4155801252"
    SVBox.Parent = PickerBox

    local SVCorner = Instance.new("UICorner")
    SVCorner.CornerRadius = UDim.new(0, 4)
    SVCorner.Parent = SVBox

    local Cursor = Instance.new("Frame")
    Cursor.Size = UDim2.new(0, 10, 0, 10)
    Cursor.AnchorPoint = Vector2.new(0.5, 0.5)
    Cursor.Position = UDim2.new(s, 0, 1 - v, 0)
    Cursor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Cursor.Parent = SVBox

    local CursorCorner = Instance.new("UICorner")
    CursorCorner.CornerRadius = UDim.new(1, 0)
    CursorCorner.Parent = Cursor

    local CursorStroke = Instance.new("UIStroke")
    CursorStroke.Color = Color3.fromRGB(0, 0, 0)
    CursorStroke.Thickness = 1.5
    CursorStroke.Parent = Cursor

    local HueSlider = Instance.new("Frame")
    HueSlider.Size = UDim2.new(1, 0, 0, 14)
    HueSlider.Position = UDim2.new(0, 0, 0, 125)
    HueSlider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    HueSlider.Parent = PickerBox

    local HueGradient = Instance.new("UIGradient")
    HueGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
        ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
        ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
    })
    HueGradient.Parent = HueSlider

    local HueCorner = Instance.new("UICorner")
    HueCorner.CornerRadius = UDim.new(0, 4)
    HueCorner.Parent = HueSlider

    local isOpen = false
    ColorDisplay.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        tween(Frame, {Size = isOpen and UDim2.new(1, -5, 0, 190) or UDim2.new(1, -5, 0, 32)})
    end)
    addHover(ColorDisplay, function() return currentColor end, 0.1)

    local function updateColor()
        currentColor = Color3.fromHSV(h, s, v)
        ColorDisplay.BackgroundColor3 = currentColor
        HexLabel.Text = toHex(currentColor)
        SVBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        Cursor.Position = UDim2.new(s, 0, 1 - v, 0)
        safeCall(callback, currentColor)
    end

    -- PERF: как и в Slider, перетаскивание идёт через единый window.DragState
    -- вместо собственных подключений к UserInputService на каждый ColorPicker.
    SVBox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local function updateSV(inp)
                s = math.clamp((inp.Position.X - SVBox.AbsolutePosition.X) / SVBox.AbsoluteSize.X, 0, 1)
                v = 1 - math.clamp((inp.Position.Y - SVBox.AbsolutePosition.Y) / SVBox.AbsoluteSize.Y, 0, 1)
                updateColor()
            end
            updateSV(input)
            window.DragState = { Update = updateSV }
        end
    end)

    HueSlider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local function updateHue(inp)
                h = math.clamp((inp.Position.X - HueSlider.AbsolutePosition.X) / HueSlider.AbsoluteSize.X, 0, 1)
                updateColor()
            end
            updateHue(input)
            window.DragState = { Update = updateHue }
        end
    end)

    return { GetColor = function() return currentColor end }
end

-- ---------- Dropdown ----------
function TabClass:Dropdown(text, options, default, callback)
    options = options or {}
    local selected = default or options[1] or "None"
    local window = self.Window

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 32)
    Frame.BackgroundColor3 = window.Theme.Element
    Frame.ClipsDescendants = true
    Frame.Parent = self.Page
    table.insert(window.ThemeElements.Element, Frame)

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    table.insert(window.ThemeElements.Corners, Corner)
    if window._radius then Corner.CornerRadius = UDim.new(0, window._radius) end

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.5, 0, 0, 32)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(230, 230, 230)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local SelectedBtn = Instance.new("TextButton")
    SelectedBtn.Size = UDim2.new(0.4, 0, 0, 22)
    SelectedBtn.Position = UDim2.new(0.57, 0, 0, 5)
    SelectedBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    SelectedBtn.Text = ""
    SelectedBtn.AutoButtonColor = false
    SelectedBtn.Parent = Frame

    local SelectedCorner = Instance.new("UICorner")
    SelectedCorner.CornerRadius = UDim.new(0, 4)
    SelectedCorner.Parent = SelectedBtn

    local SelectedLabel = Instance.new("TextLabel")
    SelectedLabel.Size = UDim2.new(1, -22, 1, 0)
    SelectedLabel.Position = UDim2.new(0, 8, 0, 0)
    SelectedLabel.BackgroundTransparency = 1
    SelectedLabel.Text = tostring(selected)
    SelectedLabel.TextColor3 = window.Theme.Accent
    SelectedLabel.Font = Enum.Font.GothamBold
    SelectedLabel.TextSize = 11
    SelectedLabel.TextXAlignment = Enum.TextXAlignment.Left
    SelectedLabel.TextTruncate = Enum.TextTruncate.AtEnd
    SelectedLabel.Parent = SelectedBtn

    -- Стрелка вынесена в отдельный лейбл, чтобы плавно вращать её на 180°
    -- при открытии/закрытии списка (мелкая деталь, но заметно "живит" UI).
    local Arrow = Instance.new("TextLabel")
    Arrow.Size = UDim2.new(0, 16, 1, 0)
    Arrow.Position = UDim2.new(1, -18, 0, 0)
    Arrow.BackgroundTransparency = 1
    Arrow.Text = "v"
    Arrow.TextColor3 = window.Theme.Accent
    Arrow.Font = Enum.Font.GothamBold
    Arrow.TextSize = 10
    Arrow.Parent = SelectedBtn

    addHover(SelectedBtn, function() return Color3.fromRGB(20, 20, 26) end)

    local ListHolder = Instance.new("ScrollingFrame")
    ListHolder.Size = UDim2.new(1, -20, 0, 0)
    ListHolder.Position = UDim2.new(0, 10, 0, 35)
    ListHolder.BackgroundTransparency = 1
    ListHolder.ScrollBarThickness = 2
    ListHolder.Parent = Frame

    local ListLayout = Instance.new("UIListLayout")
    ListLayout.Padding = UDim.new(0, 3)
    ListLayout.Parent = ListHolder

    local isOpen = false
    local entry -- ссылка на регистрационную запись в window.Dropdowns (см. ниже)

    local function setOpen(open)
        isOpen = open
        local targetHeight = math.min(#options * 25, 100)
        ListHolder.Size = UDim2.new(1, -20, 0, isOpen and targetHeight or 0)
        ListHolder.CanvasSize = UDim2.new(0, 0, 0, #options * 25)
        tween(Frame, {Size = isOpen and UDim2.new(1, -5, 0, 40 + targetHeight) or UDim2.new(1, -5, 0, 32)})
        tween(Arrow, {Rotation = isOpen and 180 or 0}, 0.15)
    end

    local function toggleDropdown()
        if not isOpen then
            -- FEATURE: при открытии этого списка закрываем все остальные
            -- открытые Dropdown/MultiDropdown в этом же окне.
            window:CloseOtherDropdowns(entry)
        end
        setOpen(not isOpen)
    end

    entry = { Close = function() if isOpen then setOpen(false) end end }
    table.insert(window.Dropdowns, entry)

    SelectedBtn.MouseButton1Click:Connect(toggleDropdown)

    for _, option in ipairs(options) do
        local OptBtn = Instance.new("TextButton")
        OptBtn.Size = UDim2.new(1, -5, 0, 22)
        OptBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
        OptBtn.Text = tostring(option)
        OptBtn.TextColor3 = Color3.fromRGB(200, 200, 220)
        OptBtn.Font = Enum.Font.Gotham
        OptBtn.TextSize = 11
        OptBtn.Parent = ListHolder

        local OptCorner = Instance.new("UICorner")
        OptCorner.CornerRadius = UDim.new(0, 4)
        OptCorner.Parent = OptBtn

        addHover(OptBtn, function() return Color3.fromRGB(24, 24, 32) end, 0.06)

        OptBtn.MouseButton1Click:Connect(function()
            selected = option
            SelectedLabel.Text = tostring(selected)
            toggleDropdown()
            safeCall(callback, selected)
        end)
    end

    return { GetValue = function() return selected end }
end

-- ---------- MultiDropdown (НОВЫЙ ЭЛЕМЕНТ) ----------
-- Как Dropdown, но позволяет выбрать несколько вариантов одновременно.
-- callback вызывается с массивом выбранных строк при каждом изменении.
function TabClass:MultiDropdown(text, options, defaults, callback)
    options = options or {}
    local window = self.Window
    local selectedSet = {}
    for _, v in ipairs(defaults or {}) do selectedSet[v] = true end

    local function selectedList()
        local list = {}
        for _, opt in ipairs(options) do
            if selectedSet[opt] then table.insert(list, opt) end
        end
        return list
    end

    local function summaryText()
        local list = selectedList()
        if #list == 0 then return "None  ▼" end
        if #list == 1 then return list[1] .. "  ▼" end
        return (#list .. " selected  ▼")
    end

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 32)
    Frame.BackgroundColor3 = window.Theme.Element
    Frame.ClipsDescendants = true
    Frame.Parent = self.Page
    table.insert(window.ThemeElements.Element, Frame)

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    table.insert(window.ThemeElements.Corners, Corner)
    if window._radius then Corner.CornerRadius = UDim.new(0, window._radius) end

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.4, 0, 0, 32)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(230, 230, 230)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local SelectedBtn = Instance.new("TextButton")
    SelectedBtn.Size = UDim2.new(0.55, 0, 0, 22)
    SelectedBtn.Position = UDim2.new(0.42, 0, 0, 5)
    SelectedBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    SelectedBtn.Text = ""
    SelectedBtn.AutoButtonColor = false
    SelectedBtn.Parent = Frame

    local SelectedCorner = Instance.new("UICorner")
    SelectedCorner.CornerRadius = UDim.new(0, 4)
    SelectedCorner.Parent = SelectedBtn

    local SelectedLabel = Instance.new("TextLabel")
    SelectedLabel.Size = UDim2.new(1, -22, 1, 0)
    SelectedLabel.Position = UDim2.new(0, 8, 0, 0)
    SelectedLabel.BackgroundTransparency = 1
    SelectedLabel.Text = summaryText()
    SelectedLabel.TextColor3 = window.Theme.Accent
    SelectedLabel.Font = Enum.Font.GothamBold
    SelectedLabel.TextSize = 11
    SelectedLabel.TextXAlignment = Enum.TextXAlignment.Left
    SelectedLabel.TextTruncate = Enum.TextTruncate.AtEnd
    SelectedLabel.Parent = SelectedBtn

    local Arrow = Instance.new("TextLabel")
    Arrow.Size = UDim2.new(0, 16, 1, 0)
    Arrow.Position = UDim2.new(1, -18, 0, 0)
    Arrow.BackgroundTransparency = 1
    Arrow.Text = "v"
    Arrow.TextColor3 = window.Theme.Accent
    Arrow.Font = Enum.Font.GothamBold
    Arrow.TextSize = 10
    Arrow.Parent = SelectedBtn

    addHover(SelectedBtn, function() return Color3.fromRGB(20, 20, 26) end)

    local ListHolder = Instance.new("ScrollingFrame")
    ListHolder.Size = UDim2.new(1, -20, 0, 0)
    ListHolder.Position = UDim2.new(0, 10, 0, 35)
    ListHolder.BackgroundTransparency = 1
    ListHolder.ScrollBarThickness = 2
    ListHolder.Parent = Frame

    local ListLayout = Instance.new("UIListLayout")
    ListLayout.Padding = UDim.new(0, 3)
    ListLayout.Parent = ListHolder

    local isOpen = false
    local entry

    local function setOpen(open)
        isOpen = open
        local targetHeight = math.min(#options * 25, 100)
        ListHolder.Size = UDim2.new(1, -20, 0, isOpen and targetHeight or 0)
        ListHolder.CanvasSize = UDim2.new(0, 0, 0, #options * 25)
        tween(Frame, {Size = isOpen and UDim2.new(1, -5, 0, 40 + targetHeight) or UDim2.new(1, -5, 0, 32)})
        tween(Arrow, {Rotation = isOpen and 180 or 0}, 0.15)
    end

    local function toggleDropdown()
        if not isOpen then
            window:CloseOtherDropdowns(entry)
        end
        setOpen(not isOpen)
    end

    entry = { Close = function() if isOpen then setOpen(false) end end }
    table.insert(window.Dropdowns, entry)

    SelectedBtn.MouseButton1Click:Connect(toggleDropdown)

    for _, option in ipairs(options) do
        local OptBtn = Instance.new("TextButton")
        OptBtn.Size = UDim2.new(1, -5, 0, 22)
        OptBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
        OptBtn.Text = ""
        OptBtn.AutoButtonColor = false
        OptBtn.Parent = ListHolder

        local OptCorner = Instance.new("UICorner")
        OptCorner.CornerRadius = UDim.new(0, 4)
        OptCorner.Parent = OptBtn

        local OptLabel = Instance.new("TextLabel")
        OptLabel.Size = UDim2.new(1, -26, 1, 0)
        OptLabel.Position = UDim2.new(0, 8, 0, 0)
        OptLabel.BackgroundTransparency = 1
        OptLabel.Text = tostring(option)
        OptLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
        OptLabel.Font = Enum.Font.Gotham
        OptLabel.TextSize = 11
        OptLabel.TextXAlignment = Enum.TextXAlignment.Left
        OptLabel.Parent = OptBtn

        local Check = Instance.new("TextLabel")
        Check.Size = UDim2.new(0, 18, 1, 0)
        Check.Position = UDim2.new(1, -20, 0, 0)
        Check.BackgroundTransparency = 1
        Check.Text = selectedSet[option] and "X" or ""
        Check.TextColor3 = window.Theme.Accent
        Check.Font = Enum.Font.GothamBold
        Check.TextSize = 12
        Check.Parent = OptBtn

        addHover(OptBtn, function() return Color3.fromRGB(24, 24, 32) end, 0.06)

        OptBtn.MouseButton1Click:Connect(function()
            selectedSet[option] = not selectedSet[option] or nil
            Check.Text = selectedSet[option] and "X" or ""
            SelectedLabel.Text = summaryText()
            safeCall(callback, selectedList())
        end)
    end

    return { GetValues = selectedList }
end

-- ---------- Paragraph ----------
function TabClass:Paragraph(title, content)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 50)
    Frame.BackgroundColor3 = self.Window.Theme.Element
    Frame.Parent = self.Page
    table.insert(self.Window.ThemeElements.Element, Frame)

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    table.insert(self.Window.ThemeElements.Corners, Corner)
    if self.Window._radius then Corner.CornerRadius = UDim.new(0, self.Window._radius) end

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, -20, 0, 20)
    TitleLabel.Position = UDim2.new(0, 10, 0, 4)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = title or "Title"
    TitleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.TextSize = 13
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = Frame

    local ContentLabel = Instance.new("TextLabel")
    ContentLabel.Size = UDim2.new(1, -20, 0, 24)
    ContentLabel.Position = UDim2.new(0, 10, 0, 22)
    ContentLabel.BackgroundTransparency = 1
    ContentLabel.Text = content or ""
    ContentLabel.TextColor3 = Color3.fromRGB(160, 160, 180)
    ContentLabel.Font = Enum.Font.Gotham
    ContentLabel.TextSize = 11
    ContentLabel.TextWrapped = true
    ContentLabel.TextXAlignment = Enum.TextXAlignment.Left
    ContentLabel.TextYAlignment = Enum.TextYAlignment.Top
    ContentLabel.Parent = Frame
end

-- ---------- Section ----------
function TabClass:Section(text)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 26)
    Frame.BackgroundTransparency = 1
    Frame.Parent = self.Page

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, 0, 0, 16)
    Label.BackgroundTransparency = 1
    Label.Text = string.upper(text or "SECTION")
    Label.TextColor3 = self.Window.Theme.Accent
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 10
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame
    table.insert(self.Window.ThemeElements.Accent, Label)

    local Line = Instance.new("Frame")
    Line.Size = UDim2.new(1, 0, 0, 1)
    Line.Position = UDim2.new(0, 0, 1, -4)
    Line.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    Line.BorderSizePixel = 0
    Line.Parent = Frame
end

-- ---------- Notice (НОВЫЙ ЭЛЕМЕНТ) ----------
-- Карточка-предупреждение с переносом текста и цветной обводкой. Возвращает
-- объект с методом Set(text, color) для обновления "на лету".
function TabClass:Notice(text, color)
    local window = self.Window
    color = color or Color3.fromRGB(255, 190, 80)

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 0)
    Frame.AutomaticSize = Enum.AutomaticSize.Y
    Frame.BackgroundColor3 = window.Theme.Element
    Frame.Parent = self.Page
    table.insert(window.ThemeElements.Element, Frame)

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    table.insert(window.ThemeElements.Corners, Corner)
    if window._radius then Corner.CornerRadius = UDim.new(0, window._radius) end

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = color
    Stroke.Thickness = 1
    Stroke.Transparency = 0.45
    Stroke.Parent = Frame

    local Padding = Instance.new("UIPadding")
    Padding.PaddingTop = UDim.new(0, 8)
    Padding.PaddingBottom = UDim.new(0, 8)
    Padding.PaddingLeft = UDim.new(0, 10)
    Padding.PaddingRight = UDim.new(0, 10)
    Padding.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, 0, 0, 0)
    Label.AutomaticSize = Enum.AutomaticSize.Y
    Label.BackgroundTransparency = 1
    Label.Text = text or ""
    Label.TextColor3 = color
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 12
    Label.TextWrapped = true
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextYAlignment = Enum.TextYAlignment.Top
    Label.Parent = Frame

    return {
        Label = Label,
        Set = function(newText, newColor)
            Label.Text = newText or ""
            if newColor then
                Label.TextColor3 = newColor
                Stroke.Color = newColor
            end
        end,
    }
end

-- ---------- Label (НОВЫЙ ЭЛЕМЕНТ) ----------
-- Простая статичная строка текста без фона — для коротких подсказок между
-- элементами, когда полноценный Paragraph избыточен.
function TabClass:Label(text)
    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, -10, 0, 18)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = text or ""
    Lbl.TextColor3 = Color3.fromRGB(170, 170, 190)
    Lbl.Font = Enum.Font.Gotham
    Lbl.TextSize = 12
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.TextWrapped = true
    Lbl.Parent = self.Page
    return Lbl
end

-- ---------- Divider (НОВЫЙ ЭЛЕМЕНТ) ----------
-- Тонкая горизонтальная линия для визуального разделения блоков без заголовка.
function TabClass:Divider()
    local Holder = Instance.new("Frame")
    Holder.Size = UDim2.new(1, -5, 0, 9)
    Holder.BackgroundTransparency = 1
    Holder.Parent = self.Page

    local Line = Instance.new("Frame")
    Line.Size = UDim2.new(1, 0, 0, 1)
    Line.Position = UDim2.new(0, 0, 0.5, 0)
    Line.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    Line.BorderSizePixel = 0
    Line.Parent = Holder
end

-- ==========================================
-- БЕЗОПАСНАЯ ЗОНА ОКНА
-- Если окно отпустили за краем зоны, оно плавно возвращается внутрь. Зона
-- задаётся в процентах экрана с шагом 5 (по сетке): x, y слева сверху, w, h
-- размер. По умолчанию это весь экран, значит окно не уходит за край.
-- Через окно: window:SetKeepOnScreen(bool), window:SetSafeZone(x, y, w, h),
-- window:MoveSafeZone(dx, dy), window:ResizeSafeZone(dw, dh) (в шагах сетки),
-- window:ResetSafeZone(), window:ShowSafeZone(bool), window:KeepOnScreen().
-- Отображение, размер окна и сдвиг зависят от библиотеки и лежат в
-- _screenSize, _windowRect и _shiftWindow.
-- ==========================================
local ZONE_STEP, ZONE_MIN = 5, 30

local function zoneSnap(value)
    return math.floor(value / ZONE_STEP + 0.5) * ZONE_STEP
end

function WindowClass:GetKeepOnScreen()
    return self._keepOnScreen ~= false
end

function WindowClass:GetSafeZone()
    local zone = self._zone
    if not zone then return 0, 0, 100, 100 end
    return zone.x, zone.y, zone.w, zone.h
end

function WindowClass:SetSafeZone(x, y, w, h, silent)
    w = math.clamp(zoneSnap(tonumber(w) or 100), ZONE_MIN, 100)
    h = math.clamp(zoneSnap(tonumber(h) or 100), ZONE_MIN, 100)
    x = math.clamp(zoneSnap(tonumber(x) or 0), 0, 100 - w)
    y = math.clamp(zoneSnap(tonumber(y) or 0), 0, 100 - h)
    self._zone = { x = x, y = y, w = w, h = h }
    self:_updateZoneOverlay()
    self:KeepOnScreen(true)
    if not silent and self._onZoneChanged then
        self._onZoneChanged(x, y, w, h)
    end
end

function WindowClass:SetKeepOnScreen(state)
    self._keepOnScreen = state ~= false
    if self._keepOnScreen then self:KeepOnScreen(true) end
end

function WindowClass:MoveSafeZone(dx, dy)
    local x, y, w, h = self:GetSafeZone()
    self:SetSafeZone(x + (dx or 0) * ZONE_STEP, y + (dy or 0) * ZONE_STEP, w, h)
end

-- Размер меняется от левого верхнего угла, зона не выходит за экран.
function WindowClass:ResizeSafeZone(dw, dh)
    local x, y, w, h = self:GetSafeZone()
    self:SetSafeZone(x, y, w + (dw or 0) * ZONE_STEP, h + (dh or 0) * ZONE_STEP)
end

function WindowClass:ResetSafeZone()
    self:SetSafeZone(0, 0, 100, 100)
end

-- Возвращает окно внутрь зоны. Окно больше зоны ставится по центру зоны.
function WindowClass:KeepOnScreen(animate)
    if self._keepOnScreen == false then return end
    local gw, gh = self:_screenSize()
    if gw <= 0 or gh <= 0 then return end
    local left, top, width, height = self:_windowRect()
    local x, y, w, h = self:GetSafeZone()
    local zoneLeft, zoneTop = x / 100 * gw, y / 100 * gh
    local zoneW, zoneH = w / 100 * gw, h / 100 * gh

    local function fit(pos, size, zonePos, zoneSize)
        if size >= zoneSize then return zonePos + (zoneSize - size) / 2 end
        return math.clamp(pos, zonePos, zonePos + zoneSize - size)
    end

    local dx = fit(left, width, zoneLeft, zoneW) - left
    local dy = fit(top, height, zoneTop, zoneH) - top
    if math.abs(dx) < 0.5 and math.abs(dy) < 0.5 then return end
    self:_shiftWindow(dx, dy, animate)
end

-- Сетка и рамка зоны. Лежит позади окна, мышь не перехватывает.
function WindowClass:_buildZoneOverlay()
    if self._zoneOverlay and self._zoneOverlay.root.Parent then return self._zoneOverlay end
    local function frame(parent, props)
        local f = Instance.new("Frame")
        f.BorderSizePixel = 0
        f.BackgroundTransparency = 1
        f.ZIndex = 0
        for key, value in pairs(props) do f[key] = value end
        f.Parent = parent
        return f
    end
    local root = frame(self.ScreenGui, {
        Name = "SafeZoneOverlay", Size = UDim2.new(1, 0, 1, 0), Visible = false,
    })
    local overlay = { root = root }
    for _, name in ipairs({ "top", "bottom", "left", "right" }) do
        overlay[name] = frame(root, { BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.55 })
    end
    for i = 1, 19 do
        local major = i % 2 == 0
        local alpha = major and 0.8 or 0.92
        frame(root, {
            Position = UDim2.new(i / 20, 0, 0, 0), Size = UDim2.new(0, 1, 1, 0),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = alpha,
        })
        frame(root, {
            Position = UDim2.new(0, 0, i / 20, 0), Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = alpha,
        })
    end
    local border = frame(root, {})
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 2
    stroke.Color = (self.Theme and self.Theme.Accent) or Color3.fromRGB(57, 79, 149)
    stroke.Parent = border
    overlay.border = border
    overlay.stroke = stroke
    self._zoneOverlay = overlay
    return overlay
end

function WindowClass:_updateZoneOverlay()
    local wanted = self._zoneShow or self._zoneFlash
    if not wanted then
        if self._zoneOverlay and self._zoneOverlay.root.Parent then self._zoneOverlay.root.Visible = false end
        return
    end
    local overlay = self:_buildZoneOverlay()
    local x, y, w, h = self:GetSafeZone()
    local fx, fy, fw, fh = x / 100, y / 100, w / 100, h / 100
    overlay.top.Position = UDim2.new(0, 0, 0, 0)
    overlay.top.Size = UDim2.new(1, 0, fy, 0)
    overlay.bottom.Position = UDim2.new(0, 0, fy + fh, 0)
    overlay.bottom.Size = UDim2.new(1, 0, 1 - fy - fh, 0)
    overlay.left.Position = UDim2.new(0, 0, fy, 0)
    overlay.left.Size = UDim2.new(fx, 0, fh, 0)
    overlay.right.Position = UDim2.new(fx + fw, 0, fy, 0)
    overlay.right.Size = UDim2.new(1 - fx - fw, 0, fh, 0)
    overlay.border.Position = UDim2.new(fx, 0, fy, 0)
    overlay.border.Size = UDim2.new(fw, 0, fh, 0)
    if self.Theme and self.Theme.Accent then overlay.stroke.Color = self.Theme.Accent end
    overlay.root.Visible = true
end

-- Постоянно показывает сетку (переключатель в настройках).
function WindowClass:ShowSafeZone(state)
    self._zoneShow = state and true or false
    self:_updateZoneOverlay()
end

-- Показывает сетку на пару секунд, чтобы увидеть, куда сдвинулась зона.
function WindowClass:FlashSafeZone(seconds)
    self._zoneFlashToken = (self._zoneFlashToken or 0) + 1
    local token = self._zoneFlashToken
    self._zoneFlash = true
    self:_updateZoneOverlay()
    task.delay(seconds or 2.5, function()
        if self._zoneFlashToken == token then
            self._zoneFlash = false
            self:_updateZoneOverlay()
        end
    end)
end

function WindowClass:_screenSize()
    local size = self.ScreenGui and self.ScreenGui.AbsoluteSize
    if size and size.X > 0 and size.Y > 0 then return size.X, size.Y end
    local cam = Workspace.CurrentCamera
    if cam and cam.ViewportSize.X > 0 then return cam.ViewportSize.X, cam.ViewportSize.Y end
    return 1280, 720
end

function WindowClass:_windowRect()
    local gw, gh = self:_screenSize()
    local p, s = self.MainFrame.Position, self.MainFrame.Size
    return p.X.Scale * gw + p.X.Offset, p.Y.Scale * gh + p.Y.Offset,
        s.X.Scale * gw + s.X.Offset, s.Y.Scale * gh + s.Y.Offset
end

function WindowClass:_shiftWindow(dx, dy, animate)
    local p = self.MainFrame.Position
    local target = UDim2.new(p.X.Scale, p.X.Offset + dx, p.Y.Scale, p.Y.Offset + dy)
    if animate then
        tween(self.MainFrame, { Position = target }, 0.3)
    else
        self.MainFrame.Position = target
    end
end

-- ==========================================
-- СТИЛИ (styles.lua)
-- Файл styles.lua общий для origin lib и origin new. Для origin lib стиль
-- задаёт три цвета темы (Background, TopBar, Element) и радиус скругления из
-- блока Lib. Стиль Original встроен, остальные приходят из файла. Ссылку можно
-- заменить через getgenv().originLIB_Styles (ссылка или таблица со стилями).
-- ==========================================
local STYLES_URL = "https://raw.githubusercontent.com/lexabrizhedstruykami/scripts/main/screenlib/styles.lua"

originLIB.Styles = {
    ["Original"] = {
        Description = "Built-in style.",
        Lib = { Background = "#121218", TopBar = "#191922", Element = "#1C1C26", CornerRadius = 6 },
    },
}
originLIB.StyleOrder = { "Original" }
originLIB._styleName = "Original"
originLIB._styleListeners = {}

function originLIB:RegisterStyle(name, definition)
    if type(name) ~= "string" or name == "" or type(definition) ~= "table" then return false end
    self.Styles[name] = definition
    local known = false
    for _, existing in ipairs(self.StyleOrder) do
        if existing == name then known = true end
    end
    if not known then table.insert(self.StyleOrder, name) end
    return true
end

function originLIB:LoadStyles(source)
    local payload = source
    if payload == nil then
        local env = getgenv and getgenv() or {}
        payload = env.originLIB_Styles or STYLES_URL
    end
    local module = payload
    if type(payload) == "string" then
        local body
        local ok, res = pcall(function() return game:HttpGet(payload) end)
        if ok and type(res) == "string" and #res > 0 then
            body = res
        else
            local req = request or http_request or (syn and syn.request)
            if req then
                local okReq, r = pcall(req, { Url = payload, Method = "GET" })
                if okReq and type(r) == "table" and type(r.Body) == "string" then body = r.Body end
            end
        end
        if not body or body == "" then
            warn("[" .. self.Name .. "] styles.lua was not downloaded, only the Original style is available.")
            return false
        end
        local fn, compileError = (loadstring or load)(body)
        if not fn then
            warn("[" .. self.Name .. "] styles.lua does not compile: " .. tostring(compileError))
            return false
        end
        local okRun, result = pcall(fn)
        if not okRun then
            warn("[" .. self.Name .. "] styles.lua failed: " .. tostring(result))
            return false
        end
        module = result
    end
    if type(module) ~= "table" or type(module.Styles) ~= "table" then
        warn("[" .. self.Name .. "] styles.lua must return a table with Styles.")
        return false
    end
    local added = 0
    local seen = {}
    for _, name in ipairs(module.Order or {}) do
        if self:RegisterStyle(name, module.Styles[name]) then added = added + 1 end
        seen[name] = true
    end
    local extra = {}
    for name in pairs(module.Styles) do
        if not seen[name] then table.insert(extra, name) end
    end
    table.sort(extra)
    for _, name in ipairs(extra) do
        if self:RegisterStyle(name, module.Styles[name]) then added = added + 1 end
    end
    return added > 0
end

local function styleHex(str)
    if type(str) ~= "string" then return nil end
    str = str:gsub("^%s*#?", ""):gsub("%s+$", "")
    if not str:match("^%x%x%x%x%x%x$") then return nil end
    return Color3.fromRGB(tonumber(str:sub(1, 2), 16), tonumber(str:sub(3, 4), 16), tonumber(str:sub(5, 6), 16))
end

function originLIB:GetStyle()
    return self._styleName
end

function originLIB:GetStyles()
    return { table.unpack(self.StyleOrder) }
end

function originLIB:OnStyleChange(fn)
    table.insert(self._styleListeners, fn)
    return function()
        for i, listener in ipairs(self._styleListeners) do
            if listener == fn then table.remove(self._styleListeners, i) break end
        end
    end
end

-- Применяет цвета и радиус стиля к одному окну.
function WindowClass:ApplyStyle(name)
    local definition = originLIB.Styles[name]
    local lib = definition and definition.Lib
    if type(lib) ~= "table" then return false end
    for _, category in ipairs({ "Background", "TopBar", "Element" }) do
        local color = styleHex(lib[category])
        if color then self:UpdateThemeColor(category, color) end
    end
    local radius = tonumber(lib.CornerRadius)
    if radius then
        radius = math.clamp(radius, 0, 12)
        self._radius = radius
        for _, corner in ipairs(self.ThemeElements.Corners) do
            corner.CornerRadius = UDim.new(0, radius)
        end
    end
    return true
end

-- Применяет стиль ко всем окнам. Возвращает true, если стиль найден.
function originLIB:SetStyle(name)
    if not self.Styles[name] then
        warn("[" .. self.Name .. "] unknown style: " .. tostring(name))
        return false
    end
    self._styleName = name
    for _, window in ipairs(self.Windows) do window:ApplyStyle(name) end
    for _, listener in ipairs({ table.unpack(self._styleListeners) }) do
        safeCall(listener, name)
    end
    return true
end

originLIB:LoadStyles()

-- ==========================================
-- РЕЖИМ СТРИМЕРА
-- В origin lib в меню нет ника и аватарки, поэтому здесь это флаг для
-- скриптов, такой же как в origin new: originLIB:GetStreamerMode(),
-- originLIB:OnStreamerMode(fn) и originLIB:Mask(text), которая возвращает
-- скрытое имя, пока режим включён. Переключатель лежит в настройках.
-- ==========================================
originLIB._streamer = false
originLIB._streamerName = "Streamer"
originLIB._streamerListeners = {}

function originLIB:GetStreamerMode()
    return self._streamer == true
end

function originLIB:GetStreamerName()
    return self._streamerName
end

function originLIB:SetStreamerName(name)
    name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then name = "Streamer" end
    self._streamerName = name
end

function originLIB:SetStreamerMode(state)
    state = state and true or false
    if state == self._streamer then return end
    self._streamer = state
    for _, listener in ipairs({ table.unpack(self._streamerListeners) }) do
        safeCall(listener, state)
    end
end

-- Вызывает fn(state) при смене режима. Возвращает функцию отписки.
function originLIB:OnStreamerMode(fn)
    table.insert(self._streamerListeners, fn)
    return function()
        for i, listener in ipairs(self._streamerListeners) do
            if listener == fn then table.remove(self._streamerListeners, i) break end
        end
    end
end

function originLIB:Mask(text, replacement)
    if self._streamer then return replacement or self._streamerName end
    return text
end

-- ==========================================
-- ОБЩИЕ ФУНКЦИИ (functions.lua)
-- Файл functions.lua общий для origin lib и origin new. При запуске библиотека
-- скачивает его и добавляет его функции во вкладки (например tab:BindButton).
-- Свои методы библиотеки не перезаписываются. Ссылку можно заменить через
-- getgenv().originLIB_Functions (ссылка, таблица или функция Install).
-- ==========================================
local FUNCTIONS_URL = "https://raw.githubusercontent.com/lexabrizhedstruykami/scripts/main/screenlib/functions.lua"
local FUNCTIONS_API_VERSION = 1

function originLIB:LoadFunctions(source)
    local payload = source
    if payload == nil then
        local env = getgenv and getgenv() or {}
        payload = env.originLIB_Functions or FUNCTIONS_URL
    end
    local module = payload
    if type(payload) == "string" then
        local body
        local ok, res = pcall(function() return game:HttpGet(payload) end)
        if ok and type(res) == "string" and #res > 0 then
            body = res
        else
            local req = request or http_request or (syn and syn.request)
            if req then
                local okReq, r = pcall(req, { Url = payload, Method = "GET" })
                if okReq and type(r) == "table" and type(r.Body) == "string" then body = r.Body end
            end
        end
        if not body or body == "" then
            warn("[" .. self.Name .. "] functions.lua was not downloaded, shared functions are unavailable.")
            return false
        end
        local fn, compileError = (loadstring or load)(body)
        if not fn then
            warn("[" .. self.Name .. "] functions.lua does not compile: " .. tostring(compileError))
            return false
        end
        local okRun, result = pcall(fn)
        if not okRun then
            warn("[" .. self.Name .. "] functions.lua failed: " .. tostring(result))
            return false
        end
        module = result
    end
    if type(module) == "function" then module = { Install = module } end
    if type(module) ~= "table" or type(module.Install) ~= "function" then
        warn("[" .. self.Name .. "] functions.lua must return a table with Install(api).")
        return false
    end
    local okInstall, defined = pcall(module.Install, {
        lib = self, Name = self.Name, Version = FUNCTIONS_API_VERSION,
        Tab = TabClass, Window = WindowClass, safeCall = safeCall,
    })
    if not okInstall then
        warn("[" .. self.Name .. "] functions.lua Install failed: " .. tostring(defined))
        return false
    end
    self.Functions = { Version = module.Version, Defined = defined or {} }
    return true
end

originLIB:LoadFunctions()


return originLIB

--[[ ==========================================
     ПРИМЕР ИСПОЛЬЗОВАНИЯ (не выполняется автоматически)
     Библиотека больше не спавнит демо-интерфейс сама при loadstring —
     раскомментируйте блок ниже (или скопируйте в свой скрипт), чтобы
     увидеть демонстрацию, включая многооконный режим и новые элементы.
     ==========================================

local originLIB = loadstring(game:HttpGet("URL_К_ВАШЕМУ_СКРИПТУ"))()

originLIB:ShowIntro("originLIB v5.6", 2)

local window = originLIB:Window({ Title = "originLIB Hub" })

originLIB:Notify({
    Title = "Скрипт Загружен",
    Content = "Все функции библиотеки v5.0 успешно инициализированы!",
    Duration = 4,
    Color = Color3.fromRGB(140, 100, 255)
})

local mainTab = window:Tab("Main")
local playerTab = window:Tab("Player")

mainTab:Section("Информационный Блок")
mainTab:Paragraph("Добро пожаловать!", "Пример использования originLIB v5.6.")
mainTab:Divider()

mainTab:Section("Элементы Взаимодействия")
mainTab:Button("Показать Уведомление", function()
    originLIB:Notify({
        Title = "Тестовый Сигнал",
        Content = "Уведомление вызвано нажатием на кнопку!",
        Duration = 3,
        Color = Color3.fromRGB(0, 200, 120)
    })
end)

mainTab:Toggle("Авто-Фарм", false, function(state)
    print("Статус Авто-Фарма:", state)
end)

mainTab:Dropdown("Выбор Оружия", {"Sword", "Bow", "Magic Staff", "Shield"}, "Sword", function(selected)
    print("Выбрано оружие:", selected)
end)

mainTab:MultiDropdown("Активные модули", {"ESP", "Aimbot UI", "Auto Collect"}, {"ESP"}, function(list)
    print("Выбрано:", table.concat(list, ", "))
end)

playerTab:Section("Настройки Персонажа")
playerTab:Slider("Скорость бега", 16, 120, 16, function(val)
    if game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("Humanoid") then
        game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = val
    end
end)

-- Пример многооконного режима (новая возможность v5.0):
-- local secondWindow = originLIB:Window({ Title = "Второе окно" })
-- secondWindow:Tab("Debug"):Button("Только это окно", function() end)
-- secondWindow:Unload() -- закроет ТОЛЬКО secondWindow, mainTab останется открытым

-- Общескриптовая очистка (сработает при originLIB:Unload() из настроек):
originLIB:OnUnload(function()
    print("[UNLOAD] Скрипт очистил все свои подключения и циклы!")
end)

]]--
