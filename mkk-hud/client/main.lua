local ESX = exports["es_extended"]:getSharedObject()
local PlayerData = {}
local isHudVisible = true
local playerCount = 0
local wantedStars = 0
local wantedPlayers = {}
local lastAspectRatio = 0
local keybindsVisible = true
local settingsUIVisible = false

local weatherTranslations = {
    ['CLEAR'] = 'Ясно',
    ['EXTRASUNNY'] = 'Солнечно',
    ['CLOUDS'] = 'Облачно',
    ['OVERCAST'] = 'Пасмурно',
    ['RAIN'] = 'Дождь',
    ['CLEARING'] = 'Проясняется',
    ['THUNDER'] = 'Гроза',
    ['SMOG'] = 'Смог',
    ['FOGGY'] = 'Туман',
    ['XMAS'] = 'Снег',
    ['SNOWLIGHT'] = 'Легкий снег',
    ['BLIZZARD'] = 'Метель'
}

local dayTranslations = {
    ['Monday'] = 'Понедельник',
    ['Tuesday'] = 'Вторник',
    ['Wednesday'] = 'Среда',
    ['Thursday'] = 'Четверг',
    ['Friday'] = 'Пятница',
    ['Saturday'] = 'Суббота',
    ['Sunday'] = 'Воскресенье'
}

local zoneTranslations = {
    ['AIRP'] = 'Los Santos International Airport',
    ['ALAMO'] = 'Alamo Sea',
    ['ALTA'] = 'Alta',
    ['ARMYB'] = 'Fort Zancudo',
    ['BANHAMC'] = 'Banham Canyon Dr',
    ['BANNING'] = 'Banning',
    ['BEACH'] = 'Vespucci Beach',
    ['BHAMCA'] = 'Banham Canyon',
    ['BRADP'] = 'Braddock Pass',
    ['BRADT'] = 'Braddock Tunnel',
    ['BURTON'] = 'Burton',
    ['CALAFB'] = 'Calafia Bridge',
    ['CANNY'] = 'Raton Canyon',
    ['CCREAK'] = 'Cassidy Creek',
    ['CHAMH'] = 'Chamberlain Hills',
    ['CHIL'] = 'Vinewood Hills',
    ['CHU'] = 'Chumash',
    ['CMSW'] = 'Chiliad Mountain State Wilderness',
    ['CYPRE'] = 'Cypress Flats',
    ['DAVIS'] = 'Davis',
    ['DELBE'] = 'Del Perro Beach',
    ['DELPE'] = 'Del Perro',
    ['DELSOL'] = 'La Puerta',
    ['DESRT'] = 'Grand Senora Desert',
    ['DOWNT'] = 'Downtown',
    ['DTVINE'] = 'Downtown Vinewood',
    ['EAST_V'] = 'East Vinewood',
    ['EBURO'] = 'El Burro Heights',
    ['ELGORL'] = 'El Gordo Lighthouse',
    ['ELYSIAN'] = 'Elysian Island',
    ['GALFISH'] = 'Galilee',
    ['GOLF'] = 'GWC and Golfing Society',
    ['GRAPES'] = 'Grapeseed',
    ['GREATC'] = 'Great Chaparral',
    ['HARMO'] = 'Harmony',
    ['HAWICK'] = 'Hawick',
    ['HORS'] = 'Vinewood Hills',
    ['HUMLAB'] = 'Humane Labs and Research',
    ['JAIL'] = 'Bolingbroke Penitentiary',
    ['KOREAT'] = 'Little Seoul',
    ['LACT'] = 'Land Act Reservoir',
    ['LAGO'] = 'Lago Zancudo',
    ['LDAM'] = 'Land Act Dam',
    ['LEGSQU'] = 'Legion Square',
    ['LMESA'] = 'La Mesa',
    ['LOSPUER'] = 'La Puerta',
    ['MIRR'] = 'Mirror Park',
    ['MORN'] = 'Morningwood',
    ['MOVIE'] = 'Richards Majestic',
    ['MTCHIL'] = 'Mount Chiliad',
    ['MTGORDO'] = 'Mount Gordo',
    ['MTJOSE'] = 'Mount Josiah',
    ['MURRI'] = 'Murrieta Heights',
    ['NCHU'] = 'North Chumash',
    ['NOOSE'] = 'N.O.O.S.E',
    ['OCEANA'] = 'Pacific Ocean',
    ['PALCOV'] = 'Palomino Cove',
    ['PALETO'] = 'Paleto Bay',
    ['PALFOR'] = 'Palomino Forest',
    ['PALHIGH'] = 'Palomino Highlands',
    ['PALMPOW'] = 'Palmer-Taylor Power Station',
    ['PARL'] = 'Parliament',
    ['PBLUFF'] = 'Pacific Bluffs',
    ['PBOX'] = 'Pillbox Hill',
    ['PROCOB'] = 'Procopio Beach',
    ['RANCHO'] = 'Rancho',
    ['RGLEN'] = 'Richman Glen',
    ['RICHM'] = 'Richman',
    ['ROCKF'] = 'Rockford Hills',
    ['RTRAK'] = 'Redwood Lights Track',
    ['SANAND'] = 'San Andreas',
    ['SANCHIA'] = 'San Chianski Mountain Range',
    ['SANDY'] = 'Sandy Shores',
    ['SKID'] = 'Mission Row',
    ['SLAB'] = 'Stab City',
    ['STAD'] = 'Maze Bank Arena',
    ['STRAW'] = 'Strawberry',
    ['TATAMO'] = 'Tataviam Mountains',
    ['TERMINA'] = 'Terminal',
    ['TEXTI'] = 'Textile City',
    ['TONGVAH'] = 'Tongva Hills',
    ['TONGVAV'] = 'Tongva Valley',
    ['VCANA'] = 'Vespucci Canals',
    ['VESP'] = 'Vespucci',
    ['VINE'] = 'Vinewood',
    ['WINDF'] = 'Ron Alternates Wind Farm',
    ['WVINE'] = 'West Vinewood',
    ['ZANCUDO'] = 'Zancudo River',
    ['ZP_ORT'] = 'Port of Los Santos',
    ['ZQ_UAR'] = 'Davis Quartz'
}

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
    Wait(1000)
    initializeHUD()
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    PlayerData.job = job
end)

