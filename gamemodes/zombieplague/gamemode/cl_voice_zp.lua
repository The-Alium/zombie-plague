local PANEL = {}
local PlayerVoicePanels = {}

local BASE_W, BASE_H = 1920, 1080

local function S(value)
	return math.floor(value * math.min(ScrW() / BASE_W, ScrH() / BASE_H) + 0.5)
end

local function CreateVoiceFont()
	surface.CreateFont( "GModVoiceNotify", {
		font	= "coolvetica",
		size	= math.max( 12, S( 26 ) ),
		weight	= 200,
		blursize = 1,
		scanlines = 0,
		antialias = true,
		underline = false,
		italic = false,
		strikeout = false,
		symbol = false,
		rotary = false,
		shadow = false,
		additive = false,
		outline = false,
	} )
end

CreateVoiceFont()

function PANEL:Init()

	self.LabelName = vgui.Create( "DLabel", self )
	self.LabelName:Dock( FILL )

	self.Avatar = vgui.Create( "AvatarImage", self )
	self.Avatar:Dock( LEFT )

	self.Color = color_transparent

	self:ApplyScale()
	self:Dock( BOTTOM )

end

function PANEL:ApplyScale()

	local avatarSize = S( 32 )
	local padding = S( 4 )
	local margin = S( 2 )

	self.LabelName:SetFont( "GModVoiceNotify" )
	self.LabelName:DockMargin( S( 8 ), 0, 0, 0 )
	self.Avatar:SetSize( avatarSize, avatarSize )

	self:SetSize( S( 213 ), avatarSize + padding * 2 )
	self:DockPadding( padding, padding, padding, padding )
	self:DockMargin( margin, margin, margin, margin )

	if ( IsValid( self.ply ) ) then
		self.Avatar:SetPlayer( self.ply, avatarSize > 32 and 64 or 32 )
	end

	self:InvalidateLayout()

end

function PANEL:Setup( ply )

	self.ply = ply
	self.LabelName:SetText( ply:Nick() )
	self.Avatar:SetPlayer( ply, S( 32 ) > 32 and 64 or 32 )

	self.Color = hook.Run( "GetTeamColor", ply )
	self.LabelName:SetColor( self.Color )

	self:InvalidateLayout()

end

function PANEL:ChangeColor( ply )
	self.Color = hook.Run( "GetTeamColor", ply )
	self.LabelName:SetColor( self.Color )
end

function PANEL:Paint( w, h )

	if ( !IsValid( self.ply ) ) then self:Remove() return end
	draw.RoundedBox( S( 6 ), 0, 0, w, h, Color( 0, self.ply:VoiceVolume() * 255, 0, 200 ) )

	if ( IsValid( self.ply ) ) then
		self.LabelName:SetText( self.ply:Nick() )
	end

	if ( self.fadeAnim ) then
		self.fadeAnim:Run()
	end

end

--[[ function PANEL:Think()
	self.LabelName:SetColor( self.Color )
	print( self.Color )
end ]]


function PANEL:FadeOut( anim, delta, data )

	if ( anim.Finished ) then

		if ( IsValid( PlayerVoicePanels[ self.ply ] ) ) then
			PlayerVoicePanels[ self.ply ]:Remove()
			PlayerVoicePanels[ self.ply ] = nil
			return
		end

	return end

	self:SetAlpha( 255 - ( 255 * delta ) )
end

derma.DefineControl( "VoiceNotify", "", PANEL, "DPanel" )

function GM:PlayerStartVoice( ply )

	if ( !IsValid( g_VoicePanelList ) ) then return end

	-- There'd be an exta one if voice_loopback is on, so remove it.
	GAMEMODE:PlayerEndVoice( ply )


	if ( IsValid( PlayerVoicePanels[ ply ] ) ) then

		if ( PlayerVoicePanels[ ply ].fadeAnim ) then
			PlayerVoicePanels[ ply ].fadeAnim:Stop()
			PlayerVoicePanels[ ply ].fadeAnim = nil
		end

		PlayerVoicePanels[ ply ]:SetAlpha( 255 )

		return

	end

	if ( !IsValid( ply ) ) then return end

	local pnl = g_VoicePanelList:Add( "VoiceNotify" )
	pnl:Setup( ply )

	PlayerVoicePanels[ ply ] = pnl

end

local function VoiceClean()

	for k, v in pairs( PlayerVoicePanels ) do

		if ( !IsValid( k ) ) then
			GAMEMODE:PlayerEndVoice( k )
		end

	end

end
timer.Create( "VoiceClean", 10, 0, VoiceClean )

function GM:PlayerEndVoice( ply )

	if ( IsValid( PlayerVoicePanels[ ply ] ) ) and IsValid(ply) then

		if ( PlayerVoicePanels[ ply ].fadeAnim ) then return end

		PlayerVoicePanels[ ply ].fadeAnim = Derma_Anim( "FadeOut", PlayerVoicePanels[ ply ], PlayerVoicePanels[ ply ].FadeOut )
		PlayerVoicePanels[ ply ].fadeAnim:Start( 2 )

		PlayerVoicePanels[ ply ]:ChangeColor( ply )

	else
		if ( IsValid( PlayerVoicePanels[ ply ] ) ) then
			PlayerVoicePanels[ ply ]:Remove()
		end
		PlayerVoicePanels[ ply ] = nil

	end

end

local function LayoutVoiceList()

	if ( !IsValid( g_VoicePanelList ) ) then return end

	local width = S( 213 )

	g_VoicePanelList:SetPos( ScrW() - width - S( 30 ), ScrH() * 0.13 )
	g_VoicePanelList:SetSize( width, ScrH() * 0.74 )

end

local function CreateVoiceVGUI()

	g_VoicePanelList = vgui.Create( "DPanel" )

	g_VoicePanelList:ParentToHUD()
	LayoutVoiceList()
	g_VoicePanelList:SetPaintBackground( false )
	g_VoicePanelList:SetBackgroundColor(Color(255,0,0))

end

hook.Add( "InitPostEntity", "CreateVoiceVGUI", CreateVoiceVGUI )

hook.Add( "OnScreenSizeChanged", "RescaleVoiceVGUI", function()

	CreateVoiceFont()
	LayoutVoiceList()

	for _, pnl in pairs( PlayerVoicePanels ) do
		if ( IsValid( pnl ) ) then pnl:ApplyScale() end
	end

end )