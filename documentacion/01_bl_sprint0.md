# 01 — Sprint 0: Datos y esquema mínimo

| Campo | Valor |
|---|---|
| **Proyecto** | Humor Chile |
| **Hito asociado** | Hito 0 — Datos y esquema mínimo |
| **Sprint** | Sprint 0 (Hito de preparación) |
| **Rama de trabajo** | `primer entregable` |
| **Estado** | Cerrado |
| **Fecha de inicio** | 22-12-2026 |
| **Fecha de cierre** | 29-12-2026 |
| **Documento base** | `BRIEF.md` |

---

## 1. Sprint Goal

**Objetivo del sprint:** dejar un esquema PostgreSQL mínimo, ejecutable y reproducible en Supabase, con una edición del Festival de Viña del Mar (período 2023–2027) cargada con datos reales, y verificable mediante consultas JOIN documentadas, como base del futuro catálogo de solo lectura.

**Descripción del hito (según `BRIEF.md`):** refinar el boceto SQL actual y construir un subconjunto ejecutable del esquema en Supabase, con una edición del Festival de Viña cargada a mano (datos reales). Foco de aprendizaje: migraciones, DDL, consultas con JOINs. Se excluyen por ahora las tablas de usuarios, calificaciones, sugerencias y frases.

**Fuera de alcance del Sprint 0:**

- Implementar la aplicación web, la API o cualquier pantalla.
- Autenticación, usuarios, perfiles, calificaciones, comentarios, rankings y sugerencias.
- Frases célebres, Festival del Huaso de Olmué y multimedia compleja (solo enlaces a YouTube).
- Tablas o funcionalidades que el equipo no necesite para cargar y consultar una edición.

### Criterios de aceptación del hito (desde `BRIEF.md`)

- [ok ] Las migraciones del subconjunto mínimo están versionadas en el repositorio (carpeta `app/esquema_db/`).
- [ok ] El esquema mínimo se aplica sin errores en un proyecto Supabase desde cero.
- [ok ] Una edición del Festival de Viña (de 2023–2027) está cargada con datos reales mínimos: presentaciones, elencos, integrantes, animador(es), premios y enlaces a YouTube cuando existan.
- [ok ] Existen consultas de verificación (JOINs) documentadas que recuperan una presentación con su elenco, integrantes, premios, animador y enlace.
- [ok ] Las decisiones de modelado tomadas o corregidas durante el hito quedan documentadas.
- [ok ] Se definió y documentó la nomenclatura del repositorio (carpetas, archivos SQL, formato de llaves de edición).

---

## 2. Backlog del Sprint 0

> Las historias están ordenadas en secuencia lógica de desarrollo. Cada una debe cumplir todos sus criterios de aceptación para considerarse terminada.

### HU0.1 — Preparar el repositorio, la rama y la estructura base

**Como** desarrollador en formación, **quiero** dejar listo el repositorio con la estructura de carpetas acordada, `.gitignore`, README inicial y la rama `primer entregable`, **para** comenzar el sprint en un lugar ordenado y versionado.

**Criterios de aceptación:**

- [ok ] El repositorio Git local está inicializado y la rama de trabajo activa es `primer entregable` (creada desde la rama principal).
- [ok ] La estructura de `app/` respeta D-09: existen `app/src/` y `app/esquema_db/`; tests y `main` se crean solo cuando se usan.
- [ok ] Existe la carpeta `documentacion/` con la documentación del proyecto (incluido este archivo).
- [ok ] `.gitignore` excluye al menos `.venv/`, `.env`, `__pycache__/` y archivos temporales; ningún secreto queda versionado.
- [ok ] `README.md` inicial indica nombre del proyecto, descripción breve y referencia a `BRIEF.md`.
- [ok ] Hay al menos un commit local con la estructura inicial. El push a GitHub se hará al cierre del sprint.

### HU0.2 — Delimitar el esquema mínimo y la nomenclatura del sprint

**Como** aprendiz de modelado de datos, **necesito** analizar el boceto SQL y definir qué tablas, tipos y archivos formarán parte del Hito 0, **para** cerrar el alcance del esquema antes de escribir DDL ejecutable.

**Criterios de aceptación:**

