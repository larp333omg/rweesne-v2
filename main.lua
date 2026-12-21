-- RWEESNE v2 — точка входа для executor'а.
-- Загружает собранный бандл из репозитория larp333omg/MyPrivateee.
-- Если executor не поддерживает HttpGet/loadstring, запустите dist/rweesne-v2.lua напрямую.

local SOURCE = "https://raw.githubusercontent.com/larp333omg/MyPrivateee/main/dist/rweesne-v2.lua"

local ok, script = pcall(function()
    return game:HttpGet(SOURCE)
end)

if not ok or type(script) ~= "string" or script == "" then
    warn("[RWEESNE v2] Не удалось загрузить бандл: " .. tostring(script))
    return
end

local chunk, err = loadstring(script, "RWEESNE_v2")
if not chunk then
    warn("[RWEESNE v2] Ошибка компиляции: " .. tostring(err))
    return
end

chunk()
