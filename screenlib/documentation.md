# Документация originLIB v5.9 и originNEW v1.5

Репозиторий содержит две UI-библиотеки для Roblox-скриптов с одинаковым API элементов, окон и очистки ресурсов.

| Файл | Библиотека | Что внутри |
|---|---|---|
| `originlib.lua` | origin lib v5.9 | Классический интерфейс, стеклянный режим, тема из четырёх цветов |
| `OriginNew.lua` | origin new v1.5 | Новый интерфейс: боковая панель, поиск по названию и описанию, иконки, контакты, меню more, стекло, сохранение настроек |
| `functions.lua` | общие функции | Функции, которые обе библиотеки скачивают при запуске, например `BindButton` |
| `styles.lua` | стили оформления | Стили Original и M3 Expressive, из этого файла библиотеки берут список Style |
| `OriginPortable.lua` | origin portable v1.0 | Интерфейс origin new без боковой панели для встраивания в свои скрипты, свободная раскладка, шестерёнка настроек |
| `OriginLoader.lua` | загрузчик | Запускает ту библиотеку, которую игрок выбрал в настройках |

Код, написанный под одну библиотеку, работает на другой без изменений. Возможности из раздела 8 (иконки, описания, контакты, more, конфиг) есть только в origin new. В origin lib такие параметры игнорируются, а таблица вместо строки в названии элемента не поддерживается, поэтому для общего кода используйте обычные строки.

## Оглавление

