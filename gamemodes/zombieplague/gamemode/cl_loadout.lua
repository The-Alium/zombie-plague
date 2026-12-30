---@type ash.ui
local ash_ui = _G.ash_ui

---@type ash.ui.falcon
local falcon = _G.falcon

---@type fun(name: string, struct: table): ash.falcon.frame
local root = falcon.root
---@type fun(struct: table?): ash.falcon.panel
local panel = falcon.panel
---@type fun(struct: table?): ash.falcon.label
local label = falcon.label
---@type fun(struct: table?): ash.falcon.scroll
local scroll = falcon.scroll
---@type fun(value: any): ash.ui.falcon.State
local state = falcon.State
---@type fun(struct: table?): ash.falcon.image
local image = falcon.image

do
    local list = {
        { "frontfire.loadout.title", "2.6vmin", 600 },
        { "frontfire.loadout.header", "2.2vmin", 600 },
        { "frontfire.loadout.set", "2.4vmin", 600 },
        { "frontfire.loadout.slot", "1.8vmin", 500 },
        { "frontfire.loadout.weapon", "1.9vmin", 600 },
        { "frontfire.loadout.btn", "2.0vmin", 600 },
        { "frontfire.loadout.hint", "1.6vmin", 500 },
        { "frontfire.loadout.time", "2.2vmin", 600 },
    }
    for _, d in ipairs( list ) do
        ash_ui.font( d[ 1 ], {
            font = "Inter",
            extended = true,
            size = d[ 2 ],
            weight = d[ 3 ],
            antialias = true,
        })
    end
end

---@alias WeaponSlot "primary"|"secondary"|"melee"|"grenade"

---@class WeaponDef
---@field id string Weapon class name, e.g. "weapon_ff_akm"
---@field name string Display name
---@field slot WeaponSlot
---@field icon string? Material path relative to materials/, optional

---@class LoadoutSet
---@field name string
---@field primary string Weapon id, empty string if unset
---@field secondary string
---@field melee string
---@field grenade string

---@type string
local WEAPONS_DIR = "data_static/zp/weapons/"

--- Reads every *.json file in WEAPONS_DIR. Each file is an array of weapon entries.
---@return WeaponDef[]
local function loadWeapons()
    local list = {}
    local files = file.Find( WEAPONS_DIR .. "*.json", "GAME" )

    for _, fname in ipairs( files or {} ) do
        local raw = file.Read( WEAPONS_DIR .. fname, "GAME" )
        if raw and raw ~= "" then
            local ok, data = pcall( util.JSONToTable, raw )
            if ok and istable( data ) then
                for _, w in ipairs( data ) do
                    if istable( w ) and w.id and w.slot then
                        list[ #list + 1 ] = {
                            id = w.id,
                            name = w.name or w.id,
                            slot = w.slot,
                            icon = w.icon,
                        }
                    end
                end
            else
                ErrorNoHalt( "[FrontFire] Некорректный JSON оружия: " .. fname .. "\n" )
            end
        end
    end

    return list
end

---@type WeaponDef[]
local WEAPONS = loadWeapons()

---@type WeaponSlot[]
local SLOT_ORDER = { "primary", "secondary", "melee", "grenade" }
---@type table<WeaponSlot, string>
local SLOT_LABEL = {
    primary = "Primary",
    secondary = "Secondary",
    melee = "Melee",
    grenade = "Grenade",
}

---@type string
local DEFAULT_ICON = "zp/icons/default.png"

--- Returns the icon material path for a weapon, or DEFAULT_ICON if missing.
---@param w WeaponDef?
---@return string
local function iconFor( w )
    local p = w and w.icon
    if not p or p == "" or not file.Exists( "materials/" .. p, "GAME" ) then
        return DEFAULT_ICON
    end
    return p
end

--- Creates an icon panel for the given material path.
---@param path string
---@return ash.falcon.image
local function makeIcon( path )
    return image {}
        :setSize { width = "6vmin", height = "4.5vmin" }
        :setImage( path )
        :mouseInput( false )
