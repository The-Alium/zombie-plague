if not isfunction(TauntCamera) then
    pcall(include, "player_class/taunt_camera.lua")
end

local TauntCam = isfunction(TauntCamera) and TauntCamera() or {
    ShouldDrawLocalPlayer = function() end,
    CreateMove = function() end,
    CalcView = function() end,
}

hook.Add("ShouldDrawLocalPlayer", "ZPTauntPlyDraw", function(ply)
    if TauntCam:ShouldDrawLocalPlayer(ply, ply:IsPlayingTaunt()) then
        return true
    end
end)

hook.Add("CreateMove", "ZpTauntMove", function(cmd)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if TauntCam:CreateMove(cmd, ply, ply:IsPlayingTaunt()) then
        return true
    end
end)

hook.Add("CalcView", "ZpTauntCamera", function(ply, pos, angles, fov)
    local view = {
        origin = pos,
        angles = angles,
        fov = fov
    }

    if TauntCam:CalcView(view, ply, ply:IsPlayingTaunt()) then
        return view
    end
end)
