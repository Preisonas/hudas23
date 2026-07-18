let playerData = {
    id: 0,
    number: '0000',
    bankMoney: 0
};

let serverData = {
    playerCount: 0,
    cityName: 'LT'
};

let locationData = {
    zone: 'Веспуччи-Бич',
    street: 'Паломино-авеню',
    safety: 'safe'
};

let weatherData = {
    temperature: '+15.3°',
    weather: 'Ясно',
    time: '15:50',
    date: '07.06.2025',
    day: 'Суббота'
};

function updatePlayerInfo(data) {
    if (data.id !== undefined) {
        const playerIdElement = document.getElementById('playerId');
        if (playerIdElement) {
            playerIdElement.textContent = data.id;
            playerData.id = data.id;
        }
    }
    
    if (data.number !== undefined) {
        const sessionCodeElement = document.getElementById('sessionCode');
        if (sessionCodeElement) {
            sessionCodeElement.textContent = '#' + data.number;
            playerData.number = data.number;
        }
    }
    
    if (data.bankMoney !== undefined) {
        const bankMoneyElement = document.getElementById('bankMoney');
        if (bankMoneyElement) {
            bankMoneyElement.textContent = data.bankMoney.toLocaleString();
            playerData.bankMoney = data.bankMoney;
        }
    }
}

function updateServerInfo(data) {
    if (data.playerCount !== undefined) {
        const playerCountElement = document.getElementById('playerCount');
        if (playerCountElement) {
            playerCountElement.textContent = data.playerCount;
            serverData.playerCount = data.playerCount;
        }
    }
    
    if (data.cityName !== undefined) {
        const cityNameElement = document.getElementById('cityName');
        if (cityNameElement) {
            cityNameElement.textContent = data.cityName;
            serverData.cityName = data.cityName;
        }
    }
}

function updateLocation(data) {
    if (data.zone !== undefined) {
        const zoneNameElement = document.getElementById('zoneName');
        if (zoneNameElement) {
            zoneNameElement.textContent = data.zone;
            locationData.zone = data.zone;
        }
    }
    
    if (data.street !== undefined) {
        const streetNameElement = document.getElementById('streetName');
        if (streetNameElement) {
            streetNameElement.textContent = data.street;
            locationData.street = data.street;
        }
    }
    
    if (data.safety !== undefined) {
        const safetyElement = document.getElementById('safetyStatus');
        if (safetyElement) {
            if (data.safety === 'safe') {
                safetyElement.textContent = 'БЕЗОПАСНО';
                safetyElement.className = 'safety-safe';
            } else {
                safetyElement.textContent = 'ОПАСНО';
                safetyElement.className = 'safety-danger';
            }
            locationData.safety = data.safety;
        }
    }
}

function updateWeatherTime(data) {
    if (data.temperature !== undefined) {
        const temperatureElement = document.getElementById('temperature');
        if (temperatureElement) {
            temperatureElement.textContent = data.temperature;
            weatherData.temperature = data.temperature;
        }
    }
    
    if (data.weather !== undefined) {
        const weatherElement = document.getElementById('weather');
        if (weatherElement) {
            weatherElement.textContent = data.weather;
            weatherData.weather = data.weather;
        }
    }
    
    if (data.day !== undefined) {
        const dayElement = document.getElementById('day');
        if (dayElement) {
            dayElement.textContent = data.day;
            weatherData.day = data.day;
        }
    }
}

function updateWeaponInfo(data) {
    const weaponInfoElement = document.getElementById('weaponInfo');
    const weaponAmmoElement = document.getElementById('weaponAmmo');
    const weaponIconElement = document.getElementById('weaponIcon');
    
    if (data.hasWeapon && weaponInfoElement && weaponAmmoElement) {
        weaponInfoElement.style.display = 'flex';
        weaponAmmoElement.innerHTML = `<span style="color: white;">${data.currentAmmo}</span>/<span style="color: #888888;">${data.totalAmmo}</span>`;
        
        if (weaponIconElement) {
            const weaponIcons = {
                'pistol': 'fa-gun',
                'rifle': 'fa-gun',
                'shotgun': 'fa-gun',
                'smg': 'fa-gun',
                'sniper': 'fa-crosshairs',
                'heavy': 'fa-bomb',
                'melee': 'fa-sword',
                'thrown': 'fa-hand-rock',
                'default': 'fa-gun'
            };
            
            const iconClass = weaponIcons[data.weaponType] || weaponIcons['default'];
            weaponIconElement.className = `fa-solid ${iconClass}`;
        }
    } else if (weaponInfoElement) {
        weaponInfoElement.style.display = 'none';
    }
}

