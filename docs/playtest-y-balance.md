# Playtest de misiones y balance del progreso — plan

Plan de JJ (2026-12-02): jugar todas las misiones una por una para darles el visto bueno, y con lo que salga de ahí hacer una primera pasada al balance del progreso (cuánto debe dar cada mejora). Se trabaja por bloques, como `plan-noche.md`: se tacha lo terminado y se anota en el registro de abajo.

La idea para que no abrume: **primero que todo funcione, luego que se sienta bien, y al final los números**. No se balancea nada mientras haya misiones rotas, y no se balancea "a ojo": cada número se decide contra una meta escrita (§3).

## Dónde vamos (al abrir sesión, leer esto primero)

**Nuevo arranque (JJ, 2026-12-05; `docs/diseno-progresion.md` §3, comprobación `sueno`):**
- [x] Partida nueva: texto sobre el parque y luego el **sueño**, la defensa del tinaco en fácil con pistola y machete. No hay especiales ni mochila, la Q no se acaba y hay pistas de controles (`PistasSueno`).
- [x] Ganes o pierdas, se corta: "Todo fue un sueño", el texto de la fortaleza sobre Santa Mugre, y despiertas en tu cama sin nada de lo prestado.
- [x] (ronda 2) El Birrias: misión nueva antes de la reja; el perro se echa junto al tinaco de la Virgen. El padre Chuy está en la reja y luego regresa al atrio. Continuar a medio sueño te regresa al sueño. Si otra ranura ya despertó, "Esc dos veces" salta el sueño.
- [x] Día 1 sin latas ni costales. El machete solo se compra, la resortera se vende en la ferretería ($40) y el padre Chuy se presenta junto al tinaco de la Virgen. Al aceptar la reja, el guardia te presta su pistola.
- [ ] Ver en ventana:
  - las tomas de cámara de los dos textos (pueden atravesar casas);
  - que las pistas del sueño salgan a tiempo;
  - el padre Chuy con `hombre_29` (JJ lo escogió; es el mismo modelo del profe de la cancha);
  - pendiente de economía: las balas como objeto (hoy la pistola llega sola al acabar el tutorial; el guardia te la "presta" solo de palabra).

**Pausa del playtest (2026-12-03):** después de `encargo`, JJ decidió que el inicio del juego y las misiones sin combate pasan a Santa Mugre como tutorial del Día 1 (§3.6, "El primer día"). Mientras se construye eso, el playtest misión por misión espera: al abrir sesión, Claude dice **"Hoy toca: <primer pendiente de esta lista>"** en vez de "Sigue: <misión>".

Hecho el 2026-12-03 (en `testing-juanjo`; ver el registro de abajo):
- [x] Tres partidas (`scripts/Ranuras.gd`, `user://slots/<n>/`): Jugar las lista; vacía = nueva, con partida = sigue; Supr dos veces borra.
- [x] Partida nueva: creador de personaje y **despiertas en tu casa de Santa Mugre** (`CasaPropia.despertar`), mochila vacía, $120, 60 de vida.
- [x] Guardado: la colonia, el tiempo jugado, "en casa" (sin guardar la casa de 500 m arriba) y autoguardado cada 3 min.
- [x] La vida ya no se llena al cargar una escena (`Player.aplicar_personaje(false)` en su `_ready`; código de JJ).
- [x] Los cinco buffs de la farmacia (`Bonos.tomar_buff`); la farmacia solo vende buffs; botiquín fuera; machete a $60.
- [x] `encargo` rehecho: Vaporub de la farmacia, regala un Suero oral.

- [x] (2026-12-04) Al empezar te guía a la primera misión: sin misión activa en Santa Mugre, la flecha y el minimapa van al dador de la primera del tutorial que falte (`MisionesMundo.TUTORIAL`), y abajo dice "Te buscan: …". Comprobación `tutorial`.
- [x] (2026-12-04) `entrada_dia` quitada de `Misiones.ARCHIVOS`; las entregas a casas (`garrafones`, `medicina_noche`) no se ofrecen en Santa Mugre hasta abrir la reja (no marcaban nada adentro: JJ no supo a dónde ir).

- [x] (2026-12-04) Las casas PSM con reja de Santa Mugre tienen caja de choque hasta la banqueta (se atravesaban la reja y la barda lateral). Santa Mugre reexportada.

