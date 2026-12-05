# Progresión y misiones: diseño (borrador, 2026-12-04)

Propuesta de Claude a partir de lo que pidió JJ el 2026-12-04, después de jugar el inicio en ventana: un tutorial con checklist, textos de controles que se quitan al hacerlos, el día detenido hasta aceptar la reja y un sistema de misiones que no se contradiga. Lo que JJ decidió está marcado con ✔ (todo el 2026-12-04; la lista, en §8). **El modelo (JJ): Santa Mugre es la Meseta de Zelda; afuera, el juego es un GTA.** El orden de programación está en §9.

## 1. Qué falla hoy (lo que vio JJ)

- **El "!" miente.** La regla de "¿se ofrece esta misión?" vive en cuatro lugares que no se ponen de acuerdo: `Misiones.disponible` (el "!"), `MisionesMundo._hablar` (lo que dice el dador: mafia, jefe, reja, hora), `_espera_la_reja` y la guía. El tinaco tenía "!" aunque el diseño lo manda a la noche; los garrafones tenían "!" y luego decían que no.
- **Varias aceptadas, solo una avanza.** La pelota se aceptó con el tinaco activo: quedó en el diario y la pelota no apareció (solo existe mientras su misión es la activa).
- **Todo compite con el tutorial.** Entrada, perro, tinaco: cualquier dador con "!" cerca te jala, y el mapa te llevó a un lugar donde había dos.
- **La guía se confunde con una misión.** El rombo rojo de "ve con este dador" es igual al de "ve a este lugar de tu misión".
- **Nadie te enseña los controles** ni te dice qué te falta del día 1.

## 2. De qué juegos tomamos ideas

| Juego | Qué tiene parecido | Qué tomamos |
|---|---|---|
| **Zelda: Breath of the Wild** (la Meseta de los Albores) | Empiezas en una zona cerrada y no puedes salir hasta conseguir el paravela. Ahí aprendes todo lo básico sin que nadie te encierre en un pasillo | **Santa Mugre es la Meseta**: amurallada, y la reja es el paravela. Sales cuando ya sabes pelear |
| **Dying Light** | De día te preparas y haces encargos desde un refugio (la Torre); de noche todo es peligro. Las misiones del inicio enseñan una cosa cada una y la primera noche es un evento | Día = prepararte, noche = pelear. **La primera noche es la guardia de la reja**, no una noche cualquiera |
| **7 Days to Die** ("Supervivencia básica") | Una cadena de misiones cortas, cada una con su checklist (junta esto, fabrica aquello), que termina mandándote con el comerciante y ahí se abre el juego | **El checklist del Día 1** y una misión = un sistema que aprendes |
| **GTA (San Andreas, IV, V)** ✔ | Textos en pantalla "Presiona X para…" que se quitan en cuanto lo haces; las misiones principales son la letra de quien las da en el mapa, las secundarias un ícono; el GPS dibuja la ruta en el radar | **El modelo del juego fuera de Santa Mugre**: las pistas de controles, la letra en el mapa (ya existe `MisionData.inicial`) y la ruta en el minimapa |
| **Red Dead Redemption 2** ✔ | Varias misiones abiertas; escoges en el mapa cuál sigues | **Varias aceptadas a la vez, y escoges la que sigues en el mapa o en el diario** |
| **World of Warcraft** (y casi todos los RPG) | "!" amarillo = misión nueva, "!" azul = se repite, "?" = vuelve a entregar | **El lenguaje de marcas** de §5 |
| **Stardew Valley** | El primer día el tiempo corre pero te da todo para aprender; las misiones siguientes llegan solas por el buzón | Al acabar una, **la siguiente te avisa** ("La marchanta te busca") en vez de que la busques |

## 3. Las fases del juego

