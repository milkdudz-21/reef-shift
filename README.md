# Reef Shift

A solo Godot 4.5.1 prototype. Steer NOVA, a sword-wielding cyborg, and aim independently with Astro, a gunslinging gecko riding on NOVA's shoulders.

## Play and build

Import project.godot into Godot 4.5.1 Standard and press F5. All 3D art is procedural. No plugins are needed. Install matching export templates to build Windows x64. From this directory with the Godot binary on PATH, run

```sh
godot --headless --import
godot --headless --script tests/Check.gd --quit-after 180
godot --headless --export-release Windows ../ReefShift.exe
```

The debug test prints PASS after exercising combat, pooling, progression, save reload and the boss transition. To regenerate the game screenshots from the editor binary, run `godot -- --gallery`. This stages a crowd and sample purchases with a separate gallery profile.

Open [Dashboard.html](Dashboard.html) locally after cloning. Click screenshots to enlarge, filter a tab or add notes in browser storage. The six inspiration images stay local. For a fresh checkout, supply your own PNGs at ../References/1.png through 6.png for combat, rings, draft, feedback, enhancements and loadouts.

## Controls

| Input | Action |
|---|---|
| WASD | Move and face NOVA. The last direction persists at rest. |
| Hold left mouse | Swing toward NOVA's facing and launch a bowling ball when ready. |
| Mouse and hold right mouse | Aim and shoot with Astro. Trigger Starburst when ready. |
| Q / F | Toggle nearest-target aim / automatic attacks for both weapons. |
| Esc | Pause, then resume or bank rewards and return. |

Choose a world and tier at the dock. Survive 20 minutes and defeat the final boss. Elites appear at minutes 5, 10 and 15. Each elapsed minute m through 19 increases the requested spawn rate to 1.1 + 0.28m per second and base HP to 19 + 4m before tier scaling. The 156-body pool reserves a boss slot and limits pressure at saturation. Stay inside the red circle from tier 3 onward.

Earn gold on kills. Collect red cubes to boost card power or draw weight. Touch all three yellow beacons for one perk point. A 100-KO run grants another, every 250 lifetime kills grants one and a first clear per world and tier awards two. Dyes unlock at 50 and 100 career kills. Level-up cards only last for the run. Bank by returning through pause, dying or winning. Closing mid-run discards unbanked rewards.

## Architecture

- Main.gd creates each world, routes attacks, counts effective damage and settles runs. world/Art.gd builds the duo and terrain. world/Enemy.gd suspends chase steering during knockback. world/Waves.gd owns the pool.
- combat/Movement.gd, Melee.gd, Turret.gd and Shot.gd separate steering, sector queries, firing and travel. The weapon arrays document their tuning fields.
- Extend abilities/Ability.gd, implement cast(game, direction, amount), create a .tres with a unique title, power and cooldown, and register it in Rack.gd with add(0, resource) for NOVA or add(1, resource) for Astro. Four slots per side share no runtime timers across runs. Add a card in Profile.CARDS for draft access and extend the damage array and history display for a new damage source.
- core/Profile.gd defines the version 1 JSON profile at user://pilot.json with a previous-save .bak. stats maps skill names to ranks. Outer skill i requires rank 2 in i−4. gear holds three catalog indices. owned and active map each item name to arrays of string node IDs. PARENT defines edges. Unlock first, then click to equip or remove. Each item accepts three active perks. power and weight hold enhancement ranks. history records world, outcome, seconds, KOs, weapons, damage by source and rewards. Keep IDs and catalog order stable when extending existing profiles.
- ui/Console.gd renders the dock, stat rings, loadouts, enhancements, HUD, draft, pause and history.

## Scope

Five color variants share one arena. Six tiers adjust pressure. Eight selectable classes have passive traits. Six melee and six gun presets start available and use a common branching layout with separate progress. Two abilities ship. Unique biomes, bespoke class skills and perk layouts, additional physics weapons, crystal sockets, special missions, online co-op and revives are future work. Balance is experimental.

## Screens

![Dock • Choose an expedition and preview NOVA and Astro](screens/hub.png)

*Dock • Choose an expedition and preview NOVA and Astro*

![Arena • Independent attacks and a rolling bowling ball](screens/arena.png)

*Arena • Independent attacks and a rolling bowling ball*

![Skill rings • Buy two ranks to open an outer node](screens/skills.png)

*Skill rings • Buy two ranks to open an outer node*

![Loadout • Unlock branches and equip three perks per item](screens/perks.png)

*Loadout • Unlock branches and equip three perks per item*

![Enhancements • Spend red gems on power and draft odds](screens/enhance.png)

*Enhancements • Spend red gems on power and draft odds*

![Level up • Choose one of three weighted cards](screens/draft.png)

*Level up • Choose one of three weighted cards*

![Pause • Resume or bank your rewards](screens/pause.png)

*Pause • Resume or bank your rewards*

![Flight log • Review damage by weapon and ability](screens/history.png)

*Flight log • Review damage by weapon and ability*

![Project dashboard • Browse screenshots, references and scripts](screens/dashboard.png)

*Project dashboard • Browse screenshots, references and scripts*