**Diseño nuevo de progresión y misiones (2026-12-04): `docs/diseno-progresion.md`; su §9 completo (pasos 1-8, cómo quedó en §9.1), y la comprobación `dia1` juega todo el tutorial headless.** Reemplaza los puntos 3 y 4 de abajo (tutorial y guardia) cuando JJ lo apruebe; sus preguntas abiertas están en su §8.

Pendientes que vio JJ en ventana (2026-12-04), para otra sesión:
- [ ] **La animación de cargar cosas se ve mal** (garrafones, el perro).
- [x] (2026-12-04) La guía al dador ya no se confunde: parpadea su letra en rojo (no el rombo) y el aviso dice "<quien> te busca."
- [ ] Resbaladilla y juegos junto a la zona del perro tapan el paso al claro de atrás; JJ: pueden quedarse.

Lo que vio JJ en ventana el 2026-12-05 (arreglado, falta verlo):
- [x] Te atorabas con un Jarritos de dos: ahora el texto lleva la cuenta "(1/2)", dice a qué tienda va la flecha, el dador dice "Te falta: …" y la Q no se come lo que piden tus misiones (`Misiones.reservado`).
- [x] Las cosas de misión (latas, pelota, costales, chatarra, costal de chiles) llevan el haz de luz de los Takis especiales y ya no la flecha de entrar a un lugar; la pelota es más grande y naranja.
- [x] La pista "2 para sacar la resortera" no se quitaba con el teclado ni salía si otra pista esperaba: ahora las del paso van primero y se quita al tener la resortera en la mano.
- [x] Mochila: WASD como flechas en todas las pestañas y ratón (cursor visible; clic escoge, otro clic abre los botones, clic derecho regresa). Las flechas sí funcionaban headless con 2+ objetos: con uno solo no hay a dónde moverse.
- [x] Los dadores del tutorial son civiles del pack con el Idle de Quaternius (el cholo del tianguis tenía los pies enterrados y la vecina temblaba con los modelos PSX viejos). El perro temblaba porque su pose "Sitting" de 1 ms estaba en bucle (`Gente.POSE_FIJA`).
- [x] Sin jadeo al correr (solo con poca vida); la lista muestra solo la misión actual ("Tu primer día 3/9").
- [x] En el tianguis la cámara baja y se acerca como en la favela (cada tramo es un interior de `Colonia._camara_interior`).

Cargado y lo demás (JJ, 2026-12-05; comprobación `carga`):
- [x] Con carga los brazos la sostienen siempre (parado, corriendo, en el aire) y las piernas siguen con lo suyo; corriendo ya no se desliza.
- [x] Espacio (lejos de alguien) o el clic la sueltan; no hay brinco, armas, comer ni rodar con carga.
- [x] Lo soltado lleva haz y punto en el minimapa, sigue donde lo dejaste al cambiar de escena, y a los 90 s (`CARGA_PIERDE`) la misión se reinicia.
- [x] La ruta del minimapa no salía en Santa Mugre: `MapaColonia` se salía antes de pasarle las banquetas.
- [x] Los "monos blancos" eran el ninja de `npc.tscn` sin modelo ni tinte: ahora sale un civil al azar. Sin los que platicaban afuera de las tiendas (`Gente.MAX_PLATICAN` 0).
- [ ] Ver en ventana: la pose de los brazos con cada carga (la cosa va fija frente al pecho, `Player.CARGA_LUGAR`), entrar a una tienda y salir por la reja cargando.

Para ver en ventana lo que la prueba headless no ve (2026-12-04):
- [ ] La resortera en la mano (medidas de `Player.ARMAS_FUEGO["resortera"]` a ojo), su sonido (usa `lanzar`) y si se le atina a las latas.
- [ ] Que el machete le pegue a los costales jugando (la prueba llama `recibir_golpe` directo).
- [ ] Dónde caen latas, costales y chatarra (piso libre a la vista del dador); la ruta del minimapa (y medir con `tools/medir_mapa.tscn`); la lista a la izquierda y las pistas arriba no tapan nada.
- [ ] Textos de los dadores nuevos (profe, guardia, La Chava) y si la explicación de tiliches y mejoras se entiende.
- [ ] **Grind o minijuego para conseguir dinero si te quedas en ceros** (hoy: perro y garrafones recurrentes, lo que sueltan los zombis de noche, las maquinitas y el fiado de lo de misiones).
- [ ] Los monos blancos sin skin que vio JJ: apretar F12 cuando salgan.