```
 Fase 0: DÍA 1 (tutorial)            Fase 1: LA PRIMERA NOCHE        Fase 2: EL JUEGO LIBRE
 ─────────────────────────           ────────────────────────        ──────────────────────────
 Santa Mugre cerrada                 Aceptas la guardia de la        Ciclo normal día/noche
 El día no se acaba                  reja → cae la noche             Historia + encargos + jefes
 Solo misiones del tutorial          Defiendes la reja (DEFENDER)    La reja ya abre: sales
 Checklist "Tu primer día"           Ganas → amanece, reja abierta   Checklist "Lo que sigue"
 Pistas de controles                 Pierdes → reintento esa noche
```

### Fase −1: el sueño (✔ JJ, 2026-12-05)

Lo que engancha es el combate, así que la partida nueva no empieza navegando la fortaleza:

1. **Texto sobre el parque** (`Cinematica`, `DefensaTinaco.GUION_SUENO`, lore §1 "El arranque"). Se salta con Esc.
2. **El sueño**: la defensa del tinaco (`DefensaTinaco.sueno`, lo prende `Inicio`):
   - una noche normal (210 s) en fácil;
   - solo pistola y machete, sin especiales del machete y sin mochila;
   - la Q cura sin límite (`Inventory.curas_infinitas`).
   - **Pistas** (`PistasSueno`), una a la vez: moverte; disparar, apuntar y recargar; "1 saca el machete" cuando se te acerca uno; el combo y el bloqueo; rodar cuando te pegan; "2 regresa a la pistola" cuando ya no hay nadie cerca; la Q; cuidar el tinaco.
3. **Ganes o pierdas, se corta** (`DefensaTinaco._despertar` / `terminar_sueno`):
   - no hay pantalla de fin ni paga, y se limpia todo lo prestado;
   - las pistas de mover y curarse del Día 1 ya cuentan como hechas.
4. **Texto de la fortaleza** sobre Santa Mugre (`Colonia.GUION_FORTALEZA`, "Todo fue un sueño"), y despiertas en tu cama (Fase 0).

### Fase 0: el Día 1 (tutorial)

- **Despiertas en tu casa** (ya hecho), con $120 y 60 de vida.
- **El tiempo no avanza en el tutorial** ✔ (JJ, 2026-12-04): el reloj se queda en la mañana en que despiertas. Se programa como `Ciclo.retener_noche`, que ya existe para la última noche: un `detener` que no deja correr `_tiempo`. La N (salto de prueba) sigue funcionando para JJ. La cama dice "Todavía no tienes sueño".
- **Solo se ofrece la siguiente misión del tutorial** ✔ (cadena en orden, JJ 2026-12-04). Los demás dadores no tienen "!" y, si les hablas, contestan algo del día ("Ahorita no, mijo. ¿Ya fuiste con la marchanta?").
- **Sin peligro:** no hay zombis de día dentro de la colonia; nadie te puede matar.
- **Termina al aceptar la guardia de la reja** con el padre Chuy: "Hoy en la noche cuidas la reja". Fundido: "Al caer la noche…", y empieza la Fase 1.

### Fase 1: la primera noche

- La guardia de la reja como hoy (DEFENDER), con el machete y la resortera que te dio el tutorial.
- **Si te desmayas**, despiertas en tu casa y la guardia se repite esa misma noche, con menos zombis por oleada (el evento de la reja ya lo hace así: `EVENTO_MENOS`).
- **Ganas:** amanece, la reja queda abierta y empieza el contador de noches (`Noches`). La noche 1 de verdad es la siguiente.

### Fase 2: el juego libre

Tres tipos de misión, cada una con su marca (§5):

| Tipo | Qué es | Cuándo se ofrece | Ejemplos de hoy |
|---|---|---|---|
| **Historia** | Cadenas, una detrás de otra; avanzan el mundo | Cuando acabas la anterior de su cadena (`requiere`) | guardia_reja → cucarrata → mafia 1…8; antena de Sofía → Decreto 47; filtro de la capilla |
| **Encargo** | Se repite cada día (o cada noche); para juntar dinero | A su hora: de día o de noche | De día: garrafones (afuera, sigilo), perro. De noche: medicina, escolta, reparto, antena, cacería, camioneta, **defender el tinaco** |
| **Jefe** | Peleas grandes | Por hito de noches (`Noches`, ya existe) | Ptero, Simi, la Mojiganga, la Madre del Cárcamo |