- [ok ] Todas las tablas de la guía SQL (`documentacion/previos/04_guia_supabase.sql`) están clasificadas como **incluidas** o **excluidas** del Sprint 0, con su motivo.
- [ok ] Las tablas excluidas incluyen explícitamente `usuario`, `calificacion_*`, `sugerencia`, `frase_amada` y la multimedia compleja; cualquier otra exclusión está justificada.
- [ok ] Se documentan los errores del boceto que afectan al subconjunto (sintaxis, PK/FK, checks invertidos, typos de columnas, tablas referenciadas inexistentes, etc.) y cómo se corrigen.
- [ok ] Está definida la convención de nombres y orden de ejecución de los archivos SQL de migración y seed dentro de `app/esquema_db/`.
- [ok ] Está decidida la edición concreta de Viña del Mar (2023–2026) que se cargará y su código `FVM<AAAA>` con PK `varchar(7)` manual.
- [ok ] Está decidida la forma más simple de representar los enlaces a YouTube (columna en `presentacion` o tabla simple de enlaces).
- [ok ] Las decisiones tomadas quedan registradas en la sección **Decisiones de Sprint** de este documento.

### HU0.3 — Crear el proyecto Supabase y preparar el acceso seguro

**Como** desarrollador, **quiero** crear el proyecto gratuito de Supabase y preparar la forma de conectarme y ejecutar SQL, **para** poder aplicar mis migraciones de forma ordenada y sin exponer credenciales.

**Criterios de aceptación:**

- [ok ] Existe un proyecto Supabase Free creado para el proyecto; nombre, región y plan quedan anotados en `documentacion/`.
- [ok ] Las credenciales/cadena de conexión están en un `.env` local o gestor de secretos, fuera de Git.
- [ok ] Existe `.env.example` (o documento equivalente) con marcadores de posición, sin valores reales.
- [ok ] Está documentado y probado el mecanismo para ejecutar los archivos SQL en orden (por ejemplo, conexión `psql` o SQL Editor de Supabase).
- [ok ] Una consulta simple de prueba (`SELECT 1;`) se ejecuta correctamente contra la base.

### HU0.4 — Escribir y versionar las migraciones del esquema mínimo

**Como** desarrollador, **quiero** crear las migraciones SQL del subconjunto mínimo en `app/esquema_db/`, **para** que el modelo se aplique sin errores en una base Supabase limpia.

**Criterios de aceptación:**

- [ok ] Los archivos de migración están numerados y ordenados según la convención definida en HU0.2, dentro de `app/esquema_db/`.
- [ok ] El DDL incluye tablas, tipos/enums, PK, FK, UNIQUE, NOT NULL y CHECK necesarios para las tablas incluidas en HU0.2.
- [ok ] `edicion_festival.id_edicion_festival` es `varchar(7)` manual y `presentacion.id_edicion_festival` usa el mismo tipo para la FK.
- [ok ] Los errores detectados en HU0.2 quedan corregidos (por ejemplo: `cantidad_galardon > 0`, columnas mal escritas, comas/puntos y coma faltantes, referencias a tablas inexistentes).
- [ok ] Las migraciones se ejecutan de principio a fin sin errores sobre un proyecto Supabase desde cero o un esquema limpio.
- [ok ] No se crean tablas de usuarios, calificaciones, sugerencias, frases ni multimedia compleja en este sprint.

### HU0.5 — Cargar los catálogos base y las ediciones elegidas

**Como** curador de datos, **quiero** insertar en un seed versionado el festival, las ediciones elegidas y sus catálogos base (países y premios), **para** disponer de la estructura mínima de las ediciones antes de cargar las presentaciones.

**Criterios de aceptación:**

- [ok ] El seed está versionado en `app/esquema_db/` y se ejecuta después de las migraciones.
- [ok ] Está registrado el Festival Internacional de la Canción de Viña del Mar con sus datos reales.
- [ok ] Están registradas las ediciones elegidas (`FVM2026` y `FVM2025`) con código `FVM<AAAA>` (varchar(7) manual), número de edición y fechas reales de inicio y término.
- [ok ] Están cargados los países necesarios para las nacionalidades y los galardones reales de la edición con sus fechas y tipo.
- [ok ] El seed se ejecuta sin errores de FK ni de restricciones sobre una base recién migrada.
- [ok ] La fuente de cada dato base relevante queda registrada en `documentacion/` o en comentarios del seed.

