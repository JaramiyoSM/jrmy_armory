Config = {}

-- Force a framework instead of auto-detecting it. Leave as 'auto' unless you run
-- something unusual. Accepted values: 'auto', 'esx', 'qb', 'qbox'.
Config.Framework = 'auto'

-- Default UI language. Players can still switch it in the panel and their choice
-- is remembered locally. 'en' or 'es'.
Config.Locale = 'es'

-- How the panel opens. The command is always registered; the key is optional and
-- can be rebound by each player from the FiveM settings menu (Key Bindings > FiveM).
Config.Command = 'armory'
Config.OpenKey = '' -- e.g. 'F6'. Empty means no default key.

-- Who can open the admin tab and hand out access. A player passes if they have the
-- ace 'jrmy_armory.admin' OR their framework group is listed here. The ace works on
-- every framework, so it is the safest option:
--   add_ace group.admin jrmy_armory.admin allow
Config.AdminGroups = {
    ['admin'] = true,
    ['superadmin'] = true,
    ['god'] = true,
}

-- Access is per license. When an admin grants someone, they either allow "all" (the
-- default — everything in the catalog and skins, i.e. weapons "sueltas") or pick a
-- specific list in the Admin tab. A picked list is always enforced, so there is no
-- global whitelist switch to set here.

-- Ammo handling.
Config.AmmoOnEquip = 250   -- rounds given when a weapon is equipped
Config.RefillAmount = 250  -- rounds added by the "refill" button (capped by the game)

-- How a weapon is handed over when a player equips one:
--   'auto'   - through the framework/inventory (ox_inventory, esx, qb items). Use this if
--              your server manages weapons as inventory items — the usual case.
--   'native' - spawn it straight into the player's hands, no inventory. Use this only if
--              your server does not treat weapons as items.
-- If clicking Equip seems to do nothing, your inventory is stripping native weapons: keep
-- 'auto'. Skin weapons must exist as items in your inventory for 'auto' to hand them over.
Config.GiveMode = 'auto'

-- Cosmetic tabs. Turn these off if you only want weapons + skins.
Config.EnableTints = true       -- native weapon tints (colors)
Config.EnableComponents = true  -- attachments (suppressor, scope, grip, clips...)

-- Weapon preview images. They are read straight from your inventory resource over
-- nui://, so nothing has to be copied into this resource. Point this at wherever the
-- images live; if one is missing the panel draws a colored silhouette instead, so it
-- never looks broken.
--   ox_inventory  -> resource 'ox_inventory', path 'web/images'   (lowercase names)
--   qb-inventory  -> resource 'qb-inventory', path 'html/images'  (lowercase names)
Config.Images = {
    resource = 'ox_inventory',
    path = 'web/images',
    ext = 'png',
    case = 'lower', -- 'lower' | 'upper' | 'asis' — match your image filenames
}

-- Base game weapons, grouped by category. Labels stay in English on purpose: weapon
-- names are proper nouns and most people expect them that way. Trim or extend freely.
Config.Categories = {
    { id = 'melee',    icon = 'melee' },
    { id = 'handguns', icon = 'pistol' },
    { id = 'smg',      icon = 'smg' },
    { id = 'shotguns', icon = 'shotgun' },
    { id = 'rifles',   icon = 'rifle' },
    { id = 'lmg',      icon = 'lmg' },
    { id = 'snipers',  icon = 'sniper' },
    { id = 'heavy',    icon = 'heavy' },
    { id = 'thrown',   icon = 'thrown' },
}