## 4. La regla única: ¿se ofrece esta misión?

Una sola función, `Misiones.se_ofrece(mision)`, de la que sale **todo**: el "!", lo que contesta el dador, la guía, el mapa y el minimapa. Si no se ofrece, no hay "!", sin excepciones. Se ofrece cuando se cumplen todas estas condiciones:

1. **Fase:** en el Día 1, solo la siguiente del tutorial.
2. **Requisito:** las que pide su `requiere` ya están hechas. Se vuelve lista, porque la reja va a pedir todo el tutorial.
3. **Hora de oferta:** `DIA`, `NOCHE` o `SIEMPRE`, propia de la misión, aparte de la hora de cada paso.
4. **Lugar:** si sale por la reja, que la reja ya esté abierta.
5. **No la traes ya** y **no la hiciste hoy** (los encargos) o **nunca** (historia y tutorial).
6. **No traes una que no se puede pausar** (escolta, camioneta, defender, la carga en las manos: §5.1).
7. Lo que ya existe: no tienes el premio (la cangurera), el jefe no está muerto, etc.

Cuando no se ofrece, `por_que_no(mision)` da la línea del dador: "Primero acaba lo que traes", "Ya va a oscurecer", "La reja sigue cerrada", "¿Y tú quién eres?"…

**Comprobación nueva (la que evita que esto regrese):** para cada misión del juego, en Santa Mugre y en el mapa grande, de día y de noche, antes y después del tutorial: **tiene "!" ⇔ hablarle te la ofrece.**

## 5. Las marcas (en el mundo, en el mapa y en el minimapa)

✔ (JJ): **las principales (tutorial e historia) son una letra en el mapa, como en GTA; las secundarias (encargos), un "!".**

| Marca | Dónde | Significa |
|---|---|---|
| **Letra** en círculo dorado (la inicial del dador: C de Chuy, V de la vecina) | Mapa y minimapa | Misión principal (tutorial o historia) para ti |
| **!** | Mapa y minimapa | Encargo (secundaria) |
| **!** amarillo sobre la cabeza | En el mundo | Esa persona tiene algo para ti (principal o encargo) |
| **?** amarillo sobre la cabeza | En el mundo | Ya cumpliste: ve a entregar con esta persona |
| ◆ rojo (ya existe) | Mapa y minimapa | A dónde ir para el paso de la misión que sigues |
| Nada | | No tiene nada para ti ahorita |

- **Sin misión activa**, la letra de la siguiente principal parpadea en el minimapa y la flecha te lleva. Reemplaza al rombo rojo de la guía de hoy ✔ (marca distinta y aviso, JJ 2026-12-04).
- **Al acabar una misión**, aviso en pantalla: "**La marchanta del mercado te busca**".
- **La ruta en el minimapa** ✔ (JJ: solo si es fácil y no gasta CPU; lo es): una línea por las banquetas desde ti hasta el ◆ (o hasta la letra que sigue). Se calcula con A* sobre la red de banquetas que ya usa `Gente` (`resources/mapa/<colonia>/banquetas.json`; en el mapa grande, `resources/map/banquetas_mapa.json`), **solo cuando cambia el destino o te alejas más de ~12 m de la línea** (revisado una vez por segundo), nunca cada cuadro. El último tramo, de la banqueta al punto, va en línea recta. El A* se arma una vez al cargar la escena (`AStar2D`, unos cientos de nodos).

## 5.1 Varias misiones a la vez (✔ JJ: como RDR, sin que se rompa)

Puedes aceptar varias. **Solo una es la que sigues** (`Misiones.activa`): la flecha, el ◆ y la ruta son de esa. Las reglas para que no se rompa:

