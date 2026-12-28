-- Based on LeadBot. Logic proposed by Erick_Maksimets, modified by AI, and tested by The Alium community.
-- Known issues:
-- 1. Bots may sometimes unfairly use infinite ammo;
-- 2. Bots while moving to the target sometimes ignore the navmesh;
-- 3. Bots require a navmesh with pre-placed hiding spots, bots may not be suitable for custom maps;
-- 4. Bots have problems with SetColor on the spawn, it is recommended not to use playermodels with color parts.

local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local WEAPON_PRIMARY = ZP.WEAPON_PRIMARY
local WEAPON_SECONDARY = ZP.WEAPON_SECONDARY
local WEAPON_MELEE = ZP.WEAPON_MELEE
local ANTIDOTE_GRENADE = ZP.ANTIDOTE_GRENADE
local RoundManager = ZP.RoundManager
local WeaponManager = ZP.WeaponManager
local ExtraItemsManager = ZP.ExtraItemsManager
local CurTime = CurTime
local IsValid = IsValid
local math_random = math.random
local math_max = math.max

if not SERVER then return end

local NAMES = {
    "Officer Grimes", "Michonne", "Mr. Foster", "Guard Flammable", "Frankenstein's Monster", "Francis", "Veteran Bill",
    "Louis", "Zoey", "Coach", "Ellis", "Leon S. Kennedy", "Baldspot", "Agent Redfield", "Professor Everett",
    "Marked One", "Shaun of the Dead", "Ben", "Barbara", "Joel", "Officer Washington", "Crazy Dave", "Ash",
    "Patient Henriksson", "Doctor Freeman", "Negan", "Firefighter Molotov", "Major West", "Sergeant Farrell",
	"The Courier", "Columbus", "Zombie Elvis"
}

local cvQuota = CreateConVar("zp_bot_quota", "0", {FCVAR_ARCHIVE}, "Keep (quota - humans) bots on the server. 0 = off.")
local cvDev   = GetConVar("developer")

local cvFreezeTime = GetConVar("zp_freeze_time_delay")

local function GetFreezeTime()
    local t = cvFreezeTime and cvFreezeTime:GetFloat()
    return (t and t > 0) and t or 5
end

local bor = bit.bor

local HUMAN_FLEE_DISTSQR = 160000

local HUMAN_FLEE_DISTSQR_HIDING = 10000

local TARGET_SWITCH_MARGIN = 0.81

local HUMAN_MODELS = {
    "models/player/gasmask.mdl",
    "models/player/riot.mdl",
    "models/player/swat.mdl",
    "models/player/urban.mdl",
    "models/player/phoenix.mdl",
}

local BREAKABLE_CLASSES = {
    func_breakable = true,
    func_breakable_surf = true,
}

local function GetAimPos(ent)
    if ent:IsPlayer() then return ent:EyePos() end
    return ent:WorldSpaceCenter()
end

local function MakeController(bot)
    local c = ents.Create("leadbot_navigator")
    c:Spawn()
    c:SetOwner(bot)
    c.NormalFOV = c:GetFOV()
    bot.ControllerBot = c
    return c
end

local navmeshWarned = false

