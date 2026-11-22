--[[
  functions.lua
  Общие функции для origin lib и origin new. Библиотеки скачивают этот файл
  при запуске и добавляют его функции во вкладки, поэтому новая функция,
  написанная здесь один раз, появляется сразу в обеих библиотеках.

  Правила для функций в этом файле
    * Использовать только публичные методы вкладки (Button, Toggle, Keybind,
      Label и так далее) и свойства Instance. Приватные поля библиотек
      (C, create, tween, window._xxx) недоступны.
    * Если у библиотеки уже есть метод с таким именем, остаётся метод
      библиотеки. Файл ничего не перезаписывает.
    * Файл возвращает таблицу с функцией Install(api).

  api
    api.lib        сама библиотека
    api.Name       "origin lib" или "origin new"
    api.Version    версия контракта (сейчас 1)
    api.Tab        класс вкладки, в него добавляются методы
    api.Window     класс окна
    api.safeCall   вызов функции через pcall с выводом ошибки

  Список функций (в origin new вместо text можно передать таблицу
  { Text, Icon, Desc }, в origin lib берётся только текст)
    tab:BindButton(text, defaultKey, callback, onChange)
        Кнопка, которую можно нажать мышью и которая срабатывает по клавише.
        Клавишу игрок меняет сам: нажать на плашку справа и нажать нужную
        клавишу. Без defaultKey кнопка не привязана (плашка None).
        Возвращает { GetKey, SetKey, Click }.
    tab:ToggleBind(text, default, callback, key, onChange)
        Переключатель плюс ряд с клавишей, которая его переключает.
        Возвращает { SetState, IsOn, GetKey, SetKey }.
    tab:LoopToggle(text, default, interval, fn, onChange)
        Переключатель, который вызывает fn каждые interval секунд, пока он
        включён. Цикл останавливается при выключении и при Unload. Если fn
        падает с ошибкой, цикл останавливается, а переключатель выключается.
        Возвращает { SetState, IsOn }.
    tab:ConfirmButton(text, callback, confirmText, timeout)
        Кнопка, которой нужно два нажатия подряд. После первого текст меняется
        на confirmText, если за timeout секунд (по умолчанию 3) второго нет,
        кнопка возвращается в исходный вид. Возвращает { Click }.
    tab:TimedButton(text, cooldown, callback)
        Кнопка с перезарядкой. В тексте идёт обратный отсчёт в секундах.
        Возвращает { Click, IsReady }.
    tab:CopyButton(text, value)
        Кнопка копирует value (строка или функция, возвращающая строку) в
        буфер обмена и показывает уведомление. Возвращает { Click }.
    tab:Info(text, getter, interval)
        Строка "text: значение". Значение берётся из getter() каждые interval
        секунд (по умолчанию 1). Возвращает { Update, Label }.
    tab:HumanoidSlider(text, property, min, max, default)
        Ползунок, который меняет свойство Humanoid (WalkSpeed, JumpPower,
        HipHeight и другие) и применяет его заново после возрождения.
        Пока ползунок не тронут, свойство игры не перезаписывается.
        Возвращает { Apply }.
    tab:SliderToggle(text, min, max, default, enabled, callback)
        Переключатель и ползунок вместе. callback(enabled, value) вызывается
        при любом из изменений. Возвращает { IsEnabled, GetValue }.
    tab:DropdownButton(text, options, default, buttonText, callback)
        Список и кнопка под ним. Кнопка вызывает callback(выбранное).
        Возвращает { GetValue, Run }.
]]

local TweenService = game:GetService("TweenService")

local Functions = { Version = "1.1" }

local Players = game:GetService("Players")

local function labelText(label)
    if type(label) == "table" then
        return tostring(label.Text or label.text or label[1] or "")
    end
    return tostring(label)
end