function updateWantedStars(data) {
    const wantedStarsElement = document.getElementById('wantedStars');
    
    if (data.stars > 0 && wantedStarsElement) {
        wantedStarsElement.style.display = 'flex';
        
        for (let i = 1; i <= 5; i++) {
            const starElement = document.getElementById(`star${i}`);
            if (starElement) {
                if (i <= data.stars) {
                    starElement.classList.add('active');
                } else {
                    starElement.classList.remove('active');
                }
            }
        }
    } else if (wantedStarsElement) {
        wantedStarsElement.style.display = 'none';
    }
}

function showHUD() {
    document.body.style.opacity = '1';
    document.body.style.visibility = 'visible';
    document.body.style.transition = 'opacity 0.3s ease-in-out';
}

function hideHUD() {
    document.body.style.opacity = '0';
    document.body.style.visibility = 'hidden';
    document.body.style.transition = 'opacity 0.3s ease-in-out';
}

function initializeHUD() {
    document.body.style.opacity = '1';
    document.body.style.visibility = 'visible';
}

function handleSafeZoneUpdate(data) {
    const safezone = data.safezone;
    const aspectRatio = data.aspectRatio;
    const screenWidth = data.resX;
    const screenHeight = data.resY;
    
    console.log(`SafeZone Update - Aspect Ratio: ${aspectRatio.toFixed(2)}, Resolution: ${screenWidth}x${screenHeight}`);
    
    const infoPanel = document.querySelector('.info-panel');
    
    if (infoPanel) {
        const safeZoneOffset = (1.0 - safezone) * 50;
        let adjustedLeft = 5 + safeZoneOffset;
        
        if ((screenWidth === 1280 && screenHeight === 1024) || (screenWidth === 1024 && screenHeight === 768)) {
            adjustedLeft = 50;
            console.log('Applied specific resolution positioning');
        } else if (aspectRatio >= 1.24 && aspectRatio <= 1.26) {
            adjustedLeft = 22;
            console.log('Applied 5:4 aspect ratio positioning');
        } else if (aspectRatio >= 1.32 && aspectRatio <= 1.34) {
            adjustedLeft = 21;
            console.log('Applied 4:3 aspect ratio positioning');
        } else if (aspectRatio >= 1.49 && aspectRatio <= 1.51) {
            adjustedLeft = 19;
            console.log('Applied 3:2 aspect ratio positioning');
        } else if (aspectRatio >= 1.59 && aspectRatio <= 1.61) {
            adjustedLeft = 18;
            console.log('Applied 16:10 aspect ratio positioning');
        } else if (aspectRatio >= 1.66 && aspectRatio <= 1.68) {
            adjustedLeft = 17;
            console.log('Applied 5:3 aspect ratio positioning');
        } else if (aspectRatio >= 1.76 && aspectRatio <= 1.78) {
            adjustedLeft = 16;
            console.log('Applied 16:9 aspect ratio positioning');
        } else if (aspectRatio >= 2.3) {
            adjustedLeft = 15;
            console.log('Applied ultrawide aspect ratio positioning');
        } else {
            console.log('Applied default positioning');
        }
        
        infoPanel.style.left = adjustedLeft + 'vw';
    }
}

function checkAndUpdateInfoPanel() {
    const aspectRatio = window.innerWidth / window.innerHeight;
    const screenWidth = window.innerWidth;
    const screenHeight = window.innerHeight;
    
    console.log(`Manual Update - Aspect Ratio: ${aspectRatio.toFixed(2)}, Resolution: ${screenWidth}x${screenHeight}`);
    
    const infoPanel = document.querySelector('.info-panel');
    
    if (infoPanel) {
        let adjustedLeft = 17;
        
        if ((screenWidth === 1280 && screenHeight === 1024) || (screenWidth === 1024 && screenHeight === 768)) {
            adjustedLeft = 50;
            console.log('Applied specific resolution positioning');
        } else if (aspectRatio >= 1.24 && aspectRatio <= 1.26) {
            adjustedLeft = 20;
            console.log('Applied 5:4 aspect ratio positioning');
        } else if (aspectRatio >= 1.32 && aspectRatio <= 1.34) {
            adjustedLeft = 16;
            console.log('Applied 4:3 aspect ratio positioning');
        } else if (aspectRatio >= 1.49 && aspectRatio <= 1.51) {
            adjustedLeft = 50;
            console.log('Applied 3:2 aspect ratio positioning');
        } else if (aspectRatio >= 1.59 && aspectRatio <= 1.61) {
            adjustedLeft = 18;
            console.log('Applied 16:10 aspect ratio positioning');
        } else if (aspectRatio >= 1.66 && aspectRatio <= 1.68) {
            adjustedLeft = 16;
            console.log('Applied 5:3 aspect ratio positioning');
        } else if (aspectRatio >= 1.76 && aspectRatio <= 1.78) {
            adjustedLeft = 15;
            console.log('Applied 16:9 aspect ratio positioning');
        } else if (aspectRatio >= 2.3) {
            adjustedLeft = 15;
            console.log('Applied ultrawide aspect ratio positioning');
        } else {
            console.log('Applied default positioning');
        }
        
        infoPanel.style.left = adjustedLeft + 'vw';
        infoPanel.style.setProperty('left', adjustedLeft + 'vw', 'important');
    }
}

