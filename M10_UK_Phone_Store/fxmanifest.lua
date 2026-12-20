fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'M10 Development'
description 'M10 UK Phone Store - premium configurable FiveM phone retail resource'
version '2.0.0'

ui_page 'web/index.html'

shared_scripts { 'config.lua' }
client_scripts { 'client/bridge.lua', 'client/main.lua' }
server_scripts { 'server/bridge.lua', 'server/main.lua' }

files {
    'web/index.html',
    'web/style.css',
    'web/app.js'
}

dependencies { 'ox_target' }
