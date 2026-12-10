-- LYNACY Config Server
-- Помести этот обычный Script в ServerScriptService.
-- Для сохранения в опубликованной игре включи Game Settings > Security > Enable Studio Access to API Services (для тестов в Studio).

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local STORE = DataStoreService:GetDataStore("LYNACY_UserConfigs_v1")
local REMOTE_NAME = "LYNACYConfigRemote"
local MAX_CONFIGS_PER_PLAYER = 20
local MAX_NAME_LENGTH = 24

local remote = ReplicatedStorage:FindFirstChild(REMOTE_NAME)
if remote and not remote:IsA("RemoteFunction") then
    remote:Destroy()
    remote = nil
end
if not remote then
    remote = Instance.new("RemoteFunction")
    remote.Name = REMOTE_NAME
    remote.Parent = ReplicatedStorage
end

local function cleanName(value)
    if typeof(value) ~= "string" then return nil end
    local name = string.gsub(value, "^%s*(.-)%s*$", "%1")
    local length = utf8.len(name)
    if not length or length < 1 or length > MAX_NAME_LENGTH then return nil end
    if string.find(name, "[%c]") then return nil end
    return name
end

local function boundedNumber(value, minimum, maximum, fallback)
    if typeof(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then
        return fallback
    end
    return math.clamp(value, minimum, maximum)
end

local function boolOr(value, fallback)
    if typeof(value) == "boolean" then return value end
    return fallback
end

local function sanitizeConfig(raw)
    if typeof(raw) ~= "table" then return nil end
    local theme = typeof(raw.theme) == "table" and raw.theme or {}
    local modes = {Head = true, Torso = true, HumanoidRootPart = true, Random = true}
    local mode = modes[raw.aimPartMode] and raw.aimPartMode or "Head"

    return {
        version = 1,
        theme = {
            r = boundedNumber(theme.r, 0, 1, 0.54),
            g = boundedNumber(theme.g, 0, 1, 0.17),
            b = boundedNumber(theme.b, 0, 1, 0.89)
        },
        espEnabled = boolOr(raw.espEnabled, false),
        enemyOnlyESP = boolOr(raw.enemyOnlyESP, false),
        showESPBoxes = boolOr(raw.showESPBoxes, true),
        showESPNames = boolOr(raw.showESPNames, true),
        showESPHealth = boolOr(raw.showESPHealth, true),
        showESPDistance = boolOr(raw.showESPDistance, true),
        showESPTagBackground = boolOr(raw.showESPTagBackground, true),
        aimEnabled = boolOr(raw.aimEnabled, false),
        triggerBotEnabled = boolOr(raw.triggerBotEnabled, false),
        ignoreWalls = boolOr(raw.ignoreWalls, false),
        holdTargetEnabled = boolOr(raw.holdTargetEnabled, false),
        teamCheckEnabled = boolOr(raw.teamCheckEnabled, true),
        bhopEnabled = boolOr(raw.bhopEnabled, false),
        strafeEnabled = boolOr(raw.strafeEnabled, false),
        spinEnabled = boolOr(raw.spinEnabled, false),
        fovRadius = boundedNumber(raw.fovRadius, 50, 600, 250),
        aimSmoothness = boundedNumber(raw.aimSmoothness, 0.05, 1, 0.2),
        bhopSpeedMultiplier = boundedNumber(raw.bhopSpeedMultiplier, 1, 10, 1.5),
        triggerDelay = boundedNumber(raw.triggerDelay, 0.05, 0.5, 0.15),
        spinSpeed = boundedNumber(raw.spinSpeed, 1, 30, 8),
        espMaxDistance = boundedNumber(raw.espMaxDistance, 50, 5000, 500),
        aimPartMode = mode,
        uiScale = boundedNumber(raw.uiScale, 0.5, 1.5, 1)
    }
end

local function readPlayerConfigs(userId)
    local data = STORE:GetAsync("u_" .. tostring(userId))
    if typeof(data) ~= "table" then return {} end
    return data
end

remote.OnServerInvoke = function(player, action, rawName, rawConfig)
    if not player or not player:IsA("Player") then
        return {ok = false, message = "Неверный игрок."}
    end

    if action == "list" then
        local ok, data = pcall(readPlayerConfigs, player.UserId)
        if not ok then
            warn("[LYNACY Config] List failed: " .. tostring(data))
            return {ok = false, message = "DataStore недоступен. Проверь настройки API Services."}
        end
        local names = {}
        for name in pairs(data) do
            if typeof(name) == "string" then table.insert(names, name) end
        end
        table.sort(names, function(a, b) return string.lower(a) < string.lower(b) end)
        return {ok = true, names = names}
    end

    local name = cleanName(rawName)
    if not name then
        return {ok = false, message = "Название: от 1 до 24 символов, без переносов строк."}
    end

    if action == "save" then
        local clean = sanitizeConfig(rawConfig)
        if not clean then
            return {ok = false, message = "Неверные данные конфига."}
        end
        local tooMany = false
        local ok, result = pcall(function()
            return STORE:UpdateAsync("u_" .. tostring(player.UserId), function(old)
                tooMany = false
                old = typeof(old) == "table" and old or {}
                if old[name] == nil then
                    local count = 0
                    for _ in pairs(old) do count += 1 end
                    if count >= MAX_CONFIGS_PER_PLAYER then
                        tooMany = true
                        return old
                    end
                end
                old[name] = clean
                return old
            end)
        end)
        if not ok then
            warn("[LYNACY Config] Save failed: " .. tostring(result))
            return {ok = false, message = "Не удалось записать конфиг в DataStore."}
        end
        if tooMany then
            return {ok = false, message = "Лимит: не больше " .. tostring(MAX_CONFIGS_PER_PLAYER) .. " конфигов."}
        end
        return {ok = true}
    end

    if action == "load" then
        local ok, data = pcall(readPlayerConfigs, player.UserId)
        if not ok then
            warn("[LYNACY Config] Load failed: " .. tostring(data))
            return {ok = false, message = "Не удалось прочитать DataStore."}
        end
        local config = data[name]
        if typeof(config) ~= "table" then
            return {ok = false, message = "Конфиг «" .. name .. "» не найден."}
        end
        return {ok = true, config = sanitizeConfig(config)}
    end

    if action == "delete" then
        local deleted = false
        local ok, data = pcall(function()
            return STORE:UpdateAsync("u_" .. tostring(player.UserId), function(old)
                old = typeof(old) == "table" and old or {}
                if old[name] ~= nil then
                    old[name] = nil
                    deleted = true
                end
                return old
            end)
        end)
        if not ok then
            warn("[LYNACY Config] Delete failed: " .. tostring(data))
            return {ok = false, message = "Не удалось удалить конфиг."}
        end
        local names = {}
        for savedName in pairs(data or {}) do
            if typeof(savedName) == "string" then table.insert(names, savedName) end
        end
        table.sort(names, function(a, b) return string.lower(a) < string.lower(b) end)
        return {ok = true, deleted = deleted, names = names}
    end

    return {ok = false, message = "Неизвестная команда."}
end