1. [Быстрый старт](#1-быстрый-старт)
2. [Выбор библиотеки (UI lib)](#2-выбор-библиотеки-ui-lib)
3. [Методы библиотеки](#3-методы-библиотеки)
4. [Уведомления](#4-уведомления)
5. [Очистка ресурсов и Unload](#5-очистка-ресурсов-и-unload)
6. [Окна и вкладки](#6-окна-и-вкладки)
7. [Элементы](#7-элементы)
8. [Возможности origin new](#8-возможности-origin-new)
9. [Вкладка настроек origin lib](#9-вкладка-настроек-origin-lib)
10. [Вкладка настроек origin new](#10-вкладка-настроек-origin-new)
11. [Устройство и производительность](#11-устройство-и-производительность)
12. [История изменений](#12-история-изменений)
13. [Общие функции (functions.lua)](#13-общие-функции-functionslua)
14. [Безопасная зона окна](#14-безопасная-зона-окна)
15. [Режим стримера](#15-режим-стримера)
16. [Стили (styles.lua)](#16-стили-styleslua)
17. [OriginPortable](#17-originportable)

---

## 1. Быстрый старт

С загрузчиком (подхватит выбор игрока):

```lua
local lib = loadstring(game:HttpGet("URL_К_OriginLoader.lua"))()
local window = lib:Window({ Title = "My Hub" })
local tab = window:Tab("Main")
tab:Toggle("Auto Farm", false, function(state) print(state) end)
```

Напрямую, без выбора:

```lua
local lib = loadstring(game:HttpGet("URL_К_originlib.lua"))()   -- или OriginNew.lua
```

Библиотека ничего не рисует, пока вы не вызовете `lib:Window(...)`.

---

## 2. Выбор библиотеки (UI lib)

В настройках обеих библиотек есть выпадающий список `UI lib` со значениями `origin lib` и `origin new`. После выбора другой библиотеки приходит уведомление `Restart the script to enable other ui lib`. Текущий интерфейс остаётся открытым, новый включится при следующем запуске скрипта.

Выбор хранится в строке `lib:origin new` или `lib:origin lib` файла `OriginNewGuiSettings.cfg` (раздел 8.7). Эту строку пишут обе библиотеки, остальные строки файла они не трогают. Для совместимости запись дублируется в `originLIB_uilib.txt` и в `getgenv().originLIB_UILib`.

Если сохранить не удалось, вместо уведомления о перезапуске приходит уведомление об ошибке.

Загрузчик ищет выбор в таком порядке: строка `lib` в cfg, файл `originLIB_uilib.txt`, `getgenv().originLIB_UILib`, затем origin lib по умолчанию. При каждом запуске он пишет в консоль, какую библиотеку и откуда он грузит. Если ссылка для одной библиотеки вернула другую, он предупреждает об этом, это значит, что ссылки в `SOURCES` перепутаны.

Откройте `OriginLoader.lua`. Откройте его и замените `OWNER/REPO` в таблице `SOURCES` на свой репозиторий. Ссылки можно задать и снаружи, до загрузки:

```lua
getgenv().originLIB_Sources = {
    ["origin lib"] = "https://raw.githubusercontent.com/me/hub/main/originlib.lua",
    ["origin new"] = "https://raw.githubusercontent.com/me/hub/main/OriginNew.lua",
}
```

Если выбранная библиотека не скачалась, загрузчик пишет предупреждение и запускает origin lib. Если не скачалась и она, он выдаёт ошибку.

Обе библиотеки также умеют читать и писать выбор сами:

| Метод | Описание |
|---|---|
| `lib:GetUILib()` | Возвращает `"origin lib"`, `"origin new"` или `nil`, если выбора ещё не было |
| `lib:SetUILib(name)` | Сохраняет выбор. Возвращает `true`, если запись удалась, и `false` для неизвестного имени |

---

## 3. Методы библиотеки

### `lib:ShowIntro(text, duration)`

Показывает плашку при запуске.

| Параметр | Тип | Описание |
|---|---|---|
| `text` | `string` | Заголовок плашки |
| `duration` | `number` | Время показа в секундах |

### Курсор и размытие

```lua
lib:SetCursorUnlock(true)   -- Auto Unlock Cursor
lib:SetBlurEnabled(true)    -- Fullscreen Blur
lib:SetBlurSize(18)         -- сила Fullscreen Blur
```

Пока окно открыто, курсор свободен. Если он уже свободен, библиотека его не трогает. Если игра залочила его (шифтлок, первое лицо), библиотека снимает лок один раз и держит его снятым. При закрытии окна исходное состояние возвращается, но только если его меняла библиотека.

---

## 4. Уведомления

Уведомления общие для всех окон и выезжают в правом нижнем углу.

```lua
lib:Notify({
    Title = "Готово",
    Content = "Действие выполнено.",
    Duration = 4,
    Color = Color3.fromRGB(140, 100, 255),
})
```

| Параметр | Тип | Описание | По умолчанию |
|---|---|---|---|
| `Title` | `string` | Заголовок | `"Notification"` |
| `Content` | `string` | Текст | `""` |
| `Duration` | `number` | Время показа в секундах | `3` |
| `Color` | `Color3` | Цвет акцентной полосы | фиолетовый |
| `Type` | `string` | Только origin new: `info`, `success`, `warning`, `error`. Задаёт цвет, если `Color` не указан | `info` |

В origin new высота карточки зависит от длины текста.

---

## 5. Очистка ресурсов и Unload

Есть два уровня очистки. Глобальная выгружает скрипт целиком, локальная только одно окно.

### Глобальная

`lib:OnUnload(fn)` регистрирует функцию очистки, не привязанную к окну (отключить `RenderStepped`, остановить цикл, убрать ESP). Она выполнится при `lib:Unload()`.

```lua
lib:OnUnload(function()
    if myConnection then myConnection:Disconnect() end
end)
```

`lib:Unload()` выполняет по порядку:

1. Выключает все включённые `Toggle` во всех окнах (каждый получает `callback(false)`).
2. Запускает все `OnUnload`-функции окон и библиотеки.
3. Отключает подключения библиотеки.
4. Удаляет все `ScreenGui`, уведомления и эффекты (размытие, стекло).
5. Возвращает курсор в исходное состояние, если его меняла библиотека.

`lib:UnloadAll()` делает то же самое. Используйте его, если хотите, чтобы в коде было видно, что закрываются все окна.

### Одно окно

`window:OnUnload(fn)` регистрирует функцию для этого окна. `window:Unload()` выгружает только его: выключает его тогглы, запускает его функции, отключает его подключения и удаляет его `ScreenGui`. Уведомления и остальные окна продолжают работать.

```lua
local second = lib:Window({ Title = "Второе окно" })
second:OnUnload(function() print("Закрылось второе окно") end)
second:Unload()
```

---

## 6. Окна и вкладки

```lua
local window = lib:Window({
    Title = "Main UI",
    DisableSettings = false,
})
```

| Параметр | Тип | Описание |
|---|---|---|
| `Title` | `string` | Заголовок окна |
| `DisableSettings` | `boolean` | `true` отключает встроенную вкладку настроек |

Каждое окно независимо: у него своя тема, свои вкладки, свои тогглы и свой `Unload`. Все живые окна лежат в `lib.Windows`.

### Методы окна

| Метод | Описание | origin lib | origin new |
|---|---|---|---|
| `window:Toggle()` | Показать или скрыть окно | да | да |
| `window:Tab(name, order)` | Новая вкладка | да | да |
| `window:OnUnload(fn)` | Очистка этого окна | да | да |
| `window:Unload()` | Выгрузка этого окна | да | да |
| `window:SetShadowEnabled(bool)` | Тень (origin new: свечение) | да | да |
| `window:SetGlassEnabled(bool)` | Стеклянный режим | да | да |
| `window:SetGlassDark(bool)` | Тёмный оттенок стекла | да | да |
| `window:SetGlassOffsetY(px)` | Сдвиг стекла по вертикали | да | да |
| `window:SetAccent(color)` | Акцентный цвет | нет | да |
| `window:SetTitle(text)` | Заголовок | нет | да |
| `window:SetScale(n)` | Масштаб, 0.6 до 1.5 | нет | да |
| `window:SetOpacity(t)` | Прозрачность фона, 0 до 0.9 | нет | да |
| `window:SetAllowResize(bool)` | Разрешить ресайз | нет | да |
| `window:SetMinimized(bool)` | Свернуть до шапки | нет | да |
| `window:SetOpen(bool)` | Открыть или закрыть | нет | да |
| `window:IsOpen()` | Открыто ли окно | нет | да |
| `window:SetIcon(icon)` | Иконка вместо буквы в заголовке | нет | да |
| `window:SetHideIcon(icon, tint)` | Своя иконка кнопки "скрыть" | нет | да |
| `window:SetLanguage(code)` | Язык описаний при наведении | нет | да |
| `window:Contact(kind, url, text, icon)` | Добавить контакт | нет | да |
| `window:More(name, fn, icon)` | Добавить пункт меню more | нет | да |

В origin lib окно двигается за шапку, размер меняется за правый нижний угол. В origin new окно двигается за верхнюю панель, а размер меняется за три точки в правом нижнем углу.

---

## 7. Элементы

Элементы добавляются к вкладке, которую вернул `window:Tab(...)`.

```lua
local mainTab = window:Tab("Main")
```

`Tab:Section(text)` рисует заголовок раздела с линией.

`Tab:Paragraph(title, content)` рисует карточку с заголовком и текстом. В origin new возвращает `{ Set(title, content) }`.

`Tab:Label(text)` рисует строку текста без карточки.

`Tab:Divider()` рисует тонкую линию.

`Tab:Notice(text, color)` рисует карточку-предупреждение с цветной обводкой и возвращает `{ Label, Set(text, color) }`. Цвет задаётся через `Color3`. В origin new можно передать и строку `"info"`, `"success"`, `"warning"` или `"error"`.

```lua
local notice = mainTab:Notice("Внимание", Color3.fromRGB(255, 190, 80))
notice.Set("Всё в порядке", Color3.fromRGB(110, 210, 140))
```

`Tab:Button(text, callback)` рисует кнопку. В origin new при нажатии появляется круговая волна.

```lua
mainTab:Button("Телепорт на спавн", function() print("Телепорт") end)
```

`Tab:Toggle(text, default, callback)` рисует переключатель. Он выключается сам при `Unload`. Возвращает `SetState(bool)` и `IsOn()`.

```lua
local farm = mainTab:Toggle("Авто-фарм", false, function(state) print(state) end)
farm.SetState(true)   -- включить из кода, callback вызовется
```

`Tab:Slider(text, min, max, default, callback)` рисует ползунок с целыми значениями. Возвращает `GetValue()` и `SetValue(v)`.

```lua
mainTab:Slider("Скорость", 16, 120, 16, function(value)
    game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = value
end)
```

`Tab:Dropdown(text, options, default, callback)` рисует список с выбором одного значения. Одновременно открыт только один список в окне. В origin new возвращает `GetValue()` и `SetValue(v)`, в origin lib только `GetValue()`.

```lua
mainTab:Dropdown("Оружие", {"Sword", "Bow", "Staff"}, "Sword", function(selected)
    print(selected)
end)
```

`Tab:MultiDropdown(text, options, defaults, callback)` работает так же, но выбирает несколько значений. Callback получает массив выбранных строк.

`Tab:TextBox(text, placeholder, callback)` рисует поле ввода. Callback срабатывает по Enter.

`Tab:Keybind(text, defaultKey, callback, onChange)` привязывает клавишу. Нажмите на кнопку, затем на нужную клавишу. Escape отменяет выбор. Левые и правые Ctrl, Shift и Alt считаются одной клавишей. Возвращает `GetKey()` и `SetKey(key)`, `onChange` вызывается при смене клавиши (в origin lib с версии 5.7).

```lua
mainTab:Keybind("Скрыть меню", Enum.KeyCode.RightControl, function() window:Toggle() end)
```

`Tab:BindButton(text, defaultKey, callback, onChange)` рисует кнопку, которую можно нажать мышью и которая срабатывает по клавише. Плашка справа показывает клавишу, нажатие на неё и затем на нужную клавишу меняет привязку. Без `defaultKey` кнопка не привязана и плашка показывает `None`. Возвращает `GetKey()`, `SetKey(key)` и `Click()`. Функция приходит из `functions.lua`, см. раздел 13.

```lua
mainTab:BindButton("Телепорт на спавн", Enum.KeyCode.T, function()
    print("телепорт")
end, function(newKey) print("новая клавиша", newKey.Name) end)
```

`Tab:ColorPicker(text, defaultColor, callback)` рисует выбор цвета: квадрат насыщенности и яркости, полосу оттенка и поле HEX. В origin new возвращает `GetColor()` и `SetColor(c)`.

```lua
mainTab:ColorPicker("Цвет", Color3.fromRGB(140, 100, 255), function(color) print(color) end)
```

---

## 8. Возможности origin new

### 8.1. Акцент и контраст

Акцент по умолчанию Ember Night, `#394F95`. Цвет меняется в настройках или через `window:SetAccent(Color3)`. Элементы подстраиваются под выбранный цвет:

- Буква логотипа, ручка включённого тоггла и ручка слайдера становятся тёмными на светлом акценте (например, белом), чтобы не сливаться с заливкой.
- Второй цвет градиента темнее первого для светлых акцентов и светлее для очень тёмных.
- Текст акцентного цвета (названия разделов, значения в списках) осветляется на тёмных акцентах до читаемой яркости.

### 8.2. Иконки

Иконку можно задать в заголовке, у вкладки, у элемента, у контакта и у пункта more. Принимаются три вида значений:

| Значение | Пример | Что нужно |
|---|---|---|
| Ассет Roblox | `"rbxassetid://123"` или `123` | ничего |
| Ссылка | `"https://example.com/icon.png"` | `getcustomasset`, `writefile`, `HttpGet` или `request` |
| Файл | `"icons/fly.png"` (путь в папке workspace) | `getcustomasset`, `isfile` |

Ссылки скачиваются один раз в `OriginNew/icons` и дальше берутся с диска. Форматы png и jpg. Загрузка идёт в фоне, иконка появляется, когда скачается.

```lua
local window = lib:Window({ Title = "Hub", Icon = "https://example.com/logo.png" })
local tab = window:Tab("Combat", 1, "rbxassetid://123")        -- или window:Tab({ Name = "Combat", Icon = "...", Order = 1 })
tab:Button({ Text = "Fly", Icon = "icons/fly.png" }, function() end)
```

Кнопка скрытия меню по умолчанию рисуется глазом. Свою иконку задайте параметром `HideIcon` окна или методом `window:SetHideIcon("https://.../eye.png", Color3.fromRGB(255, 255, 255))`. Второй аргумент задаёт цвет иконки, по умолчанию берётся цвет вторичного текста интерфейса. Тёмные png перекрашиваются в белый автоматически, поэтому чёрный значок виден на тёмном окне. Иконки через `rbxassetid` не перекрашиваются, они должны быть белыми.

### 8.3. Описания и поиск

В origin new название элемента можно передать таблицей:

```lua
tab:Toggle({
    Text = "Fly",
    Icon = "rbxassetid://123",
    Desc = { en = "Lets you fly", ru = "Позволяет летать" },
}, false, function(state) end)
```

`Desc` это строка или таблица `код языка -> текст`. Описание появляется рядом с курсором при наведении на элемент. Язык выбирается в настройках (список Language) или методом `window:SetLanguage("ru")`. Если нужного языка нет, берётся `en`, затем любой другой.

Поиск в верхней панели ищет по названию и по описаниям на всех языках. Регистр не важен, кириллица тоже. Найденный фрагмент в названии выделяется цветом и жирным шрифтом, результат обновляется с каждой буквой. Если запрос совпал только с описанием, название целиком красится акцентом. Заголовки разделов и разделители при поиске скрываются.

Таблицу вместо строки принимают `Button`, `Toggle`, `Slider`, `TextBox`, `Keybind`, `ColorPicker`, `Dropdown` и `MultiDropdown`.

### 8.4. Кнопки окна и свёрнутый режим

| Кнопка | Действие |
|---|---|
| Крестик | Выгружает меню. Если это последнее окно, выгружается весь скрипт (`lib:Unload()`), иначе только это окно (`window:Unload()`) |
| Минус | Сворачивает окно |
| Глаз | Скрывает окно. Откроется по клавише из настроек, об этом приходит уведомление |

В свёрнутом виде остаются название текущей вкладки и аватар с ником игрока, кнопки управления остаются справа. Название хаба, список вкладок, контакты, поиск и страницы скрываются.

### 8.5. Контакты

Контакты показываются кнопками над разделителем перед аватаром. Клик копирует ссылку в буфер обмена (`setclipboard`) и показывает уведомление. Если буфера нет, уведомление показывает саму ссылку.

```lua
local window = lib:Window({
    Title = "Hub",
    contdsc = "https://discord.gg/yourcommunity",
    conttg = "https://t.me/crow",
    contcustom = "https://example.com/community",
})
```

Порядок кнопок: Discord, Telegram, остальные. Для своих кнопок используйте список `Contacts` или метод:

```lua
lib:Window({ Contacts = {
    "contdsc:https://discord.gg/abc",
    { Kind = "custom", Url = "https://example.com", Text = "Site", Icon = "rbxassetid://123" },
} })
window:Contact("custom", "https://example.com", "Site")
```

### 8.6. Меню more

Справа от ника игрока появляются три вертикальные точки, как только вы добавите хотя бы один пункт. Клик открывает контекстное меню, клик мимо закрывает его.

```lua
window:More("Copy user id", function() setclipboard(tostring(game.Players.LocalPlayer.UserId)) end)
window:More("Rejoin", function() game:GetService("TeleportService"):Teleport(game.PlaceId) end, "rbxassetid://123")

window:More({
    { Name = "Reset character", Callback = function() game.Players.LocalPlayer.Character:BreakJoints() end },
    { Name = "Print hello", Callback = function() print("hello") end },
})
```

### 8.7. Конфиг OriginNewGuiSettings.cfg

Файл лежит в папке workspace executor-а. Каждая строка имеет вид `ключ:значение`. Пример:

```
autoloadme:yes
accent:#394F95
ToggleKey:RightControl
uiscale:122
opacity:78
resize:true
glow:true
lib:origin new
unlockcur:true
fullscreenblur:false
fullblurlevel:40
language:en
glass:false
glassdark:true
glassoffset:0
keeponscreen:true
safezone:0,0,100,100
streamermode:false
streamername:Streamer
style:Original
```

| Ключ | Значение |
|---|---|
| `autoloadme` | `yes`: сохранённые настройки применяются при запуске и каждое изменение пишется в файл. `no`: ни загрузки, ни записи, только кнопки Save Settings Now и Load Settings Now |
| `accent` | hex-цвет |
| `ToggleKey` | имя клавиши (`RightControl`, `F`) или её числовой код (`#305`) |
| `uiscale` | 70 до 130 |
| `opacity` | 40 до 100, непрозрачность окна в процентах |
| `resize`, `glow`, `unlockcur`, `fullscreenblur`, `glass`, `glassdark` | `true` или `false` |
| `fullblurlevel` | 2 до 40 |
| `language` | код языка описаний |
| `glassoffset` | −120 до 120 |
| `keeponscreen` | `true` или `false`, возвращать ли окно в безопасную зону (раздел 14) |
| `safezone` | четыре числа через запятую `x,y,w,h` в процентах экрана, шаг 5 (раздел 14) |
| `streamermode` | `true` или `false`, режим стримера (раздел 15) |
| `streamername` | имя, которое показывается вместо ника в режиме стримера |
| `style` | имя стиля из `styles.lua` (раздел 16) |
| `config` | имя выбранного в списке Config конфига |
| `lib` | `origin lib` или `origin new`, читает загрузчик. Записывается сразу при выборе, даже при `autoloadme:no` |

Комментарий в скобках после значения (`ToggleKey:RightControl (control)`) игнорируется. Неизвестные строки остаются в файле. Запись идёт с задержкой 0.6 секунды, поэтому перетаскивание слайдера не нагружает диск. Методы: `lib:GetConfig(key)`, `lib:SetConfig(key, value)`, `lib:SaveConfig()`, `lib:LoadConfig()`.

### 8.8. Стеклянный блюр

Режим `Enable Blur` работает так же, как в origin lib. Фон окна становится наполовину прозрачным, под окном появляется парт из стекла в `Workspace.CurrentCamera` (без коллизии), а общий `DepthOfFieldEffect` размывает сцену за ним. Парт следует за окном, его размером и масштабом, и пропадает при скрытии окна. Если стекло сдвинуто относительно окна на вашем мониторе, подправьте `Glass Y Offset`. Режим требует качества графики 8 и выше.

### 8.9. Пресет автора и именованные конфиги

Автор скрипта может задать свои настройки по умолчанию. Они называются пресетом и выбираются в списке Config под именем `preset by script`. Ключи те же, что в cfg. Значения могут быть строками, числами, булевыми, `Color3` и `KeyCode`.

```lua
local window = lib:Window({
    Title = "Hub",
    Preset = {
        accent = Color3.fromRGB(180, 60, 60),
        uiscale = 95,
        language = "ru",
        glow = false,
        ToggleKey = Enum.KeyCode.RightShift,
    },
})
-- или до создания окна: lib:SetPreset({ accent = "#B43C3C" })
```

Порядок значений при запуске такой: сохранённый конфиг (если включён `autoloadme`), затем пресет, затем значения библиотеки. То есть при первом запуске игрок видит настройки автора, а потом свои. Чтобы вернуться к настройкам автора, выберите `preset by script` в списке Config и нажмите Load Config. Ключи `lib`, `autoloadme` и `config` в пресет и в конфиги не входят.

Свои конфиги игрок сохраняет в `OriginNew/configs/<имя>.cfg` в том же формате. Раздел Configs во вкладке настроек:

| Элемент | Действие |
|---|---|
| Config | Список: `preset by script` (если автор его задал) и сохранённые конфиги |
| Config name | Имя для нового конфига. Пустое поле значит перезапись выбранного |
| Load Config | Применяет выбранный конфиг или пресет к элементам |
| Save Config | Сохраняет текущие настройки под именем |
| Delete Config | Удаляет выбранный конфиг (нужен `delfile`) |
| Refresh Config List | Перечитывает папку |

Список строится по `listfiles`. Если у executor-а его нет, имена берутся из `OriginNew/configs/index.txt`, который ведёт библиотека. В имени остаются буквы, цифры, пробел, дефис, точка и подчёркивание, не больше 32 символов.

Автор может добавить в эту вкладку и свои элементы: `window.SettingsTab` это обычная вкладка, например `window.SettingsTab:Toggle("My option", false, cb)`. Они появятся после встроенных.

Методы: `lib:SetPreset(table)`, `lib:GetPreset()`, `lib:HasPreset()`, `lib:ListConfigs()`, `lib:SaveNamedConfig(name, data)`, `lib:LoadNamedConfig(name)`, `lib:DeleteNamedConfig(name)`.

---

## 9. Вкладка настроек origin lib

Вкладка `GUI Settings` создаётся в конце списка, если `DisableSettings` не равен `true`. В ней есть:

- `Menu Toggle Key` меняет клавишу показа и скрытия окна.
- `Allow Window Resize` включает ресайз за правый нижний угол.
- `Accent Color`, `Background Color`, `TopBar Color`, `Element Background` меняют цвета темы на лету.
- `Corner Radius` задаёт радиус скругления от 0 до 12 px.
- `UI lib` переключает библиотеку (раздел 2).
- `Auto Unlock Cursor` включён по умолчанию (раздел 3).
- Предупреждение о графике. При качестве 8 и выше пишет `it's okay`. Ниже 8 пишет, что фоновое размытие не работает и нужно использовать Fullscreen Blur. Шкала 1 до 10 берётся из настроек Roblox и обновляется при смене графики. Если прочитать её не удалось, показывается `unknown`.
- `Enable Blur` включает стеклянный режим. Фон окна становится прозрачным на 50%, а под окном появляется `Part` из стекла (`Transparency = 0.3`, без коллизии) по размеру окна. Парт лежит в `Workspace.CurrentCamera`, двигается и масштабируется вместе с окном и следует за камерой. Размытие строится на `DepthOfFieldEffect`, один на все окна.
- `Window Shadow` включает обычную тень. Её положение берётся из `Position` и `Size` окна, поэтому она не съезжает при разных инсетах.
- `Glass Darkness` включает тёмный оттенок стекла (`0.3`). Выключенное стекло почти прозрачное (`0.98`), размытие остаётся.
- `Glass Y Offset` сдвигает стекло по вертикали от −120 до 120 px. Он нужен, если на вашем мониторе стекло уехало вверх или вниз.
- Notice про баги после обновлений и про подстройку `Glass Y Offset`.
- `Fullscreen Blur` и `Fullscreen Blur Intensity` размывают весь экран через `Lighting.BlurEffect`.
- Раздел `Style`: список `Style` (раздел 16).
- Раздел `Window position`: `Keep Window On Screen`, строка с текущей зоной, `Show Safe Zone Grid` и кнопки `Move Zone Up/Down/Left/Right`, `Make Zone Bigger/Smaller`, `Reset Zone` (раздел 14). Настройки пишутся в общий конфиг сразу.
- Раздел `Streamer`: `Streamer Mode` и `Hidden Name` (раздел 15).

Configs

- Список `Config`, поле `Config name` и кнопки Load Config, Save Config, Delete Config, Refresh Config List (раздел 8.9).
- `Unload Script` вызывает `lib:Unload()`.

Методы для тех же настроек:

```lua
window:SetGlassEnabled(true)
window:SetShadowEnabled(false)
window:SetGlassDark(false)
window:SetGlassOffsetY(10)
```

Константы стекла (`GLASS_PART_TRANSPARENCY`, `GLASS_WINDOW_TRANSPARENCY`, `GLASS_DISTANCE`) лежат в начале `originlib.lua`.

Геометрию парта (размер, позицию, отсутствие коллизии) я проверил на эмуляторе API. Как стекло и размытие выглядят в самом Roblox, зависит от версии рендера и графики клиента, и я это в игре не проверял.

---

## 10. Вкладка настроек origin new

Вкладка `Settings` стоит последней в боковой панели. Тогглы этой вкладки не выключаются при выгрузке скрипта, а значения всех элементов сохраняются в конфиг (раздел 8.7). Разделы:

Interface

- `Menu Toggle Key` (по умолчанию RightControl).
- `Accent Color` меняет цвет обводки, свечения, тогглов, ползунков и активной вкладки.
- `UI Scale (%)` от 70 до 130.
- `Window Opacity (%)` от 40 до 100.
- `Allow Window Resize`.
- `Window Glow` включает и выключает свечение вокруг окна.
- `Language` задаёт язык описаний при наведении.

Glass

- `Enable Blur` включает стеклянный режим.
- `Glass Darkness` включает тёмный оттенок стекла.
- `Glass Y Offset` сдвигает стекло по вертикали.
- Предупреждение о том, что стеклу нужна графика 8 и выше.

Style

- Список `Style` (раздел 16).

Window position

- `Keep Window On Screen`, строка с текущей зоной, `Show Safe Zone Grid`, кнопки `Move Zone Up/Down/Left/Right`, `Make Zone Bigger`, `Make Zone Smaller` и `Reset Zone` (раздел 14).

Streamer

- `Streamer Mode` и `Hidden Name` (раздел 15).

UI lib

- `UI lib` переключает библиотеку (раздел 2).

Behavior

- `Auto Unlock Cursor`.
- `Fullscreen Blur` и `Fullscreen Blur Intensity` (от 2 до 40).

Config

- `Auto Load / Save Settings` (ключ `autoloadme`).
- `Save Settings Now` пишет текущие значения в файл.
- `Load Settings Now` читает файл и применяет значения к элементам.
- `Unload Script` вызывает `lib:Unload()`.

---

## 11. Устройство и производительность

- Окно держит три подключения к `UserInputService` (`InputChanged`, `InputEnded`, `InputBegan`) и само раздаёт события слайдерам, цветовым пикерам и кейбиндам. Новые элементы подключений к сервису не добавляют.
- Кейбинды лежат в таблице `[KeyCode] -> {callback, ...}`, поэтому нажатие клавиши обрабатывается за одну выборку.
- Все подключения, которые пережили бы свой `Instance`, окно запоминает и отключает при `Unload`.
- Каждый пользовательский callback вызывается через `pcall`. Ошибка в одном не прерывает очистку.
- Проверка курсора на `RenderStepped` существует только пока открыто хотя бы одно окно.
- В шрифте Gotham нет многих символов Юникода, поэтому в интерфейсе только ASCII. Иконки origin new нарисованы рамками.

---

## 12. История изменений


**origin portable v1.0.** Первая версия `OriginPortable.lua` на основе origin new v1.5. Описание в разделе 17.
### origin new v1.5 и origin lib v5.9

- Стили: список `Style` в настройках, стили загружаются из `styles.lua` (Original и M3 Expressive). В origin new стиль меняется на лету (раздел 16).
- Ключ конфига `style`.

### origin new v1.4 и origin lib v5.8

- Безопасная зона окна: окно возвращается внутрь зоны, если его отпустили за краем. Зону можно двигать и менять по сетке 5% в настройках (раздел 14).
- Режим стримера: скрывает ник, @username и аватарку в origin new. В обеих библиотеках есть API для скриптов (раздел 15).
- Новые ключи конфига `keeponscreen`, `safezone`, `streamermode`, `streamername`.

### origin new v1.3 и origin lib v5.7

- Общий файл `functions.lua`: обе библиотеки скачивают его при запуске и добавляют его функции во вкладки (раздел 13).
- Новая функция `Tab:BindButton`: кнопка, которую можно нажать и которая срабатывает по привязанной клавише.
- В `functions.lua` версии 1.1 добавлены `ToggleBind`, `LoopToggle`, `ConfirmButton`, `TimedButton`, `CopyButton`, `Info`, `HumanoidSlider`, `SliderToggle` и `DropdownButton`.
- В origin lib у `Keybind` появились `SetKey` и параметр `onChange`. Клавиша `Unknown` показывается как `None`.

### origin new v1.2

- Крестик в заголовке спрашивает подтверждение. Кнопка Unload выгружает окно (или весь скрипт, если оно последнее), Cancel и клик мимо карточки закрывают вопрос.
- Кнопка скрытия по умолчанию использует `icons/view.png` из репозитория. Пока она качается или если загрузка не удалась, рисуется глаз.
- Тёмные png-значки с прозрачностью (ссылка или файл в workspace) перекрашиваются в белый при первой загрузке, дальше их красят цвета интерфейса: серый в покое, светлый у активной вкладки. Перекрашенная копия лежит в `OriginNew/icons` с суффиксом `_w.png`. Цветные и светлые значки не меняются. Отключить можно параметром окна `RecolorIcons = false`.

### origin new v1.1

- Исправлена ошибка `attempt to call a Instance value` при создании окна: поле `tab.Button` перекрывало метод `Tab:Button`, и вкладка настроек не достраивалась. Поле теперь называется `tab.TabButton`.
- Тогглы настроек не выключаются при `Unload` и не затирают конфиг.
- Конфиг `OriginNewGuiSettings.cfg`, строка `lib` в нём выбирает библиотеку для загрузчика.
- Акцент по умолчанию `#394F95`, подстройка логотипа, ручек и текста под любой акцент.
- Иконки (ассет, ссылка, файл), описания на нескольких языках, поиск по описанию с подсветкой.
- Контакты, меню more, кнопки "глаз", "минус", "крестик", свёрнутый режим.
- Стеклянный блюр, плавные слайдеры.
- Пресет автора скрипта (`Preset` в параметрах окна, `lib:SetPreset`), список конфигов в настройках: `preset by script` и свои конфиги в `OriginNew/configs`.
- Выпадающие списки умеют менять варианты на лету (`SetOptions`), у кнопок есть `Click()`, у окна есть `window.SettingsTab`.

### origin lib v5.6

- Выпадающий список `UI lib` в настройках, сообщение `Restart the script to enable other ui lib`, методы `GetUILib` и `SetUILib`.

### origin new v1.0

- Первая версия. Боковая панель вкладок, строка поиска, анимированная градиентная обводка, двухслойное свечение, аватар игрока в нижней части панели.
- Элементы совместимы по API с origin lib. Notify получил поле `Type`, Notice принимает строку типа.
- Круговая волна на кнопках, ползунок увеличивает ручку при перетаскивании.
- Стеклянного режима нет, методы стекла пустые.

### origin lib v5.5

- Тень съезжала вверх примерно на 58 px. Теперь она повторяет `Position` и `Size` окна.
- Положение стекла считается из `Position`, `Size` и области `ScreenGui`.
- Тоггл `Window Shadow` и метод `window:SetShadowEnabled`. Тень больше не скрывается при включённом стекле.
- Второй Notice в настройках.

### origin lib v5.4

- Тоггл `Glass Darkness`, слайдер `Glass Y Offset`.
- Предупреждение о качестве графики с порогом 8.
- Элемент `Tab:Notice`.

### origin lib v5.3

- Логика курсора переписана: свободный курсор не трогается, лок снимается только когда курсор закрыт, исходное состояние возвращается только если его меняла библиотека.
- Тоггл `Auto Unlock Cursor`, метод `SetCursorUnlock`.
- Тоггл `Enable Blur` и метод `window:SetGlassEnabled`.
- `Background Blur` и `Blur Intensity` переименованы в `Fullscreen Blur` и `Fullscreen Blur Intensity`.
- `ScreenGui` окна использует `IgnoreGuiInset = true`.

### origin lib v5.2

- Размытие всего экрана через `Lighting.BlurEffect` с настройкой силы.

### origin lib v5.1

- Новый стиль: тень и свечение, градиент шапки, круглые кнопки окна, индикатор активной вкладки, переключатель в форме таблетки, ползунок с круглой ручкой, HEX в пикере, анимированные списки.
- Тень скрывается вместе с окном. Юникод-символы заменены на ASCII, потому что в Gotham они отображались квадратами.
- Левый и правый Ctrl, Shift и Alt работают как одна клавиша. Пока окно открыто, курсор свободен.

### origin lib v5.0

- Несколько независимых окон, `window:OnUnload`, `window:Unload`, `lib:UnloadAll`.
- Элементы `Label`, `Divider`, `MultiDropdown`.
- Один набор подключений к `UserInputService` на окно, кейбинды через таблицу.
- Исправлены состояние `Toggle` при `Unload`, область нажатия `Slider`, отмена захвата в `Keybind`.
- Callback-и и `OnUnload`-функции обёрнуты в `pcall`. Демо-интерфейс больше не появляется при `loadstring`.

### origin lib v4.0

- Первая версия: базовые элементы, уведомления, вступительная плашка, вкладка настроек.

---

## 13. Общие функции (functions.lua)

Файл `functions.lua` общий для origin lib и origin new. При запуске каждая библиотека скачивает его и добавляет его функции во вкладки. Функцию, написанную в этом файле один раз, получают обе библиотеки, и скрипты работают одинаково после смены UI lib.

Ссылка зашита в начале блока `ОБЩИЕ ФУНКЦИИ` в обеих библиотеках (`FUNCTIONS_URL`). Заменить её без правки библиотеки можно через `getgenv().originLIB_Functions`: туда подходит ссылка, таблица с `Install` или сама функция `Install`.

Отрисовку элементов (Button, Toggle, Slider и остальные) в этот файл перенести нельзя. В origin lib и origin new они рисуются по-разному и опираются на внутренние помощники каждой библиотеки. В `functions.lua` живут функции, собранные из публичных методов вкладки. Так работает `BindButton`: он строит ряд через `Keybind` и кладёт поверх названия кнопку клика. Остальные функции собираются из `Toggle`, `Button`, `Slider`, `Label` и `Dropdown`.

### Функции из functions.lua

Во всех функциях в origin new название можно передать таблицей `{ Text, Icon, Desc }`, в origin lib берётся только текст. Функции можно вызывать на вкладке любой из двух библиотек.

`Tab:BindButton(text, defaultKey, callback, onChange)` кнопка, которую можно нажать мышью и которая срабатывает по клавише. Плашка справа показывает клавишу, без `defaultKey` там `None`. Возвращает `GetKey`, `SetKey`, `Click`.

`Tab:ToggleBind(text, default, callback, key, onChange)` переключатель и под ним ряд с клавишей, которая его переключает. Возвращает `SetState`, `IsOn`, `GetKey`, `SetKey`.

`Tab:LoopToggle(text, default, interval, fn, onChange)` переключатель, который вызывает `fn` каждые `interval` секунд (по умолчанию 0.1), пока он включён. Цикл останавливается при выключении и при Unload. Если `fn` падает с ошибкой, цикл останавливается, переключатель выключается, ошибка уходит в `warn`. Возвращает `SetState`, `IsOn`.

`Tab:ConfirmButton(text, callback, confirmText, timeout)` кнопка, которой нужно два нажатия подряд. После первого текст меняется на `confirmText`. Если второго нажатия нет за `timeout` секунд (по умолчанию 3), кнопка возвращается в исходный вид. Подходит для опасных действий. Возвращает `Click`.

`Tab:TimedButton(text, cooldown, callback)` кнопка с перезарядкой, в тексте идёт обратный отсчёт в секундах. Возвращает `Click`, `IsReady`.

`Tab:CopyButton(text, value)` копирует `value` в буфер обмена и показывает уведомление. `value` может быть строкой или функцией, возвращающей строку. Без `setclipboard` показывает уведомление об ошибке. Возвращает `Click`.

`Tab:Info(text, getter, interval)` строка вида `text: значение`, которая обновляется каждые `interval` секунд (по умолчанию 1). Если `getter` падает, показывается `?`. Возвращает `Update`, `Label`.

`Tab:HumanoidSlider(text, property, min, max, default)` ползунок, который меняет свойство `Humanoid` (`WalkSpeed`, `JumpPower`, `HipHeight` и другие) и применяет его заново после возрождения. Пока ползунок не тронут, значения игры не перезаписываются. Возвращает `Apply`.

`Tab:SliderToggle(text, min, max, default, enabled, callback)` переключатель и ползунок вместе. `callback(enabled, value)` вызывается при изменении любого из них. Возвращает `IsEnabled`, `GetValue`, `SetState`.

`Tab:DropdownButton(text, options, default, buttonText, callback)` список и кнопка под ним, кнопка вызывает `callback(выбранное)`. Возвращает `GetValue`, `Run`.

```lua
tab:ToggleBind("Fly", false, function(on) setFly(on) end, Enum.KeyCode.F)
tab:LoopToggle("Auto Farm", false, 0.2, function() farmOnce() end)
tab:ConfirmButton("Reset progress", resetProgress)
tab:TimedButton("Heal", 10, healPlayer)
tab:CopyButton("Copy user id", function() return game.Players.LocalPlayer.UserId end)
tab:Info("Position", function() return tostring(hrp.Position) end, 0.5)
tab:HumanoidSlider("WalkSpeed", "WalkSpeed", 16, 120, 16)
tab:SliderToggle("Aim FOV", 10, 300, 90, false, function(on, fov) setAim(on, fov) end)
tab:DropdownButton("Place", { "Spawn", "Shop" }, "Spawn", "Teleport", function(place) tp(place) end)
```

Правила для новых функций:

- Использовать только публичные методы вкладки и свойства Instance.
- Если у библиотеки уже есть метод с таким именем, остаётся метод библиотеки.
- Файл возвращает таблицу с `Install(api)`. В `api` есть `lib`, `Name`, `Version`, `Tab`, `Window` и `safeCall`.

Проверить результат можно после запуска: `lib.Functions.Defined` содержит список добавленных функций, `lib:LoadFunctions(источник)` загружает файл повторно. Если файл не скачался, библиотека пишет предупреждение и работает без общих функций.

---

## 14. Безопасная зона окна

Безопасная зона это прямоугольник на экране, внутри которого должно лежать окно. Если окно отпустили за его краем, оно плавно возвращается внутрь. Зона задаётся в процентах экрана с шагом 5: `x` и `y` задают левый верхний угол, `w` и `h` задают размер. Минимальный размер 30. По умолчанию зона занимает весь экран (`0,0,100,100`), то есть окно не уходит за край.

Окно возвращается после перетаскивания, после изменения размера, при изменении размера экрана, а в origin new ещё и масштаба, при разворачивании из свёрнутого вида и при открытии. Если окно больше зоны, оно встаёт по центру зоны.

В настройках, раздел `Window position`:

- `Keep Window On Screen` включает и выключает возврат. Выключенный возврат оставляет окно там, где его бросили.
- Строка `Safe zone: left ..., top ..., size ...` показывает текущую зону.
- `Show Safe Zone Grid` рисует на экране сетку 5%. Яркая рамка это зона, затемнённое вокруг лежит вне зоны. Сетка лежит позади окна и не перехватывает мышь.
- Кнопки `Move Zone Up`, `Down`, `Left`, `Right` двигают зону на одну клетку сетки. `Make Zone Bigger` и `Make Zone Smaller` меняют размер на клетку от левого верхнего угла. `Reset Zone` возвращает весь экран. После каждой кнопки сетка показывается на 2.5 секунды.

Значения пишутся в общий конфиг (`keeponscreen`, `safezone`, раздел 8.7). В origin new они подчиняются `autoloadme` и попадают в именованные конфиги и пресеты. В origin lib они пишутся в файл сразу и читаются при создании окна.

Методы окна, одинаковые в обеих библиотеках:

```lua
window:SetKeepOnScreen(true)
window:SetSafeZone(10, 10, 80, 80)   -- x, y, w, h в процентах, значения прилипают к сетке
window:MoveSafeZone(1, 0)            -- на клетку вправо, отрицательные числа влево и вверх
window:ResizeSafeZone(-1, -1)        -- на клетку меньше
window:ResetSafeZone()
window:ShowSafeZone(true)            -- постоянная сетка
window:FlashSafeZone(2.5)            -- сетка на несколько секунд
window:KeepOnScreen()                -- вернуть окно в зону прямо сейчас
local x, y, w, h = window:GetSafeZone()
```

Пресет автора скрипта (только origin new) может задать зону ключами `keeponscreen` и `safezone`, например `Preset = { safezone = "5,5,90,90" }`.

---

## 15. Режим стримера

Режим стримера скрывает данные игрока в меню. В origin new он заменяет ник на скрытое имя (по умолчанию `Streamer`), `@username` на `@hidden` и убирает аватарку, на её месте остаётся знак вопроса. Режим общий для всех окон. Включить его можно в настройках, раздел `Streamer`. Там же поле `Hidden Name` меняет скрытое имя.

В origin lib в меню нет ника и аватарки, поэтому режим там не меняет внешний вид окна. Он работает как флаг для скриптов, одинаковый с origin new.

API работает в обеих библиотеках:

```lua
lib:SetStreamerMode(true)
lib:GetStreamerMode()                 -- true или false
lib:SetStreamerName("Ghost")          -- пустая строка возвращает "Streamer"
lib:GetStreamerName()
local off = lib:OnStreamerMode(function(on) print("streamer:", on) end)
off()                                 -- отписка
lib:Mask(player.Name)                 -- скрытое имя в режиме стримера, иначе исходный текст
lib:Mask(player.Name, "hidden")       -- со своей заменой
```

`Mask` нужен скриптам, которые сами показывают ник, например в строке `Info` или в уведомлении. Библиотека не может скрыть ник в том, что рисует игра, или в том, что вы выводите сами без `Mask`.

Ключи конфига `streamermode` и `streamername` описаны в разделе 8.7. Значение из конфига применяет первое созданное окно, следующие окна показывают то, что уже включено.

---

## 16. Стили (styles.lua)

Стиль задаёт оформление меню: цвета, скругления, толщину рамок и анимации. Выбор лежит в настройках, список `Style`. В списке два стиля:

- `Original` это нынешнее тёмное оформление с тонкими рамками.
- `M3 Expressive` это тональные поверхности в духе Material 3, крупные скругления, рамки в два раза тоньше и пружинящая анимация (`Back`, на 15% медленнее).

Стили лежат в файле `styles.lua`. При запуске библиотека скачивает его (ссылка `STYLES_URL` в блоке `СТИЛИ` каждой библиотеки, как у `functions.lua`) и показывает все стили из файла. Если файл не скачался, остаётся встроенный `Original`. Ссылку можно заменить через `getgenv().originLIB_Styles`, туда подходит ссылка или готовая таблица `{ Order, Styles }`. Выбранный стиль хранится в конфиге (ключ `style`), общий для обеих библиотек. Неизвестный стиль в конфиге заменяется на `Original`.

Что меняется на лету:

- В origin new стиль применяется сразу ко всем окнам. Цвета палитры заменяются у всех уже созданных элементов, радиусы и толщина рамок пересчитываются, новые элементы создаются сразу в выбранном стиле. Цвета, которых нет в палитре (акцент, цвета уведомлений), стиль не трогает.
- В origin lib стиль задаёт три цвета темы (`Background`, `TopBar`, `Element`) и радиус скругления из блока `Lib`. Это те же значения, что меняют цветовые пикеры и слайдер `Corner Radius` в настройках. Пикеры после смены стиля продолжают показывать прежние цвета, пока их не тронуть. Стиль применяется к окнам со вкладкой настроек.

Как добавить свой стиль. Допишите его в `Styles` и в `Order` внутри `styles.lua`, библиотеки трогать не нужно:

```lua
["My Style"] = {
    Description = "Короткое описание",
    Colors = { Bg = "#101010", Card = "#1A1A1A" },   -- пропущенные ключи берутся из Original
    Radius = { Scale = 1.2, Add = 0, From = 4, Max = 24 },
    Stroke = { Scale = 1 },
    Motion = { Speed = 1, Easing = "Quint", Direction = "Out" },
    Lib = { Background = "#101010", TopBar = "#181818", Element = "#202020", CornerRadius = 8 },
},
```

| Блок | Поля |
|---|---|
| `Colors` | `Bg`, `Panel`, `Card`, `CardHover`, `Field`, `Stroke`, `StrokeHi`, `Text`, `SubText`, `Dim`, `Off`, `Success`, `Warning`, `Error`. Цвета строкой hex. Внутри стиля цвета не должны повторяться, иначе при переключении два вида элементов могут слиться |
| `Radius` | `Scale` множитель (0 до 4), `Add` добавка в px (−10 до 20), `From` радиусы меньше не меняются, `Max` предел роста (4 до 60). Радиусы от 99 (круги) не меняются |
| `Stroke` | `Scale` множитель толщины рамок палитры (0 убирает рамки, 0 до 3). Белые рамки окна и курсоров не меняются |
| `Motion` | `Speed` множитель длительности (0.3 до 3), `Easing` имя `Enum.EasingStyle`, `Direction` имя `Enum.EasingDirection`. `Easing` применяется к анимациям, у которых библиотека не задаёт свой тип |
| `Lib` | `Background`, `TopBar`, `Element` hex, `CornerRadius` от 0 до 12 |

Файл содержит только данные, без функций.

API, одинаковое в обеих библиотеках:

```lua
lib:GetStyles()                       -- список имён
lib:GetStyle()                        -- текущий
lib:SetStyle("M3 Expressive")         -- true, если стиль найден
local off = lib:OnStyleChange(function(name) print("style:", name) end)
lib:RegisterStyle("Mine", { Colors = {...} })   -- добавить стиль из скрипта
lib:LoadStyles(url или таблица)       -- загрузить ещё один файл со стилями
```

Пресет автора скрипта (origin new) может задать стиль: `Preset = { style = "M3 Expressive" }`.

Как стили выглядят в самом Roblox, я не проверял: в эмуляторе проверена только логика (замена цветов, радиусов, рамок и анимаций).

## 17. OriginPortable

`OriginPortable.lua` это копия origin new для встраивания в свои скрипты. Оформление, стили, режим стримера, описания при наведении и `functions.lua` те же. Боковой панели, списка вкладок, поиска и футера с игроком нет. Размер, позицию и раскладку задаёт скрипт.

```lua
local portable = loadstring(game:HttpGet("https://raw.githubusercontent.com/lexabrizhedstruykami/scripts/main/screenlib/OriginPortable.lua"))()
local window = portable:Window({ Title = "My Script", Size = { 440, 320 }, Position = "topright" })
local main = window:Panel({ Title = "Main", Size = { 1, 1 } })
main:Toggle("Auto Farm", false, function(on) print(on) end)
```

Готовые примеры лежат в `example_portable.lua` и `example_parkour.lua`.

### Параметры окна

| Параметр | Значение |
|---|---|
| `Title` | Заголовок в верхней панели |
| `Size` | `{ w, h }`, `Vector2` или `UDim2` в пикселях. По умолчанию 560 x 380 |
| `MinSize` | Минимальный размер при ресайзе, по умолчанию 240 x 160 |
| `Position` | `"center"`, `"top"`, `"bottom"`, `"left"`, `"right"`, `"topleft"`, `"topright"`, `"bottomleft"`, `"bottomright"`, `UDim2` или `{ x, y }` для левого верхнего угла |
| `Mode` | `"portrait"` или `"landscape"`. Задаёт размер, позицию и раскладку по умолчанию. Portrait это окно 380 x 520 справа со списком в одну колонку. Landscape это окно 560 x 260 снизу с сеткой в две колонки. Свои `Size`, `Position` и `Layout` перекрывают режим |
| `SettingsKey` | Клавиша, которая открывает окно сразу на настройках и закрывает их повторным нажатием, например `Enum.KeyCode.M` |
| `Draggable`, `Resizable` | `false` запрещает перетаскивание или ресайз, в том числе из настроек |
| `Buttons` | `{ Close, Minimize, Hide, Settings }`, каждый `true` или `false` |
| `Icon`, `HideIcon`, `SettingsIcon` | Иконки. Для шестерёнки по умолчанию `icons/setting.png` |
| `DisableSettings` | Убирает шестерёнку и страницу настроек |
| `Preset`, `RecolorIcons` | Как в origin new |

Кнопки в верхней панели выстраиваются справа налево в порядке Close, Minimize, Hide, Settings. Скрытая кнопка не оставляет дыру.

### Шестерёнка и настройки

Шестерёнка открывает страницу настроек поверх окна. Второе нажатие возвращает прежнюю страницу. Иконка берётся из `icons/setting.png`, перекрашивается в белый и тонируется под тему. Пока иконка грузится, рисуется кольцо с точкой.

В настройках остались клавиша меню, акцент, масштаб, прозрачность, свечение, язык описаний, стиль, пара пунктов безопасной зоны, режим стримера и имя для него, автоматическое снятие блокировки курсора, автосохранение, кнопки Save и Load и выгрузка скрипта. Стекло, полноэкранный блюр, выбор библиотеки, ресайз и конфиги из списка вырезаны. Файл настроек `OriginPortableGuiSettings.cfg`, иконки лежат в `OriginPortable/icons`.

Методы: `window:OpenSettings(state)`, `window:ToggleSettings()`, `window:IsSettingsOpen()`, `window:SetSettingsIcon(spec, tint)`.

### Вкладки, панели и раскладка

Числа от 0 до 1 в `Size`, `Pos` и `Width` считаются долями, остальные пикселями. Ровно один пиксель задавайте через `UDim2`.

`window:Tab({ Name, Layout, Columns, Gap, Padding })` создаёт страницу. Вкладок в интерфейсе нет, поэтому видна первая созданная, остальные открываются через `tab.Activate()`. Раскладка страницы бывает трёх видов.

| Layout | Что делает |
|---|---|
| `list` | Элементы идут друг под другом на всю ширину. По умолчанию |
| `grid` | Элементы идут рядами по `Columns` колонок с отступом `Gap` |
| `free` | Элементы стоят там, где указано в `Pos` и `Size` |

`tab:Panel({ Title, Pos, Size, Width, Height, Layout, Columns, Gap, Scroll, Padding, Background, Order })` создаёт рамку с заголовком. Внутри работают все элементы, `BindButton` и остальное из `functions.lua`. Если высота не задана, панель в списке растёт по содержимому. Если задан размер, внутри включается прокрутка, её можно отключить через `Scroll = false`. Панели можно вкладывать друг в друга.

`window:Panel(...)` кладёт панель на первую вкладку. Когда вкладок ещё нет, создаётся свободная вкладка Main. `window:Canvas()` отдаёт её контейнер, туда можно положить свои Instance.

### Положение элемента

Элемент ставится через таблицу в названии или через `At`.

```lua
panel:Button({ Text = "Go", Pos = { 10, 40 }, Size = { 120, 32 } }, callback)
panel:At({ 10, 80 }, { 200, 30 }):Toggle("Speed", false, callback)
panel:At({ Width = 0.5, Height = 50, Order = 3 }):Slider("Range", 5, 50, 20, callback)
```

В таблице работают поля `Pos`, `Size`, `Width`, `Height`, `Order`, `ZIndex` и `Anchor`. `Paragraph`, `Section`, `Label`, `Divider` и `Notice` принимают положение только через `At`. Положение действует на один следующий элемент.

### Размер и позиция на лету

`window:SetSize(w, h)` меняет размер с учётом `MinSize`. `window:SetPosition(spec)` принимает те же значения, что параметр `Position`. `window:GetSize()` возвращает ширину и высоту. `window:SetButtons({ Minimize = false })` прячет кнопки и пересобирает ряд.

### Что не проверено

Библиотека прошла тесты на эмуляторе Roblox API, в самой игре её ещё никто не запускал. Внешний вид панелей, раскладка сеткой и перекраска иконки шестерёнки проверены только по логике.
