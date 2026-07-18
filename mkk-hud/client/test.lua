-- Test commands for debugging

-- Test command for ox_lib
RegisterCommand('testoxlib', function()
    if lib then
        print("^2[Elpaso-HUD CLIENT] ox_lib is available")
        local success, err = pcall(function()
            lib.registerContext({
                id = 'test_menu',
                title = 'Test Menu',
                options = {
                    {
                        title = 'Test Option',
                        description = 'This is a test',
                        onSelect = function()
                            ESX.ShowNotification('Test menu works!')
                        end
                    }
                }
            })
            lib.showContext('test_menu')
        end)
        
        if success then
            print("^2[Elpaso-HUD CLIENT] ox_lib menu test successful")
        else
            print("^1[Elpaso-HUD CLIENT] ox_lib menu test failed: " .. tostring(err))
            ESX.ShowNotification('ox_lib menu test failed: ' .. tostring(err))
        end
    else
        print("^1[Elpaso-HUD CLIENT] ox_lib is NOT available")
        ESX.ShowNotification('ox_lib is not available')
    end
end, false)

-- Enhanced police command with debugging
RegisterCommand('debugpolice', function()
    print("^3[Elpaso-HUD CLIENT] Debug police command executed")
    print("^3[Elpaso-HUD CLIENT] PlayerData exists: " .. tostring(PlayerData ~= nil))
    
    if PlayerData then
        print("^3[Elpaso-HUD CLIENT] PlayerData.job exists: " .. tostring(PlayerData.job ~= nil))
        if PlayerData.job then
            print("^3[Elpaso-HUD CLIENT] Job name: " .. tostring(PlayerData.job.name))
        end
    end
    
    if PlayerData and PlayerData.job and PlayerData.job.name == 'police' then
        print("^2[Elpaso-HUD CLIENT] Police officer requesting wanted players")
        TriggerServerEvent('elpaso-hud:requestWantedPlayers')
    else
        print("^1[Elpaso-HUD CLIENT] Player is not police")
        ESX.ShowNotification('You must be a police officer to use this command')
    end
end, false)