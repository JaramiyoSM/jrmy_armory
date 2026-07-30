local access = {}        -- src -> { all = bool, list = { [weapon] = true } } | false (checked, none)
local lastOpen = {}      -- src -> game time of last open request (cheap anti-spam)
local validWeapons = {}  -- weapon name -> true (everything the panel is allowed to hand out)

-- Build the set of weapons the panel knows about, so a tampered NUI can't ask for
-- something arbitrary.
local function buildValidWeapons()
    for _, w in ipairs(Config.Weapons) do
        validWeapons[w.name] = true
    end
    for _, group in ipairs(Config.Skins) do
        for _, v in ipairs(group.variants) do
            validWeapons[v.weapon] = true
        end
    end
end

local function getLicense(src)
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:sub(1, 8) == 'license:' then
            return id
        end
    end
    return nil
end

local function frameworkAdmin(src)
    if Bridge.name == 'esx' and Bridge.core then
        local xPlayer = Bridge.core.GetPlayerFromId(src)
        return xPlayer ~= nil and Config.AdminGroups[xPlayer.getGroup()] == true
    elseif (Bridge.name == 'qb' or Bridge.name == 'qbox') and Bridge.core and Bridge.core.Functions then
        local Player = Bridge.core.Functions.GetPlayer(src)
        if not Player then return false end
        for group in pairs(Config.AdminGroups) do
            if Bridge.core.Functions.HasPermission and Bridge.core.Functions.HasPermission(src, group) then
                return true
            end
        end
    end
    return false
end

local function isAdmin(src)
    if IsPlayerAceAllowed(src, 'jrmy_armory.admin') then return true end
    local ok, res = pcall(frameworkAdmin, src)
    return ok and res or false
end

local function notify(src, ntype, key, ...)
    TriggerClientEvent('jrmy_armory:cl:notify', src, ntype, key, { ... })
end

-- Reads the access row for a license and turns the stored weapon list into a lookup.
local function parseWeapons(raw)
    if not raw or raw == 'all' then
        return { all = true, list = {} }
    end
    local ok, decoded = pcall(json.decode, raw)
    if ok and type(decoded) == 'table' then
        local list = {}
        for _, name in ipairs(decoded) do list[name] = true end
        return { all = false, list = list }
    end
    -- Fail closed: an unreadable row grants nothing rather than everything.
    return { all = false, list = {} }
end

local function loadAccess(src, cb)
    -- Reuse the cached result; grant/revoke keep it in sync, drop clears it. This also
    -- means repeated open requests never hammer the database.
    if access[src] ~= nil then cb(access[src]); return end

    local license = getLicense(src)
    if not license then access[src] = false; cb(false); return end

    MySQL.single('SELECT weapons FROM jrmy_armory_access WHERE license = ?', { license }, function(row)
        access[src] = row and parseWeapons(row.weapons) or false
        cb(access[src])
    end)
end

-- A player can pull a weapon if they were granted "all", or it is in their picked list.
-- A picked list is always enforced, whatever else is configured.
local function canUse(src, weapon)
    local a = access[src]
    if not a then return false end
    if a.all then return true end
    return a.list[weapon] == true
end

-- Hands a weapon to the player. Most servers treat weapons as inventory items, so a plain
-- GiveWeaponToPed gets wiped by the inventory a frame later — that's why we go through the
-- framework first and only fall back to the native give when there is no item system.
local function giveTo(src, weapon, ammo)
    if Config.GiveMode ~= 'native' then
        local ok, done = pcall(function()
            if Bridge.name == 'esx' and Bridge.core then
                local xPlayer = Bridge.core.GetPlayerFromId(src)
                if xPlayer and xPlayer.addWeapon then xPlayer.addWeapon(weapon, ammo); return true end
            elseif Bridge.name == 'qbox' and GetResourceState('ox_inventory') == 'started' then
                exports.ox_inventory:AddItem(src, weapon:lower(), 1)
                return true
            elseif Bridge.name == 'qb' and Bridge.core and Bridge.core.Functions and Bridge.core.Functions.GetPlayer then
                local Player = Bridge.core.Functions.GetPlayer(src)
                if Player and Player.Functions and Player.Functions.AddItem then
                    Player.Functions.AddItem(weapon:lower(), 1, false)
                    return true
                end
            end
            return false
        end)
        if ok and done then return end
    end
    TriggerClientEvent('jrmy_armory:cl:giveWeapon', src, weapon, ammo)