RegisterNetEvent('esx:setAccountMoney')
AddEventHandler('esx:setAccountMoney', function(account)
    if account.name == 'bank' then
        SendNUIMessage({
            action = 'updatePlayerInfo',
            data = {
                bankMoney = account.money
            }
        })
    end
end)

RegisterNetEvent('elpaso-hud:updatePlayerCount')
AddEventHandler('elpaso-hud:updatePlayerCount', function(count)
    playerCount = count
    SendNUIMessage({
        action = 'updateServerInfo',
        data = {
            playerCount = count
        }
    })
end)

RegisterNetEvent('elpaso-hud:updateWantedStars')
AddEventHandler('elpaso-hud:updateWantedStars', function(stars)
    wantedStars = stars
    SendNUIMessage({
        action = 'updateWantedStars',
        data = {
            stars = stars
        }
    })
end)

RegisterNetEvent('elpaso-hud:updateWantedPlayers')
AddEventHandler('elpaso-hud:updateWantedPlayers', function(players)
    wantedPlayers = players
end)

function initializeHUD()
    if PlayerData and PlayerData.identifier then
        TriggerServerEvent('elpaso-hud:requestPermanentId')
    end
end

RegisterNetEvent('elpaso-hud:receivePermanentId')
AddEventHandler('elpaso-hud:receivePermanentId', function(permanentId)
    local playerId = GetPlayerServerId(PlayerId())
    
    local bankMoney = 0
    if PlayerData.accounts then
        for i=1, #PlayerData.accounts, 1 do
            if PlayerData.accounts[i].name == 'bank' then
                bankMoney = PlayerData.accounts[i].money
                break
            end
        end
    end
    
    SendNUIMessage({
        action = 'updateAll',
        data = {
            player = {
                id = playerId,
                number = tostring(permanentId),
                bankMoney = bankMoney
            },
            server = {
                playerCount = playerCount,
                cityName = 'LT'
            },
            wantedStars = {
                stars = wantedStars
            }
        }
    })
    
    local safezone = GetSafeZoneSize()
    local aspectRatio = GetAspectRatio(true)
    local resX, resY = GetActiveScreenResolution()
    SendNUIMessage({
        action = 'updateSafeZone',
        data = {
            safezone = safezone,
            aspectRatio = aspectRatio,
            resX = resX,
            resY = resY
        }
    })
    
    startUpdateLoops()
end)

