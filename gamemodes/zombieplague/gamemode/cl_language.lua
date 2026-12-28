
local ZP = ZombiePlague
local Dictionary = ZP.Dictionary

function Dictionary:GetPhrase(PhraseID, ...)
	local Phrase = language.GetPhrase(PhraseID)
	if not Phrase or Phrase == PhraseID then
		Phrase = PhraseID or "{UNKNOWN}"
	end

	if select("#", ...) > 0 then
		local Ok, Formatted = pcall(string.format, Phrase, ...)
		if Ok then
			return Formatted
		end
	end

	return Phrase
end