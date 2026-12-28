local ZP = ZombiePlague
local PModelsManager = ZP.PModelsManager

do
	local init = { PMs =
    {
        ["PMPhoenix"] = { Model = "models/player/phoenix.mdl", Color = Vector(50/255, 50/255, 50/255) },
        ["PMElite"] = { Model = "models/player/leet.mdl", Color = Vector(80/255, 90/255, 0) },
        ["PMArctic"] = { Model = "models/player/arctic.mdl", Color = Vector(1, 1, 1) },
        ["PMGuerrilla"] = { Model = "models/player/guerilla.mdl", Color = Vector(220/255, 0, 0) },
        ["PMSEAL"] = { Model = "models/player/urban.mdl" },
        ["PMGSG9"] = { Model = "models/player/riot.mdl" },
        ["PMSAS"] = { Model = "models/player/gasmask.mdl" },
        ["PMGIGN"] = { Model = "models/player/swat.mdl" },

        -- Additional PMs
        ["PMPhoenix_Alt"] = { Model = "models/player/alt_phoenix.mdl" },
        ["PMYakudza"] = { Model = "models/player/akunin.mdl" },
        ["PMArctic_Alt"] = { Model = "models/player/arctic_alt.mdl" },
        ["PMGuerrilla_Alt"] = { Model = "models/player/midwest_millitia.mdl" },
        ["PMSeparatist"] = { Model = "models/east_separ/east_separatist.mdl" },
        ["PMCommander"] = { Model = "models/player/ct_commander.mdl" },
        ["PMGSG9_Alt"] = { Model = "models/player/arctic_swat.mdl" },
        ["PMSAS_Alt"] = { Model = "models/player/ct_alt_sas.mdl" },
        ["PMSpetsnaz"] = { Model = "models/player/ct_spetsnaz.mdl" },
        ["PMNOCS"] = { Model = "models/player/nocs.mdl" },
        ["PMHatsuneMiku"] = { Model = "models/vocaloid/hatsune_miku_v3/hatsune_miku_v3_player.mdl" },
        ["PMUmbrellaUnit"] = { Model = "models/player/umbrella_corp_zp.mdl" },
    },
}
	local _zp_dst = ZombiePlague.PModelsManager
	for _zp_k, _zp_v in pairs(init) do
		_zp_dst[_zp_k] = _zp_v
	end
end

local PMValidationTable = {}

function PModelsManager:SetPMForPly(ply, modelpath)
    local found = false
    local color
    for k, v in pairs(PModelsManager.PMs) do
        if v.Model == modelpath or k == modelpath then
            found = true
            modelpath = v.Model
            color = v.Color
            break
        end
    end

    if found then
	    ply.ChosenPM = modelpath
        ply.PMColor = color
    end
end

function PModelsManager:CheckAdditionalPMs()
    for id, data in pairs(PModelsManager.PMs) do
        if file.Exists(data.Model, "GAME") then
            PMValidationTable[id] = true
        else
            PMValidationTable[id] = false
        end
    end
end


net.Receive("SetPM", function(len, ply)
    PModelsManager:SetPMForPly(ply, net.ReadString())
end)

net.Receive("RequestAdditionalPMs", function(len, ply)
    PModelsManager:CheckAdditionalPMs()
    net.Start("AdditionalPMs")
    net.WriteTable(PMValidationTable)
    net.Send(ply)
end)

util.AddNetworkString("SetPM")
util.AddNetworkString("RequestAdditionalPMs")
util.AddNetworkString("AdditionalPMs")
