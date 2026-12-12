--==============================================================================
-- ASCI Remake - FiveM NUI Client Script
-- Toggle Menu: F5 (Configurable in Settings -> Main)
-- Navigation : Up/Down (Select), Left/Right (Adjust), Enter (Confirm), Backspace (Back)
-- Tab Switch : Q / E or click tab pills
--==============================================================================

local Menu = {
    open = false,
    page = "main",
    subtitle = "MAIN MENU",
    cursor = 1,
    stack = {},
    posX = 0.022,
    posY = 0.06,
    accent = { r = 245, g = 185, b = 45 },
    accentIndex = 1,
    keybindIndex = 1,
    watermark = true,
    sounds = true,
}

local Keybinds = {
    { label = "F5", code = 166 },
    { label = "F6", code = 167 },
    { label = "F7", code = 168 },
    { label = "F9", code = 56 },
    { label = "F10", code = 57 },
    { label = "F11", code = 344 },
    { label = "INSERT", code = 121 },
    { label = "DELETE", code = 178 },
}

local ThemePresets = {
    { label = "ASCI Gold", r = 245, g = 185, b = 45 },
    { label = "Crimson Red", r = 225, g = 55, b = 65 },
    { label = "Cyber Blue", r = 55, g = 165, b = 250 },
    { label = "Neon Purple", r = 175, g = 85, b = 245 },
    { label = "Emerald Green", r = 55, g = 215, b = 120 },
    { label = "Pure White", r = 240, g = 240, b = 240 },
}

local TabGroups = {
    self = {
        { id = "self_health", label = "Health" },
        { id = "self_movement", label = "Movement" },
        { id = "self_wardrobe", label = "Wardrobe" },
        { id = "self_peds", label = "Peds" },
        { id = "self_emotes", label = "Animations" },
        { id = "self_walkstyles", label = "Walk Styles" },
    },
    players = {
        { id = "players", label = "List" },
        { id = "players_all", label = "All Players" },
    },
    player_sub = {
        { id = "player_actions", label = "Info" },
        { id = "player_troll", label = "Troll" },
        { id = "player_vehicle", label = "Vehicle" },
    },
    vehicle = {
        { id = "veh_spawner", label = "Spawner" },
        { id = "veh_addons", label = "Addons" },
        { id = "veh_yours", label = "Your Vehicle" },
        { id = "veh_tuning", label = "Tuning" },
    },
    radar = {
        { id = "radar_list", label = "Vehicle List" },
        { id = "radar_options", label = "Vehicle Options" },
    },
    weapon = {
        { id = "weapon_general", label = "General" },
        { id = "weapon_visuals", label = "Visuals" },
        { id = "weapon_play", label = "Play Game" },
    },
    visuals = {
        { id = "visuals_esp", label = "ESP" },
        { id = "visuals_customize", label = "Customize" },
        { id = "visuals_world", label = "World" },
    },
    settings = {
        { id = "settings_main", label = "Main" },
        { id = "settings_binds", label = "Binds" },
        { id = "settings_configs", label = "Configs" },
        { id = "settings_teleports", label = "Teleports" },
    },
}

local State = {
    -- Self Health
    reviveMode = 1,
    godmode = false,
    semiGodmode = false,
    autoHeal = false,
    autoArmor = false,
    maxHealthVal = 200,
    invisible = false,
    tinyPed = false,

    -- Self Movement
    noclip = false,
    noclipSpeed = 1.5,
    freecam = false,
    freecamSpeed = 1.5,
    freecamMagneto = false,
    freecamMode = 1, -- 1: Teleport, 2: Magneto, 3: Car Shoot
    flyMode = false,
    flySpeed = 2.0,
    fastRun = false,
    runMultiplier = 1.49,
    superJump = false,
    fastSwim = false,
    superSlide = false,
    infStamina = false,
    noRagdoll = false,
    healthVal = 200,
    armorVal = 100,

    -- Wardrobe
    hairIndex = 0,
    maskIndex = 0,
    torsoIndex = 0,
    pantsIndex = 0,
    shoesIndex = 0,
    hatIndex = -1,
    glassesIndex = -1,

    -- Peds
    onlyOnYourScreen = false,
    localOnlyPed = nil,
    keepClothes = false,
    keepClipset = false,

    -- Players
    selectedPlayer = nil,
    spectatingPlayer = nil,

    -- Vehicle
    spawnInVehicle = true,
    spawnMaxed = true,
    spawnLocked = false,
    despawnOld = false,
    lastSpawnedVeh = nil,
    selectedVehCategory = "Super",
    vehGod = false,
    vehAutoRepair = false,
    hornBoost = false,
    hornBoostPower = 45.0,
    shiftBoost = false,
    vehicleJump = false,
    driftMode = false,
    flyVehicle = false,
    engineBoost = false,
    instantBrake = false,
    autoFlip = false,
    seatbelt = false,
    rainbowPaint = false,
    invisibleVeh = false,
    noGravityVeh = false,
    neonEnabled = false,
    windowTintIndex = 1,

    -- Weapon
    selectedWeaponCategory = "Pistols",
    infAmmo = false,
    infClip = false,
    rapidFire = false,
    explosiveAmmo = false,
    fireAmmo = false,
    oneShot = false,
    damageMult = 1.0,
    invisibleWeapon = false,
    rainbowWeaponTint = false,
    deleteGun = false,
    teleportGun = false,
    explosionGun = false,
    gravityGun = false,
    vehicleGun = false,
    pedGun = false,
    eyesRocket = false,
    holdVehicleInHand = false,
    heldVehicle = nil,

    -- Radar
    radarRange = 300.0,
    radarFreeOnly = false,
    selectedRadarVeh = nil,

    -- Visuals
    espBoxes = false,
    espSkeleton = false,
    espNames = false,
    espDistance = false,
    espHealth = false,
    espLines = false,
    espVehicles = false,
    espShowDead = false,
    espRange = 300.0,
    nightVision = false,
    thermalVision = false,
    clearVision = false,
    crosshair = false,
    fovOverride = false,
    customFov = 70.0,
    largeMinimap = false,
    lockTime = false,
    timeHour = 12,
    weatherIndex = 1,
    blackout = false,

    -- Protections
    antiRagdoll = false,
    antiTaze = false,
    antiFreeze = false,
    antiFire = false,
    antiExplosion = false,
    antiAttach = false,
    antiParticle = false,
    antiWeaponRemove = false,
    antiVehicleKick = false,

    -- FiveM
    antiAfk = false,
    hideHud = false,
    forceRadar = false,
    streamerMode = false,

    -- Search & Internal
    searchQuery = "",
    rainbowHue = 0.0,

    -- Feature Keybinds (1=None, 2=F9, 3=F6, 4=F7, 5=X, 6=G)
    bindNoclip = 1,
    bindFreecam = 1,
    bindFly = 1,
    bindGodmode = 1,
}

--==============================================================================
-- Static Data
--==============================================================================

local ReviveModes = { "Native", "Hospital", "Instant" }
local FreecamModes = { "Teleport", "Magneto", "Car Shoot" }
local FeatureBindLabels = { "None", "F9", "F6", "F7", "X", "G" }
local FeatureBindCodes = { 0, 56, 167, 168, 73, 47 }

local PedPresets = {
    -- Addon / Character Peds (work on servers with streamed addon peds)
    { label = "Mario", model = "mario" },
    { label = "Luigi", model = "luigi" },
    { label = "Yoshi", model = "yoshi" },
    { label = "SpongeBob", model = "spongebob" },
    { label = "Goku", model = "goku" },
    { label = "Naruto", model = "naruto" },
    { label = "Deadpool", model = "deadpool" },
    { label = "Spiderman", model = "spiderman" },
    { label = "Batman", model = "batman" },
    { label = "Shrek", model = "shrek" },
    { label = "Walter White", model = "walterwhite" },
    { label = "Mr. Bean", model = "mrbean" },
    { label = "Sonic", model = "sonic" },
    { label = "CJ (San Andreas)", model = "cj" },
    { label = "Kermit", model = "kermit" },
    { label = "Darth Vader", model = "darthvader" },
    -- Standard GTA V Peds
    { label = "MP Male", model = "mp_m_freemode_01" },
    { label = "MP Female", model = "mp_f_freemode_01" },
    { label = "Alien", model = "s_m_m_movalien_01" },
    { label = "Astronaut", model = "s_m_m_movspace_01" },
    { label = "Clown", model = "s_m_y_clown_01" },
    { label = "Bigfoot", model = "ig_orleans" },
    { label = "Chimp", model = "a_c_chimp" },
    { label = "Husky", model = "a_c_husky" },
    { label = "Mountain Lion", model = "a_c_mtlion" },
    { label = "Cat", model = "a_c_cat_01" },
    { label = "Rat", model = "a_c_rat" },
    { label = "Bodybuilder", model = "u_m_y_babyd" },
    { label = "SWAT", model = "s_m_y_swat_01" },
    { label = "Marine", model = "s_m_y_marine_03" },
    { label = "Firefighter", model = "s_m_y_fireman_01" },
    { label = "Zombie", model = "u_m_y_zombie_01" },
    { label = "Impotent Rage", model = "u_m_y_imporage" },
    { label = "Jesus", model = "u_m_m_jesus_01" },
}

local Walkstyles = {
    { label = "Reset Walk Style", clipset = nil },
    { label = "Walk Male", clipset = "move_m@confident" },
    { label = "Walk Alien", clipset = "move_m@alien" },
    { label = "Walk Brave", clipset = "move_m@brave" },
    { label = "Walk Gangster", clipset = "move_m@gangster@generic" },
    { label = "Walk Injured", clipset = "move_m@injured" },
    { label = "Walk Quick", clipset = "move_m@quick" },
    { label = "Walk Swagger", clipset = "move_m@swagger" },
    { label = "Walk Drunk", clipset = "move_m@drunk@verydrunk" },
    { label = "Walk Fat", clipset = "move_m@fat@a" },
    { label = "Walk Tough", clipset = "move_m@tough_guy@" },
    { label = "Walk Hipster", clipset = "move_m@hipster@a" },
    { label = "Walk Hobo", clipset = "move_m@hobo@a" },
    { label = "Walk Cop", clipset = "move_m@business@a" },
}

local Emotes = {
    { label = "Dance", dict = "anim@amb@nightclub@dancers@solomun_entourage@", anim = "mi_dance_facedj_17_v1_male^1", flag = 1 },
    { label = "Pole Dance", dict = "mini@strip_club@pole_dance@pole_dance1", anim = "pd_dance_01", flag = 1 },
    { label = "Pushups", dict = "amb@world_human_push_ups@male@base", anim = "base", flag = 1 },
    { label = "Situps", dict = "amb@world_human_sit_ups@male@base", anim = "base", flag = 1 },
    { label = "Wave", dict = "friends@frj@ig_1", anim = "wave_a", flag = 49 },
    { label = "Salute", dict = "anim@mp_player_intincarsalutestd@ds@", anim = "idle_a", flag = 49 },
    { label = "Clap", dict = "amb@world_human_cheering@male_a", anim = "base", flag = 1 },
    { label = "Mechanic", dict = "mini@repair", anim = "fixing_a_ped", flag = 1 },
    { label = "Lean", dict = "amb@world_human_leaning@male@wall@back@foot_up@idle_a", anim = "idle_a", flag = 1 },
    { label = "Smoke", scenario = "WORLD_HUMAN_SMOKING" },
    { label = "Drink", scenario = "WORLD_HUMAN_DRINKING" },
    { label = "Sit", scenario = "WORLD_HUMAN_PICNIC" },
    { label = "Yoga", scenario = "WORLD_HUMAN_YOGA" },
    { label = "Binoculars", scenario = "WORLD_HUMAN_BINOCULARS" },
}

local VehicleCategoryOrder = {
    "Super", "Sports", "Muscle", "Off-Road", "Motorcycles", "Helicopters", "Planes", "Boats", "Commercial"
}

