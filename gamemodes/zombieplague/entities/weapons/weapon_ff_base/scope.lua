local scopeMat = surface.GetTextureID("sprites/scope_arc")

function SWEP:DrawHUD()
	local ply = self:GetOwner()
	local size_scope_w = math.floor(ScrH() * self.Secondary.ScopeWScale)
	local size_scope_h = math.floor(ScrH() * self.Secondary.ScopeHScale)
	local midX = ScrW() * 0.5
	local midY = ScrH() * 0.5
	local color = self.Secondary.ScopeColor

	--
	if self:GetInZoom() then
		local center_scope_w = math.floor(size_scope_w * 0.5)
		local center_scope_h = math.floor(size_scope_h * 0.5)
		local size_top = math.floor((ScrH() * 0.5) - math.floor(size_scope_h * 0.5) )

		--lines
		if self.Secondary.ZoomDrawLines then

			surface.SetDrawColor(2, 3, 2, 255)
			surface.DrawRect(0, ScrH() * 0.5, ScrW(), 1 )

			surface.SetDrawColor(2, 3, 2, 255)
			surface.DrawRect(ScrW() * 0.5, 0, 1, ScrH() )
		end

		local quad_w = math.floor(size_scope_w * 0.5)
		local quad_h = math.floor(size_scope_h * 0.5)

		surface.SetDrawColor(color.r, color.g, color.b, color.a)
		surface.SetTexture(scopeMat)

		surface.DrawTexturedRectUV(midX - quad_w, midY - quad_h, size_scope_w * 0.5, size_scope_h * 0.5, 1, 1, 0, 0)
		surface.DrawTexturedRectUV(midX, midY - quad_h, size_scope_w * 0.5, size_scope_h * 0.5, 0, 1, 1, 0)

		surface.DrawTexturedRectUV(midX - quad_w, midY, size_scope_w * 0.5, size_scope_h * 0.5, 1, 0, 0, 1)
		surface.DrawTexturedRectUV(midX, midY, size_scope_w * 0.5, size_scope_h * 0.5, 0, 0, 1, 1)

		local size = midX - center_scope_w
		surface.SetDrawColor(2, 3, 2, 255)

		--right
		surface.DrawRect(0, 0, size, ScrH())

		--left

		surface.DrawRect(ScrW() - size, 0, size, ScrH())

		--up
		surface.DrawRect(0, 0, ScrW(), size_top )

		--down
		surface.DrawRect(0, ScrH() - size_top, ScrW(), size_top )
	end
end