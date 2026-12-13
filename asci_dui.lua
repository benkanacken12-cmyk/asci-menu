--==============================================================================
-- PHANTOM Menu - Standalone FiveM DUI Script (Loads UI from GitHub Pages)
--==============================================================================
local InstanceTag = tostring(GetGameTimer()) .. "_" .. tostring(math.random(100000, 999999))
if _G.__PhantomAsciStop then
    pcall(_G.__PhantomAsciStop)
end
pcall(TriggerEvent, "__phantom_asci:unload", InstanceTag)

local Running = true
local ShutdownPhantom
local DUI_SEQ = (rawget(_G, "__PhantomDuiSeq") or 0) + 1
_G.__PhantomDuiSeq = DUI_SEQ
local DUI_TAG = tostring(GetGameTimer()) .. "_" .. tostring(DUI_SEQ)
local DUI_URL = "https://benkanacken12-cmyk.github.io/asci-menu/?v=" .. DUI_TAG
local DUI_TXD = "asci_dui_txd_" .. DUI_TAG
local DUI_TEX = "asci_dui_tex_" .. DUI_TAG
local duiObj = CreateDui(DUI_URL, 1920, 1080)
local duiTxd = CreateRuntimeTxd(DUI_TXD)
local duiHandle = GetDuiHandle(duiObj)
CreateRuntimeTextureFromDuiHandle(duiTxd, DUI_TEX, duiHandle)

-- Auto-loader thread starts below after helpers are defined
--==============================================================================
-- ASCI Remake - FiveM NUI Client Script
-- Toggle Menu: F5 (Configurable in Settings -> Main)
-- Navigation : Up/Down (Select), Left/Right (Adjust), Enter (Confirm), Backspace (Back)
-- Tab Switch : Q / E or click tab pills | Bind Hovered Item : F9
--==============================================================================

