AddCSLuaFile( )
ENT.Base = "grenade_zombie"
ENT.Type = "anim"
ENT.PrintName = "Green Zombie Grenade"
ENT.Author = "denomito"
ENT.Spawnable = false
ENT.StopSoundTime = 10
ENT.Model = Model( "models/weapons/w_eq_smokegrenade.mdl" )
ENT.DistanceScanPlayer = 60 ^ 2

if SERVER then
	---@diagnostic disable-next-line: duplicate-set-field
    function ENT:OnSpawn( )
        self.MinExplode = CurTime( ) + 0.3

        timer.Simple( 8, function( )
            if IsValid( self ) then
                self:Explode( )
            end
        end )
    end

    local function inRangePlayer( self )
        local dist_need = self.DistanceScanPlayer
        local pos = self:WorldSpaceCenter( )
        for _, v in player.Iterator( ) do
            if v:Alive( ) and (v:GetPos( ):DistToSqr( pos ) <= dist_need or v:EyePos():DistToSqr( pos ) <= dist_need ) then
                return true
            end
        end

        return false
    end

    local function think( self )
        local length = self:GetTrueSpeed( )

        if CurTime( ) >= self.MinExplode then
            if not self.isNoMove and length <= 10 then
                self:SetMoveType( MOVETYPE_NONE )
                self.isNoMove = true
            end

            if not self.Exloded and inRangePlayer( self ) then
                timer.Simple( 0.16, function( )
                    if IsValid( self ) then
                        self:Explode( )
                    end
                end )

                self.Exloded = true
            end
        end
    end

    function ENT:Think2( )
        think( self )
    end

    function ENT:Touch2( )
        think( self )
    end
end
