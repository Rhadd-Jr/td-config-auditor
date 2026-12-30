-- Visual collection manifest based on the Blender project UTD_Vila_V5.blend.
-- This records scene organization only. It does not claim that gameplay paths,
-- spawn/goal points, or unit placement zones already exist in Roblox.
return {
	id = "utd_vila_v5",
	name = "UTD Vila V5",
	sourceFile = "UTD_Vila_V5.blend",

	areas = {
		{ id = "terrain", name = "Terreno", sourceCollection = "GR01", category = "terrain" },
		{ id = "paths", name = "Caminhos", sourceCollection = "GR02", category = "path" },
		{ id = "forge", name = "Forja", sourceCollection = "GR03", category = "service" },
		{ id = "guild", name = "Guilda", sourceCollection = "GR04", category = "service" },
		{ id = "weapon_shop", name = "Loja", sourceCollection = "GR05", category = "service" },
		{ id = "market", name = "Mercadinho", sourceCollection = "GR06", category = "service" },
		{ id = "library", name = "Biblioteca", sourceCollection = "GR07", category = "service" },
		{ id = "observatory", name = "Observatório", sourceCollection = "GR08", category = "service" },
		{ id = "rocks_and_gardens", name = "Pedras e jardins", sourceCollection = "GR09", category = "nature" },
		{ id = "forest", name = "Bosque", sourceCollection = "GR10", category = "nature" },
		{ id = "furniture_and_lighting", name = "Mobiliário e iluminação", sourceCollection = "GR11", category = "decoration" },
		{ id = "low_walls", name = "Muretas", sourceCollection = "GR12", category = "decoration" },
		{ id = "well_and_gardens", name = "Poço e jardins", sourceCollection = "GR13", category = "nature" },
		{ id = "garden_house", name = "Casa do jardim", sourceCollection = "GR14", category = "residential" },
		{ id = "hillside_house", name = "Casa da encosta", sourceCollection = "GR15", category = "residential" },
		{ id = "flower_house", name = "Casa das flores", sourceCollection = "GR16", category = "residential" },
	},

	gameplay = {
		configured = false,
		-- Add these after the map has been imported and gameplay anchors exist in Roblox:
		-- spawn = "Gameplay/Spawn",
		-- goal = "Gameplay/Goal",
		-- waypoints = { "Gameplay/Waypoints/01", "Gameplay/Waypoints/02" },
		-- placementZones = { "Gameplay/PlacementZones/01" },
	},
}