function startUpdateLoops()
    Citizen.CreateThread(function()
        while true do
            if isHudVisible then
                updateLocationAndWeather()
            end
            Citizen.Wait(1000)
        end
    end)
    
    Citizen.CreateThread(function()
        while true do
            if isHudVisible then
                updateWeaponInfo()
            end
            Citizen.Wait(500)
        end
    end)
    
    Citizen.CreateThread(function()
        while true do
            TriggerServerEvent('elpaso-hud:requestPlayerCount')
            Citizen.Wait(30000)
        end
    end)
end

function updateLocationAndWeather()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    local zone = GetNameOfZone(playerCoords.x, playerCoords.y, playerCoords.z)
    local streetHash, crossingHash = GetStreetNameAtCoord(playerCoords.x, playerCoords.y, playerCoords.z)
    local streetName = GetStreetNameFromHashKey(streetHash)
    
    local translatedZone = zoneTranslations[zone] or zone
    
    local weather = GetPrevWeatherTypeHashName()
    local translatedWeather = weatherTranslations[weather] or weather
    
    local temperature = getTemperatureByWeather(weather)
    
    local timeString = ""
    local dateString = ""
    
    local dayOfWeek = GetClockDayOfWeek()
    local dayNames = {'Воскресенье', 'Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота'}
    local dayName = dayNames[dayOfWeek + 1] or 'Неизвестно'
    
    local safety = 'safe'
    if IsPedInAnyVehicle(playerPed, false) then
        local vehicle = GetVehiclePedIsIn(playerPed, false)
        local speed = GetEntitySpeed(vehicle) * 3.6
        if speed > 100 then
            safety = 'danger'
        end
    end
    
    if GetPlayerWantedLevel(PlayerId()) > 0 then
        safety = 'danger'
    end
    
    SendNUIMessage({
        action = 'updateLocation',
        data = {
            zone = translatedZone,
            street = streetName,
            safety = safety
        }
    })
    
    SendNUIMessage({
        action = 'updateWeatherTime',
        data = {
            temperature = temperature,
            weather = translatedWeather,
            time = timeString,
            date = dateString,
            day = dayName
        }
    })
end

function getTemperatureByWeather(weather)
    local temps = {
        ['CLEAR'] = '+' .. math.random(20, 30) .. '.' .. math.random(0, 9) .. '°',
        ['EXTRASUNNY'] = '+' .. math.random(25, 35) .. '.' .. math.random(0, 9) .. '°',
        ['CLOUDS'] = '+' .. math.random(15, 25) .. '.' .. math.random(0, 9) .. '°',
        ['OVERCAST'] = '+' .. math.random(10, 20) .. '.' .. math.random(0, 9) .. '°',
        ['RAIN'] = '+' .. math.random(5, 15) .. '.' .. math.random(0, 9) .. '°',
        ['THUNDER'] = '+' .. math.random(8, 18) .. '.' .. math.random(0, 9) .. '°',
        ['FOGGY'] = '+' .. math.random(12, 22) .. '.' .. math.random(0, 9) .. '°',
        ['XMAS'] = '-' .. math.random(5, 15) .. '.' .. math.random(0, 9) .. '°',
        ['SNOWLIGHT'] = '-' .. math.random(2, 10) .. '.' .. math.random(0, 9) .. '°',
        ['BLIZZARD'] = '-' .. math.random(10, 20) .. '.' .. math.random(0, 9) .. '°'
    }
    return temps[weather] or '+15.3°'