Pendiente, en este orden:
1. [ ] **JJ prueba en ventana**: Jugar → partida vacía → creador → despiertas en tu casa (con `-- --bitacora`). Que no se pierda la partida vieja (se muda sola al slot 1).
2. [x] (2026-12-04) **La resortera** (arma a distancia tier 1): objeto + entrada en `Pistola.ARMAS`, cargador corto, recarga sin fin, silenciosa, débil. Modelo en `models/armas/resortera/`.
3. [x] (2026-12-04, ver `docs/diseno-progresion.md` §9.1; la pelota no da el tubo) **Misiones del tutorial en Santa Mugre** (§3.6): tortillas (comida y curarse con Q), chiles, encargo (buffs), cangurera (Equipo; pasarla a de una vez y con lugar en Santa Mugre), pelota (da el **tubo**), **tiro al blanco** nueva (da la resortera, latas con los niños de la cancha), **el guardia de la reja te pide comprar el machete** en la ferretería, agua para la fila opcional (lore de la Virgen). Practicar el melee (costales o zombi amarrado del profe: sin decidir). Sacar del inicio de `map_test` las que se mueven.
4. [x] (2026-12-04: cierra la cadena y aceptarla hace de noche; no hay "ya es tarde" porque el tiempo no pasa) **La guardia de la reja al anochecer del Día 1**, pidiendo el tutorial completo (hoy `requiere` admite una sola misión: permitir varias o encadenarlas). Si anochece sin acabar: flecha y minimapa a la casa, "Ya es tarde, ve a dormir".
5. [ ] **Cama: dormir hasta la mañana o hasta la noche**; la noche dormida no cuenta para el contador ni los hitos.
6. [ ] **Morir: despiertas en tu dormitorio**; lo equipable (armas, amuletos) se queda contigo; **lo consumible y el dinero quedan en la bolsa** (JJ, 2026-12-03), la que cuida el zombi líder (`GuardiaBolsa`). Hoy el dinero no se va a la bolsa: hay que agregarlo.
7. [ ] **Viaje rápido a casa** fuera de combate (definir "en combate" y cuánto tiempo de juego pasa: pregunta abierta a JJ).
8. [ ] "Guardar y salir" en el menú de pausa café (JJ decide dónde va).
9. [ ] Pagos: recurrentes de día ~$90–120 netos (solo `garrafones` y `perro`), de noche ~$120–180 (§3.6; JJ no ha confirmado los rangos). `garrafones` de sigilo con los cuicos; `perro` pendiente de diseño de JJ; `defender_tinaco` a la lista de noche.
10. [ ] Pendientes chicos: modelos 3D de los buffs (hoy pastillas); quitar `agua` de `Cartera` (el agua ya no es moneda; la capilla aún la da); las armas de fuego siguen igual (recarga sin fin, no hay munición).

Luego se retoma el playtest con "Cómo se usa".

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
- **Una copia de la partida al empezar cada bloque.** La partida vive en `user://slots/<n>/partida.cfg` (una carpeta por cada una de las tres partidas) (la carpeta se abre desde el lanzador **Pruebas**). Copiarla como `partida_bloque2.cfg`, etc., para poder volver a probar un bloque sin rejugar todo lo anterior.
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

### 3.6 Misiones recurrentes y de una vez (borrador, 2026-12-02)

Decisiones de JJ (2026-12-02): de día te equipas, haces misiones y consigues cosas para la noche; la cama deja **dormir hasta la mañana o hasta la noche** (control del tiempo, no castigo); la noche dormida no cuenta para el contador ni los hitos; pelear es lo único que avanza. Así, **las recurrentes de día tienen que poder sacar del hoyo** a un jugador quebrado, y las de noche son el negocio.

Hoy: `una_vez = false` quiere decir que se ofrece **una vez por día** (`Misiones.amanecer` borra `_hechas`).

**Lo que cuesta una noche** (precios de `resources/productos/`): la curación más barata por punto es Jarritos ($20 por 25) o mazapán ($8 por 10), unos $0.8 por punto; tacos, tortillas, gansito y botiquín andan en $1.5–1.7. Una noche temprana en la que pierdes ~100 de vida y lanzas 2 bolsas de sal cuesta **~$130–180**. Los zombis dejan ~$60 por noche. **Una noche sin misiones deja ~$100 de pérdida**: eso es lo que el día tiene que cubrir, más lo que se ahorra para mejoras ($150–250).

**Buffs:** hoy no hay ninguno que se compre (las estampitas se quitaron del taller el 2026-11-25 y no quedó ningún `.tres` con `estampita`). El bolsillo "buff" está vacío; hay que definir 2–3 con su precio.