1. **Al aceptar una nueva, pasa a ser la que sigues** (como en GTA y RDR). La anterior queda en pausa con su avance guardado (`Misiones._guardado`, ya existe).
2. **Cambiar cuál sigues:** en el diario (J, ya existe) o **en el mapa (M)**: con el cursor sobre el ◆ o la letra de otra misión aceptada, Enter la vuelve la que sigues.
3. **Lo de la misión aparece cuando la sigues y se guarda cuando la dejas:** la pelota, el perro, el costal. Cada misión lleva la cuenta de lo suyo: si ya recogiste la pelota, la traes aunque cambies a otra. Hoy la pelota solo existe si la misión ya era la activa al aceptarla: ese es el bug que vio JJ.
4. **Las que no se pueden pausar no dejan aceptar otra:** las que están en curso con alguien o algo en juego (escolta, camioneta, defender, la carga en las manos, la guardia de la reja). El dador dice "Primero acaba lo que traes". Las de comprar, recoger, entregar o visitar sí se pausan.
5. **Si una misión pausada tiene tiempo** (`segundos`), el reloj se detiene mientras no la sigues.
6. **Comprobación:** aceptar A, aceptar B, cambiar a A, terminar A, terminar B; con la pelota y el perro en medio, y guardar y cargar en cada paso.

## 6. El checklist

Un recuadro chico arriba a la izquierda, siempre visible fuera de los menús (como el de 7 Days to Die):

```
 TU PRIMER DÍA
 ✓ Tortillas para la vecina
 ▸ Chiles para el mercado       ← la que sigue
 ☐ Encargo de la farmacia
 ☐ La pelota en la azotea
 ☐ Tiro al blanco
 ☐ El machete
 ☐ La cangurera del tianguis
 ☐ El yonke de La Chava
 ☐ La guardia de la reja
 ─ Opcional: Agua para la fila
```

- Las de abajo se ven grises y **con su nombre** ✔ (JJ): sabes cuánto falta.
- Al terminar el tutorial se vuelve **"Lo que sigue"**, con dos o tres líneas: la siguiente de historia ("El chofer: algo anda volando de noche"), los encargos de hoy ("2 encargos de día") y el siguiente jefe ("La Mojiganga: noche 15").
- El diario (J) sigue siendo la lista completa.

## 7. Las misiones del tutorial y lo que enseña cada una

Cada misión enseña uno o dos sistemas. Los textos de controles (§7.1) salen en el momento en que los necesitas.

| # | Misión (dador) | Enseña | Premio (propuesta) |
|---|---|---|---|
| 0 | **Despiertas** (tu casa) | Moverte, la cámara, salir por la flecha amarilla | — |
| 1 | **Tortillas** (vecina del lavadero) | Hablar y aceptar, correr, seguir la flecha, entrar a una tienda y comprar. **Curarte con Q**: la vecina te regala un taco ("andas pálido, cómetelo") y tienes 60 de vida | $70 + taco |
| 2 | **Chiles** (marchanta del mercado) | Recoger algo del mundo y cargarlo (el costal); saltar | $45 |
| 3 | **Encargo** (la señora, Vaporub) | La farmacia y los buffs (usar con X). Su premio trae una **bolsa especial de Takis**: abrirla da un tazo, y los tazos suben tus habilidades (H) | $100 + Suero oral + bolsa de Takis |
| 4 | **Pelota** (profe de la cancha) | Subir por la escalera del callejón y moverte por las azoteas | $50 + **el tubo** (melee tier 1) |
| — | ~~Tiro al blanco~~ | Quitada (JJ, 2026-12-05): el sueño ya enseña a disparar; la resortera se vende en la ferretería ($40), para el sigilo | — |
| 6 | **El machete** (el guardia de la reja), **nueva** | ✔ (JJ, 2026-12-05) **Solo comprarlo** y enseñárselo: sin costales, porque el combate ya lo enseñó el sueño | $40 (el machete lo compras: $60) |
| 7 | **Cangurera** (el del tianguis) ✔ casi al final (JJ) | La mochila (Tab), Equipo y los bolsillos. **La cangurera guarda los tiliches**: sin ella no los juntas. Pasa a ser de una sola vez | Cangurera |
| 8 | **El yonke de La Chava**, **nueva** ✔ (JJ: que se expliquen bien los tiliches y las mejoras) | Ver abajo | Tu primera pieza (tier I) |
| 8b | **El Birrias** (la señora frente a la plaza), **nueva** ✔ (JJ, 2026-12-05) | El perro se echa siempre junto al tinaco de la Virgen (`marca:Perro_Virgen`): lo recoges y **ves la Virgen sin contexto**, con su ofrenda de veladoras y caléndulas. Es aparte del perro diario (`perro`, Firulais, sigue al azar) | $60 + un pedazo de mapa |
| 9 | **La guardia de la reja** (padre Chuy) | ✔ (JJ, 2026-12-05) Aquí **conoces al padre Chuy**, en la reja poniente (`marca:Chuy_Reja`; después vuelve al atrio). Se presenta: la gente es bien persinada y lo hizo jefe de la fortaleza; la mancha de humedad de la Virgen; los de afuera son "demonios". Al aceptarla, el guardia te presta su pistola y cae la noche (Fase 1) | $120, la reja abierta, la pistola |
| — | **Agua para la fila** (el abuelo, opcional) | La purificadora y la Virgen del Tinaco (lore) | $60 |

