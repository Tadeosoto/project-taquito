# Missions (code)

How the mission system works in code. Read it before changing `Misiones`, `MisionesMundo`, `PasoMision`/`MisionData`, a step type, a `lugar` keyword, or adding a mission. The mission design (who gives what, lines, pay) is in `docs/misiones.md`; the root `CLAUDE.md` keeps only a summary. (Moved out of the root `CLAUDE.md` on 2026-11-20 to keep it under 25 KB.)

## The autoload and the journal

`Misiones` autoload (`scripts/Misiones.gd`):

- **Offers and the journal:** people give missions by day; offers stop at the dusk warning. Missions are played by day or night. Any number wait in the journal (`aceptadas`, no cap) but only `activa` advances (`elegir` switches it, progress is kept).
- **Step hours:** each `PasoMision.cuando` (DIA, NOCHE, CUALQUIERA) says when that step can be done. Outside it the mission waits (no failure, its timer stops), so a night delivery can end with an ENTREGAR to the giver the next day.
- **LUGAR missions:** `MisionData.inicio = LUGAR` missions start at a place (`empezar_en_lugar`), stay out of the journal and push the journal's mission aside until they end.
- **Once per day:** each mission once per day; it fails when its timer ends.
- **Across scenes:** the state survives scene changes. Only `Inicio` and the safehouse call `reiniciar()`.
- **The journal UI:** `MisionesUI.gd` (inventory tab, J). Enter makes a mission the active one (`Misiones.elegir`) and opens the paper map on its pointer. It's refused during a LUGAR mission or while `manos_ocupadas` (carrying the dog).
- **Carried things and hour hints:** a step's `carga` is only carried during its hour. Accepting one whose first step is at another hour shows the protagonist's thought on screen (`Supervivencia.avisar`), not a giver line.
- **Giver marks on maps:** while a giver offers work, `MisionesMundo` lists it in `Misiones.dadores`: principal missions (`MisionData.principal`: the tutorial and the story) with their giver's `inicial`, the rest (encargos) with "!"; `MapaUI`/`MapMinimapa` draw it in a circle (docs/diseno-progresion.md §5).
- **The single offer rule (2026-12-04):** `Misiones.por_que_no(mision)` returns "" when the mission is offered, or why not (`NO_ACEPTADA`, `NO_HECHA`, `NO_PREMIO`, `NO_REQUIERE`, `NO_TUTORIAL`, `NO_HORA`, `NO_OCUPADO`); `disponible` is `por_que_no == ""`. `MisionesMundo._por_que_no` adds the scene's own reason (`NO_REJA`: in Santa Mugre, what leaves through the gate before it opens). **The "!", the giver's line (`_linea_de_no`), the guide and the map marks all come from `_por_que_no`**: never check offers anywhere else. Comprobación `misiones` checks "!" ⇔ offered for every giver, day and night, in and after the tutorial.
- **Offer hour:** `MisionData.hora_oferta` (`DIA` until the dusk warning, `NOCHE`, `SIEMPRE`; `abierto_de_noche` counts as `SIEMPRE`), apart from each step's `cuando`. Givers that offer at night stay at night. `defender_tinaco` is `NOCHE`.
- **The Day 1 tutorial chain:** `Misiones.TUTORIAL` (tortillas, chiles, encargo, pelota, cangurera, guardia_reja; all `una_vez`): while `en_tutorial()` only `siguiente_tutorial()` and `TUTORIAL_OPCIONALES` (agua_fila) are offered. It ends on accepting the guardia de la reja, or with the gate already open (old saves). `sin_tutorial` turns it off (the safehouse).
- **Several accepted (2026-12-04, RDR-style):** accepting one makes it the one you follow (`activa`); the previous one waits with its progress in `_guardado`. `se_puede_pausar()` is false during a LUGAR mission, with something in your arms or a route step in progress (escort, carga, defender, camioneta): then nothing else is offered (`NO_OCUPADO`) and `elegir` refuses. What a step needs in the world (the ball, the dog) is spawned by `MisionesMundo._cambio` for the followed mission.
- **Save:** `Guardado` stores `seguida` and `avances()` (each accepted mission's step, visits and time); loading calls `Misiones.restaurar`, which follows the same mission again (before, none was followed after Continuar).
- **Fiado:** shops give you for free what your accepted missions still need when you can't afford it (`Misiones.falta_para_misiones`, `Interior` comprar: "pa'l encargo"), so spending your money elsewhere never blocks a mission (JJ, 2026-12-04).

## What's in the world (`MisionesMundo`)

`scripts/map/MisionesMundo.gd`, created by `Partida`, holds what's in the world:

- givers: `npc.tscn` using `al_hablar`, a callable returning the line for each press;
- the objective arrow and the objective line;
- **the Day 1 tutorial guide** (JJ, 2026-12-04): with no active mission, in Santa Mugre and while offers are open, `_guiar_al_tutorial` points the arrow and the minimap at the giver of the first `TUTORIAL` mission (tortillas, chiles, encargo, cangurera, pelota, agua_fila) that is still `disponible`, and the bottom line says "Te buscan: <mission name>". Inside your house the street arrow is hidden. It's re-checked in `_cambio` and `_actualizar_signos` (accept, pay, dawn, dusk). While the tutorial missions are still once per day (`una_vez = false`), it points at tortillas again on the next day;
- delivery spots;
- the dog (`CosaMision.gd`);
- the minimap and paper-map targets.

**To add a mission without code:**
1. Copy a `.tres` in `resources/misiones/`: a `MisionData` with `PasoMision` steps (`TENER_OBJETOS`, `ENTREGAR`, `VISITAR`, `RECOGER`).
2. Add it to `Misiones.ARCHIVOS`.
3. Give it a giver spot. The safehouse's `vecinos` list has one per mission plus the tazos kid.

A new `lugar` keyword or step type needs code in `MisionesMundo`.

**House deliveries** (`lugar = "casas"`, P4): random house fronts 18-120 m from the giver (`_lugares_de_casas`).
- Never a house inside a fortress, nor one outside whose front faces the wall (`MuroColonia.adentro`).
- For every house delivery (`LLEVAR_CARGA` or `VISITAR` to `casas`: the water, `garrafones`, `medicina_noche`; `_reparto_afuera`), accepted inside a Blender colony: the arrow points to the nearest exit, and the houses are picked outside near that gate.
- In Santa Mugre, like "Al médico", it isn't offered until the gate is open, and its giver shows no "!" (`_espera_la_reja`; 2026-12-04: `garrafones` marked nothing inside the colony).

## Route steps (S2a)

**`ESCOLTAR`** spawns an `Acompanante` at the giver; the step ends when both reach `lugar` (`casas`, `giro:x`, `marca:x`). `scripts/map/Acompanante.gd`:
- Follows the player at 3.6 m/s through `Zombis.campo_jugador`, the flow field, which keeps running by day while any exists.
- Goes straight within 3.5 m and teleports next to you if stuck.
- Has `vida`, `recibir_golpe` and `cayo`.
- `Zombie._destino` goes for the nearest one if it's closer than the player.

**`LLEVAR_CARGA`** is `VISITAR` with `carga` in hand and `pesos_por_entrega` per stop.

Both are one-hour steps:
- `Misiones.ruta_en_curso()` is true while in hour, and `elegir` is refused meanwhile.
- The mission fails if the hour ends (dawn = police) or on `Misiones.desmayo()` (from `Supervivencia._desmayarse`).
- Use `Misiones.cambio_de_escena()`, not a bare `es_noche = false`: it avoids a false failure on the unknown-hour frame.

## DEFENDER, CAZAR, ENTRAR_A

**`DEFENDER`** holds `segundos` within 20 m of `lugar`.
- The clock only runs there (`Misiones.defendiendo`); zero = win.
- `Zombis.aparecer_turba(cuantos, angulo)` fires every `ola_cada` s. The size is `cuantos`, not `turba`; `turba` is CAMIONETA's.
- An optional `acompanante` stays put (`Acompanante.quieto`, draws zombies from 22 m) and its fall fails the mission.
- Zombies hit an `Acompanante` from its `radio`, and walk to a far, still one along the streets (`campo_jugador`).

**`CAZAR`** puts a red-"!" zombie near `lugar` when you're within 70 m (`Zombis.sacar`, unalerted). Maps show a 25 m area.
- Its death by hits completes the step; `Zombie.cayo_al_amanecer` excludes the dawn fall.
- It respawns if lost.

**`ENTRAR_A`** is an arrow at `lugar`, a one-point `VISITAR`.

**`ENTRAR_A` with `escena`** enters a boss scene through `PasoJefe` (`scripts/mapa/PasoJefe.gd`: `entrar`, `volver(gano)`, flag `desde_juego`).
- `catrina.tscn` and `lombrices.tscn` check the flag. With it they return to the map on a win or a faint; without it they restart as test scenes.
- Winning completes the step (`MisionesMundo._resolver_jefe`).
- `MuroColonia` puts the player back where they entered.

**Boss entrances** are fixed `EntradaJefe` nodes (`scripts/mapa/EntradaJefe.gd`: a yellow arrow like a shop, `id`/`escena`/`nombre`, always open). Missions point to them with `lugar = "entrada:<id>"`. `map_test` has `EntradaTuneles` (`id` "tuneles", `scenes/tuneles.tscn`): the cañerías, whose far door goes on to `lombrices.tscn` with `PasoJefe.seguir` (same visit, same mission), so a mission to the Madre should be an ENTRAR_A with `escena` = the tunnels scene.
- Without the matching ENTRAR_A mission, winning gives no prize, advances nothing and only marks the boss beaten (`PasoJefe.hay_premio()`, which the boss scenes check).
- A beaten boss shows a "repetir la pelea" legend and needs the interact key to re-enter.
- You reappear 4 m in front of the arrow (its +Z).

## Vehicles on streets and CAMIONETA

**`CallesRuta`** (`scripts/mapa/CallesRuta.gd`) reads the streets from `textures/map/minimapa.png`:
- `entre`/`entre_varias`: A* and Dijkstra on a 2 m grid;
- `seguir`;
- `es_calle`.

**`ConductorCarro`** (`scripts/mapa/ConductorCarro.gd`) drives any +Z-front `Node3D` along such a route (`iniciar`, `llego`, `pausa`, `parar_al_final`).

**`CAMIONETA`** (S11): `CamionetaReparto`, an `Acompanante`, drives house stops at jog speed until before dawn. Hordes come at stops and while driving (`ola_andando`).

**`lugar = "salida_colonia"`** (Santa Mugre's chofer): accepting cuts to night outside a random colony gate with the truck driving. `MuroColonia` closes the colony to `CallesRuta`.

## Tinaco defences

- **The outside tinaco defence** is an ENTRAR_A scene (`defender_tinaco`, see `scripts/defensa/CLAUDE.md`). In the big map it is offered by Chava at each of the five `SitiosTinaco` tinacos.
- **The gate event (F1)** is `evento_reja.tres`, given by nobody, so it's not in `ARCHIVOS`.
  - `Misiones.cae_la_noche` wears the gate every real nightfall and, inside Santa Mugre, rolls the failure. The `anochecio` that a scene emits on its first frame doesn't count (`MisionesMundo.NOCHE_DE_ESCENA_MS`).
  - It starts as a LUGAR mission: DEFENDER at `lugar = "tinaco_plaza"` with `acompanante = "tinaco"` (`TinacoVida`, an invisible `Acompanante` with the tinaco's radius). Hordes come from the failed gate (`Misiones.reja_falla`).
  - Losing asks "¿Otra vez?" (`PreguntaReja`, 3 retries, each easier). Without retries, `Misiones.tinaco_perdido` is set and `TinacoComunitario.quitar_virgen` runs; `Colonia` builds it without the Virgen from then on.
  - Safehouse: Shift+F10. Test: `tools/mapa/probar_evento_reja.gd`.

## The Decreto 47 papers

`lugar = "papeles_decreto"` (RECOGER ×2) places the two papers on the archive tables of the palace offices (`PalacioOficinas.papel(i)`), once `PalacioOficinas.listo`; from a Blender colony (no palace) there's no pointer. The arrow goes to the palace door (`frente_puerta()`) while you're outside the offices, and to the nearest paper inside. Forcing the door, entering and the zombies inside are `PalacioOficinas`'s (see `docs/mapa/tecnico.md`, palace). `BodegaGela` no longer belongs to this mission: it opens for a step with `lugar = "papeles_bodega"` (none yet). Test: `tools/mapa/probar_decreto.gd`.

## Mafia (M7) and police

- **The chain:** `mafia_1`..`8` chain via `MisionData.requiere`/`abierto_de_noche`.
- **Where:** `donde`/`lugar` `punto:<origen>` puts the giver and the delivery beside the door, off the store arrow.
- **The box:** `PasoMision.soltable`. Attack drops it, Space picks it up.
- **La Gotera:** 5 deliveries open it (`Misiones.favela_abierta`).
- **Police by day:** `Cuicos`/`Cuico` shoot whoever carries the box. Cuicos, `DropsRaros` and outside nights are in `docs/sistemas/noche-zombis.md`.
- **Police slang:** cuicos, cerdos, marranos (not "blancos").
- **Carrying:** `Player.cargar`/`soltar_carga` show something held, with `Walk_Carry`.
- **Tests and store arrows:** stepping onto a store's yellow arrow enters the store, so tests must stand beside it.

## Test missions and test scripts

**Test missions:** `escolta_noche`, `reparto_noche`, `antena_noche`, `caceria_noche`, `entrada_dia`, `defender_tinaco`, `camioneta_noche`.

**Headless tests** (`godot --path . --headless -s <script>`):

| Script | What it covers |
|---|---|
| `tools/mapa/probar_al_medico.gd` | clinics in both fortresses |
| `tools/mapa/probar_reparto.gd` | house deliveries outside fortresses |
| `tools/mapa/probar_evento_reja.gd` | F1 |
| `tools/mapa/probar_decreto.gd` | the Decreto 47 in the palace offices |
| `tools/mapa/probar_fortalezas.gd` | — |
| `tools/mapa/probar_palacio.gd` | — |

- **`lugar = "giro_afuera:<giro>"`** (2026-11-24, F3, `filtro_capilla`): like `giro:<giro>`, but only stores outside every fortress wall (`MuroColonia.adentro`). Inside a walled colony there is none, so `ENTRAR_A` points the arrow to the nearest exit (`_salida_cercana`) and places the store once you are on the big map. `MisionesMundo._tienda(lugar, afuera)`.
- **The chapel** (F3): `Misiones.capilla_dejadas` / `capilla_listas` / `capilla_cupo` (saved through `Guardado.CAMPANA`). `amanecer()` turns the containers left into ready water; `_cobrar` raises the cupo by `CAPILLA_FILTRO` when `filtro_capilla` is completed. The exchange itself is Padre Chuy's `al_hablar` in `scripts/interiores/Templo.gd`.

### Day 1 additions (2026-12-04)

- `MisionData.quien` (who gives it, for the "<quien> te busca." notice when the previous tutorial mission ends) and `MisionData.al_aceptar` (items handed over on accepting; the resortera of `tiro_al_blanco`).
- RECOGER steps can use colony pieces: `lugar` "latas:<marca>", "costales:<marca>" or "chatarra:<marca>" (`MisionesMundo._poner_piezas_colonia`, pieces placed on free floor visible from the mark). Cans and bags are `BlancoTutorial`; scrap piles are `CosaMision`s that give `CHATARRA_DA` tiliches.
- `Misiones.tutorial_aqui()`: tutorial and inside a Blender colony. While true, `Ciclo` doesn't advance, the bed refuses, and `Pistola.armas()` leaves out the pistol.
- A marker shared by several missions (the profe: pelota, then tiro_al_blanco) switches to the next one when one is done (`MisionesMundo._rotar_marcas`).
- `Taller.costo` is 0 for a piece an accepted mission still needs (`Misiones.falta_para_misiones`), and missions count worn clothes (`Misiones._unidades`).
- Full design and status: `docs/diseno-progresion.md` §9.1. Test: `dia1`.

### Carrying (2026-12-05)

- With anything in your arms (`Player.cargar`): the arms hold it on top of any leg animation (`character_animation` node `brazos_carga`, Walk_Carry from the waist up; sprinting uses the Sprint legs), no weapons, no healing (Q or the bag's Utilizar), no rolling, and the weapon in hand is hidden.
- Space (when nobody to talk to is near; you deliver by talking) or the attack click drops it at your feet (`pidio_soltar_carga` -> `MisionesMundo._soltar_caja_al_piso`), for every carry: the step's `carga` or the thing a RECOGER step picked up. Dropped, it has the light beam and a minimap dot, and Space picks it up again without counting the step twice. Nothing counts as delivered while it's on the floor.
- `Misiones.carga_suelta` remembers it across scenes (scene, colony, spot, time). After `CARGA_PIERDE` s on the floor the mission resets (`Misiones.reiniciar_mision`: not marked done today, so the giver offers it again from zero).
- Carrying the picked-up thing (an ENTREGAR right after a RECOGER) survives a scene change: `_restaurar_carga` rebuilds it in your arms.

### The new start (2026-12-05)

- **Dream first:** a new game starts in `defensa_tinaco.tscn` with `DefensaTinaco.sueno` (`Inicio._jugar_ranura`), then wakes in Santa Mugre. The detail is in `scripts/defensa/CLAUDE.md`.
- **Day 1 chain:** `Misiones.TUTORIAL` is now tortillas, chiles, encargo, pelota, machete, cangurera, yonke, perro_birrias and guardia_reja.
- **perro_birrias:** a one-time copy of the daily `perro`. The daily one never counts as done, so it would block the chain. While it is active, `_lugar_perro` uses `marca:Perro_Virgen` beside the Virgen's tinaco. The giver is `marca:Senora_Birrias`, facing the plaza. `tiro_al_blanco` is deleted, and the slingshot is sold at the ferretería.
- **El machete** is TENER the machete, then back to the guard; there are no punching bags. The `latas:`/`costales:` piece types and `BlancoTutorial` stay in `MisionesMundo`, unused for now.
- **guardia_reja:** the padre Chuy introduces himself. His `oferta` is split into several DialogueBox boxes by blank lines ("\n\n", `npc.gd`). He offers it from the west gate (`marca:Chuy_Reja`); `Chuy_Atrio` stays for `filtro_capilla`.