local VehicleCategories = {
    Super = {
        { label = "Adder", model = "adder" }, { label = "Zentorno", model = "zentorno" },
        { label = "T20", model = "t20" }, { label = "Osiris", model = "osiris" },
        { label = "XA-21", model = "xa21" }, { label = "Vagner", model = "vagner" },
        { label = "Krieger", model = "krieger" }, { label = "Emerus", model = "emerus" },
        { label = "Deveste Eight", model = "deveste" }, { label = "Ignus", model = "ignus" },
    },
    Sports = {
        { label = "Elegy RH8", model = "elegy2" }, { label = "Jester", model = "jester" },
        { label = "Kuruma Armored", model = "kuruma2" }, { label = "Sultan RS", model = "sultanrs" },
        { label = "Pariah", model = "pariah" }, { label = "Itali GTO", model = "italigto" },
        { label = "Jugular", model = "jugular" }, { label = "Vectre", model = "vectre" },
    },
    Muscle = {
        { label = "Dominator", model = "dominator" }, { label = "Gauntlet", model = "gauntlet" },
        { label = "Dukes", model = "dukes" }, { label = "Sabre Turbo", model = "sabregt" },
        { label = "Buffalo STX", model = "buffalo4" },
    },
    ["Off-Road"] = {
        { label = "Dubsta 6x6", model = "dubsta3" }, { label = "Insurgent", model = "insurgent" },
        { label = "Trophy Truck", model = "trophytruck" }, { label = "Kamacho", model = "kamacho" },
        { label = "Draugur", model = "draugur" },
    },
    Motorcycles = {
        { label = "Bati 801", model = "bati" }, { label = "Hakuchou Drag", model = "hakuchou2" },
        { label = "Shotaro", model = "shotaro" }, { label = "Oppressor Mk II", model = "oppressor2" },
        { label = "Shinobi", model = "shinobi" },
    },
    Helicopters = {
        { label = "Buzzard Attack", model = "buzzard" }, { label = "Savage", model = "savage" },
        { label = "Akula", model = "akula" }, { label = "FH-1 Hunter", model = "hunter" },
        { label = "Sparrow", model = "sparrow" },
    },
    Planes = {
        { label = "P-996 Lazer", model = "lazer" }, { label = "Hydra", model = "hydra" },
        { label = "Luxor", model = "luxor" }, { label = "B-11 Strikeforce", model = "strikeforce" },
        { label = "F-160 Raiju", model = "raiju" },
    },
    Boats = {
        { label = "Dinghy", model = "dinghy" }, { label = "Jetmax", model = "jetmax" },
        { label = "Seashark", model = "seashark" }, { label = "Longfin", model = "longfin" },
    },
    Commercial = {
        { label = "Phantom Wedge", model = "phantom2" }, { label = "Hauler Custom", model = "hauler2" },
        { label = "Terbyte", model = "terbyte" },
    },
}

local WeaponCategoryOrder = {
    "Pistols", "SMGs", "Rifles", "Shotguns", "Snipers", "Heavy", "Melee"
}

local WeaponCategories = {
    Pistols = {
        { label = "Pistol", hash = "WEAPON_PISTOL" }, { label = "Pistol Mk II", hash = "WEAPON_PISTOL_MK2" },
        { label = "Combat Pistol", hash = "WEAPON_COMBATPISTOL" }, { label = "AP Pistol", hash = "WEAPON_APPISTOL" },
        { label = "Pistol .50", hash = "WEAPON_PISTOL50" }, { label = "Heavy Revolver", hash = "WEAPON_REVOLVER" },
    },
    SMGs = {
        { label = "Micro SMG", hash = "WEAPON_MICROSMG" }, { label = "SMG", hash = "WEAPON_SMG" },
        { label = "SMG Mk II", hash = "WEAPON_SMG_MK2" }, { label = "Combat PDW", hash = "WEAPON_COMBATPDW" },
    },
    Rifles = {
        { label = "Assault Rifle", hash = "WEAPON_ASSAULTRIFLE" }, { label = "Carbine Rifle", hash = "WEAPON_CARBINERIFLE" },
        { label = "Carbine Mk II", hash = "WEAPON_CARBINERIFLE_MK2" }, { label = "Special Carbine", hash = "WEAPON_SPECIALCARBINE" },
    },
    Shotguns = {
        { label = "Pump Shotgun", hash = "WEAPON_PUMPSHOTGUN" }, { label = "Assault Shotgun", hash = "WEAPON_ASSAULTSHOTGUN" },
        { label = "Combat Shotgun", hash = "WEAPON_COMBATSHOTGUN" },
    },
    Snipers = {
        { label = "Sniper Rifle", hash = "WEAPON_SNIPERRIFLE" }, { label = "Heavy Sniper", hash = "WEAPON_HEAVYSNIPER" },
        { label = "Heavy Sniper Mk II", hash = "WEAPON_HEAVYSNIPER_MK2" },
    },
    Heavy = {
        { label = "RPG", hash = "WEAPON_RPG" }, { label = "Minigun", hash = "WEAPON_MINIGUN" },
        { label = "Homing Launcher", hash = "WEAPON_HOMINGLAUNCHER" }, { label = "Railgun", hash = "WEAPON_RAILGUN" },
    },
    Melee = {
        { label = "Knife", hash = "WEAPON_KNIFE" }, { label = "Baseball Bat", hash = "WEAPON_BAT" },
        { label = "Machete", hash = "WEAPON_MACHETE" }, { label = "Battle Axe", hash = "WEAPON_BATTLEAXE" },
    },
}

local WeatherList = {
    "EXTRASUNNY", "CLEAR", "CLOUDS", "SMOG", "FOGGY",
    "OVERCAST", "RAIN", "THUNDER", "CLEARING", "NEUTRAL",
    "SNOW", "BLIZZARD", "XMAS", "HALLOWEEN"
}

local TeleportLocations = {
    { label = "Maze Bank Tower", x = -75.01, y = -818.21, z = 326.17 },
    { label = "LSIA Airport", x = -1037.52, y = -2970.39, z = 13.94 },
    { label = "Fort Zancudo", x = -2047.40, y = 3132.10, z = 32.81 },
    { label = "Mount Chiliad", x = 501.76, y = 5604.28, z = 797.91 },
    { label = "Sandy Shores Airfield", x = 1747.00, y = 3273.70, z = 41.12 },
    { label = "Paleto Bay", x = -275.52, y = 6228.50, z = 31.70 },
    { label = "Diamond Casino", x = 924.99, y = 47.03, z = 81.10 },
    { label = "Pillbox Hospital", x = 298.71, y = -584.56, z = 43.26 },
    { label = "Mission Row PD", x = 428.23, y = -984.28, z = 29.76 },
    { label = "Del Perro Pier", x = -1850.12, y = -1231.75, z = 13.02 },
    { label = "Vinewood Sign", x = 720.22, y = 1200.40, z = 326.40 },
    { label = "Humane Labs", x = 3616.05, y = 3737.04, z = 28.69 },
}

--==============================================================================
-- Helpers
--==============================================================================

local function Notify(msg)
    SetNotificationTextEntry("STRING")
    AddTextComponentSubstringPlayerName("~y~[PHANTOM]~s~ " .. tostring(msg))
    DrawNotification(false, true)
end

local function KeyboardInput(promptText, defaultText, maxLength)
    AddTextEntry("FMMC_KEY_TIP1", promptText or "Input")
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", defaultText or "", "", "", "", maxLength or 64)
    while UpdateOnscreenKeyboard() == 0 do
        DisableAllControlActions(0)
        Wait(0)
    end
    if UpdateOnscreenKeyboard() ~= 2 then
        return GetOnscreenKeyboardResult()
    end
    return nil
end

local function RequestModelSync(model)
    local hash = type(model) == "number" and model or GetHashKey(model)
    if not IsModelInCdimage(hash) or not IsModelValid(hash) then return nil end
    RequestModel(hash)
    local timeout = GetGameTimer() + 4000
    while not HasModelLoaded(hash) and GetGameTimer() < timeout do Wait(0) end
    return HasModelLoaded(hash) and hash or nil
end

local function RequestAnimDictSync(dict)
    if not DoesAnimDictExist(dict) then return false end
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < timeout do Wait(0) end
    return HasAnimDictLoaded(dict)
end

local function RequestClipSetSync(clipset)
    RequestAnimSet(clipset)
    local timeout = GetGameTimer() + 3000
    while not HasAnimSetLoaded(clipset) and GetGameTimer() < timeout do Wait(0) end
    return HasAnimSetLoaded(clipset)
end

local function TeleportToCoords(x, y, z)
    local ped = PlayerPedId()
    local ent = IsPedInAnyVehicle(ped, false) and GetVehiclePedIsIn(ped, false) or ped
    SetEntityCoordsNoOffset(ent, x + 0.0, y + 0.0, z + 0.0, false, false, false)
end

local function TeleportToWaypoint()
    local blip = GetFirstBlipInfoId(8)
    if not DoesBlipExist(blip) then Notify("No waypoint set.") return end
    local coords = GetBlipInfoIdCoord(blip)
    local ped = PlayerPedId()
    local ent = IsPedInAnyVehicle(ped, false) and GetVehiclePedIsIn(ped, false) or ped
    for height = 1000.0, 0.0, -25.0 do
        SetEntityCoordsNoOffset(ent, coords.x, coords.y, height, false, false, false)
        Wait(5)
        local found, z = GetGroundZFor_3dCoord(coords.x, coords.y, height, false)
        if found then
            SetEntityCoordsNoOffset(ent, coords.x, coords.y, z + 1.0, false, false, false)
            Notify("Teleported to Waypoint.")
            return
        end
    end
    SetEntityCoordsNoOffset(ent, coords.x, coords.y, coords.z + 2.0, false, false, false)
end

local function RotationToDirection(rot)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local cosX = math.abs(math.cos(rx))
    return vector3(-math.sin(rz) * cosX, math.cos(rz) * cosX, math.sin(rx))
end

local function RaycastFromCamera(distance)
    local camCoords = GetGameplayCamCoord()
    local dir = RotationToDirection(GetGameplayCamRot(2))
    local dest = vector3(camCoords.x + dir.x * distance, camCoords.y + dir.y * distance, camCoords.z + dir.z * distance)
    local ray = StartShapeTestRay(camCoords.x, camCoords.y, camCoords.z, dest.x, dest.y, dest.z, -1, PlayerPedId(), 0)
    local _, hit, endCoords, _, entityHit = GetShapeTestResult(ray)
    return hit == 1, endCoords, entityHit
end

local function HSVToRGB(h, s, v)
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    local m = i % 6
    local r, g, b = 0, 0, 0
    if m == 0 then r, g, b = v, t, p
    elseif m == 1 then r, g, b = q, v, p
    elseif m == 2 then r, g, b = p, v, t
    elseif m == 3 then r, g, b = p, q, v
    elseif m == 4 then r, g, b = t, p, v
    elseif m == 5 then r, g, b = v, p, q end
    return math.floor(r * 255), math.floor(g * 255), math.floor(b * 255)
end

local function MaxUpgradeVehicle(veh)
    if not DoesEntityExist(veh) then return end
    SetVehicleModKit(veh, 0)
    for _, modType in ipairs({ 11, 12, 13, 15, 16 }) do
        local count = GetNumVehicleMods(veh, modType)
        if count > 0 then SetVehicleMod(veh, modType, count - 1, false) end
    end
    ToggleVehicleMod(veh, 18, true)
    ToggleVehicleMod(veh, 22, true)
    SetVehicleTyresCanBurst(veh, false)
end

local function SpawnVehicleModel(modelName)
    if not modelName or modelName == "" then return end
    local hash = RequestModelSync(modelName)
    if not hash or not IsModelAVehicle(hash) then
        Notify("Invalid vehicle model: " .. tostring(modelName))
        return
    end
    if State.despawnOld and State.lastSpawnedVeh and DoesEntityExist(State.lastSpawnedVeh) then
        SetEntityAsMissionEntity(State.lastSpawnedVeh, true, true)
        DeleteVehicle(State.lastSpawnedVeh)
    end
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local veh = CreateVehicle(hash, coords.x + 2.5, coords.y + 2.5, coords.z, GetEntityHeading(ped), true, false)
    SetModelAsNoLongerNeeded(hash)
    if DoesEntityExist(veh) then
        State.lastSpawnedVeh = veh
        SetVehicleOnGroundProperly(veh)
        if State.spawnMaxed then MaxUpgradeVehicle(veh) end
        if State.spawnLocked then SetVehicleDoorsLocked(veh, 2) end
        if State.spawnInVehicle then SetPedIntoVehicle(ped, veh, -1) end
        Notify("Spawned: " .. modelName)
    end
end

local function ClearLocalOnlyPed()
    if State.localOnlyPed and DoesEntityExist(State.localOnlyPed) then
        DeleteEntity(State.localOnlyPed)
    end
    State.localOnlyPed = nil
    if not State.invisible then
        SetEntityVisible(PlayerPedId(), true, false)
    end
end

