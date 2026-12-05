module("strings", package.discord)

--- Converts a string to its plural if the amount isn't 1
--- @param String string
--- @param Amount number
--- @param Suffix string|nil The suffix to append, defaults to "s"
function Pluralize(String, Amount, Suffix)
	Suffix = Suffix or "s"

	if Amount == 1 then
		return String
	else
		return String .. Suffix
	end
end

--- Formats a string only if there are format arguments provided
--- @param String string
--- @param ... any
--- @return string
function SafeFormat(String, ...)
	if select("#", ...) > 0 then
		String = Format(String, ...)
	end

	return String
end

--- @param String string|nil
--- @return string|nil
function SafeUTF8(String)
	if not isstring(String) then
		return String
	else
		--- @cast String string
		return utf8.force(String)
	end
end

--- @param Code number
--- @return boolean
function IsCombiningCode(Code)
	-- Combining
	if Code >= 0x0300 and Code <= 0x036F then return true end
	if Code >= 0x1AB0 and Code <= 0x1AFF then return true end -- Extended
	if Code >= 0x1DC0 and Code <= 0x1DFF then return true end -- Supplement
	if Code >= 0x20D0 and Code <= 0x20FF then return true end -- Combining marks
	if Code >= 0xFE20 and Code <= 0xFE2F then return true end -- Combining half marks

	-- Hebrew
	if Code >= 0x0591 and Code <= 0x05BD then return true end
	if Code == 0x05BF then return true end
	if Code >= 0x05C1 and Code <= 0x05C2 then return true end
	if Code >= 0x05C4 and Code <= 0x05C7 then return true end

	-- Arabic
	if Code >= 0x0610 and Code <= 0x061A then return true end
	if Code >= 0x064B and Code <= 0x065F then return true end
	if Code == 0x0670 then return true end
	if Code >= 0x06D6 and Code <= 0x06DC then return true end
	if Code >= 0x06DF and Code <= 0x06E4 then return true end
	if Code >= 0x06E7 and Code <= 0x06E8 then return true end
	if Code >= 0x06EA and Code <= 0x06ED then return true end

	-- Thai
	if Code == 0x0E31 then return true end
	if Code >= 0x0E34 and Code <= 0x0E3A then return true end
	if Code >= 0x0E47 and Code <= 0x0E4E then return true end

	-- Lao
	if Code == 0x0EB1 then return true end
	if Code >= 0x0EB4 and Code <= 0x0EBC then return true end
	if Code >= 0x0EC8 and Code <= 0x0ECD then return true end

	-- Format / zero-width / invisible
	if Code == 0x00AD then return true end -- Soft hyphen
	if Code == 0x200B or Code == 0x200C or Code == 0x200D or Code == 0x2060 or (Code >= 0x200E and Code <= 0x200F) or (Code >= 0x202A and Code <= 0x202E) then
		return true
	end
	if Code >= 0xFE00 and Code <= 0xFE0F then return true end -- Variation
	if Code >= 0xE0000 and Code <= 0xE007F then return true end -- Tag
	if Code >= 0xE0080 and Code <= 0xE00FF then return true end -- Someone had a name with these idk wtf they are
	if Code >= 0xE0100 and Code <= 0xE01EF then return true end -- Variatio

	return false
end

--- Cleans a username of invalid characters/sequences
--- @param Username string
--- @return string
function CleanUsername(Username)
	local Cleaned = {}

	for _, Code in utf8.codes(Username) do
		if Code >= 32 and Code ~= 127 then
			if not IsCombiningCode(Code) then
				table.insert(Cleaned, utf8.char(Code))
			end
		end
	end

	Username = table.concat(Cleaned)

	Username = string.gsub(Username, "[@#:`]", "") -- Cannot contain @, #, :, ``` - This seems to be a complete lie because it still works with these names, nice docs!
	Username = string.gsub(Username, "[dD][iI][sS][cC][oO][rR][dD]", "") -- Cannot contain "discord"
	Username = string.gsub(Username, "%s+", " ") -- Collapse repetitive whitespace
	Username = string.Trim(Username)

	local Lower = string.lower(Username)
	if Lower == "everyone" or Lower == "here" then -- Cannot be these
		return "Player"
	end

	local Length = utf8.len(Username)
	if not Length or Length < 2 then
		return "Player"
	end

	return string.Left(Username, 32)
end
