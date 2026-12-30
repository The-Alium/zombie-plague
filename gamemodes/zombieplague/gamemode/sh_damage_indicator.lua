CMPF_DMZ = CMPF_DMZ or {}
local DMZ = CMPF_DMZ
local dmz = "cmpf_dmz_"

if SERVER then
    CreateConVar("froze_bt_dmgnumbers_dummy_convar", 1, FCVAR_ARCHIVE, "", 0, 1)
    util.AddNetworkString(dmz .. "send_damage_number_sv_to_cl")

    function CMPF_DMZ:FBTSpawnDamageNumbers(ent, dmgAttacker, dmgAmount, dmgPos, pos)
        net.Start(dmz .. "send_damage_number_sv_to_cl")
        net.WriteEntity(ent)
        net.WriteFloat(dmgAmount)
        net.WriteVector(pos)
        net.WriteVector(dmgPos)
        net.Send(dmgAttacker)
    end

    hook.Add("PostEntityTakeDamage", dmz .. "damage_numbers_postentitytakedamage", function(ent, dmgInfo)
        -- if CurTime() < DMZ.DMGNUMBERS_DELAY then return end
        -- DMZ.DMGNUMBERS_DELAY = CurTime() + 0.01
        local dmgAmount = dmgInfo:GetDamage()
        local attacker = dmgInfo:GetAttacker()

        if dmgAmount > 0 and (attacker:IsPlayer() or (IsValid(attacker:GetOwner()) and attacker:GetOwner():IsPlayer())) and IsValid(ent) and not ent:GetNWBool("npcarmor_plated") and (ent:IsNPC() or ent:IsNextBot() or (ent:IsPlayer() and ent ~= attacker)) then
            -- Send damage information to the client
            local obbcenter = ent:OBBCenter()
            local obbmaxs = ent:OBBMaxs()
            CMPF_DMZ:FBTSpawnDamageNumbers(ent, attacker, dmgAmount, dmgInfo:GetDamagePosition(), ent:LocalToWorld(Vector(obbcenter.x, obbcenter.y, obbmaxs.z)))
        end
    end)
end

