local table_copy = table.Copy

---@return table
local function copySound( name )
    local data = sound.GetProperties( name )
    data = table_copy( data or {} )   -- safe against nil
    data.name = name                  -- guarantee the required key
    return data
end

local function loadSounds( )
    timer.Simple( 0, function()
        local snd = copySound( "SmokeGrenade.Bounce" )
        snd.sound = {
            "frontfire/weapons/grenade/smoke/bounce1.wav",
            "frontfire/weapons/grenade/smoke/bounce2.wav",
            "frontfire/weapons/grenade/smoke/bounce3.wav",
        }
        sound.Add( snd )

        snd = copySound( "Flashbang.Bounce" )
        snd.sound = {
            "frontfire/weapons/grenade/flashbang/bounce1.wav",
            "frontfire/weapons/grenade/flashbang/bounce2.wav",
            "frontfire/weapons/grenade/flashbang/bounce3.wav",
        }
        sound.Add( snd )

        snd = copySound( "Weapon_USP.DetachSilencer" )
        snd.sound = {
            "frontfire/weapons/usp/usp_silencer_off.wav",
        }
        sound.Add( snd )

        snd = copySound( "Weapon_USP.AttachSilencer" )
        snd.sound = {
            "frontfire/weapons/usp/usp_silencer_on.wav",
        }
        sound.Add( snd )

        snd = copySound( "HEGrenade.Bounce" )
        snd.sound = {
            "frontfire/weapons/grenade/he/bounce1.wav",
            "frontfire/weapons/grenade/he/bounce2.wav",
            "frontfire/weapons/grenade/he/bounce3.wav",
        }
        sound.Add( snd )

        snd = copySound( "Player.WeaponSelectionClose" )
        snd.sound = {
            "frontfire/common/wpn_select.wav",
        }
        sound.Add( snd )

        snd = copySound( "Player.WeaponSelectionMoveSlot" )
        snd.sound = {
            "frontfire/common/wpn_moveselect.wav",
        }
        sound.Add( snd )

        snd = copySound( "Weapon_XM1014.InsertShell" )
        snd.sound = {
            "frontfire/weapons/xm1014/xm1014_insertshell.wav",
        }
        sound.Add( snd )

        snd = copySound( "Weapon_usp.SilencedShot" )
        snd.sound = {
            "frontfire/weapons/usp/usp1.wav",
            "frontfire/weapons/usp/usp2.wav",
        }
        sound.Add( snd )

        snd = copySound( "Weapon_M4a1.Silenced" )
        snd.sound = {
            "frontfire/weapons/m4a1/m4a1-1.wav",
        }
        sound.Add( snd )

        snd = copySound( "Weapon_M4a1.Clipout" )
        snd.sound = {
            "frontfire/weapons/m4a1/m4a1_clipout.wav",
        }
        sound.Add( snd )

        snd = copySound( "Weapon_M4a1.Clipin" )
        snd.sound = {
            "frontfire/weapons/m4a1/m4a1_clipin.wav",
        }
        sound.Add( snd )

        snd = copySound( "BaseExplosionEffect.Sound" )
        snd.sound = {
            "frontfire/weapons/explode1.wav",
            "frontfire/weapons/explode2.wav",
            "frontfire/weapons/explode3.wav",
        }
        sound.Add( snd )

        snd = copySound( "Weapon_M3.Insertshell" )
        snd.sound = {
            "frontfire/weapons/m3/m3_insertshell.wav",
        }
        sound.Add( snd )

        snd = copySound( "Default.Zoom" )
        snd.sound = {
            "frontfire/weapons/zoom.wav",
        }
        sound.Add( snd )

        snd = copySound( "Weapon_FAMAS.Clipin" )
        snd.sound = {
            "frontfire/weapons/famas/famas_clipin.wav",
        }
        sound.Add( snd )

        snd = copySound( "Weapon_FAMAS.Clipout" )
        snd.sound = {
            "frontfire/weapons/famas/famas_clipout.wav",
        }
        sound.Add( snd )

        snd = copySound( "Weapon_M4A1.Silencer_Off" )
        snd.sound = {
            "frontfire/weapons/m4a1/m4a1_silencer_off.wav",
        }
        sound.Add( snd )

        -- Исходный код уже использовал 'or {}', но copySound теперь включает эту логику
        snd = copySound( "Weapon_M4A1.Silencer_On" )
        snd.sound = {
            "frontfire/weapons/m4a1/m4a1_silencer_on.wav",
        }
        sound.Add( snd )

        snd = copySound( "nvg.on" )
        snd.sound = {
            "frontfire/items/nvg_on.wav",
        }
        sound.Add( snd )

        snd = copySound( "nvg.off" )
        snd.sound = {
            "frontfire/items/nvg_off.wav",
        }
        sound.Add( snd )

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/scout/scout_clipout.wav",
            volume = 1,
            name = "Weapon_Scout.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/scout/scout_clipin.wav",
            volume = 1,
            name = "Weapon_Scout.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/scout/scout_bolt.wav",
            volume = 1,
            name = "Weapon_Scout.Bolt",
        })

        sound.Add({
            level = 318,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/scout/scout_fire-1.wav",
            volume = 1,
            name = "Weapon_Scout.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/g3sg1/g3sg1_slide.wav",
            volume = 1,
            name = "Weapon_G3SG1.Slide",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/g3sg1/g3sg1_clipout.wav",
            volume = 1,
            name = "Weapon_G3SG1.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/g3sg1/g3sg1_clipin.wav",
            volume = 1,
            name = "Weapon_G3SG1.Clipin",
        })

        sound.Add({
            level = 356,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/g3sg1/g3sg1-1.wav",
            volume = 1,
            name = "Weapon_G3SG1.Single",
        })

        sound.Add({
            level = 344,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/xm1014/xm1014-1.wav",
            volume = 1,
            name = "Weapon_XM1014.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/sg550/sg550_clipout.wav",
            volume = 1,
            name = "Weapon_SG550.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/sg550/sg550_clipin.wav",
            volume = 1,
            name = "Weapon_SG550.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/sg550/sg550_boltpull.wav",
            volume = 1,
            name = "Weapon_SG550.Boltpull",
        })

        sound.Add({
            level = 356,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/sg550/sg550-1.wav",
            volume = 1,
            name = "Weapon_SG550.Single",
        })

        sound.Add({
            level = 347,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/famas/famas-1.wav",
            volume = 1,
            name = "Weapon_FAMAS.Single",
        })

        sound.Add({
            level = 344,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/m4a1/m4a1_unsil-1.wav",
            volume = 1,
            name = "Weapon_M4A1.Single",
        })

        sound.Add({
            level = 377,
            channel = CHAN_WEAPON,
            pitch = 100,
            sound = "frontfire/weapons/awp/awp1.wav",
            volume = 1,
            name = "Weapon_AWP.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = { 95, 105, },
            sound = "frontfire/weapons/ak47/ak47_clipout.wav",
            volume = 1,
            name = "Weapon_AK47.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = { 95, 105, },
            sound = "frontfire/weapons/ak47/ak47_clipin.wav",
            volume = 1,
            name = "Weapon_AK47.Clipin",
        })

        sound.Add({
            level = 344,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/ak47/ak47-1.wav",
            volume = 1,
            name = "Weapon_AK47.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/ump45/ump45_clipout.wav",
            volume = 1,
            name = "Weapon_UMP45.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/ump45/ump45_clipin.wav",
            volume = 1,
            name = "Weapon_UMP45.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/ump45/ump45_boltslap.wav",
            volume = 1,
            name = "Weapon_UMP45.Boltslap",
        })

        sound.Add({
            level = 337,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/ump45/ump45-1.wav",
            volume = 1,
            name = "Weapon_UMP45.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = { 95, 105, },
            sound = "frontfire/weapons/usp/usp_slideback2.wav",
            volume = 1,
            name = "Weapon_USP.Slideback2",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = { 95, 105, },
            sound = "frontfire/weapons/usp/usp_clipout.wav",
            volume = 1,
            name = "Weapon_USP.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = { 95, 105, },
            sound = "frontfire/weapons/usp/usp_clipin.wav",
            volume = 1,
            name = "Weapon_USP.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = { 95, 105, },
            sound = "frontfire/weapons/usp/usp_sliderelease.wav",
            volume = 1,
            name = "Weapon_USP.Sliderelease",
        })

        sound.Add({
            level = 331,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/usp/usp_unsil-1.wav",
            volume = 1,
            name = "Weapon_USP.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/elite/elite_reloadstart.wav",
            volume = 1,
            name = "Weapon_ELITE.Reloadstart",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/elite/elite_clipout.wav",
            volume = 1,
            name = "Weapon_ELITE.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/elite/elite_rightclipin.wav",
            volume = 1,
            name = "Weapon_ELITE.Rclipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/elite/elite_leftclipin.wav",
            volume = 1,
            name = "Weapon_ELITE.Lclipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/elite/elite_sliderelease.wav",
            volume = 1,
            name = "Weapon_ELITE.Sliderelease",
        })

        sound.Add({
            level = 331,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/elite/elite-1.wav",
            volume = 1,
            name = "Weapon_ELITE.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/tmp/tmp_clipout.wav",
            volume = 1,
            name = "Weapon_TMP.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/tmp/tmp_clipin.wav",
            volume = 1,
            name = "Weapon_TMP.Clipin",
        })

        sound.Add({
            level = 318,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/tmp/tmp-1.wav",
            volume = 1,
            name = "Weapon_TMP.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/DEagle/de_slideback.wav",
            volume = 1,
            name = "Weapon_DEagle.Slideback",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/DEagle/de_clipout.wav",
            volume = 1,
            name = "Weapon_DEagle.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/DEagle/de_clipin.wav",
            volume = 1,
            name = "Weapon_DEagle.Clipin",
        })

        sound.Add({
            level = 339,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/DEagle/deagle-1.wav",
            volume = 1,
            name = "Weapon_DEagle.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/sg552/sg552_clipout.wav",
            volume = 1,
            name = "Weapon_SG552.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/sg552/sg552_clipin.wav",
            volume = 1,
            name = "Weapon_SG552.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/sg552/sg552_boltpull.wav",
            volume = 1,
            name = "Weapon_SG552.Boltpull",
        })

        sound.Add({
            level = 347,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/sg552/sg552-1.wav",
            volume = 1,
            name = "Weapon_SG552.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/p90/p90_cliprelease.wav",
            volume = 1,
            name = "Weapon_P90.Cliprelease",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/p90/p90_clipout.wav",
            volume = 1,
            name = "Weapon_P90.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/p90/p90_clipin.wav",
            volume = 1,
            name = "Weapon_P90.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/p90/p90_boltpull.wav",
            volume = 1,
            name = "Weapon_P90.Boltpull",
        })

        sound.Add({
            level = 337,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/p90/p90-1.wav",
            volume = 1,
            name = "Weapon_P90.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/p228/p228_slideback.wav",
            volume = 1,
            name = "Weapon_P228.Slideback",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/p228/p228_clipout.wav",
            volume = 1,
            name = "Weapon_P228.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/p228/p228_clipin.wav",
            volume = 1,
            name = "Weapon_P228.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/p228/p228_sliderelease.wav",
            volume = 1,
            name = "Weapon_P228.Sliderelease",
        })

        sound.Add({
            level = 331,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/p228/p228-1.wav",
            volume = 1,
            name = "Weapon_P228.Single",
        })

        sound.Add({
            level = 347,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/m3/m3-1.wav",
            volume = 1,
            name = "Weapon_M3.Single",
        })

        sound.Add({
            level = 344,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/m249/m249-1.wav",
            volume = .6,
            name = "Weapon_M249.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/aug/aug_boltpull.wav",
            volume = 1,
            name = "FFWeapon_AUG.Boltpull",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/aug/aug_clipout.wav",
            volume = 1,
            name = "FFWeapon_AUG.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/aug/aug_clipin.wav",
            volume = 1,
            name = "FFWeapon_AUG.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/aug/aug_boltslap.wav",
            volume = 1,
            name = "FFWeapon_AUG.Boltslap",
        })

        sound.Add({
            level = 347,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/aug/aug-1.wav",
            volume = 1,
            name = "Weapon_AUG.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/galil/galil_clipout.wav",
            volume = 1,
            name = "Weapon_Galil.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/galil/galil_clipin.wav",
            volume = 1,
            name = "Weapon_Galil.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/galil/galil_boltpull.wav",
            volume = 1,
            name = "Weapon_Galil.Boltpull",
        })

        sound.Add({
            level = 347,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/galil/galil-1.wav",
            volume = 1,
            name = "Weapon_Galil.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/mac10/mac10_clipout.wav",
            volume = 1,
            name = "Weapon_MAC10.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/mac10/mac10_clipin.wav",
            volume = 1,
            name = "Weapon_MAC10.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/mac10/mac10_boltpull.wav",
            volume = 1,
            name = "Weapon_MAC10.Boltpull",
        })

        sound.Add({
            level = 337,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/mac10/mac10-2.wav",
            volume = 1,
            name = "Weapon_MAC10.Single",
        })

        sound.Add({
            level = 75,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/arx160/clipout.wav",
            volume = 1,
            name = "ARX160.ClipOut",
        })

        sound.Add({
            level = 75,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/arx160/clipin.wav",
            volume = 1,
            name = "ARX160.ClipIn",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/fiveseven/fiveseven_slideback.wav",
            volume = 1,
            name = "Weapon_FiveSeven.Slideback",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/fiveseven/fiveseven_clipout.wav",
            volume = 1,
            name = "Weapon_FiveSeven.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/fiveseven/fiveseven_clipin.wav",
            volume = 1,
            name = "Weapon_FiveSeven.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/fiveseven/fiveseven_sliderelease.wav",
            volume = 1,
            name = "Weapon_FiveSeven.Sliderelease",
        })

        sound.Add({
            level = 331,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/fiveseven/fiveseven-1.wav",
            volume = 1,
            name = "Weapon_FiveSeven.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/mp5navy/mp5_clipout.wav",
            volume = 1,
            name = "FFWeapon_MP5Navy.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/mp5navy/mp5_clipin.wav",
            volume = 1,
            name = "FFWeapon_MP5Navy.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/mp5navy/mp5_slideback.wav",
            volume = 1,
            name = "FFWeapon_MP5Navy.Slideback",
        })

        sound.Add({
            level = 337,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/mp5navy/mp5-1.wav",
            volume = 1,
            name = "Weapon_MP5Navy.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/glock/glock_slideback.wav",
            volume = 1,
            name = "Weapon_Glock.Slideback",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/glock/glock_clipout.wav",
            volume = 1,
            name = "Weapon_Glock.Clipout",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/glock/glock_clipin.wav",
            volume = 1,
            name = "Weapon_Glock.Clipin",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/glock/glock_slideback.wav",
            volume = 1,
            name = "Weapon_Glock.Sliderelease",
        })

        sound.Add({
            level = 331,
            channel = 1,
            pitch = 100,
            sound = "frontfire/weapons/glock/glock18-1.wav",
            volume = 1,
            name = "Weapon_Glock.Single",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/DEagle/de_deploy.wav",
            volume = 1,
            name = "Weapon_DEagle.Deploy",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/famas/famas_forearm.wav",
            volume = 1,
            name = "Weapon_FAMAS.Forearm",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/m4a1/m4a1_deploy.wav",
            volume = 1,
            name = "Weapon_M4A1.Deploy",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/m4a1/m4a1_boltpull.wav",
            volume = 1,
            name = "Weapon_M4A1.Boltpull",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = { 95, 105, },
            sound = "frontfire/weapons/ak47/ak47_boltpull.wav",
            volume = 1,
            name = "Weapon_AK47.BoltPull",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = { 95, 105, },
            sound = "frontfire/weapons/usp/usp_slideback.wav",
            volume = 1,
            name = "Weapon_USP.Slideback",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/elite/elite_deploy.wav",
            volume = 1,
            name = "Weapon_ELITE.Deploy",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/p228/p228_slidepull.wav",
            volume = 1,
            name = "Weapon_P228.Slidepull",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/m3/m3_pump.wav",
            volume = 1,
            name = "Weapon_M3.Pump",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/aug/aug_forearm.wav",
            volume = 1,
            name = "Weapon_AUG.Forearm",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/galil/galil_boltpull.wav",
            volume = 1,
            name = "Weapon_Galil.Boltpull",
        })

        sound.Add({
            level = 326,
            channel = 3,
            pitch = 100,
            sound = "frontfire/weapons/fiveseven/fiveseven_slidepull.wav",
            volume = 1,
            name = "Weapon_FiveSeven.Slidepull",
        })

        sound.Add({
            name = "HL2Player.FlashlightOn",
            sound = "frontfire/items/flashlight1.wav",
            channel = CHAN_ITEM,
            pitch = 100,
            volume = 1,
        })

        sound.Add({
            name = "HL2Player.FlashlightOff",
            sound = "frontfire/items/flashlight1.wav",
            channel = CHAN_ITEM,
            pitch = 80,
            volume = 1,
        })

        sound.Add({
            name = "SprayCan.Paint",
            sound = "frontfire/player/sprayer.wav",
            channel = CHAN_ITEM,
            pitch = 100,
            volume = 1,
        })

        sound.Add( {
            name = "Player.FallDamage",
            sound = {
                "frontfire/player/pl_fallpain1.wav",
                "frontfire/player/pl_fallpain2.wav",
                "frontfire/player/pl_fallpain3.wav",
            },
            channel = CHAN_BODY,
            pitch = 100,
            volume = 1,
        } )
    end )
end

timer.Simple( 0.25, loadSounds )