### HU0.6 — Cargar personas, elencos, integrantes y animadores

**Como** curador de datos, **quiero** cargar las personas, elencos humorísticos, integrantes y elencos de animadores de las ediciones elegidas, **para** que las presentaciones puedan referenciar correctamente a quién está sobre el escenario.

**Criterios de aceptación:**

- [ok ] Están cargadas las personas reales que participan en las presentaciones de humor de la edición, con los datos disponibles en las fuentes.
- [ok ] Cada elenco de humor está clasificado por tipo (individual, pareja, trío, cuarteto o gran elenco) y tiene sus integrantes vinculados con fecha de inicio; la fecha de fin se usa solo si corresponde.
- [ok ] El o los animadores de la edición están modelados como `elenco_animador` con sus integrantes como personas.
- [ok ] Las nacionalidades disponibles están vinculadas a las personas mediante `nacionalidad`.
- [ok ] Los datos desconocidos se manejan según la regla acordada en HU0.2 y quedan documentados, sin inventar información.
- [ok ] El seed se ejecuta sin errores sobre una base migrada y no genera duplicados indebidos de personas o elencos.

### HU0.7 — Cargar presentaciones, premios, colaboraciones y enlaces a YouTube

**Como** curador de datos, **quiero** cargar las presentaciones de humor de las ediciones elegidas con sus premios, colaboradores y enlaces a YouTube, **para** que la base contenga el núcleo real que consultará el catálogo.

**Criterios de aceptación:**

- [ok ] Están cargadas todas las presentaciones de humor identificadas de las ediciones elegidas; la cantidad coincide con el inventario/fuente registrada.
- [ok ] Cada presentación tiene fecha, edición, elenco de humor y elenco animador asociados, además de los campos disponibles (duración, completada, observación, estado de videoregistro).
- [ok ] Los premios obtenidos se registran en `presentacion_galardon` con la cantidad correcta; las presentaciones sin premio no inventan registros.
- [ok ] Los colaboradores (bandejero, humorista invitado, artista invitado, etc.) se registran en `colaboracion` cuando corresponde.
- [ok ] Los enlaces a YouTube existen cuando fueron encontrados (preferentemente del canal oficial) y usan la representación decidida en HU0.2; si no hay enlace, queda registrado como faltante sin inventar URL.
- [ok ] El seed se ejecuta sin errores sobre la base con catálogos y elencos cargados, y las fuentes de datos quedan documentadas.

### HU0.8 — Escribir y ejecutar consultas de verificación con JOINs

**Como** estudiante, **quiero** práctica con consultas SQL que integren las tablas cargadas y las guarden como verificación, **para** comprobar que los datos se relacionan correctamente y demostrar el manejo de JOINs.

**Criterios de aceptación:**

- [ok ] Existe un archivo de consultas de verificación versionado en el repositorio (por ejemplo, en `app/esquema_db/` o `documentacion/`) con su propósito documentado.
- [ok ] Hay consultas que recuperan, para una presentación: edición/festival y fecha, elenco de humor e integrantes, animador(es) e integrantes, premios y enlaces a YouTube.
- [ok ] Las consultas usan JOINs adecuados (incluyendo `LEFT JOIN` cuando un dato opcional puede no existir, como premio o enlace).
- [ok ] Cada consulta se ejecuta correctamente sobre la base cargada y devuelve los resultados reales esperados.
- [ok ] Los resultados de verificación quedan registrados (documento, salida o captura) para referencia del cierre del sprint.

### HU0.9 — Documentar el modelo, las decisiones y las fuentes

**Como** autor del proyecto, **quiero** actualizar la documentación y el diagrama con el esquema realmente ejecutado y con las fuentes de datos, **para** que cualquier persona o IA pueda entender y continuar el trabajo sin ambigüedades.

**Criterios de aceptación:**

- [ok ] El diagrama y/o diccionario de datos reflejan el esquema realmente ejecutado y distinguen las tablas incluidas en el Sprint 0 de las diferidas.
- [ok ] Las decisiones de modelado y nomenclatura del sprint quedan integradas en la sección de decisiones de `BRIEF.md` (D-xx) además de la sección **Decisiones de Sprint** de este documento.
- [ok ] Las fuentes de datos de la edición cargada y los criterios de curaduría aplicados quedan registrados en `documentacion/`.
- [ok ] La documentación es coherente con los archivos SQL reales y con la estructura de `app/esquema_db/`.
- [ok ] `BRIEF.md` queda actualizado en lo que corresponda (versión/estado, estructura, decisiones).