window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'updatePlayerInfo':
            updatePlayerInfo(data.data);
            break;
            
        case 'updateServerInfo':
            updateServerInfo(data.data);
            break;
            
        case 'updateLocation':
            updateLocation(data.data);
            break;
            
        case 'updateWeatherTime':
            updateWeatherTime(data.data);
            break;
            
        case 'updateWeapon':
            updateWeaponInfo(data.data);
            break;
            
        case 'updateWantedStars':
            updateWantedStars(data.data);
            break;
            
        case 'showHUD':
            showHUD();
            break;
            
        case 'hideHUD':
            hideHUD();
            break;
            
        case 'updateAll':
            if (data.data.player) updatePlayerInfo(data.data.player);
            if (data.data.server) updateServerInfo(data.data.server);
            if (data.data.location) updateLocation(data.data.location);
            if (data.data.weather) updateWeatherTime(data.data.weather);
            if (data.data.weapon) updateWeaponInfo(data.data.weapon);
            if (data.data.wantedStars) updateWantedStars(data.data.wantedStars);
            break;
            
        case 'updateSafeZone':
            handleSafeZoneUpdate(data.data);
            break;
            
        case 'refreshHUD':
            checkAndUpdateInfoPanel();
            break;
            
        case 'toggleSettings':
            toggleSettings(data.data.visible, data.data.keybindsVisible);
            break;
            
        case 'toggleKeybinds':
            toggleKeybindsVisibility(data.data.visible);
            break;
    }
});

document.addEventListener('DOMContentLoaded', function() {
    initializeHUD();
    updatePlayerInfo(playerData);
    updateServerInfo(serverData);
    checkAndUpdateInfoPanel();
});

function updateClock() {
    const now = new Date();
    const time = now.toLocaleTimeString('en-GB', { 
        hour: '2-digit', 
        minute: '2-digit',
        hour12: false 
    });
    
    const date = now.toLocaleDateString('en-GB', {
        day: '2-digit',
        month: '2-digit',
        year: 'numeric'
    }).replace(/\//g, '.');
    
    const timeDateElement = document.getElementById('timeDate');
    if (timeDateElement) {
        timeDateElement.innerHTML = `${time} <span style="color: #B0B0B0;">${date}</span>`;
    }
}

setInterval(updateClock, 1000);

function toggleSettings(visible, keybindsVisible) {
    const settingsUI = document.getElementById('settingsUI');
    const keybindsToggle = document.getElementById('keybindsToggle');
    const toggleText = keybindsToggle.querySelector('.toggle-text');
    
    if (visible) {
        settingsUI.style.display = 'flex';
        if (keybindsVisible) {
            keybindsToggle.classList.remove('off');
            toggleText.textContent = 'ON';
        } else {
            keybindsToggle.classList.add('off');
            toggleText.textContent = 'OFF';
        }
    } else {
        settingsUI.style.display = 'none';
    }
}

function toggleKeybindsVisibility(visible) {
    const keybindsPanel = document.getElementById('keybindsPanel');
    const keybindsToggle = document.getElementById('keybindsToggle');
    const toggleText = keybindsToggle.querySelector('.toggle-text');
    
    if (visible) {
        keybindsPanel.style.display = 'block';
        keybindsToggle.classList.remove('off');
        toggleText.textContent = 'ON';
    } else {
        keybindsPanel.style.display = 'none';
        keybindsToggle.classList.add('off');
        toggleText.textContent = 'OFF';
    }
}

function closeSettings() {
    if (window.invokeNative) {
        fetch(`https://5mg-hud/closeSettings`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify({})
        }).catch(() => {});
    }
}

function toggleKeybinds() {
    if (window.invokeNative) {
        fetch(`https://5mg-hud/toggleKeybinds`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify({})
        }).catch(() => {});
    }
}