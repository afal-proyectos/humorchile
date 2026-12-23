# 01 — Sprint 0: Datos y esquema mínimo

| Campo | Valor |
|---|---|
| **Proyecto** | Humor Chile |
| **Hito asociado** | Hito 0 — Datos y esquema mínimo |
| **Sprint** | Sprint 0 (Hito de preparación) |
| **Rama de trabajo** | `primer entregable` |
| **Estado** | Planificado |
| **Fecha de inicio** | — |
| **Fecha de cierre** | — |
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

- [ ] Las migraciones del subconjunto mínimo están versionadas en el repositorio (carpeta `app/esquema_db/`).
- [ ] El esquema mínimo se aplica sin errores en un proyecto Supabase desde cero.
- [ ] Una edición del Festival de Viña (de 2023–2027) está cargada con datos reales mínimos: presentaciones, elencos, integrantes, animador(es), premios y enlaces a YouTube cuando existan.
- [ ] Existen consultas de verificación (JOINs) documentadas que recuperan una presentación con su elenco, integrantes, premios, animador y enlace.
- [ ] Las decisiones de modelado tomadas o corregidas durante el hito quedan documentadas.
- [ ] Se definió y documentó la nomenclatura del repositorio (carpetas, archivos SQL, formato de llaves de edición).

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

- [ ] Todas las tablas del boceto `SQL_codigo_.sql` están clasificadas como **incluidas** o **excluidas** del Sprint 0, con su motivo.
- [ ] Las tablas excluidas incluyen explícitamente `usuario`, `calificacion_*`, `sugerencia`, `frase_amada` y la multimedia compleja; cualquier otra exclusión está justificada.
- [ ] Se documentan los errores del boceto que afectan al subconjunto (sintaxis, PK/FK, checks invertidos, typos de columnas, tablas referenciadas inexistentes, etc.) y cómo se corrigen.
- [ ] Está definida la convención de nombres y orden de ejecución de los archivos SQL de migración y seed dentro de `app/esquema_db/`.
- [ ] Está decidida la edición concreta de Viña del Mar (2023–2026) que se cargará y su código `FVM<AAAA>` con PK `varchar(7)` manual.
- [ ] Está decidida la forma más simple de representar los enlaces a YouTube (columna en `presentacion` o tabla simple de enlaces).
- [ ] Las decisiones tomadas quedan registradas en la sección **Decisiones de Sprint** de este documento.

### HU0.3 — Crear el proyecto Supabase y preparar el acceso seguro

**Como** desarrollador, **quiero** crear el proyecto gratuito de Supabase y preparar la forma de conectarme y ejecutar SQL, **para** poder aplicar mis migraciones de forma ordenada y sin exponer credenciales.

**Criterios de aceptación:**

- [ ] Existe un proyecto Supabase Free creado para el proyecto; nombre, región y plan quedan anotados en `docs/`.
- [ ] Las credenciales/cadena de conexión están en un `.env` local o gestor de secretos, fuera de Git.
- [ ] Existe `.env.example` (o documento equivalente) con marcadores de posición, sin valores reales.
- [ ] Está documentado y probado el mecanismo para ejecutar los archivos SQL en orden (por ejemplo, conexión `psql` o SQL Editor de Supabase).
- [ ] Una consulta simple de prueba (`SELECT 1;`) se ejecuta correctamente contra la base.

### HU0.4 — Escribir y versionar las migraciones del esquema mínimo

**Como** desarrollador, **quiero** crear las migraciones SQL del subconjunto mínimo en `app/esquema_db/`, **para** que el modelo se aplique sin errores en una base Supabase limpia.

**Criterios de aceptación:**

- [ ] Los archivos de migración están numerados y ordenados según la convención definida en HU0.2, dentro de `app/esquema_db/`.
- [ ] El DDL incluye tablas, tipos/enums, PK, FK, UNIQUE, NOT NULL y CHECK necesarios para las tablas incluidas en HU0.2.
- [ ] `edicion_festival.id_edicion_festival` es `varchar(7)` manual y `presentacion.id_edicion_festival` usa el mismo tipo para la FK.
- [ ] Los errores detectados en HU0.2 quedan corregidos (por ejemplo: `cantidad_galardon > 0`, columnas mal escritas, comas/puntos y coma faltantes, referencias a tablas inexistentes).
- [ ] Las migraciones se ejecutan de principio a fin sin errores sobre un proyecto Supabase desde cero o un esquema limpio.
- [ ] No se crean tablas de usuarios, calificaciones, sugerencias, frases ni multimedia compleja en este sprint.

