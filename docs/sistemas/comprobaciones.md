# Comprobaciones (the automated test suite)

`tools/comprobaciones/` holds headless tests that run on the real scenes (safehouse, `map_test`, the boss arenas) and print `OK`/`FALLA`. Run them before merging into `main-testing`. Made on 2026-11-24 from the throwaway harnesses of the sandbox work; they had already caught the night counted twice after a scene change and a container count that only saw the first slot.

```bash
tools/comprobaciones/correr.sh                 # all of them; also counts SCRIPT ERROR lines from the console
tools/comprobaciones/correr.sh capilla         # just one
GODOT=/path/to/godot tools/comprobaciones/correr.sh   # when godot is not on PATH
godot --path . --headless res://tools/comprobaciones/correr.tscn -- --solo=bolsa   # without the wrapper
```

The exit code is failures plus script errors (0 = all good). A full run takes about 90 s.

- **Runner** (`Correr.gd`, scene `correr.tscn`):
  - It runs each name in `LISTA` in order. Before each one it calls `_limpiar()`: unpause, `PasoJefe.reiniciar()`, `Guardado.nueva()`, and remove leftover tazo shows and dialogue boxes.
  - At start it sets `current_scene = null`, so `ir_a()` (`change_scene_to_file`) frees the previous scene and never the runner. Nulling it on every change instead left old scenes piled up: two `Ciclo`s, two players.
  - **It never touches the player's files.** It backs up `user://{partida,noches,libreta,taller,personaje}.cfg` to `user://_respaldo_comprobaciones/` and restores them at the end. If a run crashed and left the backup behind, the next run restores it first.
  - A test that hangs (an error mid-coroutine leaves it waiting forever) is cut after `TOPE_S` (420 s). It counts as a failure, the backup is restored, and the run quits.
  - A test file that doesn't compile counts as one failure, and the run continues.
- **A test** is one file here that `extends Comprobacion` and implements `correr(r)`. `r` is the runner:
  - `r.ok(cond, texto)`
  - `r.ir_a(escena)`, `r.escena_es(ruta)`
  - `r.frames(n)`, `r.segundos(s)`
  - `r.saltar_ciclo()`, `r.cerrar_tazo()`, `r.apretar(accion)`
  - `r.nodo(grupo)`, `r.autoload(nombre)`

  Add its name to `Correr.LISTA`. Assign autoloads with `=`, not `:=`: `r.autoload()` returns an untyped value and `:=` won't parse.
