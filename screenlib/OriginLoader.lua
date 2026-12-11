--[[
  OriginLoader v2.0
  Загружает ту библиотеку интерфейса, которую игрок выбрал в настройках
  ("UI lib" в настройках обеих библиотек).

  Откуда берётся выбор, по порядку
    1. строка "lib:origin lib" или "lib:origin new" в OriginNewGuiSettings.cfg
    2. файл originLIB_uilib.txt (старый формат)
    3. getgenv().originLIB_UILib
    4. origin lib по умолчанию

  Использование
    local lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/lexabrizhedstruykami/scripts/main/screenlib/OriginLoader.lua"))()
    local window = lib:Window({ Title = "My Hub" })

  Ссылки на библиотеки уже вписаны (репозиторий lexabrizhedstruykami/scripts,
  папка screenlib). Чтобы взять другие, задайте до загрузки
  getgenv().originLIB_Base = "https://.../screenlib/" или
  getgenv().originLIB_Sources = { ["origin new"] = "https://.../OriginNew.lua" }.

  Загрузчик пишет в консоль свою версию, выбранную библиотеку и её версию. Если
  в консоли нет строки "[OriginLoader] v2.0", у вас запущена старая копия
  загрузчика (GitHub raw кеширует файлы до пяти минут, к ссылке добавляется
  параметр, чтобы обойти кеш).
]]

local LOADER_VERSION = "2.0"
local BASE = "https://raw.githubusercontent.com/lexabrizhedstruykami/scripts/main/screenlib/"
pcall(function()
    local custom = getgenv().originLIB_Base
    if type(custom) == "string" and custom ~= "" then
        BASE = custom:sub(-1) == "/" and custom or (custom .. "/")
    end
end)

local SOURCES = {
    ["origin lib"] = BASE .. "originlib.lua",
    ["origin new"] = BASE .. "OriginNew.lua",
}

local DEFAULT = "origin lib"
local CFG_FILE = "OriginNewGuiSettings.cfg"
local LEGACY_FILE = "originLIB_uilib.txt"

pcall(function()
    local custom = getgenv().originLIB_Sources
    if type(custom) == "table" then
        for name, url in pairs(custom) do SOURCES[name] = url end
    end
end)

local function normalize(value)
    if type(value) ~= "string" then return nil end
    value = value:gsub("^%s+", ""):gsub("%s+$", ""):lower()
    return SOURCES[value] and value or nil
end

local choice, origin
pcall(function()
    if readfile and isfile and isfile(CFG_FILE) then
        for line in (readfile(CFG_FILE) .. "\n"):gmatch("(.-)\r?\n") do
            local key, value = line:match("^%s*([%w_]+)%s*:%s*(.-)%s*$")
            if key and key:lower() == "lib" then
                choice = normalize(value) or choice
                if choice then origin = CFG_FILE end
            end
        end
    end
end)
if not choice then
    pcall(function()
        if readfile and isfile and isfile(LEGACY_FILE) then
            choice = normalize(readfile(LEGACY_FILE))
            if choice then origin = LEGACY_FILE end
        end
    end)
end
if not choice then
    pcall(function()
        choice = normalize(getgenv().originLIB_UILib)
        if choice then origin = "getgenv" end
    end)
end
if not choice then
    choice = DEFAULT
    origin = "default"
end

-- game:HttpGet есть не везде. Если его нет, пробуем request/http_request.
local function download(url)
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 then return body end
    local req = (syn and syn.request) or request or http_request or (http and http.request)
    if req then
        local okReq, res = pcall(req, { Url = url, Method = "GET" })
        if okReq and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
            return res.Body
        end
    end
    error("download failed: " .. tostring(body), 0)
end

-- Параметр в ссылке не даёт получить из кеша старую копию файла.
local function bust(url)
    if url:find("?", 1, true) then return url end
    return url .. "?v=" .. tostring(os.time())
end

print("[OriginLoader] v" .. LOADER_VERSION)

local function fetchLib(name)
    print("[OriginLoader] " .. name .. " (from " .. tostring(origin) .. ") <- " .. tostring(SOURCES[name]))
    local ok, lib = pcall(function()
        local fn, compileError = (loadstring or load)(download(bust(SOURCES[name])))
        if not fn then error("compile error: " .. tostring(compileError), 0) end
        return fn()
    end)
    if not ok or type(lib) ~= "table" then
        warn("[OriginLoader] Could not load '" .. name .. "': " .. tostring(lib))
        return nil
    end
    if lib.Name and lib.Name ~= name then
        warn("[OriginLoader] The link for '" .. name .. "' returned '" .. tostring(lib.Name)
            .. "'. Check the SOURCES table.")
    end
    print("[OriginLoader] loaded " .. name .. " v" .. tostring(lib.Version))
    return lib
end

local lib = fetchLib(choice)
if not lib and choice ~= DEFAULT then
    warn("[OriginLoader] Falling back to '" .. DEFAULT .. "'.")
    origin = "fallback"
    lib = fetchLib(DEFAULT)
    if lib then
        warn("[OriginLoader] '" .. choice .. "' did not load, so '" .. DEFAULT .. "' is running instead.")
    end
end
if not lib then
    error("[OriginLoader] Library failed to load. Check the links in SOURCES.")
end

return lib