#### De día, recurrentes

| Misión | Paga | Gasta | Neto | Nota |
|---|---|---|---|---|
| `encargo` (farmacia) | $100 + premio | 2 galones $70 | ~$30 | Premio: 2 tablas (ya no se usan) y Takis |
| `garrafones` (4 casas) | $90 + premio | — | $90 | Afuera |
| `perro` | $60 | — | $60 | |
| `cangurera` | $0 + cangurera | 2 Jarritos $40 | −$40 | **Da una cangurera cada día: debería ser de una vez** |
| `pelota` | $50 | — | $50 | Santa Mugre |
| `tortillas` | $70 | 2 kg $44 | ~$26 | Santa Mugre |
| `agua_fila` | $60 | galón $35 | ~$25 | Santa Mugre |
| `chiles` | $45 | — | $45 | Santa Mugre |
| `entrada_dia` | $40 | — | $40 | Cualquier hora |
| `defender_tinaco` | $150 + galón | — | $150 | Cualquier hora; pelea |

#### Lo que decidió JJ de las de día (2026-12-02)

| # | Misión | Queda como | Qué cambia |
|---|---|---|---|
| 1 | `encargo` | Tutorial, de una vez | Pasa a Santa Mugre. Hecho el 2026-12-03: pide un Vaporub de la farmacia y regala un Suero oral (enseña los buffs y la X); sin tablas |
| 2 | `garrafones` | **Recurrente** | Afuera y **de sigilo**: repartir evitando a los cuicos; si uno te ve, toca pelear con él (los `Cuico` ya persiguen, disparan y se pueden tumbar) |
| 3 | `perro` | **Recurrente** (pendiente de diseño) | JJ la va a diseñar para que sea dinámica y no grind |
| 4 | `cangurera` | Tutorial, de una vez | Enseña Equipo y bolsillos |
| 5 | `pelota` | Inicial, de una vez (tutorial opcional) | En la azotea, junto a la pelota, un **arma tier 1** para la primera noche |
| 6 | `tortillas` | Tutorial, de una vez | Da el dinero para la primera ronda de consumibles |
| 7 | `agua_fila` | Opcional, de una vez | Para que veas a la Virgen del Tinaco: el abuelo explica algo de ella (lore) |
| 8 | `chiles` | Tutorial, de una vez | Para juntar dinero |
| 9 | `entrada_dia` | **Se quita** | Era una prueba de ENTRAR_A |
| 10 | `defender_tinaco` | Recurrente, **de noche** | Se mueve a la lista de noche |

De día solo se repiten `garrafones` y `perro`; las demás no tienen caso repetirlas. Con dos recurrentes de día, cada una tiene que dejar más (~$90–120) para cubrir el kit de la noche.

#### El primer día (JJ, 2026-12-03)

- Despiertas en tu casa de Santa Mugre con algo de dinero y el inventario vacío, y de día haces las misiones del tutorial.
- Al oscurecer toca **defender la reja** (`guardia_reja`). Es el candado para que te dejen salir de la colonia.
- Si anochece antes de acabar el tutorial, el mapa (flecha y minimapa) te manda **a dormir**, y la reja queda para la noche siguiente.
- En esas misiones de día consigues **al menos un arma melee de tier 1 y un arma a distancia de tier 1**, y se te **enseña a usar cada una** antes de la reja.
- **A distancia, tier 1: la resortera** (JJ, 2026-12-03). En el juego no hay munición que comprar: las armas a distancia tienen cargador y se recargan sin fin (al vaciarlo sigue la animación de recarga); la resortera igual, silenciosa y débil. Hay modelo en `models/armas/resortera/`; hay que hacer el objeto y agregarla a la tabla de `Pistola.ARMAS`.
- **Misión nueva: tiro al blanco** (JJ, 2026-12-03): da la resortera y enseña a usarla.
- **El guardia de la reja te pide comprar el machete en la ferretería** "para poder pelear" (JJ, 2026-12-03): una misión del tutorial, antes de la guardia de la reja. El tubo sale de la azotea de la pelota.
- El agua ya no es moneda (JJ): el machete y el vaporub todavía tienen `moneda = 1` (agua) en sus `.tres` y `Cartera` aún guarda `agua`; hay que pasarlos a pesos.
- **La farmacia vende buffs; las curaciones son de las tiendas de comida** (JJ, 2026-12-03). Hecho el 2026-12-03: la farmacia vende solo los cinco buffs; el galón es de la purificadora y el botiquín se quitó. El encargo de la farmacia del tutorial enseña los buffs; curarse con Q se enseña con una tienda de comida.
- **Los buffs de la farmacia** (JJ, 2026-12-03). Van en el bolsillo "buff". Nombres, números, duración y precios son propuesta de Claude y JJ todavía no los aprueba; los ganchos ya existen en el código:

  | Buff | Qué hace (JJ) | Propuesta | Dónde se engancha |
  |---|---|---|---|
  | Suero oral | Restaura el aguante | Llena la barra de aguante al instante | `EstaminaEspecial` (como `recarga_segundo_aire`) |
  | Cafiaspirina | Recarga más rápido | Recarga −30 % | `Pistola.ARMAS[...]["recarga"]` |
  | Bebida energética | Ataca un poco más rápido | Machetazos +10 % de velocidad | El combo de `player.gd` (código de JJ) |
  | Vaporub | Menos daño | −15 % de daño recibido | `Bonos.recibido` (como la estampita de defensa) |
  | Gotas para los ojos | Ayuda a apuntar | Ayuda de mira de 2.5° a 5° | `Pistola.AYUDA` |

  **Duran un minuto** (JJ): son consumibles para los ratos difíciles, no para toda la noche; el suero es instantáneo. **Se pueden juntar varios** (JJ). Hechos el 2026-12-03 (`Bonos.tomar_buff`); **pendiente: su modelo 3D**, por ahora todos usan las pastillas (`models/objetos/tachas`) menos el vaporub. Propuesta: $20–40 cada uno.