### HU0.10 — Documentar la reconstrucción desde cero y validarla

**Como** desarrollador, **quiero** documentar y probar en el README el procedimiento para aplicar migraciones y seeds desde cero, **para** garantizar que la base es reproducible únicamente con el repositorio y las credenciales.

**Criterios de aceptación:**

- [ok ] El README describe requisitos, configuración de `.env` y el orden exacto para ejecutar migraciones y seeds.
- [ok ] Se realizó una prueba de reconstrucción desde un esquema limpio siguiendo solo el README y los archivos del repositorio, sin pasos manuales no documentados.
- [ok ] Tras la reconstrucción, las consultas de verificación de HU0.8 devuelven los mismos resultados esperados.
- [ok ] No hay credenciales, secretos ni datos temporales versionados.
- [ok ] Los archivos SQL y el README tienen la nomenclatura y el orden definidos en HU0.2.

### HU0.11 — Cerrar el sprint y preparar el push de la rama

**Como** autor del proyecto, **quiero** verificar todos los criterios del Hito 0, actualizar pendientes y preparar el push de la rama `primer entregable`, **para** cerrar formalmente el Sprint 0 y avanzar al siguiente hito con una entrega funcional confirmada.

**Criterios de aceptación:**

- [ok ] Todos los criterios de aceptación de las historias HU0.1–HU0.10 están marcados.
- [ok ] Todos los criterios de aceptación del Hito 0 (sección 1) están verificados.
- [ok ] **Decisiones de Sprint** está volcado en `BRIEF.md` y **Notas del sprint** contiene pendientes e ideas para los siguientes sprints.
- [ok ] El árbol de trabajo está limpio (sin archivos temporales ni secretos sin versionar) y los commits locales están ordenados.
- [ok ] La rama `primer entregable` está lista para push; el autor confirma y realiza el push a GitHub (requisito para avanzar al Sprint 1).
- [ok ] La cabecera de este documento queda con estado **Cerrado** y fecha de cierre.

---

## 3. Decisiones de Sprint

> Aquí se registran las decisiones tomadas durante el Sprint 0. Al cerrar el sprint, las decisiones relevantes se integran en la sección de decisiones de `BRIEF.md`.

### 3.1 Registro de decisiones

