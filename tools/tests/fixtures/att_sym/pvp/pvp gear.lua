-- hand-made test fixture, not real data
root(ROOTS.PVP, {
	n(FACTION_HEADER_ALLIANCE, {
		symselector=SymSelector.TEST_PVP_ALLIANCE,
		races = ALLIANCE_ONLY,
		groups = {
			n(WEAPONS, {
				i(63005),	-- Knight's Sword
			}),
			cl(WARRIOR, {
				i(63006),	-- Knight's Breastplate
			}),
			i(63001),	-- Knight's Helm
			i(63002),	-- Knight's Cape
			i(63003),	-- Knight's Insignia
			i(63004),	-- Knight's Pendant
		},
	}),
});