Config.Weapons = {
    -- melee
    { name = 'WEAPON_KNIFE',        label = 'Knife',            category = 'melee' },
    { name = 'WEAPON_BAT',          label = 'Bat',              category = 'melee' },
    { name = 'WEAPON_CROWBAR',      label = 'Crowbar',          category = 'melee' },
    { name = 'WEAPON_MACHETE',      label = 'Machete',          category = 'melee' },
    { name = 'WEAPON_HATCHET',      label = 'Hatchet',          category = 'melee' },
    { name = 'WEAPON_SWITCHBLADE',  label = 'Switchblade',      category = 'melee' },
    { name = 'WEAPON_NIGHTSTICK',   label = 'Nightstick',       category = 'melee' },
    { name = 'WEAPON_KNUCKLE',      label = 'Knuckle Duster',   category = 'melee' },

    -- handguns
    { name = 'WEAPON_PISTOL',       label = 'Pistol',           category = 'handguns' },
    { name = 'WEAPON_PISTOL_MK2',   label = 'Pistol Mk II',     category = 'handguns' },
    { name = 'WEAPON_COMBATPISTOL', label = 'Combat Pistol',    category = 'handguns' },
    { name = 'WEAPON_APPISTOL',     label = 'AP Pistol',        category = 'handguns' },
    { name = 'WEAPON_PISTOL50',     label = 'Pistol .50',       category = 'handguns' },
    { name = 'WEAPON_SNSPISTOL',    label = 'SNS Pistol',       category = 'handguns' },
    { name = 'WEAPON_HEAVYPISTOL',  label = 'Heavy Pistol',     category = 'handguns' },
    { name = 'WEAPON_VINTAGEPISTOL',label = 'Vintage Pistol',   category = 'handguns' },
    { name = 'WEAPON_REVOLVER',     label = 'Heavy Revolver',   category = 'handguns' },
    { name = 'WEAPON_REVOLVER_MK2', label = 'Revolver Mk II',   category = 'handguns' },
    { name = 'WEAPON_CERAMICPISTOL',label = 'Ceramic Pistol',   category = 'handguns' },
    { name = 'WEAPON_STUNGUN',      label = 'Stun Gun',         category = 'handguns' },

    -- smg
    { name = 'WEAPON_MICROSMG',     label = 'Micro SMG',        category = 'smg' },
    { name = 'WEAPON_SMG',          label = 'SMG',              category = 'smg' },
    { name = 'WEAPON_SMG_MK2',      label = 'SMG Mk II',        category = 'smg' },
    { name = 'WEAPON_ASSAULTSMG',   label = 'Assault SMG',      category = 'smg' },
    { name = 'WEAPON_COMBATPDW',    label = 'Combat PDW',       category = 'smg' },
    { name = 'WEAPON_MACHINEPISTOL',label = 'Machine Pistol',   category = 'smg' },
    { name = 'WEAPON_MINISMG',      label = 'Mini SMG',         category = 'smg' },

    -- shotguns
    { name = 'WEAPON_PUMPSHOTGUN',    label = 'Pump Shotgun',     category = 'shotguns' },
    { name = 'WEAPON_PUMPSHOTGUN_MK2',label = 'Pump Shotgun Mk II',category = 'shotguns' },
    { name = 'WEAPON_SAWNOFFSHOTGUN', label = 'Sawed-Off Shotgun',category = 'shotguns' },
    { name = 'WEAPON_ASSAULTSHOTGUN', label = 'Assault Shotgun',  category = 'shotguns' },
    { name = 'WEAPON_HEAVYSHOTGUN',   label = 'Heavy Shotgun',    category = 'shotguns' },
    { name = 'WEAPON_COMBATSHOTGUN',  label = 'Combat Shotgun',   category = 'shotguns' },

    -- rifles
    { name = 'WEAPON_ASSAULTRIFLE',     label = 'Assault Rifle',      category = 'rifles' },
    { name = 'WEAPON_ASSAULTRIFLE_MK2', label = 'Assault Rifle Mk II',category = 'rifles' },
    { name = 'WEAPON_CARBINERIFLE',     label = 'Carbine Rifle',      category = 'rifles' },
    { name = 'WEAPON_CARBINERIFLE_MK2', label = 'Carbine Rifle Mk II',category = 'rifles' },
    { name = 'WEAPON_ADVANCEDRIFLE',    label = 'Advanced Rifle',     category = 'rifles' },
    { name = 'WEAPON_SPECIALCARBINE',   label = 'Special Carbine',    category = 'rifles' },
    { name = 'WEAPON_BULLPUPRIFLE',     label = 'Bullpup Rifle',      category = 'rifles' },
    { name = 'WEAPON_COMPACTRIFLE',     label = 'Compact Rifle',      category = 'rifles' },
    { name = 'WEAPON_MILITARYRIFLE',    label = 'Military Rifle',     category = 'rifles' },

    -- lmg
    { name = 'WEAPON_MG',           label = 'MG',               category = 'lmg' },
    { name = 'WEAPON_COMBATMG',     label = 'Combat MG',        category = 'lmg' },
    { name = 'WEAPON_COMBATMG_MK2', label = 'Combat MG Mk II',  category = 'lmg' },
    { name = 'WEAPON_GUSENBERG',    label = 'Gusenberg Sweeper',category = 'lmg' },

    -- snipers
    { name = 'WEAPON_SNIPERRIFLE',    label = 'Sniper Rifle',       category = 'snipers' },
    { name = 'WEAPON_HEAVYSNIPER',    label = 'Heavy Sniper',       category = 'snipers' },
    { name = 'WEAPON_HEAVYSNIPER_MK2',label = 'Heavy Sniper Mk II', category = 'snipers' },
    { name = 'WEAPON_MARKSMANRIFLE',  label = 'Marksman Rifle',     category = 'snipers' },

    -- heavy
    { name = 'WEAPON_RPG',            label = 'RPG',              category = 'heavy' },
    { name = 'WEAPON_GRENADELAUNCHER',label = 'Grenade Launcher', category = 'heavy' },
    { name = 'WEAPON_HOMINGLAUNCHER', label = 'Homing Launcher',  category = 'heavy' },
    { name = 'WEAPON_MINIGUN',        label = 'Minigun',          category = 'heavy' },

    -- thrown
    { name = 'WEAPON_GRENADE',      label = 'Grenade',          category = 'thrown' },
    { name = 'WEAPON_STICKYBOMB',   label = 'Sticky Bomb',      category = 'thrown' },
    { name = 'WEAPON_SMOKEGRENADE', label = 'Tear Gas',         category = 'thrown' },
    { name = 'WEAPON_MOLOTOV',      label = 'Molotov',          category = 'thrown' },
    { name = 'WEAPON_PROXMINE',     label = 'Proximity Mine',   category = 'thrown' },
    { name = 'WEAPON_FLARE',        label = 'Flare',            category = 'thrown' },
}

