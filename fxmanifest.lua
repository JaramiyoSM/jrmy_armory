fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'jrmy_armory'
author 'Jaramiyo'
description 'Weapon panel with skins, ammo refill and license-based access. ESX / QBCore / Qbox.'
version '1.0.0'

shared_scripts {
    'config.lua',
    'locales/*.lua',
    'shared/bridge.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

client_scripts {
    'client/main.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
}

dependency 'oxmysql'
