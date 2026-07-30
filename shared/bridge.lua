-- Small compatibility layer so the rest of the code never has to care which
-- framework is running. Detection happens once when the resource starts.

Bridge = {
    name = nil, -- 'esx' | 'qb' | 'qbox'
    core = nil,
}

local function resolve()
    local forced = Config.Framework
    local function started(res) return GetResourceState(res) == 'started' end

    if (forced == 'auto' or forced == 'esx') and started('es_extended') then
        Bridge.name = 'esx'
        Bridge.core = exports['es_extended']:getSharedObject()
    elseif (forced == 'auto' or forced == 'qbox') and started('qbx_core') then
        Bridge.name = 'qbox'
        -- qbx keeps GetCoreObject around for compatibility; fall back to the qb shim if needed
        local ok, core = pcall(function() return exports.qbx_core:GetCoreObject() end)
        Bridge.core = ok and core or (started('qb-core') and exports['qb-core']:GetCoreObject() or nil)
    elseif (forced == 'auto' or forced == 'qb') and started('qb-core') then
        Bridge.name = 'qb'
        Bridge.core = exports['qb-core']:GetCoreObject()
    end
end

resolve()

-- Depending on the ensure order a framework can come up after us. Keep retrying for a few
-- seconds instead of giving up on the first tick.
if not Bridge.name then
    CreateThread(function()
        local tries = 0
        while not Bridge.name and tries < 50 do
            Wait(200)
            resolve()
            tries = tries + 1
        end
        if not Bridge.name then
            print('^3[jrmy_armory]^7 no supported framework detected (es_extended / qb-core / qbx_core). Check your ensure order.')
        end
    end)
end

-- Translate a key for a given language, with optional string.format arguments.
function Bridge.T(lang, key, ...)
    local dict = Locales[lang] or Locales[Config.Locale] or Locales['en']
    local str = (dict and dict[key]) or (Locales['en'] and Locales['en'][key]) or key
    if select('#', ...) > 0 then
        return string.format(str, ...)
    end
    return str
end
