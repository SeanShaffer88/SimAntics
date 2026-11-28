extends SceneTree
## Preview a repeatable nest without creating or writing a colony.
const Profile = preload("res://scripts/colony_profile.gd")
const Generator = preload("res://scripts/nest_generator.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or not args[0].is_valid_int() or not args[1].is_valid_int():
		fail("Usage: -- COLONY_SEED EXPANSIONS")
		return
	var seed_value := int(args[0])
	var expansions := int(args[1])
	if seed_value < 1 or seed_value > 2147483647 or expansions < 0 or expansions > 10:
		fail("Require seed 1-2147483647 and expansions 0-10.")
		return
	var profile = Profile.from_seed(seed_value)
	var nest = Generator.new()
	nest.generate(seed_value, profile.species, Vector2(1280, 720), 120.0, 128.0)
	var start_count: int = nest.chambers.size()
	for index in range(expansions):
		nest.expand(seed_value, index)
	var roles := {}
	for chamber in nest.chambers.values():
		var role: String = chamber.role
		roles[role] = int(roles.get(role, 0)) + 1
	print("GODOT_RESULT " + JSON.stringify({
		"seed": seed_value, "species": profile.species.name, "generator_version": Generator.VERSION,
		"expansions_requested": expansions, "initial_chambers": start_count,
		"chambers": nest.chambers.size(), "nodes": nest.nodes.size(), "entrances": nest.entrances.size(),
		"chambers_by_role": roles
	}))
	quit(0)

func fail(message: String) -> void:
	print("GODOT_RESULT " + JSON.stringify({"error": message}))
	quit(2)
