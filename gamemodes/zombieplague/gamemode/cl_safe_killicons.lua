
local ZP = ZombiePlague
local safe_killicon = ZP.safe_killicon

surface.CreateFont( "SafeKillIconFallback", {
	font = "csd",
	weight = "800",
	size = ScreenScale( 16 ),
	antialiasing = true,
} )

local DEFAULT_FALLBACK_COLOR = Color( 255, 80, 0, 255 )

local function IsMaterialBroken( mat )

	if ( not mat or mat:IsError() ) then return true end

	local baseTexture = mat:GetTexture( "$basetexture" )
	if ( not baseTexture or baseTexture:IsError() ) then return true end

	return false

end

--[[
	safe_killicon.Add( class, path, color, fallbackChar, fallbackFont )

	class         - как в killicon.Add
	path          - как в killicon.Add (путь к материалу без materials/ и без .vmt)
	color         - Color(), как в killicon.Add
	fallbackChar  - символ для fallback-иконки, если текстура не загрузилась
	fallbackFont  - (необязательно) свой шрифт для fallback, иначе SafeKillIconFallback
--]]
function safe_killicon.Add( class, path, color, fallbackIcon )

	color = color or DEFAULT_FALLBACK_COLOR
	fallbackChar = fallbackChar or "?"
	fallbackFont = fallbackFont or "SafeKillIconFallback"

	local mat = Material( path )

	if ( IsMaterialBroken( mat ) ) then

		print("no killicon: ", class, "using fallback: ", fallbackIcon)

		killicon.Add( class, fallbackIcon, color )

	else

		killicon.Add( class, path, color )

	end

end
