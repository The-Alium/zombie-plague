local TauntCamera = TauntCamera()

hook.Add("ShouldDrawLocalPlayer", "ZPTauntPlyDraw", function(ply)
    if TauntCamera:ShouldDrawLocalPlayer(ply, ply:IsPlayingTaunt()) then
        return true
    end
end)

hook.Add("CreateMove", "ZpTauntMove", function(cmd)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if TauntCamera:CreateMove(cmd, ply, ply:IsPlayingTaunt()) then
        return true
    end
end)

hook.Add("CalcView", "ZpTauntCamera", function(ply, pos, angles, fov)
    local view = {
        origin = pos,
        angles = angles,
        fov = fov
    }

    if TauntCamera:CalcView(view, ply, ply:IsPlayingTaunt()) then
        return view
    end
end)