| Fecha | Código | Decisión | Motivo / impacto | Historia relacionada |
|---|---|---|---|---|
| 23-12-2026 | DS-01 | **Edición inicial `FVM2026`** (Viña del Mar 2026), PK `varchar(7)` manual; ampliada a `FVM2025` por DS-14. | Es la última edición realizada y se dispone de sus datos; el código manual permite cargar ediciones en cualquier orden. | HU0.2, HU0.5 |
| 23-12-2026 | DS-02 | **Esquema mínimo de 13 tablas** agrupadas en Festival, Personas, Elencos, Animadores, Presentación y Premios. | Solo lo necesario para cargar una edición y responder las consultas del Hito 0. | HU0.2, HU0.4, HU0.6, HU0.7 |
| 23-12-2026 | DS-03 | **Tablas excluidas del Sprint 0**: `usuario`, `calificacion_presentacion`, `calificacion_elenco`, `sugerencia`, `separacion`, `frase_amada`, `calificacion_frase_amada`, `recurso_multimedia`, `recurso_multimedia_sistema`. | Corresponden a hitos futuros o no son necesarias para consultar una edición; `separacion` queda expresamente fuera por ahora. | HU0.2, HU0.4 |
| 23-12-2026 | DS-04 | **Enlace de video en `presentacion`**: columna `url_youtube text` nullable, un enlace principal por presentación. | Es la solución más simple; si más adelante hacen falta varios videos por presentación, se migrará a una tabla propia. | HU0.2, HU0.4, HU0.7 |
| 23-12-2026 | DS-05 | **Indicador de interrupción**: se conserva solo `presentacion.completada boolean DEFAULT TRUE`; `false` significa que la rutina no se completó o fue interrumpida por cualquier eventualidad (clamor popular, producción, etc.), con el detalle en `observacion`. Se descarta `interrumpida`. | Evita dos campos con la misma semántica; cubre también casos excepcionales sin agregar otro booleano. | HU0.2, HU0.4, HU0.7 |
| 23-12-2026 | DS-06 | **Nulabilidad flexible durante los Hitos 0–2**: solo quedan `NOT NULL` las PK (incluidas columnas de PK compuestas) y las FK de relación estructural; el resto de atributos descriptivos queda nullable. Los `NOT NULL` rigurosos se agregarán después del Hito 2, cuando los datos estén validados. | Primero validar lógica y capacidades sin que el esquema bloquee datos de prueba o incompletos; luego usar los constraints como ayuda de calidad. | HU0.2, HU0.4 |
| 23-12-2026 | DS-07 | **Nomenclatura de archivos SQL** dentro de `app/esquema_db/`: ver sección 3.4. | Orden único de ejecución y separación entre esquema, datos y consultas. | HU0.2, HU0.4, HU0.5–HU0.8 |
| 23-12-2026 | DS-08 | La guía `documentacion/previos/04_guia_supabase.sql` y el diagrama `documentacion/previos/02_ModeloEDPrimerEntregable.png` son **referencias**; el SQL ejecutable del Sprint 0 vivirá solo en `app/esquema_db/` y contendrá únicamente el subconjunto incluido. | `documentacion/previos/` es archivo histórico/referencia; no se ejecuta directamente como migración. | HU0.2, HU0.4 |
| 23-12-2026 | DS-09 | **Ajustes al DDL de la guía** para el esquema ejecutable (detalle en sección 3.3). | Corregir FKs faltantes, constraints y nulabilidad antes de crear la migración. | HU0.2, HU0.4 |
| 23-12-2026 | DS-10 | **Ejecución de SQL en el Sprint 0 mediante SQL Editor de Supabase**; `.env` local con `DATABASE_URL` y `.env.example` con marcadores. | No requiere instalar cliente PostgreSQL ni dependencias ahora; el proceso queda documentado en `documentacion/02_configuracion_supabase.md`. Automatizar con `psycopg`/CLI se evaluará si hace falta más adelante. | HU0.3 |
| 28-12-2026 | DS-11 | **Catálogo de género**: se reemplaza `'Ninguno de los anteriores'` por `'Divergencias'` en `genero_enum` mediante la migración `002_ajuste_enum_genero.sql`. En el Excel se normalizan espacios, `'Maculino'` → `'Masculino'`, `'Divergencia'` → `'Divergencias'` y `'publico'` → `'Publico'`. | Decisión del autor para representar el dato de Asskha Sumathra. PostgreSQL no permite eliminar valores de un ENUM directamente, así que se recrea el tipo antes de cargar personas (la tabla está vacía). | HU0.6 |
| 28-12-2026 | DS-12 | **Reordenamiento de numeración**: `002_ajuste_enum_genero.sql` es migración; los seeds pasan a `003_seed_catalogos_base.sql`, `004_seed_personas_elencos.sql` y `005_seed_presentaciones.sql`. Los cambios posteriores al esquema continúan desde `006_...`. | El ajuste de `genero_enum` debe ejecutarse antes del seed de personas; así todos los archivos se ejecutan en orden ascendente sin excepciones y la reconstrucción desde cero sigue siendo reproducible. | HU0.5, HU0.6, HU0.7, HU0.10 |
| 28-12-2026 | DS-13 | **Criterios de curaduría de datos**: `elenco_animador.comentario = 'Araneda y Doggenweiler'`; la duración de cada presentación es la del registro oficial de YouTube; las URLs de la hoja `Fuente` son fuentes globales; `tipo_elenco_humor = 'Individual'`, `videoregistro = 'Completo'` y `participacion_animador = false` para las presentaciones cargadas; los premios se registran según el Excel: 2026 todas con 1 Plata y 1 Oro; 2025 según corresponda (George Harris sin premios, Pam Pam solo Plata, el resto 1 Plata y 1 Oro). | Decisiones y confirmaciones del autor a partir de la revisión del Excel; se aplican al generar los seeds 004 y 005. | HU0.6, HU0.7 |
| 28-12-2026 | DS-14 | **Carga inicial de dos ediciones**: `FVM2026` y `FVM2025`, con 12 presentaciones en total (6 por edición). | El autor decidió incorporar ambas ediciones para probar los JOINs con más volumen de datos y evitar un conjunto demasiado pequeño. | HU0.5, HU0.6, HU0.7, HU0.8 |
| 28-12-2026 | DS-15 | **Carga de personas y elencos (HU0.6)**: 12 elencos individuales con un integrante cada uno; `fecha_inicio` = fecha de la presentación del elenco y `fecha_fin` = `NULL`; un solo `elenco_animador` (`comentario = 'Araneda y Doggenweiler'`) compartido por ambas ediciones; `nacionalidad_orden` 1 = principal y 2 = segunda; `Pam Pam.fecha_nacimiento_p = NULL` porque el Excel solo indica que posiblemente nació en 1985; `George Harris.nombre_artistico = NULL` porque la celda está vacía en el Excel; no se inventan colaboraciones. | Mantener los datos respaldados por la fuente y evitar inventar fechas o atributos; las ausencias quedan documentadas en `004_seed_personas_elencos.sql` y en esta decisión. | HU0.6 |
| 28-12-2026 | DS-16 | **Registro de datos por confirmar**: crear y mantener `documentacion/datos/datos_por_confirmar.xlsx` (hoja `Por_confirmar`) para anotar los datos faltantes o provisionales que se buscarán en otras fuentes. Incluye `festival.dia_inicio`, nacimiento de Pam Pam, nombre artístico y apellido de George Harris, fuente faltante de Rodrigo Villegas, las 12 fechas provisionales de `integrante_elenco_humor.fecha_inicio`, la observación faltante de George Harris y posibles colaboraciones. | Separar los datos confirmados de los pendientes de investigación sin frenar el avance del Sprint 0. | HU0.6, HU0.7, HU0.9 |
| 28-12-2026 | DS-17 | **Carga de presentaciones y premios (HU0.7)**: 12 presentaciones (6 por edición), duración como `interval` del registro de YouTube, `completada` y `observacion` según Excel, `participacion_animador = FALSE`, `videoregistro = 'Completo'` y un enlace de YouTube por presentación. Premios: 21 filas en `presentacion_galardon` (2026: todas con 1 Plata y 1 Oro; 2025: George Harris sin premios, Pam Pam solo Plata, el resto con 1 Plata y 1 Oro). No se insertan colaboraciones porque la fuente no las registra. | Traspasar fielmente los datos disponibles y dejar lo faltante en `datos_por_confirmar.xlsx`; el seed 005 queda listo para ejecutar. | HU0.7, HU0.8 |
| 29-12-2026 | DS-18 | **Entorno de la prueba de reconstrucción (HU0.10)**: se realiza en un PostgreSQL local limpio (`humor_chile_prueba`) administrado con pgAdmin 4, porque el plan Free de Supabase no permite un segundo proyecto en este caso. El README documenta también la alternativa con `psql` y con Neon. | El esquema del Sprint 0 es PostgreSQL estándar y no depende de funciones exclusivas de Supabase; la prueba local valida la reproducibilidad sin tocar la base principal. | HU0.10 |

