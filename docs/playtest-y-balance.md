# Playtest de misiones y balance del progreso — plan

Plan de JJ (2026-12-02): jugar todas las misiones una por una para darles el visto bueno, y con lo que salga de ahí hacer una primera pasada al balance del progreso (cuánto debe dar cada mejora). Se trabaja por bloques, como `plan-noche.md`: se tacha lo terminado y se anota en el registro de abajo.

La idea para que no abrume: **primero que todo funcione, luego que se sienta bien, y al final los números**. No se balancea nada mientras haya misiones rotas, y no se balancea "a ojo": cada número se decide contra una meta escrita (§3).

## Cómo se usa (para Claude y para JJ)

Como `plan-noche.md`, una misión a la vez:

1. **Al abrir sesión**, Claude lee este archivo y le dice a JJ **"Sigue: <misión>"**: la primera fila de §2 (en orden) sin la **F** tachada; si todas funcionan, la primera sin **VB**. Le dice también cómo llegar a ella (quién la da, a qué hora, dónde) y le recuerda abrir el juego con `godot --path . -- --bitacora`.
2. **JJ la juega** en el mapa real y cuenta qué le pareció: qué falló, qué cambiaría, en qué momentos presionó F12.
3. **Claude lee la bitácora más reciente** (`~/.local/share/godot/app_userdata/Guadalajaja/bitacora/`, la carpeta con la fecha más nueva: `eventos.log`, `misiones.csv`, `rendimiento.csv` y las capturas de F12), cruza lo que dijo JJ con lo que pasó y propone el arreglo. Los cambios de números de balance se anotan pero no se hacen todavía (§3.4), salvo que JJ lo pida.
4. **Al quedar bien**: Claude tacha **F** (y **VB** si JJ le da el visto bueno), llena Dif, Div, Tiempo y Notas, agrega una fila al registro de sesiones de abajo y dice cuál sigue.

---

## 1. Cómo se juega

**Todo en el mapa real** (`map_test`, desde la pantalla de inicio con **Partida nueva**), nunca en el safehouse (JJ, 2026-12-02): se prueba lo que va a jugar la gente.

- **En orden, como un jugador.** Los bloques de §2 van en el orden en que se encuentran, y varios dependen del anterior (`guardia_reja` abre la cucarrata y el filtro; la cucarrata abre la mafia; la mafia 5 abre La Gotera; los jefes salen por hito de noche).
- **Dos marcas por misión.** **Funciona** (arranca, avanza, se entiende, paga) y **Visto bueno** (es divertida, dura lo justo y paga lo justo para cuando sale). Una misión puede funcionar y aún no tener el visto bueno.
- **No se cambian números mientras se juega**, solo se anotan. Lo que esté roto se anota y se arregla entre sesiones; si rompe la partida, se arregla antes de seguir.
- **Una copia de la partida al empezar cada bloque.** La partida vive en `user://partida.cfg` (la carpeta se abre desde el lanzador **Pruebas**). Copiarla como `partida_bloque2.cfg`, etc., para poder volver a probar un bloque sin rejugar todo lo anterior.
- **Atajos del mapa:** **N** salta al siguiente anochecer o amanecer, **V** prende el dron para ubicar dadores y lugares desde arriba, **M** abre el mapa de papel.
- **Lo lento:** las misiones tardías (mafia 8, La Mojiganga en la noche 15) piden muchas noches de juego. Si eso frena el playtest, ver §4 (modo playtest del mapa).

### Por cada misión, revisar

1. **La oferta:** el dador sale a su hora y en su lugar, el texto se entiende y dice qué hay que hacer.
2. **El camino:** la flecha y la marca del mapa (M) llevan a donde es, cada paso avanza y el diario lo dice.
3. **Fallar:** qué pasa si te desmayas, si amanece o si sueltas la carga. ¿Se puede reintentar?
4. **El final:** paga lo que dice, da el premio y la despedida tiene sentido.
5. **Lo que abre:** si es llave de otra (`requiere`), la siguiente aparece.
6. **Cómo se sintió:** dificultad 1-5, diversión 1-5, y una línea de por qué.

---

## 2. Las misiones, por bloques

Es el orden en que las encuentra un jugador. Pago tomado de los `.tres` de `resources/misiones/`.

Columnas: **F** = funciona, **VB** = visto bueno. Dif/Div = dificultad y diversión del 1 al 5.

### Bloque 1 — Día, los vecinos (enseñan el mapa)

