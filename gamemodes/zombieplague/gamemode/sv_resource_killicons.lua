local KillIconMaterials = {
	"killicon/infection/infectionv2",
	"killicon/claws/claws",
	"killicon/lastArgument/lastArgument",
}

local function AddResourceFile( relPath )

	local vmtPath = "materials/" .. relPath .. ".vmt"
	local vtfPath = "materials/" .. relPath .. ".vtf"

	if ( file.Exists( vmtPath, "GAME" ) ) then
		resource.AddFile( vmtPath )
	else
		print("vmt not found", vmtPath)
	end

	if ( file.Exists( vtfPath, "GAME" ) ) then
		resource.AddFile( vtfPath )
	else
		print("vtf not found", vtfPath)
	end

end

for i = 1, #KillIconMaterials do
	local relPath = KillIconMaterials[i]
	AddResourceFile( relPath )
end
