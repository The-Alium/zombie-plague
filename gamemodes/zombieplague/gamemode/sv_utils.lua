

local ZP = ZombiePlague
local WARNING_MESSAGE = ZP.WARNING_MESSAGE
local ERROR_MESSAGE = ZP.ERROR_MESSAGE
local INFO_MESSAGE = ZP.INFO_MESSAGE
local Utils = ZP.Utils

function Utils:RecursiveFileSearch(CurrentPath, FileSufix)
	local Files, Directories = file.Find(CurrentPath .. "/*", "LUA")
	local LuaFiles, Count = {}, 0

	if(Files and not table.IsEmpty(Files)) then
		for k = 1, #Files do
			local File = Files[k]
			if(string.EndsWith(File, FileSufix)) then
				Count = Count + 1
				LuaFiles[Count] = CurrentPath .. "/" .. File
			else
				Utils:Print(WARNING_MESSAGE, "'" .. CurrentPath .. "/" .. File .. "' is not a .lua, ignoring it!")
			end
		end
	end

	if(Directories and not table.IsEmpty(Directories)) then
		for k = 1, #Directories do
			local Nested = Utils:RecursiveFileSearch(CurrentPath .. "/" .. Directories[k], FileSufix)
			for i = 1, #Nested do
				Count = Count + 1
				LuaFiles[Count] = Nested[i]
			end
		end
	end

	return LuaFiles
end

function Utils:Print(MessageType, Message)
	local MessagePrefix = ""
	if(MessageType == WARNING_MESSAGE) then
		MessagePrefix = "WARNING"
	elseif(MessageType == ERROR_MESSAGE) then
		MessagePrefix = "ERROR"
	elseif(MessageType == INFO_MESSAGE) then
		MessagePrefix = "INFO"
	end

	print("[" .. MessagePrefix .. "] " .. Message)
end