| F | VB | Misión | Archivo | Pago | Dif | Div | Tiempo | Notas |
|---|---|---|---|---|---|---|---|---|
| [x] | [ ] | Encargo de compras | `encargo` | $100 + premio | | | 0:29 | 2026-12-02: funciona; neto +$35 (galones a $34). Empezó con el inventario lleno y no cupieron unos Takis. JJ: el Bloque 1 se vuelve el tutorial en Santa Mugre (ver registro) |
| [ ] | [ ] | Repartir garrafones | `garrafones` | $90 + premio | | | | |
| [ ] | [ ] | Buscar al perro | `perro` | $60 | | | | |
| [ ] | [ ] | La cangurera del tianguis | `cangurera` | premio | | | | |
| [ ] | [ ] | La pelota en la azotea | `pelota` | $50 | | | | |
| [ ] | [ ] | Tortillas para la vecina | `tortillas` | $70 | | | | |
| [ ] | [ ] | Agua para la fila | `agua_fila` | $60 | | | | |
| [ ] | [ ] | Chiles para el mercado | `chiles` | $45 | | | | |

### Bloque 2 — Las primeras noches

| F | VB | Misión | Archivo | Pago | Dif | Div | Tiempo | Notas |
|---|---|---|---|---|---|---|---|---|
| [ ] | [ ] | Medicina de noche | `medicina_noche` | $80 | | | | |
| [ ] | [ ] | Don Chuy a su casa | `escolta_noche` | $90 | | | | |
| [ ] | [ ] | Agua de noche | `reparto_noche` | $30 | | | | |
| [ ] | [ ] | La antena de Sofía | `antena_noche` | $120 | | | | |
| [ ] | [ ] | El que se comió a la vecina | `caceria_noche` | $150 | | | | |
| [ ] | [ ] | La entrada | `entrada_dia` | $40 | | | | |

### Bloque 3 — El tinaco

| F | VB | Misión | Archivo | Pago | Dif | Div | Tiempo | Notas |
|---|---|---|---|---|---|---|---|---|
| [ ] | [ ] | Defender el tinaco (probar los 5 sitios, del fácil al difícil) | `defender_tinaco` | $150 + premio | | | | |
| [ ] | [ ] | El tinaco de la Virgen (evento de la reja: sale solo en Santa Mugre, ver `docs/sistemas/misiones.md`) | `evento_reja` | $200 | | | | |

### Bloque 4 — Santa Mugre

| F | VB | Misión | Archivo | Pago | Dif | Div | Tiempo | Notas |
|---|---|---|---|---|---|---|---|---|
| [ ] | [ ] | La guardia de la reja (llave del bloque 5 y del filtro) | `guardia_reja` | $120 | | | | |
| [ ] | [ ] | Un filtro para la capilla | `filtro_capilla` | $80 | | | | |
| [ ] | [ ] | La antena de Sofía (la de Santa Mugre) | `antena_sofia` | $120 | | | | |
| [ ] | [ ] | El Decreto 47 | `decreto_47` | $150 | | | | |
| [ ] | [ ] | Al médico (Karla, atrio) | `al_medico` | $100 | | | | |
| [ ] | [ ] | Al médico (farmacia del tianguis) | `al_medico_gotera` | $100 | | | | |
| [ ] | [ ] | El agua de afuera | `camioneta_noche` | $40 | | | | |
| [ ] | [ ] | La ficha de la camioneta | `camioneta_gabriel` | $40 | | | | |

### Bloque 5 — La cucarrata y la mafia

| F | VB | Misión | Archivo | Pago | Dif | Div | Tiempo | Notas |
|---|---|---|---|---|---|---|---|---|
| [ ] | [ ] | Lo peor que he visto (primer jefe) | `cucarrata` | $300 | | | | |
| [ ] | [ ] | Entrega a La Palmira | `mafia_1` | $60 | | | | |
| [ ] | [ ] | Entrega a Arroyo Seco | `mafia_2` | $70 | | | | |
| [ ] | [ ] | Entrega a Arroyuelo | `mafia_3` | $80 | | | | |
| [ ] | [ ] | Entrega a Real del Monte | `mafia_4` | $90 | | | | |
| [ ] | [ ] | Entrega a Haciendas de San José (abre La Gotera) | `mafia_5` | $100 | | | | |
| [ ] | [ ] | Entrega a Parques del Bosque | `mafia_6` | $120 | | | | |
| [ ] | [ ] | Entrega a Bahía de Banderas | `mafia_7` | $130 | | | | |
| [ ] | [ ] | Entrega a El Mante | `mafia_8` | $150 | | | | |

### Bloque 6 — Jefes y noches (no son misiones, pero marcan el progreso)