local function AddBot()

    if not navmesh.IsLoaded() then
        if not navmeshWarned then
            navmeshWarned = true
            PrintMessage(HUD_PRINTTALK, "There is no navmesh for bots! Use nav_generate.")
        end

        return
    end

    navmeshWarned = false

    if player.GetCount() >= game.MaxPlayers() then
        MsgN("There is no place on the server for bots!")
        return
    end

    local used = {}
    for _, p in player.Iterator() do
        if not p:IsBot() then continue end
        used[p:Nick()] = true
    end

    local pool = {}
    for i = 1, #NAMES do
    	local n = NAMES[i]
        if not used[n] then pool[#pool + 1] = n end
    end

    local botCount = 0
    for _, p in player.Iterator() do
        if p:IsBot() then botCount = botCount + 1 end
    end
    local name = #pool > 0 and pool[math_random(#pool)] or ("Bot #" .. (botCount + 1))
    local bot = player.CreateNextBot(name)

    if not IsValid(bot) then
        MsgN("Can't create bot!")
        return
    end

    bot.LeadBot = true
    bot.LeadBotModel = HUMAN_MODELS[math_random(#HUMAN_MODELS)]
    MakeController(bot)
    RoundManager:AddPlayerToPlay(bot)

    timer.Simple(0, function()
        if not IsValid(bot) then return end

        if bot.SetAmmoPacks then bot:SetAmmoPacks(25) end

        if bot:Team() == TEAM_HUMANS then
            bot:SetModel(bot.LeadBotModel)
        end
    end)

    return bot
end

cvars.AddChangeCallback("zp_bot_quota", function(_, old, new)
    if (tonumber(old) or 0) > 0 and (tonumber(new) or 0) < 1 then
        for _, bot in player.Iterator() do
            if not bot:IsBot() then continue end
            if bot.LeadBot then bot:Kick() end
        end
    end
end)

local addPause = 0

timer.Create("LeadBot_Tick", 0.5, 0, function()
    for _, bot in player.Iterator() do
        if not bot:IsBot() then continue end
        if bot.LeadBot and bot:Alive() then
            local wep = bot:GetActiveWeapon()

            if IsValid(wep) then
                local ammo = wep:GetPrimaryAmmoType()
                if ammo and ammo >= 0 then bot:SetAmmo(999, ammo) end
            end
        end
    end

    local quota = cvQuota:GetInt()
    if quota < 1 or addPause > CurTime() then return end

    local bots = {}
    for _, bot in player.Iterator() do
        if not bot:IsBot() then continue end
        if bot.LeadBot then bots[#bots + 1] = bot end
    end

    local humanCount = 0
    for _, ply in player.Iterator() do
        if not ply:IsBot() then humanCount = humanCount + 1 end
    end
    local want = math_max(quota - humanCount, 0)

    if #bots > want then
        bots[#bots]:Kick()
    elseif #bots < want and not AddBot() then
        addPause = CurTime() + 10
    end
end)

local ACT_COMMANDS = {
    group  = ACT_SIGNAL_GROUP,
    dance  = ACT_GMOD_TAUNT_DANCE,
    laugh  = ACT_GMOD_TAUNT_LAUGH,
    robot  = ACT_GMOD_TAUNT_ROBOT,
    muscle = ACT_GMOD_TAUNT_MUSCLE,
    halt   = ACT_SIGNAL_HALT,
    salute = ACT_GMOD_TAUNT_SALUTE,
    becon  = ACT_GMOD_GESTURE_BECON,
    disagree = ACT_GMOD_GESTURE_DISAGREE,
    bow    = ACT_GMOD_GESTURE_BOW,
}

local ACT_KILL_GROUP = {"group"}
local ACT_LAST_KILL  = {"dance", "laugh", "robot", "muscle"}
local ACT_AT_SPOT    = {"halt", "salute", "becon"}
local ACT_WATCHED    = {"laugh", "disagree", "salute", "bow"}
local ACT_TVIRUS     = {"laugh"}

local function RunAct(bot, name)
    if concommand.GetTable().act and concommand.Run(bot, "act", {name}, name) then return end

    local act = ACT_COMMANDS[name]
    if not act or hook.Run("PlayerShouldTaunt", bot, act) == false then return end

    bot:AnimRestartGesture(GESTURE_SLOT_VCD, act, true)

    BroadcastLua(string.format(
        "local p = Entity(%d) if IsValid(p) then p:AnimRestartGesture(GESTURE_SLOT_VCD, %d, true) end",
        bot:EntIndex(), act
    ))
end

local ACT_DURATION = {
    group  = 2,
    dance  = 4,
    laugh  = 3.5,
    robot  = 4,
    muscle = 3,
    halt   = 2,
    salute = 2.5,
    becon  = 2,
    disagree = 2,
    bow    = 2.5,
}

local CALM_PITCH = 15
local ALERT_YAW  = 60

local function StopAct(bot, c)
    c.ActUntil = nil
    c.ActAngles = nil

    bot:AnimResetGestureSlot(GESTURE_SLOT_VCD)

    BroadcastLua(string.format(
        "local p = Entity(%d) if IsValid(p) then p:AnimResetGestureSlot(GESTURE_SLOT_VCD) end",
        bot:EntIndex()
    ))
end

local function FaceTowards(bot, pos)
    local ang = (pos - bot:GetShootPos()):Angle()

    bot:SetEyeAngles(Angle(math.Clamp(math.NormalizeAngle(ang.p), -CALM_PITCH, CALM_PITCH), ang.y, 0))
end

local function NearestPlayer(bot, team)
    local best, bestD
    local pos = bot:GetPos()

    for _, ply in player.Iterator() do
        if ply ~= bot and ply:Alive() and (not team or ply:Team() == team) then
            local d = ply:GetPos():DistToSqr(pos)

            if not bestD or d < bestD then
                best = ply
                bestD = d
            end
        end
    end

    return best
end

local function IsHeld(bot)
    if bot.AntidoteHold then return true end
    if bot.NoMoveUntil and CurTime() < bot.NoMoveUntil then return true end

    local c = bot.ControllerBot
    if not IsValid(c) then return false end

    local now = CurTime()

    return (c.ActUntil ~= nil and now < c.ActUntil)
        or (c.LadderHoldUntil ~= nil and now < c.LadderHoldUntil)
end

local function QueueAct(c, names, minDelay, maxDelay, cond, force, face)
    if c.Act and not force then return end

    c.Act = {
        name = names[math_random(#names)],
        at = CurTime() + math.Rand(minDelay, maxDelay),
        cond = cond,
        face = face,
    }
end

local Spots

local function BuildSpots()
    Spots = {}

    local NavAreas = navmesh.GetAllNavAreas()
    for i = 1, #NavAreas do
    	local area = NavAreas[i]
        local HidingSpots = area:GetHidingSpots(1)
        for j = 1, #HidingSpots do
        	local pos = HidingSpots[j]
            Spots[#Spots + 1] = {area, pos}
        end
    end
end

local function RandomSpot(c)
    if not Spots then BuildSpots() end

    if #Spots == 0 then
        return c:FindSpot("random", {radius = 12500})
    end

    local s = Spots[math_random(#Spots)]

    if c.loco:IsAreaTraversable(s[1]) then
        return s[2]
    end
end

local function SetAtHidingSpot(c, atSpot)
    if c.AtHidingSpot == atSpot then return end

    c.AtHidingSpot = atSpot
    c:SetFOV(atSpot and 360 or c.NormalFOV)
end

local function IsSpotTowardZombie(pos, spot, zombiePos)
    local toSpot = spot - pos
    local toZombie = zombiePos - pos
    toSpot.z, toZombie.z = 0, 0

    if toSpot:LengthSqr() < 1 or toZombie:LengthSqr() < 1 then return false end

    return toSpot:GetNormalized():Dot(toZombie:GetNormalized()) > 0.5
end

local LOOK_DOT = 0.96
local LOOK_RANGE_SQR = 1500 * 1500

local function FindLookingPlayer(bot)
    local center = bot:WorldSpaceCenter()

    for _, ply in player.Iterator() do
        if ply:IsBot() then continue end
        if ply ~= bot and ply:Alive() then
            local from = ply:EyePos()
            local to = center - from

            if to:LengthSqr() <= LOOK_RANGE_SQR
            and ply:GetAimVector():Dot(to:GetNormalized()) >= LOOK_DOT then
                local tr = util.TraceLine({
                    start = from,
                    endpos = center,
                    filter = {ply, bot},
                    mask = MASK_OPAQUE,
                })

                if not tr.Hit then return ply end
            end
        end
    end
end

local SpotClaims = {}

local function SpotTaker(s, bot)
    local owner = SpotClaims[s]

    if owner and owner ~= bot and IsValid(owner) and owner:Alive()
    and owner:Team() == TEAM_HUMANS and owner.hidingspot == s[2] then
        return owner
    end
end

local function PickHidingSpot(bot, c, nearest)
    if not Spots then BuildSpots() end

    local pos = bot:GetPos()
    local rejected = {}

    for _ = 1, 5 do
        local pick, pickD, count

        count = 0

        for i = 1, #Spots do
        	local s = Spots[i]
            if not rejected[s] and not SpotTaker(s, bot) then
                if nearest then
                    local d = pos:DistToSqr(s[2])

                    if not pickD or d < pickD then
                        pick = s
                        pickD = d
                    end
                else
                    count = count + 1

                    if math_random(count) == 1 then pick = s end
                end
            end
        end

        if not pick then break end

        if c.loco:IsAreaTraversable(pick[1]) then
            return pick[2], pick
        end

        rejected[pick] = true
    end

    return RandomSpot(c)
end

local function ClaimSpot(bot, entry, now)
    SpotClaims[entry] = bot

    for _, other in player.Iterator() do
        if not other:IsBot() then continue end
        local oc = other.ControllerBot

        if other ~= bot and other.LeadBot and other:Alive() and other:Team() == TEAM_HUMANS
        and other.hidingentry == entry and IsValid(oc) then
            local spot, newEntry = PickHidingSpot(other, oc, true)

            if newEntry then
                other.hidingspot = spot
                other.hidingentry = newEntry
                oc.LastSegmented = now + 60
            end
        end
    end
end

local function HumanSeekHidingSpot(bot, c, pos, now)
    local entry = bot.hidingentry

    if not bot.hidingspot then
        bot.hidingspot, bot.hidingentry = PickHidingSpot(bot, c, false)
        c.SpotAlert = false
        c.LastSegmented = now + 60
        c.MeleeToSpot = math_random() <= 0.75
        SetAtHidingSpot(c, false)
    elseif pos:DistToSqr(bot.hidingspot) < 1200 then
        if entry and SpotClaims[entry] ~= bot and not SpotTaker(entry, bot) then
            ClaimSpot(bot, entry, now)
        end

        if not c.AtHidingSpot and math_random() <= 0.30 then
            QueueAct(c, ACT_AT_SPOT, 1, 3, "hide", nil, "nearest")
        end

        c.PosGen = nil
        SetAtHidingSpot(c, true)
    elseif c.LastSegmented < now then
        bot.hidingspot = nil
        SetAtHidingSpot(c, false)
    else
        c.PosGen = bot.hidingspot
        SetAtHidingSpot(c, false)
    end
end

local WeaponPools = {}

local ALLOWED_MELEE = {
    weapon_crowbar = true,
    weapon_ff_knife = true,
}

local function BuildWeaponPool(weaponType)
    if not (WeaponManager and WeaponManager.GetWeaponsTableByWeaponType) then return end

    local pool, byClass = {}, {}

    for class, entry in pairs(WeaponManager:GetWeaponsTableByWeaponType(weaponType)) do
        byClass[class] = entry

        if not entry.ShouldNOTBeSelectable and (weaponType ~= WEAPON_MELEE or ALLOWED_MELEE[class]) then
            pool[#pool + 1] = entry
        end
    end

    WeaponPools[weaponType] = {pool = pool, byClass = byClass}
end

local function RandomWeaponOfType(weaponType)
    if not WeaponPools[weaponType] then BuildWeaponPool(weaponType) end

    local data = WeaponPools[weaponType]
    if not data or #data.pool == 0 then return nil end

    return data.pool[math_random(#data.pool)]
end

local function StripWeaponsOfType(bot, weaponType)
    if not WeaponPools[weaponType] then BuildWeaponPool(weaponType) end

    local data = WeaponPools[weaponType]
    if not data then return end

    local Weapons = bot:GetWeapons()
    for i = 1, #Weapons do
    	local wep = Weapons[i]
        if IsValid(wep) and data.byClass[wep:GetClass()] then
            bot:StripWeapon(wep:GetClass())
        end
    end
end

local function FindWeaponOfType(bot, weaponType)
    if not WeaponPools[weaponType] then BuildWeaponPool(weaponType) end

    local data = WeaponPools[weaponType]
    if not data then return nil end

    local Weapons = bot:GetWeapons()
    for i = 1, #Weapons do
    	local wep = Weapons[i]
        if IsValid(wep) and data.byClass[wep:GetClass()] then
            return wep
        end
    end
end

hook.Add("WeaponEquip", "LeadBot_NoViewPunch", function(wep, owner)
    if not (IsValid(owner) and owner.LeadBot and IsValid(wep)) then return end

    local tbl = wep:GetTable()
    if not (tbl and tbl.Primary) then return end

    tbl.Primary = table.Copy(tbl.Primary)
    tbl.Primary.MaxViewPunch = Angle(0, 0, 0)
    tbl.Primary.MaxSpread = 0
    tbl.Primary.AddSpreadPerShot = 0
end)


local EXTRAITEM_ARMOR            = "ZPArmor"
local EXTRAITEM_ANTIDOTE_GRENADE = "ZPAntidoteGrenade"
local EXTRAITEM_RPG              = "ZPRPG"
local EXTRAITEM_ZOMBIE_MADNESS   = "ZPZombieMadness"
local EXTRAITEM_ANTIDOTE         = "ZPAntidote"
local EXTRAITEM_BLOOD_SUCKING    = "ZPBloodSucking"

local EXTRAITEM_INFECTION_BOMB   = "ZPInfectionBomb"
local EXTRAITEM_TVIRUS           = "ZPTVirus"

local ANTIDOTE_GRENADE = "zp_antidote_grenade_thrower"
local INFECTION_GRENADE = "zp_infection_grenade_thrower"
local ZOMBIE_FISTS = "zp_weapon_fists"

local FRAG_GRENADE = "weapon_frag"

local function BuyExtraItem(bot, team, itemID)
    if not (ExtraItemsManager and ExtraItemsManager.GetItemById) then return end

    local item = ExtraItemsManager:GetItemById(team, itemID)
    if item then ExtraItemsManager:BuyItem(bot, item) end
end

local function IsSpecialRole(bot)
    return (bot.IsNemesis and bot:IsNemesis()) or (bot.IsSurvivor and bot:IsSurvivor())
end

local function HasNearbyZombieAlly(bot, radius)
    local pos = bot:GetPos()
    local radiusSqr = radius * radius

    for _, ply in player.Iterator() do
        if ply ~= bot and ply:Alive() and ply:Team() == TEAM_ZOMBIES
        and ply:GetPos():DistToSqr(pos) <= radiusSqr then
            return true
        end
    end

    return false
end

hook.Add("OnEntityCreated", "LeadBot_TrackRPG", function(ent)
    timer.Simple(0, function()
        if not IsValid(ent) or ent:GetClass() ~= "rpg_missile" then return end

        local owner = ent:GetOwner()
        if IsValid(owner) and owner.LeadBot and IsValid(owner.ControllerBot) then
            owner.ControllerBot.RPGMissile = ent
            owner.ControllerBot.RPGFired = true
        end
    end)
end)

local function ForceItemDone(bot, c)
    if c.ForceItemClass == "weapon_rpg" then
        return c.RPGFired and not IsValid(c.RPGMissile)
    end

    return not IsValid(bot:GetWeapon(c.ForceItemClass))
end

local zombiesAppearedThisRound = false

hook.Add("ZPEndRound", "LeadBot_ExtraItemsRoundReset", function()
    zombiesAppearedThisRound = false
end)

timer.Create("LeadBot_ExtraItems", 0.5, 0, function()
    if not zombiesAppearedThisRound then
        local zombiesExist = false

        for _, ply in player.Iterator() do
            if ply:Alive() and ply:Team() == TEAM_ZOMBIES then
                zombiesExist = true
                break
            end
        end

        if zombiesExist then
            zombiesAppearedThisRound = true

            for _, bot in player.Iterator() do
                if not bot:IsBot() then continue end
                if bot.LeadBot and bot:Alive() and bot:Team() == TEAM_HUMANS
                and not IsSpecialRole(bot)
                and bot:GetAmmoPacks() >= 30 and math_random() <= 0.25 then
                    BuyExtraItem(bot, TEAM_HUMANS, EXTRAITEM_ARMOR)
                end
            end
        end
    end

    local now = CurTime()

    local zombieCount = 0

    for _, ply in player.Iterator() do
        if ply:Alive() and ply:Team() == TEAM_ZOMBIES then zombieCount = zombieCount + 1 end
    end

    for _, bot in player.Iterator() do
        if not bot:IsBot() then continue end
        if bot.LeadBot and bot:Alive() and bot:Team() == TEAM_ZOMBIES and IsValid(bot.ControllerBot) then
            local c = bot.ControllerBot

            if not bot.BloodRolled then
                bot.BloodRolled = true

                if not IsSpecialRole(bot) and zombieCount <= 3 and bot:GetAmmoPacks() >= 30
                and math_random() <= 0.20 then
                    BuyExtraItem(bot, TEAM_ZOMBIES, EXTRAITEM_BLOOD_SUCKING)
                end
            end

            if (c.NextMadnessRoll or 0) < now then
                c.NextMadnessRoll = now + 5

                if not IsSpecialRole(bot) and bot:Health() < 1000
                and bot:GetAmmoPacks() >= 30 and math_random() <= 0.125 then
                    BuyExtraItem(bot, TEAM_ZOMBIES, EXTRAITEM_ZOMBIE_MADNESS)
                end
            end

            if (c.NextAntidoteRoll or 0) < now then
                c.NextAntidoteRoll = now + 5

                if not bot.AntidotePending and not IsSpecialRole(bot) and bot:GetAmmoPacks() > 30
                and zombieCount > 1 and not HasNearbyZombieAlly(bot, 512) and math_random() <= 0.20 then
                    bot.AntidotePending = now + math.Rand(0.1, 2)
                    bot.AntidoteHold = true
                end
            end

            if bot.AntidotePending and bot.AntidotePending < now then
                bot.AntidotePending = nil

                if zombieCount > 1 and bot:GetAmmoPacks() > 30 and not HasNearbyZombieAlly(bot, 512) then
                    BuyExtraItem(bot, TEAM_ZOMBIES, EXTRAITEM_ANTIDOTE)
                end

                bot.AntidoteHold = nil
            end
        elseif bot.LeadBot then
            bot.AntidotePending = nil
            bot.AntidoteHold = nil
            bot.BloodRolled = nil
        end
    end

    for _, bot in player.Iterator() do
        if not bot:IsBot() then continue end
        if bot.LeadBot and bot:Alive() and bot:Team() == TEAM_HUMANS and IsValid(bot.ControllerBot) then
            local c = bot.ControllerBot

            if not c.NextTVirusRoll then
                c.NextTVirusRoll = now + math.Rand(20, 60)
            elseif c.NextTVirusRoll < now then
                c.NextTVirusRoll = now + math.Rand(20, 60)

                if not IsSpecialRole(bot) and bot:GetAmmoPacks() >= 30 and math_random() <= 0.15 then
                    local pos = bot:GetPos()
                    local near, allies = {}, 0

                    for _, ply in player.Iterator() do
                        if ply ~= bot and ply:Alive() and ply:Team() == TEAM_HUMANS
                        and ply:GetPos():DistToSqr(pos) <= 65536 then
                            near[#near + 1] = ply

                            if ply.LeadBot then allies = allies + 1 end
                        end
                    end

                    if allies >= 2 then
                        BuyExtraItem(bot, TEAM_HUMANS, EXTRAITEM_TVIRUS)
                        c.TVirusAt = now
                        c.TVirusTargets = near
                    end
                end
            end

            if c.TVirusAt then
                if now - c.TVirusAt >= 10 then
                    c.TVirusAt = nil
                    c.TVirusTargets = nil
                else
                    for i = 1, #c.TVirusTargets do
                    	local ply = c.TVirusTargets[i]
                        if IsValid(ply) and ply:Alive() and ply:Team() == TEAM_ZOMBIES then
                            c.TVirusAt = nil
                            c.TVirusTargets = nil

                            if not IsValid(c.Target) and math_random() <= 0.50 then
                                local zombie = NearestPlayer(bot, TEAM_ZOMBIES)

                                QueueAct(c, ACT_TVIRUS, 0.5, 1, "clear", nil, zombie and zombie:WorldSpaceCenter() or nil)
                            end

                            break
                        end
                    end
                end
            end
        end
    end
end)

hook.Add("StartCommand", "LeadBot_Buttons", function(bot, cmd)
    if not bot.LeadBot then return end

    if bot.PendingNoMove then
        bot.PendingNoMove = nil
        bot.NoMoveUntil = CurTime() + GetFreezeTime()
    end

    if IsHeld(bot) then
        local hc = bot.ControllerBot
        local back = IsValid(hc) and hc.LadderHoldUntil ~= nil and CurTime() < hc.LadderHoldUntil

        cmd:ClearButtons()
        cmd:ClearMovement()
        cmd:SetButtons(back and IN_BACK or 0)

        if IsValid(hc) and hc.ActAngles and hc.ActUntil and CurTime() < hc.ActUntil then
            cmd:SetViewAngles(hc.ActAngles)
        end

        return
    end

    local c = bot.ControllerBot
    if not IsValid(c) then return end

    local buttons = 0
    local human = bot:Team() == TEAM_HUMANS

    local breakableActive = IsValid(c.Breakable) and c.BreakableTime > CurTime()

    local target = breakableActive and c.Breakable or c.Target
    local wep = bot:GetActiveWeapon()

    if IsValid(wep) and wep:GetMaxClip1() > 0
    and (wep:Clip1() == 0
        or (not IsValid(target) and wep:Clip1() <= wep:GetMaxClip1() / 2
            and (c.ReloadGrace or 0) <= CurTime())) then
        buttons = bor(buttons, IN_RELOAD)
    end

    local attackingMainTarget = not breakableActive and target == c.Target
    local targetVisible = not attackingMainTarget or c.TargetVisible

    if IsValid(target) and targetVisible
    and (breakableActive or not c.AreaJump) and math_random(2) == 1
    and (breakableActive or not human or c.AttackTime <= CurTime()) then
        buttons = bor(buttons, IN_ATTACK)
    end

    local forceItemReady = c.ForceItemArmed and IsValid(wep) and wep:GetClass() == c.ForceItemClass

    if forceItemReady and c.NadeForce then
        if not c.NadeThrowAt then
            c.NadeThrowAt = CurTime() + 0.5
        end

        local readyAt = math_max(c.NadeThrowAt, wep:GetNextPrimaryFire() or 0)

        if not c.NadeThrown then
            if CurTime() >= readyAt and CurTime() < readyAt + 0.3 then
                buttons = bor(buttons, IN_ATTACK)
            elseif CurTime() >= readyAt + 0.3 then
                c.NadeThrown = true
            end
        end
    elseif forceItemReady then
        if math_random(2) == 1 then
            buttons = bor(buttons, IN_ATTACK)
        end
    end

    if human and IsValid(target) and c.CombatPosture == "crouch" and not c.Fleeing then
        buttons = bor(buttons, IN_DUCK)
    end

    if not human and IsValid(target) and bot:GetPos().z - target:GetPos().z > 40 then
        buttons = bor(buttons, IN_DUCK)
    end

    if bot:GetMoveType() == MOVETYPE_LADDER then
        local pos = c.goalPos
        local ang = ((pos + bot:GetCurrentViewOffset()) - bot:GetShootPos()):Angle()

        c.LookAt = Angle(pos.z > c:GetPos().z and -30 or 30, ang.y, 0)
        c.LookAtTime = CurTime() + 0.1
        c.NextJump = -1
        buttons = bor(buttons, IN_FORWARD)
    end

    if c.NextDuck > CurTime() and not c.AreaJump then
        buttons = bor(buttons, IN_DUCK)
    elseif c.NextJump == 0 then
        c.NextJump = CurTime() + 1
        buttons = bor(buttons, IN_JUMP)

        timer.Simple(0, function()
            if IsValid(c) then c.ForceDuckUntil = CurTime() + 1 end
        end)
    end

    if c.ForceDuckUntil and c.ForceDuckUntil > CurTime() then
        buttons = bor(buttons, IN_DUCK)
    end

    cmd:ClearButtons()
    cmd:ClearMovement()
    cmd:SetButtons(buttons)
end)

hook.Add("SetupMove", "LeadBot_Move", function(bot, mv, cmd)
    if not bot.LeadBot or not bot:Alive() then return end
    if IsHeld(bot) then
        local hc = bot.ControllerBot

        if IsValid(hc) and hc.ActAngles and hc.ActUntil and CurTime() < hc.ActUntil then
            bot:SetEyeAngles(hc.ActAngles)
        end

        if IsValid(hc) and hc.LadderHoldUntil ~= nil and CurTime() < hc.LadderHoldUntil then
            mv:SetForwardSpeed(-1200)
            mv:SetSideSpeed(0)

            return
        end

        mv:SetForwardSpeed(0)
        mv:SetSideSpeed(0)
        mv:SetUpSpeed(0)
        mv:SetMaxClientSpeed(0)
        mv:SetMaxSpeed(0)

        local vel = mv:GetVelocity()
        mv:SetVelocity(Vector(0, 0, vel.z))

        return
    end

    local c = IsValid(bot.ControllerBot) and bot.ControllerBot or MakeController(bot)
    local botTeam = bot:Team()
    local human = botTeam == TEAM_HUMANS
    local pos = bot:GetPos()
    local now = CurTime()

    if bot:GetMoveType() == MOVETYPE_LADDER then
        c.LadderSince = c.LadderSince or now

        if now - c.LadderSince > 5 then
            c.LadderSince = nil
            c.LadderHoldUntil = now + 1

            mv:SetForwardSpeed(-1200)
            mv:SetSideSpeed(0)

            return
        end
    else
        c.LadderSince = nil
    end

    if c:GetPos() ~= pos then c:SetPos(pos) end
    if c:GetAngles() ~= bot:EyeAngles() then c:SetAngles(bot:EyeAngles()) end

    if c.PosGen and c.P and c.TPos ~= c.PosGen then
        c.TPos = c.PosGen
        c.cur_segment = 2
        c.P:Compute(c, c.PosGen)
    end

    mv:SetForwardSpeed(1200)

    local target = c.Target

    if human then
        if IsValid(target) and (c.ForgetTarget < now or not target:Alive() or target:Team() == botTeam) then
            c.Target = nil
            c.ReloadGrace = now + 1
        end
    elseif IsValid(target) and (not target:Alive() or target:Team() ~= TEAM_HUMANS) then
        c.Target = nil
        c.ReloadGrace = now + 1
    end

    if not human and IsValid(c.ChaseHuman)
    and (not c.ChaseHuman:Alive() or c.ChaseHuman:Team() ~= TEAM_HUMANS) then
        c.ChaseHuman = nil
    end

    if c.NextScan < now then
        c.NextScan = now + 0.2

        if human then
            local hadTarget = IsValid(c.Target)
            local curDistSqr = hadTarget and pos:DistToSqr(c.Target:GetPos()) or nil
            local isVisible = false

            if hadTarget and c:CanSee(c.Target, false) then
                c.ForgetTarget = now + 3
                isVisible = true
            end

            local best = 2250000
            local found
            local visibleEnemies = 0

            for _, ply in player.Iterator() do
                if ply ~= bot and ply:Alive() and ply:Team() ~= botTeam then
                    local d = ply:GetPos():DistToSqr(pos)
                    local visible = c:CanSee(ply)

                    if visible then
                        visibleEnemies = visibleEnemies + 1

                        if d < best then
                            best = d
                            found = ply
                        end
                    end
                end
            end

            if visibleEnemies > 0 and c.Act and c.Act.cond == "clear" then
                c.Act = nil
            end

            if found then
                c.LastSeenPos = found:EyePos()

                if c.AtHidingSpot and not c.SpotAlert then
                    c.SpotAlert = true
                    bot.NextSearch = 0
                end
            end

            if visibleEnemies > 2 and not c.ForceItemClass
            and (c.NextItemRoll or 0) < now then
                c.NextItemRoll = now + 6

                if not IsSpecialRole(bot) and bot:GetAmmoPacks() >= 30 then
                    local roll = math_random()

                    if roll <= 0.05 then
                        BuyExtraItem(bot, TEAM_HUMANS, EXTRAITEM_ANTIDOTE_GRENADE)
                        c.ForceItemClass = ANTIDOTE_GRENADE
                        c.ForceItemDeadline = now + 2
                        c.ForceItemArmed = false
                    elseif roll <= 0.25 then
                        BuyExtraItem(bot, TEAM_HUMANS, EXTRAITEM_RPG)
                        c.ForceItemClass = "weapon_rpg"
                        c.ForceItemDeadline = now + 5
                        c.ForceItemArmed = false
                        c.RPGFired = false
                        c.RPGMissile = nil
                    end
                end
            end

            if found and found ~= c.Target
            and (not curDistSqr or best < curDistSqr * TARGET_SWITCH_MARGIN) then
                c.Target = found
                c.ForgetTarget = now + 3
                isVisible = true

                if not hadTarget then
                    c.AttackTime = now + math.Rand(0, 1)

                    local roll = math_random()
                    if roll <= 0.5 then
                        c.CombatPosture = "move"
                    elseif roll <= 0.8 then
                        c.CombatPosture = "crouch"
                    else
                        c.CombatPosture = "stand"
                    end

                    if not c.ForceItemClass then
                        local nade = bot:GetWeapon(FRAG_GRENADE)

                        if IsValid(nade) and math_random() <= 0.2 then
                            c.ForceItemClass = FRAG_GRENADE
                            c.ForceItemDeadline = now + 3
                            c.ForceItemArmed = false
                            c.NadeForce = true
                            c.NadeThrowAt = nil
                            c.NadeThrown = false
                        end
                    end
                end
            end

            c.TargetVisible = isVisible
        else
            local best = math.huge
            local nearest
            local curDistSqr = (IsValid(c.ChaseHuman) and c.ChaseHuman:Alive()
                and c.ChaseHuman:Team() == TEAM_HUMANS)
                and pos:DistToSqr(c.ChaseHuman:GetPos()) or nil

            for _, ply in player.Iterator() do
                if ply:Alive() and ply:Team() == TEAM_HUMANS then
                    local d = ply:GetPos():DistToSqr(pos)

                    if d < best then
                        best = d
                        nearest = ply
                    end
                end
            end

            if curDistSqr and nearest ~= c.ChaseHuman and best >= curDistSqr * TARGET_SWITCH_MARGIN then
                nearest = c.ChaseHuman
            end

            c.ChaseHuman = nearest
            c.Target = (nearest and c:CanSee(nearest)) and nearest or nil
            c.TargetVisible = IsValid(c.Target)

            if not c.ForceItemClass and (c.NextItemRoll or 0) < now
            and not IsSpecialRole(bot) and bot:GetAmmoPacks() > 15 then
                c.NextItemRoll = now + 1

                local visibleHumans = 0

                for _, ply in player.Iterator() do
                    if ply:Alive() and ply:Team() == TEAM_HUMANS and c:CanSee(ply) then
                        visibleHumans = visibleHumans + 1
                    end
                end

                if visibleHumans > 3 then
                    c.NextItemRoll = now + 6

                    if math_random() <= 0.30 then
                        BuyExtraItem(bot, TEAM_ZOMBIES, EXTRAITEM_INFECTION_BOMB)
                        c.ForceItemClass = INFECTION_GRENADE
                        c.ForceItemDeadline = now + 3
                        c.ForceItemArmed = false
                    end
                end
            end
        end
    end

    local stuck = bot:GetVelocity():Length2DSqr() <= 225

    local moveDir = bot:GetForward()

    if c.goalPos and c.goalPos ~= vector_origin then
        local toGoal = c.goalPos - pos
        toGoal.z = 0

        if toGoal:LengthSqr() > 1 then
            moveDir = toGoal:GetNormalized()
        end
    end

    local tr = util.QuickTrace(bot:EyePos(), moveDir * 45, bot)

    if IsValid(tr.Entity) then
        if tr.Entity:GetClass() == "prop_door_rotating" then
            tr.Entity:Fire("OpenAwayFrom", bot, 0)
        elseif BREAKABLE_CLASSES[tr.Entity:GetClass()] then
            c.Breakable = tr.Entity
            c.BreakableTime = now + 1
        end
    end

    local breakableActive = IsValid(c.Breakable) and c.BreakableTime > now

    if human then
        if IsValid(c.Target) then
            local dSqr = pos:DistToSqr(c.Target:GetPos())
            local fleeDistSqr = c.AtHidingSpot and HUMAN_FLEE_DISTSQR_HIDING or HUMAN_FLEE_DISTSQR
            c.Fleeing = dSqr <= fleeDistSqr

            if c.Fleeing then
                SetAtHidingSpot(c, false)

                if c.NextFlee < now then
                    c.PosGen = pos + (pos - c.Target:GetPos()):GetNormalized() * 500
                    c.NextFlee = now + 0.1
                end
            elseif c.CombatPosture == "move" then
                if bot.hidingspot and IsSpotTowardZombie(pos, bot.hidingspot, c.Target:GetPos()) then
                    c.PosGen = nil
                else
                    HumanSeekHidingSpot(bot, c, pos, now)
                end
            else
                c.PosGen = nil
            end
        else
            c.Fleeing = false
            HumanSeekHidingSpot(bot, c, pos, now)
        end
    else
        bot.hidingspot = nil

        if IsValid(c.ChaseHuman) and c.ChaseHuman:Alive() then
            c.PosGen = c.ChaseHuman:GetPos()
        elseif not c.PosGen or pos:DistToSqr(c.PosGen) < 5000 or c.LastSegmented < now then
            local spot = RandomSpot(c)

            if spot then
                c.PosGen = spot
                c.LastSegmented = now + 10
            end
        end
    end

    if human then
        if not c.NextLookCheck then c.NextLookCheck = now + math.Rand(0, 5) end

        if c.NextLookCheck <= now then
            c.NextLookCheck = now + 5

            if FindLookingPlayer(bot) then c.LookRecheckAt = now + 3 end
        end

        if c.LookRecheckAt and c.LookRecheckAt <= now then
            c.LookRecheckAt = nil

            local watcher = FindLookingPlayer(bot)

            if watcher and math_random() <= 0.30 then
                QueueAct(c, ACT_WATCHED, 0, 0, "clear", nil, watcher:EyePos())
            end
        end
    end

    local act = c.Act

    if act and act.at <= now then
        c.Act = nil

        local ok = true

        if act.cond == "clear" then
            ok = not IsValid(c.Target)
        elseif act.cond == "hide" then
            ok = c.AtHidingSpot and not IsValid(c.Target)
        end

        if human and ok then
            local lookPos = act.face

            if lookPos == "nearest" then
                local near = NearestPlayer(bot)
                lookPos = near and near:WorldSpaceCenter() or nil
            end

            if lookPos then FaceTowards(bot, lookPos) end

            c.ActAngles = bot:EyeAngles()

            RunAct(bot, act.name)

            local duration = ACT_DURATION[act.name] or 3
            local seq = bot:SelectWeightedSequence(ACT_COMMANDS[act.name] or ACT_IDLE)

            if seq and seq > 0 then
                duration = math_max(duration, bot:SequenceDuration(seq) + 0.2)
            end

            c.ActUntil = now + duration

            mv:SetForwardSpeed(0)
            mv:SetSideSpeed(0)
            mv:SetUpSpeed(0)
            mv:SetMaxClientSpeed(0)
            mv:SetMaxSpeed(0)

            local vel = mv:GetVelocity()
            mv:SetVelocity(Vector(0, 0, vel.z))

            return
        end
    end

    if human then
        if c.ForceItemClass then
            local done = now > (c.ForceItemDeadline or 0)
                or (c.NadeForce and c.NadeThrown)
                or (not c.NadeForce and c.ForceItemArmed and ForceItemDone(bot, c))

            if done then
                c.ForceItemClass = nil
                c.NadeForce = nil
                c.NadeThrowAt = nil
                c.NadeThrown = nil
            end
        end

        local wantMelee = c.MeleeToSpot and not c.AtHidingSpot
            and not IsValid(c.Target) and bot.hidingspot ~= nil

        local desired

        if c.ForceItemClass then
            desired = bot:GetWeapon(c.ForceItemClass)

            if IsValid(desired) then
                c.ForceItemArmed = true
            end
        end

        if not IsValid(desired) and wantMelee then
            desired = FindWeaponOfType(bot, WEAPON_MELEE)
        end

        if not IsValid(desired) then
            desired = FindWeaponOfType(bot, c.PreferSecondary and WEAPON_SECONDARY or WEAPON_PRIMARY)
                or FindWeaponOfType(bot, WEAPON_PRIMARY)
                or FindWeaponOfType(bot, WEAPON_SECONDARY)
        end

        if IsValid(desired) and bot:GetActiveWeapon() ~= desired then
            bot:SelectWeapon(desired:GetClass())
        end
    end

    if not human and c.ForceItemClass then
        local thrower = bot:GetWeapon(c.ForceItemClass)

        if IsValid(thrower) then
            c.ForceItemArmed = true
        end

        if now > (c.ForceItemDeadline or 0) or (c.ForceItemArmed and not IsValid(thrower)) then
            c.ForceItemClass = nil
            c.ForceItemArmed = false
            bot:SelectWeapon(ZOMBIE_FISTS)
        elseif IsValid(thrower) and bot:GetActiveWeapon() ~= thrower then
            bot:SelectWeapon(c.ForceItemClass)
        end
    end

    local segs = c.P and c.PosGen and c.P:GetAllSegments()
    local goal = segs and segs[c.cur_segment]
    local mva
    local onJumpArea = false

    if goal then
        if segs[c.cur_segment + 1]
        and Vector(pos.x, pos.y, 0):DistToSqr(Vector(goal.pos.x, goal.pos.y, 0)) < 100 then
            c.cur_segment = c.cur_segment + 1
            goal = segs[c.cur_segment]
        end

        local area = navmesh.GetNavArea(pos, 64)

        onJumpArea = area and area:IsValid() and bit.band(area:GetAttributes(), NAV_MESH_JUMP) ~= 0

        local jumping = goal.type > 1 or c.NextJump > now or onJumpArea

        if stuck and not jumping and not breakableActive then
            if c.NextCenter < now then
                c.strafeAngle = (c.strafeAngle == 1) and 2 or 1
                c.NextCenter = now + math.Rand(0.3, 0.65)
            elseif c.nextStuckJump < now then
                if not bot:Crouching() then c.NextJump = 0 end
                c.nextStuckJump = now + math.Rand(1, 2)
            end
        end

        if c.NextCenter > now and not jumping and not breakableActive then
            if c.strafeAngle == 1 then
                mv:SetSideSpeed(1500)
            elseif c.strafeAngle == 2 then
                mv:SetSideSpeed(-1500)
            else
                mv:SetForwardSpeed(-1500)
            end
        end

        if c.NextJump ~= 0 and c.NextJump < now
        and (goal.type > 1 or (onJumpArea and bot:IsOnGround())) then
            c.NextJump = 0
        end

        if bit.band(goal.area:GetAttributes(), NAV_MESH_CROUCH) ~= 0 then
            c.NextDuck = now + 0.1
        end

        c.goalPos = goal.pos

        if cvDev:GetBool() then c.P:Draw() end

        mva = ((goal.pos + bot:GetCurrentViewOffset()) - bot:GetShootPos()):Angle()
        mv:SetMoveAngles(mva)
    else
        mv:SetForwardSpeed(0)
    end

    c.AreaJump = onJumpArea

    if breakableActive then
        mv:SetForwardSpeed(0)
        mv:SetSideSpeed(0)
    end

    local lerp  = FrameTime() * math_random(8, 10)
    local lerpc = FrameTime() * 8

    local aimAt = breakableActive and c.Breakable or c.Target

    if onJumpArea and mva then
        bot:SetEyeAngles(Angle(0, mva.y, 0))
    elseif IsValid(aimAt) then
        local ang = (GetAimPos(aimAt) - bot:GetShootPos()):Angle()

        if human and aimAt:IsPlayer() then ang.p = ang.p + 2 end

        if not human and c.ForceItemArmed and c.ForceItemClass == INFECTION_GRENADE and aimAt == c.Target then
            local dist = pos:Distance(aimAt:GetPos())

            if dist < 512 then
                ang.p = ang.p + 5
            elseif dist > 1024 then
                ang.p = ang.p - 5
            end
        end

        if c.NadeForce and aimAt == c.Target then
            local dist = pos:Distance(aimAt:GetPos())

            if dist < 512 then
                ang = Angle(80, ang.y, 0)
            elseif dist > 1024 then
                ang.p = ang.p - 10
            end
        end

        bot:SetEyeAngles(ang)
    elseif mva then
        local ang = LerpAngle(lerpc, bot:EyeAngles(), c.LookAtTime > now and c.LookAt or mva)
        bot:SetEyeAngles(Angle(math.Clamp(math.NormalizeAngle(ang.p), -CALM_PITCH, CALM_PITCH), ang.y, 0))
    elseif bot.hidingspot then
        bot.NextSearch = bot.NextSearch or 0

        if bot.NextSearch < now then
            bot.NextSearch = now + math_random(2, 3)

            local yaw = math_random(-180, 180)

            if c.SpotAlert and c.LastSeenPos then
                local base = (c.LastSeenPos - bot:GetShootPos()):Angle().y
                yaw = math.NormalizeAngle(base + math_random(-ALERT_YAW, ALERT_YAW))
            end

            bot.SearchAngle = Angle(math_random(-CALM_PITCH, CALM_PITCH), yaw, 0)
        end

        bot:SetEyeAngles(LerpAngle(lerp, bot:EyeAngles(), bot.SearchAngle))
    end
end)

hook.Add("EntityTakeDamage", "LeadBot_Hurt", function(ply, dmg)
    if not (ply:IsPlayer() and ply.LeadBot) then return end

    local att = dmg:GetAttacker()
    local c = ply.ControllerBot

    if IsValid(c) and c.ActUntil then StopAct(ply, c) end

    if IsValid(att) and att:IsPlayer() and IsValid(c) then
        c.LookAt = ((att:GetPos() + VectorRand() * 128) - ply:GetPos()):Angle()
        c.LookAtTime = CurTime() + 2
    end
end)

hook.Add("PlayerDeath", "LeadBot_ActOnKill", function(victim, _, attacker)
    if not (IsValid(attacker) and attacker:IsPlayer() and attacker.LeadBot and attacker ~= victim) then return end
    if attacker:Team() ~= TEAM_HUMANS or victim:Team() ~= TEAM_ZOMBIES then return end

    local c = attacker.ControllerBot
    if not (IsValid(c) and attacker:Alive()) then return end

    for _, ply in player.Iterator() do
        if ply ~= victim and ply:Alive() and ply:Team() == TEAM_ZOMBIES then
            if math_random() <= 0.20 then
                QueueAct(c, ACT_KILL_GROUP, 1, 3, "clear")
            end

            return
        end
    end

    if math_random() <= 0.50 then
        QueueAct(c, ACT_LAST_KILL, 1, 2, nil, true, c.LastSeenPos or victim:WorldSpaceCenter())
    end
end)

hook.Add("PlayerSpawn", "LeadBot_Spawn", function(bot)
    if not bot.LeadBot then return end

    bot.hidingspot = nil
    bot.AntidoteHold = nil
    bot.BloodRolled = nil

    local c = IsValid(bot.ControllerBot) and bot.ControllerBot or MakeController(bot)

    c.Target = nil
    c.TargetVisible = false
    c.ReloadGrace = nil
    c.AreaJump = false
    c.Act = nil
    c.ActUntil = nil
    c.ActAngles = nil
    c.NextLookCheck = nil
    c.LookRecheckAt = nil
    c.LadderSince = nil
    c.LadderHoldUntil = nil
    c.SpotAlert = false
    c.LastSeenPos = nil
    c.PosGen = nil
    c.Fleeing = false
    c.ForceDuckUntil = nil
    c.NadeForce = nil
    c.NadeThrowAt = nil
    c.NadeThrown = nil
    c.Breakable = nil
    c.BreakableTime = nil
    c.PreferSecondary = math_random() <= 0.1
    SetAtHidingSpot(c, false)

    c.ForceItemClass = nil
    c.ForceItemArmed = false
    c.ForceItemDeadline = nil
    c.NextItemRoll = nil
    c.NextMadnessRoll = nil
    c.NextAntidoteRoll = nil
    c.NextTVirusRoll = nil
    c.TVirusAt = nil
    c.TVirusTargets = nil
    c.RPGFired = false
    c.RPGMissile = nil
    bot.AntidotePending = nil

    bot.NoMoveUntil = nil
    bot.PendingNoMove = math_random() <= 0.75

    timer.Simple(0, function()
        if not (IsValid(bot) and bot:Alive()) then return end

        if bot:Team() == TEAM_HUMANS and bot.LeadBotModel then
            bot:SetModel(bot.LeadBotModel)
        end

        StripWeaponsOfType(bot, WEAPON_PRIMARY)
        StripWeaponsOfType(bot, WEAPON_SECONDARY)
        StripWeaponsOfType(bot, WEAPON_MELEE)

        timer.Simple(math.Rand(0, 3), function()
            if not (IsValid(bot) and bot:Alive() and bot:Team() == TEAM_HUMANS) then return end

            local primary = RandomWeaponOfType(WEAPON_PRIMARY)
            if primary then bot:GiveWeapon(primary) end

            timer.Simple(math.Rand(0, 1), function()
                if not (IsValid(bot) and bot:Alive() and bot:Team() == TEAM_HUMANS) then return end

                local secondary = RandomWeaponOfType(WEAPON_SECONDARY)
                if secondary then bot:GiveWeapon(secondary) end

                timer.Simple(math.Rand(0, 1), function()
                    if not (IsValid(bot) and bot:Alive() and bot:Team() == TEAM_HUMANS) then return end

                    local melee = RandomWeaponOfType(WEAPON_MELEE)
                    if melee then bot:GiveWeapon(melee) end
                end)
            end)
        end)
    end)
end)

hook.Add("PlayerDisconnected", "LeadBot_Disconnect", function(bot)
    if IsValid(bot.ControllerBot) then
        bot.ControllerBot:Remove()
    end
end)