end

--- Warms up the default icon and every weapon icon material.
local function precacheIcons()
    Material( DEFAULT_ICON )
    for _, w in ipairs( WEAPONS ) do
        Material( iconFor( w ) )
    end
end
precacheIcons()

--- Finds a weapon definition by id.
---@param id string
---@return WeaponDef?
local function getWeapon( id )
    for _, w in ipairs( WEAPONS ) do
        if w.id == id then return w end
    end
end

--- Returns all weapons belonging to a slot.
---@param slot WeaponSlot
---@return WeaponDef[]
local function weaponsForSlot( slot )
    local t = {}
    for _, w in ipairs( WEAPONS ) do
        if w.slot == slot then t[ #t + 1 ] = w end
    end
    return t
end

---@type string
local SAVE_PATH = "zp/loadouts.json"

---@type LoadoutSet[]
local DEFAULT_SETS = {
    {
        name = "Set #1(1)",
        primary = "weapon_ff_akm",
        secondary = "weapon_ff_dual_beretta_92s",
        melee = "weapon_ff_knife",
        grenade = "weapon_ff_hegrenade",
    },
    {
        name = "Set #2(2)",
        primary = "weapon_ff_mp5a3",
        secondary = "weapon_ff_usp45",
        melee = "weapon_ff_knife",
        grenade = "weapon_ff_flashbang",
    },
    {
        name = "Set #3(3)",
        primary = "weapon_ff_p90",
        secondary = "weapon_ff_deagle",
        melee = "weapon_ff_knife",
        grenade = "weapon_ff_smokegrenade",
    },
}

--- Loads the saved sets, falling back to DEFAULT_SETS.
---@return LoadoutSet[]
local function loadSets()
    if not file.Exists( SAVE_PATH, "DATA" ) then
        return table.Copy( DEFAULT_SETS )
    end
    local raw = file.Read( SAVE_PATH, "DATA" )
    if not raw or raw == "" then return table.Copy( DEFAULT_SETS ) end
    local ok, data = pcall( util.JSONToTable, raw )
    if not ok or not istable( data ) or #data < 1 then
        return table.Copy( DEFAULT_SETS )
    end
    return data
end

--- Writes the sets to SAVE_PATH as JSON.
---@param sets LoadoutSet[]
local function saveSets( sets )
    file.CreateDir( "zp" )
    file.Write( SAVE_PATH, util.TableToJSON( sets, true ) )
end

---@type LoadoutSet[]
local setsData = loadSets()

---@type ash.ui.falcon.State
local activeSetIndex = state( 1 )
---@type ash.ui.falcon.State
local editSlot = state( nil )
---@type ash.ui.falcon.State
local remainingTime = state( 80 )

---@type table<integer, table<string, ash.ui.falcon.State>>
local setStates = {}
for i = 1, 3 do
    local s = setsData[ i ] or DEFAULT_SETS[ i ]
    setStates[ i ] = {
        name = state( s.name or ( "Set #" .. i ) ),
        primary = state( s.primary or "" ),
        secondary = state( s.secondary or "" ),
        melee = state( s.melee or "" ),
        grenade = state( s.grenade or "" ),
    }
end

--- Stores a weapon in a set, updates its state and saves to disk.
---@param setIdx integer
---@param slot WeaponSlot
---@param weaponId string
local function applyWeapon( setIdx, slot, weaponId )
    if not setsData[ setIdx ] then return end
    setsData[ setIdx ][ slot ] = weaponId
    setStates[ setIdx ][ slot ]:set( weaponId )
    saveSets( setsData )
end

---@type Color
local col_bg         = Color( 12, 12, 14, 180 )
---@type Color
local col_panel      = Color( 28, 28, 32, 160 )
---@type Color
local col_panel_sel  = Color( 48, 48, 54, 200 )
---@type Color
local col_header     = Color( 18, 18, 22, 200 )
---@type Color
local col_slot       = Color( 36, 36, 42, 150 )
---@type Color
local col_slot_hov   = Color( 55, 55, 62, 190 )
---@type Color
local col_accent     = Color( 180, 180, 190 )
---@type Color
local col_text       = Color( 230, 230, 235 )
---@type Color
local col_dim        = Color( 140, 140, 150 )
---@type Color
local col_btn        = Color( 42, 42, 48, 200 )
---@type Color
local col_btn_hov    = Color( 60, 60, 68, 230 )
---@type Color
local col_green      = Color( 90, 180, 100 )
---@type Color
local col_selected   = Color( 70, 70, 78, 220 )

---@type ash.falcon.frame?
local panel_menu
---@type ash.falcon.panel?
local panel_picker
---@type ash.falcon.scroll?
local panel_edit_list
---@type table<integer, ash.falcon.panel>
local set_panels = {}

local rebuildPicker, openPicker, closePicker, selectLoadout, hideLoadout

--- Returns true when the round state allows selecting a loadout.
---@return boolean
local function canSelectLoadout()
    local rm = _G.RoundManager
    if not rm or not rm.GetRoundState then return true end

    local state = rm:GetRoundState()
    return state == ROUND_WAITING_PLAYERS or state == ROUND_CHOOSING_ZOMBIES or state == ROUND_RESTARTING
end

--- Sends the chosen set to the server and marks it active.
---@param setIdx integer
selectLoadout = function( setIdx )
    local s = setsData[ setIdx ]
    if not s then return end
    if not canSelectLoadout() then return end

    activeSetIndex:set( setIdx )

    net.Start( "ZPLoadout" )
        net.WriteString( s.primary   or "" )
        net.WriteString( s.secondary or "" )
        net.WriteString( s.melee     or "" )
        net.WriteString( s.grenade   or "" )
    net.SendToServer()

    for j = 1, 3 do
        if IsValid( set_panels[ j ] ) then
            set_panels[ j ]:set( "background.color",
                j == setIdx and col_panel_sel or col_panel )
        end
    end
end

--- Sends the set to the server and closes the menu if it is open.
---@param setIdx integer
local function confirmLoadout( setIdx )
    selectLoadout( setIdx )
    if IsValid( panel_menu ) and panel_menu:IsVisible() then
        hideLoadout()
    end
end

---@type string
local TILE_W = "14vmin"
---@type string
local TILE_H = "13vmin"
---@type integer
local TILES_PER_ROW = 4

--- Removes every child panel of a scroll canvas.
---@param scrl ash.falcon.scroll?
local function clearCanvas( scrl )
    if not IsValid( scrl ) then return end
    local canvas = scrl.GetCanvas and scrl:GetCanvas() or nil
    if IsValid( canvas ) then
        for _, c in ipairs( canvas:GetChildren() ) do
            if IsValid( c ) then c:Remove() end
        end
    end
end

--- Rebuilds the weapon tile grid for the currently edited slot.
rebuildPicker = function()
    if not IsValid( panel_edit_list ) then return end
    clearCanvas( panel_edit_list )

    local slot = editSlot:get()
    if not slot then return end

    local list = weaponsForSlot( slot )
    local setIdx = activeSetIndex:get()
    local current = setsData[ setIdx ] and setsData[ setIdx ][ slot ]

    if IsValid( panel_picker ) and panel_picker._titleLabel then
        panel_picker._titleLabel:setTextData {
            text = "Select " .. ( SLOT_LABEL[ slot ] or slot ),
            font = "frontfire.loadout.header",
            color = col_text
        }
    end

    panel_edit_list:tstack( function()
        local i = 1
        while i <= #list do
            local rowItems = {}
            for j = 0, TILES_PER_ROW - 1 do
                if list[ i + j ] then
                    rowItems[ #rowItems + 1 ] = list[ i + j ]
                end
            end

            panel {}
                :setSize { height = TILE_H }
                :dockMargin { bottom = "0.8vmin", left = "0.5vmin", right = "0.5vmin" }
                :set( "noDrawBackground", true )
                :lstack( function()
                    for col, w in ipairs( rowItems ) do
                        local selected = ( current == w.id )

                        panel {}
                            :setSize { width = TILE_W, height = TILE_H }
                            :dockMargin { left = ( col > 1 ) and "0.8vmin" or "0px" }
                            :set( "background.color", selected and col_selected or col_slot )
                            :set( "background.round", 6 )
                            :tstack( function()
                                makeIcon( iconFor( w ) )
                                    :dockMargin { top = "0.8vmin" }
                                label {}
                                    :dockMargin { top = "0.4vmin" }
                                    :set( "align", TEXT_ALIGN_CENTER )
                                    :setTextData {
                                        text = w.name,
                                        font = "frontfire.loadout.weapon",
                                        color = selected and color_white or col_text
                                    }
                                    :mouseInput( false )
                            end )
                            :bstack( function()
                                label {}
                                    :dockMargin { bottom = "0.7vmin" }
                                    :set( "align", TEXT_ALIGN_CENTER )
                                    :setTextData {
                                        text = selected and "● SELECTED" or ( SLOT_LABEL[ slot ] or "" ),
                                        font = "frontfire.loadout.slot",
                                        color = selected and col_accent or col_dim
                                    }
                                    :mouseInput( false )
                            end )
                            :addAction( "onClick", "pick", function()
                                applyWeapon( setIdx, slot, w.id )
                                closePicker()
                            end )
                            :addAction( "cursorEntered", "h", function( pnl )
                                if not selected then pnl:set( "background.color", col_slot_hov ) end
                            end )
                            :addAction( "cursorExited", "h", function( pnl )
                                if not selected then pnl:set( "background.color", col_slot ) end
                            end )
                    end
                end )

            i = i + TILES_PER_ROW
        end
    end )

    if IsValid( panel_edit_list ) then
        panel_edit_list:InvalidateLayout( true )
        local c = panel_edit_list.GetCanvas and panel_edit_list:GetCanvas()
        if IsValid( c ) then
            c:InvalidateLayout( true )
            c:SizeToChildren( false, true )
        end
    end
end

--- Opens the weapon picker for a set and slot.
---@param setIdx integer
---@param slot WeaponSlot
openPicker = function( setIdx, slot )
    activeSetIndex:set( setIdx )
    editSlot:set( slot )
    rebuildPicker()
    if IsValid( panel_picker ) then
        panel_picker:setVisible( true )
        panel_picker:MoveToFront()
        panel_picker:Center()
    end
end

--- Closes the weapon picker.
closePicker = function()
    editSlot:set( nil )
    if IsValid( panel_picker ) then
        panel_picker:setVisible( false )
    end
end

--- Creates a slot card that shows the weapon name and icon for one slot.
---@param setIdx integer
---@param slot WeaponSlot
---@return ash.falcon.panel
local function makeSlotCard( setIdx, slot )
    local st = setStates[ setIdx ][ slot ]
    local nameState = state( getWeapon( st:get() ) and getWeapon( st:get() ).name or "—" )

    st:addCallback( function( _, id )
        local w = getWeapon( id )
        nameState:set( w and w.name or "—" )
        if IsValid( iconPnl ) then iconPnl:setImage( iconFor( w ) ) end
    end )

    local iconPnl

    local card = panel {}
        :setSize { height = "10.5vmin" }
        :dockMargin { top = "0.7vmin", left = "0.9vmin", right = "0.9vmin" }
        :set( "background.color", col_slot )
        :set( "background.round", 6 )
        :tstack( function()
            iconPnl = makeIcon( iconFor( getWeapon( st:get() ) ) )
                :dockMargin { top = "0.8vmin" }
            label {}
                :dockMargin { top = "0.4vmin" }
                :set( "align", TEXT_ALIGN_CENTER )
                :set( "staticSize", false )
                :setTextData {
                    text = nameState,
                    font = "frontfire.loadout.weapon",
                    color = col_text
                }
                :mouseInput( false )
        end )
        :bstack( function()
            label {}
                :dockMargin { bottom = "0.9vmin" }
                :set( "align", TEXT_ALIGN_CENTER )
                :setTextData {
                    text = SLOT_LABEL[ slot ] or slot,
                    font = "frontfire.loadout.slot",
                    color = col_dim
                }
                :mouseInput( false )
        end )
        :addAction( "onClick", "edit", function()
            openPicker( setIdx, slot )
        end )
        :addAction( "cursorEntered", "h", function( pnl )
            pnl:set( "background.color", col_slot_hov )
        end )
        :addAction( "cursorExited", "h", function( pnl )
            pnl:set( "background.color", col_slot )
        end )

    return card
end

--- Builds the full loadout menu panel tree and returns it.
---@return ash.falcon.frame
local function createMenu()
    if IsValid( panel_menu ) then
        panel_menu:Remove()
    end
    panel_picker = nil
    panel_edit_list = nil
    set_panels = {}

    panel_menu = root( "frontfire.loadout", {} )
        :setSize { width = "130vmin", height = "74vmin" }
        :center()
        :makePopup()
        :setVisible( false )
        :set( "background.color", col_bg )
        :set( "background.round", 10 )
        :set( "noDrawBackground", false )

    panel_menu:tstack( function()
        panel {}
            :setSize { height = "6.0vmin" }
            :set( "background.color", col_header )
            :set( "background.round", 0 )
            :lstack( function()
                label {}
                    :dockMargin { left = "2.5vmin" }
                    :setTextData {
                        text = "Select Weapon / Equipment",
                        font = "frontfire.loadout.header",
                        color = col_text
                    }
                    :mouseInput( false )
            end )
            :rstack( function()
                label {}
                    :dockMargin { right = "2.5vmin" }
                    :setTextData {
                        text = remainingTime,
                        font = "frontfire.loadout.time",
                        color = col_green
                    }
                    :mouseInput( false )
            end )
            :context( function()
                label {}
                    :set( "align", TEXT_ALIGN_CENTER )
                    :setTextData {
                        text = "LOADOUTS",
                        font = "frontfire.loadout.title",
                        color = color_white
                    }
                    :mouseInput( false )
                    :center()
            end )
    end )

    panel_menu:tstack( function()
        panel {}
            :setSize { height = "58vmin" }
            :dockPadding { left = "2vmin", right = "2vmin", top = "1.8vmin", bottom = "1vmin" }
            :set( "noDrawBackground", true )
            :lstack( function()
                for i = 1, 3 do
                    local setIdx = i

                    local setPnl = panel {}
                        :setSize { width = "40vmin" }
                        :dockMargin { left = ( i > 1 ) and "2vmin" or "0px" }
                        :set( "background.color", ( activeSetIndex:get() == i ) and col_panel_sel or col_panel )
                        :set( "background.round", 8 )

                    set_panels[ i ] = setPnl

                    setPnl:tstack( function()
                        panel {}
                            :setSize { height = "4.5vmin" }
                            :set( "noDrawBackground", true )
                            :context( function()
                                label {}
                                    :set( "align", TEXT_ALIGN_CENTER )
                                    :setTextData {
                                        text = setStates[ i ].name,
                                        font = "frontfire.loadout.set",
                                        color = color_white
                                    }
                                    :mouseInput( false )
                                    :center()
                            end )

                        for _, slot in ipairs( SLOT_ORDER ) do
                            makeSlotCard( setIdx, slot )
                        end

                        panel {}
                            :setSize { height = "4.2vmin" }
                            :dockMargin { top = "0.8vmin", left = "1.2vmin", right = "1.2vmin", bottom = "0.8vmin" }
                            :set( "background.color", col_btn )
                            :set( "background.round", 6 )
                            :context( function()
                                label {}
                                    :set( "align", TEXT_ALIGN_CENTER )
                                    :setTextData {
                                        text = "SELECT LOADOUT",
                                        font = "frontfire.loadout.btn",
                                        color = col_text
                                    }
                                    :mouseInput( false )
                                    :center()
                            end )
                            :addAction( "onClick", "use", function()
                                confirmLoadout( setIdx )
                            end )
                            :addAction( "cursorEntered", "h", function( p )
                                p:set( "background.color", col_btn_hov )
                            end )
                            :addAction( "cursorExited", "h", function( p )
                                p:set( "background.color", col_btn )
                            end )
                    end )

                    setPnl:addAction( "onClick", "sel", function()
                        activeSetIndex:set( setIdx )
                        for j = 1, 3 do
                            if IsValid( set_panels[ j ] ) then
                                set_panels[ j ]:set( "background.color",
                                    j == setIdx and col_panel_sel or col_panel )
                            end
                        end
                    end )
                end
            end )
    end )

    panel_menu:bstack( function()
        panel {}
            :setSize { height = "7.0vmin" }
            :set( "background.color", col_header )
            :set( "background.round", 0 )
            :lstack( function()
                panel {}
                    :setSize { width = "20vmin", height = "4.2vmin" }
                    :dockMargin { left = "2.5vmin", top = "1.4vmin" }
                    :set( "background.color", col_btn )
                    :set( "background.round", 6 )
                    :context( function()
                        label {}
                            :set( "align", TEXT_ALIGN_CENTER )
                            :setTextData {
                                text = "Next Page (F)",
                                font = "frontfire.loadout.btn",
                                color = col_text
                            }
                            :mouseInput( false )
                            :center()
                    end )
                    :addAction( "cursorEntered", "h", function( p ) p:set( "background.color", col_btn_hov ) end )
                    :addAction( "cursorExited", "h", function( p ) p:set( "background.color", col_btn ) end )
            end )
            :rstack( function()
                panel {}
                    :setSize { width = "20vmin", height = "4.2vmin" }
                    :dockMargin { right = "2.5vmin", top = "1.4vmin" }
                    :set( "background.color", col_btn )
                    :set( "background.round", 6 )
                    :context( function()
                        label {}
                            :set( "align", TEXT_ALIGN_CENTER )
                            :setTextData {
                                text = "Edit Sets (E)",
                                font = "frontfire.loadout.btn",
                                color = col_text
                            }
                            :mouseInput( false )
                            :center()
                    end )
                    :addAction( "onClick", "edit", function()
                        openPicker( activeSetIndex:get(), "primary" )
                    end )
                    :addAction( "cursorEntered", "h", function( p ) p:set( "background.color", col_btn_hov ) end )
                    :addAction( "cursorExited", "h", function( p ) p:set( "background.color", col_btn ) end )
            end )
            :context( function()
                label {}
                    :set( "align", TEXT_ALIGN_CENTER )
                    :setTextData {
                        text = "Click slot to change  •  Auto-save",
                        font = "frontfire.loadout.hint",
                        color = col_dim
                    }
                    :mouseInput( false )
                    :center()
            end )
    end )

    panel_menu:context( function()
        panel_picker = panel {}
            :setSize { width = "64vmin", height = "48vmin" }
            :center()
            :set( "background.color", Color( 14, 14, 18, 230 ) )
            :set( "background.round", 10 )
            :setVisible( false )
            :makePopup()

        panel_picker:tstack( function()
            local header = panel {}
                :setSize { height = "5vmin" }
                :set( "background.color", col_header )
                :set( "background.round", 0 )

            header:context( function()
                local titleLbl = label {}
                    :set( "align", TEXT_ALIGN_CENTER )
                    :setTextData {
                        text = "Select Weapon",
                        font = "frontfire.loadout.header",
                        color = col_text
                    }
                    :mouseInput( false )
                    :center()
                panel_picker._titleLabel = titleLbl
            end )

            header:rstack( function()
                panel {}
                    :setSize { width = "5vmin", height = "4vmin" }
                    :dockMargin { right = "0.8vmin", top = "0.5vmin" }
                    :set( "background.color", col_btn )
                    :set( "background.round", 4 )
                    :context( function()
                        label {}
                            :set( "align", TEXT_ALIGN_CENTER )
                            :setTextData {
                                text = "✕",
                                font = "frontfire.loadout.header",
                                color = col_text
                            }
                            :mouseInput( false )
                            :center()
                    end )
                    :addAction( "onClick", "close", closePicker )
                    :addAction( "cursorEntered", "h", function( p ) p:set( "background.color", col_btn_hov ) end )
                    :addAction( "cursorExited", "h", function( p ) p:set( "background.color", col_btn ) end )
            end )

            panel_edit_list = scroll {}
                :dock( FILL )
                :dockPadding { left = "1.2vmin", right = "1.2vmin", top = "1.2vmin", bottom = "1.2vmin" }
                :set( "noDrawBackground", true )
        end )

        panel_picker:addAction( "onRightClick", "close", closePicker )
    end )

    return panel_menu
end

--- Shows the loadout menu, creating it on first use.
local function showLoadout()
    if not IsValid( panel_menu ) then
        createMenu()
    end
    panel_menu
        :mouseInput( true )
        :keyboardInput( true )
        :setVisible( true )
        :show()
end

--- Closes the weapon picker and hides the loadout menu.
hideLoadout = function()
    closePicker()
    if IsValid( panel_menu ) then
        panel_menu
            :mouseInput( false )
            :keyboardInput( false )
            :hide()
    end
end

concommand.Add( "ff_loadout", function()
    if IsValid( panel_menu ) and panel_menu:IsVisible() then
        hideLoadout()
    else
        showLoadout()
    end
end )

hook.Add( "ash.ui.ScreenResolution", "frontfire.loadout", function()
    local was = IsValid( panel_menu ) and panel_menu:IsVisible()
    createMenu()
    if was then showLoadout() end
end )

local LOADOUT_KEYS = {
    [ KEY_1 ] = 1,
    [ KEY_2 ] = 2,
    [ KEY_3 ] = 3,
}

hook.Add( "PlayerButtonDown", "frontfire.loadout", function( ply, btn )
    if ply ~= LocalPlayer() then return end

    local setIdx = LOADOUT_KEYS[ btn ]
    if setIdx and setsData[ setIdx ] and IsValid( panel_menu ) and panel_menu:IsVisible() then
        confirmLoadout( setIdx )
        return
    end

    if btn == KEY_F4 then
        if IsValid( panel_menu ) and panel_menu:IsVisible() then
            hideLoadout()
        else
            showLoadout()
        end
    elseif btn == KEY_E and IsValid( panel_menu ) and panel_menu:IsVisible() then
        openPicker( activeSetIndex:get(), "primary" )
    elseif btn == KEY_ESCAPE and IsValid( panel_menu ) and panel_menu:IsVisible() then
        hideLoadout()
    end
end )

hook.Add( "OnPauseMenuShow", "frontfire.loadout", function()
    if IsValid( panel_menu ) and panel_menu:IsVisible() then
        hideLoadout()
        return false
    end
end )

---@class FrontFireLoadoutAPI
---@field Show fun()
---@field Hide fun()
---@field GetSets fun(): LoadoutSet[]
---@field GetActiveSet fun(): LoadoutSet?
---@type FrontFireLoadoutAPI
_G.FrontFireLoadout = {
    Show = showLoadout,
    Hide = hideLoadout,
    GetSets = function() return setsData end,
    GetActiveSet = function()
        return setsData[ activeSetIndex:get() ]
    end,
}
