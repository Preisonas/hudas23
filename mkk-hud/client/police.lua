-- Police wanted players menu
RegisterNetEvent('elpaso-hud:showWantedPlayersMenu')
AddEventHandler('elpaso-hud:showWantedPlayersMenu', function(wantedList)
    print("^3[Elpaso-HUD CLIENT] Received wanted players list with " .. #wantedList .. " players")
    
    -- Check if ox_lib is available
    if not lib then
        print("^1[Elpaso-HUD CLIENT] ERROR: ox_lib not found!")
        ESX.ShowNotification('Error: ox_lib not available')
        return
    end
    
    local options = {}
    
    for i, player in ipairs(wantedList) do
        print("^2[Elpaso-HUD CLIENT] Adding player to menu: " .. player.title)
        table.insert(options, {
            title = player.title,
            description = player.description,
            onSelect = function()
                print("^3[Elpaso-HUD CLIENT] Selected player: " .. player.title)
                -- Show player actions menu
                local playerOptions = {
                    {
                        title = 'Get Location',
                        description = 'Track this wanted player (60s cooldown)',
                        onSelect = function()
                            print("^2[Elpaso-HUD CLIENT] Requesting location for: " .. player.title)
                            TriggerServerEvent('elpaso-hud:requestPlayerLocation', player.id, player.firstName, player.lastName)
                        end
                    }
                }
                
                local success, err = pcall(function()
                    lib.registerContext({
                        id = 'wanted_player_actions',
                        title = player.firstName .. ' ' .. player.lastName,
                        options = playerOptions
                    })
                    
                    lib.showContext('wanted_player_actions')
                end)
                
                if not success then
                    print("^1[Elpaso-HUD CLIENT] Error showing player actions menu: " .. tostring(err))
                    ESX.ShowNotification('Error opening player menu: ' .. tostring(err))
                end
            end
        })
    end
    
    print("^3[Elpaso-HUD CLIENT] Total menu options: " .. #options)
    
    -- Try to show the menu with error handling
    local success, err = pcall(function()
        lib.registerContext({
            id = 'wanted_players_menu',
            title = 'Wanted Players',
            options = options
        })
        
        lib.showContext('wanted_players_menu')
        print("^2[Elpaso-HUD CLIENT] Menu should be visible now")
    end)
    
    if not success then
        print("^1[Elpaso-HUD CLIENT] Error showing wanted players menu: " .. tostring(err))
        ESX.ShowNotification('Error opening wanted players menu: ' .. tostring(err))
    end
end)

-- Create wanted player blip
RegisterNetEvent('elpaso-hud:createWantedBlip')
AddEventHandler('elpaso-hud:createWantedBlip', function(targetId, firstName, lastName)
    print("^3[Elpaso-HUD CLIENT] Creating blip for player: " .. firstName .. " " .. lastName)
    
    local targetPed = GetPlayerPed(GetPlayerFromServerId(targetId))
    
    if targetPed and targetPed ~= 0 then
        local targetCoords = GetEntityCoords(targetPed)
        
        -- Create blip
        local blip = AddBlipForCoord(targetCoords.x, targetCoords.y, targetCoords.z)
        SetBlipSprite(blip, 458) -- Wanted star icon
        SetBlipColour(blip, 1) -- Red
        SetBlipScale(blip, 1.0)
        SetBlipAsShortRange(blip, false)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Wanted: " .. firstName .. " " .. lastName)
        EndTextCommandSetBlipName(blip)
        
        print("^2[Elpaso-HUD CLIENT] Blip created successfully")
        
        -- Remove blip after 60 seconds with countdown
        Citizen.CreateThread(function()
            local startTime = GetGameTimer()
            local remainingTime = 60
            
            while GetGameTimer() - startTime < 60000 do -- 60 seconds
                Citizen.Wait(1000)
                remainingTime = remainingTime - 1
                
                -- Update blip position if target is still online
                local newTargetPed = GetPlayerPed(GetPlayerFromServerId(targetId))
                if newTargetPed and newTargetPed ~= 0 then
                    local newCoords = GetEntityCoords(newTargetPed)
                    SetBlipCoords(blip, newCoords.x, newCoords.y, newCoords.z)
                    
                    -- Update blip name with countdown
                    BeginTextCommandSetBlipName("STRING")
                    AddTextComponentString("Wanted: " .. firstName .. " " .. lastName .. " (" .. remainingTime .. "s)")
                    EndTextCommandSetBlipName(blip)
                else
                    -- Target disconnected, remove blip
                    print("^1[Elpaso-HUD CLIENT] Target disconnected, removing blip")
                    break
                end
            end
            
            -- Remove blip
            if DoesBlipExist(blip) then
                RemoveBlip(blip)
                print("^3[Elpaso-HUD CLIENT] Blip removed after timeout")
            end
        end)
        
        -- Notify officer with fallback
        local success, err = pcall(function()
            if lib and lib.notify then
                lib.notify({
                    title = 'Police System',
                    description = 'Tracking ' .. firstName .. ' ' .. lastName .. ' for 60 seconds',
                    type = 'success'
                })
            else
                ESX.ShowNotification('Tracking ' .. firstName .. ' ' .. lastName .. ' for 60 seconds')
            end
        end)
        
        if not success then
            print("^1[Elpaso-HUD CLIENT] Error showing notification: " .. tostring(err))
            ESX.ShowNotification('Tracking ' .. firstName .. ' ' .. lastName .. ' for 60 seconds')
        end
    else
        print("^1[Elpaso-HUD CLIENT] Unable to locate target player")
        
        local success, err = pcall(function()
            if lib and lib.notify then
                lib.notify({
                    title = 'Police System',
                    description = 'Unable to locate target player',
                    type = 'error'
                })
            else
                ESX.ShowNotification('Unable to locate target player')
            end
        end)
        
        if not success then
            ESX.ShowNotification('Unable to locate target player')
        end
    end
end)