### HU0.5 — Cargar los catálogos base y la edición elegida

**Como** curador de datos, **quiero** insertar en un seed versionado el festival, la edición elegida y sus catálogos base (países y premios), **para** disponer de la estructura mínima de la edición antes de cargar las presentaciones.

**Criterios de aceptación:**

- [ ] El seed está versionado en `app/esquema_db/` y se ejecuta después de las migraciones.
- [ ] Está registrado el Festival Internacional de la Canción de Viña del Mar con sus datos reales.
- [ ] Está registrada la edición elegida con código `FVM<AAAA>` (varchar(7) manual), número de edición y fechas reales de inicio y término.
- [ ] Están cargados los países necesarios para las nacionalidades y los galardones reales de la edición con sus fechas y tipo.
- [ ] El seed se ejecuta sin errores de FK ni de restricciones sobre una base recién migrada.
- [ ] La fuente de cada dato base relevante queda registrada en `docs/` o en comentarios del seed.

### HU0.6 — Cargar personas, elencos, integrantes y animadores

**Como** curador de datos, **quiero** cargar las personas, elencos humorísticos, integrantes y elencos de animadores de la edición elegida, **para** que las presentaciones puedan referenciar correctamente a quién está sobre el escenario.

**Criterios de aceptación:**

- [ ] Están cargadas las personas reales que participan en las presentaciones de humor de la edición, con los datos disponibles en las fuentes.
- [ ] Cada elenco de humor está clasificado por tipo (individual, pareja, trío, cuarteto o gran elenco) y tiene sus integrantes vinculados con fecha de inicio; la fecha de fin se usa solo si corresponde.
- [ ] El o los animadores de la edición están modelados como `elenco_animador` con sus integrantes como personas.
- [ ] Las nacionalidades disponibles están vinculadas a las personas mediante `nacionalidad`.
- [ ] Los datos desconocidos se manejan según la regla acordada en HU0.2 y quedan documentados, sin inventar información.
- [ ] El seed se ejecuta sin errores sobre una base migrada y no genera duplicados indebidos de personas o elencos.

### HU0.7 — Cargar presentaciones, premios, colaboraciones y enlaces a YouTube

**Como** curador de datos, **quiero** cargar las presentaciones de humor de la edición elegida con sus premios, colaboradores y enlaces a YouTube, **para** que la base contenga el núcleo real que consultará el catálogo.

**Criterios de aceptación:**

- [ ] Están cargadas todas las presentaciones de humor identificadas de la edición elegida; la cantidad coincide con el inventario/fuente registrada.
- [ ] Cada presentación tiene fecha, edición, elenco de humor y elenco animador asociados, además de los campos disponibles (duración, completada, observación, estado de videoregistro).
- [ ] Los premios obtenidos se registran en `presentacion_galardon` con la cantidad correcta; las presentaciones sin premio no inventan registros.
- [ ] Los colaboradores (bandejero, humorista invitado, artista invitado, etc.) se registran en `colaboracion` cuando corresponde.
- [ ] Los enlaces a YouTube existen cuando fueron encontrados (preferentemente del canal oficial) y usan la representación decidida en HU0.2; si no hay enlace, queda registrado como faltante sin inventar URL.
- [ ] El seed se ejecuta sin errores sobre la base con catálogos y elencos cargados, y las fuentes de datos quedan documentadas.

### HU0.8 — Escribir y ejecutar consultas de verificación con JOINs

**Como** estudiante, **quiero** práctica con consultas SQL que integren las tablas cargadas y las guarden como verificación, **para** comprobar que los datos se relacionan correctamente y demostrar el manejo de JOINs.

**Criterios de aceptación:**