-- Native weapon tints. Index maps 1:1 to SetPedWeaponTintIndex. The color is only used
-- for the swatch in the panel.
Config.Tints = {
    { index = 0, label = 'Black',    color = '#1b1216' },
    { index = 1, label = 'Green',    color = '#3fbf6f' },
    { index = 2, label = 'Gold',     color = '#e8c88f' },
    { index = 3, label = 'Pink',     color = '#edb2c2' },
    { index = 4, label = 'Army',     color = '#6d7043' },
    { index = 5, label = 'Blue',     color = '#4f79c7' },
    { index = 6, label = 'Orange',   color = '#f08a3c' },
    { index = 7, label = 'Platinum', color = '#d8dde3' },
}

-- Attachments. The panel checks DoesWeaponTakeWeaponComponent for the selected weapon
-- and only shows the ones that actually fit, so this list can stay broad. 'kind' just
-- groups them under a heading in the UI.
Config.Components = {
    -- muzzles / suppressors
    { name = 'COMPONENT_AT_PI_SUPP',    label = 'Suppressor',      kind = 'muzzle' },
    { name = 'COMPONENT_AT_PI_SUPP_02', label = 'Suppressor',      kind = 'muzzle' },
    { name = 'COMPONENT_AT_AR_SUPP',    label = 'Suppressor',      kind = 'muzzle' },
    { name = 'COMPONENT_AT_AR_SUPP_02', label = 'Suppressor',      kind = 'muzzle' },
    { name = 'COMPONENT_AT_SR_SUPP',    label = 'Suppressor',      kind = 'muzzle' },
    { name = 'COMPONENT_AT_SR_SUPP_03', label = 'Suppressor',      kind = 'muzzle' },
    { name = 'COMPONENT_AT_MUZZLE_01',  label = 'Flat Muzzle',     kind = 'muzzle' },
    { name = 'COMPONENT_AT_MUZZLE_02',  label = 'Tactical Muzzle', kind = 'muzzle' },
    { name = 'COMPONENT_AT_MUZZLE_03',  label = 'Fat-End Muzzle',  kind = 'muzzle' },
    { name = 'COMPONENT_AT_MUZZLE_04',  label = 'Precision Muzzle',kind = 'muzzle' },
    { name = 'COMPONENT_AT_MUZZLE_05',  label = 'Heavy Muzzle',    kind = 'muzzle' },

    -- flashlights
    { name = 'COMPONENT_AT_PI_FLSH',    label = 'Flashlight',      kind = 'flash' },
    { name = 'COMPONENT_AT_AR_FLSH',    label = 'Flashlight',      kind = 'flash' },

    -- scopes
    { name = 'COMPONENT_AT_SIGHTS',       label = 'Holographic Sight', kind = 'scope' },
    { name = 'COMPONENT_AT_SCOPE_MACRO',  label = 'Macro Scope',       kind = 'scope' },
    { name = 'COMPONENT_AT_SCOPE_SMALL',  label = 'Small Scope',       kind = 'scope' },
    { name = 'COMPONENT_AT_SCOPE_MEDIUM', label = 'Medium Scope',      kind = 'scope' },
    { name = 'COMPONENT_AT_SCOPE_LARGE',  label = 'Large Scope',       kind = 'scope' },
    { name = 'COMPONENT_AT_SCOPE_MAX',    label = 'Advanced Scope',    kind = 'scope' },

    -- grips
    { name = 'COMPONENT_AT_AR_AFGRIP',    label = 'Grip',            kind = 'grip' },
    { name = 'COMPONENT_AT_AR_AFGRIP_02', label = 'Grip',            kind = 'grip' },

    -- extended clips (common ones; the fit check hides the rest)
    { name = 'COMPONENT_PISTOL_CLIP_02',        label = 'Extended Clip', kind = 'clip' },
    { name = 'COMPONENT_COMBATPISTOL_CLIP_02',  label = 'Extended Clip', kind = 'clip' },
    { name = 'COMPONENT_APPISTOL_CLIP_02',      label = 'Extended Clip', kind = 'clip' },
    { name = 'COMPONENT_MICROSMG_CLIP_02',      label = 'Extended Clip', kind = 'clip' },
    { name = 'COMPONENT_SMG_CLIP_02',           label = 'Extended Clip', kind = 'clip' },
    { name = 'COMPONENT_ASSAULTRIFLE_CLIP_02',  label = 'Extended Clip', kind = 'clip' },
    { name = 'COMPONENT_CARBINERIFLE_CLIP_02',  label = 'Extended Clip', kind = 'clip' },
    { name = 'COMPONENT_SPECIALCARBINE_CLIP_02',label = 'Extended Clip', kind = 'clip' },
}

