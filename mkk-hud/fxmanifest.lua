fx_version 'cerulean'
game 'gta5'

author 'Elpaso Development Team'
description 'Elpaso-HUD - Modern ESX Overextended HUD with Hide/Show Commands, Auto-Apply Features and Wanted Stars System'
version '1.0.0'
lua54 'yes'

-- Resource information
repository 'https://github.com/elpaso-dev/elpaso-hud'

shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua'
}

client_scripts {
    'client/main.lua',
    'client/police.lua',
    'client/test.lua'
}

server_scripts {
    'server/main.lua',
	--[[server.lua]]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            'node_modules/internal/.swc.config.js',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/img/*.png'
}

dependencies {
    'es_extended',
    'ox_lib'
}