### 3.2 Clasificación de tablas

**Incluidas en el Sprint 0 (13 tablas):**

| Grupo | Tabla | Rol |
|---|---|---|
| Festival | `festival` | Catálogo de festivales (se cargará Viña del Mar). |
| Festival | `edicion_festival` | Ediciones concretas (`FVM2026`, `FVM2025`), con PK `varchar(7)` manual. |
| Personas | `persona` | Humoristas, animadores y colaboradores. |
| Personas | `pais` | Catálogo de países. |
| Personas | `nacionalidad` | País(es) de una persona (N:M con `persona`). |
| Elencos | `elenco_humor` | Elenco que sube al escenario (individual o grupal). |
| Elencos | `integrante_elenco_humor` | Personas que componen un elenco y su vigencia. |
| Animadores | `elenco_animador` | Elenco de animación. |
| Animadores | `integrante_elenco_animador` | Personas que integran un elenco de animación. |
| Presentación | `presentacion` | Tabla estrella: rutina concreta (incluye `url_youtube`). |
| Premios | `galardon` | Catálogo de premios del festival. |
| Premios | `presentacion_galardon` | Premios obtenidos por una presentación (N:M con cantidad). |
| Presentación | `colaboracion` | Personas que colaboran en una presentación (N:M con tipo). |

