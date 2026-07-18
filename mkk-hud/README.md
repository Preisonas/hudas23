# 5MG-HUD - FiveM ESX Overextended HUD

A modern, customizable HUD system for FiveM ESX Overextended servers with auto-apply codes and comprehensive hide/show functionality.

## Features

- **Modern Design**: Clean, professional interface with smooth animations
- **ESX Integration**: Full compatibility with ESX Overextended
- **Auto-Apply Codes**: Automatically applies and updates player data
- **Hide/Show Commands**: Complete HUD visibility control
- **Trigger Events**: External script integration support
- **Export Functions**: Easy integration with other resources
- **Admin Controls**: Server-side HUD management
- **Real-time Updates**: Live player count, money, location, and weather
- **Multi-language Support**: Russian translations included
- **Responsive Design**: Works on all screen resolutions

## Installation

1. Place the `5mg-hud` folder in your `resources/[core]/[customs]/` directory
2. Add `ensure 5mg-hud` to your `server.cfg`
3. Restart your server

## Commands

### Player Commands
- `/hudh` - Hide the HUD
- `/hudo` - Show the HUD  
- `/hud` - Toggle HUD visibility (legacy command)

### Admin Commands (Requires admin permissions)
- `/hudhide [playerid]` - Hide HUD for specific player (or all if no ID provided)
- `/hudshow [playerid]` - Show HUD for specific player (or all if no ID provided)
- `/setcityname <name>` - Set the city name displayed in HUD
- `/hudstatus` - Check HUD system status

## Trigger Events

### Client Events
```lua
-- Hide HUD
TriggerEvent('5mg-hud:hideHUD')

-- Show HUD
TriggerEvent('5mg-hud:showHUD')

-- Toggle HUD
TriggerEvent('5mg-hud:toggleHUD')
```

### Server Events
```lua
-- Hide HUD for specific player
TriggerClientEvent('5mg-hud:hideHUD', playerId)

-- Show HUD for specific player
TriggerClientEvent('5mg-hud:showHUD', playerId)

-- Toggle HUD for specific player
TriggerClientEvent('5mg-hud:toggleHUD', playerId)
```

## Export Functions

### Client Exports
```lua
-- Hide HUD
exports['5mg-hud']:hideHUD()

-- Show HUD
exports['5mg-hud']:showHUD()

-- Toggle HUD (returns current visibility state)
local isVisible = exports['5mg-hud']:toggleHUD()

-- Check if HUD is visible
local isVisible = exports['5mg-hud']:isHUDVisible()
```

### Server Exports
```lua
-- Hide HUD for specific player
local success = exports['5mg-hud']:hideHUDForPlayer(playerId)

-- Show HUD for specific player
local success = exports['5mg-hud']:showHUDForPlayer(playerId)

-- Toggle HUD for specific player
local success = exports['5mg-hud']:toggleHUDForPlayer(playerId)

-- Hide HUD for all players
local playerCount = exports['5mg-hud']:hideHUDForAll()

-- Show HUD for all players
local playerCount = exports['5mg-hud']:showHUDForAll()
```

## Integration Examples

### Hide HUD during cutscenes
```lua
-- In your cutscene script
exports['5mg-hud']:hideHUD()
-- ... cutscene code ...
exports['5mg-hud']:showHUD()
```

### Hide HUD for specific events
```lua
-- In your event script
RegisterNetEvent('myevent:startEvent')
AddEventHandler('myevent:startEvent', function()
    TriggerEvent('5mg-hud:hideHUD')
end)

RegisterNetEvent('myevent:endEvent')
AddEventHandler('myevent:endEvent', function()
    TriggerEvent('5mg-hud:showHUD')
end)
```

### Server-side player management
```lua
-- Hide HUD when player enters admin mode
RegisterCommand('adminmode', function(source, args, rawCommand)
    if IsPlayerAceAllowed(source, 'admin') then
        exports['5mg-hud']:hideHUDForPlayer(source)
        -- ... admin mode code ...
    end
end, false)
```

## Configuration

### Customizing City Name
Use the `/setcityname` command or modify the default in `client/main.lua`:
```lua
server = {
    playerCount = playerCount,
    cityName = 'Your City Name' -- Change this
}
```

### Customizing Translations
Modify the translation tables in `client/main.lua`:
```lua
local weatherTranslations = {
    ['CLEAR'] = 'Clear', -- Change translations here
    -- ... more translations
}
```

### Styling
Modify `html/style.css` to customize the appearance:
```css
.top-right-container {
    /* Customize HUD positioning and styling */
}
```

## Auto-Apply Features

The HUD automatically applies and updates:
- Player ID and server information
- Money (cash and bank) from ESX accounts
- Real-time location and street names
- Weather conditions and temperature
- Player count and server status
- Time and date information

## Compatibility

- **ESX Version**: ESX Overextended (Legacy compatible)
- **FiveM Version**: Latest builds
- **Dependencies**: es_extended
- **Conflicts**: May conflict with other HUD resources

## Troubleshooting

### HUD not showing
1. Check console for errors
2. Ensure ESX is loaded before 5mg-hud
3. Verify player has loaded properly (`esx:playerLoaded` event)

### Commands not working
1. Check permissions for admin commands
2. Ensure resource is started after ESX
3. Verify command syntax

### Money not updating
1. Check ESX account configuration
2. Ensure `esx:setAccountMoney` events are firing
3. Verify ESX integration is working

## Support

For support and updates, check the resource documentation or contact the development team.

## License

This resource is provided as-is for FiveM server use. Modify and distribute according to your server's needs.

---

**Version**: 1.0.0  
**Author**: Custom HUD Development Team  
**Compatible**: ESX Overextended, FiveM Latest