function Functions.Install(api)
    local Tab = api.Tab
    local safeCall = api.safeCall or function(fn, ...)
        if type(fn) ~= "function" then return end
        local ok, err = pcall(fn, ...)
        if not ok then warn("[functions] " .. tostring(err)) end
    end
    local acceptsSpec = (api.Name == "origin new" or api.Name == "origin portable") -- принимает таблицу { Text, Icon, Desc }
    local defined = {}

    local function define(name, fn)
        if rawget(Tab, name) ~= nil then return end
        Tab[name] = fn
        defined[#defined + 1] = name
    end

    -- В origin new название может быть таблицей { Text, Icon, Desc }.
    local function L(label)
        if acceptsSpec then return label end
        return labelText(label)
    end

    -- Button возвращает таблицу с SetText (origin new) или сам TextButton
    -- (origin lib). Приводим к одной функции.
    local function textSetter(result)
        if type(result) == "table" and type(result.SetText) == "function" then return result.SetText end
        if typeof(result) == "Instance" then
            return function(value) result.Text = tostring(value) end
        end
        return function() end
    end

    local function notify(title, content, kind)
        local lib = api.lib
        if lib and lib.Notify then
            safeCall(function() lib:Notify({ Title = title, Content = content, Duration = 2.5, Type = kind }) end)
        end
    end

    -- Закрывает циклы функции при выгрузке окна.
    local function onUnload(window, fn)
        if window and window.OnUnload then window:OnUnload(fn) end
    end

    -- tab:BindButton(text, defaultKey, callback, onChange)
    define("BindButton", function(self, label, defaultKey, callback, onChange)
        local window = self.Window
        local function run()
            safeCall(callback)
        end

        -- Ряд с названием и плашкой клавиши делает Keybind. Нажатие клавиши
        -- вызывает run. Клавиша Unknown никогда не нажимается, это "не привязано".
        local known = {}
        for _, child in ipairs(self.Page:GetChildren()) do known[child] = true end
        local keyApi = self:Keybind(acceptsSpec and label or labelText(label), defaultKey or Enum.KeyCode.Unknown, run, onChange)

        local row
        for _, child in ipairs(self.Page:GetChildren()) do
            if not known[child] and child:IsA("GuiObject") then row = child end
        end

        if row then
            -- Поверх названия кладётся невидимая кнопка. Плашка клавиши справа
            -- остаётся свободной, поэтому перепривязка работает как обычно.
            local hit = Instance.new("TextButton")
            hit.Name = "BindButtonHit"
            hit.BackgroundTransparency = 1
            hit.Text = ""
            hit.AutoButtonColor = false
            hit.Size = UDim2.new(1, -125, 1, 0)
            hit.ZIndex = row.ZIndex + 3
            hit.Parent = row

            local title
            for _, child in ipairs(row:GetChildren()) do
                if child:IsA("TextLabel") and child.Text ~= "" then title = child break end
            end

            hit.MouseButton1Click:Connect(function()
                if title then
                    local original = title.TextColor3
                    local accent = window.Theme and (window.Theme.Accent or window.Theme.AccentText)
                    if accent then
                        title.TextColor3 = accent
                        task.delay(0.18, function()
                            if title.Parent then
                                TweenService:Create(title, TweenInfo.new(0.2), { TextColor3 = original }):Play()
                            end
                        end)
                    end
                end
                run()
            end)

            local desc = type(label) == "table" and (label.Desc or label.desc)
            if desc and window._showTip then
                hit.MouseEnter:Connect(function() window:_showTip(hit, desc) end)
                hit.MouseLeave:Connect(function() window:_hideTip(hit) end)
            end
        end

        return {
            GetKey = function() return keyApi.GetKey() end,
            SetKey = function(key) if keyApi.SetKey then keyApi.SetKey(key) end end,
            Click = run,
        }
    end)

    -- tab:ToggleBind(text, default, callback, key, onChange)
    define("ToggleBind", function(self, label, default, callback, key, onChange)
        local toggle = self:Toggle(L(label), default and true or false, callback)
        local keyApi = self:Keybind("Bind: " .. labelText(label), key or Enum.KeyCode.Unknown, function()
            toggle.SetState(not toggle.IsOn())
        end, onChange)
        return {
            SetState = toggle.SetState,
            IsOn = toggle.IsOn,
            GetKey = function() return keyApi.GetKey() end,
            SetKey = function(newKey) if keyApi.SetKey then keyApi.SetKey(newKey) end end,
        }
    end)

    -- tab:LoopToggle(text, default, interval, fn, onChange)
    define("LoopToggle", function(self, label, default, interval, fn, onChange)
        interval = tonumber(interval) or 0.1
        local runId = 0
        local running = false
        local toggle

        local function stop()
            runId = runId + 1
            running = false
        end

        local function start()
            runId = runId + 1
            running = true
            local id = runId
            task.spawn(function()
                while runId == id do
                    local ok, err = pcall(fn)
                    if not ok then
                        warn("[LoopToggle] " .. tostring(err))
                        stop()
                        if toggle then toggle.SetState(false) end
                        return
                    end
                    task.wait(interval)
                end
            end)
        end

        toggle = self:Toggle(L(label), default and true or false, function(on)
            if on then
                if not running then start() end
            else
                stop()
            end
            safeCall(onChange, on)
        end)
        if default and not running then start() end
        onUnload(self.Window, stop)
        return { SetState = toggle.SetState, IsOn = toggle.IsOn }
    end)

    -- tab:ConfirmButton(text, callback, confirmText, timeout)
    define("ConfirmButton", function(self, label, callback, confirmText, timeout)
        local base = labelText(label)
        confirmText = confirmText or "Click again to confirm"
        timeout = tonumber(timeout) or 3
        local armed, token = false, 0
        local setText = function() end
        local function press()
            if armed then
                armed = false
                token = token + 1
                setText(base)
                safeCall(callback)
                return
            end
            armed = true
            token = token + 1
            local mine = token
            setText(confirmText)
            task.delay(timeout, function()
                if armed and token == mine then
                    armed = false
                    setText(base)
                end
            end)
        end
        local button = self:Button(L(label), press)
        setText = textSetter(button)
        return { Click = press }
    end)

    -- tab:TimedButton(text, cooldown, callback)
    define("TimedButton", function(self, label, cooldown, callback)
        local base = labelText(label)
        cooldown = math.max(1, math.ceil(tonumber(cooldown) or 5))
        local ready, alive = true, true
        local setText = function() end
        local function press()
            if not ready then return end
            ready = false
            safeCall(callback)
            task.spawn(function()
                for left = cooldown, 1, -1 do
                    if not alive then return end
                    setText(base .. " (" .. left .. "s)")
                    task.wait(1)
                end
                setText(base)
                ready = true
            end)
        end
        local button = self:Button(L(label), press)
        setText = textSetter(button)
        onUnload(self.Window, function() alive = false end)
        return { Click = press, IsReady = function() return ready end }
    end)

    -- tab:CopyButton(text, value)
    define("CopyButton", function(self, label, value)
        local function press()
            local text = value
            if type(value) == "function" then
                local ok, result = pcall(value)
                text = ok and result or nil
            end
            if text == nil then
                notify("Copy", "Nothing to copy.", "warning")
            elseif setclipboard then
                setclipboard(tostring(text))
                notify("Copy", "Copied to clipboard.", "success")
            else
                notify("Copy", "Clipboard is not available in this executor.", "error")
            end
        end
        self:Button(L(label), press)
        return { Click = press }
    end)

    -- tab:Info(text, getter, interval)
    define("Info", function(self, label, getter, interval)
        interval = tonumber(interval) or 1
        local base = labelText(label)
        local lbl = self:Label(base)
        local alive = true
        local function update()
            local ok, value = pcall(getter)
            lbl.Text = base .. ": " .. tostring(ok and value or "?")
        end
        update()
        task.spawn(function()
            while alive do
                task.wait(interval)
                if alive then update() end
            end
        end)
        onUnload(self.Window, function() alive = false end)
        return { Update = update, Label = lbl }
    end)

    -- tab:HumanoidSlider(text, property, min, max, default)
    define("HumanoidSlider", function(self, label, property, min, max, default)
        local localPlayer = Players.LocalPlayer
        local current, touched = default, false
        local function apply()
            if not touched then return end
            local character = localPlayer and localPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if not humanoid then return end
            if property == "JumpPower" then humanoid.UseJumpPower = true end
            pcall(function() humanoid[property] = current end)
        end
        self:Slider(L(label), min, max, default, function(value)
            if value ~= default then touched = true end
            current = value
            apply()
        end)
        local connection
        if localPlayer then
            connection = localPlayer.CharacterAdded:Connect(function(character)
                if character:WaitForChild("Humanoid", 10) then
                    task.wait(0.2)
                    apply()
                end
            end)
        end
        onUnload(self.Window, function() if connection then connection:Disconnect() end end)
        return { Apply = apply }
    end)

    -- tab:SliderToggle(text, min, max, default, enabled, callback)
    define("SliderToggle", function(self, label, min, max, default, enabled, callback)
        local isOn, value = enabled and true or false, default
        local toggle = self:Toggle(L(label), isOn, function(on)
            isOn = on
            safeCall(callback, isOn, value)
        end)
        self:Slider(labelText(label) .. " value", min, max, default, function(v)
            value = v
            safeCall(callback, isOn, value)
        end)
        return {
            IsEnabled = function() return isOn end,
            GetValue = function() return value end,
            SetState = toggle.SetState,
        }
    end)

    -- tab:DropdownButton(text, options, default, buttonText, callback)
    define("DropdownButton", function(self, label, options, default, buttonText, callback)
        local selected = default or options[1]
        self:Dropdown(L(label), options, selected, function(choice) selected = choice end)
        local function run() safeCall(callback, selected) end
        self:Button(buttonText or "Run", run)
        return { GetValue = function() return selected end, Run = run }
    end)

    return defined
end

return Functions