**Enums incluidos:** `genero_enum`, `tipo_elenco_enum`, `videoregistro_enum`, `colaboracion_enum`.

**Excluidas del Sprint 0:**

| Tabla | Motivo | Cuándo se retoma |
|---|---|---|
| `usuario` | Requiere Supabase Auth + perfil; no aplica a solo lectura. | Hito 3 |
| `calificacion_presentacion`, `calificacion_elenco` | Funcionalidad de usuarios. | Hito 3 |
| `sugerencia` | Funcionalidad de usuarios/moderación. | Hito 4 |
| `separacion` | No es necesaria para cargar ni consultar una edición; además hay que corregir su diseño (PK/FK) cuando se retome. | Al mostrar historia de elencos |
| `frase_amada`, `calificacion_frase_amada` | Funcionalidad futura. | Hito 4 |
| `recurso_multimedia`, `recurso_multimedia_sistema` | Tablas incompletas; en el Sprint 0 el enlace se resuelve con `presentacion.url_youtube`. | Cuando se necesite multimedia compleja |

**Enums excluidos:** `tipo_sugerencia_enum`, `estado_sugerencia_enum` (pertenecen a `sugerencia`).

### 3.3 Ajustes al DDL de la guía (para `001_esquema_minimo.sql`)

- Solo se crean las **13 tablas** y los **4 enums** listados en 3.2; las tablas excluidas no se incluyen, ni siquiera vacías.
- Los tipos `ENUM` se crean antes de las tablas que los usan.
- Ajuste posterior (migración `002_ajuste_enum_genero.sql`): `genero_enum` queda con `'Masculino'`, `'Femenino'` y `'Divergencias'`; se elimina `'Ninguno de los anteriores'` (ver DS-11).
- `presentacion`:
  - se agrega `url_youtube text` (nullable);
  - se conserva únicamente `completada boolean DEFAULT TRUE` (sin `interrumpida`);
  - `fecha_presentacion`, `videoregistro`, `duracion`, `observacion`, `participacion_animador` y `completada` quedan nullable según DS-06 (se conservan los `DEFAULT` de `completada` y `participacion_animador`).
- `presentacion_galardon`:
  - se agregan las dos FK que faltaban en la guía: `id_presentacion` → `presentacion(id_presentacion)` e `id_galardon` → `galardon(id_galardon)`;
  - se corrige el CHECK de cantidad a `cantidad_galardon > 0` (una fila con cantidad 0 equivale a no tener el premio; los premios no obtenidos simplemente no se registran);
  - `cantidad_galardon` conserva `DEFAULT 1`.
- `nacionalidad`: se elimina la restricción `uq_nacionalidad`, redundante con la PK compuesta `(id_persona, id_pais)`.
- **Nulabilidad (DS-06):**
  - Permanecen `NOT NULL` las columnas de PK (incluidas las PK compuestas) y las FK de relación estructural: `edicion_festival.id_festival`, `galardon.id_festival`, `presentacion.id_edicion_festival`, `presentacion.id_elenco_animador` y `presentacion.id_elenco_humor`.
  - Quedan **nullable** todos los atributos descriptivos: nombres y fechas de `persona`, `nombre_festival`, `dia_inicio` de festival, `num_edicion_festival`, fechas y observación de edición, `nombre_pais`, `nombre_elenco_humor`, `tipo_elenco_humor`, `integrante_elenco_humor.fecha_inicio`, `galardon.nombre_galardon` y fechas/tipo/comentario de galardón, `colaboracion.tipo`, etc.
  - Los `CHECK` se mantienen: en SQL, una condición con `NULL` no falla; empezarán a exigir cuando los campos tengan datos.
- `separacion`, `usuario`, calificaciones, sugerencias, frases y multimedia no se crean; sus correcciones quedan para cuando se implementen.
- Se mantienen las longitudes y tipos de la guía (p. ej. `varchar(200)` en observaciones/comentarios) salvo las excepciones indicadas; si los datos reales lo exigen, se ajustará en una migración posterior.

### 3.4 Nomenclatura y orden de ejecución de archivos SQL