local Menu = {
    open = false,
    loaderActive = true,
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
    damager = {
        { id = "damager_main", label = "Damager" },
        { id = "damager_visuals", label = "FOV & Targets" },
    },
    visuals = {
        { id = "visuals_esp", label = "ESP" },
        { id = "visuals_customize", label = "Customize" },
        { id = "visuals_world", label = "World" },
    },
    grand = {
        { id = "grand_bypass", label = "AC Bypass" },
        { id = "grand_tools", label = "Grand Tools" },
    },
    settings = {
        { id = "settings_main", label = "Main" },
        { id = "settings_fps", label = "FPS" },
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
    freecamSpeed = 1.8,
    freecamRange = 150.0,
    freecamStealthVeh = false,
    freecamMode = 1,
    blackholeRadius = 12.0,
    blackholeForce = 70.0,
    blackholeSwirl = 35.0,
    blackholeActive = false,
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
    playerTargetSnapline = true,
    killAllMode = 1,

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

    -- FPS / Performance
    fpsBoostLod = false,
    fpsLodScale = 0.45,
    fpsNoShadows = false,
    fpsNoDecals = false,
    fpsReduceTraffic = false,
    fpsDensityMult = 0.15,
    fpsNoWeatherFx = false,
    fpsAutoClearFx = false,

    -- Search & Internal
    searchQuery = "",
    rainbowHue = 0.0,

    -- Damager (Taser / Flare)
    damagerEnabled = false,
    damagerMode = 1, -- 1: Taser, 2: Flare Gun
    damagerBone = 1, -- 1: Head, 2: Neck, 3: Chest, 4: Pelvis
    damagerDamage = 1000,
    damagerFov = 140.0,
    damagerMaxDist = 250.0,
    damagerDelayMs = 400,
    damagerRequireWeapon = false,
    damagerVisibleOnly = false,
    damagerIgnoreDead = true,
    damagerIgnoreNpcs = true,
    damagerFlareBurn = true,
    damagerDrawFov = true,
    damagerRainbowFov = false,
    damagerTargetDot = true,
    damagerAutoFollowup = true,
    damagerMultiTarget = false,

    -- Grand RP Bypass
    grandAcBypass = false,
    grandWeaponAc = true,
    grandPosAc = true,
    grandMoveAc = true,
    grandGodAc = true,
    grandBlockSs = true,
    grandBlockDisarm = true,
    grandAntiPrison = false,
    grandAdminRadar = false,
    grandKeepNpcs = false,

    -- Feature Keybinds (GTA Control Codes, -1 = None)
    showKeybindsHud = false,
    binds = {
        fly = -1,
        noclip = -1,
        freecam = -1,
        godmode = -1,
        invisible = -1,
        fastRun = -1,
        superJump = -1,
        noRagdoll = -1,
        damagerToggle = -1,
        damagerFire = 38, -- E
        grandBypass = -1,
        blackholeAim = -1,
        vehGod = -1,
        hornBoost = -1,
        shiftBoost = -1,
        tpWaypoint = -1,
        revive = -1,
        heal = -1,
        repairVeh = -1,
    },
    customBinds = {},

    -- Config Profiles (Active & Auto-Load metadata)
    activeConfigId = nil,
    activeConfigName = nil,
    autoLoadConfigId = nil,
    autoLoadConfigName = nil,
}

--==============================================================================
-- Static Data
--==============================================================================

local ReviveModes = { "Native", "Hospital", "Instant" }
local KillAllModes = { "Taser", "Takedown" }
local FreecamModes = {
    "Black Hole (1ms TP)",
    "Black Hole -> Boom",
    "Car Shoot",
    "Multi Car Shoot (10x)",
    "Car Magnet",
    "Magnet Player",
    "Car Launch (100m)",
    "Ram Player (Homing)",
    "Car on Head (Stack)",
    "Blow All Vehicles",
    "Silent Kill (Taser)",
    "Drop Container",
    "Cone Rain",
    "Teleport Here",
    "Freeze Car (Hover)",
    "Delete Car",
    "Taser Eject (1 Shot)",
    "TP All Cars Here",
}
local DamagerModes = { "Taser (StunGun)", "Flare Gun" }
local DamagerBones = { "Head", "Neck", "Chest", "Pelvis" }
local DamagerBoneIds = { 31086, 39317, 24818, 11816 }

local BindKeys = {
    { label = "None", code = -1 },
    { label = "F1", code = 288 },
    { label = "F2", code = 289 },
    { label = "F3", code = 170 },
    { label = "F5", code = 166 },
    { label = "F6", code = 167 },
    { label = "F7", code = 168 },
    { label = "F9", code = 56 },
    { label = "F10", code = 57 },
    { label = "F11", code = 344 },
    { label = "INSERT", code = 121 },
    { label = "DELETE", code = 178 },
    { label = "HOME", code = 213 },
    { label = "CAPS", code = 137 },
    { label = "TAB", code = 37 },
    { label = "LSHIFT", code = 21 },
    { label = "LCTRL", code = 36 },
    { label = "LALT", code = 19 },
    { label = "SPACE", code = 22 },
    { label = "E", code = 38 },
    { label = "Q", code = 44 },
    { label = "R", code = 45 },
    { label = "T", code = 245 },
    { label = "Y", code = 246 },
    { label = "U", code = 303 },
    { label = "G", code = 47 },
    { label = "H", code = 74 },
    { label = "K", code = 311 },
    { label = "L", code = 182 },
    { label = "X", code = 73 },
    { label = "C", code = 26 },
    { label = "V", code = 0 },
    { label = "B", code = 29 },
    { label = "N", code = 249 },
    { label = "M", code = 244 },
    { label = "Z", code = 20 },
    { label = "LMB", code = 24 },
    { label = "RMB", code = 25 },
    { label = "MMB", code = 348 },
}

local BindEntries = {
    { key = "fly", label = "Fly Mode", desc = "Bind key to toggle Fly Mode (e.g. F9)" },
    { key = "noclip", label = "NoClip", desc = "Bind key to toggle NoClip" },
    { key = "freecam", label = "Freecam", desc = "Bind key to toggle Freecam" },
    { key = "godmode", label = "God Mode", desc = "Bind key to toggle God Mode" },
    { key = "invisible", label = "Invisible", desc = "Bind key to toggle Invisible" },
    { key = "fastRun", label = "Fast Run", desc = "Bind key to toggle Fast Run" },
    { key = "superJump", label = "Super Jump", desc = "Bind key to toggle Super Jump" },
    { key = "noRagdoll", label = "No Ragdoll", desc = "Bind key to toggle No Ragdoll" },
    { key = "damagerToggle", label = "Taser Damager", desc = "Bind key to toggle Taser Damager ON/OFF" },
    { key = "damagerFire", label = "Damager Fire Key", desc = "Key used to fire lethal Taser/Flare hit" },
    { key = "grandBypass", label = "Grand Bypass", desc = "Bind key to toggle Grand RP AC Bypass" },
    { key = "blackholeAim", label = "Black Hole (Aim)", desc = "Bind key to toggle 1ms-TP Black Hole at aim" },
    { key = "vehGod", label = "Vehicle God Mode", desc = "Bind key to toggle Vehicle God Mode" },
    { key = "hornBoost", label = "Horn Boost", desc = "Bind key to toggle Horn Boost" },
    { key = "shiftBoost", label = "Shift Boost", desc = "Bind key to toggle Shift Boost" },
    { key = "tpWaypoint", label = "Teleport Waypoint", desc = "Action bind: teleport directly to waypoint" },
    { key = "revive", label = "Self Revive", desc = "Action bind: revive ped at current coords" },
    { key = "heal", label = "Self Heal", desc = "Action bind: restore full ped health" },
    { key = "repairVeh", label = "Repair Vehicle", desc = "Action bind: fix current vehicle" },
}

local StateKeyToBindKey = {
    flyMode = "fly",
    noclip = "noclip",
    freecam = "freecam",
    godmode = "godmode",
    invisible = "invisible",
    fastRun = "fastRun",
    superJump = "superJump",
    noRagdoll = "noRagdoll",
    damagerEnabled = "damagerToggle",
    damagerFire = "damagerFire",
    grandAcBypass = "grandBypass",
    vehGod = "vehGod",
    hornBoost = "hornBoost",
    shiftBoost = "shiftBoost",
}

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

local PresetCostumes = {
    {
        label = "Valet Officer (Image)",
        desc = "Grey overcoat, white shirt, dark tie, gloves & peaked officer cap",
        comps = { [1]=0, [3]=19, [4]=24, [5]=0, [6]=10, [7]=21, [8]=31, [9]=0, [10]=0, [11]=142 },
        tex   = { [3]=0, [4]=1, [6]=0, [7]=2, [8]=0, [11]=1 },
        props = { [0]={113, 0} },
    },
    {
        label = "Executive Suit",
        desc = "Tailored black suit, white dress shirt, tie & sunglasses",
        comps = { [1]=0, [3]=4, [4]=24, [5]=0, [6]=10, [7]=21, [8]=31, [9]=0, [10]=0, [11]=29 },
        tex   = { [3]=0, [4]=0, [6]=0, [7]=0, [8]=0, [11]=0 },
        props = { [1]={5, 0} },
    },
    {
        label = "SWAT Tactical",
        desc = "Full tactical armor, balaclava, riot helmet & combat boots",
        comps = { [1]=52, [3]=17, [4]=33, [5]=0, [6]=25, [7]=0, [8]=15, [9]=15, [10]=0, [11]=53 },
        tex   = { [1]=0, [3]=0, [4]=0, [6]=0, [9]=0, [11]=0 },
        props = { [0]={39, 0} },
    },
    {
        label = "Spec Ops (Black)",
        desc = "Stealth tactical suit with skull mask & quad NVG helmet",
        comps = { [1]=54, [3]=17, [4]=31, [5]=0, [6]=25, [7]=0, [8]=15, [9]=0, [10]=0, [11]=49 },
        tex   = { [1]=0, [3]=0, [4]=0, [6]=0, [11]=0 },
        props = { [0]={117, 0} },
    },
    {
        label = "Police Officer",
        desc = "LSPD uniform with peaked cap, duty belt & shades",
        comps = { [1]=0, [3]=0, [4]=35, [5]=0, [6]=25, [7]=0, [8]=58, [9]=0, [10]=0, [11]=55 },
        tex   = { [4]=0, [6]=0, [8]=0, [11]=0 },
        props = { [0]={46, 0}, [1]={5, 0} },
    },
    {
        label = "Paramedic / EMS",
        desc = "Emergency medical technician uniform with latex gloves",
        comps = { [1]=0, [3]=85, [4]=96, [5]=0, [6]=25, [7]=0, [8]=15, [9]=0, [10]=0, [11]=250 },
        tex   = { [3]=0, [4]=0, [6]=0, [11]=0 },
        props = { [0]={122, 0} },
    },
    {
        label = "Firefighter",
        desc = "Turnout coat, protective pants, boots & fire helmet",
        comps = { [1]=0, [3]=17, [4]=120, [5]=0, [6]=24, [7]=0, [8]=15, [9]=0, [10]=0, [11]=314 },
        tex   = { [4]=0, [6]=0, [11]=0 },
        props = { [0]={45, 0} },
    },
    {
        label = "Hazmat / Scientist",
        desc = "Full yellow biohazard suit with gas mask & chemical gloves",
        comps = { [1]=46, [3]=86, [4]=40, [5]=0, [6]=24, [7]=0, [8]=15, [9]=0, [10]=0, [11]=67 },
        tex   = { [1]=0, [3]=0, [4]=0, [6]=0, [11]=0 },
        props = {},
    },
    {
        label = "Fighter Pilot",
        desc = "Air force flight suit, combat boots & flight helmet",
        comps = { [1]=0, [3]=17, [4]=92, [5]=0, [6]=24, [7]=0, [8]=15, [9]=0, [10]=0, [11]=228 },
        tex   = { [4]=0, [6]=0, [11]=0 },
        props = { [0]={19, 0} },
    },
    {
        label = "Prison Inmate",
        desc = "Orange correctional jumpsuit & standard sneakers",
        comps = { [1]=0, [3]=5, [4]=5, [5]=0, [6]=1, [7]=0, [8]=15, [9]=0, [10]=0, [11]=5 },
        tex   = { [4]=7, [6]=0, [11]=7 },
        props = {},
    },
    {
        label = "Juggernaut Armor",
        desc = "Heavy ballistic juggernaut armor & reinforced helmet",
        comps = { [1]=35, [3]=17, [4]=84, [5]=0, [6]=24, [7]=0, [8]=15, [9]=16, [10]=0, [11]=186 },
        tex   = { [1]=0, [4]=0, [6]=0, [9]=0, [11]=0 },
        props = { [0]={39, 2} },
    },
    {
        label = "Scuba Diver",
        desc = "Full wetsuit, diving goggles, rebreather & fins",
        comps = { [1]=36, [3]=17, [4]=94, [5]=0, [6]=67, [7]=0, [8]=15, [9]=0, [10]=0, [11]=243 },
        tex   = { [1]=0, [4]=0, [6]=0, [11]=0 },
        props = { [1]={26, 0} },
    },
    {
        label = "Street Gangster",
        desc = "Bandana mask, oversized hoodie, jeans & backward cap",
        comps = { [1]=51, [3]=14, [4]=42, [5]=0, [6]=1, [7]=0, [8]=15, [9]=0, [10]=0, [11]=78 },
        tex   = { [1]=0, [4]=0, [6]=0, [11]=0 },
        props = { [0]={27, 0} },
    },
    {
        label = "Construction Worker",
        desc = "High-visibility safety vest, work boots & hard hat",
        comps = { [1]=0, [3]=0, [4]=39, [5]=0, [6]=24, [7]=0, [8]=15, [9]=0, [10]=0, [11]=59 },
        tex   = { [4]=0, [6]=0, [11]=0 },
        props = { [0]={145, 0} },
    },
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
    local result = (UpdateOnscreenKeyboard() ~= 2) and GetOnscreenKeyboardResult() or nil
    local guardEnd = GetGameTimer() + 220
    while GetGameTimer() < guardEnd do
        DisableControlAction(0, 176, true)
        DisableControlAction(0, 177, true)
        DisableControlAction(0, 194, true)
        DisableControlAction(0, 199, true)
        DisableControlAction(0, 200, true)
        Wait(0)
    end
    return result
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

local function ApplyPresetCostume(preset)
    if not preset then return end
    CreateThread(function()
        ClearLocalOnlyPed()
        local ped = PlayerPedId()
        local curModel = GetEntityModel(ped)
        local maleHash = GetHashKey("mp_m_freemode_01")
        local femaleHash = GetHashKey("mp_f_freemode_01")
        if curModel ~= maleHash and curModel ~= femaleHash then
            local h = RequestModelSync("mp_m_freemode_01")
            if h then
                SetPlayerModel(PlayerId(), h)
                ped = PlayerPedId()
                SetPedDefaultComponentVariation(ped)
                pcall(SetPedHeadBlendData, ped, 0, 0, 0, 0, 0, 0, 0.5, 0.5, 0.0, false)
                SetModelAsNoLongerNeeded(h)
            end
        end
        ped = PlayerPedId()
        ClearAllPedProps(ped)
        local texMap = preset.tex or {}
        if preset.comps then
            for compId, drawable in pairs(preset.comps) do
                SetPedComponentVariation(ped, compId, drawable, texMap[compId] or 0, 0)
            end
        end
        if preset.props then
            for propId, pData in pairs(preset.props) do
                SetPedPropIndex(ped, propId, pData[1], pData[2] or 0, true)
            end
        end
        State.maskIndex = (preset.comps and preset.comps[1]) or 0
        State.torsoIndex = (preset.comps and preset.comps[3]) or 0
        State.pantsIndex = (preset.comps and preset.comps[4]) or 0
        State.shoesIndex = (preset.comps and preset.comps[6]) or 0
        State.hatIndex = (preset.props and preset.props[0] and preset.props[0][1]) or -1
        State.glassesIndex = (preset.props and preset.props[1] and preset.props[1][1]) or -1
        Notify("Costume applied: " .. preset.label)
    end)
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

local function DrawText2D(x, y, scale, text, r, g, b, a, center, rightAlign)
    SetTextFont(4)
    SetTextProportional(true)
    SetTextScale(scale, scale)
    SetTextColour(r or 255, g or 255, b or 255, a or 255)
    SetTextDropshadow(1, 0, 0, 0, 220)
    SetTextOutline()
    SetTextCentre(center == true)
    if rightAlign then
        SetTextRightJustify(true)
        SetTextWrap(0.0, x)
    else
        SetTextWrap(0.0, 1.0)
    end
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(tostring(text or ""))
    EndTextCommandDisplayText(x, y)
end

local function Clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function GetBindLabel(code)
    if code == nil or code == -1 then return "None" end
    for _, k in ipairs(BindKeys) do
        if k.code == code then return k.label end
    end
    return string.format("ID:%d", code)
end

local function CycleBindCode(code, dir)
    local idx = 1
    for i, k in ipairs(BindKeys) do
        if k.code == code then idx = i; break end
    end
    local nextIdx = ((idx - 1 + dir) % #BindKeys) + 1
    return BindKeys[nextIdx].code
end

local function GetVehiclesPool()
    local out = {}
    local seen = {}
    if type(GetGamePool) == "function" then
        for _, v in ipairs(GetGamePool("CVehicle") or {}) do
            if v and v ~= 0 and DoesEntityExist(v) and not seen[v] then
                seen[v] = true
                out[#out + 1] = v
            end
        end
        return out
    end
    local handle, v = FindFirstVehicle()
    if handle and handle ~= -1 then
        local ok = true
        repeat
            if v and v ~= 0 and DoesEntityExist(v) and not seen[v] then
                seen[v] = true
                out[#out + 1] = v
            end
            ok, v = FindNextVehicle(handle)
        until not ok
        EndFindVehicle(handle)
    end
    return out
end

--==============================================================================
-- Runtime State & Subsystems (Radar, Black Hole, Freecam, Damager, Grand Bypass)
--==============================================================================

local Runtime = {
    listeningBindKey = nil,
    listenReadyAt = 0,
    radarCache = {},
    radarSig = "",
    radarLastScanMs = 0,
    playersSig = "",
    playersLastScanMs = 0,
    freeCam = nil,
    fcPos = nil,
    fcRot = vector3(0.0, 0.0, 0.0),
    fcBusy = false,
    fcAimTarget = nil,
    fcAimGround = nil,
    fcMagnet = false,
    fcMagnetPid = nil,
    fcMagnetName = "",
    fcMagnetControlled = {},
    fcMagnetCooldowns = {},
    fcMagnetScanMs = 0,
    fcMagnetBusy = false,
    takedownAllBusy = false,
    fcStackPed = 0,
    fcStackVeh = 0,
    fcStackClaimMs = 0,
    fcStackBusy = false,
    fcBlowLoop = false,
    fcLastBlowMs = 0,
    fcAimVeh = nil,
    frozenVehs = {},
    frozenLastTickMs = 0,
    bhActive = false,
    bhBusy = false,
    bhTargetPid = nil,
    bhCenter = nil,
    bhAutoBoom = false,
    bhBoomAt = 0,
    bhVehicles = {},
    bhLastClaimMs = 0,
    damagerLastShotMs = 0,
    damagerPrevDown = false,
    damagerPending = false,
    damagerDot = nil,
    damagerFollowups = {},
    damagerResH = 1080,
    bindTarget = nil,
    pauseGuardUntil = 0,
    unloadEvt = nil,
    hoveredPlayerPid = nil,
    hudSig = "",
    lastHudMs = 0,
    admRadarCache = {},
    admRadarLastMs = 0,
    grandLastSyncMs = 0,
    grandLastMask = -1,
    customCam = nil,
    fpsLastShadowMs = 0,
    fpsLastClearMs = 0,
    fpsShadowsOff = false,
    selectedConfigId = nil,
    configAutoToggle = false,
    configsLoadedHooksPending = false,
    cachedMenuPage = nil,
    cachedMenuItems = nil,
    activeFixedBinds = {},
    activeCustomBinds = {},
    screenW = 1920,
    screenH = 1080,
    screenLastCheckMs = 0,
    vehModelCache = {},
    vehModelCacheCount = 0,
    fpsPageLastRefreshMs = 0,
    lastHudScanMs = 0,
    hudAllIdle = false,
    actionBusy = false,
    wasGodmode = false,
    wasFlightActive = false,
    wasVehGod = false,
    wasOneShot = false,
    wasAntiExplosion = false,
}

local ESP_BONE_PAIRS = {
    {31086, 39317}, {39317, 24818}, {24818, 11816},
    {24818, 45509}, {45509, 61163}, {61163, 18905},
    {24818, 40269}, {40269, 28252}, {28252, 57005},
    {11816, 58271}, {58271, 63931}, {63931, 14201},
    {11816, 51826}, {51826, 36864}, {36864, 52301},
}

local function RebuildActiveBindCache()
    local fixed, custom = {}, {}
    for bKey, code in pairs(State.binds) do
        if code and code >= 0 then
            fixed[#fixed + 1] = { key = bKey, code = code }
        end
    end
    for _, cb in pairs(State.customBinds) do
        if cb and cb.code and cb.code >= 0 then
            custom[#custom + 1] = cb
        end
    end
    Runtime.activeFixedBinds = fixed
    Runtime.activeCustomBinds = custom
end

local function GetCachedVehModelName(v)
    local hash = GetEntityModel(v)
    local cached = Runtime.vehModelCache[hash]
    if cached then return cached end
    local name = GetDisplayNameFromVehicleModel(hash) or "VEHICLE"
    if Runtime.vehModelCacheCount < 256 then
        Runtime.vehModelCache[hash] = name
        Runtime.vehModelCacheCount = Runtime.vehModelCacheCount + 1
    end
    return name
end

local function SyncGrandPositionAc()
    if not State.grandAcBypass then return end
    local st = rawget(_G, "__fx_phantom_cpp_ac")
    if st then st.internalEval = true end
    pcall(TriggerEvent, "ragemp:eval", '/*__PH_SAFE__*/try{if(typeof UpdatePositionAC==="function")UpdatePositionAC();}catch(_){}')
    if st then st.internalEval = false end
end

local function GetRadarVehicles(forceRefresh)
    local now = GetGameTimer()
    if not forceRefresh and (now - Runtime.radarLastScanMs) < 350 then
        return Runtime.radarCache
    end
    Runtime.radarLastScanMs = now

    local myC = GetEntityCoords(PlayerPedId())
    local seenNet = {}
    local seenPos = {}
    local list = {}
    local sigParts = {}

    for _, v in ipairs(GetVehiclesPool()) do
        local dup = false
        if type(NetworkGetEntityIsNetworked) == "function" and NetworkGetEntityIsNetworked(v) then
            local nid = NetworkGetNetworkIdFromEntity(v)
            if nid and nid ~= 0 then
                if seenNet[nid] then dup = true else seenNet[nid] = true end
            end
        end
        if not dup then
            local vc = GetEntityCoords(v)
            local model = GetEntityModel(v)
            local posKey = string.format("%d:%d:%d:%d", model, math.floor(vc.x * 5), math.floor(vc.y * 5), math.floor(vc.z * 5))
            if seenPos[posKey] then
                dup = true
            else
                seenPos[posKey] = true
            end
            if not dup then
                local dist = #(myC - vc)
                local isFree = IsVehicleSeatFree(v, -1)
                if dist <= State.radarRange and (not State.radarFreeOnly or isFree) then
                    local rawName = GetCachedVehModelName(v)
                    local vName = (rawName ~= "" and rawName ~= "CARNOTFOUND") and rawName or "VEHICLE"
                    local plate = ""
                    if type(GetVehicleNumberPlateText) == "function" then
                        plate = (GetVehicleNumberPlateText(v) or ""):gsub("^%s+", ""):gsub("%s+$", "")
                    end
                    local lockStr = (GetVehicleDoorLockStatus(v) > 1) and " [LOCKED]" or ""
                    local occStr = isFree and "" or " [IN USE]"
                    local label = plate ~= ""
                        and string.format("%s [%s] - %.1fm%s%s", vName, plate, dist, lockStr, occStr)
                        or string.format("%s - %.1fm%s%s", vName, dist, lockStr, occStr)
                    list[#list + 1] = { handle = v, name = vName, dist = dist, label = label }
                end
            end
        end
    end

    table.sort(list, function(a, b) return a.dist < b.dist end)
    for i = 1, #list do
        sigParts[i] = tostring(list[i].handle)
    end
    Runtime.radarCache = list
    Runtime.radarSig = table.concat(sigParts, ",")
    return list
end

local function PrepVehiclePhysics(v)
    if not v or v == 0 or not DoesEntityExist(v) then return end
    pcall(FreezeEntityPosition, v, false)
    pcall(SetEntityCollision, v, true, true)
    if type(SetEntityDynamic) == "function" then pcall(SetEntityDynamic, v, true) end
    if type(SetVehicleHandbrake) == "function" then pcall(SetVehicleHandbrake, v, false) end
    if type(SetVehicleEngineOn) == "function" then pcall(SetVehicleEngineOn, v, true, true, false) end
    if type(SetEntityInvincible) == "function" then pcall(SetEntityInvincible, v, false) end
    pcall(ActivatePhysics, v)
end

local function IsValidTrollingVeh(v, ignoreVeh)
    if not v or v == 0 or v == ignoreVeh or not DoesEntityExist(v) then return false end
    if not IsVehicleSeatFree(v, -1) then return false end
    local cls = GetVehicleClass(v)
    if cls == 21 then return false end -- skip trains
    return true
end

local function FindNearbyVehiclesSorted(nearPos, maxRange, limit, ignoreVeh)
    local candidates = {}
    local cap = maxRange or State.freecamRange or 150.0
    for _, v in ipairs(GetVehiclesPool()) do
        if IsValidTrollingVeh(v, ignoreVeh) then
            local d = #(GetEntityCoords(v) - nearPos)
            if d <= cap then
                candidates[#candidates + 1] = { v = v, d = d }
            end
        end
    end
    table.sort(candidates, function(a, b) return a.d < b.d end)
    local out = {}
    for i = 1, math.min(#candidates, limit or #candidates) do
        out[i] = candidates[i].v
    end
    return out
end

local function ClaimVehicleFast(v, stealth, forceTp)
    if not v or v == 0 or not DoesEntityExist(v) then return false end
    local me = PlayerPedId()
    local origPos = GetEntityCoords(me)
    local wasFrozen = State.freecam or State.noclip
    pcall(SetEntityAsMissionEntity, v, true, true)
    if type(VehToNet) == "function" then
        local ok, n = pcall(VehToNet, v)
        if ok and n and n ~= 0 then
            pcall(SetNetworkIdExistsOnAllMachines, n, true)
            pcall(SetNetworkIdCanMigrate, n, true)
        end
    end
    NetworkRequestControlOfEntity(v)
    if forceTp or not NetworkHasControlOfEntity(v) then
        FreezeEntityPosition(me, false)
        SetPedIntoVehicle(me, v, -1)
        NetworkRequestControlOfEntity(v)
        Wait(1)
        local dl = GetGameTimer() + 35
        while not NetworkHasControlOfEntity(v) and GetGameTimer() < dl do
            NetworkRequestControlOfEntity(v)
            Wait(0)
        end
        ClearPedTasksImmediately(me)
        SetEntityCoordsNoOffset(me, origPos.x, origPos.y, origPos.z, false, false, false)
        SetEntityVelocity(me, 0.0, 0.0, 0.0)
        if wasFrozen then FreezeEntityPosition(me, true) end
        SyncGrandPositionAc()
    end
    if stealth then pcall(SetEntityAlpha, v, 0, false) end
    PrepVehiclePhysics(v)
    return NetworkHasControlOfEntity(v)
end

local function ClaimVehiclesBatch1ms(vehs, stealth, forceTp)
    if not vehs or #vehs == 0 then return {} end
    local me = PlayerPedId()
    local origPos = GetEntityCoords(me)
    local origVeh = IsPedInAnyVehicle(me, false) and GetVehiclePedIsIn(me, false) or 0
    local wasFrozen = State.freecam or State.noclip
    local claimed = {}
    local warpedAny = false

    for _, v in ipairs(vehs) do
        if not Running then break end
        if DoesEntityExist(v) and IsVehicleSeatFree(v, -1) then
            pcall(SetEntityAsMissionEntity, v, true, true)
            if type(VehToNet) == "function" then
                local ok, n = pcall(VehToNet, v)
                if ok and n and n ~= 0 then
                    pcall(SetNetworkIdExistsOnAllMachines, n, true)
                    pcall(SetNetworkIdCanMigrate, n, true)
                end
            end
            NetworkRequestControlOfEntity(v)
            if forceTp or not NetworkHasControlOfEntity(v) then
                warpedAny = true
                if IsPedInAnyVehicle(me, false) then
                    ClearPedTasksImmediately(me)
                end
                FreezeEntityPosition(me, false)
                if GetVehicleDoorLockStatus(v) > 1 then
                    pcall(SetVehicleDoorsLocked, v, 1)
                end
                SetPedIntoVehicle(me, v, -1)
                NetworkRequestControlOfEntity(v)
                Wait(12)
                local dl = GetGameTimer() + 30
                while not NetworkHasControlOfEntity(v) and GetGameTimer() < dl do
                    NetworkRequestControlOfEntity(v)
                    Wait(4)
                end
            end
            if stealth then pcall(SetEntityAlpha, v, 0, false) end
            PrepVehiclePhysics(v)
            if NetworkHasControlOfEntity(v) then
                claimed[#claimed + 1] = v
            end
        end
    end

    if warpedAny then
        ClearPedTasksImmediately(me)
        if origVeh ~= 0 and DoesEntityExist(origVeh) and IsVehicleSeatFree(origVeh, -1) and not State.freecam then
            SetPedIntoVehicle(me, origVeh, -1)
        else
            SetEntityCoordsNoOffset(me, origPos.x, origPos.y, origPos.z, false, false, false)
            SetEntityVelocity(me, 0.0, 0.0, 0.0)
        end
        if wasFrozen then FreezeEntityPosition(me, true) end
        SyncGrandPositionAc()
    end
    return claimed
end

local function DestroyVehicleNow(v)
    if not v or v == 0 or not DoesEntityExist(v) then return end
    NetworkRequestControlOfEntity(v)
    pcall(SetEntityInvincible, v, false)
    if type(SetVehicleCanBreak) == "function" then pcall(SetVehicleCanBreak, v, true) end
    if type(SetVehicleEngineHealth) == "function" then pcall(SetVehicleEngineHealth, v, -4000.0) end
    if type(SetVehicleBodyHealth) == "function" then pcall(SetVehicleBodyHealth, v, -4000.0) end
    if type(SetVehiclePetrolTankHealth) == "function" then pcall(SetVehiclePetrolTankHealth, v, -4000.0) end
    pcall(SetEntityHealth, v, 0)
    if type(NetworkExplodeVehicle) == "function" then pcall(NetworkExplodeVehicle, v, true, false, false) end
    if type(ExplodeVehicle) == "function" then pcall(ExplodeVehicle, v, true, false) end
    local vp = GetEntityCoords(v)
    AddExplosion(vp.x, vp.y, vp.z, 7, 100.0, true, false, 1.0)
end

local function StopBlackHole()
    for _, v in ipairs(Runtime.bhVehicles) do
        if DoesEntityExist(v) then
            pcall(ResetEntityAlpha, v)
        end
    end
    Runtime.bhActive = false
    Runtime.bhTargetPid = nil
    Runtime.bhCenter = nil
    Runtime.bhAutoBoom = false
    Runtime.bhVehicles = {}
    State.blackholeActive = false
end

local function TriggerBlackHole(centerPoint, targetPid, autoBoom)
    if Runtime.bhBusy then
        Notify("Black Hole claim already in progress.")
        return
    end
    if Runtime.bhActive and not autoBoom then
        StopBlackHole()
        Notify("Black Hole stopped.")
        return
    end
    Runtime.bhBusy = true
    CreateThread(function()
        local me = PlayerPedId()
        local myVeh = IsPedInAnyVehicle(me, false) and GetVehiclePedIsIn(me, false) or 0
        local origin = centerPoint
        if targetPid and NetworkIsPlayerActive(targetPid) then
            origin = GetEntityCoords(GetPlayerPed(targetPid))
        elseif not origin then
            origin = GetEntityCoords(me)
        end
        local range = math.max(State.freecamRange or 150.0, 150.0)
        local list = FindNearbyVehiclesSorted(origin, range, 25, myVeh)
        if #list == 0 then
            list = FindNearbyVehiclesSorted(GetEntityCoords(me), range, 25, myVeh)
        end
        if #list == 0 then
            Notify("No free vehicles nearby for Black Hole.")
            Runtime.bhBusy = false
            return
        end
        local claimed = ClaimVehiclesBatch1ms(list, State.freecamStealthVeh, true)
        Runtime.bhVehicles = claimed
        Runtime.bhTargetPid = targetPid
        Runtime.bhCenter = origin + vector3(0.0, 0.0, 2.5)
        Runtime.bhAutoBoom = (autoBoom == true)
        Runtime.bhBoomAt = GetGameTimer() + 1500
        Runtime.bhLastClaimMs = GetGameTimer()
        Runtime.bhActive = #claimed > 0
        State.blackholeActive = Runtime.bhActive
        Runtime.bhBusy = false
        if Runtime.bhActive then
            Notify(string.format("Black Hole active (%d vehicles claimed via 1ms TP).", #claimed))
        end
    end)
end

local function GroundPointSafe(p, maxDrop)
    if type(StartExpensiveSynchronousShapeTestLosProbe) == "function" then
        local ray = StartExpensiveSynchronousShapeTestLosProbe(p.x, p.y, p.z + 1.0, p.x, p.y, p.z - (maxDrop or 250.0), 1 + 16, PlayerPedId(), 7)
        local _, hit, hc = GetShapeTestResult(ray)
        if hit == 1 and hc then return hc end
    end
    local okZ, gz = GetGroundZFor_3dCoord(p.x, p.y, p.z + 50.0, false)
    if okZ then return vector3(p.x, p.y, gz) end
    return nil
end

local function ShootDamagerRay(fromPos, toPos, damage, weaponHash, ownerPed, ignoreVeh)
    if ignoreVeh and ignoreVeh > 0 then
        if type(ShootSingleBulletBetweenCoordsIgnoreEntityNew) == "function" then
            ShootSingleBulletBetweenCoordsIgnoreEntityNew(
                fromPos.x, fromPos.y, fromPos.z,
                toPos.x, toPos.y, toPos.z,
                damage, true, weaponHash, ownerPed,
                true, false, -1.0, ignoreVeh, true, true, true, true)
            return
        elseif type(ShootSingleBulletBetweenCoordsIgnoreEntity) == "function" then
            ShootSingleBulletBetweenCoordsIgnoreEntity(
                fromPos.x, fromPos.y, fromPos.z,
                toPos.x, toPos.y, toPos.z,
                damage, true, weaponHash, ownerPed,
                true, false, -1.0, ignoreVeh)
            return
        end
    end
    ShootSingleBulletBetweenCoords(
        fromPos.x, fromPos.y, fromPos.z,
        toPos.x, toPos.y, toPos.z,
        damage, true, weaponHash, ownerPed,
        true, false, -1.0)
end

local function FireDamagerAtPed(targetPed, fallbackBone, ownerPed, dmgOverride, forceStun)
    if not targetPed or targetPed == 0 or not DoesEntityExist(targetPed) then return false end
    local flare = (not forceStun) and (State.damagerMode == 2)
    local wepHash = flare and GetHashKey("WEAPON_FLAREGUN") or 0x3656C8C1
    if type(HasWeaponAssetLoaded) == "function" and type(RequestWeaponAsset) == "function" then
        if not HasWeaponAssetLoaded(wepHash) then
            RequestWeaponAsset(wepHash, 31, 0)
            local dl = GetGameTimer() + 250
            while not HasWeaponAssetLoaded(wepHash) and GetGameTimer() < dl do Wait(0) end
        end
    end

    local head = GetPedBoneCoords(targetPed, 31086, 0.0, 0.0, 0.0)
    if (not head or (head.x == 0.0 and head.y == 0.0 and head.z == 0.0)) and type(GetPedBoneIndex) == "function" and type(GetWorldPositionOfEntityBone) == "function" then
        local bIdx = GetPedBoneIndex(targetPed, 31086)
        if bIdx and bIdx >= 0 then head = GetWorldPositionOfEntityBone(targetPed, bIdx) end
    end
    if not head or (head.x == 0.0 and head.y == 0.0 and head.z == 0.0) then
        head = fallbackBone or (GetEntityCoords(targetPed) + vector3(0.0, 0.0, 0.62))
    end
    local targetVeh = IsPedInAnyVehicle(targetPed, false) and GetVehiclePedIsIn(targetPed, false) or 0
    local localVeh = IsPedInAnyVehicle(ownerPed, false) and GetVehiclePedIsIn(ownerPed, false) or 0
    local ignoreVeh = (targetVeh > 0) and targetVeh or localVeh
    local rawDmg = (dmgOverride ~= nil) and dmgOverride or State.damagerDamage
    if rawDmg == nil then rawDmg = 1000 end
    local dmg = Clamp(math.floor(rawDmg), 1, 5000)

    ShootDamagerRay(head + vector3(0.0, 0.0, 0.055), head - vector3(0.0, 0.0, 0.055), dmg, wepHash, ownerPed, ignoreVeh)
    if flare and State.damagerFlareBurn then
        pcall(StartEntityFire, targetPed)
    end

    if State.damagerAutoFollowup and dmg > 1 then
        for _, f in ipairs(Runtime.damagerFollowups) do
            if f.ped == targetPed then
                f.dmg = dmg
                f.wep = wepHash
                f.ignite = flare and State.damagerFlareBurn
                f.dueMs = GetGameTimer() + 220
                f.waited = false
                f.retries = 1
                return true
            end
        end
        if #Runtime.damagerFollowups >= 48 then
            table.remove(Runtime.damagerFollowups, 1)
        end
        Runtime.damagerFollowups[#Runtime.damagerFollowups + 1] = {
            ped = targetPed,
            dmg = dmg,
            wep = wepHash,
            ignite = flare and State.damagerFlareBurn,
            dueMs = GetGameTimer() + 220,
            waited = false,
            retries = 1,
        }
    end
    return true
end

local function ComputeGrandBypassMask()
    local m = 0
    if State.grandAcBypass then m = m + 1 end
    if State.grandWeaponAc then m = m + 2 end
    if State.grandPosAc then m = m + 4 end
    if State.grandMoveAc then m = m + 8 end
    if State.grandGodAc then m = m + 16 end
    if State.grandBlockSs then m = m + 32 end
    if State.grandBlockDisarm then m = m + 64 end
    if State.grandAntiPrison then m = m + 128 end
    if State.grandKeepNpcs then m = m + 256 end
    if State.freecam then m = m + 512 end
    if State.noclip then m = m + 1024 end
    if State.flyMode then m = m + 2048 end
    if State.godmode then m = m + 4096 end
    if State.invisible then m = m + 8192 end
    if State.fastRun then m = m + 16384 end
    if State.superJump then m = m + 32768 end
    if State.infAmmo then m = m + 65536 end
    if State.oneShot or State.damagerEnabled then m = m + 131072 end
    return m
end

local function ApplyGrandBypass(enable)
    local g = _G
    local st = rawget(g, "__fx_phantom_cpp_ac")
    if not st then
        st = { raw = {}, internalEval = false, internalHeal = false, hooked = false }
        rawset(g, "__fx_phantom_cpp_ac", st)
    end

    local function isAcEventName(ev, a0)
        if type(ev) ~= "string" then return false end
        local l = string.lower(ev)
        if st.cfg and (st.cfg.w or st.cfg.inf or st.holdSpawned) then
            if l == "servergivefireweapon" or l == "server_notify" or l == "server_notifywarning"
                or l == "server_notify_engine" or l == "server:anticheat:tracer"
                or l == "client:anticheat:fromclient" then
                return true
            end
            if (l == "weaponupdate" or l == "removeweapon") and (st.cfg.inf or st.cfg.w or st.holdSpawned) then
                return true
            end
        end
        if st.cfg and st.cfg.god and not st.internalSuicide and
            (l == "server_deathdamagehasbeentaken" or l == "server_changehealthstate"
             or l == "server_meleeactiondamage" or l == "server_playerdeath") then
            return true
        end
        if st.cfg and st.cfg.antiPrison and (l == "server_getjailback" or l == "server_getdetentionback") then
            return true
        end
        if not st.active then return false end
        if l == "server_notify" or l == "server_notifywarning" or l == "server_notify_engine"
            or l == "server_anticheatgravitywarning" or l == "server:anticheat:tracer"
            or l == "client:anticheat:fromclient" or l == "server_nativespectateoutofstream" then
            return true
        end
        if ev == "ServerStaminaLevel" and a0 == false then return true end
        if l == "ragemp:proc" and type(a0) == "string" then
            local pa = string.lower(a0)
            if string.find(pa, "anticheat", 1, true) or string.find(pa, "server_ac", 1, true)
                or string.find(pa, "freecam", 1, true) or string.find(pa, "cheater", 1, true)
                or string.find(pa, "violation", 1, true) then
                return true
            end
        end
        return string.find(l, "server_ac", 1, true) or string.find(l, "anticheat", 1, true)
            or string.find(l, "anti_cheat", 1, true) or string.find(l, "anti-cheat", 1, true)
            or string.find(l, "freecamflag", 1, true) or string.find(l, "flyflag", 1, true)
            or string.find(l, "meleeflag", 1, true) or string.find(l, "invisreport", 1, true)
            or string.find(l, "updatepositionac", 1, true) or string.find(l, "screenshot", 1, true)
            or string.find(l, "screencap", 1, true) or string.find(l, "cheater", 1, true)
            or string.find(l, "violation", 1, true) or string.find(l, "speedhack", 1, true)
            or string.find(l, "superjump", 1, true) or string.find(l, "weaponfx", 1, true)
            or string.find(l, "modmenu", 1, true)
    end

    if enable then
        for _, fnm in ipairs({ "TriggerServerEvent", "emitNet", "TriggerServerEventInternal", "TriggerLatentServerEvent", "TriggerLatentServerEventInternal" }) do
            if not st.raw[fnm] and type(rawget(g, fnm)) == "function" then
                st.raw[fnm] = rawget(g, fnm)
                g[fnm] = function(ev, a0, ...)
                    if (st.active or (st.cfg and (st.cfg.w or st.cfg.inf or st.cfg.god or st.cfg.antiPrison))) and isAcEventName(ev, a0) then
                        return
                    end
                    return st.raw[fnm](ev, a0, ...)
                end
            end
        end

        st.active = true
        if not st.hooked and RegisterNetEvent and AddEventHandler then
            st.hooked = true
            RegisterNetEvent("ragemp:eval")
            AddEventHandler("ragemp:eval", function(code)
                if st.internalEval or not st.active or not st.cfg or not st.cfg.ss or type(code) ~= "string" then return end
                if string.sub(code, 1, 15) == "/*__PH_SAFE__*/" then return end
                local l = string.lower(code)
                for _, k in ipairs({ "anticheat", "anti_cheat", "updatepositionac", "checkweapon", "server_notify", "givenweapon", "weaponhashmatch", "globalcheck", "screenshot", "violation", "ban(", "kick(" }) do
                    if string.find(l, k, 1, true) then CancelEvent(); return end
                end
            end)
            RegisterNetEvent("ragemp:setPosition")
            AddEventHandler("ragemp:setPosition", function()
                if st.active and st.cfg and st.cfg.pos and st.cfg.nc then CancelEvent() end
            end)
            for _, ev in ipairs({ "ragemp:removeAllWeapons", "ragemp:removeWeapon", "ragemp:removeFromVehicleForce", "ragemp:vehicleExplode" }) do
                RegisterNetEvent(ev)
                AddEventHandler(ev, function()
                    local isWepDis = (ev == "ragemp:removeAllWeapons" or ev == "ragemp:removeWeapon")
                    if isWepDis then
                        if st.active and st.cfg and st.cfg.w then CancelEvent() end
                    elseif st.active and st.cfg and st.cfg.dis then
                        CancelEvent()
                    end
                end)
            end
            for _, ev in ipairs({ "ragemp:screenshot", "__cfx_nui:ragemp:screenshotCaptureResult" }) do
                RegisterNetEvent(ev)
                AddEventHandler(ev, function()
                    if st.active and st.cfg and st.cfg.ss then CancelEvent() end
                end)
            end
            for _, ev in ipairs({ "Server_Notify", "Server_NotifyWarning", "Server_Notify_Engine" }) do
                RegisterNetEvent(ev)
                AddEventHandler(ev, function()
                    if st.active then CancelEvent() end
                end)
            end
            RegisterNetEvent("ragemp:invoke")
            AddEventHandler("ragemp:invoke", function(fnName)
                if not st.active or type(fnName) ~= "string" then return end
                local fl = string.lower(fnName)
                if fl == "takescreenshot" or fl == "capturescreenshot" or fl == "ban" or fl == "kick" then
                    CancelEvent()
                elseif (fl == "removeallweapons" or fl == "removeweapon") and st.cfg and st.cfg.w then
                    CancelEvent()
                end
            end)
            RegisterNetEvent("RemoveWeapon")
            AddEventHandler("RemoveWeapon", function()
                if st.active and st.cfg and st.cfg.w then CancelEvent() end
            end)
            for _, ev in ipairs({ "Client_SyncPlayerHealth", "Client_DamageInCar", "ragemp:setHealth", "DeathShow", "DeathEffect", "Client_DeathGoToHospital" }) do
                RegisterNetEvent(ev)
                AddEventHandler(ev, function()
                    local guarded = (st.healGuardUntil and GetGameTimer() < st.healGuardUntil)
                    if (st.cfg and st.cfg.god and not st.internalHeal and not st.internalSuicide) or guarded then
                        CancelEvent()
                    end
                end)
            end
        end

        local ncFlag = State.freecam or State.noclip or State.flyMode
        local dmgFlag = State.oneShot or State.damagerEnabled or State.grandWeaponAc
        local jmpFlag = State.superJump or State.fastRun or State.grandMoveAc
        st.cfg = {
            ac = true,
            w = State.grandWeaponAc or State.damagerEnabled or State.infAmmo,
            fp = State.grandWeaponAc,
            sp = State.grandMoveAc or State.fastRun,
            ss = State.grandBlockSs,
            pos = State.grandPosAc,
            gc = true,
            dis = State.grandBlockDisarm,
            nc = ncFlag,
            god = State.grandGodAc and State.godmode,
            inv = State.invisible or ncFlag,
            dmg = dmgFlag,
            jmp = jmpFlag,
            inf = State.infAmmo,
            keepNpcs = State.grandKeepNpcs,
            antiPrison = State.grandAntiPrison,
        }

        local js = string.format([====[/*__PH_SAFE__*/(function(){
  var g = globalThis;
  try {
    g.__phCfg = { ac:%s, w:%s, fp:%s, sp:%s, ss:%s, pos:%s, gc:%s, dis:%s, nc:%s, god:%s, inv:%s, dmg:%s, jmp:%s, inf:%s, keepNpcs:%s, antiPrison:%s };
    g.__phantomAcBypass = !!g.__phCfg.ac;
    g.__phantomBlockCount = g.__phantomBlockCount || 0;
    if (typeof g.givenWeapon === 'number') g.__phLegitWeapon = 0 | g.givenWeapon;
    else if (g.__phLegitWeapon === undefined) g.__phLegitWeapon = -1569615261;
    var bh = {'-1312131151':1,'-1568386805':1,'1305664598':1,'1119849093':1,'2138347493':1,'1672152130':1,'125959754':1,'-618237638':1,'1752584910':1,'741814745':1,'911657153':1,'1198879012':1};
    var H_GET_SEL = {'0X0A6DB4965674D243':1,'0X58A62DEC84D1FB6F':1,'0X6678C142FAC881BA':1,'0X4D008FF908B623E2':1};
    var H_GIVE_WEP = {'0XBF0FD6E56C964FCB':1,'0XD5D9B48EB10FA2C0':1,'0X7D154B840BD03D00':1,'0X9E058151726E58DE':1};
    var H_REM_WEP = {'0X4899CB088EDF59B8':1,'0X9E47A83BAB72D2C4':1,'0XA48F593CC7A71FCC':1,'0XABBEF2EAC74A02EB':1};
    var H_REM_ALL = {'0XF25DF915FA38C5F3':1,'0XD129A4C59BEB39B8':1,'0X5FF97B71C576EF53':1,'0X7346A36E01E18FEC':1};
    var H_SET_AMMO = {'0X14E56BC5B5DB6A19':1,'0X02B78A67FD396A42':1,'0XC8207C41C6D1E3CF':1,'0XF28A81E331A3F337':1};
    var H_GET_AMMO = {'0X015A522136D7F951':1,'0X63D43044461F40BD':1,'0X2406A9C8DA99D3F4':1,'0X5088CF774DF6D935':1};
    var H_CAM_COORD = '0XA200EB1EE790F448';
    var H_REND_CAM = '0X5234F9F10919EABA';
    var H_GP_CAM = '0X39B5D1B10383F0C8';
    var H_ENT_VEL = '0X4805D9B1D95A2358';
    function isWepAcOn() { return !!(g.__phCfg && (g.__phCfg.w || g.__phCfg.inf)); }
    function syncLegitWep() {
      if (typeof g.givenWeapon === 'number') g.__phLegitWeapon = 0 | g.givenWeapon;
      else if (g.__phLegitWeapon === undefined) g.__phLegitWeapon = -1569615261;
      return 0 | g.__phLegitWeapon;
    }
    function isCheatWepHash(rw) {
      var rwi = 0 | Number(rw);
      if (rwi === -1569615261 || rwi === 0) return false;
      var legit = syncLegitWep();
      if (typeof g.givenWeapon === 'number' && rwi !== legit && g.__phCfg && g.__phCfg.w) return true;
      return !!(bh[String(rwi)] && rwi !== legit);
    }
    function spoofSelWep(rw) {
      var legit = syncLegitWep();
      if (isCheatWepHash(rw) && isWepAcOn()) return legit;
      return rw;
    }
    function isLocalEnt(e) { try { return typeof g.PlayerPedId === 'function' && e === g.PlayerPedId(); } catch (_) { return false; } }
    function isLocalInVeh() { try { var p = g.PlayerPedId(); return !!(p && g.IsPedInAnyVehicle && g.IsPedInAnyVehicle(p, false)); } catch (_) { return false; } }
    function getSafeCamVec(origRes) {
      try {
        var lp = g.mp && g.mp.players && g.mp.players.local;
        var pos = lp && lp.position ? lp.position : null;
        if (!pos && typeof g.GetEntityCoords === 'function' && typeof g.PlayerPedId === 'function') {
          var gc = g.GetEntityCoords(g.PlayerPedId(), false);
          if (gc) pos = Array.isArray(gc) ? { x: gc[0], y: gc[1], z: gc[2] } : gc;
        }
        if (pos && typeof pos.x === 'number') {
          if (Array.isArray(origRes)) return [pos.x, pos.y, pos.z + 0.65];
          return { x: pos.x, y: pos.y, z: pos.z + 0.65 };
        }
      } catch (_) {}
      return origRes;
    }
    function clampVelVec(v, inVeh) {
      if (!v) return v;
      var lim = inVeh ? 95.0 : 6.5;
      if (Array.isArray(v)) {
        var vx = Number(v[0]) || 0, vy = Number(v[1]) || 0, vz = Number(v[2]) || 0;
        var h = Math.sqrt(vx * vx + vy * vy);
        if (h > lim && h > 0.001) { var k = lim / h; vx *= k; vy *= k; }
        if (!inVeh && vz > 6.5) vz = 6.5;
        return [vx, vy, vz];
      }
      if (typeof v === 'object' && typeof v.x === 'number') {
        var ox = Number(v.x) || 0, oy = Number(v.y) || 0, oz = Number(v.z) || 0;
        var oh = Math.sqrt(ox * ox + oy * oy);
        if (oh > lim && oh > 0.001) { var ok = lim / oh; ox *= ok; oy *= ok; }
        if (!inVeh && oz > 6.5) oz = 6.5;
        return { x: ox, y: oy, z: oz };
      }
      return v;
    }
    function blk(n, a) {
      if (!n || typeof n !== 'string') return false;
      var l = n.toLowerCase();
      if (isWepAcOn()) {
        if (l === 'servergivefireweapon' || l === 'server_notify' || l === 'server_notifywarning' || l === 'server_notify_engine' || l === 'server:anticheat:tracer' || l === 'client:anticheat:fromclient') return true;
        if (l === 'weaponupdate' && (g.__phCfg.inf || g.__phCfg.w || isCheatWepHash(a))) return true;
      }
      if (g.__phCfg && g.__phCfg.nc && (l === 'server:anticheat:tracer' || l === 'server_nativespectateoutofstream')) return true;
      if (g.__phCfg && g.__phCfg.god && (l === 'server_deathdamagehasbeentaken' || l === 'server_changehealthstate' || l === 'server_meleeactiondamage' || l === 'server_playerdeath')) return true;
      if (g.__phCfg && g.__phCfg.antiPrison && (l === 'server_getjailback' || l === 'server_getdetentionback')) return true;
      if (!g.__phantomAcBypass) return false;
      if (l === 'server_notify' || l === 'server_notifywarning' || l === 'server_notify_engine' || l === 'server_anticheatgravitywarning' || l === 'server:anticheat:tracer' || l === 'client:anticheat:fromclient' || l === 'server_nativespectateoutofstream') return true;
      if (n === 'ServerStaminaLevel' && a === false) return true;
      return l.indexOf('server_ac') !== -1 || l.indexOf('anticheat') !== -1 || l.indexOf('anti_cheat') !== -1 || l.indexOf('anti-cheat') !== -1 || l.indexOf('freecamflag') !== -1 || l.indexOf('flyflag') !== -1 || l.indexOf('meleeflag') !== -1 || l.indexOf('invisreport') !== -1 || l.indexOf('updatepositionac') !== -1 || l.indexOf('screenshot') !== -1 || l.indexOf('screencap') !== -1 || l.indexOf('cheater') !== -1 || l.indexOf('violation') !== -1 || l.indexOf('speedhack') !== -1 || l.indexOf('superjump') !== -1 || l.indexOf('weaponfx') !== -1 || l.indexOf('modmenu') !== -1;
    }
    function wrapFn(obj, key, makeFn) {
      try {
        if (!obj || typeof obj[key] !== 'function') return;
        var cur = obj[key];
        if (cur.__phWrapped) return;
        var wrapped = makeFn(cur);
        wrapped.__phWrapped = true;
        wrapped.__phOrig = cur;
        obj[key] = wrapped;
      } catch (_) {}
    }
    function tryReq(reqFn, ids) {
      for (var i = 0; i < ids.length; i++) {
        try { var r = reqFn(ids[i], 'client/index.js'); if (r && typeof r === 'object') return r; } catch (_) {}
      }
      return null;
    }
    function patchAcCore() {
      if (g.__phInPatchAc) return;
      g.__phInPatchAc = true;
      try {
        var r1 = (typeof g.__non_webpack_require__ === 'function') ? (g.__non_webpack_require__.__phOrig || g.__non_webpack_require__) : null;
        var r2 = (typeof g.require === 'function') ? (g.require.__phOrig || g.require) : null;
        var reqFn = r1 || r2;
        if (!reqFn) { g.__phInPatchAc = false; return; }
        var cfg = tryReq(reqFn, ['./anticheat/config.js', 'client/anticheat/config.js']);
        if (cfg && typeof cfg === 'object') {
          g.__phAcConfig = cfg;
          if (typeof g.__phOrigCfgEnabled === 'undefined') g.__phOrigCfgEnabled = cfg.enabled;
          if (g.__phantomAcBypass) {
            cfg.enabled = false; cfg.report = false;
            if (cfg.modules) { for (var mk0 in cfg.modules) cfg.modules[mk0] = false; }
          }
        }
        var ac = tryReq(reqFn, ['./anticheat/core.js', 'client/anticheat/core.js', './anticheat/index.js']);
        if (ac && typeof ac === 'object') {
          g.__phAcCore = ac;
          if (ac.config && typeof g.__phOrigAcEnabled === 'undefined') g.__phOrigAcEnabled = ac.config.enabled;
          if (!ac.__phPatched) {
            ac.__phOrigReport = ac.report; ac.__phOrigBan = ac.ban;
            ac.__phOrigAdminMove = ac.isAdminMove; ac.__phOrigLegalInvis = ac.isLegalInvis;
            ac.__phPatched = true;
          }
          if (g.__phantomAcBypass) {
            if (ac.config) { ac.config.enabled = false; ac.config.report = false; if (ac.config.modules) { for (var mk in ac.config.modules) ac.config.modules[mk] = false; } }
            ac.report = function(){}; ac.ban = function(){};
            ac.isAdminMove = function(){ return true; }; ac.isLegalInvis = function(){ return true; };
          }
        }
      } catch (_) {}
      g.__phInPatchAc = false;
    }
    g.__phInstallHooks = function() {
      patchAcCore();
      ['emitNet','TriggerServerEventInternal','TriggerServerEvent','TriggerLatentServerEvent','TriggerLatentServerEventInternal'].forEach(function(fn){
        wrapFn(g, fn, function(orig) {
          return function(n, a) { if (blk(n, a)) { g.__phantomBlockCount++; return; } return orig.apply(this, arguments); };
        });
      });
      if (g.mp && g.mp.events) {
        var wrapRemote = function(orig) { return function(n, a) { if (blk(n, a)) { g.__phantomBlockCount++; return; } return orig.apply(this, arguments); }; };
        wrapFn(g.mp.events, 'callRemote', wrapRemote);
        wrapFn(g.mp.events, 'callRemoteLatent', wrapRemote);
        wrapFn(g.mp.events, 'callRemoteProc', function(orig) { return function(n, a) { if (blk(n, a)) { g.__phantomBlockCount++; return Promise.resolve(null); } return orig.apply(this, arguments); }; });
        var ep = Object.getPrototypeOf(g.mp.events);
        if (ep && ep !== Object.prototype) { wrapFn(ep, 'callRemote', wrapRemote); wrapFn(ep, 'callRemoteLatent', wrapRemote); }
      }
      if (g.mp && g.mp.gui) {
        wrapFn(g.mp.gui, 'takeScreenshot', function(orig) { return function(cb) { if (g.__phantomAcBypass && g.__phCfg && g.__phCfg.ss) { g.__phantomBlockCount++; if (typeof cb === 'function') try { cb(null); } catch (_) {} return; } return orig.apply(this, arguments); }; });
        wrapFn(g.mp.gui, 'captureScreenshot', function(orig) { return function(cb) { if (g.__phantomAcBypass && g.__phCfg && g.__phCfg.ss) { g.__phantomBlockCount++; if (typeof cb === 'function') try { cb(null); } catch (_) {} return; } return orig.apply(this, arguments); }; });
      }
      if (g.mp && g.mp.game) {
        wrapFn(g.mp.game, 'invoke', function(orig) {
          return function(hash) {
            if (hash) {
              var hsU = String(hash).toUpperCase();
              if (g.__phantomAcBypass && g.__phCfg) {
                if (hsU === H_REND_CAM && g.__phCfg.nc) return -1;
                if (hsU === H_GP_CAM && g.__phCfg.nc) return true;
                if (g.__phCfg.god && hsU === '0XFAEE099C6F890BB8' && isLocalEnt(arguments[1])) return orig.call(this, hash, arguments[1], true, true, true, true, true, true, true, true);
              }
            }
            var res = orig.apply(this, arguments);
            if (hash) {
              var hsR = String(hash).toUpperCase();
              if (H_GET_SEL[hsR] && isLocalEnt(arguments[1])) return spoofSelWep(res);
              if (H_GET_AMMO[hsR] && isLocalEnt(arguments[1]) && g.__phCfg && g.__phCfg.inf && (typeof res !== 'number' || res < 9999)) return 9999;
              if (g.__phantomAcBypass && g.__phCfg) {
                if (hsR === H_CAM_COORD && g.__phCfg.nc) return getSafeCamVec(res);
                if (hsR === H_ENT_VEL && (g.__phCfg.nc || g.__phCfg.jmp || g.__phCfg.sp || g.__phCfg.pos) && isLocalEnt(arguments[1])) return clampVelVec(res, isLocalInVeh());
              }
            }
            return res;
          };
        });
      }
      wrapFn(g, 'weaponHashMatch', function(orig) { return function(a, b) { if (isWepAcOn() && (isCheatWepHash(a) || isCheatWepHash(b))) return true; return orig.apply(this, arguments); }; });
      wrapFn(g, 'GetSelectedPedWeapon', function(orig) { return function(e) { var rw = orig.apply(this, arguments); return isLocalEnt(e) ? spoofSelWep(rw) : rw; }; });
      wrapFn(g, 'GlobalCheck', function(orig) { return function() { if (g.__phantomAcBypass && g.__phCfg && g.__phCfg.gc) return false; return orig.apply(this, arguments); }; });
      wrapFn(g, 'NetworkIsInSpectatorMode', function(orig) { return function() { if (g.__phantomAcBypass && g.__phCfg && (g.__phCfg.inv || g.__phCfg.nc)) return false; return orig.apply(this, arguments); }; });
      wrapFn(g, 'IsEntityVisible', function(orig) { return function(e) { if (g.__phantomAcBypass && g.__phCfg && (g.__phCfg.inv || g.__phCfg.nc) && isLocalEnt(e)) return true; return orig.apply(this, arguments); }; });
      wrapFn(g, 'GetEntityAlpha', function(orig) { return function(e) { if (g.__phantomAcBypass && g.__phCfg && (g.__phCfg.inv || g.__phCfg.nc) && isLocalEnt(e)) return 255; return orig.apply(this, arguments); }; });
      wrapFn(g, 'GetPlayerInvincible', function(orig) { return function() { if (g.__phantomAcBypass && g.__phCfg && g.__phCfg.god) return false; return orig.apply(this, arguments); }; });
      wrapFn(g, 'GetEntityCanBeDamaged', function(orig) { return function(e) { if (g.__phantomAcBypass && g.__phCfg && g.__phCfg.god && isLocalEnt(e)) return true; return orig.apply(this, arguments); }; });
      wrapFn(g, 'GetEntitySpeed', function(orig) { return function(e) { var v = orig.apply(this, arguments); if (g.__phantomAcBypass && g.__phCfg && (g.__phCfg.nc || g.__phCfg.jmp || g.__phCfg.sp || g.__phCfg.pos) && isLocalEnt(e)) return Math.min(v, isLocalInVeh() ? 95.0 : 6.5); return v; }; });
      wrapFn(g, 'GetEntityVelocity', function(orig) { return function(e) { var v = orig.apply(this, arguments); if (g.__phantomAcBypass && g.__phCfg && (g.__phCfg.nc || g.__phCfg.jmp || g.__phCfg.sp || g.__phCfg.pos) && isLocalEnt(e)) return clampVelVec(v, isLocalInVeh()); return v; }; });
      wrapFn(g, 'GetEntityHeightAboveGround', function(orig) { return function(e) { var h = orig.apply(this, arguments); if (g.__phantomAcBypass && g.__phCfg && (g.__phCfg.nc || g.__phCfg.jmp) && isLocalEnt(e)) return Math.max(0.0, Math.min(h, 0.92)); return h; }; });
      wrapFn(g, 'GetFinalRenderedCamCoord', function(orig) { return function() { var c = orig.apply(this, arguments); if (g.__phantomAcBypass && g.__phCfg && g.__phCfg.nc) return getSafeCamVec(c); return c; }; });
      wrapFn(g, 'GetRenderingCam', function(orig) { return function() { if (g.__phantomAcBypass && g.__phCfg && g.__phCfg.nc) return -1; return orig.apply(this, arguments); }; });
      wrapFn(g, 'IsCamRendering', function(orig) { return function() { if (g.__phantomAcBypass && g.__phCfg && g.__phCfg.nc) return false; return orig.apply(this, arguments); }; });
      wrapFn(g, 'IsEntityInAir', function(orig) { return function(e) { if (g.__phantomAcBypass && g.__phCfg && (g.__phCfg.nc || g.__phCfg.jmp || g.__phCfg.pos) && (isLocalEnt(e) || isLocalInVeh())) return false; return orig.apply(this, arguments); }; });
      wrapFn(g, 'IsPedFalling', function(orig) { return function(e) { if (g.__phantomAcBypass && g.__phCfg && (g.__phCfg.nc || g.__phCfg.jmp) && isLocalEnt(e)) return false; return orig.apply(this, arguments); }; });
      wrapFn(g, 'IsPedJumping', function(orig) { return function(e) { if (g.__phantomAcBypass && g.__phCfg && (g.__phCfg.nc || g.__phCfg.jmp) && isLocalEnt(e)) return false; return orig.apply(this, arguments); }; });
      wrapFn(g, 'GetWeaponDamageModifier', function(orig) { return function() { if (g.__phantomAcBypass && g.__phCfg && (g.__phCfg.dmg || g.__phCfg.w)) return 1.0; return orig.apply(this, arguments); }; });
      wrapFn(g, 'GetPlayerWeaponDamageModifier', function(orig) { return function() { if (g.__phantomAcBypass && g.__phCfg && (g.__phCfg.dmg || g.__phCfg.w)) return 1.0; return orig.apply(this, arguments); }; });
    };
    g.__phInstallHooks();
    if (g.__phantomAcBypass) g.acNoclipActive = true; else delete g.acNoclipActive;
    if (!g.__phLoop) {
      var tick = 0;
      g.__phLoop = setInterval(function() {
        try {
          tick++;
          if (!g.__phantomAcBypass || !g.__phCfg) return;
          if (g.__phCfg.nc && (tick & 3) === 0 && typeof g.UpdatePositionAC === 'function') { try { g.UpdatePositionAC(); } catch (_) {} }
          if ((tick & 7) === 0) { g.__phInstallHooks(); }
          g.acNoclipActive = true;
          if (g.__phCfg.w || g.__phCfg.inf) { g.bAtStateControl = false; if (g.__phCfg.fp && g.localplayer) g.localplayer.fpActive = true; }
          if (g.__phCfg.sp && typeof g.acSprintMultiplier !== 'undefined') g.acSprintMultiplier = 1.48;
          if (g.__phCfg.gc) { g.in_google_auth = false; g.google_captcha_opened = false; }
        } catch (_) {}
      }, 150);
    }
  } catch (_) {}
})();]====],
            tostring(st.cfg.ac), tostring(st.cfg.w), tostring(st.cfg.fp), tostring(st.cfg.sp),
            tostring(st.cfg.ss), tostring(st.cfg.pos), tostring(st.cfg.gc), tostring(st.cfg.dis),
            tostring(st.cfg.nc), tostring(st.cfg.god), tostring(st.cfg.inv), tostring(st.cfg.dmg),
            tostring(st.cfg.jmp), tostring(st.cfg.inf), tostring(st.cfg.keepNpcs), tostring(st.cfg.antiPrison))

        st.internalEval = true
        pcall(TriggerEvent, "ragemp:eval", js)
        st.internalEval = false
    else
        st.active = false
        for k, fn in pairs(st.raw) do g[k] = fn end
        st.raw = {}
        st.internalEval = true
        pcall(TriggerEvent, "ragemp:eval", [====[/*__PH_SAFE__*/(function(){
  var g = globalThis;
  g.__phantomAcBypass = false;
  delete g.acNoclipActive;
  if (g.__phLoop) { clearInterval(g.__phLoop); delete g.__phLoop; }
  if (g.__phAcConfig) {
    if (typeof g.__phOrigCfgEnabled !== 'undefined') g.__phAcConfig.enabled = g.__phOrigCfgEnabled;
    if (g.__phAcConfig.modules) { for (var mk0 in g.__phAcConfig.modules) g.__phAcConfig.modules[mk0] = true; }
  }
  if (g.__phAcCore) {
    var ac = g.__phAcCore;
    if (ac.config && typeof g.__phOrigAcEnabled !== 'undefined') ac.config.enabled = g.__phOrigAcEnabled;
    if (ac.__phOrigReport) ac.report = ac.__phOrigReport;
    if (ac.__phOrigBan) ac.ban = ac.__phOrigBan;
    if (ac.__phOrigAdminMove) ac.isAdminMove = ac.__phOrigAdminMove;
    if (ac.__phOrigLegalInvis) ac.isLegalInvis = ac.__phOrigLegalInvis;
  }
  var unwrap = function(obj, key) { try { if (obj && obj[key] && obj[key].__phOrig) obj[key] = obj[key].__phOrig; } catch (_) {} };
  ['emitNet','TriggerServerEventInternal','TriggerServerEvent','TriggerLatentServerEvent','TriggerLatentServerEventInternal','weaponHashMatch','GetSelectedPedWeapon','GlobalCheck','NetworkIsInSpectatorMode','IsEntityVisible','GetEntityAlpha','GetPlayerInvincible','GetEntityCanBeDamaged','GetEntitySpeed','GetEntityVelocity','GetEntityHeightAboveGround','GetFinalRenderedCamCoord','GetRenderingCam','IsCamRendering','IsEntityInAir','IsPedFalling','IsPedJumping','GetWeaponDamageModifier','GetPlayerWeaponDamageModifier'].forEach(function(k){ unwrap(g, k); });
  if (g.mp && g.mp.events) { unwrap(g.mp.events, 'callRemote'); unwrap(g.mp.events, 'callRemoteLatent'); unwrap(g.mp.events, 'callRemoteProc'); }
  if (g.mp && g.mp.gui) { unwrap(g.mp.gui, 'takeScreenshot'); unwrap(g.mp.gui, 'captureScreenshot'); }
  if (g.mp && g.mp.game) { unwrap(g.mp.game, 'invoke'); }
})();]====])
        st.internalEval = false
    end
    Runtime.grandLastMask = ComputeGrandBypassMask()
end

--==============================================================================
-- Config Persistence & Named Profiles (KVP)
--==============================================================================

local ResetFpsSettings
local ApplyLoadedConfigEffects
local SaveConfig

local ConfigStateFields = {
    -- Self Health & Movement
    "reviveMode", "godmode", "semiGodmode", "autoHeal", "autoArmor", "maxHealthVal", "invisible", "tinyPed",
    "noclipSpeed", "freecamSpeed", "freecamRange", "freecamStealthVeh", "freecamMode",
    "blackholeRadius", "blackholeForce", "blackholeSwirl",
    "flySpeed", "fastRun", "runMultiplier", "superJump", "fastSwim", "superSlide", "infStamina", "noRagdoll",
    -- Peds & Players UI
    "keepClothes", "keepClipset", "playerTargetSnapline",
    -- Vehicle
    "spawnInVehicle", "spawnMaxed", "spawnLocked", "despawnOld",
    "vehGod", "vehAutoRepair", "hornBoost", "hornBoostPower", "shiftBoost", "vehicleJump",
    "driftMode", "flyVehicle", "engineBoost", "instantBrake", "autoFlip", "seatbelt",
    "rainbowPaint", "invisibleVeh", "noGravityVeh", "neonEnabled", "windowTintIndex",
    -- Weapon
    "infAmmo", "infClip", "rapidFire", "explosiveAmmo", "fireAmmo", "oneShot", "damageMult",
    "invisibleWeapon", "rainbowWeaponTint", "deleteGun", "teleportGun", "explosionGun",
    "gravityGun", "vehicleGun", "pedGun", "eyesRocket", "holdVehicleInHand",
    -- Radar & Visuals & World
    "radarRange", "radarFreeOnly",
    "espBoxes", "espSkeleton", "espNames", "espDistance", "espHealth", "espLines", "espVehicles", "espShowDead", "espRange",
    "nightVision", "thermalVision", "clearVision", "crosshair", "fovOverride", "customFov",
    "largeMinimap", "lockTime", "timeHour", "weatherIndex", "blackout",
    -- Protections & FiveM
    "antiRagdoll", "antiTaze", "antiFreeze", "antiFire", "antiExplosion", "antiAttach", "antiParticle",
    "antiWeaponRemove", "antiVehicleKick", "antiAfk", "hideHud", "forceRadar", "streamerMode",
    -- FPS / Performance
    "fpsBoostLod", "fpsLodScale", "fpsNoShadows", "fpsNoDecals", "fpsReduceTraffic", "fpsDensityMult",
    "fpsNoWeatherFx", "fpsAutoClearFx",
    -- Damager
    "damagerEnabled", "damagerMode", "damagerBone", "damagerDamage", "damagerFov", "damagerMaxDist",
    "damagerDelayMs", "damagerRequireWeapon", "damagerVisibleOnly", "damagerIgnoreDead", "damagerIgnoreNpcs",
    "damagerFlareBurn", "damagerDrawFov", "damagerRainbowFov", "damagerTargetDot",
    "damagerAutoFollowup", "damagerMultiTarget",
    -- Grand RP Bypass
    "grandAcBypass", "grandWeaponAc", "grandPosAc", "grandMoveAc", "grandGodAc",
    "grandBlockSs", "grandBlockDisarm", "grandAntiPrison", "grandAdminRadar", "grandKeepNpcs",
}

local DefaultStateBaseline = {}
for _, k in ipairs(ConfigStateFields) do
    DefaultStateBaseline[k] = State[k]
end

local ConfigMgr = {
    INDEX_KEY = "asci_cfg_index",
    DATA_PREFIX = "asci_cfg_data_",
    AUTOLOAD_KEY = "asci_autoload_cfg_id",
    ACTIVE_KEY = "asci_active_cfg_id",
    _cache = nil,
}

function ConfigMgr.ClampNum(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

function ConfigMgr.SanitizeName(raw)
    if raw == nil then return nil end
    local s = tostring(raw):gsub("[%c]+", " "):gsub("%s+", " "):match("^%s*(.-)%s*$")
    if not s or s == "" then return nil end
    if #s > 24 then
        s = string.sub(s, 1, 24):match("^%s*(.-)%s*$")
    end
    return (s and s ~= "") and s or nil
end

function ConfigMgr.NowTimestamp()
    if type(GetLocalTime) == "function" then
        local ok, y, m, d, hh, mm = pcall(GetLocalTime)
        if ok and type(y) == "number" and y >= 2000 then
            return string.format("%04d-%02d-%02d %02d:%02d", y, m or 1, d or 1, hh or 0, mm or 0)
        end
    end
    return "saved"
end

function ConfigMgr.DeleteKvpKey(key)
    if type(DeleteResourceKvp) == "function" then
        pcall(DeleteResourceKvp, key)
    else
        pcall(SetResourceKvp, key, "")
    end
end

function ConfigMgr.ReadIndex(forceReload)
    if ConfigMgr._cache and not forceReload then
        return ConfigMgr._cache
    end
    local out = {}
    local raw = GetResourceKvpString(ConfigMgr.INDEX_KEY)
    if raw and raw ~= "" then
        local ok, decoded = pcall(json.decode, raw)
        if ok and type(decoded) == "table" then
            local seenId = {}
            for _, entry in ipairs(decoded) do
                if type(entry) == "table" and type(entry.id) == "string" and entry.id ~= "" and not seenId[entry.id] then
                    local nm = ConfigMgr.SanitizeName(entry.name)
                    if nm then
                        seenId[entry.id] = true
                        out[#out + 1] = {
                            id = entry.id,
                            name = nm,
                            updatedAt = type(entry.updatedAt) == "string" and entry.updatedAt or "saved",
                        }
                    end
                end
            end
        end
    end
    table.sort(out, function(a, b) return string.lower(a.name) < string.lower(b.name) end)
    ConfigMgr._cache = out
    return out
end

function ConfigMgr.WriteIndex(list)
    table.sort(list, function(a, b) return string.lower(a.name) < string.lower(b.name) end)
    ConfigMgr._cache = list
    SetResourceKvp(ConfigMgr.INDEX_KEY, json.encode(list))
end

function ConfigMgr.FindById(id)
    if not id or id == "" then return nil, nil end
    local list = ConfigMgr.ReadIndex()
    for i, e in ipairs(list) do
        if e.id == id then return e, i end
    end
    return nil, nil
end

function ConfigMgr.FindByName(name, excludeId)
    if not name then return nil end
    local target = string.lower(name)
    for _, e in ipairs(ConfigMgr.ReadIndex()) do
        if e.id ~= excludeId and string.lower(e.name) == target then
            return e
        end
    end
    return nil
end

function ConfigMgr.NextDefaultName()
    local idx = 1
    while idx < 500 do
        local cand = "Config " .. tostring(idx)
        if not ConfigMgr.FindByName(cand) then
            return cand
        end
        idx = idx + 1
    end
    return "Config " .. tostring(math.random(500, 9999))
end

function ConfigMgr.NextCopyName(baseName)
    local root = ConfigMgr.SanitizeName(baseName) or "Config"
    local base = string.sub(root, 1, 18):match("^%s*(.-)%s*$") .. " Copy"
    base = ConfigMgr.SanitizeName(base) or "Config Copy"
    if not ConfigMgr.FindByName(base) then return base end
    for i = 2, 99 do
        local suffix = " " .. tostring(i)
        local cand = string.sub(base, 1, 24 - #suffix) .. suffix
        if not ConfigMgr.FindByName(cand) then return cand end
    end
    return ConfigMgr.NextDefaultName()
end

function ConfigMgr.CaptureSnapshot(cfgName)
    local stSnap = {}
    for _, k in ipairs(ConfigStateFields) do
        local val = State[k]
        if type(val) == "boolean" or type(val) == "number" then
            stSnap[k] = val
        end
    end
    local bindsSnap = {}
    for k, v in pairs(State.binds) do
        if type(v) == "number" then bindsSnap[k] = v end
    end
    local customSnap = {}
    for id, cb in pairs(State.customBinds) do
        if type(cb) == "table" and type(cb.code) == "number" then
            customSnap[id] = { id = id, label = cb.label, page = cb.page, itemKey = cb.itemKey, code = cb.code }
        end
    end
    return {
        version = 1,
        name = cfgName,
        updatedAt = ConfigMgr.NowTimestamp(),
        menu = {
            accentIndex = Menu.accentIndex,
            keybindIndex = Menu.keybindIndex,
            posX = Menu.posX,
            posY = Menu.posY,
            watermark = Menu.watermark == true,
            sounds = Menu.sounds == true,
        },
        state = stSnap,
        showKeybindsHud = (State.showKeybindsHud == true),
        binds = bindsSnap,
        customBinds = customSnap,
    }
end

function ConfigMgr.ApplySnapshotData(data)
    if type(data) ~= "table" then return end
    if type(data.menu) == "table" then
        local m = data.menu
        if type(m.accentIndex) == "number" and ThemePresets[math.floor(m.accentIndex)] then
            Menu.accentIndex = math.floor(m.accentIndex)
            local t = ThemePresets[Menu.accentIndex]
            Menu.accent = { r = t.r, g = t.g, b = t.b }
        end
        if type(m.keybindIndex) == "number" and Keybinds[math.floor(m.keybindIndex)] then
            Menu.keybindIndex = math.floor(m.keybindIndex)
        end
        if type(m.posX) == "number" then Menu.posX = ConfigMgr.ClampNum(m.posX, 0.01, 0.72) end
        if type(m.posY) == "number" then Menu.posY = ConfigMgr.ClampNum(m.posY, 0.02, 0.55) end
        if type(m.watermark) == "boolean" then Menu.watermark = m.watermark end
        if type(m.sounds) == "boolean" then Menu.sounds = m.sounds end
    end
    if type(data.state) == "table" then
        for _, k in ipairs(ConfigStateFields) do
            local val = data.state[k]
            if val ~= nil and type(val) == type(DefaultStateBaseline[k]) then
                State[k] = val
            end
        end
        State.fpsLodScale = ConfigMgr.ClampNum(State.fpsLodScale or 0.45, 0.25, 1.0)
        State.fpsDensityMult = ConfigMgr.ClampNum(State.fpsDensityMult or 0.15, 0.0, 1.0)
        State.weatherIndex = ConfigMgr.ClampNum(math.floor(State.weatherIndex or 1), 1, #WeatherList)
        State.freecamMode = ConfigMgr.ClampNum(math.floor(State.freecamMode or 1), 1, #FreecamModes)
        State.reviveMode = ConfigMgr.ClampNum(math.floor(State.reviveMode or 1), 1, #ReviveModes)
        State.damagerMode = ConfigMgr.ClampNum(math.floor(State.damagerMode or 1), 1, #DamagerModes)
        State.damagerBone = ConfigMgr.ClampNum(math.floor(State.damagerBone or 1), 1, #DamagerBones)
    end
    if type(data.showKeybindsHud) == "boolean" then
        State.showKeybindsHud = data.showKeybindsHud
    end
    if type(data.binds) == "table" then
        for k, _ in pairs(State.binds) do
            local v = data.binds[k]
            State.binds[k] = (type(v) == "number") and v or -1
        end
    end
    if type(data.customBinds) == "table" then
        State.customBinds = {}
        for id, cb in pairs(data.customBinds) do
            if type(cb) == "table" and type(cb.code) == "number" and type(cb.label) == "string" and type(cb.page) == "string" then
                State.customBinds[id] = { id = id, label = cb.label, page = cb.page, itemKey = cb.itemKey, code = cb.code }
            end
        end
    end
    Runtime.configsLoadedHooksPending = true
    RebuildActiveBindCache()
end

function ConfigMgr.SaveSlot(id, cfgName)
    local snap = ConfigMgr.CaptureSnapshot(cfgName)
    SetResourceKvp(ConfigMgr.DATA_PREFIX .. id, json.encode(snap))
    local list = ConfigMgr.ReadIndex()
    local existing = nil
    for _, e in ipairs(list) do
        if e.id == id then existing = e break end
    end
    if existing then
        existing.name = cfgName
        existing.updatedAt = snap.updatedAt
    else
        existing = { id = id, name = cfgName, updatedAt = snap.updatedAt }
        list[#list + 1] = existing
    end
    ConfigMgr.WriteIndex(list)
    return existing
end

function ConfigMgr.Create(rawName)
    local name = ConfigMgr.SanitizeName(rawName)
    if not name then
        Notify("Config name cannot be empty.")
        return nil
    end
    if ConfigMgr.FindByName(name) then
        Notify("Config '" .. name .. "' already exists.")
        return nil
    end
    local id
    repeat
        id = "cfg_" .. tostring(GetGameTimer()) .. "_" .. tostring(math.random(1000, 9999))
    until not ConfigMgr.FindById(id)
    local entry = ConfigMgr.SaveSlot(id, name)
    State.activeConfigId = entry.id
    State.activeConfigName = entry.name
    SetResourceKvp(ConfigMgr.ACTIVE_KEY, entry.id)
    SaveConfig(true)
    Notify("Created & saved config: " .. entry.name)
    return entry
end

function ConfigMgr.Load(id, silent)
    local entry = ConfigMgr.FindById(id)
    if not entry then
        if not silent then Notify("Config not found in index.") end
        return false
    end
    local raw = GetResourceKvpString(ConfigMgr.DATA_PREFIX .. id)
    if not raw or raw == "" then
        if not silent then Notify("Config data missing for: " .. entry.name) end
        return false
    end
    local ok, decoded = pcall(json.decode, raw)
    if not ok or type(decoded) ~= "table" then
        if not silent then Notify("Failed to parse config: " .. entry.name) end
        return false
    end
    ConfigMgr.ApplySnapshotData(decoded)
    State.activeConfigId = entry.id
    State.activeConfigName = entry.name
    SetResourceKvp(ConfigMgr.ACTIVE_KEY, entry.id)
    if ApplyLoadedConfigEffects then
        Runtime.configsLoadedHooksPending = false
        pcall(ApplyLoadedConfigEffects)
    end
    if not silent then
        SaveConfig(true)
        Notify("Loaded config: " .. entry.name)
    end
    return true
end

function ConfigMgr.Overwrite(id)
    local entry = ConfigMgr.FindById(id)
    if not entry then
        Notify("Config not found.")
        return false
    end
    ConfigMgr.SaveSlot(id, entry.name)
    State.activeConfigId = entry.id
    State.activeConfigName = entry.name
    SetResourceKvp(ConfigMgr.ACTIVE_KEY, entry.id)
    SaveConfig(true)
    Notify("Saved current settings -> " .. entry.name)
    return true
end

function ConfigMgr.Rename(id, rawNewName)
    local entry = ConfigMgr.FindById(id)
    if not entry then
        Notify("Config not found.")
        return nil
    end
    local newName = ConfigMgr.SanitizeName(rawNewName)
    if not newName then
        Notify("Config name cannot be empty.")
        return nil
    end
    if ConfigMgr.FindByName(newName, id) then
        Notify("Config '" .. newName .. "' already exists.")
        return nil
    end
    local raw = GetResourceKvpString(ConfigMgr.DATA_PREFIX .. id)
    if raw and raw ~= "" then
        local ok, decoded = pcall(json.decode, raw)
        if ok and type(decoded) == "table" then
            decoded.name = newName
            decoded.updatedAt = ConfigMgr.NowTimestamp()
            SetResourceKvp(ConfigMgr.DATA_PREFIX .. id, json.encode(decoded))
            entry.updatedAt = decoded.updatedAt
        end
    end
    entry.name = newName
    ConfigMgr.WriteIndex(ConfigMgr.ReadIndex())
    if State.activeConfigId == id then State.activeConfigName = newName end
    if State.autoLoadConfigId == id then State.autoLoadConfigName = newName end
    Notify("Renamed config -> " .. newName)
    return newName
end

function ConfigMgr.Duplicate(id, rawCopyName)
    local srcEntry = ConfigMgr.FindById(id)
    if not srcEntry then
        Notify("Source config not found.")
        return nil
    end
    local copyName = ConfigMgr.SanitizeName(rawCopyName)
    if not copyName then
        Notify("Config name cannot be empty.")
        return nil
    end
    if ConfigMgr.FindByName(copyName) then
        Notify("Config '" .. copyName .. "' already exists.")
        return nil
    end
    local raw = GetResourceKvpString(ConfigMgr.DATA_PREFIX .. id)
    if not raw or raw == "" then
        Notify("Source config data is empty.")
        return nil
    end
    local ok, decoded = pcall(json.decode, raw)
    if not ok or type(decoded) ~= "table" then
        Notify("Could not read source config.")
        return nil
    end
    local newId
    repeat
        newId = "cfg_" .. tostring(GetGameTimer()) .. "_" .. tostring(math.random(1000, 9999))
    until not ConfigMgr.FindById(newId)
    decoded.name = copyName
    decoded.updatedAt = ConfigMgr.NowTimestamp()
    SetResourceKvp(ConfigMgr.DATA_PREFIX .. newId, json.encode(decoded))
    local list = ConfigMgr.ReadIndex()
    local newEntry = { id = newId, name = copyName, updatedAt = decoded.updatedAt }
    list[#list + 1] = newEntry
    ConfigMgr.WriteIndex(list)
    Notify("Duplicated '" .. srcEntry.name .. "' -> " .. copyName)
    return newEntry
end

function ConfigMgr.SetAutoLoad(idOrNil)
    if idOrNil and idOrNil ~= "" then
        local entry = ConfigMgr.FindById(idOrNil)
        if not entry then
            Notify("Config not found.")
            return false
        end
        State.autoLoadConfigId = entry.id
        State.autoLoadConfigName = entry.name
        SetResourceKvp(ConfigMgr.AUTOLOAD_KEY, entry.id)
        Notify("Auto-Load ON: " .. entry.name)
    else
        State.autoLoadConfigId = nil
        State.autoLoadConfigName = nil
        SetResourceKvp(ConfigMgr.AUTOLOAD_KEY, "")
        Notify("Auto-Load disabled.")
    end
    return true
end

function ConfigMgr.Delete(id)
    local list = ConfigMgr.ReadIndex()
    local removedName = nil
    for i, e in ipairs(list) do
        if e.id == id then
            removedName = e.name
            table.remove(list, i)
            break
        end
    end
    if not removedName then return false end
    ConfigMgr.WriteIndex(list)
    ConfigMgr.DeleteKvpKey(ConfigMgr.DATA_PREFIX .. id)
    if State.activeConfigId == id then
        State.activeConfigId = nil
        State.activeConfigName = nil
        SetResourceKvp(ConfigMgr.ACTIVE_KEY, "")
    end
    if State.autoLoadConfigId == id then
        State.autoLoadConfigId = nil
        State.autoLoadConfigName = nil
        SetResourceKvp(ConfigMgr.AUTOLOAD_KEY, "")
    end
    if Runtime.selectedConfigId == id then
        Runtime.selectedConfigId = nil
    end
    Notify("Deleted config: " .. removedName)
    return true
end

function ConfigMgr.ResetAll()
    Menu.accentIndex = 1
    Menu.accent = { r = 245, g = 185, b = 45 }
    Menu.keybindIndex = 1
    Menu.posX = 0.022
    Menu.posY = 0.06
    Menu.watermark = true
    Menu.sounds = true
    State.noclip = false
    State.freecam = false
    State.flyMode = false
    State.blackholeActive = false
    for _, k in ipairs(ConfigStateFields) do
        State[k] = DefaultStateBaseline[k]
    end
    State.showKeybindsHud = false
    for k, _ in pairs(State.binds) do State.binds[k] = -1 end
    State.binds.damagerFire = 38
    State.customBinds = {}
    State.activeConfigId = nil
    State.activeConfigName = nil
    SetResourceKvp(ConfigMgr.ACTIVE_KEY, "")
    if ResetFpsSettings then pcall(ResetFpsSettings) end
    if ApplyLoadedConfigEffects then
        Runtime.configsLoadedHooksPending = false
        pcall(ApplyLoadedConfigEffects)
    end
    SaveConfig(true)
    RebuildActiveBindCache()
    Notify("Reset all features & defaults.")
end

SaveConfig = function(silent)
    SetResourceKvpInt("asci_accent_idx", Menu.accentIndex)
    SetResourceKvpInt("asci_keybind_idx", Menu.keybindIndex)
    SetResourceKvpFloat("asci_pos_x", Menu.posX)
    SetResourceKvpFloat("asci_pos_y", Menu.posY)
    SetResourceKvpInt("asci_watermark", Menu.watermark and 1 or 0)
    SetResourceKvpInt("asci_sounds", Menu.sounds and 1 or 0)
    SetResourceKvpInt("asci_show_binds_hud", State.showKeybindsHud and 1 or 0)
    SetResourceKvp("asci_feature_binds", json.encode(State.binds))
    SetResourceKvp("asci_custom_binds", json.encode(State.customBinds))
    SetResourceKvp("asci_fps_cfg", json.encode({
        fpsBoostLod = State.fpsBoostLod == true,
        fpsLodScale = State.fpsLodScale or 0.45,
        fpsNoShadows = State.fpsNoShadows == true,
        fpsNoDecals = State.fpsNoDecals == true,
        fpsReduceTraffic = State.fpsReduceTraffic == true,
        fpsDensityMult = State.fpsDensityMult or 0.15,
        fpsNoWeatherFx = State.fpsNoWeatherFx == true,
        fpsAutoClearFx = State.fpsAutoClearFx == true,
    }))
    if not silent then
        Notify("Global quick config & binds saved.")
    end
    RebuildActiveBindCache()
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
    if px and px > 0.0 then Menu.posX = ConfigMgr.ClampNum(px, 0.01, 0.72) end
    local py = GetResourceKvpFloat("asci_pos_y")
    if py and py > 0.0 then Menu.posY = ConfigMgr.ClampNum(py, 0.02, 0.55) end
    local wm = GetResourceKvpInt("asci_watermark")
    if wm == 0 or wm == 1 then Menu.watermark = (wm == 1) end
    local snd = GetResourceKvpInt("asci_sounds")
    if snd == 0 or snd == 1 then Menu.sounds = (snd == 1) end
    local bhud = GetResourceKvpInt("asci_show_binds_hud")
    if bhud == 0 or bhud == 1 then State.showKeybindsHud = (bhud == 1) end
    local rawBinds = GetResourceKvpString("asci_feature_binds")
    if rawBinds and rawBinds ~= "" then
        local ok, decoded = pcall(json.decode, rawBinds)
        if ok and type(decoded) == "table" then
            for k, v in pairs(decoded) do
                if State.binds[k] ~= nil and type(v) == "number" then
                    State.binds[k] = v
                end
            end
        end
    end
    local rawCustom = GetResourceKvpString("asci_custom_binds")
    if rawCustom and rawCustom ~= "" then
        local ok, decoded = pcall(json.decode, rawCustom)
        if ok and type(decoded) == "table" then
            for id, cb in pairs(decoded) do
                if type(cb) == "table" and type(cb.code) == "number" and type(cb.label) == "string" and type(cb.page) == "string" then
                    State.customBinds[id] = { id = id, label = cb.label, page = cb.page, itemKey = cb.itemKey, code = cb.code }
                end
            end
        end
    end
    local rawFps = GetResourceKvpString("asci_fps_cfg")
    if rawFps and rawFps ~= "" then
        local ok, decoded = pcall(json.decode, rawFps)
        if ok and type(decoded) == "table" then
            if type(decoded.fpsBoostLod) == "boolean" then State.fpsBoostLod = decoded.fpsBoostLod end
            if type(decoded.fpsLodScale) == "number" then
                State.fpsLodScale = ConfigMgr.ClampNum(decoded.fpsLodScale, 0.25, 1.0)
            end
            if type(decoded.fpsNoShadows) == "boolean" then State.fpsNoShadows = decoded.fpsNoShadows end
            if type(decoded.fpsNoDecals) == "boolean" then State.fpsNoDecals = decoded.fpsNoDecals end
            if type(decoded.fpsReduceTraffic) == "boolean" then State.fpsReduceTraffic = decoded.fpsReduceTraffic end
            if type(decoded.fpsDensityMult) == "number" then
                State.fpsDensityMult = ConfigMgr.ClampNum(decoded.fpsDensityMult, 0.0, 1.0)
            end
            if type(decoded.fpsNoWeatherFx) == "boolean" then State.fpsNoWeatherFx = decoded.fpsNoWeatherFx end
            if type(decoded.fpsAutoClearFx) == "boolean" then State.fpsAutoClearFx = decoded.fpsAutoClearFx end
        end
    end

    ConfigMgr.ReadIndex(true)
    local autoId = GetResourceKvpString(ConfigMgr.AUTOLOAD_KEY)
    if autoId and autoId ~= "" then
        local autoEntry = ConfigMgr.FindById(autoId)
        if autoEntry then
            State.autoLoadConfigId = autoEntry.id
            State.autoLoadConfigName = autoEntry.name
            ConfigMgr.Load(autoEntry.id, true)
        else
            SetResourceKvp(ConfigMgr.AUTOLOAD_KEY, "")
        end
    end
    RebuildActiveBindCache()
end

pcall(LoadConfig)

--==============================================================================
-- Navigation & Page Definitions
--==============================================================================

local GetItemsForPage
local SendMenuState
local SendHudState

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

local function RunSyncedVehicleStrike(tPed, camFwd, isLaunch)
    if not tPed or tPed == 0 or not DoesEntityExist(tPed) or Runtime.fcBusy then return end
    Runtime.fcBusy = true
    CreateThread(function()
        pcall(function()
            local me = PlayerPedId()
            local origPos = GetEntityCoords(me)
            local origVeh = IsPedInAnyVehicle(me, false) and GetVehiclePedIsIn(me, false) or 0
            local tVeh = IsPedInAnyVehicle(tPed, false) and GetVehiclePedIsIn(tPed, false) or 0
            local tc0 = GetEntityCoords(tPed)
            local searchRange = math.max(State.freecamRange or 150.0, 280.0)
            local candidates = FindNearbyVehiclesSorted(tc0, searchRange, 10, origVeh)
            if #candidates == 0 then
                candidates = FindNearbyVehiclesSorted(origPos, searchRange, 10, origVeh)
            end
            local v = nil
            for _, cand in ipairs(candidates) do
                if cand ~= tVeh and DoesEntityExist(cand) and IsVehicleSeatFree(cand, -1) then
                    v = cand
                    break
                end
            end
            if not v or not DoesEntityExist(v) then
                Notify("No free vehicle found nearby.")
                return
            end

            -- Hold driver seat briefly so slow OneSync servers (e.g. Grand RP) transfer ownership cleanly
            FreezeEntityPosition(me, false)
            SetPedIntoVehicle(me, v, -1)
            Wait(85)
            pcall(SetEntityAsMissionEntity, v, true, true)
            if type(VehToNet) == "function" then
                local ok, n = pcall(VehToNet, v)
                if ok and n and n ~= 0 then
                    pcall(SetNetworkIdExistsOnAllMachines, n, true)
                    pcall(SetNetworkIdCanMigrate, n, true)
                end
            end
            local ctrlDl = GetGameTimer() + 120
            NetworkRequestControlOfEntity(v)
            while Running and not NetworkHasControlOfEntity(v) and GetGameTimer() < ctrlDl do
                NetworkRequestControlOfEntity(v)
                Wait(0)
            end
            ClearPedTasksImmediately(me)
            if origVeh ~= 0 and origVeh ~= v and DoesEntityExist(origVeh) then
                SetPedIntoVehicle(me, origVeh, -1)
            else
                SetEntityCoordsNoOffset(me, origPos.x, origPos.y, origPos.z, false, false, false)
                SetEntityVelocity(me, 0.0, 0.0, 0.0)
                if State.freecam or State.noclip then FreezeEntityPosition(me, true) end
            end
            SyncGrandPositionAc()

            if not Running or not DoesEntityExist(v) or not DoesEntityExist(tPed) then return end
            local _, maxDim = GetModelDimensions(GetEntityModel(v))
            local roofH = (maxDim and maxDim.z and maxDim.z > 0.2) and maxDim.z or 0.78
            local footDrop = 0.95
            if tVeh ~= 0 and DoesEntityExist(tVeh) then
                local tMin = GetModelDimensions(GetEntityModel(tVeh))
                footDrop = math.abs((tMin and tMin.z) or 0.75) + 0.15
            end

            if isLaunch then
                -- Player Launch ("von unten"): start safely below target (above GTA map void), surge up through feet
                local tHead = GetEntityHeading(tPed)
                local startZ = math.max(tc0.z - 28.0, -45.0)
                if State.freecamStealthVeh then pcall(SetEntityAlpha, v, 0, false) end
                PrepVehiclePhysics(v)
                pcall(SetEntityCollision, v, false, true)
                pcall(SetEntityRotation, v, 0.0, 0.0, tHead, 2, true)
                SetEntityCoordsNoOffset(v, tc0.x, tc0.y, startZ, false, false, false)
                SetEntityVelocity(v, 0.0, 0.0, 90.0)
                Wait(110)

                local upSpd = 98.0
                local flightDl = GetGameTimer() + 1400
                while Running and DoesEntityExist(v) and DoesEntityExist(tPed) and GetGameTimer() < flightDl do
                    NetworkRequestControlOfEntity(v)
                    local dt = Clamp(GetFrameTime(), 0.004, 0.06)
                    local curT, curVel = GetEntityCoords(tPed), GetEntityVelocity(tPed)
                    local vc = GetEntityCoords(v)
                    local targetZ = (curT.z - footDrop) - roofH
                    if vc.z >= (targetZ - 3.5) then break end
                    pcall(SetEntityCollision, v, false, true)
                    pcall(SetEntityRotation, v, 0.0, 0.0, GetEntityHeading(tPed), 2, true)
                    SetEntityCoordsNoOffset(v, curT.x + curVel.x * 0.14, curT.y + curVel.y * 0.14, vc.z + (upSpd * dt), false, false, false)
                    ActivatePhysics(v)
                    SetEntityVelocity(v, 0.0, 0.0, upSpd)
                    Wait(0)
                end

                if Running and DoesEntityExist(v) and DoesEntityExist(tPed) then
                    PrepVehiclePhysics(v)
                    pcall(SetEntityCollision, v, true, true)
                    local curT = GetEntityCoords(tPed)
                    tHead = GetEntityHeading(tPed)
                    pcall(SetEntityRotation, v, 0.0, 0.0, tHead, 2, true)
                    SetEntityCoordsNoOffset(v, curT.x, curT.y, (curT.z - footDrop) - roofH, true, true, true)
                    SetEntityVelocity(v, 0.0, 0.0, 40.0)
                    Wait(0)
                    for f = 1, 16 do
                        if not Running or not DoesEntityExist(v) then break end
                        NetworkRequestControlOfEntity(v)
                        if DoesEntityExist(tPed) and f <= 4 then
                            local ct2 = GetEntityCoords(tPed)
                            local cv2 = GetEntityCoords(v)
                            SetEntityCoordsNoOffset(v, ct2.x, ct2.y, cv2.z, true, true, true)
                        end
                        pcall(SetEntityRotation, v, 0.0, 0.0, tHead, 2, true)
                        SetEntityVelocity(v, 0.0, 0.0, 105.0)
                        pcall(ApplyForceToEntity, v, 1, 0.0, 0.0, 65.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
                        Wait(0)
                    end
                    pcall(SetEntityAngularVelocity, v, math.random() * 4.0 - 2.0, math.random() * 4.0 - 2.0, math.random() * 6.0 - 3.0)
                end
            else
                -- Ram Player: spawn 100m away horizontally in open air, let server sync, then fly into player
                local rawDir = camFwd
                if not rawDir then
                    local toT = tc0 - origPos
                    rawDir = (#toT > 1.0) and toT or RotationToDirection(GetGameplayCamRot(2))
                end
                local hd = vector3(rawDir.x, rawDir.y, 0.0)
                local hl = #hd
                hd = (hl > 0.01) and (hd / hl) or vector3(0.0, 1.0, 0.0)

                local startPos = vector3(tc0.x - hd.x * 100.0, tc0.y - hd.y * 100.0, tc0.z + 6.0)
                RequestCollisionAtCoord(startPos.x, startPos.y, startPos.z)
                if State.freecamStealthVeh then pcall(SetEntityAlpha, v, 0, false) end
                PrepVehiclePhysics(v)
                pcall(SetEntityCollision, v, false, true)
                SetEntityCoordsNoOffset(v, startPos.x, startPos.y, startPos.z, false, false, false)
                SetEntityHeading(v, math.deg(math.atan(-hd.x, hd.y)))
                SetEntityVelocity(v, hd.x * 95.0, hd.y * 95.0, 0.0)
                Wait(140)

                local cruiseSpd = 98.0
                local flightDl = GetGameTimer() + 1850
                while Running and DoesEntityExist(v) and DoesEntityExist(tPed) and GetGameTimer() < flightDl do
                    NetworkRequestControlOfEntity(v)
                    local dt = Clamp(GetFrameTime(), 0.004, 0.06)
                    local curT, curVel = GetEntityCoords(tPed), GetEntityVelocity(tPed)
                    local vc = GetEntityCoords(v)
                    local aimPt = vector3(curT.x + curVel.x * 0.14, curT.y + curVel.y * 0.14, curT.z - 0.3)
                    local dir = aimPt - vc
                    local curD = #dir
                    if curD <= 12.0 then break end
                    local u = dir / curD
                    local nxt = vc + u * math.min(curD, cruiseSpd * dt)
                    pcall(SetEntityCollision, v, false, true)
                    SetEntityCoordsNoOffset(v, nxt.x, nxt.y, nxt.z, false, false, false)
                    SetEntityHeading(v, math.deg(math.atan(-u.x, u.y)))
                    ActivatePhysics(v)
                    SetEntityVelocity(v, u.x * cruiseSpd, u.y * cruiseSpd, u.z * cruiseSpd)
                    Wait(0)
                end

                if Running and DoesEntityExist(v) and DoesEntityExist(tPed) then
                    PrepVehiclePhysics(v)
                    pcall(SetEntityCollision, v, true, true)
                    for _ = 1, 18 do
                        if not Running or not DoesEntityExist(v) or not DoesEntityExist(tPed) then break end
                        NetworkRequestControlOfEntity(v)
                        local curT, curVel = GetEntityCoords(tPed), GetEntityVelocity(tPed)
                        local dir = (curT + curVel * 0.12 - vector3(0.0, 0.0, 0.3)) - GetEntityCoords(v)
                        local dl2 = #dir
                        local u = (dl2 > 0.01) and (dir / dl2) or hd
                        SetEntityHeading(v, math.deg(math.atan(-u.x, u.y)))
                        ActivatePhysics(v)
                        SetEntityVelocity(v, u.x * 115.0, u.y * 115.0, math.max(u.z * 115.0, 22.0))
                        pcall(ApplyForceToEntity, v, 1, u.x * 75.0, u.y * 75.0, 28.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
                        Wait(0)
                    end
                end
            end

            if DoesEntityExist(v) then
                pcall(SetEntityCollision, v, true, true)
                if State.freecamStealthVeh then
                    CreateThread(function()
                        Wait(1100)
                        if DoesEntityExist(v) then pcall(ResetEntityAlpha, v) end
                    end)
                end
            end
        end)
        Runtime.fcBusy = false
    end)
end

local function RamTargetWithCar(tPed, camFwd)
    RunSyncedVehicleStrike(tPed, camFwd, false)
end

local function CarRainAt(pos)
    if Runtime.fcBusy then return end
    Runtime.fcBusy = true
    CreateThread(function()
        local me = PlayerPedId()
        local myVeh = IsPedInAnyVehicle(me, false) and GetVehiclePedIsIn(me, false) or 0
        local list = FindNearbyVehiclesSorted(pos, State.freecamRange or 150.0, 6, myVeh)
        if #list == 0 then list = FindNearbyVehiclesSorted(GetEntityCoords(me), State.freecamRange or 150.0, 6, myVeh) end
        if #list > 0 then
            local claimed = ClaimVehiclesBatch1ms(list, State.freecamStealthVeh, true)
            for i, v in ipairs(claimed) do
                if DoesEntityExist(v) then
                    local ox = ((i - 1) - (#claimed - 1) * 0.5) * 2.1
                    local oy = (i % 2 == 0) and 1.6 or -1.6
                    SetEntityCoordsNoOffset(v, pos.x + ox, pos.y + oy, pos.z + 24.0 + i * 2.5, false, false, false)
                    SetEntityHeading(v, math.random(0, 359) * 1.0)
                    PrepVehiclePhysics(v)
                    SetEntityVelocity(v, 0.0, 0.0, -28.0)
                end
            end
            Wait(400)
            for _, v in ipairs(claimed) do
                if DoesEntityExist(v) and State.freecamStealthVeh then pcall(ResetEntityAlpha, v) end
            end
        else
            Notify("No free vehicles nearby.")
        end
        Runtime.fcBusy = false
    end)
end

local function FindClosestVehNear(pt, maxD, ignoreVeh)
    if not pt then return nil end
    local bestV, bestD = nil, maxD or 6.0
    for _, v in ipairs(GetVehiclesPool()) do
        if v ~= ignoreVeh and DoesEntityExist(v) then
            local d = #(GetEntityCoords(v) - pt)
            if d < bestD then
                bestD = d
                bestV = v
            end
        end
    end
    return bestV
end

local function ClaimVehAnyOccupancy(v)
    if not v or v == 0 or not DoesEntityExist(v) then return false end
    pcall(SetEntityAsMissionEntity, v, true, true)
    if IsVehicleSeatFree(v, -1) then
        return ClaimVehicleFast(v, false, true)
    end
    if type(VehToNet) == "function" then
        local ok, n = pcall(VehToNet, v)
        if ok and n and n ~= 0 then
            pcall(SetNetworkIdExistsOnAllMachines, n, true)
            pcall(SetNetworkIdCanMigrate, n, true)
        end
    end
    local dl = GetGameTimer() + 140
    NetworkRequestControlOfEntity(v)
    while Running and not NetworkHasControlOfEntity(v) and GetGameTimer() < dl do
        NetworkRequestControlOfEntity(v)
        Wait(0)
    end
    return NetworkHasControlOfEntity(v)
end

local function EjectOccupantsWithTaser(veh)
    if not veh or veh == 0 or not DoesEntityExist(veh) then return false end
    local me = PlayerPedId()
    local myId = PlayerId()
    local occs = {}
    for s = -1, 6 do
        local occ = GetPedInVehicleSeat(veh, s)
        if occ and occ ~= 0 and occ ~= me and DoesEntityExist(occ) then
            occs[#occs + 1] = occ
        end
    end
    if #occs == 0 then return true end

    local stunHash = 0x3656C8C1
    if type(HasWeaponAssetLoaded) == "function" and type(RequestWeaponAsset) == "function" and not HasWeaponAssetLoaded(stunHash) then
        RequestWeaponAsset(stunHash, 31, 0)
        local dl = GetGameTimer() + 250
        while Running and not HasWeaponAssetLoaded(stunHash) and GetGameTimer() < dl do Wait(0) end
    end

    pcall(SetVehicleDoorsLocked, veh, 1)
    if type(SetVehicleDoorsLockedForAllPlayers) == "function" then pcall(SetVehicleDoorsLockedForAllPlayers, veh, false) end
    if type(SetVehicleDoorsLockedForPlayer) == "function" then pcall(SetVehicleDoorsLockedForPlayer, veh, myId, false) end

    -- Spawn strictly 1 Damager-style WEAPON_STUNGUN ray (damage=1) per occupant skull to stun them out
    for _, occ in ipairs(occs) do
        if Running and DoesEntityExist(veh) and DoesEntityExist(occ) and IsPedInVehicle(occ, veh, false) then
            FireDamagerAtPed(occ, nil, me, 1, true)
            if NetworkHasControlOfEntity(occ) and type(TaskLeaveVehicle) == "function" then
                pcall(TaskLeaveVehicle, occ, veh, 4160)
            end
        end
    end

    local waitDl = GetGameTimer() + 360
    while Running and DoesEntityExist(veh) and GetGameTimer() < waitDl do
        local stillIn = false
        for _, occ in ipairs(occs) do
            if DoesEntityExist(occ) and IsPedInVehicle(occ, veh, false) then
                stillIn = true
                break
            end
        end
        if not stillIn then break end
        Wait(20)
    end
    return true
end

local function ApplyShadowBoost(disable)
    if disable then
        pcall(RopeDrawShadowEnabled, false)
        pcall(CascadeShadowsClearShadowSampleType)
        pcall(CascadeShadowsSetAircraftMode, false)
        pcall(CascadeShadowsEnableEntityTracker, false)
        pcall(CascadeShadowsSetDynamicDepthMode, false)
        pcall(CascadeShadowsSetEntityTrackerScale, 0.0)
        pcall(CascadeShadowsSetDynamicDepthValue, 0.0)
        Runtime.fpsShadowsOff = true
    elseif Runtime.fpsShadowsOff then
        pcall(RopeDrawShadowEnabled, true)
        pcall(CascadeShadowsInitSession)
        pcall(CascadeShadowsEnableEntityTracker, true)
        pcall(CascadeShadowsSetDynamicDepthMode, true)
        Runtime.fpsShadowsOff = false
    end
end

ResetFpsSettings = function()
    State.fpsBoostLod = false
    State.fpsLodScale = 0.45
    State.fpsNoShadows = false
    State.fpsNoDecals = false
    State.fpsReduceTraffic = false
    State.fpsDensityMult = 0.15
    State.fpsNoWeatherFx = false
    State.fpsAutoClearFx = false
    ApplyShadowBoost(false)
    pcall(SetRainLevel, -1.0)
end

ApplyLoadedConfigEffects = function()
    local ped = PlayerPedId()
    local pid = PlayerId()
    if ped and ped ~= 0 and DoesEntityExist(ped) then
        pcall(SetPedMaxHealth, ped, math.floor(State.maxHealthVal or 200))
        pcall(SetEntityVisible, ped, not State.invisible, false)
        pcall(SetPedConfigFlag, ped, 223, State.tinyPed == true)
        pcall(SetPedCanRagdoll, ped, not (State.noRagdoll or State.antiRagdoll))
        pcall(SetRunSprintMultiplierForPlayer, pid, State.fastRun and (State.runMultiplier or 1.49) or 1.0)
        pcall(SetSwimMultiplierForPlayer, pid, State.fastSwim and 1.49 or 1.0)
        if IsPedInAnyVehicle(ped, false) then
            local veh = GetVehiclePedIsIn(ped, false)
            if veh and veh ~= 0 and DoesEntityExist(veh) and GetPedInVehicleSeat(veh, -1) == ped then
                pcall(SetVehicleReduceGrip, veh, State.driftMode == true)
                pcall(SetVehicleGravity, veh, not State.noGravityVeh)
                pcall(SetEntityVisible, veh, not State.invisibleVeh, false)
                pcall(SetVehicleWindowTint, veh, math.floor(State.windowTintIndex or 1))
            end
        end
    end
    pcall(SetNightvision, State.nightVision == true)
    pcall(SetSeethrough, State.thermalVision == true)
    if State.clearVision then pcall(ClearTimecycleModifier) end
    pcall(SetBigmapActive, State.largeMinimap == true, false)
    pcall(SetArtificialLightsState, State.blackout == true)
    pcall(SetArtificialLightsStateAffectsVehicles, not State.blackout)
    if State.lockTime then
        pcall(NetworkOverrideClockTime, math.floor(State.timeHour or 12), 0, 0)
    end
    local wName = WeatherList[State.weatherIndex]
    if wName then
        pcall(SetWeatherTypeNowPersist, wName)
        pcall(SetWeatherTypePersist, wName)
        pcall(SetWeatherTypeNow, wName)
    end
    ApplyShadowBoost(State.fpsNoShadows == true)
    if not State.fpsNoWeatherFx then pcall(SetRainLevel, -1.0) end
    ApplyGrandBypass(State.grandAcBypass == true)
end

local function TickPerformance(ped, nowMs)
    if not (State.fpsBoostLod or State.fpsNoDecals or State.fpsReduceTraffic or State.fpsNoWeatherFx or State.fpsNoShadows or State.fpsAutoClearFx or Runtime.fpsShadowsOff) then
        return
    end
    if State.fpsBoostLod then
        pcall(OverrideLodscaleThisFrame, State.fpsLodScale or 0.45)
    end
    if State.fpsNoDecals then
        pcall(SetDisableDecalRenderingThisFrame)
    end
    if State.fpsReduceTraffic then
        local dm = State.fpsDensityMult or 0.15
        pcall(SetPedDensityMultiplierThisFrame, dm)
        pcall(SetScenarioPedDensityMultiplierThisFrame, dm, dm)
        pcall(SetVehicleDensityMultiplierThisFrame, dm)
        pcall(SetParkedVehicleDensityMultiplierThisFrame, dm)
        pcall(SetRandomVehicleDensityMultiplierThisFrame, dm)
    end
    if State.fpsNoWeatherFx then
        pcall(SetRainLevel, 0.0)
        pcall(SetWind, 0.0)
        pcall(SetWindSpeed, 0.0)
    end

    local now = nowMs or GetGameTimer()
    if (now - (Runtime.fpsLastShadowMs or 0)) >= 1500 then
        Runtime.fpsLastShadowMs = now
        if State.fpsNoShadows then
            ApplyShadowBoost(true)
        elseif Runtime.fpsShadowsOff then
            ApplyShadowBoost(false)
        end
    end
    if State.fpsAutoClearFx and (now - (Runtime.fpsLastClearMs or 0)) >= 3000 then
        Runtime.fpsLastClearMs = now
        local c = GetEntityCoords(ped)
        pcall(ClearAllBrokenGlass)
        pcall(RemoveParticleFxInRange, c.x, c.y, c.z, 60.0)
    end
end

local function LaunchTargetWithCar(tPed, camFwd)
    if not tPed or tPed == 0 or not DoesEntityExist(tPed) or Runtime.fcBusy then return end
    Runtime.fcBusy = true
    CreateThread(function()
        local me = PlayerPedId()
        local origPos = GetEntityCoords(me)
        local origHead = GetEntityHeading(me)
        local origVeh = IsPedInAnyVehicle(me, false) and GetVehiclePedIsIn(me, false) or 0
        local v = nil
        local ok, err = pcall(function()
            -- Eject target out of vehicle via 1-shot Taser first if seated
            if IsPedInAnyVehicle(tPed, false) then
                local tv = GetVehiclePedIsIn(tPed, false)
                if tv and tv ~= 0 and DoesEntityExist(tv) then
                    EjectOccupantsWithTaser(tv)
                    local ejDl = GetGameTimer() + 400
                    while Running and DoesEntityExist(tPed) and IsPedInAnyVehicle(tPed, false) and GetGameTimer() < ejDl do
                        Wait(20)
                    end
                end
            end
            if not Running or not DoesEntityExist(tPed) then return end

            local tVehNow = IsPedInAnyVehicle(tPed, false) and GetVehiclePedIsIn(tPed, false) or 0
            local tc0 = GetEntityCoords(tPed)
            local searchRange = math.max(State.freecamRange or 150.0, 280.0)
            local cands = FindNearbyVehiclesSorted(tc0, searchRange, 8, origVeh)
            if #cands == 0 then cands = FindNearbyVehiclesSorted(origPos, searchRange, 8, origVeh) end
            for _, cand in ipairs(cands) do
                if cand ~= tVehNow and DoesEntityExist(cand) and IsVehicleSeatFree(cand, -1) then
                    v = cand
                    break
                end
            end
            if not v or not DoesEntityExist(v) then
                Notify("No free vehicle found nearby.")
                return
            end

            pcall(SetVehicleDoorsLocked, v, 1)
            if type(SetVehicleDoorsLockedForAllPlayers) == "function" then pcall(SetVehicleDoorsLockedForAllPlayers, v, false) end
            if type(SetVehicleDoorsLockedForPlayer) == "function" then pcall(SetVehicleDoorsLockedForPlayer, v, PlayerId(), false) end

            FreezeEntityPosition(me, false)
            SetPedIntoVehicle(me, v, -1)
            local sitDl = GetGameTimer() + 280
            while Running and DoesEntityExist(v) and GetGameTimer() < sitDl do
                NetworkRequestControlOfEntity(v)
                if GetPedInVehicleSeat(v, -1) == me and NetworkHasControlOfEntity(v) then break end
                Wait(10)
            end
            Wait(80)
            pcall(SetEntityAsMissionEntity, v, true, true)
            if type(VehToNet) == "function" then
                local okN, nid = pcall(VehToNet, v)
                if okN and nid and nid ~= 0 then
                    pcall(SetNetworkIdExistsOnAllMachines, nid, true)
                    pcall(SetNetworkIdCanMigrate, nid, true)
                end
            end
            ClearPedTasksImmediately(me)
            if origVeh ~= 0 and origVeh ~= v and DoesEntityExist(origVeh) and IsVehicleSeatFree(origVeh, -1) and not State.freecam then
                SetPedIntoVehicle(me, origVeh, -1)
            else
                SetEntityCoordsNoOffset(me, origPos.x, origPos.y, origPos.z, false, false, false)
                SetEntityHeading(me, origHead)
                SetEntityVelocity(me, 0.0, 0.0, 0.0)
                if State.freecam or State.noclip then FreezeEntityPosition(me, true) end
            end
            SyncGrandPositionAc()

            if not Running or not DoesEntityExist(v) or not DoesEntityExist(tPed) then return end

            -- Spawn claimed car 100m away in open air so Grand RP loads/syncs cleanly
            tc0 = GetEntityCoords(tPed)
            local rawDir = camFwd
            if not rawDir then
                local toT = tc0 - origPos
                rawDir = (#toT > 1.0) and toT or RotationToDirection(GetGameplayCamRot(2))
            end
            local hd = vector3(rawDir.x, rawDir.y, 0.0)
            local hl = #hd
            hd = (hl > 0.01) and (hd / hl) or vector3(0.0, 1.0, 0.0)
            local yaw = math.deg(math.atan(-hd.x, hd.y))

            local startPos = vector3(tc0.x - hd.x * 100.0, tc0.y - hd.y * 100.0, tc0.z + 6.0)
            RequestCollisionAtCoord(startPos.x, startPos.y, startPos.z)
            if State.freecamStealthVeh then pcall(SetEntityAlpha, v, 0, false) end
            PrepVehiclePhysics(v)
            pcall(SetEntityCollision, v, false, true)
            SetEntityCoordsNoOffset(v, startPos.x, startPos.y, startPos.z, false, false, false)
            SetEntityHeading(v, yaw)
            SetEntityVelocity(v, hd.x * 98.0, hd.y * 98.0, 0.0)
            Wait(150)

            -- Home above ground at high speed tracking live target coords
            local cruiseSpd = 105.0
            local flightDl = GetGameTimer() + 1850
            while Running and DoesEntityExist(v) and DoesEntityExist(tPed) and GetGameTimer() < flightDl do
                NetworkRequestControlOfEntity(v)
                local dt = Clamp(GetFrameTime(), 0.004, 0.06)
                local curT, curVel = GetEntityCoords(tPed), GetEntityVelocity(tPed)
                local vc = GetEntityCoords(v)
                local aimPt = vector3(curT.x + curVel.x * 0.14, curT.y + curVel.y * 0.14, curT.z - 0.25)
                local dir = aimPt - vc
                local curD = #dir
                if curD <= 11.5 then break end
                local u = dir / curD
                local nxt = vc + u * math.min(curD, cruiseSpd * dt)
                pcall(SetEntityCollision, v, false, true)
                SetEntityCoordsNoOffset(v, nxt.x, nxt.y, nxt.z, false, false, false)
                SetEntityHeading(v, math.deg(math.atan(-u.x, u.y)))
                ActivatePhysics(v)
                SetEntityVelocity(v, u.x * cruiseSpd, u.y * cruiseSpd, u.z * cruiseSpd)
                Wait(0)
            end

            -- Upward wedge scoop right above street clearance (no underground terrain lock)
            if Running and DoesEntityExist(v) and DoesEntityExist(tPed) then
                local minDim, _ = GetModelDimensions(GetEntityModel(v))
                local tireDrop = math.abs((minDim and minDim.z) or -0.65)
                PrepVehiclePhysics(v)
                pcall(SetEntityCollision, v, true, true)
                for f = 1, 16 do
                    if not Running or not DoesEntityExist(v) or not DoesEntityExist(tPed) then break end
                    NetworkRequestControlOfEntity(v)
                    local curT, curVel = GetEntityCoords(tPed), GetEntityVelocity(tPed)
                    local vc = GetEntityCoords(v)
                    local dir = (curT + curVel * 0.10) - vc
                    local dl2 = #dir
                    local u = (dl2 > 0.05) and (dir / dl2) or hd
                    local scoopYaw = math.deg(math.atan(-u.x, u.y))
                    if f == 1 then
                        local safeZ = math.max(curT.z - 0.55, (curT.z - 0.96) + tireDrop - 0.05)
                        SetEntityCoordsNoOffset(v, curT.x - u.x * 0.9, curT.y - u.y * 0.9, safeZ, true, true, true)
                    end
                    pcall(SetEntityRotation, v, 34.0, 0.0, scoopYaw, 2, true)
                    ActivatePhysics(v)
                    SetEntityVelocity(v, u.x * 38.0, u.y * 38.0, 132.0)
                    pcall(ApplyForceToEntity, v, 1, u.x * 14.0, u.y * 14.0, 95.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
                    Wait(0)
                end
                pcall(SetEntityAngularVelocity, v, math.random() * 4.0 - 2.0, math.random() * 4.0 - 2.0, math.random() * 6.0 - 3.0)
            end
        end)

        if v and DoesEntityExist(v) then
            pcall(SetEntityCollision, v, true, true)
            if State.freecamStealthVeh then
                CreateThread(function()
                    Wait(1100)
                    if DoesEntityExist(v) then pcall(ResetEntityAlpha, v) end
                end)
            end
        end
        Runtime.fcBusy = false
        if not ok and err then
            Notify("Car Launch error: " .. tostring(err))
        end
    end)
end

local function ToggleHoverFreezeVehicle(v)
    if not v or v == 0 or not DoesEntityExist(v) then
        Notify("No vehicle targeted.")
        return
    end
    if Runtime.frozenVehs[v] then
        Runtime.frozenVehs[v] = nil
        CreateThread(function()
            ClaimVehAnyOccupancy(v)
            if DoesEntityExist(v) then
                pcall(FreezeEntityPosition, v, false)
                pcall(ActivatePhysics, v)
            end
            Notify("Vehicle unfrozen.")
        end)
        return
    end
    CreateThread(function()
        EjectOccupantsWithTaser(v)
        if not DoesEntityExist(v) then return end
        ClaimVehAnyOccupancy(v)
        if not DoesEntityExist(v) then return end
        local c = GetEntityCoords(v)
        local hoverPos = vector3(c.x, c.y, c.z + 0.28)
        Runtime.frozenVehs[v] = hoverPos
        for _ = 1, 6 do
            if not Running or not DoesEntityExist(v) or not Runtime.frozenVehs[v] then break end
            NetworkRequestControlOfEntity(v)
            SetEntityCoordsNoOffset(v, hoverPos.x, hoverPos.y, hoverPos.z, false, false, false)
            SetEntityVelocity(v, 0.0, 0.0, 0.0)
            pcall(FreezeEntityPosition, v, true)
            Wait(0)
        end
        Notify("Vehicle frozen mid-air (+28cm).")
    end)
end

local function SyncedDeleteVehicle(v)
    if not v or v == 0 or not DoesEntityExist(v) then
        Notify("No vehicle targeted.")
        return
    end
    Runtime.frozenVehs[v] = nil
    CreateThread(function()
        pcall(FreezeEntityPosition, v, false)
        EjectOccupantsWithTaser(v)
        if DoesEntityExist(v) then
            ClaimVehAnyOccupancy(v)
        end
        if DoesEntityExist(v) then
            NetworkRequestControlOfEntity(v)
            pcall(SetEntityAsMissionEntity, v, true, true)
            pcall(DetachEntity, v, true, true)
            pcall(SetEntityCollision, v, false, false)
            pcall(DeleteVehicle, v)
            if DoesEntityExist(v) then pcall(DeleteEntity, v) end
            if DoesEntityExist(v) then
                local vc = GetEntityCoords(v)
                pcall(SetEntityCoordsNoOffset, v, vc.x, vc.y, -450.0, false, false, false)
                pcall(SetEntityAsNoLongerNeeded, v)
                pcall(DeleteEntity, v)
            end
        end
        Notify("Vehicle deleted.")
    end)
end

local function CarCageAt(pos)
    if Runtime.fcBusy then return end
    Runtime.fcBusy = true
    CreateThread(function()
        local me = PlayerPedId()
        local myVeh = IsPedInAnyVehicle(me, false) and GetVehiclePedIsIn(me, false) or 0
        local list = FindNearbyVehiclesSorted(pos, State.freecamRange or 150.0, 8, myVeh)
        if #list == 0 then list = FindNearbyVehiclesSorted(GetEntityCoords(me), State.freecamRange or 150.0, 8, myVeh) end
        if #list > 0 then
            local claimed = ClaimVehiclesBatch1ms(list, false, true)
            local radius = 3.8
            for i, v in ipairs(claimed) do
                if DoesEntityExist(v) then
                    local ang = ((i - 1) / #claimed) * math.pi * 2.0
                    local sx = pos.x + math.cos(ang) * radius
                    local sy = pos.y + math.sin(ang) * radius
                    SetEntityCoordsNoOffset(v, sx, sy, pos.z, false, false, false)
                    SetEntityHeading(v, GetHeadingFromVector_2d(pos.x - sx, pos.y - sy))
                    SetVehicleOnGroundProperly(v)
                    FreezeEntityPosition(v, true)
                end
            end
            Notify(string.format("Caged with %d vehicles.", #claimed))
        else
            Notify("No free vehicles nearby.")
        end
        Runtime.fcBusy = false
    end)
end

local function RunGrandToolAction(kind)
    local st = rawget(_G, "__fx_phantom_cpp_ac")
    if kind == "grand_heal" then
        if st then st.internalEval = true; st.internalHeal = true; st.healGuardUntil = GetGameTimer() + 2500 end
        pcall(TriggerEvent, "ragemp:eval", [====[/*__PH_SAFE__*/(function(){
  var g = globalThis;
  g.__phInternalHeal = true; g.__phBlockLowHealUntil = Date.now() + 2500;
  var wasDead = Boolean(g.is_dead || g.at_death || g.at_death2);
  g.is_dead = false; g.at_death = false; g.at_death2 = false; g.in_animation = false;
  if (wasDead) {
    try { if (typeof g.ClearScreenEffects === 'function') g.ClearScreenEffects(); } catch(_) {}
    try { if (typeof g.DefaultEffect === 'function') g.DefaultEffect(); } catch(_) {}
    try { if (typeof g.reviveLocalPed === 'function') g.reviveLocalPed(); } catch(_) {}
    try { if (g.mp && g.mp.events) { g.mp.events.call('Client_TaskRevive'); g.mp.events.call('CancelAllDeath', true); } } catch(_) {}
  }
  g.player_health = 100; g.player_armor = 100;
  try { if (g.mp && g.mp.players && g.mp.players.local) { g.mp.players.local.setHealth(200); g.mp.players.local.setArmour(100); } } catch(_) {}
  setTimeout(function(){ g.__phInternalHeal = false; }, 1600);
})();]====])
        local p = PlayerPedId()
        if p > 0 and DoesEntityExist(p) then
            if IsEntityDead(p) then local c = GetEntityCoords(p); NetworkResurrectLocalPlayer(c.x, c.y, c.z, GetEntityHeading(p), true, false) end
            SetEntityHealth(p, math.max(GetEntityMaxHealth(p), 200))
            SetPedArmour(p, 100); ClearPedBloodDamage(p); ResetPedVisibleDamage(p); StopEntityFire(p)
        end
        if st then st.internalEval = false end
        CreateThread(function() Wait(1600); if st then st.internalHeal = false end end)
        Notify("Grand Self Revive & Heal applied.")
    elseif kind == "unlock_controls" then
        if st then st.internalEval = true end
        pcall(TriggerEvent, "ragemp:eval", [====[/*__PH_SAFE__*/(function(){
  var g = globalThis;
  try { if (typeof g.EndConversationFinally === 'function') g.EndConversationFinally(true); } catch(_) {}
  try { if (typeof g.CloseConversation === 'function') g.CloseConversation(); } catch(_) {}
  try { if (typeof g.CloseNpcDialog === 'function') g.CloseNpcDialog(); } catch(_) {}
  try { if (typeof g.CloseRPGrandBrowser === 'function') g.CloseRPGrandBrowser(); } catch(_) {}
  g.InNpcDialog = false; g.menuOpen = false; g.circleOpen = false; g.invOpen = false; g.dialogOpened = false; g.bAtStateControl = false;
  try { if (g.localplayer) { g.localplayer.cuffed = false; g.localplayer.freezePosition(false); } } catch(_) {}
  try { if (g.mp && g.mp.gui && g.mp.gui.cursor) g.mp.gui.cursor.show(false, false); } catch(_) {}
})();]====])
        if st then st.internalEval = false end
        local p = PlayerPedId()
        if p > 0 then FreezeEntityPosition(p, false); ClearPedTasksImmediately(p) end
        RenderScriptCams(false, false, 0, true, false)
        SetPlayerControl(PlayerId(), true, 0)
        DisplayHud(true); DisplayRadar(true)
        Notify("Controls & NPC dialogs unlocked.")
    elseif kind == "skip_quests" then
        if st then st.internalEval = true end
        pcall(TriggerEvent, "ragemp:eval", [====[/*__PH_SAFE__*/(function(){
  var g = globalThis;
  try { if (g.at_newbie_intoduction && typeof g.EndNewbieIntroduction === 'function') g.EndNewbieIntroduction(); } catch(_) {}
  try { if (g.NewbieMapOpened && typeof g.CloseNewbieMap === 'function') g.CloseNewbieMap(); } catch(_) {}
  g.at_newbie_intoduction = false; g.NewbieMapOpened = false; g.StoryQuestOfferOpened = false; g.beginnerTasksOpened = false; g.story_quest_progress = 0;
  try { if (g.mp && g.mp.events) g.mp.events.callRemote('Server_StoryQuestAnswer', false); } catch(_) {}
  try { if (g.mp && g.mp.gui && g.mp.gui.cursor) g.mp.gui.cursor.show(false, false); } catch(_) {}
})();]====])
        if st then st.internalEval = false end
        Notify("Starter quests / intro skipped.")
    elseif kind == "fix_npcs" then
        if st then st.internalEval = true end
        pcall(TriggerEvent, "ragemp:eval", [====[/*__PH_SAFE__*/(function(){
  var g = globalThis;
  if (g.mp && g.mp.peds) {
    g.mp.peds.forEach(function(p){
      try {
        if (!p || p.destroyed || p.__phRecovering) return;
        var h = p.handle;
        if (h && g.DoesEntityExist && g.DoesEntityExist(h)) {
          if (g.SetEntityVisible) g.SetEntityVisible(h, true, false);
          if (g.ResetEntityAlpha) g.ResetEntityAlpha(h);
          return;
        }
        var d = p.dimension; if (d === 999999) return;
        p.__phOrigDim = d; p.__phRecovering = true; p.dimension = 999999;
        setTimeout(function(){ try { if (!p.destroyed) p.dimension = p.__phOrigDim; } catch(_) {} p.__phRecovering = false; }, 180);
      } catch(_) {}
    });
  }
})();]====])
        if st then st.internalEval = false end
        Notify("NPC dimension sync triggered.")
    elseif kind == "stamina" then
        TriggerServerEvent("Stadium_Visit")
        TriggerServerEvent("ServerStaminaLevel", true)
        RestorePlayerStamina(PlayerId(), 1.0)
        Notify("Grand stamina boost sent.")
    elseif kind == "fix_hud" then
        if st then st.internalEval = true end
        pcall(TriggerEvent, "ragemp:eval", '/*__PH_SAFE__*/try{globalThis.screen_faded_out=false;if(typeof doScreenFadeIn==="function")doScreenFadeIn(0);if(typeof ChangeHudState==="function")ChangeHudState(true);}catch(_){}')
        if st then st.internalEval = false end
        DoScreenFadeIn(250); DisplayHud(true); DisplayRadar(true)
        Notify("HUD & fade restored.")
    end
end

local function BuildSearchCatalog()
    local catalog = {}
    local pages = {
        "self_health", "self_movement", "self_wardrobe", "self_costumes", "self_peds", "self_emotes", "self_walkstyles",
        "veh_yours", "veh_tuning", "weapon_general", "weapon_visuals", "weapon_play",
        "damager_main", "damager_visuals", "visuals_esp", "visuals_customize", "visuals_world",
        "protections", "grand_bypass", "grand_tools", "fivem", "settings_fps", "settings_binds", "settings_configs", "settings_teleports"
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
            { label = "Players", icon = "players", type = "submenu", target = "players", subtitle = "PLAYERS", desc = "Online Players, Spectate, Troll & Black Hole Actions" },
            { label = "Vehicle", icon = "vehicle", type = "submenu", target = "veh_spawner", subtitle = "VEHICLE", desc = "Spawner, Addons, Your Vehicle & Tuning" },
            { label = "Radar", icon = "radar", type = "submenu", target = "radar_list", subtitle = "RADAR", desc = "Nearby Vehicle Radar, Unlock, Warp & Management" },
            { label = "Weapon", icon = "weapon", type = "submenu", target = "weapon_general", subtitle = "WEAPON", desc = "Weapon General, Visuals & Play Game Guns" },
            { label = "Damager", icon = "weapon", type = "submenu", target = "damager_main", subtitle = "DAMAGER", desc = "Taser & Flare Damager (Spawned Skull Hit / One-Shot Kill)" },
            { label = "Visuals", icon = "visuals", type = "submenu", target = "visuals_esp", subtitle = "VISUALS", desc = "ESP, Customize Vision & World Weather/Time" },
            { label = "Protections", icon = "protections", type = "submenu", target = "protections", subtitle = "PROTECTIONS", desc = "Anti-Ragdoll, Anti-Taze, Anti-Freeze & Entity Protections" },
            { label = "Grand Bypass", icon = "protections", type = "submenu", target = "grand_bypass", subtitle = "GRAND BYPASS", desc = "Grand RP Anticheat Bypass, Spoofs & Recovery Tools" },
            { label = "Keybinds", icon = "settings", type = "submenu", target = "settings_binds", subtitle = "KEYBINDS", desc = "Bind Features to Any Key (e.g. F9 for Fly Mode)" },
            { label = "Search", icon = "search", type = "submenu", target = "search", subtitle = "SEARCH", desc = "Search across all menu features" },
            { label = "Settings", icon = "settings", type = "submenu", target = "settings_main", subtitle = "SETTINGS", desc = "Keybinds, Configs, Themes, FiveM & Teleports" },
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
            { type = "divider", label = "Flight & Freecam (Scroll HUD)" },
            { label = "NoClip", type = "toggle", key = "noclip", desc = "Fly freely through walls (WASD + Space/Ctrl)" },
            { label = "NoClip Speed", type = "slider", key = "noclipSpeed", min = 0.2, max = 10.0, step = 0.2, desc = "Adjust NoClip speed" },
            { label = "Freecam", type = "toggle", key = "freecam", desc = "Open Freecam with Scroll Menu HUD (Scroll: Mode, LMB/E: Use)" },
            { label = "Freecam Speed", type = "slider", key = "freecamSpeed", min = 0.2, max = 10.0, step = 0.2, desc = "Adjust Freecam movement speed" },
            { label = "Freecam Range", type = "slider", key = "freecamRange", min = 40.0, max = 300.0, step = 10.0, desc = "Max vehicle/target search range for Freecam & Black Hole" },
            { label = "Stealth Vehicle Claim", type = "toggle", key = "freecamStealthVeh", desc = "Turn claimed vehicles invisible during launch/black hole" },
            { label = "Black Hole Radius", type = "slider", key = "blackholeRadius", min = 4.0, max = 45.0, step = 2.0, desc = "Orbital vortex radius for Black Hole" },
            { label = "Black Hole Force", type = "slider", key = "blackholeForce", min = 20.0, max = 120.0, step = 5.0, desc = "Pull speed of Black Hole vehicles" },
            { label = "Stop Active Black Hole", type = "action", desc = "Release all vehicles currently held in Black Hole", onSelect = function()
                StopBlackHole()
                Notify("Black Hole released.")
            end },
            { label = "Fly Mode", type = "toggle", key = "flyMode", desc = "Smooth free-flight velocity mode (WASD + Space/Ctrl + Shift)" },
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
            { label = "Preset Costumes", type = "submenu", target = "self_costumes", subtitle = "PRESET COSTUMES", desc = "Change your outfit to various preset costumes" },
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

    elseif page == "self_costumes" then
        local items = {
            { type = "divider", label = "Preset Costumes" },
        }
        for _, c in ipairs(PresetCostumes) do
            table.insert(items, {
                label = c.label,
                type = "action",
                desc = "Change your outfit to various preset costumes (" .. c.desc .. ")",
                onSelect = function() ApplyPresetCostume(c) end,
            })
        end
        table.insert(items, { type = "divider", label = "Restore" })
        table.insert(items, {
            label = "Reset Default Outfit",
            type = "action",
            desc = "Restore default ped variation and clear props",
            onSelect = function()
                SetPedDefaultComponentVariation(PlayerPedId())
                ClearAllPedProps(PlayerPedId())
                Notify("Default outfit restored.")
            end,
        })
        return items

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
        local myC = GetEntityCoords(PlayerPedId())
        local items = {
            { label = "Target Snapline", type = "toggle", key = "playerTargetSnapline", desc = "Draw snapline, marker & distance to hovered or locked target" },
            { label = "Stop Spectating", type = "action", desc = "Exit spectator camera", onSelect = StopSpectating },
        }
        if State.selectedPlayer then
            table.insert(items, { label = "Clear Target Lock", type = "action", desc = "Unlock current target snapline", onSelect = function()
                State.selectedPlayer = nil
                Runtime.hoveredPlayerPid = nil
            end })
        end
        local pList = {}
        for _, pid in ipairs(GetActivePlayersList()) do
            local sid = GetPlayerServerId(pid)
            local rawName = State.streamerMode and ("Player #" .. sid) or (GetPlayerName(pid) or "Unknown")
            local tp = GetPlayerPed(pid)
            local hasPed = (tp ~= 0 and DoesEntityExist(tp))
            local dVal = hasPed and #(myC - GetEntityCoords(tp)) or 9999999.0
            local dTxt = hasPed and string.format("%.0fm", dVal) or "--"
            pList[#pList + 1] = { pid = pid, sid = sid, rawName = rawName, dVal = dVal, dTxt = dTxt }
        end
        table.sort(pList, function(a, b)
            if a.dVal ~= b.dVal then return a.dVal < b.dVal end
            return a.sid < b.sid
        end)
        for _, p in ipairs(pList) do
            local isSel = (State.selectedPlayer == p.pid)
            table.insert(items, {
                label = string.format("[%d] %s  (%s)%s", p.sid, p.rawName, p.dTxt, isSel and " [TGT]" or ""),
                type = "action",
                playerPid = p.pid,
                desc = string.format("Target: %s | Distance: %s | Enter for actions", p.rawName, p.dTxt),
                onSelect = function()
                    State.selectedPlayer = p.pid
                    PushMenu("player_actions", string.format("[%d] %s", p.sid, p.rawName))
                end
            })
        end
        return items

    elseif page == "players_all" then
        return {
            { label = Runtime.bhActive and "Stop Black Hole" or "Black Hole (At Aim / Self)", type = "action", warn = true, desc = "1ms TP into nearby cars and pull them into a Black Hole vortex", onSelect = function()
                local hit, hitCoords = RaycastFromCamera(150.0)
                local pt = hit and hitCoords or GetEntityCoords(PlayerPedId())
                TriggerBlackHole(pt, nil, false)
            end },
            { label = "Black Hole -> Boom", type = "action", warn = true, desc = "1ms TP into cars, pull to Black Hole vortex, then explode", onSelect = function()
                local hit, hitCoords = RaycastFromCamera(150.0)
                local pt = hit and hitCoords or GetEntityCoords(PlayerPedId())
                TriggerBlackHole(pt, nil, true)
            end },
            { label = "Kill All", type = "choice", key = "killAllMode", options = KillAllModes, warn = true, desc = "Left/Right: Taser or Takedown | Enter: Kill all players", onSelect = function()
                if State.killAllMode == 2 then
                    if Runtime.takedownAllBusy then
                        Notify("Takedown All already in progress.")
                        return
                    end
                    Runtime.takedownAllBusy = true
                    CreateThread(function()
                        local me = PlayerPedId()
                        local pidSelf = PlayerId()
                        local unarmedHash = GetHashKey("WEAPON_UNARMED")
                        local origPos = GetEntityCoords(me)
                        local origHead = GetEntityHeading(me)
                        local wasFrozen = State.freecam or State.noclip
                        local animDict, animName = "melee@unarmed@streamed_stealth", "stealth_kill_a"
                        local animOk = RequestAnimDictSync(animDict)
                        if not animOk then
                            animDict, animName = "melee@unarmed@streamed_core", "heavy_punch_a"
                            animOk = RequestAnimDictSync(animDict)
                        end
                        pcall(SetPlayerMeleeWeaponDamageModifier, pidSelf, 100.0)
                        local hits = 0
                        for _, pid in ipairs(GetActivePlayersList()) do
                            if not Running then break end
                            if pid ~= pidSelf then
                                local tp = GetPlayerPed(pid)
                                if DoesEntityExist(tp) and not IsEntityDead(tp) then
                                    local behind = GetOffsetFromEntityInWorldCoords(tp, 0.0, -0.78, 0.0)
                                    local tHead = GetEntityHeading(tp)
                                    SyncGrandPositionAc()
                                    FreezeEntityPosition(me, false)
                                    SetCurrentPedWeapon(me, unarmedHash, true)
                                    pcall(SetPedStealthMovement, me, true, "DEFAULT_ACTION")
                                    SetEntityCoordsNoOffset(me, behind.x, behind.y, behind.z, false, false, false)
                                    SetEntityHeading(me, tHead)
                                    if type(TaskPutPedDirectlyIntoMelee) == "function" then
                                        pcall(TaskPutPedDirectlyIntoMelee, me, tp, unarmedHash, 0.0, -1.0, 0.0, 0)
                                    end
                                    if animOk then
                                        TaskPlayAnim(me, animDict, animName, 8.0, -8.0, 380, 48, 0.0, false, false, false)
                                    end
                                    Wait(140)
                                    if DoesEntityExist(tp) and not IsEntityDead(tp) then
                                        if type(ApplyDamageToPed) == "function" then
                                            pcall(ApplyDamageToPed, tp, 5000, false, unarmedHash, me)
                                        end
                                        if NetworkHasControlOfEntity(tp) then
                                            pcall(SetEntityHealth, tp, 0)
                                        end
                                        hits = hits + 1
                                    elseif DoesEntityExist(tp) then
                                        hits = hits + 1
                                    end
                                    Wait(180)
                                end
                            end
                        end
                        pcall(SetPedStealthMovement, me, false, "DEFAULT_ACTION")
                        pcall(SetPlayerMeleeWeaponDamageModifier, pidSelf, 1.0)
                        ClearPedTasksImmediately(me)
                        SyncGrandPositionAc()
                        SetEntityCoordsNoOffset(me, origPos.x, origPos.y, origPos.z, false, false, false)
                        SetEntityHeading(me, origHead)
                        SetEntityVelocity(me, 0.0, 0.0, 0.0)
                        if wasFrozen then FreezeEntityPosition(me, true) end
                        SyncGrandPositionAc()
                        Runtime.takedownAllBusy = false
                        Notify(string.format("Takedown All finished (%d players hit).", hits))
                    end)
                else
                    local me = PlayerPedId()
                    CreateThread(function()
                        for _, pid in ipairs(GetActivePlayersList()) do
                            if pid ~= PlayerId() then
                                local tp = GetPlayerPed(pid)
                                if DoesEntityExist(tp) and not IsEntityDead(tp) then
                                    FireDamagerAtPed(tp, nil, me, State.damagerDamage)
                                    Wait(40)
                                end
                            end
                        end
                        Notify("Taser Damager volley sent to all players.")
                    end)
                end
            end },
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
            { label = "Taze All Players", type = "action", warn = true, desc = "Spawn single Damager StunGun shot (1 dmg) on all active players", onSelect = function()
                CreateThread(function()
                    local me = PlayerPedId()
                    for _, pid in ipairs(GetActivePlayersList()) do
                        if pid ~= PlayerId() then
                            local tp = GetPlayerPed(pid)
                            if tp and tp ~= 0 and DoesEntityExist(tp) then
                                FireDamagerAtPed(tp, nil, me, 1, true)
                            end
                        end
                    end
                    Notify("1-shot StunGun head hit spawned on all players.")
                end)
            end },
            { label = "Kick All From Vehicles", type = "action", warn = true, desc = "Spawn 1 StunGun shot per seated player to taze them out", onSelect = function()
                CreateThread(function()
                    local seen = {}
                    for _, pid in ipairs(GetActivePlayersList()) do
                        if pid ~= PlayerId() then
                            local tp = GetPlayerPed(pid)
                            if tp and tp ~= 0 and DoesEntityExist(tp) and IsPedInAnyVehicle(tp, false) then
                                local v = GetVehiclePedIsIn(tp, false)
                                if v and v ~= 0 and not seen[v] then
                                    seen[v] = true
                                    EjectOccupantsWithTaser(v)
                                end
                            end
                        end
                    end
                    Notify("1-shot Taser eject fired on occupied vehicles.")
                end)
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
        local bhRunning = (Runtime.bhActive and Runtime.bhTargetPid == pid)
        return {
            { type = "divider", label = "Black Hole & Vehicle Trolls" },
            { label = bhRunning and "Stop Black Hole on Player" or "Black Hole on Player (1ms TP)", type = "action", warn = true, desc = "1ms TP into nearby cars & pull them into a Black Hole onto player", onSelect = function()
                if pid and DoesEntityExist(tPed) then
                    TriggerBlackHole(GetEntityCoords(tPed), pid, false)
                end
            end },
            { label = "Black Hole -> Boom on Player", type = "action", warn = true, desc = "Pull nearby cars via 1ms TP onto player and detonate", onSelect = function()
                if pid and DoesEntityExist(tPed) then
                    TriggerBlackHole(GetEntityCoords(tPed), pid, true)
                end
            end },
            { label = "Car Launch (100m Up)", type = "action", warn = true, desc = "Eject target if seated, claim car 100m away & launch upward", onSelect = function()
                if DoesEntityExist(tPed) then LaunchTargetWithCar(tPed) end
            end },
            { label = "Car Ram (Homing)", type = "action", warn = true, desc = "Claim car and ram straight into player", onSelect = function()
                if DoesEntityExist(tPed) then RamTargetWithCar(tPed) end
            end },
            { label = "Car Rain on Player", type = "action", warn = true, desc = "Drop 6 claimed cars from the sky onto player", onSelect = function()
                if DoesEntityExist(tPed) then CarRainAt(GetEntityCoords(tPed)) end
            end },
            { label = "Car Cage Player", type = "action", warn = true, desc = "Surround & trap player with frozen cars", onSelect = function()
                if DoesEntityExist(tPed) then CarCageAt(GetEntityCoords(tPed)) end
            end },
            { type = "divider", label = "Direct Trolls" },
            { label = "Silent Kill (Taser Damager)", type = "action", warn = true, desc = "Spawn lethal StunGun skull hit directly on target", onSelect = function()
                if DoesEntityExist(tPed) then
                    FireDamagerAtPed(tPed, nil, PlayerPedId(), State.damagerDamage)
                    Notify("Taser kill shot fired.")
                end
            end },
            { label = "Explode Player", type = "action", warn = true, desc = "Spawn explosion on target", onSelect = function()
                if DoesEntityExist(tPed) then local c = GetEntityCoords(tPed); AddExplosion(c.x, c.y, c.z, 2, 100.0, true, false, 1.0) end
            end },
            { label = "Burn Player", type = "action", warn = true, desc = "Spawn molotov fire on target", onSelect = function()
                if DoesEntityExist(tPed) then local c = GetEntityCoords(tPed); AddExplosion(c.x, c.y, c.z, 12, 10.0, true, false, 0.0) end
            end },
            { label = "Taze Player (Non-Lethal)", type = "action", warn = true, desc = "Spawn single Damager StunGun shot (1 dmg) in player's head", onSelect = function()
                if DoesEntityExist(tPed) then
                    CreateThread(function()
                        FireDamagerAtPed(tPed, nil, PlayerPedId(), 1, true)
                        Notify("1-shot StunGun head hit spawned.")
                    end)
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
            { label = "Kick From Vehicle", type = "action", warn = true, desc = "Spawn 1 StunGun shot (1 dmg) in head to taze occupant out", onSelect = function()
                if DoesEntityExist(tPed) and IsPedInAnyVehicle(tPed, false) then
                    local tv = GetVehiclePedIsIn(tPed, false)
                    CreateThread(function()
                        EjectOccupantsWithTaser(tv)
                        Notify("1-shot Taser eject fired.")
                    end)
                else
                    Notify("Player is not in a vehicle.")
                end
            end },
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
            { label = "Freeze Car (Hover)", type = "action", warn = true, desc = "Lift target vehicle +28cm into air and freeze it there", onSelect = function()
                if DoesEntityExist(tPed) and IsPedInAnyVehicle(tPed, false) then
                    ToggleHoverFreezeVehicle(GetVehiclePedIsIn(tPed, false))
                else
                    Notify("Player is not in a vehicle.")
                end
            end },
            { label = "Delete Car (Sync)", type = "action", warn = true, desc = "Eject occupants, claim control & delete target vehicle", onSelect = function()
                if DoesEntityExist(tPed) and IsPedInAnyVehicle(tPed, false) then
                    SyncedDeleteVehicle(GetVehiclePedIsIn(tPed, false))
                else
                    Notify("Player is not in a vehicle.")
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

    -- DAMAGER (Ported from best fivm int working taser)
    elseif page == "damager_main" then
        return {
            { type = "divider", label = "Taser / Flare Damager" },
            { label = "Enable Damager", type = "toggle", key = "damagerEnabled", warn = true, desc = "Spawn silent StunGun / Flare ray inside target skull on fire key" },
            { label = "Damager Weapon", type = "choice", key = "damagerMode", options = DamagerModes, desc = "Taser (StunGun) or Flare Gun" },
            { label = "Fire Key", type = "choice", key = "damagerFire", targetTable = State.binds, isBind = true, display = (Runtime.listeningBindKey == "damagerFire") and "PRESS KEY..." or GetBindLabel(State.binds.damagerFire), desc = "Left/Right to cycle or Enter/F9 to press any key", onSelect = function()
                Runtime.bindTarget = { mode = "fixed", key = "damagerFire", label = "Damager Fire Key", current = GetBindLabel(State.binds.damagerFire) }
                Runtime.listeningBindKey = "damagerFire"
                Runtime.listenReadyAt = GetGameTimer() + 200
                SendHudState(PlayerPedId(), true)
            end, onStep = function(dir)
                State.binds.damagerFire = CycleBindCode(State.binds.damagerFire, dir)
            end },
            { label = "Target Bone", type = "choice", key = "damagerBone", options = DamagerBones, desc = "Fallback bone if skull lookup fails" },
            { label = "Damage (1 = Taze, 1000 = Kill)", type = "slider", key = "damagerDamage", min = 1, max = 5000, step = 50, desc = "Bullet damage per spawned hit (1 = plain taze, 1000 = lethal)" },
            { label = "Custom Damage Input", type = "action", desc = "Type exact damage value (e.g. 1 or 1000)", onSelect = function()
                local raw = KeyboardInput("Damager Damage (1-5000)", tostring(State.damagerDamage), 6)
                local n = tonumber(raw)
                if n then State.damagerDamage = Clamp(math.floor(n), 1, 5000) end
            end },
            { label = "Max Distance", type = "slider", key = "damagerMaxDist", min = 10.0, max = 500.0, step = 10.0, desc = "Maximum target range in meters" },
            { label = "Shot Cooldown (ms)", type = "slider", key = "damagerDelayMs", min = 50, max = 2500, step = 50, desc = "Minimum delay between fired hits" },
            { label = "Auto Lethal Followup", type = "toggle", key = "damagerAutoFollowup", desc = "Follow up with non-bullet ApplyDamageToPed/SetEntityHealth if controlled" },
            { label = "Multi-Target FOV Volley", type = "toggle", key = "damagerMultiTarget", warn = true, desc = "Hit every valid target inside FOV at once instead of closest only" },
            { label = "Ignite Target (Flare)", type = "toggle", key = "damagerFlareBurn", desc = "Ignite target ped when using Flare Gun mode" },
        }

    elseif page == "damager_visuals" then
        return {
            { type = "divider", label = "Filters" },
            { label = "Require Armed", type = "toggle", key = "damagerRequireWeapon", desc = "Only fire Damager when holding a weapon" },
            { label = "Visible Only (LOS)", type = "toggle", key = "damagerVisibleOnly", desc = "Require clear line-of-sight instead of shooting through walls" },
            { label = "Ignore Dead", type = "toggle", key = "damagerIgnoreDead", desc = "Skip dead peds (0 HP)" },
            { label = "Ignore NPCs", type = "toggle", key = "damagerIgnoreNpcs", desc = "Only target real players" },
            { type = "divider", label = "FOV & Target Overlay" },
            { label = "Draw Damager FOV", type = "toggle", key = "damagerDrawFov", desc = "Draw Damager FOV ring on screen" },
            { label = "Rainbow Damager FOV", type = "toggle", key = "damagerRainbowFov", desc = "Cycle rainbow color on Damager FOV ring" },
            { label = "Show Target Lock Dot", type = "toggle", key = "damagerTargetDot", desc = "Draw indicator dot on locked target" },
            { label = "Damager FOV (px)", type = "slider", key = "damagerFov", min = 15.0, max = 1000.0, step = 15.0, desc = "FOV capture radius in pixels" },
        }

    -- RADAR
    elseif page == "radar_list" then
        local items = {
            { type = "divider", label = "Filter" },
            { label = "Free Vehicles Only", type = "toggle", key = "radarFreeOnly", desc = "Show only unoccupied vehicles", onToggle = function()
                GetRadarVehicles(true)
            end },
            { label = "Radar Range", type = "slider", key = "radarRange", min = 50.0, max = 1000.0, step = 50.0, desc = "Max vehicle radar distance", onChange = function()
                GetRadarVehicles(true)
            end },
            { type = "divider", label = "Nearby Vehicles" },
        }
        local vehicles = GetRadarVehicles(false)
        if #vehicles == 0 then
            table.insert(items, { label = "No vehicles in range", type = "action", desc = "Increase Radar Range or uncheck Free Vehicles Only", onSelect = function()
                GetRadarVehicles(true)
            end })
        else
            for _, entry in ipairs(vehicles) do
                table.insert(items, {
                    label = entry.label,
                    type = "action",
                    desc = "Select vehicle for Radar options",
                    onSelect = function()
                        State.selectedRadarVeh = entry.handle
                        PushMenu("radar_options", entry.name)
                    end
                })
            end
        end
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
            { label = "Bring Vehicle To Me (1ms TP)", type = "action", warn = true, desc = "Claim vehicle via 1ms TP & bring it in front of you", onSelect = function()
                CreateThread(function()
                    local me = PlayerPedId()
                    local fwd = RotationToDirection(GetGameplayCamRot(2))
                    local dst = GetEntityCoords(me) + vector3(fwd.x * 4.5, fwd.y * 4.5, 0.5)
                    ClaimVehicleFast(v, false, true)
                    if DoesEntityExist(v) then
                        SetEntityCoordsNoOffset(v, dst.x, dst.y, dst.z, false, false, false)
                        SetVehicleOnGroundProperly(v)
                        Notify("Vehicle brought to you.")
                    end
                end)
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
            { label = "Explode Vehicle", type = "action", warn = true, desc = "Claim & detonate selected vehicle", onSelect = function()
                CreateThread(function()
                    ClaimVehicleFast(v, false, true)
                    DestroyVehicleNow(v)
                    Notify("Vehicle exploded.")
                end)
            end },
            { label = Runtime.frozenVehs[v] and "Unfreeze Vehicle" or "Freeze Car (Hover)", type = "action", warn = true, desc = "Lift vehicle +28cm into air & toggle mid-air freeze", onSelect = function()
                ToggleHoverFreezeVehicle(v)
            end },
            { label = "Delete Vehicle", type = "action", warn = true, desc = "Eject occupants, claim sync & delete selected vehicle", onSelect = function()
                SyncedDeleteVehicle(v)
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

    -- GRAND BYPASS
    elseif page == "grand_bypass" then
        return {
            { type = "divider", label = "Grand RP Anticheat Bypass" },
            { label = "Grand AC Bypass", type = "toggle", key = "grandAcBypass", warn = true, desc = "Hook Lua NetEvents & GrandRP JS AC (core, eval, weapons, speed, cam)", onToggle = function(v)
                ApplyGrandBypass(v)
                Notify("Grand AC Bypass: " .. (v and "ON" or "OFF"))
            end },
            { label = "Weapon & Damager Bypass", type = "toggle", key = "grandWeaponAc", desc = "Spoof GetSelectedPedWeapon & block weapon/stungun AC events", onToggle = function()
                if State.grandAcBypass then ApplyGrandBypass(true) end
            end },
            { label = "Freecam & Pos Bypass", type = "toggle", key = "grandPosAc", desc = "Sync UpdatePositionAC & spoof cam coords/angles for Freecam/Fly", onToggle = function()
                if State.grandAcBypass then ApplyGrandBypass(true) end
            end },
            { label = "Speed & Jump Bypass", type = "toggle", key = "grandMoveAc", desc = "Clamp reported speed/velocity & spoof air/jump checks", onToggle = function()
                if State.grandAcBypass then ApplyGrandBypass(true) end
            end },
            { label = "Godmode & Heal Bypass", type = "toggle", key = "grandGodAc", desc = "Spoof invincibility & block damage/death sync events", onToggle = function()
                if State.grandAcBypass then ApplyGrandBypass(true) end
            end },
            { label = "Block Eval & Screenshots", type = "toggle", key = "grandBlockSs", desc = "Block ragemp:eval AC checks & takeScreenshot/captureScreenshot", onToggle = function()
                if State.grandAcBypass then ApplyGrandBypass(true) end
            end },
            { label = "Block Disarm & Vehicle Kick", type = "toggle", key = "grandBlockDisarm", desc = "Cancel forced weapon removal & vehicle kick events", onToggle = function()
                if State.grandAcBypass then ApplyGrandBypass(true) end
            end },
            { label = "Anti-Prison / Jail Block", type = "toggle", key = "grandAntiPrison", desc = "Block GrandRP jail teleport/detention events", onToggle = function()
                if State.grandAcBypass then ApplyGrandBypass(true) end
            end },
            { label = "Staff / Admin Radar", type = "toggle", key = "grandAdminRadar", desc = "Detect GrandRP Admins & Fly-Spectators via statebags" },
            { label = "Keep NPCs Visible", type = "toggle", key = "grandKeepNpcs", desc = "Keep local NPCs from disappearing on dimension desync", onToggle = function()
                if State.grandAcBypass then ApplyGrandBypass(true) end
            end },
        }

    elseif page == "grand_tools" then
        return {
            { type = "divider", label = "Grand RP Helpers" },
            { label = "Grand Self Revive & Heal", type = "action", desc = "Revive & heal ped + JS state without needing a medkit", onSelect = function() RunGrandToolAction("grand_heal") end },
            { label = "Unlock Controls / NPC Dialog", type = "action", desc = "Clear stuck NPC dialog, frozen ped, or cursor locks", onSelect = function() RunGrandToolAction("unlock_controls") end },
            { label = "Skip Starter Quests", type = "action", desc = "Skip GrandRP intro & newbie quest prompts", onSelect = function() RunGrandToolAction("skip_quests") end },
            { label = "Fix Invisible NPCs", type = "action", desc = "Recover nearby dim-desynced NPCs", onSelect = function() RunGrandToolAction("fix_npcs") end },
            { label = "Stamina Boost", type = "action", desc = "Restore stamina & send Grand stadium stamina event", onSelect = function() RunGrandToolAction("stamina") end },
            { label = "Restore HUD & Fade", type = "action", desc = "Clear black screen fade & restore GTA HUD/radar", onSelect = function() RunGrandToolAction("fix_hud") end },
            { label = "Force Resync Bypass", type = "action", desc = "Re-inject Grand bypass hooks immediately", onSelect = function()
                State.grandAcBypass = true
                ApplyGrandBypass(true)
                Notify("Grand Bypass re-synced.")
            end },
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
            { type = "divider", label = "Tools" },
            { label = "FPS & Performance", type = "submenu", target = "settings_fps", subtitle = "SETTINGS > FPS", desc = "LOD scale, shadows, decals, ambient density & cache cleanup" },
            { label = "FiveM Utilities", type = "submenu", target = "fivem", subtitle = "FIVEM", desc = "Server Info, Running Resources, Anti-AFK & Streamer Mode" },
            { label = "Unload Phantom", type = "action", warn = true, desc = "Cleanly unload script, stop loops & destroy overlay", onSelect = function()
                if ShutdownPhantom then CreateThread(ShutdownPhantom) end
            end },
        }

    elseif page == "settings_fps" then
        local liveFps = math.floor(1.0 / math.max(GetFrameTime(), 0.001))
        return {
            { type = "divider", label = "Live Performance" },
            { label = string.format("Current Frame Rate: %d FPS", liveFps), type = "action", desc = "Press Enter to refresh live FPS reading" },
            { label = "Apply Full FPS Boost Preset", type = "action", desc = "Enable LOD scaling, no shadows, no decals, low traffic & weather FX", onSelect = function()
                State.fpsBoostLod = true
                State.fpsLodScale = 0.45
                State.fpsNoShadows = true
                State.fpsNoDecals = true
                State.fpsReduceTraffic = true
                State.fpsDensityMult = 0.15
                State.fpsNoWeatherFx = true
                State.fpsAutoClearFx = true
                ApplyShadowBoost(true)
                local c = GetEntityCoords(PlayerPedId())
                pcall(ClearAllBrokenGlass)
                pcall(RemoveParticleFxInRange, c.x, c.y, c.z, 60.0)
                Notify("Full FPS Boost Preset enabled.")
            end },
            { label = "Reset Graphics / FPS Defaults", type = "action", desc = "Disable all FPS overrides & restore shadows/weather", onSelect = function()
                ResetFpsSettings()
                Notify("FPS & graphics defaults restored.")
            end },
            { type = "divider", label = "Granular FPS Tweaks" },
            { label = "Low LOD Scale", type = "toggle", key = "fpsBoostLod", desc = "Reduce world prop & building detail distance per frame" },
            { label = "LOD Scale Value", type = "slider", key = "fpsLodScale", min = 0.25, max = 1.0, step = 0.05, desc = "Lower = higher FPS, shorter detail draw distance" },
            { label = "Disable Dynamic Shadows", type = "toggle", key = "fpsNoShadows", desc = "Disable cascade & rope shadows for strong GPU FPS gain", onToggle = function(v)
                ApplyShadowBoost(v)
            end },
            { label = "Disable Bullet & Tire Decals", type = "toggle", key = "fpsNoDecals", desc = "Stop rendering blood, bullet holes & skid marks" },
            { label = "Reduce Peds & Traffic", type = "toggle", key = "fpsReduceTraffic", desc = "Lower ambient NPC & AI car spawn multipliers" },
            { label = "Ambient Density Multiplier", type = "slider", key = "fpsDensityMult", min = 0.0, max = 1.0, step = 0.05, desc = "Ambient NPC/traffic multiplier when Reduce Traffic is ON" },
            { label = "Disable Rain & Wind FX", type = "toggle", key = "fpsNoWeatherFx", desc = "Suppress rain particles & wind physics overhead", onToggle = function(v)
                if not v then pcall(SetRainLevel, -1.0) end
            end },
            { label = "Auto-Clear Glass & Particles", type = "toggle", key = "fpsAutoClearFx", desc = "Periodically purge nearby broken glass & particles every 3s" },
            { type = "divider", label = "Instant Cleanup" },
            { label = "Clear Decals, Glass & Particles Now", type = "action", desc = "Clear broken glass, ped blood & nearby particles immediately", onSelect = function()
                local ped = PlayerPedId()
                local c = GetEntityCoords(ped)
                pcall(ClearAllBrokenGlass)
                pcall(ClearPedBloodDamage, ped)
                pcall(ResetPedVisibleDamage, ped)
                pcall(RemoveParticleFxInRange, c.x, c.y, c.z, 80.0)
                Notify("Cleared decals, glass & nearby particles.")
            end },
            { label = "Clear Nearby NPCs (100m)", type = "action", desc = "Remove ambient NPCs within 100m to free CPU/FPS", onSelect = function()
                local c = GetEntityCoords(PlayerPedId())
                pcall(ClearAreaOfPeds, c.x, c.y, c.z, 100.0, 1)
                Notify("Cleared nearby NPCs.")
            end },
            { label = "Clear Idle Vehicles (100m)", type = "action", desc = "Remove empty nearby vehicles within 100m", onSelect = function()
                local c = GetEntityCoords(PlayerPedId())
                pcall(ClearAreaOfVehicles, c.x, c.y, c.z, 100.0, false, false, false, false, false)
                Notify("Cleared nearby vehicles.")
            end },
        }

    elseif page == "settings_binds" then
        local items = {
            { type = "divider", label = "Hover any feature anywhere & press F9 to bind" },
            { label = "Show Keybinds HUD", type = "toggle", key = "showKeybindsHud", desc = "Display active feature keybinds on screen" },
            { label = "Clear All Binds", type = "action", warn = true, desc = "Unbind all feature & custom F9 hotkeys", onSelect = function()
                for k, _ in pairs(State.binds) do State.binds[k] = -1 end
                State.customBinds = {}
                SaveConfig()
            end },
            { type = "divider", label = "Core Feature Binds" },
        }
        for _, b in ipairs(BindEntries) do
            local bindKey = b.key
            local isListening = (Runtime.listeningBindKey == bindKey)
            table.insert(items, {
                label = b.label,
                type = "choice",
                key = bindKey,
                targetTable = State.binds,
                isBind = true,
                display = isListening and "PRESS KEY..." or GetBindLabel(State.binds[bindKey]),
                desc = b.desc .. " (Enter/F9 to bind, Left/Right to cycle)",
                onSelect = function()
                    Runtime.bindTarget = { mode = "fixed", key = bindKey, label = b.label, current = GetBindLabel(State.binds[bindKey]) }
                    Runtime.listeningBindKey = bindKey
                    Runtime.listenReadyAt = GetGameTimer() + 200
                    SendHudState(PlayerPedId(), true)
                end,
                onStep = function(dir)
                    State.binds[bindKey] = CycleBindCode(State.binds[bindKey], dir)
                end,
            })
        end
        local customList = {}
        for _, cb in pairs(State.customBinds) do
            customList[#customList + 1] = cb
        end
        if #customList > 0 then
            table.sort(customList, function(a, b) return (a.label or "") < (b.label or "") end)
            table.insert(items, { type = "divider", label = "Custom F9 Binds" })
            for _, cb in ipairs(customList) do
                local cid = cb.id
                local isListening = (Runtime.listeningBindKey == cid)
                table.insert(items, {
                    label = cb.label,
                    type = "choice",
                    key = cid,
                    targetTable = State.customBinds,
                    isBind = true,
                    bindCustomId = cid,
                    display = isListening and "PRESS KEY..." or GetBindLabel(cb.code),
                    desc = "Enter/F9 to rebind, Backspace inside prompt clears",
                    onSelect = function()
                        Runtime.bindTarget = { mode = "custom", id = cid, label = cb.label, page = cb.page, itemKey = cb.itemKey, current = GetBindLabel(cb.code) }
                        Runtime.listeningBindKey = cid
                        Runtime.listenReadyAt = GetGameTimer() + 200
                        SendHudState(PlayerPedId(), true)
                    end,
                    onStep = function(dir)
                        local nextCode = CycleBindCode(cb.code, dir)
                        if nextCode == -1 then
                            State.customBinds[cid] = nil
                        else
                            cb.code = nextCode
                        end
                        SetResourceKvp("asci_custom_binds", json.encode(State.customBinds))
                        RebuildActiveBindCache()
                    end,
                })
            end
        end
        return items

    elseif page == "settings_configs" then
        local cfgList = ConfigMgr.ReadIndex()
        local activeEntry = State.activeConfigId and ConfigMgr.FindById(State.activeConfigId) or nil
        local autoEntry = State.autoLoadConfigId and ConfigMgr.FindById(State.autoLoadConfigId) or nil
        local statusHdr = string.format(
            "Active: %s | Auto-Load: %s",
            activeEntry and activeEntry.name or "Global / Quick",
            autoEntry and autoEntry.name or "Off"
        )
        local items = {
            { type = "divider", label = statusHdr },
            { label = "Create New Config...", type = "action", desc = "Enter a name and save all toggles, sliders, binds, theme & FPS", onSelect = function()
                local raw = KeyboardInput("New Config Name (max 24 chars)", ConfigMgr.NextDefaultName(), 24)
                if raw ~= nil then
                    local created = ConfigMgr.Create(raw)
                    if created then Runtime.selectedConfigId = created.id end
                end
            end },
        }
        if activeEntry then
            table.insert(items, {
                label = "Save Active: " .. activeEntry.name,
                type = "action",
                desc = "Overwrite active named config with current settings",
                onSelect = function() ConfigMgr.Overwrite(activeEntry.id) end,
            })
        end
        table.insert(items, { label = "Save Global Quick Config (KVP)", type = "action", desc = "Save theme, keybinds, FPS & HUD locally", onSelect = SaveConfig })
        table.insert(items, { label = "Reset All Features & Default Config", type = "action", warn = true, desc = "Restore default gold theme, F5 key, binds & reset all features", onSelect = ConfigMgr.ResetAll })
        table.insert(items, { type = "divider", label = string.format("Saved Configs (%d)", #cfgList) })
        if #cfgList == 0 then
            table.insert(items, { label = "No saved configs yet", type = "action", desc = "Select 'Create New Config...' above to create one" })
        else
            for _, cfg in ipairs(cfgList) do
                local tags = ""
                if State.activeConfigId == cfg.id then tags = tags .. " [Active]" end
                if State.autoLoadConfigId == cfg.id then tags = tags .. " [Auto]" end
                table.insert(items, {
                    label = cfg.name .. tags,
                    type = "submenu",
                    desc = string.format("Updated %s | Enter: Load, Save, Auto-Load, Rename, Duplicate, Delete", cfg.updatedAt or "saved"),
                    onSelect = function()
                        Runtime.selectedConfigId = cfg.id
                        PushMenu("settings_config_detail", "CONFIG > " .. string.upper(cfg.name))
                    end,
                })
            end
        end
        return items

    elseif page == "settings_config_detail" then
        local cfg = Runtime.selectedConfigId and ConfigMgr.FindById(Runtime.selectedConfigId) or nil
        if not cfg then
            return { { label = "Config not found", type = "action", desc = "Return to config list", onSelect = PopMenu } }
        end
        Runtime.configAutoToggle = (State.autoLoadConfigId == cfg.id)
        local stLabel = (State.activeConfigId == cfg.id) and "Active" or "Ready"
        return {
            { type = "divider", label = string.format("%s (%s | %s)", cfg.name, stLabel, cfg.updatedAt or "saved") },
            { label = "Load Config", type = "action", desc = "Apply saved toggles, sliders, keybinds, theme & FPS settings", onSelect = function()
                ConfigMgr.Load(cfg.id, false)
            end },
            { label = "Overwrite With Current Settings", type = "action", desc = "Update '" .. cfg.name .. "' with your current setup", onSelect = function()
                ConfigMgr.Overwrite(cfg.id)
            end },
            { label = "Auto-Load On Inject", type = "toggle", key = "configAutoToggle", targetTable = Runtime, desc = "Automatically load this config when PHANTOM starts", onToggle = function(v)
                ConfigMgr.SetAutoLoad(v and cfg.id or nil)
            end },
            { label = "Rename Config...", type = "action", desc = "Rename this config profile", onSelect = function()
                local raw = KeyboardInput("Rename Config (max 24 chars)", cfg.name, 24)
                if raw ~= nil then
                    local updated = ConfigMgr.Rename(cfg.id, raw)
                    if updated then Menu.subtitle = "CONFIG > " .. string.upper(updated) end
                end
            end },
            { label = "Duplicate Config...", type = "action", desc = "Save a copy of this config under a new name", onSelect = function()
                local raw = KeyboardInput("Duplicate Config As (max 24 chars)", ConfigMgr.NextCopyName(cfg.name), 24)
                if raw ~= nil then ConfigMgr.Duplicate(cfg.id, raw) end
            end },
            { type = "divider", label = "Manage" },
            { label = "Delete Config", type = "action", warn = true, desc = "Permanently delete '" .. cfg.name .. "' from KVP", onSelect = function()
                if ConfigMgr.Delete(cfg.id) then PopMenu() end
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
    if total > 0 and items[Menu.cursor] and items[Menu.cursor].type == "divider" then
        for i = 1, total do
            if items[i] and items[i].type ~= "divider" then
                Menu.cursor = i
                break
            end
        end
    end

    local serialized = {}
    for _, item in ipairs(items) do
        local tbl = item.targetTable or State
        local val = item.key and tbl[item.key] or nil
        local display = item.display
        if not display and item.type == "choice" and item.options and val then
            display = item.options[val]
        end
        local bindText = nil
        if not item.isBind then
            if item.key then
                local bKey = StateKeyToBindKey[item.key]
                if bKey and State.binds[bKey] and State.binds[bKey] >= 0 then
                    bindText = GetBindLabel(State.binds[bKey])
                elseif State.customBinds then
                    local cb = State.customBinds["k:" .. item.key]
                    if cb and cb.code and cb.code >= 0 then
                        bindText = GetBindLabel(cb.code)
                    end
                end
            elseif item.type == "action" and State.customBinds then
                local cb = State.customBinds["a:" .. Menu.page .. ":" .. (item.label or "")]
                if cb and cb.code and cb.code >= 0 then
                    bindText = GetBindLabel(cb.code)
                end
            end
        end
        table.insert(serialized, {
            label = item.label,
            icon = item.icon,
            type = item.type,
            warn = item.warn or false,
            desc = item.desc,
            value = val,
            display = display,
            bind = bindText,
            min = item.min,
            max = item.max,
            step = item.step,
        })
    end

    Runtime.cachedMenuPage = Menu.page
    Runtime.cachedMenuItems = items
    if Menu.page == "players" and Menu.open then
        local curIt = items[Menu.cursor]
        Runtime.hoveredPlayerPid = (curIt and curIt.playerPid) or nil
    elseif Menu.page ~= "players" or not Menu.open then
        Runtime.hoveredPlayerPid = nil
    end

    if duiObj then SendDuiMessage(duiObj, json.encode({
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
    })) end
end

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

local BindHandlers = {
    fly = function()
        State.flyMode = not State.flyMode
        Notify("Fly Mode: " .. (State.flyMode and "ON" or "OFF"))
    end,
    noclip = function()
        State.noclip = not State.noclip
        Notify("NoClip: " .. (State.noclip and "ON" or "OFF"))
    end,
    freecam = function()
        State.freecam = not State.freecam
        Notify("Freecam: " .. (State.freecam and "ON" or "OFF"))
    end,
    godmode = function()
        State.godmode = not State.godmode
        Notify("God Mode: " .. (State.godmode and "ON" or "OFF"))
    end,
    invisible = function()
        State.invisible = not State.invisible
        SetEntityVisible(PlayerPedId(), not State.invisible, false)
        Notify("Invisible: " .. (State.invisible and "ON" or "OFF"))
    end,
    fastRun = function()
        State.fastRun = not State.fastRun
        SetRunSprintMultiplierForPlayer(PlayerId(), State.fastRun and State.runMultiplier or 1.0)
        Notify("Fast Run: " .. (State.fastRun and "ON" or "OFF"))
    end,
    superJump = function()
        State.superJump = not State.superJump
        Notify("Super Jump: " .. (State.superJump and "ON" or "OFF"))
    end,
    noRagdoll = function()
        State.noRagdoll = not State.noRagdoll
        SetPedCanRagdoll(PlayerPedId(), not State.noRagdoll)
        Notify("No Ragdoll: " .. (State.noRagdoll and "ON" or "OFF"))
    end,
    damagerToggle = function()
        State.damagerEnabled = not State.damagerEnabled
        Notify("Taser Damager: " .. (State.damagerEnabled and "ON" or "OFF"))
    end,
    grandBypass = function()
        State.grandAcBypass = not State.grandAcBypass
        ApplyGrandBypass(State.grandAcBypass)
        Notify("Grand Bypass: " .. (State.grandAcBypass and "ON" or "OFF"))
    end,
    blackholeAim = function()
        local hit, c = RaycastFromCamera(150.0)
        TriggerBlackHole(hit and c or GetEntityCoords(PlayerPedId()), nil, false)
    end,
    vehGod = function()
        State.vehGod = not State.vehGod
        Notify("Vehicle God: " .. (State.vehGod and "ON" or "OFF"))
    end,
    hornBoost = function()
        State.hornBoost = not State.hornBoost
        Notify("Horn Boost: " .. (State.hornBoost and "ON" or "OFF"))
    end,
    shiftBoost = function()
        State.shiftBoost = not State.shiftBoost
        Notify("Shift Boost: " .. (State.shiftBoost and "ON" or "OFF"))
    end,
    tpWaypoint = function()
        TeleportToWaypoint()
    end,
    revive = function()
        local ped = PlayerPedId()
        local c = GetEntityCoords(ped)
        NetworkResurrectLocalPlayer(c.x, c.y, c.z, GetEntityHeading(ped), true, false)
        ClearPedBloodDamage(ped)
        SetEntityHealth(ped, State.maxHealthVal)
        Notify("Revived.")
    end,
    heal = function()
        local ped = PlayerPedId()
        SetEntityHealth(ped, GetEntityMaxHealth(ped))
        ClearPedBloodDamage(ped)
        Notify("Healed.")
    end,
    repairVeh = function()
        local v = GetVehiclePedIsIn(PlayerPedId(), false)
        if DoesEntityExist(v) then
            SetVehicleFixed(v); SetVehicleDeformationFixed(v); SetVehicleDirtLevel(v, 0.0)
            Notify("Vehicle repaired.")
        end
    end,
}

local function ResolveHoverBindTarget(page, item)
    if not item or item.type == "divider" or item.type == "submenu" or item.type == "slider" then
        return nil
    end
    if item.bindCustomId then
        local cb = State.customBinds[item.bindCustomId]
        return { mode = "custom", id = item.bindCustomId, label = item.label, page = cb and cb.page or page, itemKey = cb and cb.itemKey, current = GetBindLabel(cb and cb.code or -1) }
    end
    if item.isBind and item.key then
        return { mode = "fixed", key = item.key, label = item.label, current = GetBindLabel(State.binds[item.key] or -1) }
    end
    if item.key then
        local bKey = StateKeyToBindKey[item.key]
        if bKey and State.binds[bKey] ~= nil then
            return { mode = "fixed", key = bKey, label = item.label, current = GetBindLabel(State.binds[bKey] or -1) }
        end
    end
    if item.type == "choice" and not item.isBind then
        return nil
    end
    if item.type == "toggle" or item.type == "action" then
        if page == "players" or page == "radar_list" or string.find(page, "^player_") then
            return nil
        end
        local id = item.key and ("k:" .. item.key) or ("a:" .. page .. ":" .. (item.label or ""))
        local existing = State.customBinds[id]
        return { mode = "custom", id = id, label = item.label, page = page, itemKey = item.key, current = GetBindLabel(existing and existing.code or -1) }
    end
    return nil
end

local function ExecuteCustomBind(entry)
    if not entry or not entry.page then return end
    local items = GetItemsForPage(entry.page)
    for _, it in ipairs(items) do
        if (entry.itemKey and it.key == entry.itemKey) or (not entry.itemKey and it.label == entry.label) then
            if it.type == "toggle" and it.key then
                local tbl = it.targetTable or State
                tbl[it.key] = not tbl[it.key]
                if it.onToggle then pcall(it.onToggle, tbl[it.key]) end
                Notify((it.label or entry.label) .. ": " .. (tbl[it.key] and "ON" or "OFF"))
                return
            elseif it.type == "action" and it.onSelect then
                pcall(it.onSelect)
                return
            end
        end
    end
    if entry.itemKey and State[entry.itemKey] ~= nil then
        State[entry.itemKey] = not State[entry.itemKey]
        Notify((entry.label or entry.itemKey) .. ": " .. (State[entry.itemKey] and "ON" or "OFF"))
    end
end

local function TickMenuAndBinds(ped, pid, nowMs)
    if nowMs < (Runtime.pauseGuardUntil or 0) then
        DisableControlAction(0, 199, true)
        DisableControlAction(0, 200, true)
    end
    local toggleKey = Keybinds[Menu.keybindIndex].code
    if Runtime.listeningBindKey == nil and not Runtime.actionBusy and (IsControlJustPressed(0, toggleKey) or IsDisabledControlJustPressed(0, toggleKey)) then
        if Menu.loaderActive then
            Menu.loaderActive = false
            if duiObj then
                SendDuiMessage(duiObj, json.encode({ type = "loader", show = false, progress = 100 }))
            end
        end
        Menu.open = not Menu.open
        if Menu.open and Menu.page == "radar_list" then
            GetRadarVehicles(true)
        end
        SendMenuState()
        if SendHudState then SendHudState(ped, true, nowMs) end
    end

    -- Interactive keybind listener when binding a feature (PRESS KEY TO BIND modal)
    if Runtime.listeningBindKey ~= nil then
        DisableControlAction(0, 24, true)
        DisableControlAction(0, 25, true)
        DisableControlAction(0, 38, true)
        DisableControlAction(0, 44, true)
        DisableControlAction(0, 56, true)
        DisableControlAction(0, 172, true)
        DisableControlAction(0, 173, true)
        DisableControlAction(0, 174, true)
        DisableControlAction(0, 175, true)
        DisableControlAction(0, 176, true)
        DisableControlAction(0, 177, true)
        DisableControlAction(0, 194, true)
        DisableControlAction(0, 199, true)
        DisableControlAction(0, 200, true)

        if nowMs >= (Runtime.listenReadyAt or 0) then
            local bt = Runtime.bindTarget
            if IsControlJustPressed(0, 200) or IsDisabledControlJustPressed(0, 200) then
                Runtime.listeningBindKey = nil
                Runtime.bindTarget = nil
                Runtime.pauseGuardUntil = nowMs + 250
                Notify("Bind cancelled.")
                SendMenuState()
                if SendHudState then SendHudState(ped, true, nowMs) end
            elseif IsControlJustPressed(0, 194) or IsDisabledControlJustPressed(0, 194)
                or ((IsControlJustPressed(0, 177) or IsDisabledControlJustPressed(0, 177)) and not (IsControlJustPressed(0, 25) or IsDisabledControlJustPressed(0, 25))) then
                if bt and bt.mode == "custom" and bt.id then
                    State.customBinds[bt.id] = nil
                    SetResourceKvp("asci_custom_binds", json.encode(State.customBinds))
                elseif bt and bt.key then
                    State.binds[bt.key] = -1
                    SetResourceKvp("asci_feature_binds", json.encode(State.binds))
                elseif State.binds[Runtime.listeningBindKey] ~= nil then
                    State.binds[Runtime.listeningBindKey] = -1
                    SetResourceKvp("asci_feature_binds", json.encode(State.binds))
                end
                RebuildActiveBindCache()
                Notify("Unbound: " .. (bt and bt.label or "Bind"))
                Runtime.listeningBindKey = nil
                Runtime.bindTarget = nil
                SendMenuState()
                if SendHudState then SendHudState(ped, true, nowMs) end
            else
                for _, k in ipairs(BindKeys) do
                    if k.code >= 0 and (IsControlJustPressed(0, k.code) or IsDisabledControlJustPressed(0, k.code)) then
                        if bt and bt.mode == "custom" and bt.id then
                            State.customBinds[bt.id] = {
                                id = bt.id,
                                label = bt.label,
                                page = bt.page,
                                itemKey = bt.itemKey,
                                code = k.code,
                            }
                            SetResourceKvp("asci_custom_binds", json.encode(State.customBinds))
                        else
                            local targetK = (bt and bt.key) or Runtime.listeningBindKey
                            State.binds[targetK] = k.code
                            SetResourceKvp("asci_feature_binds", json.encode(State.binds))
                        end
                        RebuildActiveBindCache()
                        Notify("Bound " .. (bt and bt.label or "Feature") .. " -> " .. k.label)
                        Runtime.listeningBindKey = nil
                        Runtime.bindTarget = nil
                        SendMenuState()
                        if SendHudState then SendHudState(ped, true, nowMs) end
                        break
                    end
                end
            end
        end
        return
    end

    if not Menu.open or Menu.page ~= "players" then Runtime.hoveredPlayerPid = nil end
    -- Active Feature Hotkey Binds (cached flat lists)
    local fixedBinds = Runtime.activeFixedBinds
    for i = 1, #fixedBinds do
        local fb = fixedBinds[i]
        local code = fb.code
        local navConflict = Menu.open and (code == 56 or code == 38 or code == 44 or (code >= 172 and code <= 177))
        if code ~= toggleKey and not navConflict then
            if IsControlJustPressed(0, code) or IsDisabledControlJustPressed(0, code) then
                local handler = BindHandlers[fb.key]
                if handler then
                    handler()
                    if Menu.open then SendMenuState() end
                end
            end
        end
    end
    local customBinds = Runtime.activeCustomBinds
    for i = 1, #customBinds do
        local cb = customBinds[i]
        local code = cb.code
        local navConflict = Menu.open and (code == 56 or code == 38 or code == 44 or (code >= 172 and code <= 177))
        if code ~= toggleKey and not navConflict then
            if IsControlJustPressed(0, code) or IsDisabledControlJustPressed(0, code) then
                ExecuteCustomBind(cb)
                if Menu.open then SendMenuState() end
            end
        end
    end

    if not Menu.open or Runtime.actionBusy then return end

    if Menu.page == "radar_list" then
        local prevSig = Runtime.radarSig
        GetRadarVehicles(false)
        if Runtime.radarSig ~= prevSig then
            SendMenuState()
        end
    elseif Menu.page == "players" then
        if (nowMs - Runtime.playersLastScanMs) >= 750 then
            Runtime.playersLastScanMs = nowMs
            local myC = GetEntityCoords(ped)
            local ps = {}
            for _, p in ipairs(GetActivePlayers()) do
                local tp = GetPlayerPed(p)
                local dStr = (tp ~= 0 and DoesEntityExist(tp)) and tostring(math.floor(#(myC - GetEntityCoords(tp)))) or "?"
                ps[#ps + 1] = tostring(GetPlayerServerId(p)) .. ":" .. dStr
            end
            table.sort(ps)
            local newSig = table.concat(ps, ",")
            if newSig ~= Runtime.playersSig then
                Runtime.playersSig = newSig
                SendMenuState()
            end
        end
    elseif Menu.page == "settings_fps" then
        if (nowMs - (Runtime.fpsPageLastRefreshMs or 0)) >= 1000 then
            Runtime.fpsPageLastRefreshMs = nowMs
            SendMenuState()
        end
    end

    local items = (Runtime.cachedMenuPage == Menu.page) and Runtime.cachedMenuItems or nil
    if not items then
        SendMenuState()
        items = Runtime.cachedMenuItems or {}
    end
    local total = #items
    if Menu.page == "players" then
        local curIt = items[Menu.cursor]
        Runtime.hoveredPlayerPid = (curIt and curIt.playerPid) or nil
    else
        Runtime.hoveredPlayerPid = nil
    end

    if toggleKey ~= 56 and (IsControlJustPressed(0, 56) or IsDisabledControlJustPressed(0, 56)) and total > 0 then -- F9 Bind Hovered Option
        local target = ResolveHoverBindTarget(Menu.page, items[Menu.cursor])
        if target then
            Runtime.bindTarget = target
            Runtime.listeningBindKey = target.key or target.id
            Runtime.listenReadyAt = nowMs + 220
            if Menu.sounds then PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
            SendMenuState()
            if SendHudState then SendHudState(ped, true, nowMs) end
        else
            Notify("Highlight a toggle or action, then press F9 to bind.")
        end
    elseif IsControlJustPressed(0, 172) and total > 0 then -- Up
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
            if Menu.page == "radar_list" then GetRadarVehicles(true) end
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
                elseif current.type == "choice" then
                    if current.onStep then
                        current.onStep(dir)
                        SetResourceKvp("asci_feature_binds", json.encode(State.binds))
                        RebuildActiveBindCache()
                    elseif current.options then
                        local count = #current.options
                        local val = ((tbl[current.key] or 1) - 1 + dir) % count + 1
                        tbl[current.key] = val
                        if current.onChange then current.onChange(val) end
                    end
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
            elseif current.type == "choice" and current.onSelect then
                current.onSelect()
                SendMenuState()
            elseif current.type == "action" and current.onSelect then
                Runtime.actionBusy = true
                CreateThread(function()
                    pcall(current.onSelect)
                    Runtime.actionBusy = false
                    SendMenuState()
                end)
            end
        end
    end
end

--==============================================================================
-- Feature Subsystems & Execution Thread
--==============================================================================

local function StopFreecam(ped)
    if Runtime.freeCam then
        RenderScriptCams(false, false, 0, true, false)
        if DoesCamExist(Runtime.freeCam) then DestroyCam(Runtime.freeCam, false) end
        Runtime.freeCam = nil
    end
    Runtime.fcPos = nil
    Runtime.fcAimTarget = nil
    Runtime.fcAimGround = nil
    Runtime.fcMagnet = false
    Runtime.fcMagnetPid = nil
    Runtime.fcMagnetName = ""
    Runtime.fcMagnetControlled = {}
    Runtime.fcMagnetCooldowns = {}
    Runtime.fcMagnetScanMs = 0
    Runtime.fcStackPed = 0
    Runtime.fcStackVeh = 0
    Runtime.fcBlowLoop = false
    Runtime.fcAimVeh = nil
    Runtime.hudSig = ""
    ClearFocus()
    if ped and DoesEntityExist(ped) and not State.noclip then
        FreezeEntityPosition(ped, false)
    end
end

local function ExecuteFreecamMode(modeIdx, camPos, camRot, fwd, ped)
    if modeIdx == 1 then -- Black Hole (1ms TP)
        TriggerBlackHole(Runtime.fcAimGround or camPos, nil, false)
    elseif modeIdx == 2 then -- Black Hole -> Boom
        TriggerBlackHole(Runtime.fcAimGround or camPos, nil, true)
    elseif modeIdx == 3 then -- Car Shoot
        if Runtime.fcBusy then return end
        Runtime.fcBusy = true
        CreateThread(function()
            local me = PlayerPedId()
            local myVeh = IsPedInAnyVehicle(me, false) and GetVehiclePedIsIn(me, false) or 0
            local list = FindNearbyVehiclesSorted(camPos, State.freecamRange or 150.0, 1, myVeh)
            if #list == 0 and Runtime.fcAimGround then
                list = FindNearbyVehiclesSorted(Runtime.fcAimGround, State.freecamRange or 150.0, 1, myVeh)
            end
            local v = list[1]
            if v and DoesEntityExist(v) then
                local sp = camPos + fwd * 7.0
                local g = GroundPointSafe(sp, 8.0)
                if g and (sp.z - g.z) < 2.0 then sp = vector3(sp.x, sp.y, g.z + 0.65) end
                ClaimVehicleFast(v, State.freecamStealthVeh, true)
                if DoesEntityExist(v) then
                    RequestCollisionAtCoord(sp.x, sp.y, sp.z)
                    SetEntityCoordsNoOffset(v, sp.x, sp.y, sp.z, false, false, false)
                    SetEntityHeading(v, camRot.z)
                    PrepVehiclePhysics(v)
                    for _ = 1, 3 do
                        if not DoesEntityExist(v) then break end
                        NetworkRequestControlOfEntity(v)
                        SetEntityVelocity(v, fwd.x * 135.0, fwd.y * 135.0, fwd.z * 135.0)
                        ApplyForceToEntity(v, 1, fwd.x * 75.0, fwd.y * 75.0, fwd.z * 75.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
                        Wait(0)
                    end
                    Wait(30)
                    if State.freecamStealthVeh and DoesEntityExist(v) then pcall(ResetEntityAlpha, v) end
                end
            else
                Notify("No free vehicle in range.")
            end
            Runtime.fcBusy = false
        end)
    elseif modeIdx == 4 then -- Multi Car Shoot (10x)
        if Runtime.fcBusy then return end
        Runtime.fcBusy = true
        CreateThread(function()
            local me = PlayerPedId()
            local myVeh = IsPedInAnyVehicle(me, false) and GetVehiclePedIsIn(me, false) or 0
            local list = FindNearbyVehiclesSorted(camPos, State.freecamRange or 150.0, 10, myVeh)
            if #list == 0 and Runtime.fcAimGround then
                list = FindNearbyVehiclesSorted(Runtime.fcAimGround, State.freecamRange or 150.0, 10, myVeh)
            end
            if #list > 0 then
                local controlled = ClaimVehiclesBatch1ms(list, State.freecamStealthVeh, true)
                local rz = math.rad(camRot.z)
                local rgt = vector3(math.cos(rz), math.sin(rz), 0.0)
                local baseSp = camPos + fwd * 8.0
                for idx, v in ipairs(controlled) do
                    if DoesEntityExist(v) then
                        local lat = (idx - ((#controlled + 1) * 0.5)) * 1.45
                        local elev = ((idx % 2) == 0) and 0.65 or -0.25
                        local sp = baseSp + rgt * lat + fwd * ((idx % 3) * 1.2) + vector3(0.0, 0.0, elev)
                        SetEntityCoordsNoOffset(v, sp.x, sp.y, sp.z, false, false, false)
                        SetEntityHeading(v, camRot.z)
                        PrepVehiclePhysics(v)
                        SetEntityVelocity(v, fwd.x * 135.0, fwd.y * 135.0, fwd.z * 135.0)
                        ApplyForceToEntity(v, 1, fwd.x * 75.0, fwd.y * 75.0, fwd.z * 75.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
                    end
                end
                Wait(40)
                if State.freecamStealthVeh then
                    for _, v in ipairs(controlled) do
                        if DoesEntityExist(v) then pcall(ResetEntityAlpha, v) end
                    end
                end
            else
                Notify("No free vehicles in range.")
            end
            Runtime.fcBusy = false
        end)
    elseif modeIdx == 5 then -- Car Magnet
        Runtime.fcMagnet = not Runtime.fcMagnet
        if Runtime.fcMagnet then Runtime.fcMagnetPid = nil; Runtime.fcMagnetName = "" end
        Notify("Car Magnet: " .. (Runtime.fcMagnet and "ON" or "OFF"))
    elseif modeIdx == 6 then -- Magnet Player
        if Runtime.fcMagnetPid then
            Runtime.fcMagnetPid = nil; Runtime.fcMagnetName = ""
            Notify("Player Magnet: OFF")
        elseif Runtime.fcAimTarget then
            Runtime.fcMagnet = false
            Runtime.fcMagnetPid = Runtime.fcAimTarget.pid
            Runtime.fcMagnetName = Runtime.fcAimTarget.name
            Notify("Magnet Player: " .. Runtime.fcAimTarget.name)
        else
            Notify("Aim at a player first.")
        end
    elseif modeIdx == 7 then -- Car Launch (100m)
        if Runtime.fcAimTarget then LaunchTargetWithCar(Runtime.fcAimTarget.ped, fwd)
        else Notify("Aim at a player first.") end
    elseif modeIdx == 8 then -- Ram Player (Homing)
        if Runtime.fcAimTarget then RamTargetWithCar(Runtime.fcAimTarget.ped, fwd)
        else Notify("Aim at a player first.") end
    elseif modeIdx == 9 then -- Car on Head (Stack)
        if Runtime.fcStackPed ~= 0 then
            Runtime.fcStackPed = 0; Runtime.fcStackVeh = 0
            Notify("Car Stack: OFF")
        elseif Runtime.fcAimTarget then
            Runtime.fcStackPed = Runtime.fcAimTarget.ped
            Runtime.fcStackVeh = 0; Runtime.fcStackClaimMs = 0
            Notify("Car Stack: " .. Runtime.fcAimTarget.name)
        else
            Notify("Aim at a player first.")
        end
    elseif modeIdx == 10 then -- Blow All Vehicles
        if Runtime.fcBusy then return end
        Runtime.fcBusy = true
        CreateThread(function()
            local me = PlayerPedId()
            local myVeh = IsPedInAnyVehicle(me, false) and GetVehiclePedIsIn(me, false) or 0
            local list = FindNearbyVehiclesSorted(camPos, State.freecamRange or 150.0, 20, myVeh)
            if #list > 0 then
                local claimed = ClaimVehiclesBatch1ms(list, false, true)
                for _, v in ipairs(claimed) do
                    DestroyVehicleNow(v)
                    Wait(15)
                end
                Notify(string.format("Destroyed %d vehicles.", #claimed))
            else
                Notify("No free vehicles in range.")
            end
            Runtime.fcBusy = false
        end)
    elseif modeIdx == 11 then -- Silent Kill (Taser)
        if Runtime.fcAimTarget then
            FireDamagerAtPed(Runtime.fcAimTarget.ped, nil, ped, State.damagerDamage)
            Notify("Silent Taser hit fired on " .. Runtime.fcAimTarget.name)
        else
            Notify("Aim at a player first.")
        end
    elseif modeIdx == 12 then -- Drop Container
        local pt = Runtime.fcAimGround or (camPos + fwd * 30.0)
        CreateThread(function()
            local h = RequestModelSync("prop_container_01a")
            if h then
                local obj = CreateObject(h, pt.x, pt.y, pt.z + 25.0, true, true, false)
                if obj and DoesEntityExist(obj) then
                    SetEntityAsMissionEntity(obj, true, true)
                    Wait(0)
                    SetEntityVelocity(obj, 0.0, 0.0, -18.0)
                end
                SetModelAsNoLongerNeeded(h)
            end
        end)
    elseif modeIdx == 13 then -- Cone Rain
        local pt = Runtime.fcAimGround or (camPos + fwd * 30.0)
        CreateThread(function()
            local h = RequestModelSync("prop_roadcone02a")
            if h then
                for _ = 1, 18 do
                    local ox = (math.random() - 0.5) * 6.0
                    local oy = (math.random() - 0.5) * 6.0
                    local obj = CreateObject(h, pt.x + ox, pt.y + oy, pt.z + 24.0 + math.random() * 3.0, true, true, false)
                    if obj and DoesEntityExist(obj) then
                        SetEntityVelocity(obj, 0.0, 0.0, -15.0)
                    end
                    Wait(45)
                end
                SetModelAsNoLongerNeeded(h)
            end
        end)
    elseif modeIdx == 14 then -- Teleport Here
        local dst = Runtime.fcAimGround or camPos
        SyncGrandPositionAc()
        SetEntityCoordsNoOffset(ped, dst.x, dst.y, dst.z + 1.0, false, false, false)
        SetEntityVelocity(ped, 0.0, 0.0, 0.0)
        SyncGrandPositionAc()
        State.freecam = false
        StopFreecam(ped)
        if Menu.open then SendMenuState() end
    elseif modeIdx == 15 then -- Freeze Car (Hover)
        local targetVeh = Runtime.fcAimVeh
        if not targetVeh and Runtime.fcAimTarget and DoesEntityExist(Runtime.fcAimTarget.ped) and IsPedInAnyVehicle(Runtime.fcAimTarget.ped, false) then
            targetVeh = GetVehiclePedIsIn(Runtime.fcAimTarget.ped, false)
        end
        ToggleHoverFreezeVehicle(targetVeh)
    elseif modeIdx == 16 then -- Delete Car
        local targetVeh = Runtime.fcAimVeh
        if not targetVeh and Runtime.fcAimTarget and DoesEntityExist(Runtime.fcAimTarget.ped) and IsPedInAnyVehicle(Runtime.fcAimTarget.ped, false) then
            targetVeh = GetVehiclePedIsIn(Runtime.fcAimTarget.ped, false)
        end
        SyncedDeleteVehicle(targetVeh)
    elseif modeIdx == 17 then -- Taser Eject (1 Shot)
        if Runtime.fcAimTarget and DoesEntityExist(Runtime.fcAimTarget.ped) then
            local tp = Runtime.fcAimTarget.ped
            local tName = Runtime.fcAimTarget.name
            CreateThread(function()
                if IsPedInAnyVehicle(tp, false) then
                    EjectOccupantsWithTaser(GetVehiclePedIsIn(tp, false))
                else
                    FireDamagerAtPed(tp, nil, ped, 1, true)
                end
                Notify("1-shot Taser hit on " .. tName)
            end)
        elseif Runtime.fcAimVeh and DoesEntityExist(Runtime.fcAimVeh) then
            local tv = Runtime.fcAimVeh
            CreateThread(function()
                EjectOccupantsWithTaser(tv)
                Notify("1-shot Taser eject fired on vehicle.")
            end)
        else
            Notify("Aim at a player or occupied vehicle first.")
        end
    elseif modeIdx == 18 then -- TP All Cars Here
        if Runtime.fcBusy then return end
        Runtime.fcBusy = true
        CreateThread(function()
            local me = PlayerPedId()
            local myVeh = IsPedInAnyVehicle(me, false) and GetVehiclePedIsIn(me, false) or 0
            local dst = Runtime.fcAimGround or (camPos + fwd * 12.0)
            local rng = State.freecamRange or 150.0
            local list = FindNearbyVehiclesSorted(dst, rng, 16, myVeh)
            if #list == 0 then
                list = FindNearbyVehiclesSorted(camPos, rng, 16, myVeh)
            end
            if #list > 0 then
                local claimed = ClaimVehiclesBatch1ms(list, State.freecamStealthVeh, true)
                local cols = 4
                local spacing = 4.5
                local count = #claimed
                for idx, v in ipairs(claimed) do
                    if DoesEntityExist(v) then
                        local row = math.floor((idx - 1) / cols)
                        local col = (idx - 1) % cols
                        local ox = (col - (cols - 1) * 0.5) * spacing
                        local oy = (row - math.floor((count - 1) / cols) * 0.5) * spacing
                        SetEntityCoordsNoOffset(v, dst.x + ox, dst.y + oy, dst.z + 0.85, false, false, false)
                        SetEntityHeading(v, camRot.z)
                        SetEntityVelocity(v, 0.0, 0.0, 0.0)
                        pcall(SetVehicleOnGroundProperly, v)
                        if State.freecamStealthVeh then pcall(ResetEntityAlpha, v) end
                    end
                end
                Notify(string.format("Teleported %d cars here.", count))
            else
                Notify("No free vehicles in range.")
            end
            Runtime.fcBusy = false
        end)
    end
end

local function TickFreecam(ped, pid)
    if not State.freecam then
        if Runtime.freeCam then StopFreecam(ped) end
        return
    end

    if not Runtime.freeCam or not DoesCamExist(Runtime.freeCam) then
        local cp, cr = GetGameplayCamCoord(), GetGameplayCamRot(2)
        Runtime.fcPos = cp
        Runtime.fcRot = vector3(cr.x, 0.0, cr.z)
        Runtime.freeCam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", cp.x, cp.y, cp.z, Runtime.fcRot.x, 0.0, Runtime.fcRot.z, GetGameplayCamFov(), true, 2)
        SetCamActive(Runtime.freeCam, true)
        RenderScriptCams(true, false, 0, true, false)
    end

    if not Menu.open then
        for _, cid in ipairs({ 1, 2, 14, 15, 21, 22, 24, 25, 26, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 44, 45, 47, 74, 140, 141, 142, 241, 242, 245, 261, 262 }) do
            DisableControlAction(0, cid, true)
        end
        local lx = GetDisabledControlNormal(0, 1) * 5.5
        local ly = GetDisabledControlNormal(0, 2) * 5.5
        Runtime.fcRot = vector3(Clamp(Runtime.fcRot.x - ly, -89.0, 89.0), 0.0, (Runtime.fcRot.z - lx) % 360.0)
    end

    local camRot = Runtime.fcRot
    local fwd = RotationToDirection(camRot)
    local rz = math.rad(camRot.z)
    local rgt = vector3(math.cos(rz), math.sin(rz), 0.0)
    local mv = vector3(0.0, 0.0, 0.0)

    if not Menu.open then
        if IsDisabledControlPressed(0, 32) then mv = mv + fwd end
        if IsDisabledControlPressed(0, 33) then mv = mv - fwd end
        if IsDisabledControlPressed(0, 34) then mv = mv - rgt end
        if IsDisabledControlPressed(0, 35) then mv = mv + rgt end
        if IsDisabledControlPressed(0, 22) then mv = mv + vector3(0.0, 0.0, 1.0) end
        if IsDisabledControlPressed(0, 36) then mv = mv - vector3(0.0, 0.0, 1.0) end
    end

    local mvLen = #mv
    if mvLen > 0.001 then
        local dt = Clamp(GetFrameTime(), 0.004, 0.08)
        local spd = (State.freecamSpeed or 1.8) * 18.0
        if IsDisabledControlPressed(0, 21) then spd = spd * 3.2 end
        if IsDisabledControlPressed(0, 19) then spd = spd * 0.25 end
        Runtime.fcPos = Runtime.fcPos + (mv / mvLen) * (spd * dt)
    end

    local pos = Runtime.fcPos
    SetCamCoord(Runtime.freeCam, pos.x, pos.y, pos.z)
    SetCamRot(Runtime.freeCam, camRot.x, camRot.y, camRot.z, 2)
    SetFocusPosAndVel(pos.x, pos.y, pos.z, 0.0, 0.0, 0.0)
    if not Runtime.fcBusy and not Runtime.bhBusy then
        FreezeEntityPosition(ped, true)
    end
    SyncGrandPositionAc()

    -- Aim target detection & ground raycast
    local sw, sh = Runtime.screenW or 1920, Runtime.screenH or 1080
    local bestP, bestPid, bestNm, bestD, bestPx = 0, nil, "", 0, 95.0
    for _, tPid in ipairs(GetActivePlayers()) do
        if tPid ~= pid then
            local tp = GetPlayerPed(tPid)
            if tp ~= 0 and DoesEntityExist(tp) and not IsEntityDead(tp) then
                local c = GetEntityCoords(tp)
                local wd = #(c - pos)
                if wd <= math.max(State.freecamRange or 150.0, 250.0) then
                    local ok, sx, sy = World3dToScreen2d(c.x, c.y, c.z + 0.2)
                    if ok and sx and sy then
                        local px = math.sqrt(((sx - 0.5) * sw) ^ 2 + ((sy - 0.5) * sh) ^ 2)
                        if px <= bestPx then
                            bestPx = px; bestP = tp; bestPid = tPid
                            bestNm = State.streamerMode and ("Player #" .. GetPlayerServerId(tPid)) or (GetPlayerName(tPid) or "Player")
                            bestD = math.floor(wd)
                        end
                    end
                end
            end
        end
    end
    Runtime.fcAimTarget = (bestP ~= 0) and { ped = bestP, pid = bestPid, name = bestNm, dist = bestD } or nil

    local ray = StartShapeTestRay(pos.x, pos.y, pos.z, pos.x + fwd.x * 350.0, pos.y + fwd.y * 350.0, pos.z + fwd.z * 350.0, -1, ped, 0)
    local _, hit, ec, _, hitEnt = GetShapeTestResult(ray)
    if hit == 1 and ec and not (ec.x == 0.0 and ec.y == 0.0 and ec.z == 0.0) then
        Runtime.fcAimGround = ec
    else
        local farPt = pos + fwd * math.max((State.freecamRange or 150.0) * 0.85, 45.0)
        Runtime.fcAimGround = GroundPointSafe(farPt, 300.0) or farPt
    end

    local myVeh = IsPedInAnyVehicle(ped, false) and GetVehiclePedIsIn(ped, false) or 0
    local aimVeh = nil
    if Runtime.fcAimTarget and DoesEntityExist(Runtime.fcAimTarget.ped) and IsPedInAnyVehicle(Runtime.fcAimTarget.ped, false) then
        aimVeh = GetVehiclePedIsIn(Runtime.fcAimTarget.ped, false)
    elseif hit == 1 and hitEnt and hitEnt ~= 0 and hitEnt ~= myVeh and DoesEntityExist(hitEnt) and IsEntityAVehicle(hitEnt) then
        aimVeh = hitEnt
    else
        aimVeh = FindClosestVehNear(Runtime.fcAimGround, 5.5, myVeh)
    end
    Runtime.fcAimVeh = (aimVeh and DoesEntityExist(aimVeh)) and aimVeh or nil

    if not Menu.open then
        if Runtime.fcAimTarget and DoesEntityExist(Runtime.fcAimTarget.ped) then
            local c = GetEntityCoords(Runtime.fcAimTarget.ped)
            local ac = Menu.accent
            DrawText3D(c.x, c.y, c.z + 1.05, string.format("%s [%dm]", Runtime.fcAimTarget.name, Runtime.fcAimTarget.dist), ac.r, ac.g, ac.b)
        end
        if IsDisabledControlJustPressed(0, 14) or IsDisabledControlJustPressed(0, 242) then
            State.freecamMode = (State.freecamMode % #FreecamModes) + 1
        elseif IsDisabledControlJustPressed(0, 15) or IsDisabledControlJustPressed(0, 241) then
            State.freecamMode = ((State.freecamMode - 2) % #FreecamModes) + 1
        end
        if IsDisabledControlJustPressed(0, 24) or IsDisabledControlJustPressed(0, 38) then
            ExecuteFreecamMode(State.freecamMode, pos, camRot, fwd, ped)
        end
    end

    -- Continuous Car on Head Stack
    if Runtime.fcStackPed ~= 0 then
        if not DoesEntityExist(Runtime.fcStackPed) or IsEntityDead(Runtime.fcStackPed) then
            Runtime.fcStackPed = 0; Runtime.fcStackVeh = 0
        else
            local nowT = GetGameTimer()
            if (Runtime.fcStackVeh == 0 or not DoesEntityExist(Runtime.fcStackVeh) or (nowT - Runtime.fcStackClaimMs) >= 45000 or not NetworkHasControlOfEntity(Runtime.fcStackVeh))
                and not Runtime.fcBusy and not Runtime.fcStackBusy then
                Runtime.fcStackBusy = true
                CreateThread(function()
                    local me = PlayerPedId()
                    local myVeh = IsPedInAnyVehicle(me, false) and GetVehiclePedIsIn(me, false) or 0
                    local origPos = GetEntityCoords(me)
                    local tc = GetEntityCoords(Runtime.fcStackPed)
                    local list = FindNearbyVehiclesSorted(tc, State.freecamRange or 150.0, 1, myVeh)
                    if list[1] and DoesEntityExist(list[1]) then
                        local cand = list[1]
                        -- Always sit inside driver seat of the car first so network ownership settles before stacking
                        FreezeEntityPosition(me, false)
                        SetPedIntoVehicle(me, cand, -1)
                        local sitDl = GetGameTimer() + 260
                        while Running and DoesEntityExist(cand) and GetGameTimer() < sitDl do
                            NetworkRequestControlOfEntity(cand)
                            if GetPedInVehicleSeat(cand, -1) == me and NetworkHasControlOfEntity(cand) then break end
                            Wait(15)
                        end
                        Wait(80)
                        pcall(SetEntityAsMissionEntity, cand, true, true)
                        if type(VehToNet) == "function" then
                            local ok, n = pcall(VehToNet, cand)
                            if ok and n and n ~= 0 then
                                pcall(SetNetworkIdExistsOnAllMachines, n, true)
                                pcall(SetNetworkIdCanMigrate, n, true)
                            end
                        end
                        ClearPedTasksImmediately(me)
                        if myVeh ~= 0 and myVeh ~= cand and DoesEntityExist(myVeh) then
                            SetPedIntoVehicle(me, myVeh, -1)
                        else
                            SetEntityCoordsNoOffset(me, origPos.x, origPos.y, origPos.z, false, false, false)
                            SetEntityVelocity(me, 0.0, 0.0, 0.0)
                            if State.freecam or State.noclip then FreezeEntityPosition(me, true) end
                        end
                        SyncGrandPositionAc()
                        Runtime.fcStackVeh = cand
                        Runtime.fcStackClaimMs = GetGameTimer()
                    end
                    Runtime.fcStackBusy = false
                end)
            end
            if Runtime.fcStackVeh ~= 0 and DoesEntityExist(Runtime.fcStackVeh) and not Runtime.fcStackBusy then
                local tc = GetEntityCoords(Runtime.fcStackPed)
                NetworkRequestControlOfEntity(Runtime.fcStackVeh)
                PrepVehiclePhysics(Runtime.fcStackVeh)
                SetEntityCoordsNoOffset(Runtime.fcStackVeh, tc.x, tc.y, tc.z + 0.90, false, false, false)
                SetEntityVelocity(Runtime.fcStackVeh, 0.0, 0.0, -3.5)
            end
        end
    end

    -- Continuous Car Magnet / Player Magnet (throttled scan + backoff + spaced orbit to avoid physics/network crash)
    local magPt = nil
    if Runtime.fcMagnetPid then
        if NetworkIsPlayerActive(Runtime.fcMagnetPid) then
            local mp = GetPlayerPed(Runtime.fcMagnetPid)
            if DoesEntityExist(mp) and not IsEntityDead(mp) then
                magPt = GetEntityCoords(mp) + vector3(0.0, 0.0, 0.7)
            end
        end
        if not magPt then Runtime.fcMagnetPid = nil; Runtime.fcMagnetName = "" end
    elseif Runtime.fcMagnet and Runtime.fcAimGround then
        magPt = Runtime.fcAimGround + vector3(0.0, 0.0, 1.5)
    end

    if magPt then
        local nowT = GetGameTimer()
        if not Runtime.fcBusy and not Runtime.fcMagnetBusy and (nowT - (Runtime.fcMagnetScanMs or 0)) >= 500 then
            Runtime.fcMagnetScanMs = nowT
            local myVeh = IsPedInAnyVehicle(ped, false) and GetVehiclePedIsIn(ped, false) or 0
            local need = {}
            for _, v in ipairs(FindNearbyVehiclesSorted(magPt, State.freecamRange or 150.0, 8, myVeh)) do
                local cd = Runtime.fcMagnetCooldowns[v]
                local entry = Runtime.fcMagnetControlled[v]
                local needClaim = (not entry) or (not NetworkHasControlOfEntity(v))
                if needClaim and (not cd or nowT >= cd) then
                    need[#need + 1] = v
                    Runtime.fcMagnetCooldowns[v] = nowT + 8000
                end
                if #need >= 6 then break end
            end
            if #need > 0 then
                Runtime.fcMagnetBusy = true
                CreateThread(function()
                    local claimed = ClaimVehiclesBatch1ms(need, false, true)
                    local ct = GetGameTimer()
                    local slot = 0
                    for _, v in ipairs(claimed) do
                        slot = slot + 1
                        Runtime.fcMagnetControlled[v] = { lastPrepMs = ct, angle = (v % 12) * 0.523598 }
                        Runtime.fcMagnetCooldowns[v] = ct + 45000
                    end
                    Runtime.fcMagnetBusy = false
                end)
            end
        end
        local isPlayerMag = (Runtime.fcMagnetPid ~= nil)
        local mult = isPlayerMag and 2.6 or 2.2
        local cap = isPlayerMag and 36.0 or 32.0
        local orbitR = isPlayerMag and 1.85 or 2.75
        for v, info in pairs(Runtime.fcMagnetControlled) do
            if DoesEntityExist(v) and IsVehicleSeatFree(v, -1) then
                if (nowT - (info.lastPrepMs or 0)) >= 450 then
                    info.lastPrepMs = nowT
                    if not NetworkHasControlOfEntity(v) then
                        NetworkRequestControlOfEntity(v)
                    else
                        PrepVehiclePhysics(v)
                    end
                end
                if NetworkHasControlOfEntity(v) then
                    local ang = (info.angle or 0.0) + (nowT * 0.0012)
                    local tgt = magPt + vector3(math.cos(ang) * orbitR, math.sin(ang) * orbitR, 0.0)
                    local dr = tgt - GetEntityCoords(v)
                    local lift = isPlayerMag and ((#dr > 2.2) and 1.4 or 0.3) or 0.0
                    SetEntityVelocity(v, Clamp(dr.x * mult, -cap, cap), Clamp(dr.y * mult, -cap, cap), Clamp(dr.z * mult + lift, -cap, cap))
                end
            else
                Runtime.fcMagnetControlled[v] = nil
            end
        end
    elseif next(Runtime.fcMagnetControlled) ~= nil or next(Runtime.fcMagnetCooldowns) ~= nil then
        Runtime.fcMagnetControlled = {}
        Runtime.fcMagnetCooldowns = {}
        Runtime.fcMagnetScanMs = 0
    end
end

local function TickBlackHole()
    if not Runtime.bhActive then return end
    local center = Runtime.bhCenter
    if Runtime.bhTargetPid then
        if NetworkIsPlayerActive(Runtime.bhTargetPid) then
            local tp = GetPlayerPed(Runtime.bhTargetPid)
            if DoesEntityExist(tp) then
                center = GetEntityCoords(tp) + vector3(0.0, 0.0, 1.8)
            end
        else
            StopBlackHole()
            return
        end
    elseif State.freecam and Runtime.fcAimGround then
        center = Runtime.fcAimGround + vector3(0.0, 0.0, 2.2)
    end
    if not center then return end

    local force = State.blackholeForce or 70.0
    local swirl = State.blackholeSwirl or 35.0
    local radius = State.blackholeRadius or 12.0
    local alive = 0

    for idx = #Runtime.bhVehicles, 1, -1 do
        local v = Runtime.bhVehicles[idx]
        if DoesEntityExist(v) and IsVehicleSeatFree(v, -1) then
            alive = alive + 1
            if not NetworkHasControlOfEntity(v) then NetworkRequestControlOfEntity(v) end
            PrepVehiclePhysics(v)
            local dr = center - GetEntityCoords(v)
            local dist = #dr
            local pull = (dist > 0.1) and (dr / dist) or vector3(0.0, 0.0, 0.0)
            local tx, ty = -dr.y, dr.x
            local tLen = math.sqrt(tx * tx + ty * ty)
            local swVec = (tLen > 0.1 and dist < radius * 2.5) and vector3(tx / tLen, ty / tLen, 0.0) or vector3(0.0, 0.0, 0.0)
            local pullGain = math.min(force, dist * 3.8 + 12.0)
            local vx = pull.x * pullGain + swVec.x * swirl
            local vy = pull.y * pullGain + swVec.y * swirl
            local vz = pull.z * pullGain + 0.75
            SetEntityVelocity(v, Clamp(vx, -force, force), Clamp(vy, -force, force), Clamp(vz, -force, force))
        else
            table.remove(Runtime.bhVehicles, idx)
        end
    end

    if alive == 0 then
        StopBlackHole()
        return
    end

    if Runtime.bhAutoBoom and GetGameTimer() >= Runtime.bhBoomAt then
        for _, v in ipairs(Runtime.bhVehicles) do
            if DoesEntityExist(v) then
                pcall(ResetEntityAlpha, v)
                DestroyVehicleNow(v)
            end
        end
        StopBlackHole()
        Notify("Black Hole detonated!")
    end
end

local function TickDamagerFollowups(ownerPed)
    if #Runtime.damagerFollowups == 0 then return end
    local now = GetGameTimer()
    for i = #Runtime.damagerFollowups, 1, -1 do
        local f = Runtime.damagerFollowups[i]
        if now >= f.dueMs then
            local h = f.ped
            if not h or h == 0 or not DoesEntityExist(h) or IsEntityDead(h) or GetEntityHealth(h) <= 0 then
                table.remove(Runtime.damagerFollowups, i)
            elseif not f.waited and GetEntityMaxHealth(h) > 0 and GetEntityHealth(h) >= GetEntityMaxHealth(h) then
                f.waited = true
                f.dueMs = now + 260
            else
                if NetworkHasControlOfEntity(h) then
                    SetEntityInvincible(h, false)
                    SetEntityProofs(h, false, false, false, false, false, false, false, false)
                    if type(ApplyDamageToPed) == "function" then
                        pcall(ApplyDamageToPed, h, f.dmg, false, f.wep, ownerPed)
                    end
                    if f.dmg >= 1000 and GetEntityHealth(h) > 0 then
                        SetEntityHealth(h, 0)
                    end
                end
                if f.ignite and GetEntityHealth(h) > 0 then
                    pcall(StartEntityFire, h)
                end
                if f.retries > 0 then
                    f.retries = f.retries - 1
                    f.dueMs = now + 260
                else
                    table.remove(Runtime.damagerFollowups, i)
                end
            end
        end
    end
end

local function CollectDamagerTargets(ped, pid, sw, sh)
    local out = {}
    local seen = {}
    local myC = GetEntityCoords(ped)
    local boneId = DamagerBoneIds[State.damagerBone or 1] or 31086
    local maxFov = Clamp(State.damagerFov or 140.0, 5.0, 1000.0)
    local maxDist = Clamp(State.damagerMaxDist or 250.0, 1.0, 1000.0)
    local maxDistSq = maxDist * maxDist

    local function tryAddPed(tPed)
        if not tPed or tPed == 0 or tPed == ped or seen[tPed] or not DoesEntityExist(tPed) then return end
        seen[tPed] = true
        if State.damagerIgnoreDead and (IsEntityDead(tPed) or GetEntityHealth(tPed) <= 0) then return end
        local tc = GetEntityCoords(tPed)
        local dx, dy, dz = myC.x - tc.x, myC.y - tc.y, myC.z - tc.z
        if (dx * dx + dy * dy + dz * dz) > maxDistSq then return end
        if State.damagerVisibleOnly and not HasEntityClearLosToEntity(ped, tPed, 17) then return end
        local bone = GetPedBoneCoords(tPed, boneId, 0.0, 0.0, 0.0)
        if not bone or (bone.x == 0.0 and bone.y == 0.0 and bone.z == 0.0) then bone = tc + vector3(0.0, 0.0, 0.6) end
        local on, sx, sy = World3dToScreen2d(bone.x, bone.y, bone.z)
        if not on or not sx or not sy then return end
        local sDist = math.sqrt(((sx - 0.5) * sw) ^ 2 + ((sy - 0.5) * sh) ^ 2)
        if sDist <= maxFov then
            out[#out + 1] = { ped = tPed, bone = bone, sx = sx, sy = sy, sDist = sDist }
        end
    end

    for _, tPid in ipairs(GetActivePlayers()) do
        if tPid ~= pid then tryAddPed(GetPlayerPed(tPid)) end
    end
    if not State.damagerIgnoreNpcs and type(GetGamePool) == "function" then
        for _, p in ipairs(GetGamePool("CPed") or {}) do
            if not IsPedAPlayer(p) then tryAddPed(p) end
        end
    end

    table.sort(out, function(a, b) return a.sDist < b.sDist end)
    return out
end

local function TickDamager(ped, pid)
    TickDamagerFollowups(ped)
    if not State.damagerEnabled then
        Runtime.damagerDot = nil
        Runtime.damagerPrevDown = false
        Runtime.damagerPending = false
        return
    end

    local sw, sh = Runtime.screenW or 1920, Runtime.screenH or 1080
    Runtime.damagerResH = sh

    local targets = CollectDamagerTargets(ped, pid, sw, sh)
    if #targets == 0 then
        Runtime.damagerDot = nil
        Runtime.damagerPrevDown = false
        Runtime.damagerPending = false
        return
    end

    Runtime.damagerDot = { x = targets[1].sx, y = targets[1].sy }

    if Menu.open or Runtime.listeningBindKey ~= nil or State.freecam then return end

    local fireCode = State.binds.damagerFire
    if not fireCode or fireCode < 0 then return end
    local keyDown = IsControlPressed(0, fireCode) or IsDisabledControlPressed(0, fireCode)
    local justPressed = keyDown and not Runtime.damagerPrevDown
    Runtime.damagerPrevDown = keyDown

    local now = GetGameTimer()
    local minInt = Clamp(State.damagerDelayMs or 400, 50, 5000)
    local trigger = justPressed and ((now - Runtime.damagerLastShotMs) >= minInt)
    if not trigger and not Runtime.damagerPending then return end

    if State.damagerRequireWeapon then
        local _, rawWep = GetCurrentPedWeapon(ped, true)
        if not rawWep or rawWep == 0 or rawWep == GetHashKey("WEAPON_UNARMED") then
            Runtime.damagerPending = false
            return
        end
    end

    Runtime.damagerPending = false
    Runtime.damagerLastShotMs = now
    CreateThread(function()
        if State.damagerMultiTarget then
            for i = 1, math.min(#targets, 12) do
                FireDamagerAtPed(targets[i].ped, targets[i].bone, ped, State.damagerDamage)
            end
        else
            FireDamagerAtPed(targets[1].ped, targets[1].bone, ped, State.damagerDamage)
        end
    end)
end

local function CollectGrandAdminRadar(ped)
    if not State.grandAdminRadar then
        Runtime.admRadarCache = {}
        Runtime.admRadarLastMs = 0
        return nil, ""
    end
    local now = GetGameTimer()
    if (now - (Runtime.admRadarLastMs or 0)) >= 150 then
        Runtime.admRadarLastMs = now
        local myC = GetEntityCoords(ped)
        local admins = {}
        for _, pid in ipairs(GetActivePlayers()) do
            local sid = GetPlayerServerId(pid)
            local tPed = GetPlayerPed(pid)
            local isAdm, isSpec, gId = false, false, 0
            if type(GetStateBagValue) == "function" then
                local ok1, vAdm = pcall(GetStateBagValue, "player:" .. tostring(sid), "rmp:AT_ADMIN")
                local ok2, vReal = pcall(GetStateBagValue, "player:" .. tostring(sid), "rmp:IsRealAdmin")
                local ok3, vFly = pcall(GetStateBagValue, "player:" .. tostring(sid), "rmp:is_in_fly")
                local ok4, vSpec = pcall(GetStateBagValue, "player:" .. tostring(sid), "rmp:in_native_spectate")
                local ok5, vId = pcall(GetStateBagValue, "player:" .. tostring(sid), "rmp:ID")
                if ok1 and vAdm then isAdm = true end
                if ok2 and vReal then isAdm = true end
                if (ok3 and vFly) or (ok4 and vSpec) then isSpec = true end
                if ok5 and tonumber(vId) then gId = tonumber(vId) end
            end
            if isAdm or isSpec then
                local dist = DoesEntityExist(tPed) and #(myC - GetEntityCoords(tPed)) or 0.0
                local idPart = (gId > 0) and string.format("#%d", gId) or string.format("S:%d", sid)
                admins[#admins + 1] = {
                    tag = isSpec and "SPEC/FLY" or "ADMIN",
                    label = string.format("%s (%s)", GetPlayerName(pid) or ("ID " .. tostring(sid)), idPart),
                    dist = string.format("%.0fm", dist),
                    rawDist = dist,
                }
                if #admins >= 8 then break end
            end
        end
        table.sort(admins, function(a, b) return a.rawDist < b.rawDist end)
        local clean = {}
        for i = 1, #admins do
            clean[i] = { tag = admins[i].tag, label = admins[i].label, dist = admins[i].dist }
        end
        Runtime.admRadarCache = clean
    end
    local sigParts = {}
    for i = 1, #Runtime.admRadarCache do
        local a = Runtime.admRadarCache[i]
        sigParts[i] = a.tag .. ":" .. a.label .. ":" .. a.dist
    end
    return (#Runtime.admRadarCache > 0) and Runtime.admRadarCache or nil, table.concat(sigParts, "|")
end

local function BuildKeybindsHudPayload()
    if not State.showKeybindsHud then return nil, "" end
    local rows = {}
    local sigParts = {}
    local activeMap = {
        fly = State.flyMode,
        noclip = State.noclip,
        freecam = State.freecam,
        godmode = State.godmode,
        invisible = State.invisible,
        fastRun = State.fastRun,
        superJump = State.superJump,
        noRagdoll = State.noRagdoll,
        damagerToggle = State.damagerEnabled,
        grandBypass = State.grandAcBypass,
        blackholeAim = Runtime.bhActive,
        vehGod = State.vehGod,
        hornBoost = State.hornBoost,
        shiftBoost = State.shiftBoost,
    }
    for _, b in ipairs(BindEntries) do
        local code = State.binds[b.key]
        if code and code >= 0 then
            local kLbl = GetBindLabel(code)
            local act = activeMap[b.key]
            rows[#rows + 1] = { label = b.label, key = kLbl, active = act }
            sigParts[#sigParts + 1] = kLbl .. ":" .. b.label .. ":" .. tostring(act)
            if #rows >= 14 then break end
        end
    end
    if #rows < 14 and State.customBinds then
        for _, cb in pairs(State.customBinds) do
            if cb and cb.code and cb.code >= 0 then
                local kLbl = GetBindLabel(cb.code)
                local act = (cb.itemKey and type(State[cb.itemKey]) == "boolean") and State[cb.itemKey] or nil
                rows[#rows + 1] = { label = cb.label or cb.id, key = kLbl, active = act }
                sigParts[#sigParts + 1] = kLbl .. ":" .. (cb.label or cb.id) .. ":" .. tostring(act)
                if #rows >= 14 then break end
            end
        end
    end
    return (#rows > 0) and rows or nil, table.concat(sigParts, "|")
end

SendHudState = function(ped, force, nowMs)
    if not duiObj then return end
    local now = nowMs or GetGameTimer()
    local fcActive = (State.freecam == true) and (not Menu.open)
    local dmgOn = (State.damagerEnabled == true)
    local kbOn = (State.showKeybindsHud == true)
    local admOn = (State.grandAdminRadar == true)
    local bpActive = (Runtime.listeningBindKey ~= nil)

    if not force and not fcActive and not dmgOn and not kbOn and not admOn and not bpActive then
        if Runtime.hudAllIdle then return end
        Runtime.hudAllIdle = true
        Runtime.hudSig = "IDLE"
        Runtime.lastHudMs = now
        SendDuiMessage(duiObj, json.encode({
            type = "hud",
            freecam = { active = false },
            damager = { enabled = false },
            keybinds = { show = false },
            adminRadar = { show = false },
            bindPrompt = { active = false },
        }))
        return
    end

    if not force and not fcActive and not dmgOn and not bpActive and (now - (Runtime.lastHudScanMs or 0)) < 90 then
        return
    end
    Runtime.lastHudScanMs = now
    Runtime.hudAllIdle = false

    local ac = Menu.accent
    local total = #FreecamModes
    local sel = Clamp(State.freecamMode or 1, 1, total)
    local prevIdx = ((sel - 2) % total) + 1
    local nextIdx = (sel % total) + 1

    local activeTag = nil
    if fcActive then
        if sel == 1 and Runtime.bhActive then activeTag = "ACTIVE"
        elseif sel == 5 and Runtime.fcMagnet then activeTag = "ON"
        elseif sel == 6 and Runtime.fcMagnetPid then activeTag = "ON"
        elseif sel == 9 and Runtime.fcStackPed ~= 0 then activeTag = "ON"
        elseif sel == 10 and Runtime.fcBlowLoop then activeTag = "LOOP"
        elseif sel == 15 and Runtime.fcAimVeh and Runtime.frozenVehs[Runtime.fcAimVeh] then activeTag = "FROZEN" end
    end

    local fcTarget = nil
    if fcActive and Runtime.fcAimTarget and DoesEntityExist(Runtime.fcAimTarget.ped) then
        fcTarget = string.format("%s [%dm]", Runtime.fcAimTarget.name, Runtime.fcAimTarget.dist)
    elseif fcActive and (sel == 15 or sel == 16) and Runtime.fcAimVeh and DoesEntityExist(Runtime.fcAimVeh) then
        local vName = GetCachedVehModelName(Runtime.fcAimVeh)
        local distM = Runtime.fcPos and math.floor(#(GetEntityCoords(Runtime.fcAimVeh) - Runtime.fcPos)) or 0
        fcTarget = string.format("%s [%dm]", vName, distM)
    end

    local dmgFovOn = dmgOn and (State.damagerDrawFov == true)
    local dmgRainbow = dmgFovOn and (State.damagerRainbowFov == true)
    local dmgDotOn = dmgOn and (State.damagerTargetDot == true) and (Runtime.damagerDot ~= nil)
    local dotX = dmgDotOn and (math.floor(Runtime.damagerDot.x * 1000 + 0.5) / 1000) or 0
    local dotY = dmgDotOn and (math.floor(Runtime.damagerDot.y * 1000 + 0.5) / 1000) or 0

    local kbItems, kbSig = BuildKeybindsHudPayload()
    local admItems, admSig = CollectGrandAdminRadar(ped)

    local bt = Runtime.bindTarget
    local bpFeature = bpActive and (bt and bt.label or Runtime.listeningBindKey) or ""
    local bpCurrent = bpActive and (bt and bt.current or "None") or ""

    local sig = string.format(
        "%d,%d,%d|%s:%d:%s:%s|%s:%s:%s:%.1f:%d:%s:%.3f:%.3f|%s:%s|%s:%s|%s:%s:%s",
        ac.r, ac.g, ac.b,
        tostring(fcActive), sel, tostring(activeTag), tostring(fcTarget),
        tostring(dmgOn), tostring(dmgFovOn), tostring(dmgRainbow), State.damagerFov or 140.0, Runtime.damagerResH or 1080, tostring(dmgDotOn), dotX, dotY,
        tostring(State.showKeybindsHud == true), kbSig,
        tostring(State.grandAdminRadar == true), admSig,
        tostring(bpActive), bpFeature, bpCurrent
    )

    if not force and sig == Runtime.hudSig and not (dmgRainbow and (now - (Runtime.lastHudMs or 0)) >= 50) then
        return
    end

    Runtime.hudSig = sig
    Runtime.lastHudMs = now

    SendDuiMessage(duiObj, json.encode({
        type = "hud",
        accent = { r = ac.r, g = ac.g, b = ac.b },
        freecam = {
            active = fcActive,
            index = sel,
            total = total,
            prev = FreecamModes[prevIdx],
            current = FreecamModes[sel],
            next = FreecamModes[nextIdx],
            statusTag = activeTag,
            target = fcTarget,
        },
        damager = {
            enabled = dmgOn,
            drawFov = dmgFovOn,
            rainbow = dmgRainbow,
            fov = State.damagerFov or 140.0,
            sh = Runtime.damagerResH or 1080,
            dot = dmgDotOn and { x = dotX, y = dotY } or nil,
        },
        keybinds = {
            show = (State.showKeybindsHud == true),
            items = kbItems,
        },
        adminRadar = {
            show = (State.grandAdminRadar == true),
            items = admItems,
        },
        bindPrompt = bpActive and {
            active = true,
            feature = bpFeature,
            current = bpCurrent,
        } or { active = false },
    }))
end

local function TickGrandSync(nowMs)
    if not State.grandAcBypass then return end
    local now = nowMs or GetGameTimer()
    local mask = ComputeGrandBypassMask()
    if mask ~= Runtime.grandLastMask or (now - Runtime.grandLastSyncMs) >= 1500 then
        Runtime.grandLastSyncMs = now
        ApplyGrandBypass(true)
    end
end

local function TickMovement(ped, pid)
    if State.godmode then
        SetEntityInvincible(ped, true)
        SetPlayerInvincible(pid, true)
        Runtime.wasGodmode = true
    elseif Runtime.wasGodmode then
        SetEntityInvincible(ped, false)
        SetPlayerInvincible(pid, false)
        Runtime.wasGodmode = false
    end

    local flying = (State.noclip or State.flyMode) and (not State.freecam)
    if not (State.autoHeal or State.semiGodmode or State.autoArmor or State.infStamina or State.superJump
        or State.noRagdoll or State.antiRagdoll or State.superSlide or flying or Runtime.wasFlightActive) then
        return
    end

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

    if State.noclip and not State.freecam then
        Runtime.wasFlightActive = true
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
    elseif State.flyMode and not State.noclip and not State.freecam then
        Runtime.wasFlightActive = true
        local ent = IsPedInAnyVehicle(ped, false) and GetVehiclePedIsIn(ped, false) or ped
        local camRot = GetGameplayCamRot(2)
        local fwd = RotationToDirection(camRot)
        local rz = math.rad(camRot.z)
        local rgt = vector3(math.cos(rz), math.sin(rz), 0.0)
        local speed = State.flySpeed * 14.0 * (IsControlPressed(0, 21) and 2.2 or 1.0)
        local vx, vy, vz = 0.0, 0.0, 0.15
        if IsControlPressed(0, 32) then vx, vy, vz = vx + fwd.x * speed, vy + fwd.y * speed, vz + fwd.z * speed end
        if IsControlPressed(0, 33) then vx, vy, vz = vx - fwd.x * speed, vy - fwd.y * speed, vz - fwd.z * speed end
        if IsControlPressed(0, 34) then vx, vy = vx - rgt.x * speed, vy - rgt.y * speed end
        if IsControlPressed(0, 35) then vx, vy = vx + rgt.x * speed, vy + rgt.y * speed end
        if IsControlPressed(0, 22) then vz = vz + speed * 0.7 end
        if IsControlPressed(0, 36) then vz = vz - speed * 0.7 end
        SetEntityVelocity(ent, vx, vy, vz)
    elseif Runtime.wasFlightActive and not State.freecam then
        Runtime.wasFlightActive = false
        local ent = IsPedInAnyVehicle(ped, false) and GetVehiclePedIsIn(ped, false) or ped
        if IsEntityPositionFrozen(ent) and not Runtime.fcBusy and not Runtime.bhBusy then
            FreezeEntityPosition(ent, false)
            SetEntityCollision(ent, true, true)
        end
    end
end

local function TickVehicles(ped)
    local anyVehCheat = State.vehGod or State.vehAutoRepair or State.hornBoost or State.shiftBoost
        or State.vehicleJump or State.engineBoost or State.instantBrake or State.autoFlip
        or State.flyVehicle or State.rainbowPaint
    if not anyVehCheat and not Runtime.wasVehGod then return end
    if not IsPedInAnyVehicle(ped, false) then return end
    local veh = GetVehiclePedIsIn(ped, false)
    if State.vehGod then
        SetEntityInvincible(veh, true)
        SetVehicleCanBeVisiblyDamaged(veh, false)
        Runtime.wasVehGod = true
    elseif Runtime.wasVehGod then
        SetEntityInvincible(veh, false)
        SetVehicleCanBeVisiblyDamaged(veh, true)
        Runtime.wasVehGod = false
    end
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

local function TickWeapons(ped, pid)
    if State.oneShot then
        if not Runtime.wasOneShot then Runtime.wasOneShot = true end
        SetPlayerWeaponDamageModifier(pid, 100.0)
    elseif Runtime.wasOneShot then
        SetPlayerWeaponDamageModifier(pid, 1.0)
        Runtime.wasOneShot = false
    end

    local hasWepMod = State.infAmmo or State.infClip or State.explosiveAmmo or State.fireAmmo
        or State.rapidFire or State.invisibleWeapon or State.deleteGun or State.teleportGun
        or State.explosionGun or State.gravityGun or State.vehicleGun or State.pedGun
    if hasWepMod then
        local _, weap = GetCurrentPedWeapon(ped, true)
        if weap ~= 0 then
            if State.infAmmo then SetPedInfiniteAmmo(ped, true, weap) end
            if State.infClip then SetPedInfiniteAmmoClip(ped, true) end
            if State.explosiveAmmo then SetExplosiveAmmoThisFrame(pid) end
            if State.fireAmmo then SetFireAmmoThisFrame(pid) end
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
    end

    if State.eyesRocket and not State.freecam and IsControlJustPressed(0, 38) then
        local camC = GetGameplayCamCoord()
        local dir = RotationToDirection(GetGameplayCamRot(2))
        local target = vector3(camC.x + dir.x * 120.0, camC.y + dir.y * 120.0, camC.z + dir.z * 120.0)
        local startC = GetPedBoneCoords(ped, 31086, 0.0, 0.4, 0.0)
        ShootSingleBulletBetweenCoords(startC.x, startC.y, startC.z, target.x, target.y, target.z, 250, true, GetHashKey("WEAPON_RPG"), ped, true, false, 1000.0)
    end

    if State.holdVehicleInHand then
        if IsControlJustPressed(0, 246) then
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
end

local function TickVisualsAndEsp(ped, pid)
    local espPlayers = State.espBoxes or State.espSkeleton or State.espNames or State.espDistance or State.espHealth or State.espLines
    local snapPid = State.playerTargetSnapline and (Runtime.hoveredPlayerPid or State.selectedPlayer) or nil
    local hasSnap = (snapPid ~= nil and snapPid ~= pid)
    if not (State.crosshair and not State.freecam)
        and not State.lockTime
        and not (State.fovOverride or Runtime.customCam)
        and not espPlayers
        and not hasSnap
        and not State.espVehicles then
        return
    end

    local ac = Menu.accent
    if State.crosshair and not State.freecam then
        DrawRect(0.5, 0.5, 0.008, 0.002, ac.r, ac.g, ac.b, 255)
        DrawRect(0.5, 0.5, 0.0015, 0.014, ac.r, ac.g, ac.b, 255)
    end
    if State.lockTime then NetworkOverrideClockTime(math.floor(State.timeHour), 0, 0) end

    if State.fovOverride and not State.freecam then
        if not Runtime.customCam then Runtime.customCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true) end
        SetCamCoord(Runtime.customCam, GetGameplayCamCoord())
        SetCamRot(Runtime.customCam, GetGameplayCamRot(2), 2)
        SetCamFov(Runtime.customCam, State.customFov)
        RenderScriptCams(true, false, 0, true, false)
    elseif Runtime.customCam then
        RenderScriptCams(false, false, 0, true, false)
        DestroyCam(Runtime.customCam, false)
        Runtime.customCam = nil
    end

    local myC = nil
    if espPlayers then
        myC = GetEntityCoords(ped)
        local maxRange = State.espRange or 300.0
        local maxSq = maxRange * maxRange
        local needBox = State.espBoxes or State.espHealth
        for _, tPid in ipairs(GetActivePlayers()) do
            if tPid ~= pid then
                local tPed = GetPlayerPed(tPid)
                if tPed ~= 0 and DoesEntityExist(tPed) and not IsEntityDead(tPed) then
                    local tC = GetEntityCoords(tPed)
                    local dx, dy, dz = myC.x - tC.x, myC.y - tC.y, myC.z - tC.z
                    local dSq = dx * dx + dy * dy + dz * dz
                    if dSq <= maxSq then
                        local onScreen, sx, sy = World3dToScreen2d(tC.x, tC.y, tC.z + 0.95)
                        if onScreen then
                            local boxH, boxW, cx, cy = 0.05, 0.022, sx, sy
                            if needBox then
                                local _, _, by = World3dToScreen2d(tC.x, tC.y, tC.z - 0.95)
                                boxH = math.max(0.03, math.abs(by - sy))
                                boxW = boxH * 0.45
                                cy = (sy + by) * 0.5
                            end
                            if State.espBoxes then
                                DrawRect(cx, cy - boxH * 0.5, boxW, 0.0015, ac.r, ac.g, ac.b, 255)
                                DrawRect(cx, cy + boxH * 0.5, boxW, 0.0015, ac.r, ac.g, ac.b, 255)
                                DrawRect(cx - boxW * 0.5, cy, 0.0012, boxH, ac.r, ac.g, ac.b, 255)
                                DrawRect(cx + boxW * 0.5, cy, 0.0012, boxH, ac.r, ac.g, ac.b, 255)
                            end
                            if State.espSkeleton then
                                for bi = 1, #ESP_BONE_PAIRS do
                                    local pair = ESP_BONE_PAIRS[bi]
                                    local b1 = GetPedBoneCoords(tPed, pair[1], 0.0, 0.0, 0.0)
                                    local b2 = GetPedBoneCoords(tPed, pair[2], 0.0, 0.0, 0.0)
                                    DrawLine(b1.x, b1.y, b1.z, b2.x, b2.y, b2.z, ac.r, ac.g, ac.b, 235)
                                end
                            end
                            if State.espHealth then
                                local hp = math.max(0, GetEntityHealth(tPed) - 100)
                                local maxHp = math.max(1, GetEntityMaxHealth(tPed) - 100)
                                local ratio = math.min(1.0, hp / maxHp)
                                DrawRect(cx - boxW * 0.5 - 0.004, cy, 0.002, boxH, 20, 20, 20, 200)
                                DrawRect(cx - boxW * 0.5 - 0.004, cy + (boxH * (1 - ratio)) * 0.5, 0.002, boxH * ratio, 50, 220, 80, 255)
                            end
                            if State.espNames or State.espDistance then
                                local nameStr = State.espNames and (State.streamerMode and ("Player #" .. GetPlayerServerId(tPid)) or (GetPlayerName(tPid) or "Player")) or nil
                                local distStr = State.espDistance and string.format("[%.0fm]", math.sqrt(dSq)) or nil
                                local labelTxt = (nameStr and distStr) and (nameStr .. " " .. distStr) or (nameStr or distStr)
                                if labelTxt then DrawText3D(tC.x, tC.y, tC.z + 1.1, labelTxt, 255, 255, 255) end
                            end
                            if State.espLines then DrawLine(myC.x, myC.y, myC.z, tC.x, tC.y, tC.z, ac.r, ac.g, ac.b, 200) end
                        end
                    end
                end
            end
        end
    end

    if hasSnap and NetworkIsPlayerActive(snapPid) then
        local tPed = GetPlayerPed(snapPid)
        if tPed ~= 0 and DoesEntityExist(tPed) then
            myC = myC or GetEntityCoords(ped)
            local tC = GetEntityCoords(tPed)
            local dist = #(myC - tC)
            DrawLine(myC.x, myC.y, myC.z, tC.x, tC.y, tC.z, ac.r, ac.g, ac.b, 255)
            pcall(DrawMarker, 2, tC.x, tC.y, tC.z + 1.45, 0.0, 0.0, 0.0, 180.0, 0.0, 0.0, 0.32, 0.32, 0.32, ac.r, ac.g, ac.b, 220, true, true, 2, false, nil, nil, false)
            local nm = State.streamerMode and ("Player #" .. GetPlayerServerId(snapPid)) or (GetPlayerName(snapPid) or "Target")
            DrawText3D(tC.x, tC.y, tC.z + 1.05, string.format("[TARGET] %s [%.0fm]", nm, dist), ac.r, ac.g, ac.b)
        end
    end

    if State.espVehicles then
        myC = myC or GetEntityCoords(ped)
        local myVeh = IsPedInAnyVehicle(ped, false) and GetVehiclePedIsIn(ped, false) or 0
        local maxRange = State.espRange or 300.0
        local maxSq = maxRange * maxRange
        local pool = (type(GetGamePool) == "function") and (GetGamePool("CVehicle") or {}) or GetVehiclesPool()
        for i = 1, #pool do
            local v = pool[i]
            if v ~= myVeh and v ~= 0 and DoesEntityExist(v) then
                local vc = GetEntityCoords(v)
                local dx, dy, dz = myC.x - vc.x, myC.y - vc.y, myC.z - vc.z
                local dSq = dx * dx + dy * dy + dz * dz
                if dSq <= maxSq then
                    DrawText3D(vc.x, vc.y, vc.z + 1.0, string.format("%s [%.0fm]", GetCachedVehModelName(v), math.sqrt(dSq)), 120, 200, 255)
                end
            end
        end
    end
end

local function TickProtections(ped)
    if not (State.hideHud or State.forceRadar or State.antiAfk or State.antiTaze or State.antiFreeze
        or State.antiFire or State.antiExplosion or State.antiAttach or State.antiParticle or Runtime.wasAntiExplosion) then
        return
    end
    if State.hideHud then HideHudAndRadarThisFrame() end
    if State.forceRadar then DisplayRadar(true) end
    if State.antiAfk then ResetPedMovementClipset(ped, 0.0) end
    if State.antiTaze and IsPedBeingStunned(ped, 0) then ClearPedTasksImmediately(ped) end
    if State.antiFreeze then FreezeEntityPosition(ped, false) end
    if State.antiFire and IsEntityOnFire(ped) then StopEntityFire(ped) end
    if State.antiExplosion then
        SetEntityProofs(ped, false, true, true, false, false, false, false, false)
        Runtime.wasAntiExplosion = true
    elseif Runtime.wasAntiExplosion then
        SetEntityProofs(ped, false, false, false, false, false, false, false, false)
        Runtime.wasAntiExplosion = false
    end
    if State.antiAttach and IsEntityAttached(ped) then DetachEntity(ped, true, false) end
    if State.antiParticle then RemoveParticleFxInRange(GetEntityCoords(ped), 15.0) end
end

-- Inject Auto-Loader Sequence (displays loading bar, then auto-opens menu cleanly)
CreateThread(function()
    local steps = {
        { delay = 300, pct = 22, msg = "Injecting Phantom runtime..." },
        { delay = 380, pct = 48, msg = "Initializing hooks & bypass..." },
        { delay = 400, pct = 76, msg = "Syncing config & binds..." },
        { delay = 350, pct = 100, msg = "Ready — Opening Phantom" },
    }
    local mKey = Keybinds[Menu.keybindIndex] and Keybinds[Menu.keybindIndex].label or "F5"
    local waitMs = 0
    while Running and duiObj and type(IsDuiAvailable) == "function" and not IsDuiAvailable(duiObj) and waitMs < 4500 do
        Wait(50)
        waitMs = waitMs + 50
    end
    Wait(140)
    for _, s in ipairs(steps) do
        if not Running or not Menu.loaderActive then break end
        if duiObj then
            SendDuiMessage(duiObj, json.encode({
                type = "loader",
                show = true,
                progress = s.pct,
                status = s.msg,
                menuKey = mKey,
                accent = Menu.accent,
            }))
        end
        Wait(s.delay)
    end
    if not Running then return end
    if Menu.loaderActive then
        Menu.loaderActive = false
        if duiObj then
            SendDuiMessage(duiObj, json.encode({ type = "loader", show = false, progress = 100, status = "Ready" }))
        end
        Wait(180)
        if not Running then return end
        Menu.open = true
        SendMenuState()
        SendHudState(PlayerPedId(), true)
        if Menu.sounds then PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", true) end
        Notify("PHANTOM loaded | " .. mKey .. ": Menu | F9: Bind")
    else
        SendMenuState()
        SendHudState(PlayerPedId(), true)
    end
end)

CreateThread(function()
    if Runtime.configsLoadedHooksPending and ApplyLoadedConfigEffects then
        Runtime.configsLoadedHooksPending = false
        pcall(ApplyLoadedConfigEffects)
    end
    while Running do
        Wait(0)
        local nowMs = GetGameTimer()
        local ped = PlayerPedId()
        local pid = PlayerId()

        if (nowMs - (Runtime.screenLastCheckMs or 0)) >= 1500 then
            Runtime.screenLastCheckMs = nowMs
            if type(GetActiveScreenResolution) == "function" then
                local ax, ay = GetActiveScreenResolution()
                if ax and ay and ax > 0 and ay > 0 then
                    Runtime.screenW, Runtime.screenH = ax, ay
                end
            end
        end

        TickMenuAndBinds(ped, pid, nowMs)
        TickMovement(ped, pid)
        TickFreecam(ped, pid)
        TickBlackHole()
        TickDamager(ped, pid)
        TickVehicles(ped)
        TickWeapons(ped, pid)
        TickVisualsAndEsp(ped, pid)
        TickPerformance(ped, nowMs)
        TickProtections(ped)
        TickGrandSync(nowMs)

        if next(Runtime.frozenVehs) ~= nil and (nowMs - (Runtime.frozenLastTickMs or 0)) >= 120 then
            Runtime.frozenLastTickMs = nowMs
            for fv, hPos in pairs(Runtime.frozenVehs) do
                if not fv or not DoesEntityExist(fv) then
                    Runtime.frozenVehs[fv] = nil
                else
                    pcall(NetworkRequestControlOfEntity, fv)
                    if #(GetEntityCoords(fv) - hPos) > 0.05 then
                        pcall(SetEntityCoordsNoOffset, fv, hPos.x, hPos.y, hPos.z, false, false, false)
                    end
                    pcall(SetEntityVelocity, fv, 0.0, 0.0, 0.0)
                    pcall(FreezeEntityPosition, fv, true)
                end
            end
        end

        SendHudState(ped, false, nowMs)

        local hudVisible = Menu.loaderActive
            or (Runtime.listeningBindKey ~= nil)
            or State.freecam
            or State.showKeybindsHud
            or State.grandAdminRadar
            or (State.damagerEnabled and (State.damagerDrawFov or (State.damagerTargetDot and Runtime.damagerDot ~= nil)))
        if duiObj and (Menu.open or Menu.watermark or hudVisible) then
            DrawSprite(DUI_TXD, DUI_TEX, 0.5, 0.5, 1.0, 1.0, 0.0, 255, 255, 255, 255)
        end
    end
end)

ShutdownPhantom = function()
    if not Running then return end
    Running = false
    Menu.open = false
    Menu.watermark = false
    Menu.loaderActive = false
    Runtime.listeningBindKey = nil
    Runtime.bindTarget = nil
    Runtime.hoveredPlayerPid = nil
    Runtime.cachedMenuItems = nil
    Runtime.cachedMenuPage = nil
    Runtime.activeFixedBinds = {}
    Runtime.activeCustomBinds = {}
    if Runtime.unloadEvt then
        pcall(RemoveEventHandler, Runtime.unloadEvt)
        Runtime.unloadEvt = nil
    end
    ResetFpsSettings()
    State.freecam = false
    State.godmode = false
    State.noclip = false
    State.flyMode = false
    State.invisible = false
    State.fastRun = false
    State.superJump = false
    State.noRagdoll = false
    State.vehGod = false
    State.damagerEnabled = false
    State.showKeybindsHud = false
    State.grandAdminRadar = false
    local ped = PlayerPedId()
    StopFreecam(ped)
    StopBlackHole()
    ClearLocalOnlyPed()
    if Runtime.customCam then
        RenderScriptCams(false, false, 0, true, false)
        if DoesCamExist(Runtime.customCam) then DestroyCam(Runtime.customCam, false) end
        Runtime.customCam = nil
    end
    if State.heldVehicle and DoesEntityExist(State.heldVehicle) then
        DetachEntity(State.heldVehicle, true, true)
        State.heldVehicle = nil
    end
    for fv, _ in pairs(Runtime.frozenVehs) do
        if fv and DoesEntityExist(fv) then
            pcall(FreezeEntityPosition, fv, false)
        end
    end
    Runtime.frozenVehs = {}
    if ped and DoesEntityExist(ped) then
        FreezeEntityPosition(ped, false)
        SetEntityCollision(ped, true, true)
        SetEntityInvincible(ped, false)
        SetEntityProofs(ped, false, false, false, false, false, false, false, false)
        SetPedCanRagdoll(ped, true)
        SetEntityVisible(ped, true, false)
    end
    SetPlayerInvincible(PlayerId(), false)
    SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
    pcall(ClearTimecycleModifier)
    pcall(ClearExtraTimecycleModifier)
    if State.grandAcBypass then
        pcall(ApplyGrandBypass, false)
    end
    if duiObj then
        pcall(SendDuiMessage, duiObj, json.encode({ type = "loader", show = false, progress = 100 }))
        pcall(SendDuiMessage, duiObj, json.encode({ type = "render", open = false, watermark = false }))
        pcall(SendDuiMessage, duiObj, json.encode({
            type = "hud",
            freecam = { active = false },
            damager = { enabled = false },
            keybinds = { show = false },
            adminRadar = { show = false },
            bindPrompt = { active = false },
        }))
        pcall(DestroyDui, duiObj)
        duiObj = nil
    end
    if _G.__PhantomAsciStop == ShutdownPhantom then
        _G.__PhantomAsciStop = nil
    end
end

_G.__PhantomAsciStop = ShutdownPhantom
Runtime.unloadEvt = AddEventHandler("__phantom_asci:unload", function(newTag)
    if newTag ~= InstanceTag and ShutdownPhantom then
        pcall(ShutdownPhantom)
    end
end)