if CLIENT then
    CreateClientConVar("froze_bt_dmgnumbers_enable", 1, true, true, "", 0, 1)
    CreateClientConVar("froze_bt_dmgnumbers_outline", 0.5, true, true, "", 0, 1)
    CreateClientConVar("froze_bt_dmgnumbers_appear_on_enemy", 1, true, true, "", 0, 1)
    CreateClientConVar("froze_bt_dmgnumbers_offset_z_on_enemy", -5, true, true, "", -100, 100)
    CreateClientConVar("froze_bt_dmgnumbers_offset_z_on_cursor", 15, true, true, "", -100, 100)
    CreateClientConVar("froze_bt_dmgnumbers_font", "Navine Demo SemiCondensed", true, true, "", 0, 1)
    CreateClientConVar("froze_bt_dmgnumbers_scale", 1, true, true, "", 0, 10)
    CreateClientConVar("froze_bt_dmgnumbers_style", "MOVE", true, true, "MOVE or STAY", 0, 1)

    local function createfonts()
        surface.CreateFont(dmz .. "dmg_numbers_80", {
            font = GetConVar("froze_bt_dmgnumbers_font"):GetString(),
            extended = true,
            size = ScreenScale(8) * GetConVar("froze_bt_dmgnumbers_scale"):GetFloat(),
            weight = 100,
            blursize = 0,
            scanlines = 0,
            antialias = true,
            underline = false,
            italic = false,
            strikeout = false,
            symbol = false,
            rotary = false,
            shadow = true,
            additive = false,
            outline = false,
        })

        for i = 1, 81 do
            surface.CreateFont(dmz .. "dmg_numbers_" .. 161 - i, {
                font = GetConVar("froze_bt_dmgnumbers_font"):GetString(),
                extended = true,
                size = ScreenScale(math.Truncate(52 - i * 0.49, 1)) * GetConVar("froze_bt_dmgnumbers_scale"):GetFloat(),
                weight = 100,
                blursize = 0,
                scanlines = 0,
                antialias = true,
                underline = false,
                italic = false,
                strikeout = false,
                symbol = false,
                rotary = false,
                shadow = true,
                additive = false,
                outline = false,
            })
        end
    end

    cvars.AddChangeCallback("froze_bt_dmgnumbers_font", function(convar_name, value_old, value_new)
        createfonts()
        print("!-!-!-Default Font is [ 'Navine Demo SemiCondensed' ]-!-!-!")
    end)

    cvars.AddChangeCallback("froze_bt_dmgnumbers_scale", function(convar_name, value_old, value_new)
        createfonts()
    end)

    createfonts()

    local W, H = ScrW(), ScrH()
    DMZ.DAMAGENUMBERS = {}
    DMZ.DAMAGENUMBERS_CIRCLE_RADIUS = W * 0.0425
    DMZ.DAMAGENUMBERS_FADETIME = 1.5
    DMZ.DAMAGENUMBERS_VELOCITY = W * 0.0225

    -- Function to add damage number
    function DMZ.AddDamageNumber(ent, pos, dmgAmount)
        local angleOffset = math.pi / 2  -- Offset to start the angle at the top of the circle
        local angleRange = math.pi * 2 * 0.4  -- 45% of the circle in radians (approx. 162 degrees)
        local angle = math.random() * angleRange - (angleRange / 2) + angleOffset
        local dmgData = {
            ent = ent,
            dmg = dmgAmount,
            time = CurTime(),
            pos = pos,
            angle = angle,  -- Store angle for consistent positioning
            font_num = 160,
            initialRadius = DMZ.DAMAGENUMBERS_CIRCLE_RADIUS,
            velocity = DMZ.DAMAGENUMBERS_VELOCITY,
            color_text = Color(255, 255, 255, 255),
            color_outline = Color(0, 0, 0, 255),
        }
        table.insert(DMZ.DAMAGENUMBERS, 1, dmgData)

        -- PrintTable(DMZ.DAMAGENUMBERS)
    end

    net.Receive(dmz .. "send_damage_number_sv_to_cl", function()
        if not GetConVar("froze_bt_dmgnumbers_enable"):GetBool() then return end
        local ent = net.ReadEntity()
        local dmgAmount = net.ReadFloat()
        local pos = net.ReadVector()
        local pos_damagepos = net.ReadVector()
        local final_pos

        if GetConVar("froze_bt_dmgnumbers_appear_on_enemy"):GetBool() then
            final_pos = pos + Vector(0, 0, GetConVar("froze_bt_dmgnumbers_offset_z_on_enemy"):GetInt())
        else
            final_pos = pos_damagepos + Vector(0, 0, GetConVar("froze_bt_dmgnumbers_offset_z_on_cursor"):GetInt())
        end

        if IsValid(ent) then
            DMZ.AddDamageNumber(ent, final_pos, dmgAmount)
        end
    end)

    hook.Add("PostDrawHUD", "DamageNumbers_HUDPaint", function()
        local RFT = RealFrameTime()
        if not GetConVar("froze_bt_dmgnumbers_enable"):GetBool() then return end

        if DMZ.DAMAGENUMBERS then
            for i = #DMZ.DAMAGENUMBERS, 1, -1 do
                local dmgData = DMZ.DAMAGENUMBERS[i]
                local timeSince = CurTime() - dmgData.time
                if timeSince > DMZ.DAMAGENUMBERS_FADETIME then
                    table.remove(DMZ.DAMAGENUMBERS, i)
                else
                    local style = GetConVar("froze_bt_dmgnumbers_style"):GetString()
                    local screenCenter = dmgData.pos:ToScreen()
                    local currentRadius

                    if style == "STAY" then
                        currentRadius = dmgData.initialRadius
                    else
                        currentRadius = dmgData.initialRadius + (dmgData.velocity * timeSince)
                    end

                    local xOffset = math.cos(dmgData.angle) * currentRadius
                    local yOffset = math.sin(dmgData.angle) * currentRadius

                    if timeSince > 0.5 then
                        if style == "STAY" then
                            yOffset = yOffset + (dmgData.velocity * 10 * (timeSince - 0.5))
                            -- print("yoffset " .. yOffset)
                            dmgData.color_text.a = math.max(0, dmgData.color_text.a - RFT * 2400)
                            dmgData.color_outline.a = math.max(0, dmgData.color_outline.a - RFT * 2400)
                        else
                            dmgData.color_text.a = math.max(0, dmgData.color_text.a - RFT * 1200)
                            dmgData.color_outline.a = math.max(0, dmgData.color_outline.a - RFT * 1200)
                        end
                    end

                    local screenPosX = screenCenter.x + xOffset
                    local screenPosY = screenCenter.y - yOffset
                    dmgData.font_num = math.max(80, dmgData.font_num - RealFrameTime() * 600)

                    -- print("FONT NUM: " .. dmgData.font_num)

                    draw.SimpleTextOutlined(
                        tostring(math.ceil(dmgData.dmg)),
                        dmz .. "dmg_numbers_" .. math.Round(dmgData.font_num),
                        screenPosX,
                        screenPosY,
                        dmgData.color_text,
                        TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER,
                        GetConVar("froze_bt_dmgnumbers_outline"):GetFloat(),
                        dmgData.color_outline
                    )
                end
            end
        end
    end)
end
