---@alias WeaponSlot "primary"|"secondary"|"melee"|"grenade"

---@class WeaponDef
---@field id string
---@field slot WeaponSlot
---@field name string
---@field icon string? Material path relative to materials/
---@field model string? Model path to precache

---@class Loadout
---@field primary string Weapon id, empty string if unset
---@field secondary string
---@field melee string
---@field grenade string

---@class Player
---@field ZP_Loadout Loadout? Current loadout chosen this session or loaded from SQL
---@field ZP_LoadoutNext number? CurTime value before which new requests are ignored

util.AddNetworkString( "ZPLoadout" )

---@type string
local WEAPONS_DIR = "data_static/zp/weapons/"
---@type WeaponSlot[]
local SLOTS = { "primary", "secondary", "melee", "grenade" }
---@type integer Maximum net message size in bits (net.Receive len unit)
local MAX_MSG_BITS = 2048 * 8
---@type boolean Prints debug output to the server console
local DEBUG = true
---@type boolean Gives the loadout at once when a player with a living body picks it
local APPLY_IMMEDIATELY = true
---@type number Seconds between requests from one player
local COOLDOWN = 0.5

---@type table<WeaponSlot, table<string, WeaponDef>>
local WEAPONS_BY_SLOT = {}
for _, slot in ipairs( SLOTS ) do
    WEAPONS_BY_SLOT[ slot ] = {}
end

---@type string
local ICON_DIR = "materials/zp/icons/"
---@type string
local DEFAULT_ICON = "materials/zp/icons/default.png"

---@type table<string, boolean>
local precached = {}

--- Precaches a resource once: models via PrecacheModel, materials via resource.AddFile.
---@param kind "model"|"material"
---@param path string?
local function precache( kind, path )
    if not isstring( path ) or path == "" or precached[ path ] then return end
    precached[ path ] = true

    if kind == "model" then
        util.PrecacheModel( path )
        return
    end

    local full = "materials/" .. path
    if file.Exists( full, "GAME" ) then
        resource.AddFile( full )
    end
end

--- Adds the default icon and every PNG in ICON_DIR to the download list.
local function precacheIcons()
    if file.Exists( DEFAULT_ICON, "GAME" ) then
        resource.AddFile( DEFAULT_ICON )
    end

    for _, fname in ipairs( file.Find( ICON_DIR .. "*.png", "GAME" ) or {} ) do
        resource.AddFile( ICON_DIR .. fname )
    end
end

--- Prints a debug message when DEBUG is enabled.
---@param ... any
local function dbg( ... )
    if DEBUG then print( "[ZP Loadout]", ... ) end
end

--- Reads every weapon JSON file, fills WEAPONS_BY_SLOT and precaches optional assets.
local function loadWeapons()
    for _, slot in ipairs( SLOTS ) do
        WEAPONS_BY_SLOT[ slot ] = {}
    end

    for _, fname in ipairs( file.Find( WEAPONS_DIR .. "*.json", "GAME" ) or {} ) do
        local raw = file.Read( WEAPONS_DIR .. fname, "GAME" )
        local data = raw and raw ~= "" and util.JSONToTable( raw )

        if istable( data ) then
            for _, w in ipairs( data ) do
                if istable( w ) and isstring( w.id ) and isstring( w.slot ) and WEAPONS_BY_SLOT[ w.slot ] then
                    WEAPONS_BY_SLOT[ w.slot ][ w.id ] = {
                        id = w.id,
                        slot = w.slot,
                        name = w.name or w.id,
                    }

                    precache( "material", w.icon )
                    precache( "model", w.model )
                end
            end
        else
            ErrorNoHalt( "[ZP Loadout] Некорректный JSON оружия: " .. fname .. "\n" )
        end
    end
end

precacheIcons()
loadWeapons()
hook.Add( "InitPostEntity", "ZP.Loadout.Reload", loadWeapons )

---@type Loadout
local DEFAULT_LOADOUT = {
    primary = "weapon_ff_akm",
    secondary = "weapon_ff_dual_beretta_92s",
    melee = "weapon_ff_knife",
    grenade = "weapon_ff_hegrenade",
}

--- Returns true when the round state allows changing the loadout.
---@return boolean
local function canChangeLoadout()
    local state = RoundManager:GetRoundState()

    return state == ROUND_WAITING_PLAYERS
        or state == ROUND_CHOOSING_ZOMBIES
        or state == ROUND_RESTARTING
        or state == ZOMBIES_WIN
        or state == HUMANS_WIN
        or state == ROUND_DRAW
end

--- Checks that a weapon id exists in the list of the given slot.
---@param id string
---@param slot WeaponSlot
---@return boolean
local function isValidWeapon( id, slot )
    return WEAPONS_BY_SLOT[ slot ][ id ] ~= nil
end

--- Strips the player's weapons and gives the saved loadout, using defaults for empty slots.
--- Only applies to TEAM_HUMANS.
---@param pl Player
local function giveLoadout( pl )
    if pl:Team() ~= TEAM_HUMANS then
        dbg( pl:Nick(), "не в TEAM_HUMANS (team = " .. tostring( pl:Team() ) .. "), выдача пропущена" )
        return
    end

    local loadout = pl.ZP_Loadout or {}

    pl:StripWeapons()

    for _, slot in ipairs( SLOTS ) do
        local id = loadout[ slot ]
        if id == nil or id == "" then
            id = DEFAULT_LOADOUT[ slot ]
        end

        if id and id ~= "" and isValidWeapon( id, slot ) then
            local wep = pl:Give( id )
            dbg( pl:Nick(), slot, id, IsValid( wep ) and "выдано" or "ОШИБКА выдачи" )
        end
    end