-- Skin packs. Each group is one base weapon with a set of color variants; every variant
-- is just an addon weapon spawn name from whatever pack you installed. This is what keeps
-- the resource generic — drop in any weapon pack and describe its weapons here. The block
-- below is only a template: swap the spawn names for the ones your pack actually adds.
--
--   id       internal id, keep it unique and lowercase
--   label    shown as the group name
--   category one of Config.Categories ids (used for the icon)
--   variants { weapon = spawn name, label = color name, color = swatch hex }
Config.Skins = {
    -- TEMPLATE. These spawn names are placeholders — they do nothing until you install a
    -- weapon pack and point the entries at its real addon weapons. Delete these groups and
    -- add your own. Weapon previews come from your inventory (see Config.Images); a missing
    -- image just falls back to a colored silhouette, so nothing looks broken meanwhile.
    {
        id = 'rifle', label = 'Rifle', category = 'rifles',
        variants = {
            { weapon = 'WEAPON_YOURPACK_RIFLE_BLACK', label = 'Black',     color = '#15171b' },
            { weapon = 'WEAPON_YOURPACK_RIFLE_PINK',  label = 'Pink',      color = '#edb2c2' },
            { weapon = 'WEAPON_YOURPACK_RIFLE_ROSE',  label = 'Rose Gold', color = '#d9738f' },
            { weapon = 'WEAPON_YOURPACK_RIFLE_GOLD',  label = 'Gold',      color = '#e8c88f' },
            { weapon = 'WEAPON_YOURPACK_RIFLE_BLUE',  label = 'Blue',      color = '#4f79c7' },
            { weapon = 'WEAPON_YOURPACK_RIFLE_GREEN', label = 'Green',     color = '#3fbf6f' },
        },
    },
    {
        id = 'pistol', label = 'Pistol', category = 'handguns',
        variants = {
            { weapon = 'WEAPON_YOURPACK_PISTOL_BLACK',  label = 'Black',  color = '#15171b' },
            { weapon = 'WEAPON_YOURPACK_PISTOL_PINK',   label = 'Pink',   color = '#edb2c2' },
            { weapon = 'WEAPON_YOURPACK_PISTOL_PURPLE', label = 'Purple', color = '#9a6fd0' },
            { weapon = 'WEAPON_YOURPACK_PISTOL_GOLD',   label = 'Gold',   color = '#e8c88f' },
        },
    },
}