```text
app/esquema_db/
├── 001_esquema_minimo.sql          # DDL: tipos, tablas y constraints (incluidas solo las 13 tablas)
├── 002_ajuste_enum_genero.sql      # DDL: reemplaza 'Ninguno...' por 'Divergencias' en genero_enum
├── 003_seed_catalogos_base.sql     # festival, ediciones FVM2026 y FVM2025, países, galardones
├── 004_seed_personas_elencos.sql   # personas, nacionalidades, elencos, integrantes, animadores
├── 005_seed_presentaciones.sql     # presentaciones, premios obtenidos, colaboraciones, url_youtube
└── consultas_verificacion.sql      # consultas JOIN de verificación (no es migración; solo lectura)
```

Reglas:

- Los archivos numerados se ejecutan **en orden ascendente** (migraciones y seeds según su número).
- Los cambios posteriores al esquema se agregan como archivos nuevos (`006_...` en adelante); los ya aplicados no se editan.
- `consultas_verificacion.sql` no lleva numeración de migración y no modifica la base.
- Tablas y columnas en `snake_case` en español; PK `id_<tabla>` (excepción: `id_edicion_festival` es el código manual `FVM2026`); enums con sufijo `_enum`.
- `documentacion/previos/` queda como referencia histórica y no se ejecuta como parte del proceso.

---

## 4. Notas del sprint

> Aquí se registran ideas buenas que surjan pero escapen del sprint (o del alcance actual), y cosas pendientes que deban integrarse en sprints futuros.

**Pendientes heredados del brief (fuera del Sprint 0):**

- [ ] Usuarios, perfiles y autenticación con Supabase Auth (Hito 3).
- [ ] Calificaciones de presentaciones y elencos, comentarios y rankings (Hito 3; escala −3 a +3 con 0 neutro).
- [ ] Frases célebres y sus votaciones (Hito 4).
- [ ] Festival del Huaso de Olmué (Hito 4).
- [ ] Sugerencias/aportes y moderación (Hito 4).
- [ ] HTMX: considerado como mejora progresiva opcional (D-22), sin incorporar por ahora.
- [ ] Calificación de animadores y rol en `integrante_elenco_humor`: ideas futuras anotadas en D-15 y D-16.

**Ideas o pendientes surgidos durante el sprint:**

- [ ] **Revisar y endurecer `NOT NULL` después del Hito 2** (DS-06), cuando los datos estén validados: los constraints pasarán a ser una ayuda contra datos incompletos.
- [ ] `separacion`: diferida en Sprint 0 (DS-03). Al retomarla, corregir su PK/FK y evaluar si `num_separacion` sigue aportando.
- [ ] `presentacion.url_youtube`: pensada para un enlace principal. Si una presentación requiere varios videos (partes, clips), evaluar migrar a una tabla de enlaces.
- [ ] Revisar longitudes con datos reales (`varchar(50)` en nombres, `varchar(200)` en observaciones/comentarios); si quedan cortas, crear migración para ampliarlas o usar `text`.
- [ ] Historial de reingresos en `integrante_elenco_humor`: la PK `(id_elenco_humor, id_persona)` admite una sola vigencia por persona/elenco; revisar si se necesita más adelante.
- [ ] La guía `04_guia_supabase.sql` conserva el modelo completo y `NOT NULL` más estrictos; no se edita ahora. Las diferencias con el esquema ejecutable quedan documentadas en DS-06 y DS-09.

**Pendientes al cierre del Sprint 0:**

- [ ] Investigar y confirmar los datos registrados en `documentacion/datos/datos_por_confirmar.xlsx`: `festival.dia_inicio`, nacimiento de Pam Pam, nombre artístico y apellido de George Harris, fuente de Rodrigo Villegas, fechas provisionales de `integrante_elenco_humor.fecha_inicio`, observación faltante de George Harris y posibles colaboraciones.
- [ ] Al retomar el Hito 1, definir la arquitectura de la app web (FastAPI + Jinja2 + HTML/CSS) sin agregar tablas ni funcionalidades de hitos posteriores.
- [ ] Mantener la base principal en Supabase; `humor_chile_prueba` (PostgreSQL local 18.4) fue solo el entorno de la prueba de reconstrucción de HU0.10.
- [ ] Cerrar el push de la rama `primer entregable` antes de abrir el Sprint 1.

**Cierre del Sprint 0 (29-12-2026):** HU0.1–HU0.11 cerradas; esquema, seeds, consultas de verificación, documentación y prueba de reconstrucción completados y registrados.
