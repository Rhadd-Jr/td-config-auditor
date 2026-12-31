-- Standalone Tower Defense data example.
-- Load this table and pass it to Validator.ValidateTowerDefenseConfig(config).

return {
	units = {
		{ id = "archer", evolvesTo = "archer_elite" },
		{ id = "archer_elite" },
		{ id = "mage" },
	},

	enemies = {
		{ id = "slime" },
		{ id = "goblin" },
	},

	waves = {
		{
			spawns = {
				{ enemyId = "slime", count = 5, interval = 1 },
				{ enemyId = "goblin", count = 2, interval = 2.5 },
			},
		},
		{
			spawns = {
				{ enemyId = "goblin", count = 8, interval = 1.25 },
			},
		},
	},
}
