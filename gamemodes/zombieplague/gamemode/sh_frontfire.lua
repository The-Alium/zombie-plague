local ZP = ZombiePlague

local game_AddAmmoType = game.AddAmmoType
local lang_Add = CLIENT and language.Add
function ZP.FFAddAmmoType(ammoname, printname)
	game_AddAmmoType({
		name = ammoname,
		dmgtype = DMG_BULLET,
		tracer = nil,
		force = 0,
	})

	if CLIENT then
		lang_Add(ammoname .. "_ammo", printname)
	end

	hook.Run("FFAddAmmoType", ammoname, printname)
end

function ZP.FFCopySound(snd)
	local tbl = table.Copy(sound.GetProperties(snd))
	if tbl then
		tbl.name = "FF" .. tbl.name

		sound.Add(tbl)
	end
end

local entMeta = FindMetaTable("Entity")

function entMeta:GetPlayerSpectatorsInEyes()
	local t = {}
	for _, v in player.Iterator() do
		if v:GetObserverMode() == OBS_MODE_IN_EYE and v:GetObserverTarget() == self then
			t[#t + 1] = v
		end
	end

	return t
end
if SERVER then
	hook.Add( "PreRegisterSWEP", "ReplaceFunction", function( swep, class )
		--if swep.IsFrontfireWep and swep.Primary then
			swep.Primary.DefaultClip = swep.Primary.ClipSize
			local dmgforce = (swep.Primary.Damage or 0) * 3
			if not swep.DamageForce then
				swep.DamageForce = math.Clamp(dmgforce, 175, 300)
			end
		--end
	end)
end
