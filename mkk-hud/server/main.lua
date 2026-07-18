local ESX = exports["es_extended"]:getSharedObject()
local wantedPlayers = {}
local policeBlips = {}
local playerPermanentIds = {}

function generateUniqueId(callback)
    exports.oxmysql:scalar('SELECT MAX(permid) FROM users WHERE permid IS NOT NULL', {}, function(maxId)
        local nextId = (maxId and maxId + 1) or 1
        callback(nextId)
    end)
end

function getOrCreatePermanentId(identifier, callback)
    if playerPermanentIds[identifier] then
        callback(playerPermanentIds[identifier])
        return
    end
    
    exports.oxmysql:scalar('SELECT permid FROM users WHERE identifier = ?', {identifier}, function(result)
        if result then
            playerPermanentIds[identifier] = result
            callback(result)
        else
            generateUniqueId(function(newId)
                playerPermanentIds[identifier] = newId
                exports.oxmysql:execute('UPDATE users SET permid = ? WHERE identifier = ?', {newId, identifier})
                callback(newId)
            end)
        end
    end)
end

RegisterServerEvent('elpaso-hud:requestPermanentId')
AddEventHandler('elpaso-hud:requestPermanentId', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer then
        local identifier = xPlayer.identifier
        getOrCreatePermanentId(identifier, function(permanentId)
            TriggerClientEvent('elpaso-hud:receivePermanentId', source, permanentId)
        end)
    end
end)

Citizen.CreateThread(function()
    exports.oxmysql:execute('ALTER TABLE users ADD COLUMN permid INT(11) DEFAULT NULL')
end)

-- Player count management
RegisterServerEvent('elpaso-hud:requestPlayerCount')
AddEventHandler('elpaso-hud:requestPlayerCount', function()
    local source = source
    local playerCount = #GetPlayers()
    
    TriggerClientEvent('elpaso-hud:updatePlayerCount', source, playerCount)
end)

-- Broadcast player count to all players every 30 seconds
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(30000) -- 30 seconds
        
        local playerCount = #GetPlayers()
        local players = GetPlayers()
        
        for i = 1, #players do
            TriggerClientEvent('elpaso-hud:updatePlayerCount', players[i], playerCount)
        end
    end
end)

-- Handle player connecting
AddEventHandler('playerConnecting', function()
    Citizen.Wait(1000)
    local playerCount = #GetPlayers()
    local players = GetPlayers()
    
    for i = 1, #players do
        TriggerClientEvent('elpaso-hud:updatePlayerCount', players[i], playerCount)
    end
end)

-- Handle player dropping
AddEventHandler('playerDropped', function()
    local source = source
    
    -- Remove from wanted players list
    if wantedPlayers[source] then
        wantedPlayers[source] = nil
        print("^3[Elpaso-HUD] Removed wanted player: " .. source)
    end
    
    -- Remove any blips for this player
    if policeBlips[source] then
        policeBlips[source] = nil
    end
    
    Citizen.Wait(1000)
    local playerCount = #GetPlayers()
    local players = GetPlayers()
    
    for i = 1, #players do
        TriggerClientEvent('elpaso-hud:updatePlayerCount', players[i], playerCount)
    end
end)

-- Wanted stars system
RegisterServerEvent('elpaso-hud:addWantedStar')
AddEventHandler('elpaso-hud:addWantedStar', function(playerId)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer then
        if not wantedPlayers[source] then
            wantedPlayers[source] = {
                playerId = source,
                firstName = xPlayer.get('firstName') or 'Unknown',
                lastName = xPlayer.get('lastName') or 'Unknown',
                stars = 0,
                lastSeen = os.time()
            }
            print("^2[Elpaso-HUD] Created new wanted player entry: " .. source)
        end
        
        if wantedPlayers[source].stars < 5 then
            wantedPlayers[source].stars = wantedPlayers[source].stars + 1
            wantedPlayers[source].lastSeen = os.time()
            
            print("^3[Elpaso-HUD] Player " .. source .. " now has " .. wantedPlayers[source].stars .. " stars")
            
            TriggerClientEvent('elpaso-hud:updateWantedStars', source, wantedPlayers[source].stars)
            
            -- Notify all police officers
            local players = GetPlayers()
            for i = 1, #players do
                local xTarget = ESX.GetPlayerFromId(players[i])
                if xTarget and xTarget.job and xTarget.job.name == 'police' then
                    TriggerClientEvent('elpaso-hud:updateWantedPlayers', players[i], wantedPlayers)
                end
            end
        end
    end
end)

