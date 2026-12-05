-- hand-made test fixture, not real data (the zone files come before pvp/: the sym waits for its selector)
maproot(MAP.TEST_CITY, {
	n(VENDORS, {
		n(83001, {	-- Captain Armorer <Armor Quartermaster>
			sym = {
				SymSelector.select("TEST_PVP_ALLIANCE"),
				{ "pop" },
				{ "exclude", "headerID", WEAPONS },
				{ "exclude", "f", TRINKET_F, NECK_F },
			},
			races = ALLIANCE_ONLY,
			groups = {
				i(63010),	-- Premier Helm
			},
		}),
		n(83002, {	-- Captain Blades <Weapons Quartermaster>
			sym = {
				SymSelector.select("TEST_PVP_ALLIANCE"),
				{ "find", "headerID", WEAPONS },
				{ "pop" },
			},
			races = ALLIANCE_ONLY,
		}),
		n(83003, {	-- Lost Link
			sym = { SymSelector.select("NO_SUCH_SELECTOR"), { "pop" } },
		}),
		n(83004, {	-- Other Vendor
			sym = { { "sub", "common_vendor", 83001 } },
		}),
		n(83005, {	-- Grove Keeper <Quartermaster>
			groups = {
				i(63020, {	-- Grove Charm
					minReputation = { 2747, REVERED },
				}),
				i(63021, {	-- Grove Band
					minReputation = { 509, 9000 },
				}),
				i(63022, {	-- Grove Cloak
					minReputation = { FACTION_UNDEFINED, HONORED },
				}),
			},
		}),
	}),
});