- **Tests:**
  - `especiales`: the charged slash, the spin and the air thrust are unlocked by the campaign or by the tazos (`Misiones.ataques_de_campana`), and the album pays for the whole tree.
  - `noches`: the count, the garrafonero on night 3, the record, the milestone tazo, horde growth, repeating bosses, and that arriving at night doesn't count another night.
  - `bolsa`: a faint drops the bag; by day it lies on the floor; at night the leader carries it, with guards, the backpack on a bone and the drinking; killing him drops it; a second faint replaces it; it can be picked up.
  - `guardado`: save/load of the autoloads, the night, the campaign (`Guardado.CAMPANA`) and the defeated bosses; the arrival point is taken once; Partida nueva wipes it.
  - `capilla`: the chapel (F3): the cupo, water at dawn, the filter mission after the gate guard, a Puri-GelA outside the walls, and that it saves.
  - `entrada_jefe`: Juanjo's `EntradaJefe` is gated by milestone without a mission; inside the fight there is `aguante`; a faint returns with the bag at the entrance.
  - `dialogo`: the `DialogueBox` opens, pauses and closes with Space.
  - `marro`: the heavy combo (`Player.PESADO`): with the marro the swing is `Sword_Heavy_A`, it hasn't hit at 0.3 s (the machete hits at 0.24), it stuns, the first two swings nudge the zombie (it stays in reach) and land, the third (`Sword_Heavy_C`) throws it, one swing hits three zombies in front without killing any and misses the one behind, the garrafonero (a boss) is hit but not pushed, and with the machete the combo is unchanged.
  - `buffs`: the pharmacy buffs go to the buff pocket, get used up, stack, the Suero fills the stamina and they end after their minute.
  - `menu`: the brown pause menu: picked-up armour and boots go to Equipo, not the backpack (worn at once into an empty slot, swapping keeps the old one in Equipo, the character is shown in 3D) and gives protection but no life, boots refill stamina faster (`Bonos.ropa`, `factor_aguante`), another armour sends the old one back, taking off boots; each item to its pocket, Q eats the curar pocket first, X spends the buff pocket's estampita; armour and pockets survive save/load; the menu opens and pauses, all six tabs open, H switches Tazos between Habilidades and Álbum, J switches Libreta between Diario (first) and Bestiario, L opens the Bestiario, Enter in Equipo takes off the worn armour, closing unpauses.
  - `taller`: the tier workshop (`docs/items.md` §4.2): four tiliche families with icons, Plata de Taxco the only especial, drops 75 % and 90/9/1 (fixed seed), hunters roll twice, the 3:1 cambalache, the 24 recipes and their formula (I, III, IV), making the tubo and upgrading it to the marro (the old piece is kept by La Chava), armour upgraded from Equipo while worn, the new amulets (`Bonos.drops`, Santa Muerte once per night), and old tiliches in a save turning into the new ones.
  - `misiones`: the single offer rule: in the tutorial only tortillas (and the optional agua_fila) are offered and the dog's giver refuses; with the gate open, every giver has "!" if and only if `_por_que_no` is empty, by day and at night; defender_tinaco only at night; accepting the ball then the dog switches the followed mission and the ball appears when you go back to it; save and load keep following it; what your missions still need is fiable.
  - `carga`: carrying mission things: picking up the ball puts it in your arms (no beam), you can't heal while carrying, Space drops it at your feet with a minimap mark and it's remembered (`Misiones.carga_suelta`), the giver won't take it while it's on the floor, it stays where you left it after a scene change and comes back to your arms if you were carrying it, and if you don't pick it up within `CARGA_PIERDE` the mission is reset and offered again.
  - `sueno`: the new-game dream (`DefensaTinaco.sueno`):
    - the park text appears (`Cinematica`, 8 shots) while the night waits;
    - skipping it starts the night in fácil with only the machete and the pistol in hand, no specials, no backpack, the first `PistasSueno` hint and Q healing without spending;
    - closing the night by hand loads Santa Mugre with nothing borrowed, campaign specials, the Day 1 move/heal hints done and the fortress text ("Todo fue un sueño", once);
    - you wake inside your house with the guide on tortillas.
    - The save points to the dream after the creator and to Santa Mugre after waking (`Guardado.guardar_arranque`).
    - Once `user://arranque.cfg` says you woke, a second new game shows "Esc dos veces: saltar el sueño", and two Esc wake you.
  - `dia1`: plays the whole Day 1 chain (`Misiones.TUTORIAL`) from the bed to accepting the gate guard: time frozen, no pistol, the checklist, the first control hint and that doing it removes it, the guide's blinking letter; for each mission the guide points at its giver with "!", talking twice gives it, each step has somewhere to go (the shop arrow isn't the giver), shopping with $0 is fiado (the yonke's tenis free at the taller), cans, punching bags and scrap piles appear near the giver and count, "?" when delivering, what each one leaves (taco, resortera, cangurera); accepting the gate reloads the colony at night with time running, the pistol back and the checklist gone.
  - `tutorial`: a new game wakes you inside your house in Santa Mugre with no active mission, and the arrow/minimap target is the tortillas giver (the first Day 1 tutorial mission); inside the house the street arrow is hidden and the bottom line says who to look for; accepting the mission removes the guide.
  - `escenas`: the main scenes load and keep running (`inicio`, `safehouse`, `map_test`, `mapa`, `defensa_tinaco`, `lombrices`, `catrina`, `tuneles`).
- **What it doesn't see:** anything that needs a window or the eye (screenshots, FPS: `tools/medir_mapa.tscn`), and the `simi_jefe.gltf` import error (its `scene.bin` is gitignored, JJ has it locally).