end

function updateWeaponInfo()
    local playerPed = PlayerPedId()
    local currentWeapon = GetSelectedPedWeapon(playerPed)
    
    if currentWeapon ~= GetHashKey('WEAPON_UNARMED') then
        local currentAmmo = GetAmmoInPedWeapon(playerPed, currentWeapon)
        local maxAmmo = GetMaxAmmoInClip(playerPed, currentWeapon, true)
        local weaponType = getWeaponType(currentWeapon)
        
        SendNUIMessage({
            action = 'updateWeapon',
            data = {
                hasWeapon = true,
                currentAmmo = currentAmmo,
                totalAmmo = maxAmmo,
                weaponType = weaponType
            }
        })
    else
        SendNUIMessage({
            action = 'updateWeapon',
            data = {
                hasWeapon = false
            }
        })
    end
end

function getWeaponType(weaponHash)
    local weaponTypes = {
        [GetHashKey('WEAPON_PISTOL')] = 'pistol',
        [GetHashKey('WEAPON_COMBATPISTOL')] = 'pistol',
        [GetHashKey('WEAPON_APPISTOL')] = 'pistol',
        [GetHashKey('WEAPON_PISTOL50')] = 'pistol',
        [GetHashKey('WEAPON_SNSPISTOL')] = 'pistol',
        [GetHashKey('WEAPON_HEAVYPISTOL')] = 'pistol',
        [GetHashKey('WEAPON_VINTAGEPISTOL')] = 'pistol',
        [GetHashKey('WEAPON_REVOLVER')] = 'pistol',
        [GetHashKey('WEAPON_MICROSMG')] = 'smg',
        [GetHashKey('WEAPON_SMG')] = 'smg',
        [GetHashKey('WEAPON_ASSAULTSMG')] = 'smg',
        [GetHashKey('WEAPON_COMBATPDW')] = 'smg',
        [GetHashKey('WEAPON_MACHINEPISTOL')] = 'smg',
        [GetHashKey('WEAPON_PUMPSHOTGUN')] = 'shotgun',
        [GetHashKey('WEAPON_SAWNOFFSHOTGUN')] = 'shotgun',
        [GetHashKey('WEAPON_ASSAULTSHOTGUN')] = 'shotgun',
        [GetHashKey('WEAPON_BULLPUPSHOTGUN')] = 'shotgun',
        [GetHashKey('WEAPON_HEAVYSHOTGUN')] = 'shotgun',
        [GetHashKey('WEAPON_ASSAULTRIFLE')] = 'rifle',
        [GetHashKey('WEAPON_CARBINERIFLE')] = 'rifle',
        [GetHashKey('WEAPON_ADVANCEDRIFLE')] = 'rifle',
        [GetHashKey('WEAPON_SPECIALCARBINE')] = 'rifle',
        [GetHashKey('WEAPON_BULLPUPRIFLE')] = 'rifle',
        [GetHashKey('WEAPON_COMPACTRIFLE')] = 'rifle',
        [GetHashKey('WEAPON_SNIPERRIFLE')] = 'sniper',
        [GetHashKey('WEAPON_HEAVYSNIPER')] = 'sniper',
        [GetHashKey('WEAPON_MARKSMANRIFLE')] = 'sniper',
        [GetHashKey('WEAPON_RPG')] = 'heavy',
        [GetHashKey('WEAPON_GRENADELAUNCHER')] = 'heavy',
        [GetHashKey('WEAPON_MINIGUN')] = 'heavy',
        [GetHashKey('WEAPON_FIREWORK')] = 'heavy',
        [GetHashKey('WEAPON_RAILGUN')] = 'heavy',
        [GetHashKey('WEAPON_HOMINGLAUNCHER')] = 'heavy',
        [GetHashKey('WEAPON_KNIFE')] = 'melee',
        [GetHashKey('WEAPON_NIGHTSTICK')] = 'melee',
        [GetHashKey('WEAPON_HAMMER')] = 'melee',
        [GetHashKey('WEAPON_BAT')] = 'melee',
        [GetHashKey('WEAPON_CROWBAR')] = 'melee',
        [GetHashKey('WEAPON_DAGGER')] = 'melee',
        [GetHashKey('WEAPON_HATCHET')] = 'melee',
        [GetHashKey('WEAPON_MACHETE')] = 'melee',
        [GetHashKey('WEAPON_SWITCHBLADE')] = 'melee',
        [GetHashKey('WEAPON_GRENADE')] = 'thrown',
        [GetHashKey('WEAPON_MOLOTOV')] = 'thrown',
        [GetHashKey('WEAPON_STICKYBOMB')] = 'thrown',
        [GetHashKey('WEAPON_SMOKEGRENADE')] = 'thrown'
    }
    
    return weaponTypes[weaponHash] or 'default'
