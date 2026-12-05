-- A hand-made cut of Shortest Path Forever's Data/Routes.lua (GPL-3.0-or-later) for tools/tests/test_open_travel.py:
-- the header lines its reader checks, two docks and two routes (one with two stops, one with three).
---@type string, SPFNamespace
local _, ns = ...

-- [dock] = { map = continent, x = world x (north), y = world y (west), z = the transport's height there }
ns.Docks = {
	{ map = 1, x = -1005.6, y = -3841.6, z = 0.0 },
	{ map = 0, x = -14277.7, y = 582.9, z = 0.0 },
	{ map = 0, x = -3709.5, y = -575.1, z = 0.0 },
}

-- [taxi path] = { kind, faction (absent when neutral), period (ms), stops = { { dock, arrive, depart } }
--   (ms into the loop; a stop whose depart is below its arrive spans the loop's start), frames = { ... } }
ns.Routes = {
	[241] = {
		kind = "boat",
		period = 350818,
		stops = {
			{ dock = 1, arrive = 66861, depart = 126887 },
			{ dock = 2, arrive = 233741, depart = 293768 },
		},
		frames = { { 0, 0, 1, -1969.4, -4933.0 } },
	},
	[303] = {
		kind = "boat",
		faction = "Alliance",
		period = 317038,
		stops = {
			{ dock = 2, arrive = 287026, depart = 30012 },
			{ dock = 1, arrive = 90127, depart = 150150 },
		},
	},
	[11167] = {
		kind = "boat",
		period = 486183,
		stops = {
			{ dock = 1, arrive = 43533, depart = 103560 },
			{ dock = 3, arrive = 245612, depart = 305639 },
			{ dock = 2, arrive = 390219, depart = 450246 },
		},
	},
}