RegisterServerEvent('elpaso-hud:removeWantedStar')
AddEventHandler('elpaso-hud:removeWantedStar', function(playerId)
    local source = source
    
    if wantedPlayers[source] and wantedPlayers[source].stars > 0 then
        wantedPlayers[source].stars = wantedPlayers[source].stars - 1
        wantedPlayers[source].lastSeen = os.time()
        
        print("^3[Elpaso-HUD] Player " .. source .. " now has " .. wantedPlayers[source].stars .. " stars")
        
        if wantedPlayers[source].stars <= 0 then
            wantedPlayers[source] = nil
            print("^2[Elpaso-HUD] Removed wanted player: " .. source)
        end
        
        TriggerClientEvent('elpaso-hud:updateWantedStars', source, wantedPlayers[source] and wantedPlayers[source].stars or 0)
        
        -- Update police officers
        local players = GetPlayers()
        for i = 1, #players do
            local xTarget = ESX.GetPlayerFromId(players[i])
            if xTarget and xTarget.job and xTarget.job.name == 'police' then
                TriggerClientEvent('elpaso-hud:updateWantedPlayers', players[i], wantedPlayers)
            end
        end
    end
end)

RegisterServerEvent('elpaso-hud:clearWantedStars')
AddEventHandler('elpaso-hud:clearWantedStars', function(playerId)
    local source = source
    
    if wantedPlayers[source] then
        wantedPlayers[source] = nil
        print("^2[Elpaso-HUD] Cleared wanted stars for player: " .. source)
        TriggerClientEvent('elpaso-hud:updateWantedStars', source, 0)
        
        -- Update police officers
        local players = GetPlayers()
        for i = 1, #players do
            local xTarget = ESX.GetPlayerFromId(players[i])
            if xTarget and xTarget.job and xTarget.job.name == 'police' then
                TriggerClientEvent('elpaso-hud:updateWantedPlayers', players[i], wantedPlayers)
            end
        end
    end
end)

-- Police wanted players system
RegisterServerEvent('elpaso-hud:requestWantedPlayers')
AddEventHandler('elpaso-hud:requestWantedPlayers', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    print("^3[Elpaso-HUD] Police officer " .. source .. " requested wanted players list")
    
    if xPlayer and xPlayer.job and xPlayer.job.name == 'police' then
        local wantedList = {}
        local wantedCount = 0
        
        -- Count wanted players first
        for playerId, data in pairs(wantedPlayers) do
            wantedCount = wantedCount + 1
        end
        
        print("^3[Elpaso-HUD] Total wanted players in database: " .. wantedCount)
        
        for playerId, data in pairs(wantedPlayers) do
            local playerName = GetPlayerName(playerId)
            print("^3[Elpaso-HUD] Checking player " .. playerId .. " - Online: " .. tostring(playerName ~= nil))
            
            if playerName then -- Check if player is still online
                table.insert(wantedList, {
                    id = playerId,
                    title = data.firstName .. ' ' .. data.lastName,
                    description = 'Wanted Level: ' .. data.stars .. ' stars',
                    stars = data.stars,
                    firstName = data.firstName,
                    lastName = data.lastName
                })
                print("^2[Elpaso-HUD] Added to wanted list: " .. data.firstName .. " " .. data.lastName .. " (" .. data.stars .. " stars)")
            else
                print("^1[Elpaso-HUD] Player offline, will remove from wanted list: " .. playerId)
                -- Don't remove here, let playerDropped handle it
            end
        end
        
        print("^3[Elpaso-HUD] Final wanted list count: " .. #wantedList)
        
        if #wantedList > 0 then
            TriggerClientEvent('elpaso-hud:showWantedPlayersMenu', source, wantedList)
        else
            TriggerClientEvent('ox_lib:notify', source, {
                title = 'Police System',
                description = 'No wanted players found online',
                type = 'inform'
            })
        end
    else
        TriggerClientEvent('ox_lib:notify', source, {
            title = 'Police System',
            description = 'You must be a police officer to use this command',
            type = 'error'
        })
    end
end)

RegisterServerEvent('elpaso-hud:requestPlayerLocation')
AddEventHandler('elpaso-hud:requestPlayerLocation', function(targetId, firstName, lastName)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer and xPlayer.job and xPlayer.job.name == 'police' then
        -- Check cooldown
        local currentTime = os.time()
        if policeBlips[source] and policeBlips[source].cooldown and policeBlips[source].cooldown > currentTime then
            local remainingTime = policeBlips[source].cooldown - currentTime
            TriggerClientEvent('ox_lib:notify', source, {
                title = 'Police System',
                description = 'Location tracking on cooldown: ' .. remainingTime .. 's',
                type = 'error'
            })
            return
        end
        
        local targetPlayer = GetPlayerName(targetId)
        if targetPlayer then
            -- Set cooldown (60 seconds)
            policeBlips[source] = {
                cooldown = currentTime + 60,
                targetId = targetId
            }
            
            TriggerClientEvent('elpaso-hud:createWantedBlip', source, targetId, firstName, lastName)
        else
            TriggerClientEvent('ox_lib:notify', source, {
                title = 'Police System',
                description = 'Target player not found',
                type = 'error'
            })
        end
    end
end)

-- Server info commands (for admins)
RegisterCommand('setcityname', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, 'admin') then
        if args[1] then
            local cityName = table.concat(args, ' ')
            local players = GetPlayers()
            
            for i = 1, #players do
                TriggerClientEvent('elpaso-hud:updateServerInfo', players[i], {
                    cityName = cityName
                })
            end
        end
    end
end, true)

