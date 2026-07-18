--[[
    5MG-HUD Integration Example
    
    This file demonstrates how to integrate the 5MG-HUD with other resources.
    Copy the relevant code snippets to your own resources.
]]

-- Example 1: Hide HUD during a cutscene or special event
RegisterNetEvent('myresource:startCutscene')
AddEventHandler('myresource:startCutscene', function()
    -- Hide the HUD when cutscene starts
    exports['5mg-hud']:hideHUD()
    
    -- Your cutscene code here
    print("Cutscene started - HUD hidden")
end)

RegisterNetEvent('myresource:endCutscene')
AddEventHandler('myresource:endCutscene', function()
    -- Show the HUD when cutscene ends
    exports['5mg-hud']:showHUD()
    
    print("Cutscene ended - HUD shown")
end)

-- Example 2: Toggle HUD with a custom keybind
RegisterCommand('togglemyhud', function()
    local isVisible = exports['5mg-hud']:toggleHUD()
    -- HUD toggled silently
end, false)

-- Register keybind (F9 key)
RegisterKeyMapping('togglemyhud', 'Toggle HUD Visibility', 'keyboard', 'F9')

-- Example 3: Hide HUD when player enters a specific zone
local hideZones = {
    {x = 0.0, y = 0.0, z = 0.0, radius = 50.0}, -- Example coordinates
    -- Add more zones as needed
}

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000) -- Check every second
        
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local shouldHideHUD = false
        
        for _, zone in ipairs(hideZones) do
            local distance = #(playerCoords - vector3(zone.x, zone.y, zone.z))
            if distance <= zone.radius then
                shouldHideHUD = true
                break
            end
        end
        
        local isHUDVisible = exports['5mg-hud']:isHUDVisible()
        
        if shouldHideHUD and isHUDVisible then
            exports['5mg-hud']:hideHUD()
        elseif not shouldHideHUD and not isHUDVisible then
            exports['5mg-hud']:showHUD()
        end
    end
end)

-- Example 4: Server-side integration (put this in a server script)
--[[
RegisterCommand('hideplayerhud', function(source, args, rawCommand)
    if IsPlayerAceAllowed(source, 'admin') then
        local targetId = tonumber(args[1])
        
        if targetId and GetPlayerName(targetId) then
            local success = exports['5mg-hud']:hideHUDForPlayer(targetId)
            
            -- HUD hidden silently
            end
        else
            -- Invalid player ID - no notification
        end
    end
end, true)

RegisterCommand('showplayerhud', function(source, args, rawCommand)
    if IsPlayerAceAllowed(source, 'admin') then
        local targetId = tonumber(args[1])
        
        if targetId and GetPlayerName(targetId) then
            local success = exports['5mg-hud']:showHUDForPlayer(targetId)
            
            -- HUD shown silently
            end
        else
            -- Invalid player ID - no notification
        end
    end
end, true)
]]

-- Example 5: Hide HUD during specific job activities
RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    -- Hide HUD for certain jobs (e.g., during police investigations)
    local hideHUDJobs = {
        'police',
        'ambulance'
        -- Add more jobs as needed
    }
    
    for _, jobName in ipairs(hideHUDJobs) do
        if job.name == jobName then
            -- You can add specific conditions here
            -- For example, hide HUD only when on duty
            if job.grade >= 1 then -- Example: only for certain grades
                -- exports['5mg-hud']:hideHUD()
                print("Job changed to " .. job.name .. " - Consider hiding HUD")
            end
            break
        end
    end
end)

-- Example 6: Integration with vehicle system
Citizen.CreateThread(function()
    local wasInVehicle = false
    
    while true do
        Citizen.Wait(500)
        
        local playerPed = PlayerPedId()
        local isInVehicle = IsPedInAnyVehicle(playerPed, false)
        
        -- Hide HUD when entering aircraft (example)
        if isInVehicle and not wasInVehicle then
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            local vehicleClass = GetVehicleClass(vehicle)
            
            -- Vehicle class 15 = Helicopters, 16 = Planes
            if vehicleClass == 15 or vehicleClass == 16 then
                -- Optionally hide HUD in aircraft
                -- exports['5mg-hud']:hideHUD()
                print("Entered aircraft - Consider hiding HUD")
            end
        elseif not isInVehicle and wasInVehicle then
            -- Show HUD when exiting vehicle
            -- exports['5mg-hud']:showHUD()
            print("Exited vehicle - Consider showing HUD")
        end
        
        wasInVehicle = isInVehicle
    end
end)

print("^2[5MG-HUD Integration Example]^7 Example integration script loaded!")
print("^3[5MG-HUD Integration Example]^7 This is an example file - copy relevant code to your resources!")