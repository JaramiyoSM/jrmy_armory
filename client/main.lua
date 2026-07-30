local isOpen = false

Bridge.lang = GetResourceKvpString('jrmy_armory:lang') or Config.Locale

local function notify(ntype, msg)
    if Bridge.name == 'esx' and Bridge.core then
        Bridge.core.ShowNotification(msg)
    elseif (Bridge.name == 'qb' or Bridge.name == 'qbox') and Bridge.core and Bridge.core.Functions and Bridge.core.Functions.Notify then
        Bridge.core.Functions.Notify(msg, ntype)
    else
        SetNotificationTextEntry('STRING')
        AddTextComponentSubstringPlayerName(msg)
        DrawNotification(false, true)
    end
end

local function currentWeaponHash()
    local ped = PlayerPedId()
    local found, hash = GetCurrentPedWeapon(ped, true)
    if found and hash ~= `WEAPON_UNARMED` then
        return hash
    end
    return nil
end

-- Snapshot of the weapon the player is holding, used by the customize tab.
local function describeCurrent()
    local hash = currentWeaponHash()
    if not hash then return { weapon = false } end

    local ped = PlayerPedId()
    local label
    for _, w in ipairs(Config.Weapons) do
        if GetHashKey(w.name) == hash then label = w.label break end
    end

    local components = {}
    if Config.EnableComponents then
        for _, c in ipairs(Config.Components) do
            local ch = GetHashKey(c.name)
            if DoesWeaponTakeWeaponComponent(hash, ch) then
                components[#components + 1] = {
                    name = c.name,
                    label = c.label,
                    kind = c.kind,
                    active = HasPedGotWeaponComponent(ped, hash, ch),
                }
            end
        end
    end

    return {
        weapon = true,
        label = label or 'Weapon',
        tint = Config.EnableTints and GetPedWeaponTintIndex(ped, hash) or -1,
        components = components,
    }
end

local function openPanel(session)
    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        locale = Bridge.lang,
        session = session,
        config = {
            categories = Config.Categories,
            weapons = Config.Weapons,
            skins = Config.Skins,
            tints = Config.EnableTints and Config.Tints or {},
            images = Config.Images,
            flags = {
                tints = Config.EnableTints,
                components = Config.EnableComponents,
            },
        },
    })
end

local function closePanel()
    isOpen = false
    SetNuiFocus(false, false)
end

RegisterNetEvent('jrmy_armory:cl:open', function(payload)
    if not payload or not payload.granted then return end
    openPanel(payload)
end)

RegisterNetEvent('jrmy_armory:cl:giveWeapon', function(weapon, ammo)
    local ped = PlayerPedId()
    -- last arg puts it straight in hand so "equip" is immediate
    GiveWeaponToPed(ped, GetHashKey(weapon), ammo or 0, false, true)
end)

RegisterNetEvent('jrmy_armory:cl:adminList', function(rows)
    SendNUIMessage({ action = 'adminList', rows = rows or {} })
end)

RegisterNetEvent('jrmy_armory:cl:notify', function(ntype, key, args)
    notify(ntype, Bridge.T(Bridge.lang, key, table.unpack(args or {})))
end)

-- Opening
RegisterCommand(Config.Command, function()
    if isOpen then return end
    TriggerServerEvent('jrmy_armory:sv:open')
end, false)

if Config.OpenKey ~= '' then
    RegisterKeyMapping(Config.Command, 'Open the weapon panel', 'keyboard', Config.OpenKey)
end

-- NUI callbacks
RegisterNUICallback('close', function(_, cb)
    closePanel()
    cb('ok')
end)

RegisterNUICallback('giveWeapon', function(data, cb)
    if data and data.weapon then
        TriggerServerEvent('jrmy_armory:sv:giveWeapon', data.weapon)
    end
    cb('ok')
end)

RegisterNUICallback('refill', function(data, cb)
    local ped = PlayerPedId()
    local hash = data and data.weapon and GetHashKey(data.weapon) or currentWeaponHash()
    if not hash or not HasPedGotWeapon(ped, hash, false) then
        cb({ ok = false })
        return
    end
    local _, maxAmmo = GetMaxAmmo(ped, hash)
    local amount = (maxAmmo and maxAmmo > 0) and maxAmmo or Config.RefillAmount
    SetPedAmmo(ped, hash, amount)
    cb({ ok = true })
end)

RegisterNUICallback('getCurrent', function(_, cb)
    cb(describeCurrent())
end)

RegisterNUICallback('setTint', function(data, cb)
    local hash = currentWeaponHash()
    if hash and data and data.index ~= nil then
        SetPedWeaponTintIndex(PlayerPedId(), hash, data.index)
    end
    cb('ok')
end)

RegisterNUICallback('toggleComponent', function(data, cb)
    local ped = PlayerPedId()
    local hash = currentWeaponHash()
    if hash and data and data.component then
        local ch = GetHashKey(data.component)
        if data.add then
            GiveWeaponComponentToPed(ped, hash, ch)
        else
            RemoveWeaponComponentFromPed(ped, hash, ch)
        end
    end
    cb('ok')
end)

RegisterNUICallback('adminList', function(_, cb)
    TriggerServerEvent('jrmy_armory:sv:adminList')
    cb('ok')
end)

RegisterNUICallback('grant', function(data, cb)
    if data and data.target then
        TriggerServerEvent('jrmy_armory:sv:grant', tostring(data.target), data.weapons or 'all')
    end
    cb('ok')
end)

RegisterNUICallback('revoke', function(data, cb)
    if data and data.license then
        TriggerServerEvent('jrmy_armory:sv:revoke', data.license)
    end
    cb('ok')
end)

RegisterNUICallback('saveLang', function(data, cb)
    if data and (data.lang == 'en' or data.lang == 'es') then
        Bridge.lang = data.lang
        SetResourceKvp('jrmy_armory:lang', data.lang)
    end
    cb('ok')
end)

-- Safety: drop focus if the resource stops while the panel is open.
AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and isOpen then
        SetNuiFocus(false, false)
    end
end)
