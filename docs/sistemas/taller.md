# Crafting: El Yonke de Don Chava (tier workshop, JJ 2026-11-25; first proposal by AG, spec §4.13)

> Moved from the root `CLAUDE.md` on 2026-11-11, word for word. Keep it in sync with the code; the root keeps only a pointer here.

Kingdom Hearts 1-style synthesis with this world's own items.

**The tier workshop (JJ, 2026-11-25, coded 2026-12-02; design in `docs/items.md` §4.2).** The six sets, thresholds, blueprints and the old six material families are gone.

- **Tiliches (materials), `scripts/Materiales.gd`:** 4 families, one per equipment slot (`FAMILIAS`, `ESPACIOS`; `METAL`/`TELA`/`HULE`/`AMULETO`) × 3 levels (`NIVELES`): Lata/Varilla/Cobalto 84, Hilacha/Tela/Cuero, Liga/Hule/Llanta, Frijol rojo/Obsidiana/Cuarzo. One ESPECIAL: Plata de Taxco (sold at el punto, `InventoryItemData.material`). TROFEO: Marca de cazador, Ojo de turba, Tapa del tinaco, Diente del jefe, Chancla de oro, Casco de GelA, Escama de la Madre, Corona de flores.
  - Old saves: `Materiales.VIEJOS` / `actual(id)` map the old ids (rebaba→lata, trapo→tela, cable→hule...) when `Guardado` loads; Lumbre, Agua and the old especiales are dropped. The vitrina only loads ids that are still trophies.
  - **Drops (`botin`)** are the same all game (zone and night no longer count; the signature keeps them): 75 % one tilich of a random family, 90 % suelto / 9 % bueno / 1 % fino; hunters and the boss roll twice (`TIRADAS_CAZADOR`); the Ojo de venado (`Bonos.drops`) moves 10 points from suelto to bueno. Chatarra piles give 2-4 sueltos. No more alambrón piles, blueprints, baba verde, polvo de Serenol, Ceniza or cobalto zombie.
  - **Cambalache (`Taller.cambalache(familia, nivel)`):** `CAMBALACHE` (3) of a level → 1 of the next, same family, everything that fits in one go; free. The last tab of `TallerUI`.
- **Recipes, `scripts/Recetas.gd`:** 24 pieces in 5 lines (`LINEAS`: Filo, Pesadas, Armadura, Botas, Amuletos), each with `tier`, `tres`, `principal`/`secundaria` family, `trofeo` (tier IV) and `anterior`. One formula (`TIERS`): I = 4 + 2 sueltos, $30; II = 4 + 2 buenos + piece I, $80; III = 4 + 2 finos + piece II + 1 Plata, $150; IV = 3 + 2 finos + piece III + its trophy, $300 (`materiales(id)`, `pesos(id)`). Amulets have no previous piece.
- **`Taller` autoload:** `por_que_no(id)` ("anterior", "cangurera", "materiales", "pesos", "lleno"), `hacer(id)` spends tiliches, pesos (`costo`, Regateo, never skin tone) and the previous piece (`_quitar_pieza`: from the backpack, or from Equipo via `Bonos.soltar_ropa`, even if worn), then `Inventory.add_item` (armour/boots go to Equipo and are worn if the slot is empty). `hechos` (only for the "hecho" mark) persists in `user://taller.cfg`; old ids and the old `planos` key are dropped on load.
- **New amulet effects (`Bonos`):** `drops` (Ojo de venado), `cura_zombi` (Collar de obsidiana, `Zombie._morir`), `levantarse` (Collar de la Santa Muerte: `Supervivencia._santa_muerte`, once per night, `Bonos.levantado`, saved), `cura` (Listón: `Inventory.usar_curacion` heals 50 % more). New pieces: `resources/taller/femur_cobalto.tres`, `collar_obsidiana.tres`, `collar_santa_muerte.tres`.
- **The Tiliches autoload (`scripts/Tiliches.gd`)**, the cangurera, the loot boxes (`CajaBotin`) and the vitrina work as before:
  - Counts outside the inventory; "+2 Lata" notices bottom right; reset on restart. **The cangurera holds the tiliches** (`Inventory.cangurera`, from the mission `resources/misiones/cangurera.tres`); without it `Tiliches.dar` returns false and warns, and the Tiliches tab is greyed. Trophies don't need it and persist in `user://taller.cfg` (section `vitrina`), shown with V at La Chava's.
  - `CajaBotin.soltar` turns a drop into bouncing boxes coloured by level (Suelto purple/gold, Bueno red/silver, Fino blue/white, especial green) plus 1-3 coins; they fly to you within 4 m (Imán).
  - Icons: `godot --path . --headless -s tools/taller/iconos.gd` (16 × 16, `textures/materiales/`).
- **Trophies (`scripts/map/Hazanas.gd`):** Marca de cazador and Ojo de turba from hunters, Chancla de oro from a kill with no weapon, Tapa del tinaco after a night with no tinaco damage, Diente del jefe from the boss, Casco de GelA from the GelA variant (the only rare variant left, `Zombis._variante`). The Escama de la Madre (`PruebaLombrices._gano_pelea`) and the Corona de flores (`PruebaCatrina._gano_pelea`) come from winning those fights, paid or not.
- **The place:**
  - **Map:** `scripts/map/YonkeMapa.gd` is a node in `map_test.tscn` at a vacant lot in Parques de Santa Mugre, with the stores' yellow arrow; giro `yonke` → `scenes/interiores/yonke.tscn`.
  - **Interior:** `Yonke.gd` (extends `Interior`) with La Chava; it opens `TallerUI.gd` (←→ line, ↑↓ piece, Enter make, V vitrina) and the chosen piece floats on the counter. `tools/taller/foto_taller.tscn` takes a picture of each tab.
- **Using what you make:** weapons use `alcance`, `empujon`, `velocidad`, `quema` (`Player._atacar`); amulets go in the 2 `Bonos` slots; armour and boots are collected in Equipo (`Bonos.ropa`, `docs/sistemas/inventario.md`).
- **Inventory keys:** **B / RB** (`inventory_tiliches`) opens `TilichesUI.gd`, the materials page (only with a cangurera).
- **Safehouse:** the yonke is on the left.
  - Shift+P puts on a cangurera and gives +5 of every tilich; Y also takes the cangurera off.
  - The tazo kid stands near the yonke.
  - Shift+K gives the tier I piece of every line except amulets (to test upgrades).
  - Ctrl+L gives all trophies (Shift+L is the Madre del Cárcamo).
  - Shift+Y makes the workshop forget everything (and empties the vitrina).