end

-- Open request. Admins can always open (they need the admin tab even without a grant).
RegisterNetEvent('jrmy_armory:sv:open', function()
    local src = source
    local now = GetGameTimer()
    if lastOpen[src] and now - lastOpen[src] < 500 then return end
    lastOpen[src] = now

    local admin = isAdmin(src)

    loadAccess(src, function(a)
        local hasAccess = admin or (a ~= false)
        if not hasAccess then
            notify(src, 'error', 'no_access')
            TriggerClientEvent('jrmy_armory:cl:open', src, { granted = false })
            return
        end

        -- admins with no explicit row get an implicit "all" so they can test everything
        if admin and a == false then
            access[src] = { all = true, list = {} }
        end

        local payload = {
            granted = true,
            isAdmin = admin,
            whitelistOnly = not access[src].all,
            allowed = {},
        }
        if access[src] and not access[src].all then
            for name in pairs(access[src].list) do payload.allowed[#payload.allowed + 1] = name end
        end
        TriggerClientEvent('jrmy_armory:cl:open', src, payload)
    end)
end)

RegisterNetEvent('jrmy_armory:sv:giveWeapon', function(weapon)
    local src = source
    if type(weapon) ~= 'string' or not validWeapons[weapon] then
        notify(src, 'error', 'invalid_weapon')
        return
    end
    if access[src] == nil then
        -- cache was dropped (resource restart, late event); rebuild it once
        loadAccess(src, function()
            if canUse(src, weapon) then
                giveTo(src, weapon, Config.AmmoOnEquip)
            else
                notify(src, 'error', 'not_whitelisted')
            end
        end)
        return
    end
    if canUse(src, weapon) then
        giveTo(src, weapon, Config.AmmoOnEquip)
    else
        notify(src, 'error', 'not_whitelisted')
    end
end)

-- Admin: list current access rows.
RegisterNetEvent('jrmy_armory:sv:adminList', function()
    local src = source
    if not isAdmin(src) then notify(src, 'error', 'not_admin'); return end

    MySQL.query('SELECT license, label, weapons, granted_by, created_at FROM jrmy_armory_access ORDER BY created_at DESC', {}, function(rows)
        local out = {}
        for _, r in ipairs(rows or {}) do
            out[#out + 1] = {
                license = r.license,
                label = r.label,
                all = (r.weapons == 'all'),
                created_at = tostring(r.created_at),
                granted_by = r.granted_by,
            }
        end
        TriggerClientEvent('jrmy_armory:cl:adminList', src, out)
    end)
end)

-- Admin: grant access. Target can be an online server id or a raw license string.
RegisterNetEvent('jrmy_armory:sv:grant', function(target, weapons)
    local src = source
    if not isAdmin(src) then notify(src, 'error', 'not_admin'); return end
    if type(target) ~= 'string' or target == '' then notify(src, 'error', 'player_not_found'); return end

    local license, label, onlineId
    local asId = tonumber(target)
    if asId and GetPlayerName(asId) then
        license = getLicense(asId)
        label = GetPlayerName(asId)
        onlineId = asId
    elseif target:sub(1, 8) == 'license:' then
        license = target
        label = 'offline'
    end

    if not license then notify(src, 'error', 'player_not_found'); return end

    -- weapons: 'all' or an array of weapon names picked in the panel
    local stored = 'all'
    if type(weapons) == 'table' and #weapons > 0 then
        stored = json.encode(weapons)
    end

    local grantedBy = getLicense(src) or 'console'
    MySQL.update([[
        INSERT INTO jrmy_armory_access (license, weapons, label, granted_by)
        VALUES (?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE weapons = VALUES(weapons), label = VALUES(label), granted_by = VALUES(granted_by)
    ]], { license, stored, label, grantedBy }, function(affected)
        if affected == nil then notify(src, 'error', 'db_offline'); return end
        notify(src, 'success', 'access_granted', label)
        if onlineId then
            access[onlineId] = parseWeapons(stored)
            notify(onlineId, 'success', 'access_received')
        end
        -- refresh the requesting admin's list
        MySQL.query('SELECT license, label, weapons, granted_by, created_at FROM jrmy_armory_access ORDER BY created_at DESC', {}, function(rows)
            local out = {}
            for _, r in ipairs(rows or {}) do
                out[#out + 1] = { license = r.license, label = r.label, all = (r.weapons == 'all'), created_at = tostring(r.created_at), granted_by = r.granted_by }
            end
            TriggerClientEvent('jrmy_armory:cl:adminList', src, out)
        end)
    end)
end)

-- Admin: revoke access by license.
RegisterNetEvent('jrmy_armory:sv:revoke', function(license)
    local src = source
    if not isAdmin(src) then notify(src, 'error', 'not_admin'); return end
    if type(license) ~= 'string' or license == '' then return end

    MySQL.update('DELETE FROM jrmy_armory_access WHERE license = ?', { license }, function(affected)
        if affected == nil then notify(src, 'error', 'db_offline'); return end
        if affected == 0 then notify(src, 'error', 'no_such_access'); return end
        notify(src, 'success', 'access_revoked')

        -- if that license is online, drop their cached access and tell them
        for _, pid in ipairs(GetPlayers()) do
            local id = tonumber(pid)
            if getLicense(id) == license then
                access[id] = false
                notify(id, 'error', 'access_removed')
                break
            end
        end

        MySQL.query('SELECT license, label, weapons, granted_by, created_at FROM jrmy_armory_access ORDER BY created_at DESC', {}, function(rows)
            local out = {}
            for _, r in ipairs(rows or {}) do
                out[#out + 1] = { license = r.license, label = r.label, all = (r.weapons == 'all'), created_at = tostring(r.created_at), granted_by = r.granted_by }
            end
            TriggerClientEvent('jrmy_armory:cl:adminList', src, out)
        end)
    end)
end)

AddEventHandler('playerDropped', function()
    access[source] = nil
    lastOpen[source] = nil
end)

-- Console helper so owners can hand out full access without opening the DB:
--   armory:grant <serverId|license:xxx>
RegisterCommand('armory:grant', function(src, args)
    if src ~= 0 then return end -- console only
    local target = args[1]
    if not target then print('usage: armory:grant <serverId|license:xxx>'); return end

    local license, label = nil, 'console'
    local asId = tonumber(target)
    if asId and GetPlayerName(asId) then
        license = getLicense(asId)
        label = GetPlayerName(asId)
    elseif target:sub(1, 8) == 'license:' then
        license = target
    end
    if not license then print('^3[jrmy_armory]^7 pass an online server id or a full license: identifier'); return end

    MySQL.update([[
        INSERT INTO jrmy_armory_access (license, weapons, label, granted_by)
        VALUES (?, 'all', ?, 'console')
        ON DUPLICATE KEY UPDATE weapons = 'all', label = VALUES(label)
    ]], { license, label }, function(affected)
        if affected == nil then print('^1[jrmy_armory]^7 database error'); return end
        print(('^2[jrmy_armory]^7 access granted to %s'):format(license))
        if asId and GetPlayerName(asId) then access[asId] = { all = true, list = {} } end
    end)
end, true)

CreateThread(function()
    buildValidWeapons()

    -- Ensure the table exists so a fresh install works even if the SQL wasn't imported.
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `jrmy_armory_access` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `license` VARCHAR(64) NOT NULL,
            `weapons` LONGTEXT NOT NULL,
            `label` VARCHAR(64) DEFAULT NULL,
            `granted_by` VARCHAR(64) DEFAULT NULL,
            `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            UNIQUE KEY `license` (`license`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
end)