| F | VB | Qué | Cuándo sale | Dif | Div | Notas |
|---|---|---|---|---|---|---|
| [ ] | [ ] | El garrafonero | hito de la noche 3 | | | |
| [ ] | [ ] | La Madre del Cárcamo (`lombrices.tscn`) | hito de la noche 10 | | | |
| [ ] | [ ] | La Mojiganga (`catrina.tscn`) | hito de la noche 15 | | | |
| [ ] | [ ] | El pterodáctilo | de día y de noche, claro del centro-poniente | | | |
| [ ] | [ ] | El Simi bailador | de noche, planicie del sureste | | | |

### Al final de cada noche (una fila por noche)

| Noche | $ al empezar | $ al acabar | Gastado en curación | Gastado en taller | Tazos (puntos) | Tier de arma / armadura / botas | Veces desmayado | Cómo se sintió |
|---|---|---|---|---|---|---|---|---|
| 1 | | | | | | | | |

Esta tabla es la más importante para el balance: dice cuánto entra, en qué se va y qué tan fuerte está el jugador cada noche.

---

## 3. El balance del progreso, paso a paso

### 3.1 Primero la meta, luego los números

Antes de mover un número, escribir cómo **se debe sentir** el juego en cada etapa. Propuesta para afinar con Alan (sale de `mejoras.md` §5 y de los hitos de `especificaciones.md` §1.2):

| Etapa | Noches | Qué tiene el jugador | Cómo se debe sentir |
|---|---|---|---|
| **Aprendiz** | 1-3 | machete, tier I, 0-3 puntos de tazo | Cada zombi suelto es un peligro; una turba te obliga a huir. Te curas seguido. |
| **Sobreviviente** | 4-7 | tier II, Tajo cargado (noche 3) | Aguantas una turba si no te rodean. El tinaco en `medio` se gana. |
| **Veterano** | 8-14 | tier III, Giro (noche 7), la mitad del árbol | Limpias turbas; el peligro son los jefes, los cazadores y el Panzón. |
| **Leyenda** | 15+ | tier IV, trofeos, casi todo el árbol | Te sientes fuerte, pero las noches siguen creciendo ~15 % y los jefes regresan más duros. |

Si el equipo está de acuerdo con esta tabla, todo lo demás se decide contra ella.

### 3.2 Dos números para medir el poder

Para no perderse entre tantas mejoras, todo se traduce a dos números:

1. **Golpes para tumbar un zombi normal** (hoy tiene 30 de vida).
2. **Golpes que aguantas antes de desmayarte** (hoy pega 12; en el tinaco, 6).

Cada mejora debe mover uno de los dos. Si no los mueve, el jugador no la siente.

**Ojo con los escalones.** El daño se cuenta en golpes enteros: con 30 de vida, pegar 12 o 14 da lo mismo (3 golpes), y pegar 15 ya son 2. Con los números de `items.md` §4.2 y `Habilidades.gd`:

| Arma | Daño | Con Fuerza 1 / 2 / 3 (+10 % cada uno) | Golpes por zombi normal |
|---|---|---|---|
| Machete de hoy | 12 | 13 / 14 / 16 | 3, 3, 3, **2** |
| I Machete oxidado | 10 | 11 / 12 / 13 | 3 siempre |
| II Machete reforzado | 16 | 18 / 19 / 21 | 2 siempre |
| III Machete de cañero | 22 | 24 / 26 / 29 | 2 siempre |
| IV Machetón del 84 | 32 | — | **1** |

O sea: **la Fuerza casi nunca se nota contra los normales, y el tier III no le gana al II** (los dos tumban en 2). Hay que decidir una de estas, o mezclarlas:

- **a)** Que los zombis crezcan en vida por noche o por zona (`mejoras.md` §5.2 propone +10 % por noche como mucho), para que los escalones vayan cayendo con el tiempo.
- **b)** Que el daño de cada tier caiga justo en un escalón (por ejemplo I 10 → 3 golpes, II 15 → 2, III 30 → 1 con Fuerza 3).
- **c)** Que el tier III y la Fuerza se noten contra otra cosa: el gordo, los cazadores, los jefes. Entonces los normales se quedan en 2 golpes a propósito, y el balance se mide contra los zombis duros.

**Aguante hoy**, contra un zombi que pega 12:

| Momento | Vida | Daño que recibes | Golpes que aguantas |
|---|---|---|---|
| Al empezar | 60 (de 100) | 12 | 5 |
| Curado, sin nada | 100 | 12 | 8 |
| Tier IV + Aguante 3 + Piel dura 2 (de noche) | 210 | 6.3 | **33** |

Al máximo se aguanta ~6 veces más que al empezar. Puede estar bien (es la fantasía de "Leyenda"), pero entonces las noches tardías tienen que crecer en cantidad o en daño para que el jugador fuerte siga en peligro.

