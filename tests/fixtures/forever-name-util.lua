-- Forever 1.60.1.70938, commit bebcb6bf309cf41b41bd74f8ca651e6a105b2676
-- Interface/AddOns/Blizzard_FrameXMLUtil/Camelot/NameUtil.lua
-- Source SHA-256: 7962083374911f6435074acf5ea03b34f8768202be8fa3a2d32347ff86a55098
-- Exact Blizzard formatter; the separator is a native client constant.
local Constants = { CharacterNameSeparatorConsts = { CHARACTERNAME_SURNAME_SEPARATOR = ' ' } }
local NameUtil = {}
function NameUtil.GetFullNameWithoutRealm(firstName, surname)
	if (firstName and firstName ~= "") and (surname and surname ~= "") then
		return firstName..Constants.CharacterNameSeparatorConsts.CHARACTERNAME_SURNAME_SEPARATOR..surname;
	else
		return firstName;
	end
end
return NameUtil