end

function addWantedStar()
    if wantedStars < 5 then
        wantedStars = wantedStars + 1
        TriggerServerEvent('elpaso-hud:addWantedStar', GetPlayerServerId(PlayerId()))
        SendNUIMessage({
            action = 'updateWantedStars',
            data = {
                stars = wantedStars
            }
        })
    end
end

function removeWantedStar()
    if wantedStars > 0 then
        wantedStars = wantedStars - 1
        TriggerServerEvent('elpaso-hud:removeWantedStar', GetPlayerServerId(PlayerId()))
        SendNUIMessage({
            action = 'updateWantedStars',
            data = {
                stars = wantedStars
            }
        })
    end
end

function clearWantedStars()
    wantedStars = 0
    TriggerServerEvent('elpaso-hud:clearWantedStars', GetPlayerServerId(PlayerId()))
    SendNUIMessage({
        action = 'updateWantedStars',
        data = {
            stars = 0
        }
    })
end

RegisterCommand('addstar1', function()
    addWantedStar()
end, false)

RegisterCommand('removestar1', function()
    removeWantedStar()
end, false)

RegisterCommand('clearstars', function()
    clearWantedStars()
end, false)

RegisterCommand('playerwithstars', function()
    if PlayerData.job and PlayerData.job.name == 'police' then
        TriggerServerEvent('elpaso-hud:requestWantedPlayers')
    end
end, false)

RegisterCommand('hudh', function()
    isHudVisible = false
    SendNUIMessage({action = 'hideHUD'})
end, false)

RegisterCommand('hudo', function()
    isHudVisible = true
    SendNUIMessage({action = 'showHUD'})
end, false)

RegisterCommand('hud', function()
    isHudVisible = not isHudVisible
    if isHudVisible then
        SendNUIMessage({action = 'showHUD'})
        local safezone = GetSafeZoneSize()
        local aspectRatio = GetAspectRatio(true)
        local resX, resY = GetActiveScreenResolution()
        SendNUIMessage({
            action = 'updateSafeZone',
            data = {
                safezone = safezone,
                aspectRatio = aspectRatio,
                resX = resX,
                resY = resY
            }
        })
    else
        SendNUIMessage({action = 'hideHUD'})
    end
end, false)

RegisterCommand('hudsettings', function()
    settingsUIVisible = not settingsUIVisible
    SetNuiFocus(settingsUIVisible, settingsUIVisible)
    SendNUIMessage({
        action = 'toggleSettings',
        data = {
            visible = settingsUIVisible,
            keybindsVisible = keybindsVisible
        }
    })
end, false)