Orden ✔ (JJ, 2026-12-04): la cangurera casi al final, seguida del yonke. El Suero del encargo se usa con X desde el bolsillo de buff aunque todavía no hayas abierto Equipo; Equipo y los bolsillos se explican con la cangurera.

**El yonke de La Chava (nueva).** El yonke hoy solo está en `map_test`; hay que ponerlo dentro de Santa Mugre (un `giro: yonke` en el `.json` de la colonia). Tres pasos, cada uno con su pista:

1. **"Junta fierro viejo"**: tres montones de chatarra marcados en la colonia (las marcas `botin` de chatarra ya existen). Cada uno da 2-4 tiliches sueltos: sale el aviso "+2 Lata" y la pista **B: tus tiliches**. La Chava explica: "Todo lo que tiran los zombis sirve: fierro, trapo, hule y amuletos. Suelto, bueno o fino."
2. **"El cambalache"**: La Chava te cambia 3 sueltos por 1 bueno (la última pestaña del taller). Pista: "3 de un nivel = 1 del siguiente". Explica que lo bueno y lo fino salen de los zombis de noche, y más de los cazadores y los jefes.
3. **"Tu primera pieza"**: con lo juntado (4 + 2 sueltos y $30) haces una pieza tier I. Propuesta: **los tenis del tianguis o las coderas**, para llegar a la reja con algo puesto. La Chava enseña el camino de las **mejoras**: "Esta pieza, con material bueno, se vuelve la siguiente: el tubo se hace marro; el marro, bate con púas." Se ven las cinco líneas (filo, pesadas, armadura, botas, amuletos) y los cuatro tiers. Pista: "**Las mejoras**: cada pieza se hace de la anterior más tiliches del siguiente nivel."

**El dinero del Día 1:** empiezas con $120. Tortillas (−$44 +$70), chiles (+$45), encargo (−Vaporub +$100), pelota (+$50), machete (−$60), cangurera (−$40) y la pieza del yonke (−$30) te dejan más o menos con $210 para comprar consumibles antes de la reja. Se ajusta en el playtest.

### 7.1 Las pistas de controles

Un texto abajo al centro, con la tecla dibujada (teclado o control, según lo último que usaste, como el letrero de los NPC). **Se quita en cuanto lo haces** y no vuelve a salir nunca: se guarda en la partida. Sale una a la vez, en fila.