-- Debug command to check HUD status
RegisterCommand('hudstatus', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, 'admin') then
        local playerCount = #GetPlayers()
        
        if source == 0 then
            print(string.format('HUD Status - Players Online: %d', playerCount))
        end
    end
end, true)

-- Debug command to check wanted players
RegisterCommand('checkwanted', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, 'admin') then
        local count = 0
        for playerId, data in pairs(wantedPlayers) do
            count = count + 1
            print("Player " .. playerId .. ": " .. data.firstName .. " " .. data.lastName .. " - " .. data.stars .. " stars")
        end
        print("Total wanted players: " .. count)
    end
end, true)

-- HUD Control Commands (Admin only)
RegisterCommand('hudhide', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, 'admin') then
        local targetId = tonumber(args[1])
        
        if targetId then
            local targetPlayer = GetPlayerName(targetId)
            if targetPlayer then
                TriggerClientEvent('elpaso-hud:hideHUD', targetId)
            end
        else
            -- Hide HUD for all players
            local players = GetPlayers()
            for i = 1, #players do
                TriggerClientEvent('elpaso-hud:hideHUD', players[i])
            end
        end
    end
end, true)

RegisterCommand('hudshow', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, 'admin') then
        local targetId = tonumber(args[1])
        
        if targetId then
            local targetPlayer = GetPlayerName(targetId)
            if targetPlayer then
                TriggerClientEvent('elpaso-hud:showHUD', targetId)
            end
        else
            -- Show HUD for all players
            local players = GetPlayers()
            for i = 1, #players do
                TriggerClientEvent('elpaso-hud:showHUD', players[i])
            end
        end
    end
end, true)

-- Server events for HUD control
RegisterServerEvent('elpaso-hud:requestHideHUD')
AddEventHandler('elpaso-hud:requestHideHUD', function(targetId)
    local source = source
    
    if IsPlayerAceAllowed(source, 'admin') then
        if targetId then
            TriggerClientEvent('elpaso-hud:hideHUD', targetId)
        else
            TriggerClientEvent('elpaso-hud:hideHUD', source)
        end
    end
end)

RegisterServerEvent('elpaso-hud:requestShowHUD')
AddEventHandler('elpaso-hud:requestShowHUD', function(targetId)
    local source = source
    
    if IsPlayerAceAllowed(source, 'admin') then
        if targetId then
            TriggerClientEvent('elpaso-hud:showHUD', targetId)
        else
            TriggerClientEvent('elpaso-hud:showHUD', source)
        end
    end
end)

-- Export functions for other server resources
exports('hideHUDForPlayer', function(playerId)
    if GetPlayerName(playerId) then
        TriggerClientEvent('elpaso-hud:hideHUD', playerId)
        return true
    end
    return false
end)

exports('showHUDForPlayer', function(playerId)
    if GetPlayerName(playerId) then
        TriggerClientEvent('elpaso-hud:showHUD', playerId)
        return true
    end
    return false
end)

exports('toggleHUDForPlayer', function(playerId)
    if GetPlayerName(playerId) then
        TriggerClientEvent('elpaso-hud:toggleHUD', playerId)
        return true
    end
    return false
end)

exports('hideHUDForAll', function()
    local players = GetPlayers()
    for i = 1, #players do
        TriggerClientEvent('elpaso-hud:hideHUD', players[i])
    end
    return #players
end)

exports('showHUDForAll', function()
    local players = GetPlayers()
    for i = 1, #players do
        TriggerClientEvent('elpaso-hud:showHUD', players[i])
    end
    return #players
end)

-- Wanted stars exports
exports('addWantedStarToPlayer', function(playerId)
    if GetPlayerName(playerId) then
        TriggerEvent('elpaso-hud:addWantedStar', playerId)
        return true
    end
    return false
end)

exports('removeWantedStarFromPlayer', function(playerId)
    if GetPlayerName(playerId) then
        TriggerEvent('elpaso-hud:removeWantedStar', playerId)
        return true
    end
    return false
end)

exports('clearWantedStarsFromPlayer', function(playerId)
    if GetPlayerName(playerId) then
        TriggerEvent('elpaso-hud:clearWantedStars', playerId)
        return true
    end
    return false
end)

exports('getWantedPlayers', function()
    return wantedPlayers
end)

exports('getPlayerWantedLevel', function(playerId)
    if wantedPlayers[playerId] then
        return wantedPlayers[playerId].stars
    end
    return 0
end)

print('^2[Elpaso-HUD]^7 Server script loaded successfully!')
print('^2[Elpaso-HUD]^7 Majestic RP Style HUD is now active!')
print('^2[Elpaso-HUD]^7 Commands: /hudh (hide), /hudo (show), /hud (toggle)')
print('^2[Elpaso-HUD]^7 Admin Commands: /hudhide [id], /hudshow [id]')
print('^2[Elpaso-HUD]^7 Wanted Stars: /addstar1, /removestar1, /clearstars')
print('^2[Elpaso-HUD]^7 Police: /playerwithstars')
print('^2[Elpaso-HUD]^7 Debug: /checkwanted (admin only)')