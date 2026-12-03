# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

"Guadalajaja" — a Godot 4.7 (Forward Plus, Jolt Physics) third-person 3D prototype with a PS1-style look. All gameplay code is GDScript; there is no build system or linter; the headless test suite is `tools/comprobaciones/` (`docs/sistemas/comprobaciones.md`). Code comments and in-game UI text are in (informal) Spanish — keep new player-facing strings in Spanish.

## Commands

Godot 4.7 is installed as `godot`.

```bash
godot --path . --editor            # open in the editor
godot --path .                     # run the main scene (scenes/inicio.tscn, the start screen)
godot --path . scenes/InventoryUI.tscn   # run a single scene in isolation
godot --path . --headless --import # (re)import assets / regenerate .godot cache
godot --path . --headless --check-only --script res://scripts/player.gd  # parse-check one script
godot --path . -- --alta           # 1080p test: crisp UI, 3D still 480 px tall in hard blocks (scripts/ModoAlta.gd)
tools/comprobaciones/correr.sh     # the headless test suite (~90 s; exit 0 = all pass); `correr.sh capilla` runs one
godot --path . -- --bitacora       # playtest log, user://bitacora/ (scripts/Bitacora.gd)
```

## Work in progress (tell the user when a session starts)

- **Campaña "Noches de fuera"** (megaplan, JJ, 2026-11-11): Santa Mugre fortress, the outside under Serenol, night water delivery, and two more fortresses. **At session start read `docs/plan-noche.md`, tell JJ "Hoy toca: <first block with unchecked boxes>", and when the block is done tick it and add a row to its session log.** Lore and missions go together (`docs/lore.md`, `docs/misiones.md`).

