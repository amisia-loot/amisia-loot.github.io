-- Hand-made test fixture in the builder language of the Forever data (symbolic links, reputation; not real data).
local _MAP = {
	TEST_CITY = 1453;
};
for mapConst, mapID in pairs(_MAP) do
	_G[mapConst] = mapID;
	MAP[mapConst] = mapID;
end