local function SetPedModelSafe(modelName)
    if not modelName or modelName == "" then return end
    local hash = RequestModelSync(modelName)
    if not hash or not IsModelAPed(hash) then
        Notify("Not streamed on this server: " .. tostring(modelName))
        return
    end
    if State.onlyOnYourScreen then
        ClearLocalOnlyPed()
        local me = PlayerPedId()
        local c = GetEntityCoords(me)
        local clone = CreatePed(4, hash, c.x, c.y, c.z, GetEntityHeading(me), false, false)
        SetEntityCollision(clone, false, false)
        SetEntityInvincible(clone, true)
        SetBlockingOfNonTemporaryEvents(clone, true)
        AttachEntityToEntity(clone, me, 0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
        SetEntityVisible(me, false, false)
        State.localOnlyPed = clone
        SetModelAsNoLongerNeeded(hash)
        Notify("Local-only ped: " .. modelName)
        return
    end
    ClearLocalOnlyPed()
    SetPlayerModel(PlayerId(), hash)
    if not State.keepClothes then
        SetPedDefaultComponentVariation(PlayerPedId())
    end
    SetModelAsNoLongerNeeded(hash)
    Notify("Ped changed: " .. modelName)
end

local function StopSpectating()
    if State.spectatingPlayer ~= nil then
        NetworkSetInSpectatorMode(false, PlayerPedId())
        State.spectatingPlayer = nil
        Notify("Spectate disabled.")
    end
end

local function GetActivePlayersList()
    local list = {}
    for _, pid in ipairs(GetActivePlayers()) do table.insert(list, pid) end
    table.sort(list, function(a, b) return GetPlayerServerId(a) < GetPlayerServerId(b) end)
    return list
end

local function DrawText3D(x, y, z, text, r, g, b)
    local onScreen, sx, sy = World3dToScreen2d(x, y, z)
    if onScreen then
        SetTextScale(0.28, 0.28)
        SetTextFont(4)
        SetTextProportional(true)
        SetTextColour(r or 255, g or 255, b or 255, 255)
        SetTextCentre(true)
        SetTextDropshadow(1, 0, 0, 0, 255)
        SetTextEntry("STRING")
        AddTextComponentSubstringPlayerName(text)
        DrawText(sx, sy)
    end
end

--==============================================================================
-- Config Persistence (KVP)
--==============================================================================

local function SaveConfig()
    SetResourceKvpInt("asci_accent_idx", Menu.accentIndex)
    SetResourceKvpInt("asci_keybind_idx", Menu.keybindIndex)
    SetResourceKvpFloat("asci_pos_x", Menu.posX)
    SetResourceKvpFloat("asci_pos_y", Menu.posY)
    SetResourceKvpInt("asci_watermark", Menu.watermark and 1 or 0)
    Notify("Config saved.")
end

local function LoadConfig()
    local ai = GetResourceKvpInt("asci_accent_idx")
    if ai and ai >= 1 and ai <= #ThemePresets then
        Menu.accentIndex = ai
        local t = ThemePresets[ai]
        Menu.accent = { r = t.r, g = t.g, b = t.b }
    end
    local ki = GetResourceKvpInt("asci_keybind_idx")
    if ki and ki >= 1 and ki <= #Keybinds then Menu.keybindIndex = ki end
    local px = GetResourceKvpFloat("asci_pos_x")
    if px and px > 0.0 then Menu.posX = px end
    local py = GetResourceKvpFloat("asci_pos_y")
    if py and py > 0.0 then Menu.posY = py end
    local wm = GetResourceKvpInt("asci_watermark")
    if wm == 0 or wm == 1 then Menu.watermark = (wm == 1) end
end

LoadConfig()

--==============================================================================
-- Navigation & Page Definitions
--==============================================================================

local GetItemsForPage
local SendMenuState

local function GetTabsForPage(page)
    for _, group in pairs(TabGroups) do
        for _, tab in ipairs(group) do
            if tab.id == page then
                local res = {}
                for _, t in ipairs(group) do
                    table.insert(res, { id = t.id, label = t.label, active = (t.id == page) })
                end
                return res
            end
        end
    end
    return { { id = page, label = Menu.subtitle or "MAIN MENU", active = true } }
end

local function PushMenu(page, subtitle)
    table.insert(Menu.stack, { page = Menu.page, subtitle = Menu.subtitle, cursor = Menu.cursor })
    Menu.page = page
    Menu.subtitle = subtitle or string.upper(page)
    Menu.cursor = 1
    SendMenuState()
end

local function PopMenu()
    if #Menu.stack > 0 then
        local prev = table.remove(Menu.stack)
        Menu.page = prev.page
        Menu.subtitle = prev.subtitle
        Menu.cursor = prev.cursor
    else
        Menu.open = false
    end
    SendMenuState()
end

local function BuildSearchCatalog()
    local catalog = {}
    local pages = {
        "self_health", "self_movement", "self_wardrobe", "self_peds", "self_emotes", "self_walkstyles",
        "veh_yours", "veh_tuning", "weapon_general", "weapon_visuals", "weapon_play",
        "visuals_esp", "visuals_customize", "visuals_world", "protections", "settings_teleports"
    }
    for _, pid in ipairs(pages) do
        for _, item in ipairs(GetItemsForPage(pid)) do
            if item.type ~= "submenu" then
                table.insert(catalog, item)
            end
        end
    end
    return catalog
end

GetItemsForPage = function(page)
    if page == "main" then
        return {
            { label = "Self", icon = "self", type = "submenu", target = "self_health", subtitle = "SELF", desc = "Health, Movement, Wardrobe, Peds, Animations & Walk Styles" },
            { label = "Players", icon = "players", type = "submenu", target = "players", subtitle = "PLAYERS", desc = "Online Players, Spectate, Troll & Vehicle Actions" },
            { label = "Vehicle", icon = "vehicle", type = "submenu", target = "veh_spawner", subtitle = "VEHICLE", desc = "Spawner, Addons, Your Vehicle & Tuning" },
            { label = "Radar", icon = "radar", type = "submenu", target = "radar_list", subtitle = "RADAR", desc = "Nearby Vehicle Radar, Unlock, Warp & Management" },
            { label = "Weapon", icon = "weapon", type = "submenu", target = "weapon_general", subtitle = "WEAPON", desc = "Weapon General, Visuals & Play Game Guns" },
            { label = "Visuals", icon = "visuals", type = "submenu", target = "visuals_esp", subtitle = "VISUALS", desc = "ESP, Customize Vision & World Weather/Time" },
            { label = "Protections", icon = "protections", type = "submenu", target = "protections", subtitle = "PROTECTIONS", desc = "Anti-Ragdoll, Anti-Taze, Anti-Freeze & Entity Protections" },
            { label = "Search", icon = "search", type = "submenu", target = "search", subtitle = "SEARCH", desc = "Search across all menu features" },
            { label = "Settings", icon = "settings", type = "submenu", target = "settings_main", subtitle = "SETTINGS", desc = "Keybinds, Configs, Themes & Teleports" },
        }

    -- SELF
    elseif page == "self_health" then
        return {
            { type = "divider", label = "Recovery" },
            { label = "Revive Mode", type = "choice", key = "reviveMode", options = ReviveModes, desc = "Select revive method" },
            { label = "Revive", type = "action", desc = "Revive your ped at current position", onSelect = function()
                local ped = PlayerPedId()
                local c = GetEntityCoords(ped)
                NetworkResurrectLocalPlayer(c.x, c.y, c.z, GetEntityHeading(ped), true, false)
                ClearPedBloodDamage(ped)
                SetEntityHealth(ped, State.maxHealthVal)
                Notify("Revived.")
            end },
            { label = "Heal", type = "action", desc = "Restore your ped's health", onSelect = function()
                local ped = PlayerPedId()
                SetEntityHealth(ped, GetEntityMaxHealth(ped))
                ClearPedBloodDamage(ped)
            end },
            { label = "Armor", type = "action", desc = "Fill armor to 100%", onSelect = function() SetPedArmour(PlayerPedId(), 100) end },
            { label = "Set Maximum Health", type = "slider", key = "maxHealthVal", min = 100, max = 500, step = 25, desc = "Adjust max ped health", onChange = function(v)
                SetPedMaxHealth(PlayerPedId(), math.floor(v))
            end },
            { label = "Health", type = "slider", key = "healthVal", min = 0, max = 500, step = 10, desc = "Set current ped health", onChange = function(v)
                SetEntityHealth(PlayerPedId(), math.floor(v))
            end },
            { label = "Armor", type = "slider", key = "armorVal", min = 0, max = 100, step = 5, desc = "Set current ped armor", onChange = function(v)
                SetPedArmour(PlayerPedId(), math.floor(v))
            end },
            { label = "Clear Injuries", type = "action", desc = "Remove blood and visible damage", onSelect = function()
                local ped = PlayerPedId()
                ClearPedBloodDamage(ped)
                ResetPedVisibleDamage(ped)
                ClearPedWetness(ped)
            end },
            { type = "divider", label = "Protection & Modifiers" },
            { label = "God Mode", type = "toggle", key = "godmode", desc = "Full invincibility" },
            { label = "Semi-God Mode", type = "toggle", key = "semiGodmode", desc = "Auto-regenerate health when damaged" },
            { label = "Auto Heal", type = "toggle", key = "autoHeal", desc = "Continuously keep health full" },
            { label = "Auto Armor", type = "toggle", key = "autoArmor", desc = "Continuously keep armor full" },
            { label = "Invisible", type = "toggle", key = "invisible", desc = "Make your ped invisible locally", onToggle = function(v)
                SetEntityVisible(PlayerPedId(), not v, false)
            end },
            { label = "Tiny Ped", type = "toggle", key = "tinyPed", desc = "Shrink ped size", onToggle = function(v)
                SetPedConfigFlag(PlayerPedId(), 223, v)
            end },
            { label = "Suicide", type = "action", warn = true, desc = "Kill your character", onSelect = function() SetEntityHealth(PlayerPedId(), 0) end },
        }

    elseif page == "self_movement" then
        return {
            { type = "divider", label = "Flight & Camera" },
            { label = "NoClip", type = "toggle", key = "noclip", desc = "Fly freely through walls (WASD + Space/Ctrl)" },
            { label = "NoClip Speed", type = "slider", key = "noclipSpeed", min = 0.2, max = 10.0, step = 0.2, desc = "Adjust NoClip speed" },
            { label = "Freecam", type = "toggle", key = "freecam", desc = "Detach camera and fly freely around the map" },
            { label = "Freecam Mode (Scroll)", type = "choice", key = "freecamMode", options = FreecamModes, desc = "Scroll in Freecam or choose action mode (E to use)" },
            { label = "Freecam Speed", type = "slider", key = "freecamSpeed", min = 0.2, max = 10.0, step = 0.2, desc = "Adjust Freecam movement speed" },
            { label = "Freecam Magneto", type = "toggle", key = "freecamMagneto", desc = "Hold E in Freecam to pull nearby vehicles to camera aim" },
            { label = "Teleport Ped to Freecam", type = "action", desc = "Teleport your ped to current Freecam position", onSelect = function()
                if State.freecam then
                    local camC = GetCamCoord(GetRenderingCam())
                    TeleportToCoords(camC.x, camC.y, camC.z)
                    Notify("Teleported to Freecam.")
                else
                    Notify("Enable Freecam first.")
                end
            end },
            { label = "Fly Mode", type = "toggle", key = "flyMode", desc = "Free flight velocity mode" },
            { label = "Fly Speed", type = "slider", key = "flySpeed", min = 0.5, max = 10.0, step = 0.5, desc = "Adjust Fly Mode speed" },
            { type = "divider", label = "On Foot" },
            { label = "Fast Run", type = "toggle", key = "fastRun", desc = "Increase sprint speed", onToggle = function(v)
                SetRunSprintMultiplierForPlayer(PlayerId(), v and State.runMultiplier or 1.0)
            end },
            { label = "Run Multiplier", type = "slider", key = "runMultiplier", min = 1.0, max = 1.49, step = 0.05, desc = "Sprint multiplier" },
            { label = "Super Jump", type = "toggle", key = "superJump", desc = "Jump extremely high" },
            { label = "Fast Swim", type = "toggle", key = "fastSwim", desc = "Increase swim speed", onToggle = function(v)
                SetSwimMultiplierForPlayer(PlayerId(), v and 1.49 or 1.0)
            end },
            { label = "Super Slide", type = "toggle", key = "superSlide", desc = "Forward boost while sprinting" },
            { label = "Infinite Stamina", type = "toggle", key = "infStamina", desc = "Never run out of stamina" },
            { label = "No Ragdoll", type = "toggle", key = "noRagdoll", desc = "Disable ped ragdoll", onToggle = function(v)
                SetPedCanRagdoll(PlayerPedId(), not v)
            end },
        }

    elseif page == "self_wardrobe" then
        return {
            { label = "Random Outfit", type = "action", desc = "Randomize all clothing & props", onSelect = function()
                SetPedRandomComponentVariation(PlayerPedId(), true)
                SetPedRandomProps(PlayerPedId())
            end },
            { label = "Reset Outfit", type = "action", desc = "Restore default ped variation", onSelect = function()
                SetPedDefaultComponentVariation(PlayerPedId())
                ClearAllPedProps(PlayerPedId())
            end },
            { label = "Hair Style", type = "slider", key = "hairIndex", min = 0, max = 80, step = 1, desc = "Cycle hair component", onChange = function(v) SetPedComponentVariation(PlayerPedId(), 2, math.floor(v), 0, 0) end },
            { label = "Mask", type = "slider", key = "maskIndex", min = 0, max = 200, step = 1, desc = "Cycle mask component", onChange = function(v) SetPedComponentVariation(PlayerPedId(), 1, math.floor(v), 0, 0) end },
            { label = "Torso", type = "slider", key = "torsoIndex", min = 0, max = 150, step = 1, desc = "Cycle torso component", onChange = function(v) SetPedComponentVariation(PlayerPedId(), 3, math.floor(v), 0, 0) end },
            { label = "Pants", type = "slider", key = "pantsIndex", min = 0, max = 150, step = 1, desc = "Cycle pants component", onChange = function(v) SetPedComponentVariation(PlayerPedId(), 4, math.floor(v), 0, 0) end },
            { label = "Shoes", type = "slider", key = "shoesIndex", min = 0, max = 120, step = 1, desc = "Cycle shoes component", onChange = function(v) SetPedComponentVariation(PlayerPedId(), 6, math.floor(v), 0, 0) end },
            { label = "Hat", type = "slider", key = "hatIndex", min = -1, max = 160, step = 1, desc = "Cycle hat prop", onChange = function(v)
                if v < 0 then ClearPedProp(PlayerPedId(), 0) else SetPedPropIndex(PlayerPedId(), 0, math.floor(v), 0, true) end
            end },
            { label = "Glasses", type = "slider", key = "glassesIndex", min = -1, max = 45, step = 1, desc = "Cycle glasses prop", onChange = function(v)
                if v < 0 then ClearPedProp(PlayerPedId(), 1) else SetPedPropIndex(PlayerPedId(), 1, math.floor(v), 0, true) end
            end },
        }

    elseif page == "self_peds" then
        local items = {
            { type = "divider", label = "Setup" },
            { label = "Only On Your Screen", type = "toggle", key = "onlyOnYourScreen", desc = "Spawn local-only ped (invisible to other players)", onToggle = function(v)
                if not v then ClearLocalOnlyPed() end
            end },
            { label = "Keep Old Clothes", type = "toggle", key = "keepClothes", desc = "Preserve clothing when switching compatible peds" },
            { type = "divider", label = "Change" },
            { label = "Custom Ped Model", type = "action", desc = "Enter any GTA V or server-streamed ped model", onSelect = function()
                local m = KeyboardInput("Enter Ped Model", "s_m_m_movalien_01", 40)
                if m and m ~= "" then SetPedModelSafe(m) end
            end },
            { label = "Reset Local Ped", type = "action", desc = "Remove local-only ped overlay", onSelect = ClearLocalOnlyPed },
            { type = "divider", label = "Addon / Custom Peds" },
        }
        for idx, p in ipairs(PedPresets) do
            if p.model == "mp_m_freemode_01" then
                table.insert(items, { type = "divider", label = "GTA V Peds" })
            end
            table.insert(items, { label = "Become " .. p.label, type = "action", desc = "Transform into " .. p.model, onSelect = function() SetPedModelSafe(p.model) end })
        end
        return items

    elseif page == "self_emotes" then
        local items = {
            { label = "Stop Animation", type = "action", desc = "Clear current animation or scenario", onSelect = function() ClearPedTasksImmediately(PlayerPedId()) end },
        }
        for _, e in ipairs(Emotes) do
            table.insert(items, { label = e.label, type = "action", desc = "Play animation: " .. e.label, onSelect = function()
                local ped = PlayerPedId()
                ClearPedTasks(ped)
                if e.scenario then
                    TaskStartScenarioInPlace(ped, e.scenario, 0, true)
                elseif RequestAnimDictSync(e.dict) then
                    TaskPlayAnim(ped, e.dict, e.anim, 8.0, -8.0, -1, e.flag or 1, 0, false, false, false)
                end
            end })
        end
        return items

    elseif page == "self_walkstyles" then
        local items = {}
        for _, w in ipairs(Walkstyles) do
            table.insert(items, { label = w.label, type = "action", desc = "Apply walk style", onSelect = function()
                local ped = PlayerPedId()
                if not w.clipset then ResetPedMovementClipset(ped, 0.25)
                elseif RequestClipSetSync(w.clipset) then SetPedMovementClipset(ped, w.clipset, 0.25) end
            end })
        end
        return items

    -- PLAYERS
    elseif page == "players" then
        local items = {
            { label = "Stop Spectating", type = "action", desc = "Exit spectator camera", onSelect = StopSpectating },
        }
        for _, pid in ipairs(GetActivePlayersList()) do
            local sid = GetPlayerServerId(pid)
            local name = GetPlayerName(pid) or "Unknown"
            table.insert(items, {
                label = string.format("[%d] %s", sid, name),
                type = "action",
                desc = "Open actions for " .. name,
                onSelect = function()
                    State.selectedPlayer = pid
                    PushMenu("player_actions", string.format("[%d] %s", sid, name))
                end
            })
        end
        return items

    elseif page == "players_all" then
        return {
            { label = "Explode All Players", type = "action", warn = true, desc = "Trigger explosion at every other player", onSelect = function()
                for _, pid in ipairs(GetActivePlayersList()) do
                    if pid ~= PlayerId() then
                        local c = GetEntityCoords(GetPlayerPed(pid))
                        AddExplosion(c.x, c.y, c.z, 2, 100.0, true, false, 1.0)
                    end
                end
            end },
            { label = "Burn All Players", type = "action", warn = true, desc = "Ignite every other player", onSelect = function()
                for _, pid in ipairs(GetActivePlayersList()) do
                    if pid ~= PlayerId() then
                        local c = GetEntityCoords(GetPlayerPed(pid))
                        AddExplosion(c.x, c.y, c.z, 12, 10.0, true, false, 0.0)
                    end
                end
            end },
            { label = "Taze All Players", type = "action", warn = true, desc = "Shoot stun projectile at all players", onSelect = function()
                local stun = GetHashKey("WEAPON_STUNGUN")
                for _, pid in ipairs(GetActivePlayersList()) do
                    if pid ~= PlayerId() then
                        local c = GetEntityCoords(GetPlayerPed(pid))
                        ShootSingleBulletBetweenCoords(c.x, c.y, c.z + 1.0, c.x, c.y, c.z - 0.5, 0, true, stun, PlayerPedId(), true, false, 1000.0)
                    end
                end
            end },
            { label = "Kick All From Vehicles", type = "action", warn = true, desc = "Clear tasks for all seated players", onSelect = function()
                for _, pid in ipairs(GetActivePlayersList()) do
                    if pid ~= PlayerId() then ClearPedTasksImmediately(GetPlayerPed(pid)) end
                end
            end },
        }

    elseif page == "player_actions" then
        local pid = State.selectedPlayer
        if not pid or not NetworkIsPlayerActive(pid) then
            return { { label = "Player disconnected", type = "action", desc = "Return to list", onSelect = PopMenu } }
        end
        local tPed = GetPlayerPed(pid)
        return {
            { label = (State.spectatingPlayer == pid) and "Spectate: ON" or "Spectate: OFF", type = "action", desc = "Toggle spectator camera on player", onSelect = function()
                if State.spectatingPlayer == pid then StopSpectating()
                else NetworkSetInSpectatorMode(true, tPed); State.spectatingPlayer = pid end
            end },
            { label = "Teleport To Player", type = "action", desc = "Teleport directly to player", onSelect = function()
                local c = GetEntityCoords(tPed)
                TeleportToCoords(c.x, c.y, c.z + 1.0)
            end },
            { label = "Teleport In Vehicle", type = "action", desc = "Warp into player's vehicle seat", onSelect = function()
                if IsPedInAnyVehicle(tPed, false) then
                    SetPedIntoVehicle(PlayerPedId(), GetVehiclePedIsIn(tPed, false), -2)
                else
                    Notify("Player is not in a vehicle.")
                end
            end },
            { label = "Steal Outfit", type = "action", desc = "Copy player's ped clothing/components", onSelect = function()
                ClonePedToTarget(tPed, PlayerPedId())
                Notify("Outfit copied.")
            end },
            { label = "Force Carry Player", type = "action", warn = true, desc = "Attach & carry selected player on shoulder", onSelect = function()
                local me = PlayerPedId()
                if RequestAnimDictSync("missfinale_c2mcs_1") then
                    TaskPlayAnim(me, "missfinale_c2mcs_1", "fin_c2_mcs_1_camman", 8.0, -8.0, -1, 49, 0, false, false, false)
                end
                AttachEntityToEntity(tPed, me, 0, 0.27, 0.15, 0.63, 0.5, 0.5, 180.0, false, false, false, false, 2, false)
                Notify("Carrying player.")
            end },
            { label = "Piggyback Player", type = "action", warn = true, desc = "Attach onto player's back (piggyback)", onSelect = function()
                local me = PlayerPedId()
                if RequestAnimDictSync("anim@arena@celeb@flat@solo@no_props@") then
                    TaskPlayAnim(me, "anim@arena@celeb@flat@solo@no_props@", "piggyback_c_player_a", 8.0, -8.0, -1, 49, 0, false, false, false)
                end
                AttachEntityToEntity(me, tPed, 0, 0.0, -0.07, 0.45, 0.5, 0.5, 0.0, false, false, false, false, 2, false)
            end },
            { label = "Attach To Player", type = "action", desc = "Attach your ped to target player", onSelect = function()
                AttachEntityToEntity(PlayerPedId(), tPed, 0, 0.0, -0.8, 0.0, 0.0, 0.0, 0.0, false, false, false, false, 2, false)
            end },
            { label = "Detach / Stop Carry", type = "action", desc = "Detach self and target & stop carry anim", onSelect = function()
                local me = PlayerPedId()
                DetachEntity(me, true, false)
                DetachEntity(tPed, true, false)
                ClearPedTasksImmediately(me)
            end },
            { label = "Clone Player Ped", type = "action", desc = "Spawn a ped clone of player", onSelect = function() ClonePed(tPed, true, false, true) end },
        }

    elseif page == "player_troll" then
        local pid = State.selectedPlayer
        local tPed = (pid and NetworkIsPlayerActive(pid)) and GetPlayerPed(pid) or 0
        return {
            { label = "Explode Player", type = "action", warn = true, desc = "Spawn explosion on target", onSelect = function()
                if DoesEntityExist(tPed) then local c = GetEntityCoords(tPed); AddExplosion(c.x, c.y, c.z, 2, 100.0, true, false, 1.0) end
            end },
            { label = "Burn Player", type = "action", warn = true, desc = "Spawn molotov fire on target", onSelect = function()
                if DoesEntityExist(tPed) then local c = GetEntityCoords(tPed); AddExplosion(c.x, c.y, c.z, 12, 10.0, true, false, 0.0) end
            end },
            { label = "Taze Player", type = "action", warn = true, desc = "Stun target player", onSelect = function()
                if DoesEntityExist(tPed) then
                    local c = GetEntityCoords(tPed)
                    ShootSingleBulletBetweenCoords(c.x, c.y, c.z + 1.0, c.x, c.y, c.z - 0.5, 0, true, GetHashKey("WEAPON_STUNGUN"), PlayerPedId(), true, false, 1000.0)
                end
            end },
            { label = "Fling / Ragdoll Up", type = "action", warn = true, desc = "Launch target upward", onSelect = function()
                if DoesEntityExist(tPed) then local c = GetEntityCoords(tPed); AddExplosion(c.x, c.y, c.z - 1.0, 29, 0.0, false, true, 0.0) end
            end },
            { label = "Cage / Prop Trap", type = "action", warn = true, desc = "Spawn frozen container prop on target", onSelect = function()
                if DoesEntityExist(tPed) then
                    local h = RequestModelSync("prop_gold_cont_01")
                    if h then
                        local c = GetEntityCoords(tPed)
                        local obj = CreateObject(h, c.x, c.y, c.z - 1.0, true, true, false)
                        FreezeEntityPosition(obj, true)
                        SetModelAsNoLongerNeeded(h)
                    end
                end
            end },
            { label = "Force Hands Up", type = "action", warn = true, desc = "Force target ped hands up animation", onSelect = function()
                if DoesEntityExist(tPed) and RequestAnimDictSync("missminuteman_1ig_2") then
                    TaskPlayAnim(tPed, "missminuteman_1ig_2", "handsup_enter", 8.0, 8.0, -1, 50, 0, false, false, false)
                end
            end },
            { label = "Spawn Angry Ped", type = "action", warn = true, desc = "Spawn hostile armed ped at target", onSelect = function()
                if DoesEntityExist(tPed) then
                    local h = RequestModelSync("s_m_y_blackops_01")
                    if h then
                        local c = GetEntityCoords(tPed)
                        local p = CreatePed(4, h, c.x + 2.0, c.y + 2.0, c.z, 0.0, true, false)
                        GiveWeaponToPed(p, GetHashKey("WEAPON_ASSAULTRIFLE"), 999, false, true)
                        TaskCombatPed(p, tPed, 0, 16)
                        SetModelAsNoLongerNeeded(h)
                    end
                end
            end },
        }

    elseif page == "player_vehicle" then
        local pid = State.selectedPlayer
        local tPed = (pid and NetworkIsPlayerActive(pid)) and GetPlayerPed(pid) or 0
        return {
            { label = "Kick From Vehicle", type = "action", warn = true, desc = "Eject target from vehicle", onSelect = function() if DoesEntityExist(tPed) then ClearPedTasksImmediately(tPed) end end },
            { label = "Warp Into Vehicle", type = "action", desc = "Teleport into passenger seat", onSelect = function()
                if DoesEntityExist(tPed) and IsPedInAnyVehicle(tPed, false) then SetPedIntoVehicle(PlayerPedId(), GetVehiclePedIsIn(tPed, false), -2) end
            end },
            { label = "Launch Vehicle", type = "action", warn = true, desc = "Apply upward force to target vehicle", onSelect = function()
                if DoesEntityExist(tPed) and IsPedInAnyVehicle(tPed, false) then
                    ApplyForceToEntity(GetVehiclePedIsIn(tPed, false), 1, 0.0, 0.0, 35.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
                end
            end },
            { label = "Burst Tires", type = "action", warn = true, desc = "Pop all tires on target vehicle", onSelect = function()
                if DoesEntityExist(tPed) and IsPedInAnyVehicle(tPed, false) then
                    local v = GetVehiclePedIsIn(tPed, false)
                    for i = 0, 7 do SetVehicleTyreBurst(v, i, true, 1000.0) end
                end
            end },
            { label = "Flip Vehicle", type = "action", warn = true, desc = "Flip target vehicle upside down", onSelect = function()
                if DoesEntityExist(tPed) and IsPedInAnyVehicle(tPed, false) then
                    local v = GetVehiclePedIsIn(tPed, false)
                    SetEntityRotation(v, 180.0, 0.0, GetEntityHeading(v), 2, true)
                end
            end },
            { label = "Repair Vehicle", type = "action", desc = "Repair target's vehicle", onSelect = function()
                if DoesEntityExist(tPed) and IsPedInAnyVehicle(tPed, false) then SetVehicleFixed(GetVehiclePedIsIn(tPed, false)) end
            end },
        }

    -- VEHICLE
    elseif page == "veh_spawner" then
        local items = {
            { type = "divider", label = "Spawn Settings" },
            { label = "Vehicle Model (Input)", type = "action", desc = "Spawn vehicle by model name", onSelect = function()
                local m = KeyboardInput("Enter Vehicle Model", "adder", 32)
                if m and m ~= "" then SpawnVehicleModel(m) end
            end },
            { label = "Spawn In Vehicle", type = "toggle", key = "spawnInVehicle", desc = "Warp into driver seat on spawn" },
            { label = "Spawn Maxed", type = "toggle", key = "spawnMaxed", desc = "Apply max performance upgrades on spawn" },
            { label = "Spawn Locked", type = "toggle", key = "spawnLocked", desc = "Lock vehicle doors on spawn" },
            { label = "Despawn Old Vehicle", type = "toggle", key = "despawnOld", desc = "Delete previously spawned vehicle" },
            { type = "divider", label = "Categories" },
        }
        for _, cat in ipairs(VehicleCategoryOrder) do
            table.insert(items, {
                label = cat, type = "submenu", desc = "Browse " .. cat .. " vehicles",
                onSelect = function() State.selectedVehCategory = cat; PushMenu("veh_spawner_cat", cat) end
            })
        end
        return items

    elseif page == "veh_spawner_cat" then
        local items = {}
        for _, v in ipairs(VehicleCategories[State.selectedVehCategory] or {}) do
            table.insert(items, { label = v.label, type = "action", desc = "Spawn " .. v.model, onSelect = function() SpawnVehicleModel(v.model) end })
        end
        return items

    elseif page == "veh_addons" then
        return {
            { label = "Spawn Custom Addon Model", type = "action", desc = "Enter custom server addon vehicle spawn name", onSelect = function()
                local m = KeyboardInput("Addon Vehicle Spawn Name", "", 40)
                if m and m ~= "" then SpawnVehicleModel(m) end
            end },
        }

    elseif page == "veh_yours" then
        return {
            { type = "divider", label = "Quick Actions" },
            { label = "Repair Vehicle", type = "action", desc = "Fix engine & body damage", onSelect = function()
                local v = GetVehiclePedIsIn(PlayerPedId(), false)
                if DoesEntityExist(v) then SetVehicleFixed(v); SetVehicleDeformationFixed(v); SetVehicleDirtLevel(v, 0.0) end
            end },
            { label = "Clean Vehicle", type = "action", desc = "Remove dirt", onSelect = function()
                local v = GetVehiclePedIsIn(PlayerPedId(), false)
                if DoesEntityExist(v) then SetVehicleDirtLevel(v, 0.0) end
            end },
            { label = "Flip Upright", type = "action", desc = "Place vehicle upright on ground", onSelect = function()
                local v = GetVehiclePedIsIn(PlayerPedId(), false)
                if DoesEntityExist(v) then SetVehicleOnGroundProperly(v) end
            end },
            { label = "Delete Vehicle", type = "action", desc = "Delete current vehicle", onSelect = function()
                local v = GetVehiclePedIsIn(PlayerPedId(), false)
                if DoesEntityExist(v) then SetEntityAsMissionEntity(v, true, true); DeleteVehicle(v) end
            end },
            { type = "divider", label = "Modifiers" },
            { label = "Vehicle God Mode", type = "toggle", key = "vehGod", desc = "Prevent vehicle damage" },
            { label = "Auto Repair Loop", type = "toggle", key = "vehAutoRepair", desc = "Automatically repair vehicle" },
            { label = "Horn Boost", type = "toggle", key = "hornBoost", desc = "Boost forward while holding Horn (E)" },
            { label = "Horn Boost Power", type = "slider", key = "hornBoostPower", min = 15.0, max = 120.0, step = 5.0, desc = "Adjust Horn Boost speed" },
            { label = "Shift Boost", type = "toggle", key = "shiftBoost", desc = "Hold Left Shift while driving for turbo speed boost" },
            { label = "Vehicle Jump", type = "toggle", key = "vehicleJump", desc = "Press Space while driving to launch vehicle upward" },
            { label = "Drift Mode", type = "toggle", key = "driftMode", desc = "Reduce tire grip for drifting", onToggle = function(val)
                local v = GetVehiclePedIsIn(PlayerPedId(), false)
                if DoesEntityExist(v) then SetVehicleReduceGrip(v, val) end
            end },
            { label = "Fly Vehicle", type = "toggle", key = "flyVehicle", desc = "Fly with your vehicle" },
            { label = "Boost Engine", type = "toggle", key = "engineBoost", desc = "Increase engine power & torque" },
            { label = "Instant Brake", type = "toggle", key = "instantBrake", desc = "Stop vehicle immediately when pressing S/Space" },
            { label = "Auto Flip", type = "toggle", key = "autoFlip", desc = "Automatically flip vehicle upright if upside down" },
            { label = "No Gravity", type = "toggle", key = "noGravityVeh", desc = "Disable vehicle gravity", onToggle = function(val)
                local v = GetVehiclePedIsIn(PlayerPedId(), false)
                if DoesEntityExist(v) then SetVehicleGravity(v, not val) end
            end },
            { label = "Seatbelt", type = "toggle", key = "seatbelt", desc = "Prevent flying through windshield", onToggle = function(val)
                SetPedCanBeKnockedOffVehicle(PlayerPedId(), val and 1 or 0)
            end },
            { label = "Rainbow Paint", type = "toggle", key = "rainbowPaint", desc = "Cycle RGB vehicle paint" },
            { label = "Invisible Vehicle", type = "toggle", key = "invisibleVeh", desc = "Hide vehicle model", onToggle = function(val)
                local v = GetVehiclePedIsIn(PlayerPedId(), false)
                if DoesEntityExist(v) then SetEntityVisible(v, not val, false) end
            end },
        }

    elseif page == "veh_tuning" then
        return {
            { label = "Max Upgrade Vehicle", type = "action", desc = "Install all max performance mods", onSelect = function()
                local v = GetVehiclePedIsIn(PlayerPedId(), false)
                if DoesEntityExist(v) then MaxUpgradeVehicle(v); Notify("Max upgraded.") end
            end },
            { label = "Custom License Plate", type = "action", desc = "Set custom plate text (max 8 chars)", onSelect = function()
                local v = GetVehiclePedIsIn(PlayerPedId(), false)
                if DoesEntityExist(v) then
                    local plate = KeyboardInput("License Plate", "ASCI", 8)
                    if plate and plate ~= "" then SetVehicleNumberPlateText(v, plate) end
                end
            end },
            { label = "Neon Underglow", type = "toggle", key = "neonEnabled", desc = "Toggle underglow matching accent color", onToggle = function(val)
                local v = GetVehiclePedIsIn(PlayerPedId(), false)
                if DoesEntityExist(v) then
                    for i = 0, 3 do SetVehicleNeonLightEnabled(v, i, val) end
                    SetVehicleNeonLightsColour(v, Menu.accent.r, Menu.accent.g, Menu.accent.b)
                end
            end },
            { label = "Window Tint", type = "slider", key = "windowTintIndex", min = 0, max = 5, step = 1, desc = "Adjust window darkness", onChange = function(val)
                local v = GetVehiclePedIsIn(PlayerPedId(), false)
                if DoesEntityExist(v) then SetVehicleWindowTint(v, math.floor(val)) end
            end },
            { label = "Random Paint", type = "action", desc = "Apply random primary & secondary color", onSelect = function()
                local v = GetVehiclePedIsIn(PlayerPedId(), false)
                if DoesEntityExist(v) then
                    SetVehicleCustomPrimaryColour(v, math.random(0, 255), math.random(0, 255), math.random(0, 255))
                    SetVehicleCustomSecondaryColour(v, math.random(0, 255), math.random(0, 255), math.random(0, 255))
                end
            end },
        }

    -- WEAPON
    elseif page == "weapon_general" then
        local items = {
            { type = "divider", label = "Loadout" },
            { label = "Give All Weapons", type = "action", desc = "Equip all GTA V weapons", onSelect = function()
                for _, cat in ipairs(WeaponCategoryOrder) do
                    for _, w in ipairs(WeaponCategories[cat]) do GiveWeaponToPed(PlayerPedId(), GetHashKey(w.hash), 9999, false, false) end
                end
                Notify("All weapons given.")
            end },
            { label = "Remove All Weapons", type = "action", desc = "Clear weapon inventory", onSelect = function() RemoveAllPedWeapons(PlayerPedId(), true) end },
            { label = "Refill Ammo", type = "action", desc = "Refill current weapon ammo", onSelect = function()
                local _, weap = GetCurrentPedWeapon(PlayerPedId(), true)
                if weap ~= 0 then SetPedAmmo(PlayerPedId(), weap, 9999) end
            end },
            { label = "Infinite Ammo", type = "toggle", key = "infAmmo", desc = "Unlimited reserve ammo" },
            { label = "No Reload", type = "toggle", key = "infClip", desc = "Never reload weapon" },
            { label = "Rapid Fire", type = "toggle", key = "rapidFire", desc = "Significantly faster fire rate" },
            { label = "Explosive Ammo", type = "toggle", key = "explosiveAmmo", warn = true, desc = "Bullets explode on impact" },
            { label = "Fire Ammo", type = "toggle", key = "fireAmmo", warn = true, desc = "Bullets ignite targets" },
            { label = "One Shot Kill", type = "toggle", key = "oneShot", warn = true, desc = "Massive bullet damage multiplier" },
        }
        for _, cat in ipairs(WeaponCategoryOrder) do
            table.insert(items, {
                label = "Give " .. cat, type = "submenu", desc = "Browse " .. cat,
                onSelect = function() State.selectedWeaponCategory = cat; PushMenu("weapon_cat", cat) end
            })
        end
        return items

    elseif page == "weapon_cat" then
        local items = {}
        for _, w in ipairs(WeaponCategories[State.selectedWeaponCategory] or {}) do
            table.insert(items, { label = w.label, type = "action", desc = "Equip " .. w.label, onSelect = function()
                GiveWeaponToPed(PlayerPedId(), GetHashKey(w.hash), 9999, false, true)
            end })
        end
        return items

    elseif page == "weapon_visuals" then
        return {
            { label = "2D Crosshair", type = "toggle", key = "crosshair", desc = "Draw centered crosshair" },
            { label = "Rainbow Weapon Tint", type = "toggle", key = "rainbowWeaponTint", desc = "Cycle weapon tint colors" },
            { label = "Invisible Weapon", type = "toggle", key = "invisibleWeapon", desc = "Hide held weapon model" },
        }

    elseif page == "weapon_play" then
        return {
            { label = "Delete Gun", type = "toggle", key = "deleteGun", warn = true, desc = "Delete any entity you shoot" },
            { label = "Teleport Gun", type = "toggle", key = "teleportGun", desc = "Teleport to where you shoot" },
            { label = "Explosion Gun", type = "toggle", key = "explosionGun", warn = true, desc = "Spawn explosion at bullet impact" },
            { label = "Gravity / Launch Gun", type = "toggle", key = "gravityGun", warn = true, desc = "Launch shot entities into the sky" },
            { label = "Vehicle Gun", type = "toggle", key = "vehicleGun", warn = true, desc = "Shoot Adder vehicles forward" },
            { label = "Ped Gun", type = "toggle", key = "pedGun", warn = true, desc = "Spawn random ped at bullet impact" },
            { label = "Eyes Rocket", type = "toggle", key = "eyesRocket", warn = true, desc = "Press E to shoot rockets from your eyes/camera" },
            { label = "Hold Vehicle In Hand", type = "toggle", key = "holdVehicleInHand", warn = true, desc = "Press Y near/aiming at a vehicle to pick up & throw it" },
        }

    -- RADAR
    elseif page == "radar_list" then
        local items = {
            { type = "divider", label = "Filter" },
            { label = "Free Vehicles Only", type = "toggle", key = "radarFreeOnly", desc = "Show only unoccupied vehicles" },
            { label = "Radar Range", type = "slider", key = "radarRange", min = 50.0, max = 1000.0, step = 50.0, desc = "Max vehicle radar distance" },
            { type = "divider", label = "Nearby Vehicles" },
        }
        local myC = GetEntityCoords(PlayerPedId())
        local handle, v = FindFirstVehicle()
        local ok = true
        repeat
            if DoesEntityExist(v) then
                local dist = #(myC - GetEntityCoords(v))
                local isFree = IsVehicleSeatFree(v, -1)
                if dist <= State.radarRange and (not State.radarFreeOnly or isFree) then
                    local vName = GetDisplayNameFromVehicleModel(GetEntityModel(v))
                    local lockStr = (GetVehicleDoorLockStatus(v) > 1) and " [LOCKED]" or ""
                    local vehHandle = v
                    table.insert(items, {
                        label = string.format("%s - %.1fm%s", vName, dist, lockStr),
                        type = "action",
                        desc = "Select vehicle for Radar options",
                        onSelect = function()
                            State.selectedRadarVeh = vehHandle
                            PushMenu("radar_options", vName)
                        end
                    })
                end
            end
            ok, v = FindNextVehicle(handle)
        until not ok
        EndFindVehicle(handle)
        return items

    elseif page == "radar_options" then
        local v = State.selectedRadarVeh
        if not v or not DoesEntityExist(v) then
            return { { label = "No vehicle selected", type = "action", desc = "Select a vehicle from Radar List", onSelect = PopMenu } }
        end
        return {
            { label = "Teleport To Vehicle", type = "action", desc = "Teleport beside selected vehicle", onSelect = function()
                local c = GetEntityCoords(v)
                TeleportToCoords(c.x, c.y, c.z + 1.5)
            end },
            { label = "Warp Into Driver Seat", type = "action", desc = "Teleport directly into driver seat", onSelect = function()
                SetVehicleDoorsLocked(v, 1)
                SetPedIntoVehicle(PlayerPedId(), v, -1)
            end },
            { label = "Unlock Vehicle", type = "action", desc = "Unlock vehicle doors", onSelect = function()
                SetVehicleDoorsLocked(v, 1)
                Notify("Vehicle unlocked.")
            end },
            { label = "Lock Vehicle", type = "action", desc = "Lock vehicle doors", onSelect = function()
                SetVehicleDoorsLocked(v, 2)
                Notify("Vehicle locked.")
            end },
            { label = "Repair Vehicle", type = "action", desc = "Repair selected vehicle", onSelect = function() SetVehicleFixed(v) end },
            { label = "Delete Vehicle", type = "action", warn = true, desc = "Delete selected vehicle", onSelect = function()
                SetEntityAsMissionEntity(v, true, true)
                DeleteVehicle(v)
                PopMenu()
            end },
        }

    -- VISUALS
    elseif page == "visuals_esp" then
        return {
            { type = "divider", label = "Players ESP" },
            { label = "Player Boxes", type = "toggle", key = "espBoxes", desc = "2D bounding box around players" },
            { label = "Skeleton ESP", type = "toggle", key = "espSkeleton", desc = "Draw 3D bone skeleton on players" },
            { label = "Player Names", type = "toggle", key = "espNames", desc = "Display player names in 3D" },
            { label = "Player Distance", type = "toggle", key = "espDistance", desc = "Show distance in meters" },
            { label = "Player Health Bar", type = "toggle", key = "espHealth", desc = "Show vertical health bar" },
            { label = "Player Snaplines", type = "toggle", key = "espLines", desc = "Draw lines to nearby players" },
            { label = "Vehicle ESP", type = "toggle", key = "espVehicles", desc = "Display nearby vehicle names & distance" },
            { label = "ESP Max Range", type = "slider", key = "espRange", min = 50.0, max = 1000.0, step = 50.0, desc = "Max ESP render distance" },
        }

    elseif page == "visuals_customize" then
        return {
            { label = "Night Vision", type = "toggle", key = "nightVision", desc = "Enable night vision goggles effect", onToggle = function(v) SetNightvision(v) end },
            { label = "Thermal Vision", type = "toggle", key = "thermalVision", desc = "Enable heat/thermal vision", onToggle = function(v) SetSeethrough(v) end },
            { label = "Clear Vision", type = "toggle", key = "clearVision", desc = "Remove timecycle fog/filters", onToggle = function(v) if v then ClearTimecycleModifier() end end },
            { label = "Custom FOV", type = "toggle", key = "fovOverride", desc = "Override gameplay camera FOV" },
            { label = "FOV Value", type = "slider", key = "customFov", min = 40.0, max = 120.0, step = 5.0, desc = "Adjust camera Field of View" },
            { label = "Large Minimap", type = "toggle", key = "largeMinimap", desc = "Expand radar minimap", onToggle = function(v) SetBigmapActive(v, false) end },
        }

    elseif page == "visuals_world" then
        return {
            { label = "Lock Time", type = "toggle", key = "lockTime", desc = "Freeze world clock time" },
            { label = "Time Hour", type = "slider", key = "timeHour", min = 0, max = 23, step = 1, desc = "Set time of day", onChange = function(v) NetworkOverrideClockTime(math.floor(v), 0, 0) end },
            { label = "Weather", type = "choice", key = "weatherIndex", options = WeatherList, desc = "Cycle local weather preset", onChange = function(idx)
                local w = WeatherList[idx]
                SetWeatherTypeNowPersist(w); SetWeatherTypePersist(w); SetWeatherTypeNow(w)
            end },
            { label = "Blackout Mode", type = "toggle", key = "blackout", desc = "Turn off all city lights", onToggle = function(v)
                SetArtificialLightsState(v); SetArtificialLightsStateAffectsVehicles(not v)
            end },
        }

    -- PROTECTIONS
    elseif page == "protections" then
        return {
            { label = "Anti-Ragdoll", type = "toggle", key = "antiRagdoll", desc = "Block forced ragdoll" },
            { label = "Anti-Taze", type = "toggle", key = "antiTaze", desc = "Clear stun tasks immediately" },
            { label = "Anti-Freeze", type = "toggle", key = "antiFreeze", desc = "Prevent entity position freeze" },
            { label = "Anti-Fire", type = "toggle", key = "antiFire", desc = "Extinguish fire immediately" },
            { label = "Anti-Explosion", type = "toggle", key = "antiExplosion", desc = "Grant fire & explosion proofs" },
            { label = "Anti-Attach", type = "toggle", key = "antiAttach", desc = "Detach attached entities/props" },
            { label = "Anti-Particle Spam", type = "toggle", key = "antiParticle", desc = "Clear nearby particle effects" },
            { label = "Anti-Weapon-Remove", type = "toggle", key = "antiWeaponRemove", desc = "Protect equipped weapons" },
            { label = "Anti-Vehicle-Kick", type = "toggle", key = "antiVehicleKick", desc = "Prevent being forced out of seat" },
        }

    -- FIVEM
    elseif page == "fivem" then
        return {
            { label = "Server Info", type = "action", desc = "Show current server name & player count", onSelect = function()
                local count = #GetActivePlayers()
                Notify(string.format("Server: %s | Players: %d", GetCurrentServerEndpoint() or "Local", count))
            end },
            { label = "List Running Resources", type = "submenu", target = "fivem_resources", subtitle = "FIVEM > RESOURCES", desc = "Inspect active client resources" },
            { label = "Anti-AFK", type = "toggle", key = "antiAfk", desc = "Prevent idle AFK kicks" },
            { label = "Hide GTA HUD", type = "toggle", key = "hideHud", desc = "Hide default GTA V HUD & radar" },
            { label = "Force Radar Always On", type = "toggle", key = "forceRadar", desc = "Display minimap even on foot" },
            { label = "Streamer Mode (Hide Names)", type = "toggle", key = "streamerMode", desc = "Mask player names in ESP/UI" },
            { label = "Clear Area (Vehicles)", type = "action", desc = "Delete nearby unoccupied vehicles", onSelect = function()
                local c = GetEntityCoords(PlayerPedId())
                ClearAreaOfVehicles(c.x, c.y, c.z, 100.0, false, false, false, false, false)
                Notify("Cleared nearby vehicles.")
            end },
            { label = "Clear Area (Peds)", type = "action", desc = "Delete nearby NPCs", onSelect = function()
                local c = GetEntityCoords(PlayerPedId())
                ClearAreaOfPeds(c.x, c.y, c.z, 100.0, 1)
                Notify("Cleared nearby peds.")
            end },
            { label = "FPS Boost (Clear Decals)", type = "action", desc = "Clear blood, bullet holes & decals", onSelect = function()
                ClearAllBrokenGlass()
                Notify("Cleared decals & broken glass.")
            end },
        }

    elseif page == "fivem_resources" then
        local items = {}
        local total = GetNumResources()
        for i = 0, total - 1 do
            local name = GetResourceByFindIndex(i)
            if name then
                local st = GetResourceState(name)
                table.insert(items, { label = string.format("%s [%s]", name, st), type = "action", desc = "Resource state: " .. st })
            end
        end
        return items

    -- SEARCH
    elseif page == "search" then
        local items = {
            { label = "Search Query: " .. (State.searchQuery ~= "" and State.searchQuery or "<none>"), type = "action", desc = "Click or press Enter to type search query", onSelect = function()
                local res = KeyboardInput("Search ASCI Menu", State.searchQuery, 40)
                if res ~= nil then State.searchQuery = string.lower(res); Menu.cursor = 1; SendMenuState() end
            end },
            { label = "Clear Search", type = "action", desc = "Reset search filter", onSelect = function() State.searchQuery = ""; Menu.cursor = 1; SendMenuState() end },
        }
        if State.searchQuery ~= "" then
            for _, item in ipairs(BuildSearchCatalog()) do
                if string.find(string.lower(item.label), State.searchQuery, 1, true) then
                    table.insert(items, item)
                end
            end
        end
        return items

    -- SETTINGS
    elseif page == "settings_main" then
        return {
            { type = "divider", label = "Controls & Appearance" },
            { label = "Toggle Keybind", type = "choice", key = "keybindIndex", targetTable = Menu, options = { "F5", "F6", "F7", "F9", "F10", "F11", "INSERT", "DELETE" }, desc = "Change menu open/close key" },
            { label = "Theme Accent", type = "choice", key = "accentIndex", targetTable = Menu, options = { "ASCI Gold", "Crimson Red", "Cyber Blue", "Neon Purple", "Emerald Green", "Pure White" }, desc = "Change menu accent color", onChange = function(idx)
                local t = ThemePresets[idx]
                if t then Menu.accent = { r = t.r, g = t.g, b = t.b } end
            end },
            { label = "Watermark", type = "toggle", key = "watermark", targetTable = Menu, desc = "Show top-right ASCI watermark" },
            { label = "Menu Sounds", type = "toggle", key = "sounds", targetTable = Menu, desc = "Play GTA UI navigation sounds" },
            { label = "Menu X Position", type = "slider", key = "posX", targetTable = Menu, min = 0.01, max = 0.72, step = 0.02, desc = "Move menu horizontally" },
            { label = "Menu Y Position", type = "slider", key = "posY", targetTable = Menu, min = 0.02, max = 0.55, step = 0.02, desc = "Move menu vertically" },
        }

    elseif page == "settings_binds" then
        return {
            { type = "divider", label = "Feature Keybinds (e.g. F9)" },
            { label = "NoClip Bind", type = "choice", key = "bindNoclip", options = FeatureBindLabels, desc = "Bind key to toggle NoClip" },
            { label = "Freecam Bind", type = "choice", key = "bindFreecam", options = FeatureBindLabels, desc = "Bind key to toggle Freecam" },
            { label = "Fly Mode Bind", type = "choice", key = "bindFly", options = FeatureBindLabels, desc = "Bind key to toggle Fly Mode" },
            { label = "God Mode Bind", type = "choice", key = "bindGodmode", options = FeatureBindLabels, desc = "Bind key to toggle God Mode" },
        }

    elseif page == "settings_configs" then
        return {
            { label = "Save Config (KVP)", type = "action", desc = "Save theme, keybind & position locally", onSelect = SaveConfig },
            { label = "Reset Default Config", type = "action", desc = "Restore default gold theme & F5 keybind", onSelect = function()
                Menu.accentIndex = 1
                Menu.accent = { r = 245, g = 185, b = 45 }
                Menu.keybindIndex = 1
                Menu.posX = 0.022
                Menu.posY = 0.06
                Menu.watermark = true
                SaveConfig()
            end },
        }

    elseif page == "settings_teleports" then
        local items = {
            { label = "Teleport to Waypoint", type = "action", desc = "Teleport to map waypoint", onSelect = TeleportToWaypoint },
        }
        for _, tp in ipairs(TeleportLocations) do
            table.insert(items, { label = tp.label, type = "action", desc = string.format("Teleport to %.0f, %.0f, %.0f", tp.x, tp.y, tp.z), onSelect = function()
                TeleportToCoords(tp.x, tp.y, tp.z)
            end })
        end
        return items
    end

    return {}
end

SendMenuState = function()
    local items = GetItemsForPage(Menu.page)
    local total = #items
    if total == 0 then Menu.cursor = 1
    elseif Menu.cursor > total then Menu.cursor = total
    elseif Menu.cursor < 1 then Menu.cursor = 1 end

    local serialized = {}
    for _, item in ipairs(items) do
        local tbl = item.targetTable or State
        local val = item.key and tbl[item.key] or nil
        local display = nil
        if item.type == "choice" and item.options and val then
            display = item.options[val]
        end
        table.insert(serialized, {
            label = item.label,
            icon = item.icon,
            type = item.type,
            warn = item.warn or false,
            desc = item.desc,
            value = val,
            display = display,
            min = item.min,
            max = item.max,
            step = item.step,
        })
    end

    SendNUIMessage({
        type = "render",
        open = Menu.open,
        page = Menu.page,
        subtitle = Menu.subtitle,
        tabs = GetTabsForPage(Menu.page),
        items = serialized,
        cursor = Menu.cursor,
        posX = Menu.posX,
        posY = Menu.posY,
        accent = Menu.accent,
        watermark = Menu.watermark,
        serverInfo = string.format("FiveM | %d Players", #GetActivePlayers()),
    })
end

--==============================================================================
-- NUI Callbacks
--==============================================================================

RegisterNUICallback("asci_select_tab", function(data, cb)
    if data and data.tab then
        Menu.page = data.tab
        Menu.cursor = 1
        SendMenuState()
    end
    cb("ok")
end)

RegisterNUICallback("asci_click_item", function(data, cb)
    local items = GetItemsForPage(Menu.page)
    local idx = tonumber(data and data.index)
    if idx and items[idx] then
        Menu.cursor = idx
        local item = items[idx]
        if item.type == "submenu" then
            if item.onSelect then item.onSelect() else PushMenu(item.target, item.subtitle) end
        elseif item.type == "toggle" then
            local tbl = item.targetTable or State
            tbl[item.key] = not tbl[item.key]
            if item.onToggle then item.onToggle(tbl[item.key]) end
        elseif item.type == "action" and item.onSelect then
            item.onSelect()
        end
        SendMenuState()
    end
    cb("ok")
end)

--==============================================================================
-- Input Thread (Keyboard Navigation)
--==============================================================================

local function StepCursor(items, startIdx, dir)
    local total = #items
    if total == 0 then return 1 end
    local idx = startIdx
    for _ = 1, total do
        idx = ((idx - 1 + dir) % total) + 1
        if items[idx] and items[idx].type ~= "divider" then
            return idx
        end
    end
    return 1
end

CreateThread(function()
    while true do
        Wait(0)
        local toggleKey = Keybinds[Menu.keybindIndex].code
        if IsControlJustPressed(0, toggleKey) then
            Menu.open = not Menu.open
            SendMenuState()
        end

        -- Feature Hotkey Binds (e.g. F9)
        if State.bindNoclip > 1 and IsControlJustPressed(0, FeatureBindCodes[State.bindNoclip]) then
            State.noclip = not State.noclip
            Notify("NoClip: " .. (State.noclip and "ON" or "OFF"))
            if Menu.open then SendMenuState() end
        end
        if State.bindFreecam > 1 and IsControlJustPressed(0, FeatureBindCodes[State.bindFreecam]) then
            State.freecam = not State.freecam
            Notify("Freecam: " .. (State.freecam and "ON" or "OFF"))
            if Menu.open then SendMenuState() end
        end
        if State.bindFly > 1 and IsControlJustPressed(0, FeatureBindCodes[State.bindFly]) then
            State.flyMode = not State.flyMode
            Notify("Fly Mode: " .. (State.flyMode and "ON" or "OFF"))
            if Menu.open then SendMenuState() end
        end
        if State.bindGodmode > 1 and IsControlJustPressed(0, FeatureBindCodes[State.bindGodmode]) then
            State.godmode = not State.godmode
            Notify("God Mode: " .. (State.godmode and "ON" or "OFF"))
            if Menu.open then SendMenuState() end
        end

        if Menu.open then
            local items = GetItemsForPage(Menu.page)
            local total = #items
            if total > 0 and items[Menu.cursor] and items[Menu.cursor].type == "divider" then
                Menu.cursor = StepCursor(items, Menu.cursor, 1)
                SendMenuState()
            end

            if IsControlJustPressed(0, 172) and total > 0 then -- Up
                Menu.cursor = StepCursor(items, Menu.cursor, -1)
                if Menu.sounds then PlaySoundFrontend(-1, "NAV_UP_DOWN", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
                SendMenuState()
            elseif IsControlJustPressed(0, 173) and total > 0 then -- Down
                Menu.cursor = StepCursor(items, Menu.cursor, 1)
                if Menu.sounds then PlaySoundFrontend(-1, "NAV_UP_DOWN", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
                SendMenuState()
            elseif IsControlJustPressed(0, 177) then -- Backspace
                if Menu.sounds then PlaySoundFrontend(-1, "BACK", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
                PopMenu()
            elseif IsControlJustPressed(0, 44) or IsControlJustPressed(0, 38) then -- Q / E Tab Switch
                local tabs = GetTabsForPage(Menu.page)
                if #tabs > 1 then
                    local curIdx = 1
                    for i, t in ipairs(tabs) do if t.active then curIdx = i break end end
                    local dir = IsControlJustPressed(0, 44) and -1 or 1
                    local nextIdx = ((curIdx - 1 + dir) % #tabs) + 1
                    Menu.page = tabs[nextIdx].id
                    Menu.cursor = 1
                    if Menu.sounds then PlaySoundFrontend(-1, "NAV_LEFT_RIGHT", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
                    SendMenuState()
                end
            elseif total > 0 then
                local current = items[Menu.cursor]
                if current and (current.type == "slider" or current.type == "choice") then
                    local tbl = current.targetTable or State
                    if IsControlJustPressed(0, 174) or IsControlJustPressed(0, 175) then
                        local dir = IsControlJustPressed(0, 174) and -1 or 1
                        if current.type == "slider" then
                            local val = (tbl[current.key] or current.min) + (dir * current.step)
                            val = math.max(current.min, math.min(current.max, val))
                            val = math.floor(val * 100 + 0.5) / 100
                            tbl[current.key] = val
                            if current.onChange then current.onChange(val) end
                        elseif current.type == "choice" and current.options then
                            local count = #current.options
                            local val = ((tbl[current.key] or 1) - 1 + dir) % count + 1
                            tbl[current.key] = val
                            if current.onChange then current.onChange(val) end
                        end
                        if Menu.sounds then PlaySoundFrontend(-1, "NAV_LEFT_RIGHT", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
                        SendMenuState()
                    end
                end

                if IsControlJustPressed(0, 176) and current then -- Enter
                    if Menu.sounds then PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
                    if current.type == "submenu" then
                        if current.onSelect then current.onSelect() else PushMenu(current.target, current.subtitle) end
                    elseif current.type == "toggle" then
                        local tbl = current.targetTable or State
                        tbl[current.key] = not tbl[current.key]
                        if current.onToggle then current.onToggle(tbl[current.key]) end
                        SendMenuState()
                    elseif current.type == "action" and current.onSelect then
                        current.onSelect()
                        SendMenuState()
                    end
                end
            end
        end
    end
end)

--==============================================================================
-- Feature Execution Thread
--==============================================================================

CreateThread(function()
    local customCam = nil
    local freeCam = nil
    while true do
        Wait(0)
        local ped = PlayerPedId()
        local pid = PlayerId()

        SetEntityInvincible(ped, State.godmode)
        SetPlayerInvincible(pid, State.godmode)

        if (State.autoHeal or State.semiGodmode) and GetEntityHealth(ped) < GetEntityMaxHealth(ped) then
            SetEntityHealth(ped, GetEntityMaxHealth(ped))
        end
        if State.autoArmor and GetPedArmour(ped) < 100 then SetPedArmour(ped, 100) end
        if State.infStamina then RestorePlayerStamina(pid, 1.0) end
        if State.superJump then SetSuperJumpThisFrame(pid) end
        if State.noRagdoll or State.antiRagdoll then SetPedCanRagdoll(ped, false) end
        if State.superSlide and IsPedOnFoot(ped) and IsControlPressed(0, 32) and IsControlPressed(0, 21) then
            ApplyForceToEntity(ped, 1, 0.0, 0.8, 0.0, 0.0, 0.0, 0.0, 0, true, true, true, false, true)
        end

        -- NOCLIP
        if State.noclip then
            local ent = IsPedInAnyVehicle(ped, false) and GetVehiclePedIsIn(ped, false) or ped
            local c = GetEntityCoords(ent)
            local dir = RotationToDirection(GetGameplayCamRot(2))
            local speed = State.noclipSpeed * (IsControlPressed(0, 21) and 2.5 or 1.0)
            FreezeEntityPosition(ent, true)
            SetEntityCollision(ent, false, false)
            local nx, ny, nz = c.x, c.y, c.z
            if IsControlPressed(0, 32) then nx, ny, nz = nx + dir.x * speed, ny + dir.y * speed, nz + dir.z * speed end
            if IsControlPressed(0, 33) then nx, ny, nz = nx - dir.x * speed, ny - dir.y * speed, nz - dir.z * speed end
            if IsControlPressed(0, 22) then nz = nz + speed * 0.6 end
            if IsControlPressed(0, 36) then nz = nz - speed * 0.6 end
            SetEntityCoordsNoOffset(ent, nx, ny, nz, true, true, true)
        else
            local ent = IsPedInAnyVehicle(ped, false) and GetVehiclePedIsIn(ped, false) or ped
            if IsEntityPositionFrozen(ent) and not State.flyMode then
                FreezeEntityPosition(ent, false)
                SetEntityCollision(ent, true, true)
            end
        end

        -- FLY MODE
        if State.flyMode and not State.noclip then
            local dir = RotationToDirection(GetGameplayCamRot(2))
            local speed = State.flySpeed * 12.0
            if IsControlPressed(0, 32) then SetEntityVelocity(ped, dir.x * speed, dir.y * speed, dir.z * speed + 1.0)
            elseif IsControlPressed(0, 22) then SetEntityVelocity(ped, 0.0, 0.0, speed * 0.6) end
        end

        -- FREECAM
        if State.freecam then
            if not freeCam then
                local c = GetGameplayCamCoord()
                freeCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
                SetCamCoord(freeCam, c.x, c.y, c.z)
                SetCamRot(freeCam, GetGameplayCamRot(2), 2)
                RenderScriptCams(true, false, 0, true, false)
            end
            local camC = GetCamCoord(freeCam)
            local camRot = GetGameplayCamRot(2)
            local dir = RotationToDirection(camRot)
            local speed = State.freecamSpeed * (IsControlPressed(0, 21) and 2.5 or 1.0)
            local nx, ny, nz = camC.x, camC.y, camC.z
            if IsControlPressed(0, 32) then nx, ny, nz = nx + dir.x * speed, ny + dir.y * speed, nz + dir.z * speed end
            if IsControlPressed(0, 33) then nx, ny, nz = nx - dir.x * speed, ny - dir.y * speed, nz - dir.z * speed end
            if IsControlPressed(0, 22) then nz = nz + speed * 0.6 end
            if IsControlPressed(0, 36) then nz = nz - speed * 0.6 end
            SetCamCoord(freeCam, nx, ny, nz)
            SetCamRot(freeCam, camRot.x, camRot.y, camRot.z, 2)
            SetFocusPosAndVel(nx, ny, nz, 0.0, 0.0, 0.0)
            FreezeEntityPosition(ped, true)

            if (State.freecamMagneto or State.freecamMode == 2) and IsControlPressed(0, 38) then -- E
                local targetPos = vector3(nx + dir.x * 22.0, ny + dir.y * 22.0, nz + dir.z * 22.0)
                local handle, v = FindFirstVehicle()
                local ok = true
                repeat
                    if DoesEntityExist(v) then
                        local vc = GetEntityCoords(v)
                        if #(vc - targetPos) < 45.0 then
                            local pull = (targetPos - vc) * 0.35
                            SetEntityVelocity(v, pull.x, pull.y, pull.z + 0.5)
                        end
                    end
                    ok, v = FindNextVehicle(handle)
                until not ok
                EndFindVehicle(handle)
            end

            -- Scroll Wheel Mode Switch in Freecam (1: Teleport, 2: Magneto, 3: Car Shoot)
            if not Menu.open then
                if IsControlJustPressed(0, 14) then
                    State.freecamMode = (State.freecamMode % #FreecamModes) + 1
                    Notify("Freecam Mode: " .. FreecamModes[State.freecamMode])
                elseif IsControlJustPressed(0, 15) then
                    State.freecamMode = ((State.freecamMode - 2) % #FreecamModes) + 1
                    Notify("Freecam Mode: " .. FreecamModes[State.freecamMode])
                end
                if IsControlJustPressed(0, 38) or IsControlJustPressed(0, 24) then
                    if State.freecamMode == 1 then -- Teleport
                        TeleportToCoords(nx + dir.x * 5.0, ny + dir.y * 5.0, nz + dir.z * 5.0)
                    elseif State.freecamMode == 3 then -- Car Shoot
                        local h = RequestModelSync("adder")
                        if h then
                            local v = CreateVehicle(h, nx + dir.x * 4.0, ny + dir.y * 4.0, nz + dir.z * 4.0, camRot.z, true, false)
                            SetEntityVelocity(v, dir.x * 75.0, dir.y * 75.0, dir.z * 75.0)
                            SetModelAsNoLongerNeeded(h)
                        end
                    end
                end
            end
        elseif freeCam then
            RenderScriptCams(false, false, 0, true, false)
            DestroyCam(freeCam, false)
            freeCam = nil
            ClearFocus()
            if not State.noclip then FreezeEntityPosition(ped, false) end
        end

        -- VEHICLE
        if IsPedInAnyVehicle(ped, false) then
            local veh = GetVehiclePedIsIn(ped, false)
            if State.vehGod then SetEntityInvincible(veh, true); SetVehicleCanBeVisiblyDamaged(veh, false) end
            if State.vehAutoRepair and IsVehicleDamaged(veh) then SetVehicleFixed(veh); SetVehicleDirtLevel(veh, 0.0) end
            if State.hornBoost and IsControlPressed(0, 86) then SetVehicleForwardSpeed(veh, State.hornBoostPower) end
            if State.shiftBoost and IsControlPressed(0, 21) then SetVehicleForwardSpeed(veh, math.max(GetEntitySpeed(veh) + 2.5, 55.0)) end
            if State.vehicleJump and IsControlJustPressed(0, 22) and IsVehicleOnAllWheels(veh) then
                ApplyForceToEntity(veh, 1, 0.0, 0.0, 12.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
            end
            if State.engineBoost then SetVehicleEnginePowerMultiplier(veh, 35.0); SetVehicleEngineTorqueMultiplier(veh, 2.5) end
            if State.instantBrake and (IsControlPressed(0, 72) or IsControlPressed(0, 76)) then SetVehicleForwardSpeed(veh, 0.0) end
            if State.autoFlip and IsEntityUpsidedown(veh) then SetVehicleOnGroundProperly(veh) end
            if State.flyVehicle and IsControlPressed(0, 32) then
                local dir = RotationToDirection(GetGameplayCamRot(2))
                SetEntityVelocity(veh, dir.x * 35.0, dir.y * 35.0, dir.z * 35.0 + 0.5)
            end
            if State.rainbowPaint then
                State.rainbowHue = (State.rainbowHue + 0.005) % 1.0
                local r, g, b = HSVToRGB(State.rainbowHue, 1.0, 1.0)
                SetVehicleCustomPrimaryColour(veh, r, g, b)
                SetVehicleCustomSecondaryColour(veh, r, g, b)
            end
        end

        -- WEAPONS
        local _, weap = GetCurrentPedWeapon(ped, true)
        if weap ~= 0 then
            if State.infAmmo then SetPedInfiniteAmmo(ped, true, weap) end
            if State.infClip then SetPedInfiniteAmmoClip(ped, true) end
            if State.explosiveAmmo then SetExplosiveAmmoThisFrame(pid) end
            if State.fireAmmo then SetFireAmmoThisFrame(pid) end
            SetPlayerWeaponDamageModifier(pid, State.oneShot and 100.0 or 1.0)
            if State.rapidFire and IsPedShooting(ped) then ClearPedTasks(ped) end
            if State.invisibleWeapon then SetPedCurrentWeaponVisible(ped, false, false, false, false) end

            if IsPedShooting(ped) then
                if State.deleteGun then
                    local hit, _, ent = RaycastFromCamera(250.0)
                    if hit and DoesEntityExist(ent) and ent ~= ped then SetEntityAsMissionEntity(ent, true, true); DeleteEntity(ent) end
                end
                if State.teleportGun then
                    local hit, c = RaycastFromCamera(300.0)
                    if hit then TeleportToCoords(c.x, c.y, c.z + 1.0) end
                end
                if State.explosionGun then
                    local hit, c = RaycastFromCamera(300.0)
                    if hit then AddExplosion(c.x, c.y, c.z, 2, 100.0, true, false, 1.0) end
                end
                if State.gravityGun then
                    local hit, _, ent = RaycastFromCamera(250.0)
                    if hit and DoesEntityExist(ent) and ent ~= ped then ApplyForceToEntity(ent, 1, 0.0, 0.0, 45.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true) end
                end
                if State.vehicleGun then
                    local h = RequestModelSync("adder")
                    if h then
                        local dir = RotationToDirection(GetGameplayCamRot(2))
                        local c = GetOffsetFromEntityInWorldCoords(ped, 0.0, 3.0, 0.5)
                        local v = CreateVehicle(h, c.x, c.y, c.z, GetEntityHeading(ped), true, false)
                        SetEntityVelocity(v, dir.x * 80.0, dir.y * 80.0, dir.z * 80.0)
                        SetModelAsNoLongerNeeded(h)
                    end
                end
                if State.pedGun then
                    local hit, c = RaycastFromCamera(250.0)
                    if hit then
                        local h = RequestModelSync("s_m_y_clown_01")
                        if h then CreatePed(4, h, c.x, c.y, c.z, 0.0, true, false); SetModelAsNoLongerNeeded(h) end
                    end
                end
            end
        end

        -- EYES ROCKET & HOLD VEHICLE IN HAND
        if State.eyesRocket and IsControlJustPressed(0, 38) then -- E
            local camC = GetGameplayCamCoord()
            local dir = RotationToDirection(GetGameplayCamRot(2))
            local target = vector3(camC.x + dir.x * 120.0, camC.y + dir.y * 120.0, camC.z + dir.z * 120.0)
            local startC = GetPedBoneCoords(ped, 31086, 0.0, 0.4, 0.0)
            ShootSingleBulletBetweenCoords(startC.x, startC.y, startC.z, target.x, target.y, target.z, 250, true, GetHashKey("WEAPON_RPG"), ped, true, false, 1000.0)
        end

        if State.holdVehicleInHand then
            if IsControlJustPressed(0, 246) then -- Y
                if State.heldVehicle and DoesEntityExist(State.heldVehicle) then
                    DetachEntity(State.heldVehicle, true, true)
                    local dir = RotationToDirection(GetGameplayCamRot(2))
                    SetEntityVelocity(State.heldVehicle, dir.x * 65.0, dir.y * 65.0, dir.z * 65.0 + 12.0)
                    State.heldVehicle = nil
                else
                    local hit, _, ent = RaycastFromCamera(15.0)
                    if hit and DoesEntityExist(ent) and IsEntityAVehicle(ent) then
                        AttachEntityToEntity(ent, ped, 0, 0.0, 2.2, 2.2, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
                        State.heldVehicle = ent
                    end
                end
            end
        elseif State.heldVehicle and DoesEntityExist(State.heldVehicle) then
            DetachEntity(State.heldVehicle, true, true)
            State.heldVehicle = nil
        end

        -- VISUALS
        if State.crosshair then
            DrawRect(0.5, 0.5, 0.008, 0.002, Menu.accent.r, Menu.accent.g, Menu.accent.b, 255)
            DrawRect(0.5, 0.5, 0.0015, 0.014, Menu.accent.r, Menu.accent.g, Menu.accent.b, 255)
        end
        if State.lockTime then NetworkOverrideClockTime(math.floor(State.timeHour), 0, 0) end
        if State.fovOverride then
            if not customCam then customCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true) end
            SetCamCoord(customCam, GetGameplayCamCoord())
            SetCamRot(customCam, GetGameplayCamRot(2), 2)
            SetCamFov(customCam, State.customFov)
            RenderScriptCams(true, false, 0, true, false)
        elseif customCam then
            RenderScriptCams(false, false, 0, true, false)
            DestroyCam(customCam, false)
            customCam = nil
        end

        -- ESP
        if State.espBoxes or State.espSkeleton or State.espNames or State.espDistance or State.espHealth or State.espLines then
            local myC = GetEntityCoords(ped)
            for _, tPid in ipairs(GetActivePlayers()) do
                if tPid ~= pid then
                    local tPed = GetPlayerPed(tPid)
                    if DoesEntityExist(tPed) and not IsEntityDead(tPed) then
                        local tC = GetEntityCoords(tPed)
                        local dist = #(myC - tC)
                        if dist <= State.espRange then
                            local onScreen, sx, sy = World3dToScreen2d(tC.x, tC.y, tC.z + 0.95)
                            local _, _, by = World3dToScreen2d(tC.x, tC.y, tC.z - 0.95)
                            if onScreen then
                                local boxH = math.max(0.03, math.abs(by - sy))
                                local boxW = boxH * 0.45
                                local cx, cy = sx, (sy + by) / 2
                                local ac = Menu.accent
                                if State.espBoxes then
                                    DrawRect(cx, cy - boxH / 2, boxW, 0.0015, ac.r, ac.g, ac.b, 255)
                                    DrawRect(cx, cy + boxH / 2, boxW, 0.0015, ac.r, ac.g, ac.b, 255)
                                    DrawRect(cx - boxW / 2, cy, 0.0012, boxH, ac.r, ac.g, ac.b, 255)
                                    DrawRect(cx + boxW / 2, cy, 0.0012, boxH, ac.r, ac.g, ac.b, 255)
                                end
                                if State.espSkeleton then
                                    local bones = {
                                        {31086, 39317}, {39317, 24818}, {24818, 11816},
                                        {24818, 45509}, {45509, 61163}, {61163, 18905},
                                        {24818, 40269}, {40269, 28252}, {28252, 57005},
                                        {11816, 58271}, {58271, 63931}, {63931, 14201},
                                        {11816, 51826}, {51826, 36864}, {36864, 52301}
                                    }
                                    for _, pair in ipairs(bones) do
                                        local b1 = GetPedBoneCoords(tPed, pair[1], 0.0, 0.0, 0.0)
                                        local b2 = GetPedBoneCoords(tPed, pair[2], 0.0, 0.0, 0.0)
                                        DrawLine(b1.x, b1.y, b1.z, b2.x, b2.y, b2.z, ac.r, ac.g, ac.b, 235)
                                    end
                                end
                                if State.espHealth then
                                    local hp = math.max(0, GetEntityHealth(tPed) - 100)
                                    local maxHp = math.max(1, GetEntityMaxHealth(tPed) - 100)
                                    local ratio = math.min(1.0, hp / maxHp)
                                    DrawRect(cx - boxW / 2 - 0.004, cy, 0.002, boxH, 20, 20, 20, 200)
                                    DrawRect(cx - boxW / 2 - 0.004, cy + (boxH * (1 - ratio)) / 2, 0.002, boxH * ratio, 50, 220, 80, 255)
                                end
                                local parts = {}
                                if State.espNames then
                                    table.insert(parts, State.streamerMode and ("Player #" .. GetPlayerServerId(tPid)) or (GetPlayerName(tPid) or "Player"))
                                end
                                if State.espDistance then table.insert(parts, string.format("[%.0fm]", dist)) end
                                if #parts > 0 then DrawText3D(tC.x, tC.y, tC.z + 1.1, table.concat(parts, " "), 255, 255, 255) end
                                if State.espLines then DrawLine(myC.x, myC.y, myC.z, tC.x, tC.y, tC.z, ac.r, ac.g, ac.b, 200) end
                            end
                        end
                    end
                end
            end
        end

        if State.espVehicles then
            local myC = GetEntityCoords(ped)
            local myVeh = GetVehiclePedIsIn(ped, false)
            local handle, v = FindFirstVehicle()
            local ok = true
            repeat
                if DoesEntityExist(v) and v ~= myVeh then
                    local vc = GetEntityCoords(v)
                    local dist = #(myC - vc)
                    if dist <= State.espRange then
                        DrawText3D(vc.x, vc.y, vc.z + 1.0, string.format("%s [%.0fm]", GetDisplayNameFromVehicleModel(GetEntityModel(v)), dist), 120, 200, 255)
                    end
                end
                ok, v = FindNextVehicle(handle)
            until not ok
            EndFindVehicle(handle)
        end

        -- FIVEM
        if State.hideHud then HideHudAndRadarThisFrame() end
        if State.forceRadar then DisplayRadar(true) end
        if State.antiAfk then ResetPedMovementClipset(ped, 0.0) end

        -- PROTECTIONS
        if State.antiTaze and IsPedBeingStunned(ped, 0) then ClearPedTasksImmediately(ped) end
        if State.antiFreeze then FreezeEntityPosition(ped, false) end
        if State.antiFire and IsEntityOnFire(ped) then StopEntityFire(ped) end
        if State.antiExplosion then SetEntityProofs(ped, false, true, true, false, false, false, false, false) end
        if State.antiAttach and IsEntityAttached(ped) then DetachEntity(ped, true, false) end
        if State.antiParticle then RemoveParticleFxInRange(GetEntityCoords(ped), 15.0) end
    end
end)