- **Playtest + Día 1** (JJ, 2026-12-03): **at start read "Dónde vamos" in `docs/playtest-y-balance.md` and tell JJ "Hoy toca: <first unchecked>"**.
- **Protagonist swap** (in `main-testing`): the ninja protagonist is now `el_compa` with retargeted Quaternius clips (see `docs/sistemas/personaje.md`): the swing is the sword clips, the trail follows the weapon tip, and the pistol uses the pistol clips. Store sellers and street walkers are PSX-pack civilians too (see NPC and People); other NPCs stay ninja. Clothes colour for the new model is pending.
- **Pending fight work (JJ, 2026-11-04)**, listed in Spanish in `docs/pruebas-balance.md` ("Pendientes de la pelea"): a new healing animation (Q, `Player._curarse`; Quaternius has `Consume`), a 10 % chance that a zombie blocks a melee hit (the machete bounces back with a little lag), and a better fight HUD, and a better block sound.
- **New bosses pending (2026-11-22)**: the pterodactyl (`scripts/ptero/`) and the Simi bailador (`scripts/simi/`) work in their tests but nobody has played them in a window. Pending: their sounds (JJ picks them in Splice; register `ptero_<evento>` / `simi_<evento>` in `Sonidos.ARCHIVOS`, lists in each folder's `CLAUDE.md`), balancing their numbers (`docs/pruebas-balance.md`), and JJ approving the Simi fight video (`~/capturas/simi_bailador_pelea.mp4`, re-recorded on 2026-11-23 with the flying kick, the horde punishment and the new dancer rings).
- **Balance pending**: weapon damage, zombie life/speed, tinaco life, hordes and pay are first guesses. `docs/pruebas-balance.md` (Spanish) lists every number, where it lives and how Alan should run the test; record results there.

## Architecture

- **Main scene**: `scenes/inicio.tscn` (`scripts/Inicio.gd`): the start screen, a small night scene built in code with the menu over it, with the best-night record under the title. Jugar (Partida nueva when a save exists; it asks to confirm and wipes it) opens the character creator, then loads `scenes/map_test.tscn` in a thread with "Cargando..." on screen; Continuar loads the saved scene and spot (`Guardado`); Créditos reads `CREDITS.md` at runtime (add it to the export filter when exporting; the required map attributions are the fallback).
- **Old prototype**: `scenes/world.tscn` is no longer what opens, but still runs by path. It instances `player.tscn`, two `npc.tscn` instances (configured per-instance via exported `tint` and `dialogue`), level geometry from `models/*.glb`, and a `PS1_Postprocess` CanvasLayer whose full-screen ColorRect runs `shaders/dittershader.gdshader` over the screen texture. Render resolution is 640×480 with `viewport` stretch mode and nearest texture filtering — this is intentional for the retro look.
- **Player** (`scripts/player.gd`, `class_name Player`): CharacterBody3D. Movement is camera-relative (`CameraPivot` yaw + `SpringArm3D` pitch); the visual body is the child `Frijol`, which is rotated toward the movement direction separately from the physics body. The `jump` action doubles as "interact": if any node in the `npc` or `interactuable` groups reports `is_player_inside()`, the nearest one gets `interact()` instead of jumping. The player is in group `jugador`. Q/E no longer turn the camera: Q is the `curarse` action (`Player._curarse`: eats the item from `Inventory.mejor_curacion` through `Inventory.usar_curacion`, the same path as the inventory's Utilizar, and locks you for `CURAR_DURA`), E is no longer a weapon key. In the open menu Q/E are `inventory_tab_prev`/`inventory_tab_next` (change tab), which only works because the menu pauses the tree. Animation is delegated to `Frijol/Modelo` (`scenes/protagonista.tscn`) via duck-typed `update_animation(is_moving, is_airborne, is_sprinting, velocidad)` and the other calls below (`scripts/character_animation.gd`).
- **NPC** (`scripts/npc.gd`): registers itself in group `npc`; `modelo` (set before it enters the tree) swaps the ninja for a `Civiles` model and skips `tint`; a `TalkArea` Area3D detects the `Player`. The interaction prompt is a 2D UI rendered into a SubViewport on a `Sprite3D`; talking opens the shared `DialogueBox` (`docs/sistemas/dialogo.md`) with the NPC's `nombre` and its own blip pitch (the old 3D speech bubble is gone). The prompt key label switches between keyboard ("Space") and gamepad ("X") based on the last input device.
- **Inventory system** (read `docs/sistemas/inventario.md` before changing it): the `Inventory` autoload holds `items` (never touch them from outside: stacking, backpack capacity, `combinar` recipes go through its functions), items are `InventoryItemData` `.tres` files in `resources/`, `Salud` holds life, `InventoryUI` (Tab/Start) is the brown pause menu with tabs (Mochila, Equipo with armour/boots/pockets, Mapa...) and pauses the tree, M opens the map tab (`MapaUI`), and `WorldItem` is the pickup.
- **Shaders** (`shaders/`): `ps1_combined.gdshader` merges the three standalone experiments (`jittershader` screen-space vertex snap, `vertex_wobble` view-space snap, `affine_warp` affine UVs) with per-effect toggles — prefer it for new materials.

## Real map and everything on it (`scenes/map_test.tscn`)

**New map in Blender (WIP):** `scenes/mapa.tscn`, built colonia by colonia from `tools/blender/mapa/` (each colonia's JSON is the source; `README.md` there has the workflow) and `scripts/mapa/Colonia.gd`. Design docs per colonia in `docs/mapa/colonias/` (pilot: Parques de Santa Mugre); technical detail in `docs/mapa/tecnico.md` "Map in Blender". `map_test` below stays until it's replaced.

**Read `docs/mapa/tecnico.md` before changing the map pipeline, streaming, stores, houses, warehouses, walls, street lights, ground, deterioration, interiors, shop UI, or fruit machines.** It has the full detail, the regeneration commands and the reasons behind each decision. Keep it in sync with those systems. `docs/mapa/README.md` is the user-facing (Spanish) guide. Game design and open team decisions are in `docs/especificaciones.md`; the story canon (GelA, the Lazcano family, the zombis, the cult of the Virgen del Tinaco, the nine zones) is in `docs/lore.md`; the cast (who's who, their wants and secrets) is in `docs/personajes.md`; the mission list is in `docs/misiones.md` and the item catalogue in `docs/items.md`; upgrades, the player's power scale and the economy are designed in `docs/mejoras.md`. `docs/revision-historia.md` is a story review: its "Lo decidido" table lists which canon clashes were settled (and where), plus the points still pending. Narrative skills (story-skills to evaluate and revise first, then the game-dev `narrative-*` skills and `/game-quest`/`/game-lore`) are adapted to these docs in `.claude/skills/`.

Overview:
- A real area of Zapopan built from OpenStreetMap with OSM2World by `tools/map_import/` (Python and Godot scripts), streamed from `resources/map/cuadros/`. `models/zona_mapa.glb` is gitignored; only rebuild it when changing the map.
- `scripts/map/`: `MapStreamer` (chunks), `MapPuntos` (stores), `MapCasas`, `MapBodegas`, `MapBardas`, `MapArboles`, `MapPasto`, `MapAlumbrado`, `MapDron` (V toggles the drone), `MapMinimapa`, `PanteonMapa`/`Panteon` (the cemetery with the Mojiganga arrow), `Maquinita`/`TragamonedasUI`/`Cohetes` (fruit machines). `scripts/tragamonedas.gd` is the machine's logic.
- `scripts/interiores/`: fixed first-person shop scenes, entered through the yellow arrows (`Interiores.gd`).
- `godot --path . tools/medir_mapa.tscn` measures FPS, frame times and draw calls at fixed spots (needs a window): run it before and after anything that might cost frames.
- New streaming systems must use the per-frame load budget in `scripts/map/CargaCuadro.gd`, and its `carga()`/`descarga()` so they load less on foot than in the drone. Don't add per-instance `StandardMaterial3D`s in builders: recompiling them caused stutter.
- Scripts in `tools/` run with `-s`, before autoloads exist. Anything they load, including `MapPuntos` and what it references, must not name `Cartera`, `Salud` or `Inventory` directly; use `load()` at runtime.
- Map data is ODbL; keep the attribution in `CREDITS.md`. Don't use Google Maps or Street View data for geometry.

## Systems (the detail lives in its own file)

Read the file before changing that system, and keep it in sync with the code. Files inside `scripts/<folder>/` are `CLAUDE.md`s that Claude Code loads on its own when it touches that folder; the `docs/sistemas/` ones must be opened.

- `docs/sistemas/noche-zombis.md`: day/night (`Ciclo`), `Zombis`, `Director`, night rhythm, `CampoFlujo`, `Zombie` (types, skins, wandering, swarm walking, hit feel, gore), `EfectosPixel`, the Saltabardas and the Panzón, `Supervivencia` (fainting), `Refugio`, `Partida`, store shutters, `Sonidos`. Also the endless sandbox (2026-11-23): the `Noches` autoload (night count, record, milestones in `resources/noches/hitos.tres`), the guarded death bag (`GuardiaBolsa`, the leader zombie), boss trips are Juanjo's (`EntradaJefe`, `PasoJefe`; free entry gated by the milestones) and the save (`Guardado` autoload, Continuar).
- `docs/sistemas/pelea.md`: getting hit, the melee combo, charged slash, special-move stamina, roll, block, action buffer, aerial attacks, walk vs jog, and the `Pistola` (reload, recoil, shoulder camera, two-handed grip). JJ's code: see Conventions.
- `docs/sistemas/arrojables.md`: salt, the `Lanzador`, Molotov chain and fire, palomita, bocina and `Senuelo`, the gasolinera.
- `docs/sistemas/personaje.md`: `Personaje` (protagonists, skin tone, build, trails, hats, fist fighting) and the protagonist model with its retargeting (bone maps, clip library, `character_animation.gd`'s `AnimationTree`, civilians).
- `docs/sistemas/misiones.md`: missions in code: `Misiones`, the journal, `MisionesMundo`, every step type, route steps and `Acompanante`, boss entrances, `CallesRuta`/`ConductorCarro`, the gate event, the mafia chain, test missions and scripts.
- `docs/sistemas/inventario.md`: inventory, items, `InventoryUI`, paper map, `WorldItem`.
- `docs/sistemas/comprobaciones.md`: the headless test suite (`tools/comprobaciones/`): runner, `user://` backup, how to add a test, what each covers.
- `docs/sistemas/dialogo.md`: the `DialogueBox` every NPC talks through (typewriter, blips, `[feliz]`/`[enojo]`/`[clave]`, pixelfx via `EfectosPixel.hoja_ui`; pauses the tree), from branch `dialogos-test`.
- `docs/sistemas/tazos.md`: `Tazos`, skills, bags, the reveal, the album.
- `docs/sistemas/taller.md`: crafting by tiers (`docs/items.md` §4.2), the cambalache, `Tiliches` and the cangurera, loot boxes, trophies, recipes, El Yonke.
- `docs/sistemas/libreta.md`: the bestiary (`Libreta`, entries, page, drawings, unlock hooks).
- `docs/sistemas/casa.md`: the protagonist's house and the neighbours' houses.
- `docs/sistemas/sotano.md`: El Sótano, the Gotera's underground casino under Santa Mugre (`Fichas` autoload, EL GORDO machines (`OlPley*` in code) on the cabinet screen, Texas Hold'em with moving cards, blackjack, roulette, baccarat, races, bar, walkers and shady people, the Primo's window, the Silent Hill bathroom with its secret boss (La Desaguadora), the VIP room, Blender room, seats, bottles, tube neon, the lever, casino sounds, 3D card art) and the Blender adorno on every fruit machine (`Maquinita.moneda` for chips).
- `scripts/lombrices/CLAUDE.md`: La Madre del Cárcamo, the worm swarm and its arena.
- `scripts/lombrices/CLAUDE.md`: La Madre del Cárcamo, the worm swarm, its arena and the cañerías before it (`tuneles.tscn`, entered from the fenced arroyo in `map_test`).
- `scripts/catrina/CLAUDE.md`: La Mojiganga and its plaza.
- `scripts/cucarrata/CLAUDE.md`: la cucarrata, the first boss: roams `map_test` at night (`CucarrataCalle`), step `JEFE_CALLE`, `mafia_1` requires it.
- `scripts/ptero/CLAUDE.md`: the pterodactyl from Juárez, an 8 m boss in the centre-west clearing of `map_test`, day and night (air and ground phases).
- `scripts/simi/CLAUDE.md`: the Simi bailador, a 7 m Serenol Simi boss dancing at night in the south-east grass plain of `map_test`: zombies dance with him in sync and he sends them at you; his dance and sonic wave make you dance (mash to escape).
- `scripts/defensa/CLAUDE.md`: the tinaco defence test (barricade, hordes, HUD, chained nights) and JJ's two test modes on it: godmode (mechanics) and career (economy, `escena_carrera.tscn`), with the `Pruebas`, `Mejoras` and `Registro` autoloads, `ConfigZombis` and the `Menú test`/`Pruebas` launchers on the start screen.

## CLAUDE.md layout (split on 2026-11-11, commit 52a3103)

- This root file is an index: overview, commands, rules that cross systems, and one pointer line per system. Keep it under 25 KB; the hook below blocks commits on `main-testing` past that.
- A system's detail goes in its own file. A new system gets `scripts/<folder>/CLAUDE.md` (Claude Code loads it on its own) or `docs/sistemas/<x>.md`, plus one line in "Systems" above.
- **Merging a branch cut before the split** (`git merge-base --is-ancestor 52a3103 <branch>` fails; it still has the old ~160 KB file): keep `main-testing`'s root (`git checkout --ours CLAUDE.md`), read the branch's `CLAUDE.md` diff since the merge base, and move each change into the file that now owns that section. Drop notes that only say which branch the work lives in. Never set a `merge=ours` attribute for `CLAUDE.md`: it would drop those edits silently.
- The guard is `tools/git-hooks/claude-md.sh` (run by `pre-commit` and `pre-merge-commit`). Turn it on once per clone: `git config core.hooksPath tools/git-hooks`.

## Missions

**Read `docs/sistemas/misiones.md` before changing `Misiones`, `MisionesMundo`, a step type or a `lugar` keyword.** Design (givers, lines, pay) is in `docs/misiones.md`.

Summary:
- **Offers and the journal:** the `Misiones` autoload (`scripts/Misiones.gd`) holds the journal. People offer missions by day. Only `activa` advances, and each step has its hour (`PasoMision.cuando`).
- **LUGAR missions** start at a place and stay out of the journal.
- **Across scenes:** the state survives scene changes; only `Inicio` and the safehouse call `reiniciar()`.
- **In the world:** `scripts/map/MisionesMundo.gd`, created by `Partida`, holds givers, arrow, delivery spots and map targets.
- **To add a mission without code:** copy a `.tres` in `resources/misiones/`, add it to `Misiones.ARCHIVOS` and give it a giver spot.
- **Step types:** ESCOLTAR, LLEVAR_CARGA, DEFENDER, CAZAR, ENTRAR_A, CAMIONETA, JEFE_CALLE; the mafia chain and the gate event (F1) are described in the file above.
- **Police slang:** cuicos, cerdos, marranos (not "blancos").
- **Tests and store arrows:** stepping onto a store's yellow arrow enters the store, so tests must stand beside it.

## People (`scripts/map/Gente.gd`)

By day only: at dusk (`aviso_atardecer`) they hurry and no more appear, at night nobody's there, and they return at dawn. Up to 12 walkers on `resources/map/banquetas_mapa.json` (from OSM, `godot --path . --headless -s tools/map_import/banquetas.gd`), including a blue garrafonero with a jug. Walkers are random PSX civilians (`Civiles.al_azar()`) with Quaternius `Walk`/`Walk_Carry`, sped up to match their speed (`Gente.PASO`, capped at `PASO_MAX`). Up to 6 people outside stores use the other models with `npc.tscn` for speech, and up to 3 sitting dogs; outside the fortresses walkers, talkers and sellers wear Serenol veins (`VenasSerenol`, see `docs/sistemas/personaje.md`); each model is scaled by measuring its bones. `npc.gd` only renders its prompt SubViewport while it shows; talking opens the `DialogueBox`.

## Dev safehouse (`scenes/safehouse.tscn`, `scripts/map/Safehouse.gd`)

`godot --path . scenes/safehouse.tscn`: a walled 100 m yard for testing without walking the map, using the real systems, not copies. **When you add a mechanic, add it here too.** `MapPuntos` builds one business of each giro from `user://puntos_safehouse.json` (written in `_enter_tree`; `NEGOCIOS` is the list) with the real `Interiores`; three `Maquinita`s, one per `Estado`; a `WorldItem` for everything in `resources/productos/` (new `.tres` appear on their own); Urbi houses, `Ciclo`, `Zombis`, `Supervivencia`, `Refugio`, `Partida`, `Gente` (its sidewalk is `BANQUETAS`), `InventoryUI`, drone and an NPC. Its keys are on screen in pages (`PAGINAS`; F1 cycles them, then hides the panel) and only work while the player is free. It starts with $500 and thinner fog than the map. No minimap, streets or warehouses: F10 goes to `map_test.tscn` for those.

**Casa propia** (JJ): the protagonist's own house, walked as the real `Player` with combat off (`Player.poner_sin_combate`), plus the neighbours' houses in the Blender map. Read `docs/sistemas/casa.md` before changing `CasaPropia`, `MueblesCasa`, `CasaVecino` or the house builders.

## Conventions / gotchas

- **PS1 vertex snapping is only for characters and props.** World shaders `#define PS1_MUNDO` before including `ps1_vertex.gdshaderinc`, which skips it; world materials on `ps1_combined` set `jitter_enabled` and `wobble_enabled` false; `MapStreamer._quitar_brinco` does it for the baked chunk materials. Pieces stuck to each other (paint, trim, graffiti) jumped against each other otherwise.
- `Player._process` smooths only the visible model and camera between the last two physics positions (`Engine.get_physics_interpolation_fraction`), because the body moves 60 times a second and the screen more often. Project-wide physics interpolation is off. `godot --path . tools/medir_mapa.tscn -- --movimiento` measures it (`--sin-suavizar` to compare).
- `ps1_suelo` floors overlap at the same height in the baked map, so each type gets a depth layer (`SueloPasto.capa`, set by `MapStreamer._quitar_brinco`): asphalt, cobbles, sidewalk, grass, dirt.
- After adding a `class_name`, run `godot --path . --headless --import` once, or headless runs won't find the class. A headless run with a parse error sits idle forever, so give test runs a time limit.

- PS1 shaders must write `POSITION` unconditionally (`ps1_vertex()` returns the unsnapped clip position when `jitter_enabled` is false). A spatial shader that writes `POSITION` only inside an `if` leaves the mesh invisible when the branch isn't taken. The original `ps1_combined` had this bug; `shaders/jittershader.gdshader` still does. Huge meshes (the 1900 m `Suelo`) need jitter/wobble off, otherwise vertex snapping distorts them near the camera.
- `pkill -f <pattern>` from the Bash tool also kills the tool's own shell when the pattern appears in the command line; use a pattern that can't match itself (e.g. `fetch_sat[e]lite`).
- Chunk `visibility_range_end` is 250 m plus half the chunk's AABB diagonal, because Godot measures it to the AABB center and some chunks are 800+ m wide.
- Input actions are defined in `project.godot` (`move_*`, `camera_*`, `jump`, `sprint`, `inspect_*`, `inventory_*`). Note Q/E are bound to both `curarse` and `inventory_tab_prev`/`inventory_tab_next`, and arrow keys to `move_*`, `inspect_*` and (left/right) `inventory_next`/`inventory_previous`. These only coexist because the open inventory pauses the tree; don't open a menu using them without pausing.
- Resources are referenced by `uid://`; keep each `.gd.uid` file alongside its script when moving/renaming, or edit via the Godot editor.
- `scenes/world.tscn` and `scripts/Inventory.gd.uid` are listed in `.gitignore` but are already tracked, so changes to them still show up in git.
- `scenes/InventoryUI.tscn*.tmp` files are editor save leftovers, not real scenes.
- **Rules that cross systems** (their detail is in `docs/sistemas/` or the folder `CLAUDE.md`s, repeated here so they're never missed):
  - **Skin tone only changes how the world treats you** (prices, mission pesos, lines). Combat, zombie drops and fruit machines must stay out of it; a darker character is never weaker.
  - **JJ owns the player's attack code** (`scripts/player.gd`, `character_animation.gd`, `Player.atrapar`, `_radio_de`, `EfectosPixel`'s `golpe` slot, `Personaje.vestir`): tell the user before changing it, so they can check with JJ.
  - Skeletons are retargeted to `%GeneralSkeleton` with profile bone names (`Hips`, `RightHand`...): find them by class (`find_children("*", "Skeleton3D")`), not with `find_child("Skeleton3D")`.
  - A `SkeletonModifier3D`'s result only exists after the modifiers run: measure it in `Skeleton3D.skeleton_updated`, not in `_physics_process`.
  - Timing under the hit freeze uses `Time.get_ticks_msec()`: a `SceneTreeTimer` stayed stuck for seconds at that time scale, even with `ignore_time_scale`.
  - Sounds are global (JJ, 2026-11-16): no per-scene whitelist or mute list.
  - A node re-enables `_physics_process` when it becomes ready if its script defines it: call `set_physics_process(false)` after `add_child`.
  - **When you add a mechanic, add it to the safehouse too.**
  - **Run `tools/comprobaciones/correr.sh` before merging into `main-testing`**, and give a new system its test there (`docs/sistemas/comprobaciones.md`).
  - **The game never ends and saves everything** (`Guardado`, three slots in `user://slots/<n>/`, `Ranuras`): new run state in an autoload must be added to `Guardado._guardar_autoloads`/`_cargar_autoloads` (and its `reiniciar()` to `Guardado.REINICIAR`), or Continuar loses it. State that must survive a scene change (the night, the death bag) lives in an autoload, not in `Partida`.

## graphify (narrative graph)

`docs/graphify-out/` holds a knowledge graph of the six narrative docs (`lore`, `personajes`, `misiones`, `items`, `especificaciones`, `revision-historia`): 543 nodes, 26 communities (rebuilt 2026-11-24), built by `/graphify`. `docs/graphify-out/.graphify_build.json` excludes the rest of `docs/` (mapa, prompts, pruebas, notes, `mejoras.md`) so an update stays on those six (the skill is in `.claude/skills/graphify/`). Install with `uv tool install graphifyy`.

**Code graph** (`scripts/graphify-out/`, rebuilt 2026-11-24: 4227 nodes, 169 communities): graphify has no GDScript parser, so `tools/graphify_gdscript.py` extracts `scripts/**/*.gd` and the `.tscn` that use them with regexes (files, functions, signals, `class_name`/autoload calls, preload/load, extends) and runs graphify's build/cluster/report. No LLM, ~7 s. Rebuild with `"$(cat docs/graphify-out/.graphify_python)" tools/graphify_gdscript.py` (not `graphify update`). Query with `--graph scripts/graphify-out/graph.json`. It misses calls through variables, `call()`/groups and editor-connected signals. A `.gdignore` keeps Godot from importing it.

- For a story question, ask the graph before reading a whole doc, from the repo root: `graphify query "<question>" --graph docs/graphify-out/graph.json`; `graphify explain "<node>"` and `graphify path "<A>" "<B>" --undirected` take the same `--graph`. Then read only the sections it names (each node carries its doc and heading). Every narrative skill, `/game-quest`, `/game-lore` and the `narrative-writer` agent say this in their adaptation block; keep it in any new one.
- `docs/graphify-out/graph.html` is the browsable view and `GRAPH_REPORT.md` the summary (hubs, communities, loose ends).
- The graph is a snapshot: when it disagrees with a doc, the doc wins. After editing a narrative doc, rebuild with `/graphify docs --update` (re-extracts only changed files; `graphify update` is AST-only and does not reread docs). Run it from `docs/`, so the output stays in `docs/graphify-out/`. Cross-doc node ids were reconciled by hand on the first build (accents, full character names; lore's copies of characters merged into `personajes_*`), so check for dangling edges after an update.
- `.graphify_python` and `.graphify_root` are per-machine and gitignored. A rebuilt `graph.json` is rewritten whole, so a large diff to it is expected.