### 3.3 Una hoja que lo cuente noche por noche

Con la tabla de §3.1 y los datos del playtest, se arma una hoja con **una fila por noche** (1 a 20):

- **Lo que entra:** pesos (zombis + misiones), materiales (75 % por zombi; 90/9/1 suelto/bueno/fino) y puntos de tazo.
- **Lo que se gasta:** curación y taller.
- **Lo que resulta:** qué tier alcanzas, qué habilidades, y los dos números de §3.2.
- **Lo que viene:** cuántos zombis salen (+15 % por noche), de qué tipo, y qué jefe.

Al llenarla se ven solos los huecos: una noche donde el jugador no puede comprar nada, un tier que llega muy pronto, un jefe que sale cuando todavía tumbas en 3 golpes.

- **Ya hay un dato para revisar:** `items.md` calcula ~800 zombis para hacer todo el equipo. Con ~30 zombis por noche en el mapa, eso son ~25 noches solo de botín. Hay que ver si eso es lo que se quiere.

### 3.4 Cómo se mueve un número

1. Escoger **una** cosa que no cumple su meta (del playtest o de la hoja).
2. Cambiar **un solo** número, de preferencia para cruzar un escalón (§3.2), no un 5 % que nadie siente.
3. Jugar esa parte otra vez y anotar el antes y el después en `pruebas-balance.md`.

### 3.5 Lo que hay que decidir con Alan (en este orden)

1. ¿Están bien las cuatro etapas de §3.1?
2. ¿Los zombis normales suben de vida con las noches, o el reto crece solo en cantidad y tipo? (a, b o c de §3.2)
3. ¿Cuánto debe durar llegar al tier IV, en noches?
4. ¿Qué gasta el dinero cuando ya tienes todo? (El juego no se acaba: `mejoras.md` §7.)

---

## 4. Herramientas que ayudarían (Claude las puede hacer)

- ✅ **Bitácora automática** (2026-12-02, `scripts/Bitacora.gd`). Se juega con `godot --path . -- --bitacora` (Jugar o Continuar, y al mapa como siempre); sin el `--bitacora` el juego no cambia. Cada vez que se abre crea `user://bitacora/<fecha_hora>/` (en Linux, `~/.local/share/godot/app_userdata/Guadalajaja/bitacora/`) con:
  - `eventos.log`: línea por línea, con la hora real y la del juego: misión aceptada, activa, cada paso (texto, tipo, lugar), terminada o fallida y su resumen; pesos, golpes, curaciones, desmayos, noches, escenas, tirones de más de 50 ms y los errores y avisos del motor.
  - `misiones.csv` y `noches.csv`: una fila por misión terminada y por noche, con duración, pesos ganados y gastados, vida perdida, golpes, curaciones, desmayos, zombis tumbados y FPS (promedio, peor 1 %, tirones).
  - `rendimiento.csv`: una fila por segundo (FPS, cuadro, proceso, física, llamadas, memoria, zombis, posición, misión y paso).
  - **F12** marca el momento ("aquí pasó algo") y guarda una captura en `capturas/`.

  Cómo se trabaja: JJ juega una misión, me dice qué le pareció (y en qué momento presionó F12), y yo leo la carpeta más reciente para encontrar qué pasó y corregirlo.
- **La hoja de §3.3** ya armada con las fórmulas, para cambiar un número y ver cómo se mueve toda la curva.
- **Modo playtest del mapa** (`-- --playtest`, solo para probar): en `map_test`, un panel para poner la cuenta de noches (y que salgan sus hitos), dar por hechas las misiones llave (`guardia_reja`, la cucarrata, la mafia hasta N), dar el equipo esperado de una etapa (§3.1) y llevarte junto a un dador. Así se prueba la noche 10 o la mafia 8 en el mapa real sin jugar todo lo anterior.

---

## Registro de sesiones

| Fecha | Bloque | Qué se hizo | Qué salió |
|---|---|---|---|
| 2026-12-02 | — | Plan escrito | — |
| 2026-12-02 | — | Bitácora automática (`-- --bitacora`) | Probada con una misión simulada en `map_test` |
| 2026-12-02 | 1 | `encargo` jugada en `map_test` | Funciona. JJ decide: el inicio del juego y las misiones sin combate del Bloque 1 pasan a Santa Mugre como tutorial (conocer las tiendas, juntar dinero, entender el juego); las tablas ya no se usan; el inventario inicial se redefine con el inventario nuevo (menú café). Pendiente de plantear antes de jugar el resto del bloque |