RegisterNUICallback('closeSettings', function(data, cb)
    settingsUIVisible = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = 'toggleSettings',
        data = {
            visible = false
        }
    })
    cb('ok')
end)

RegisterNUICallback('toggleKeybinds', function(data, cb)
    keybindsVisible = not keybindsVisible
    SendNUIMessage({
        action = 'toggleKeybinds',
        data = {
            visible = keybindsVisible
        }
    })
    cb('ok')
end)

Citizen.CreateThread(function()
    while true do
        if settingsUIVisible then
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 18, true)
            DisableControlAction(0, 322, true)
            DisableControlAction(0, 106, true)
        end
        Citizen.Wait(0)
    end
end)

RegisterNetEvent('elpaso-hud:hideHUD')
AddEventHandler('elpaso-hud:hideHUD', function()
    isHudVisible = false
    SendNUIMessage({action = 'hideHUD'})
end)

RegisterNetEvent('elpaso-hud:showHUD')
AddEventHandler('elpaso-hud:showHUD', function()
    isHudVisible = true
    SendNUIMessage({action = 'showHUD'})
end)

RegisterNetEvent('elpaso-hud:toggleHUD')
AddEventHandler('elpaso-hud:toggleHUD', function()
    isHudVisible = not isHudVisible
    if isHudVisible then
        SendNUIMessage({action = 'showHUD'})
    else
        SendNUIMessage({action = 'hideHUD'})
    end
end)

exports('hideHUD', function()
    isHudVisible = false
    SendNUIMessage({action = 'hideHUD'})
end)

exports('showHUD', function()
    isHudVisible = true
    SendNUIMessage({action = 'showHUD'})
end)

exports('toggleHUD', function()
    isHudVisible = not isHudVisible
    if isHudVisible then
        SendNUIMessage({action = 'showHUD'})
    else
        SendNUIMessage({action = 'hideHUD'})
    end
    return isHudVisible
end)

exports('isHUDVisible', function()
    return isHudVisible
end)

exports('addWantedStar', function()
    addWantedStar()
end)

exports('removeWantedStar', function()
    removeWantedStar()
end)

exports('clearWantedStars', function()
    clearWantedStars()
end)

exports('getWantedStars', function()
    return wantedStars
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        HideHudComponentThisFrame(3)
        HideHudComponentThisFrame(4)
        HideHudComponentThisFrame(6)
        HideHudComponentThisFrame(7)
        HideHudComponentThisFrame(8)
        HideHudComponentThisFrame(9)
        HideHudComponentThisFrame(1)
        HideHudComponentThisFrame(2)
        HideHudComponentThisFrame(13)
        HideHudComponentThisFrame(11)
        HideHudComponentThisFrame(12)
        HideHudComponentThisFrame(15)
        HideHudComponentThisFrame(18)
        
        DisplayRadar(true)
        SetRadarBigmapEnabled(false, false)
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        DisplayRadar(true)
        SetRadarBigmapEnabled(false, false)
    end
end)

Citizen.CreateThread(function()
    while true do
        local safezone = GetSafeZoneSize()
        local aspectRatio = GetAspectRatio(true)
        local resX, resY = GetActiveScreenResolution()
        
        if math.abs(aspectRatio - lastAspectRatio) > 0.01 then
            lastAspectRatio = aspectRatio
            
            SendNUIMessage({
                action = 'updateSafeZone',
                data = {
                    safezone = safezone,
                    aspectRatio = aspectRatio,
                    resX = resX,
                    resY = resY
                }
            })
        end
        
        Citizen.Wait(1000)
    end
end)

Citizen.CreateThread(function()
    Wait(2000)
    if ESX.GetPlayerData() and ESX.GetPlayerData().identifier then
        PlayerData = ESX.GetPlayerData()
        initializeHUD()
    end
end)