| Pista | Sale cuando | Se quita cuando |
|---|---|---|
| **WASD** para moverte | Despiertas | Caminas 2 m |
| **Mueve el ratón** para mirar | Después de la anterior | Giras la cámara 90° |
| Sal por la **flecha amarilla** | Después de la anterior | Sales de la casa |
| Mantén **Shift** para correr | Ya en la calle | Corres 3 s |
| **Espacio** para saltar | Después de correr (o junto al primer escalón o barda) | Saltas |
| **Espacio** para hablar | Estás cerca de alguien con "!" | Le hablas |
| **M**: el mapa. La flecha te lleva | Aceptas tu primera misión | Abres el mapa o llegas |
| **Enter** para comprar | Entras a tu primera tienda | Compras algo |
| **Q** para comer y curarte | Tienes comida y no tienes toda la vida | Te curas |
| **Tab**: la mochila. **E/Q** cambian de pestaña | Te dan la cangurera | Abres Equipo |
| **B**: tus tiliches | Juntas tus primeros tiliches | Abres la página |
| **Tab → Abrir**: la bolsa de Takis; **H**: tus habilidades | Te dan la bolsa especial (encargo) | Abres la bolsa y luego H |
| **X**: usar el buff | Tienes un buff en el bolsillo | Lo usas |
| **J**: tus misiones | Acabas la segunda | Abres el diario |
| **1-5** cambian de arma | Tienes dos armas | Cambias |
| **Clic derecho** apunta, **clic** dispara, **R** recarga | Tienes la resortera en la mano | Disparas y recargas |
| **Clic** o **F** pega (tres seguidos, combo) | Tienes el machete en la mano | Haces un combo |
| **Clic derecho** bloquea, **Alt** rueda | En la práctica de melee | Bloqueas y ruedas |

Se programan como un autoload, `Pistas`, con una tabla (`resources/pistas/*.tres` o una lista en el script) y se guardan en `Guardado` (`pistas_vistas`). Las misiones pueden pedir una pista por paso (`PasoMision.pista`).

## 8. Lo que decidió JJ (2026-12-04)

- ✔ El modelo: Santa Mugre es la Meseta de Zelda; afuera, GTA.
- ✔ Principales = letra en el mapa; secundarias = "!" (§5).
- ✔ Varias misiones a la vez, escogiendo la que sigues en el mapa (RDR), sin que se rompa (§5.1).
- ✔ La ruta en el minimapa, porque es fácil y barata (§5).
- ✔ El checklist muestra los nombres de lo que falta.
- ✔ El tiempo no avanza en el tutorial.
- ✔ La práctica de melee, con costales.
- ✔ La cangurera casi al final; el yonke explica bien los tiliches y las mejoras (§7).
- ✔ Después del tutorial, de día en Santa Mugre: solo encargos de día (garrafones afuera, perro).

- ✔ **Sin dinero no se traba nada**: si no te alcanza para lo que te encargaron, la tienda te lo fía ("pa'l encargo"). Solo lo que pide la misión y solo si no te alcanza. Se descartó el anticipo porque también te lo puedes gastar.

Todavía abiertas: ¿qué pieza tier I da el yonke (tenis o coderas)?, ¿dónde va el yonke dentro de Santa Mugre?, y los textos de cada dador nuevo (tiro al blanco, el guardia y el machete, La Chava).

## 9. Cómo se programa (en orden; cada paso con su comprobación)