- [ ] Existe un archivo de consultas de verificación versionado en el repositorio (por ejemplo, en `app/esquema_db/` o `docs/`) con su propósito documentado.
- [ ] Hay consultas que recuperan, para una presentación: edición/festival y fecha, elenco de humor e integrantes, animador(es) e integrantes, premios y enlaces a YouTube.
- [ ] Las consultas usan JOINs adecuados (incluyendo `LEFT JOIN` cuando un dato opcional puede no existir, como premio o enlace).
- [ ] Cada consulta se ejecuta correctamente sobre la base cargada y devuelve los resultados reales esperados.
- [ ] Los resultados de verificación quedan registrados (documento, salida o captura) para referencia del cierre del sprint.

### HU0.9 — Documentar el modelo, las decisiones y las fuentes

**Como** autor del proyecto, **quiero** actualizar la documentación y el diagrama con el esquema realmente ejecutado y con las fuentes de datos, **para** que cualquier persona o IA pueda entender y continuar el trabajo sin ambigüedades.

**Criterios de aceptación:**

- [ ] El diagrama y/o diccionario de datos reflejan el esquema realmente ejecutado y distinguen las tablas incluidas en el Sprint 0 de las diferidas.
- [ ] Las decisiones de modelado y nomenclatura del sprint quedan integradas en la sección de decisiones de `BRIEF.md` (D-xx) además de la sección **Decisiones de Sprint** de este documento.
- [ ] Las fuentes de datos de la edición cargada y los criterios de curaduría aplicados quedan registrados en `docs/`.
- [ ] La documentación es coherente con los archivos SQL reales y con la estructura de `app/esquema_db/`.
- [ ] `BRIEF.md` queda actualizado en lo que corresponda (versión/estado, estructura, decisiones).

### HU0.10 — Documentar la reconstrucción desde cero y validarla

**Como** desarrollador, **quiero** documentar y probar en el README el procedimiento para aplicar migraciones y seeds desde cero, **para** garantizar que la base es reproducible únicamente con el repositorio y las credenciales.

**Criterios de aceptación:**

- [ ] El README describe requisitos, configuración de `.env` y el orden exacto para ejecutar migraciones y seeds.
- [ ] Se realizó una prueba de reconstrucción desde un esquema limpio siguiendo solo el README y los archivos del repositorio, sin pasos manuales no documentados.
- [ ] Tras la reconstrucción, las consultas de verificación de HU0.8 devuelven los mismos resultados esperados.
- [ ] No hay credenciales, secretos ni datos temporales versionados.
- [ ] Los archivos SQL y el README tienen la nomenclatura y el orden definidos en HU0.2.

### HU0.11 — Cerrar el sprint y preparar el push de la rama

**Como** autor del proyecto, **quiero** verificar todos los criterios del Hito 0, actualizar pendientes y preparar el push de la rama `primer entregable`, **para** cerrar formalmente el Sprint 0 y avanzar al siguiente hito con una entrega funcional confirmada.

**Criterios de aceptación:**

- [ ] Todos los criterios de aceptación de las historias HU0.1–HU0.10 están marcados.
- [ ] Todos los criterios de aceptación del Hito 0 (sección 1) están verificados.
- [ ] **Decisiones de Sprint** está volcado en `BRIEF.md` y **Notas del sprint** contiene pendientes e ideas para los siguientes sprints.
- [ ] El árbol de trabajo está limpio (sin archivos temporales ni secretos sin versionar) y los commits locales están ordenados.
- [ ] La rama `primer entregable` está lista para push; el autor confirma y realiza el push a GitHub (requisito para avanzar al Sprint 1).
- [ ] La cabecera de este documento queda con estado **Cerrado** y fecha de cierre.

---

## 3. Decisiones de Sprint

> Aquí se registran las decisiones tomadas durante el Sprint 0. Al cerrar el sprint, las decisiones relevantes se integran en la sección de decisiones de `BRIEF.md`.

| Fecha | Código | Decisión | Motivo / impacto | Historia relacionada |
|---|---|---|---|---|
| — | — | *Sin decisiones registradas todavía en este sprint.* | — | — |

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
- [ ] `separacion` / `num_separacion`: incluida o diferida según HU0.2; evaluar si aporta al catálogo cuando corresponda.
- [ ] Calificación de animadores y rol en `integrante_elenco_humor`: ideas futuras anotadas en D-15 y D-16.

**Ideas o pendientes surgidos durante el sprint:**

- — *Sin registros todavía.*