- **Se quita el botiquín** y el machete cuesta **$60** por ahora (JJ, 2026-12-03).
- El día dura 12 minutos reales (`Ciclo.dia_duracion` 720 s); los diálogos pausan el juego, pero las tiendas y el camino no.

#### De noche, recurrentes

| Misión | Paga | Nota |
|---|---|---|
| `medicina_noche` | $80 | De noche, se cobra de día |
| `escolta_noche` (Don Chuy) | $90 | |
| `reparto_noche` (agua de noche) | $30 | Muy poco para el riesgo |
| `antena_noche` | $120 | |
| `caceria_noche` | $150 | |
| `camioneta_noche` / `camioneta_gabriel` | $40 | Poco; revisar si además dan agua |
| `al_medico` / `al_medico_gotera` | $100 | |

#### De una sola vez

| Misión | Paga | Cuándo | Nota |
|---|---|---|---|
| `guardia_reja` | $120 | Noche | Enseña; abre la cucarrata y el filtro |
| `antena_sofia` | $120 | Día y noche | |
| `decreto_47` | $150 | Noche | |
| `filtro_capilla` | $80 | Día | |
| `cucarrata` | $300 | Noche | Jefe; abre la mafia |
| `mafia_1`…`mafia_8` | $60→$150 | Cualquiera | Cadena, $800 en total |

#### Propuesta para fijar los pagos

1. **Recurrente de día: ~$70–90 netos** (descontando lo que compras para cumplirla). Con dos al día cubres el kit de una noche (~$150), y con tres ahorras. Hoy varias dejan $25–30 netos: o suben a ~$100–110, o se les quita la compra.
2. **Recurrente de noche: ~$120–180**, el doble que las de día, porque arriesgas el kit. Con una misión de noche y los zombis, la noche sale ganando ~$50–100. `reparto_noche` y las camionetas ($30–40) se quedan muy cortas.
3. **De una vez: pagan más (~$150–300) y dan algo que se equipa** (arma, amuleto, cangurera) o abren algo. El tutorial en Santa Mugre va aquí: la primera vez que haces tortillas, agua o chiles es de una vez y paga bien; después, la versión recurrente paga lo normal.
4. **La regla de comprobación:** quebrado, sin consumibles y con solo tu arma, ¿un día de misiones te deja listo para una noche? Si sí, nadie se queda atorado.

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
| 2026-12-03 | 1 | Diseño del Día 1 y primeras piezas | JJ decide: tutorial en Santa Mugre que acaba en la guardia de la reja; recurrentes de día solo garrafones (sigilo) y perro; farmacia = buffs (5, duran 1 min, se juntan), comida = curaciones; resortera tier 1, tubo en la pelota, machete lo pide el guardia; tres partidas; despertar en casa. Hecho: slots, partida nueva en casa, guardado, vida al cargar, buffs, encargo nuevo (171/171 comprobaciones). Sigue la lista de "Dónde vamos" |