1. ✅ (2026-12-04) **La regla única** (`Misiones.por_que_no`; `requiere` sigue siendo uno, la reja no lo necesitó porque cierra la cadena), `MisionData.tipo` (TUTORIAL, HISTORIA, ENCARGO) y `hora_oferta`; el tutorial en cadena con el orden nuevo; `defender_tinaco` de noche. Comprobación: "!" ⇔ se ofrece, para todas.
2. ✅ (2026-12-04, sin escoger desde el mapa: va en el 3) **Varias a la vez sin romperse** (§5.1), y al cargar sigues la misma: la nueva pasa a ser la que sigues, lo de cada misión aparece al seguirla y se guarda al dejarla, las que no se pausan no dejan aceptar otra. Comprobación A/B.
3. ✅ (2026-12-04; escoger la que sigues queda en el diario J, no en el mapa) **Las marcas**: letra para las principales y "!" para los encargos en el mapa y el minimapa, "?" sobre la cabeza al entregar, el aviso "X te busca" y escoger la que sigues desde el mapa.
4. ✅ (2026-12-04, `MisionesMundo.texto_lista`, a la izquierda) **El checklist** (Tu primer día / Lo que sigue).
5. ✅ (2026-12-04, `Ciclo._process` con `Misiones.tutorial_aqui`; la noche la pone `_ir_a_la_reja`) **El tiempo detenido** en el tutorial, **aceptar la reja → cae la noche** y la cama bloqueada.
6. ✅ (2026-12-04, `scripts/map/Pistas.gd`, guardadas en `Misiones.pistas_hechas`) **Las pistas de controles** (`Pistas`, guardadas).
7. ✅ (2026-12-04, `RutaMinimapa`; falta medir en ventana con `tools/medir_mapa.tscn`) **La ruta en el minimapa** (A* sobre las banquetas, recalculada solo al cambiar el destino o al salirte). Medir con `tools/medir_mapa.tscn` antes y después.
8. ✅ (2026-12-04; la resortera en la mano y los textos de los dadores nuevos falta verlos en ventana) **Lo nuevo del tutorial:** el taco de la vecina, la resortera (punto 2 de "Dónde vamos") y tiro al blanco, el machete con los costales, la cangurera de una vez, el yonke en Santa Mugre con su misión.

### 9.1 Cómo quedó programado (2026-12-04)

- **Cadena:** `Misiones.TUTORIAL` = tortillas, chiles, encargo, pelota, tiro_al_blanco, machete, cangurera, yonke, guardia_reja (agua_fila opcional). Comprobación `dia1`: juega toda la cadena, de la cama hasta aceptar la reja.
- **Marcas:** "?" sobre el dador que espera la entrega; la guía del tutorial pone `Misiones.objetivo_letra`, y el minimapa y el mapa parpadean esa letra en rojo en vez del rombo. Al acabar una del tutorial el aviso dice "<quien> te busca." (`MisionData.quien`). Las marcas con varias misiones (el profe: pelota y luego tiro al blanco) pasan a la siguiente al cumplir (`MisionesMundo._rotar_marcas`).
- **El tiempo:** no pasa en el tutorial adentro de la colonia (`Misiones.tutorial_aqui`, no en map_test ni en la safehouse); aceptar la guardia recarga la colonia de noche. La cama dice "Todavía no tienes sueño".
- **Sin pistola en el tutorial:** `Pistola.armas()` no la da mientras `tutorial_aqui`; la primera arma a distancia es la resortera (`Pistola.ARMAS["resortera"]`: 4 de daño, 6 piedras, silenciosa, sin casquillo ni fogonazo; las medidas de la mano en `Player.ARMAS_FUEGO` son a ojo).
- **Piezas en la colonia:** pasos RECOGER con `lugar` "latas:<marca>", "costales:<marca>" o "chatarra:<marca>" (`MisionesMundo._poner_piezas_colonia`). Latas y costales son `BlancoTutorial` (la lata responde al rayo de `Pistola` con `tiro_recibido`; el costal está en el grupo "zombis" con `estado` 3 para que el machete lo encuentre y nadie lo cuente como zombi). La chatarra da tiliches (`CHATARRA_DA`: con los tres alcanza para los tenis).
- **Lo que te prestan al aceptar:** `MisionData.al_aceptar` (la resortera). **La pieza que pide una misión, gratis en el taller** (`Taller.costo` = 0, los tenis del yonke); el fiado de las tiendas sigue igual. Las misiones cuentan la ropa puesta (`Misiones._unidades`).
- **La Chava** da la del yonke parada a un lado de la flecha del yonke (`Colonia._yonke`, marca de misión "Yonke"), y esa flecha es la puerta del giro "yonke".
- **Ruta en el minimapa:** `RutaMinimapa` (AStar2D sobre `resources/mapa/<colonia>/banquetas.json`, nodos cada 8 m, cruces a menos de 14 m), se rehace solo si cambia el objetivo o te sales 12 m, revisado una vez por segundo; solo en las colonias (`MapMinimapa.banquetas_path`, lo pone `MapaColonia`).