end

---@type string
local DB_TABLE = "zp_loadouts_acc"

--- Creates the SQLite table if it does not exist.
local function initDB()
    local ok = sql.Query( "CREATE TABLE IF NOT EXISTS " .. DB_TABLE .. " ("
        .. "accountid INTEGER PRIMARY KEY, "
        .. "primary_wep TEXT, "
        .. "secondary_wep TEXT, "
        .. "melee_wep TEXT, "
        .. "grenade_wep TEXT)" )

    if ok == false then
        ErrorNoHalt( "[ZP Loadout] Ошибка создания таблицы: " .. tostring( sql.LastError() ) .. "\n" )
    end
end

initDB()

--- Returns the Steam AccountID, or nil for bots and unauthenticated players.
---@param pl Player
---@return integer?
local function getAccountID( pl )
    local id = pl:AccountID()
    if not id or id == 0 then return nil end

    return id
end

--- Writes the player's loadout to SQLite (REPLACE).
---@param pl Player
local function saveLoadoutDB( pl )
    local loadout = pl.ZP_Loadout
    local accountid = getAccountID( pl )
    if not loadout or not accountid then return end

    local query = "REPLACE INTO " .. DB_TABLE .. " (accountid, primary_wep, secondary_wep, melee_wep, grenade_wep) VALUES ("
        .. tostring( accountid ) .. ", "
        .. sql.SQLStr( loadout.primary or "" ) .. ", "
        .. sql.SQLStr( loadout.secondary or "" ) .. ", "
        .. sql.SQLStr( loadout.melee or "" ) .. ", "
        .. sql.SQLStr( loadout.grenade or "" ) .. ")"

    if sql.Query( query ) == false then
        ErrorNoHalt( "[ZP Loadout] Ошибка сохранения: " .. tostring( sql.LastError() ) .. "\n" )
    end
end

--- Reads the player's loadout from SQLite and validates each slot.
--- Does not overwrite a loadout already chosen this session.
---@param pl Player
local function loadLoadoutDB( pl )
    local accountid = getAccountID( pl )
    if not accountid then return end

    local row = sql.QueryRow( "SELECT primary_wep, secondary_wep, melee_wep, grenade_wep FROM "
        .. DB_TABLE .. " WHERE accountid = " .. tostring( accountid ) .. " LIMIT 1" )

    if row == false then
        ErrorNoHalt( "[ZP Loadout] Ошибка чтения: " .. tostring( sql.LastError() ) .. "\n" )
        return
    end

    if not istable( row ) then return end

    local loadout = {}
    local used = {}
    local values = { primary = row.primary_wep, secondary = row.secondary_wep, melee = row.melee_wep, grenade = row.grenade_wep }

    for _, slot in ipairs( SLOTS ) do
        local id = values[ slot ] or ""
        if id ~= "" and isValidWeapon( id, slot ) and not used[ id ] then
            loadout[ slot ] = id
            used[ id ] = true
        else
            loadout[ slot ] = ""
        end
    end

    if pl.ZP_Loadout == nil then
        pl.ZP_Loadout = loadout
        dbg( pl:Nick(), "набор загружен из SQLite" )
    end
end

--- Handles a loadout request from the client.
--- Reads four strings (primary, secondary, melee, grenade) in fixed order.
---@param len integer Message length in bits
---@param pl Player
net.Receive( "ZPLoadout", function( len, pl )
    if len >= MAX_MSG_BITS then return end
    if not IsValid( pl ) then return end

    local now = CurTime()
    if ( pl.ZP_LoadoutNext or 0 ) > now then return end
    pl.ZP_LoadoutNext = now + COOLDOWN

    if not canChangeLoadout() then
        dbg( pl:Nick(), "смена набора запрещена в текущем раунде" )
        return
    end

    local loadout = {}
    local used = {}

    for _, slot in ipairs( SLOTS ) do
        local id = net.ReadString()

        if id ~= "" and isValidWeapon( id, slot ) and not used[ id ] then
            loadout[ slot ] = id
            used[ id ] = true
        else
            loadout[ slot ] = ""
        end
    end

    pl.ZP_Loadout = loadout
    saveLoadoutDB( pl )
    dbg( pl:Nick(), "набор получен:", loadout.primary, loadout.secondary, loadout.melee, loadout.grenade )

    if APPLY_IMMEDIATELY and pl:Alive() then
        giveLoadout( pl )
    end
end )

--- Schedules the loadout give shortly after spawn, so the gamemode can set team and weapons first.
---@param pl Player
hook.Add( "PlayerSpawn", "ZP.Loadout.Give", function( pl )
    timer.Simple( 0.1, function()
        if not IsValid( pl ) or not pl:Alive() then return end

        if pl:Team() ~= TEAM_HUMANS then return end

        giveLoadout( pl )
    end )
end )

--- Loads the saved loadout when a player first spawns.
---@param pl Player
hook.Add( "PlayerInitialSpawn", "ZP.Loadout.Load", function( pl )
    loadLoadoutDB( pl )
end )

--- Clears per-player loadout data.
---@param pl Player
hook.Add( "PlayerDisconnected", "ZP.Loadout.Cleanup", function( pl )
    pl.ZP_Loadout = nil
    pl.ZP_LoadoutNext = nil
end )
