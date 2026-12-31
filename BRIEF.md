# Brief del proyecto — Humor Chile

> **Estado:** versión 1.4 (29-12-2026). Hito 0 / Sprint 0 cerrado con las decisiones, el esquema ejecutado y la prueba de reconstrucción documentados.
> **Fuente:** conversación de kickoff, diagrama conceptual v2.0 y el esquema SQL ejecutado en `app/esquema_db/`. El documento borrador `.docx` fue descartado y no forma parte del proyecto; el SQL versionado y el diagrama del Sprint 0 son la guía del modelo.
> **Uso:** documento de referencia para el desarrollo y para cualquier IA o colaborador que trabaje en el proyecto. Se actualiza a medida que se toman decisiones.

> **Documentación de apoyo del Sprint 0:** `documentacion/04_modelo_datos_sprint0.md` (esquema, diagrama y diccionario), `documentacion/05_fuentes_y_curaduria.md` (fuentes y criterios), `documentacion/02_configuracion_supabase.md` (conexión y ejecución SQL) y `documentacion/03_verificacion_sprint0.md` (consultas y resultados).

---

## 1. Identificación del proyecto

| Campo | Valor |
|---|---|
| **Nombre** | Humor Chile |
| **Tipo** | Proyecto personal de desarrollo web y base de datos |
| **Autor** | Estudiante de Ingeniería en Informática (ingresa a tercer semestre) |
| **Naturaleza** | Sin fines de lucro, sin monetización; proyecto de portafolio y aprendizaje |
| **Plazo** | Sin fecha límite. Trabajo pausado, foco estimado durante 2027 |

**Descripción breve:** base de datos y aplicación web sobre las **rutinas de humor** y los **artistas/elencos** del **Festival Internacional de la Canción de Viña del Mar** y, más adelante, del **Festival del Huaso de Olmué**. Permite consultar presentaciones, elencos, participantes, animadores y premios; más adelante permitirá registrar usuarios y calificar rutinas y artistas, y coleccionar frases célebres.

**Objetivo final del desarrollo:** construir un catálogo web limpio, funcional y mantenible que centralice la información de las rutinas de humor de los principales festivales de Chile, con una base de datos relacional sólida y una API/backend de arquitectura limpia (DDD + hexagonal emergente) sobre PostgreSQL en Supabase.

**Objetivo personal:**

- Aprender cómo se construye un proyecto web "de verdad": modelado de datos, migraciones, backend, frontend, despliegue, trabajo incremental y documentación.
- Desarrollar un proyecto de portafolio terminado y mostrable, aunque se avance por etapas.
- Practicar diseño de software y arquitectura de forma natural, sin sobre-ingeniería.
- Dejar documentado cada paso y decisión, con apoyo de diagramas.

---

## 2. Público y justificación

**Público objetivo:** público general interesado en el humor chileno y en los festivales de Viña del Mar y Olmué (seguidores de comediantes, investigadores de la televisión/archivo, curiosos, estudiantes de periodismo o comunicación); usuarios registrados que quieran calificar rutinas y elencos; en el futuro, usuarios que aporten datos, frases o reportes.

**Justificación:** no existe una fuente centralizada, ordenada y dedicada a las rutinas de humor de estos festivales. La información está dispersa en Wikipedia, notas de prensa, videos de YouTube y registros incompletos. Este proyecto busca **llenar ese espacio** con una base acotada, confiable y consultable.

**Modelo de inspiración:** la funcionalidad y simplicidad visual de **Cagematch.net** y la antigua **Filmaffinity**, pero aplicadas a un dominio mucho más acotado que IMDb. No se busca ser IMDb: no se alojará multimedia ni imágenes con derechos.

---

## 3. Mensaje y estilo

- **Limpio, práctico, útil y simple.**
- **Tono formal, informativo y sobrio.**
- Sitio **pulcro, informativo**, sin exceso de contenido multimedia.
- Información primero: fichas, tablas, listas y enlaces; sin adornos innecesarios.
- Se permiten **enlaces a las rutinas alojadas en YouTube** (idealmente del canal oficial del festival), sin alojar el material.
- Respeto a derechos de autor: **sin imágenes ni videos propios**; solo datos fácticos y enlaces. Si se usan datos de fuentes como Wikipedia, respetar su licencia (CC BY-SA) y citar la fuente.

---

## 4. Alcance

El proyecto se construye en **entregas funcionales incrementales**, en este orden:

1. **Versión de solo lectura (pública, sin cuentas):** catálogo de presentaciones, elencos, personas, animadores, premios, ediciones y enlaces a YouTube. Carga de datos mediante SQL/seed (sin panel de administración en la primera versión). Primer alcance de datos: **Festival de Viña de la llamada década 2023–2027** (a la fecha de este brief, la edición 2027 aún no se realiza; se incorporará cuando exista).
2. **Versión con usuarios:** registro/inicio de sesión, perfiles, calificación de presentaciones y elencos, comentarios, rankings y sugerencias/aportes con moderación.
3. **Frases célebres:** registro de frases asociadas a presentaciones, con calificación/votación.
4. **Más festivales:** incorporación del **Festival del Huaso de Olmué**, manteniendo el modelo común.
5. **Evolución del catálogo:** ampliación hacia ediciones anteriores de Viña (1990 en adelante es más viable; décadas del 60, 70 y 80 son más difíciles y quedan para más adelante) y cobertura más fina de datos.

**Fuera de alcance inmediato:** alojamiento propio de imágenes, audios o videos; monetización; aplicación móvil nativa; administración avanzada de contenido. La primera versión puede publicarse con las funciones mínimas necesarias.

---

## 5. Herramientas

### 5.1 Versión de solo lectura (Hitos 0–2)

| Herramienta | Uso | Notas |
|---|---|---|
| **PostgreSQL (Supabase, plan gratuito)** | Base de datos y migraciones SQL | Proyecto free: ~500 MB; se pausa tras inactividad prolongada; sin backups automáticos → `pg_dump` periódico a Google Drive del proyecto (D-24). |
| **SQL versionado en `app/esquema_db/`** | Migraciones, datos semilla y consultas de verificación | Archivos numerados y ejecutados en orden ascendente (D-26); la base debe poder reconstruirse desde cero. Las consultas de verificación no son migración. |
| **Python + FastAPI** | Backend y API | El autor ya conoce Python. |
| **Jinja2 + HTML + CSS** | Sitio web renderizado en servidor | JS mínimo; la mayor parte visual es HTML/CSS. **HTMX** admitido como mejora progresiva opcional (CDN, sin build step) cuando exista un caso de uso concreto (D-22). |
| **Git + GitHub** | Control de versiones, issues y documentación | Commits pequeños; backlog en issues/Projects. |
| **Hosting gratuito para la app** | Despliegue público | Render Free o alternativa gratuita similar (se duerme tras inactividad). Incluir aviso/banner de arranque en frío (D-23). |
| **Dominio propio** | Opcional | ~10–15 USD/año; innecesario al inicio. |

### 5.2 Se agregará al integrar usuarios (Hito 3 en adelante)

| Herramienta | Uso |
|---|---|
| **Supabase Auth** | Registro, inicio de sesión y gestión de usuarios. No almacenar contraseñas manualmente. |
| **Row Level Security (RLS)** | Políticas de acceso por usuario/rol (calificaciones, edición/borrado de lo propio, perfiles). |
| **Tabla de perfil** | Datos públicos/opcionales del usuario vinculada a `auth.users`. |
| **Supabase Storage** | Solo si en el futuro se decide alojar algún recurso propio; no es necesario al inicio. |

---

## 6. Hitos del desarrollo

> Cada hito tendrá su propio **sprint** con una lista de **historias de usuario ordenadas** y **criterios de aceptación en formato checklist**. Esa lista se define al iniciar cada hito, empezando por el Hito 0. Los hitos siguientes son indicativos y podrán ajustarse.

### Hito 0 — Datos y esquema mínimo

**Estado:** completado — Sprint 0 cerrado el 29-12-2026 (`documentacion/01_bl_sprint0.md`).

**Descripción:** refinar el boceto SQL actual y construir un subconjunto ejecutable del esquema en Supabase, con una edición del Festival de Viña cargada a mano (datos reales). Foco de aprendizaje: migraciones, DDL, consultas con JOINs. Se excluyen por ahora las tablas de usuarios, calificaciones, sugerencias y frases.

**Criterios de aceptación generales:**

- [ok ] Las migraciones del subconjunto mínimo están versionadas en el repositorio (carpeta de esquema SQL dentro de `app/`).
- [ok ] El esquema mínimo se aplica sin errores en un proyecto Supabase desde cero.
- [ok ] Una edición del Festival de Viña (de 2023–2027) está cargada con datos reales mínimos: presentaciones, elencos, integrantes, animador(es), premios y enlaces a YouTube cuando existan.
- [ok ] Existen consultas de verificación (JOINs) documentadas que recuperan una presentación con su elenco, integrantes, premios, animador y enlace.
- [ok ] Las decisiones de modelado tomadas o corregidas durante el hito quedan documentadas.
- [ok ] Se definió y documentó la nomenclatura del repositorio (carpetas, archivos SQL, formato de llaves de edición).

### Hito 1 — Catálogo de solo lectura (MVP)

**Descripción:** primera versión pública y desplegada del sitio: navegación de solo lectura desde una edición hasta el detalle de cada presentación, sin registro de usuarios ni calificaciones.

**Criterios de aceptación generales:**

- [ok] Un visitante anónimo puede navegar desde la portada/listado de ediciones hasta las presentaciones y al detalle de cada una sin iniciar sesión.
- [ok] El detalle de presentación muestra fecha, elenco, integrantes, animador(es), premios/participaciones destacadas y enlace(s) a YouTube si existen.
- [ ] Se distinguen visualmente personas, elencos y animadores según el modelo.
- [ ] La aplicación está desplegada en una URL pública y funciona con datos reales.
- [ ] La carga inicial muestra un aviso visible o loader amigable sobre el servidor gratuito y su posible demora de ~40 s al despertar (D-23).
- [ ] El diseño es pulcro, informativo y legible, alineado con el estilo definido.
- [ ] El proyecto se puede ejecutar y desplegar siguiendo el README.

### Hito 2 — Cobertura y consulta

**Descripción:** ampliar la carga de datos a la década 2023–2027 de Viña del Mar y agregar herramientas de búsqueda y filtrado.

**Criterios de aceptación generales:**

- [ ] Las ediciones disponibles del período 2023–2027 están cargadas y navegables.
- [ ] Existen búsqueda y/o filtros básicos (por edición, elenco, persona, premio, etc.) que devuelven resultados correctos.
- [ ] La carga de datos es reproducible desde el repositorio (migraciones/seed).
- [ ] Las fuentes de datos y criterios de curaduría quedan documentados.
- [ ] La navegación sigue siendo simple y el sitio mantiene el estilo definido.

### Hito 3 — Cuentas y calificaciones

**Descripción:** incorporar registro e inicio de sesión con Supabase Auth, perfiles de usuario, calificación de presentaciones y de elencos, comentarios y reglas básicas de convivencia/moderación.

**Criterios de aceptación generales:**

- [ ] Un usuario puede registrarse, iniciar sesión y cerrar sesión.
- [ ] El sitio sigue siendo consultable sin cuenta; las acciones de calificar/comentar requieren sesión.
- [ ] Un usuario puede calificar una presentación (escala de −3 a +3, con 0 como neutro) y un elenco de forma independiente, con un solo voto por usuario y objetivo.
- [ ] El usuario puede editar o eliminar su propia calificación/comentario; no puede modificar la de otros.
- [ ] Las políticas de seguridad (RLS) impiden accesos y modificaciones no autorizadas.
- [ ] Existe un manejo mínimo de reportes/moderación y de contenido visible.

### Hito 4 — Rankings, frases, Olmué y aportes

**Descripción:** rankings construidos a partir de las calificaciones; registro y votación de frases célebres asociadas a presentaciones; incorporación del Festival del Huaso de Olmué; sugerencias/aportes de usuarios con estados.

**Criterios de aceptación generales:**

- [ ] Los rankings se calculan con datos reales y muestran su criterio de orden de forma comprensible.
- [ ] Las frases célebres se asocian a una presentación y pueden ser votadas/calificadas por usuarios.
- [ ] El modelo admite el Festival del Huaso de Olmué y al menos una edición suya es navegable en el sitio.
- [ ] Existe un canal de sugerencias/aportes con estados y una forma básica de revisión por administración.
- [ ] El sitio mantiene el estilo, la sencillez y la documentación actualizada.

---

## 7. Metodologías de trabajo

- **Entregas incrementales y funcionales (FDD):** cada hito deja algo concreto que funciona y se puede mostrar.
- **Solo lo necesario en el momento:** no se construye funcionalidad ni abstracciones para requisitos futuros; el código crece de forma natural, limpia, poco acoplada, mantenible y escalable, pero aterrizada y justa.
- **Una tarea a la vez:** no se avanza en una tarea mientras no se termine la que toca, salvo decisión expresa del autor.
- **Planificación por hitos y sprints:** cada hito tiene su sprint con historias de usuario ordenadas y criterios de aceptación en formato checklist. La lista se define hito tras hito, comenzando por el **Hito 0**.
- **Documentación continua:** diagramas, decisiones y cambios quedan registrados en el repositorio.
- **Revisión y aprendizaje:** el autor irá definiendo la arquitectura; el avance es pausado y consciente.
- **Definición de terminado (DoD) sugerida para cada historia:** código funcionando según sus criterios de aceptación, documentación mínima actualizada y sin tareas pendientes que invadan el siguiente hito.

---

## 8. Decisiones de diseño

> Cualquier IA o colaborador debe leer y respetar estas decisiones antes de proponer cambios.

### 8.1 Decisiones confirmadas

| # | Decisión | Detalle / implicancia |
|---|---|---|
| D-01 | **`presentacion` es la tabla estrella** | Es el núcleo de la web. El resto del modelo se organiza alrededor de la presentación. |
| D-02 | **Distinción entre `persona` y `elenco`** | Quien sube al escenario siempre es un **elenco**. Una presentación individual es un elenco de una sola persona. Una persona puede actuar sola, con personajes distintos, en elenco o como colaborador/a. Los animadores también se modelan como elenco (`elenco_animador`) y sus integrantes son personas. |
| D-03 | **PostgreSQL en Supabase** | Base pensada para Supabase; aprovechar los servicios que ofrece la plataforma (Auth, RLS, etc.). |
| D-04 | **Doble semántica de calificación** | `calificacion_elenco` evalúa al humorista/elenco en general (p. ej., Luis Slimming, Dinamita Show, Fusión Humor, Coco Legrand). `calificacion_presentacion` evalúa una presentación específica (cada presentación de Coco Legrand en Viña puede ser calificada de forma independiente). Son votos independientes. **Toda la funcionalidad de calificaciones queda fuera de la primera fase (solo lectura).** |
| D-05 | **Estilo del sitio** | Pulcro, informativo, simple, tono formal; sin multimedia propia; enlaces a YouTube; inspirado en Cagematch.net y la antigua Filmaffinity; explícitamente **no** un IMDb. |
| D-06 | **Proyecto personal sin monetización** | No hay objetivo comercial ni fecha límite. El valor está en el aprendizaje, el aporte y el portafolio. |
| D-07 | **Alcance inicial** | Primero Viña del Mar (datos de la década 2023–2027) en una versión de **solo lectura, sin cuentas ni calificaciones**; luego usuarios/calificaciones; después frases y Olmué. Las décadas 1960–1980 quedan para más adelante por dificultad de datos. |
| D-08 | **Arquitectura emergente** | El autor definirá la arquitectura. Se desea DDD + arquitectura hexagonal (interfaces/adaptadores, interior limpio), pero sin sobre-ingeniería: las abstracciones aparecen solo cuando el caso de uso las justifica. |
| D-09 | **Estructura del repositorio** | En la raíz, carpeta `app/` con todo el código del desarrollo. Fuera de `app/`: archivos de soporte (entorno virtual, `.gitignore`, `README`, documentación, etc.). Dentro de `app/`: `src/` (solo código), carpeta(s) de tests (si se usan), carpeta `esquema_db/` para el esquema SQL y el `main`/iniciador de la app web. |
| D-10 | **Método de trabajo** | Entregas incrementales y funcionales; solo lo necesario; una tarea a la vez; sprints por hito con historias de usuario y checklists de aceptación definidos hito a hito desde el Hito 0. |
| D-11 | **Rol pedagógico de la IA** | El autor es estudiante; la IA debe enseñar, explicar el porqué, justificar decisiones y responder dudas sin asumir conocimiento avanzado. El autor hará preguntas constantemente. |
| D-12 | **Documentación y diagramas** | Al autor le gustan los diagramas y documentar todo; deben mantenerse actualizados y son parte del valor del proyecto. |
| D-13 | **Curaduría de datos y fuentes** | El autor ya está recopilando datos. Desde los 90 en adelante es más fácil; desde 2000 casi todas las rutinas están en el canal oficial de YouTube; 60–80 es más difícil. Citar fuentes y respetar licencias. |
| D-14 | **Número de separación** | Se mantiene `num_separacion` en `separacion` por ahora ("la tercera vez que se separó Dinamita Show" es más memorable que el año). Se evaluará más adelante si resulta subutilizado. |
| D-15 | **Calificación de animadores** | Fuera de alcance por ahora. El modelo ya lo permitiría; sería una de las primeras actualizaciones si el proyecto se consolida. |
| D-16 | **Ideas futuras anotadas** | Agregar rol en `integrante_elenco_humor`; convertir `ENUM` en tablas si la necesidad aparece; tablas incompletas de recursos multimedia y frases se abordarán en su hito. |
| D-17 | **Autenticación con Supabase Auth** | Los usuarios se gestionan con Supabase Auth; tabla de perfil vinculada a `auth.users`. No se guarda `contrasena_hash` manualmente. Aplica desde el Hito 3. |
| D-18 | **Escala de calificación** | Escala de **−3 a +3**, con **0 como neutro** (seis niveles con valencia más el neutro). Reemplaza la escala 1–7 del boceto SQL. Aplica desde el Hito 3. |
| D-19 | **Llave primaria de `edicion_festival`** | `id_edicion_festival` es `varchar(7)` asignado manualmente con un código de edición (p. ej. `FVM2026`, `OLM055`), no autoincremental, porque las ediciones pueden cargarse en cualquier orden. Las FK que la referencian usan el mismo tipo (`presentacion.id_edicion_festival`). |
| D-20 | **Carpeta del esquema SQL** | Se llama `app/esquema_db/`. |
| D-21 | **Fuentes de verdad del modelo** | El esquema SQL y el diagrama conceptual son la guía. El `.docx` era un borrador descartado y no forma parte del proyecto. |
| D-22 | **Frontend de la v1** | FastAPI sirviendo HTML con Jinja2 y CSS, con JS mínimo. **HTMX** se admite como mejora progresiva opcional (carga por CDN, sin build step) cuando un caso de uso concreto lo justifique (p. ej., búsqueda/filtros en Hito 2 o calificaciones en Hito 3); no se agrega por defecto en el Hito 0/1. |
| D-23 | **Hosting y aviso de arranque en frío** | Render Free o alternativa gratuita similar, reevaluando condiciones vigentes al desplegar. Se muestra un aviso visible (banner pequeño o loader amigable) durante la carga inicial: «Nota: Esta demo está en un servidor gratuito. Puede tardar unos 40 segundos en despertar si no ha recibido visitas recientes. ¡Gracias por la paciencia!». |
| D-24 | **Backups** | `pg_dump` periódico, versionado/guardado fuera de Supabase Free, en un Google Drive de la cuenta de correo que se creará para las cuentas del proyecto. |
| D-25 | **Esquema mínimo ejecutado en el Hito 0** | Se crearon y cargaron **13 tablas** y **4 enums** en Supabase: `festival`, `edicion_festival`, `pais`, `persona`, `nacionalidad`, `elenco_humor`, `integrante_elenco_humor`, `elenco_animador`, `integrante_elenco_animador`, `galardon`, `presentacion`, `presentacion_galardon` y `colaboracion`. Quedan diferidas las tablas de usuarios, calificaciones, sugerencias, `separacion`, frases y multimedia. Se aplica **nulabilidad flexible** hasta después del Hito 2 (solo PK y FK estructurales `NOT NULL`), y se corrigieron FKs de `presentacion_galardon`, el `CHECK (cantidad_galardon > 0)` y la eliminación de `uq_nacionalidad`. El detalle está en `documentacion/04_modelo_datos_sprint0.md` (DS-01 a DS-09). |
| D-26 | **Nomenclatura y orden de ejecución del SQL** | En `app/esquema_db/` los archivos numerados se ejecutan en orden ascendente: `001_esquema_minimo.sql` (DDL), `002_ajuste_enum_genero.sql` (migración del enum), `003_seed_catalogos_base.sql`, `004_seed_personas_elencos.sql` y `005_seed_presentaciones.sql` (seeds). Los cambios posteriores al esquema empiezan en `006_...`; los archivos ya aplicados no se editan. `consultas_verificacion.sql` no lleva numeración de migración, es de solo lectura y no modifica la base. `documentacion/previos/` es referencia histórica y no se ejecuta. En el Sprint 0 el SQL se ejecutó desde el SQL Editor de Supabase (DS-07, DS-10, DS-12, DS-08). |
| D-27 | **Catálogo de género** | `genero_enum` queda con los valores `Masculino`, `Femenino` y `Divergencias`; se eliminó `Ninguno de los anteriores` mediante la migración `002_ajuste_enum_genero.sql`. El Excel fuente se normalizó (`Maculino` → `Masculino`, `Divergencia` → `Divergencias`, `publico` → `Publico`, espacios y typos menores) (DS-11). |
| D-28 | **Campos especiales de `presentacion`** | `url_youtube text` nullable con un enlace principal por presentación; `completada boolean DEFAULT TRUE` donde `false` significa rutina no completada o interrumpida por cualquier causa, con detalle en `observacion`; `duracion interval` tomada del registro oficial de YouTube; `videoregistro` y `participacion_animador` con sus enums/booleanos según la fuente (DS-04, DS-05, DS-13, DS-17). |
| D-29 | **Fuentes y criterios de curaduría** | `documentacion/datos/datos_fuente_humor_chile.xlsx` es la base editable de datos; las URLs de la hoja `Fuente` son fuentes globales de referencia. No se inventa información: lo no respaldado queda `NULL` o no se inserta y se deriva a `datos_por_confirmar.xlsx`. La carga inicial cubre `FVM2026` y `FVM2025` (12 presentaciones, 21 premios, 12 personas/elencos individuales y un elenco de animadores compartido); los premios, duraciones y observaciones se toman del Excel. El detalle está en `documentacion/05_fuentes_y_curaduria.md` (DS-13 a DS-15, DS-17). |
| D-30 | **Datos pendientes centralizados** | `documentacion/datos/datos_por_confirmar.xlsx` (hoja `Por_confirmar`) registra los datos faltantes o provisionales para investigarlos después: `festival.dia_inicio`, nacimiento de Pam Pam, nombre artístico y apellido de George Harris, fuente faltante de Rodrigo Villegas, fechas provisionales de `integrante_elenco_humor.fecha_inicio`, observación faltante de George Harris y posibles colaboraciones (DS-16). |

| D-31 | **Prueba de reconstrucción desde cero** | La reconstrucción del Sprint 0 se validó en un PostgreSQL local limpio (`humor_chile_prueba`, versión 18.4) administrado con pgAdmin 4, porque el plan Free de Supabase no permitía un segundo proyecto. El `README.md` documenta también las alternativas con `psql` y con Neon. El esquema es PostgreSQL estándar y no depende de funciones exclusivas de Supabase. | El esquema se reconstruye solo con los archivos de `app/esquema_db/` y las consultas de verificación devuelven los mismos resultados que en Supabase (`documentacion/06_prueba_reconstruccion.md`, DS-18). |

### 8.2 Decisiones propuestas, pendientes de confirmación

Ninguna por ahora. Las próximas decisiones se registrarán cuando corresponda.

---

## 9. Estructura del repositorio (según D-09 y D-26)

```
Humor_Chile/
├── .gitignore
├── .env.example              ← plantilla de configuración (sin credenciales)
├── README.md
├── BRIEF.md                  ← este documento
├── requirements.txt / requirements-dev.txt
├── documentacion/
│   ├── 01_bl_sprint0.md
│   ├── 02_configuracion_supabase.md
│   ├── 03_verificacion_sprint0.md
│   ├── 04_modelo_datos_sprint0.md
│   ├── 05_fuentes_y_curaduria.md
│   ├── 06_prueba_reconstruccion.md
│   ├── datos/
│   │   ├── datos_fuente_humor_chile.xlsx
│   │   └── datos_por_confirmar.xlsx
│   └── previos/              ← referencia histórica; no se ejecuta ni se usa como fuente de carga
├── <entorno virtual>/        ← p. ej. venv/ o .venv/ (ignorado por Git)
└── app/
    ├── main.py               ← iniciador de la app web
    ├── src/                  ← solo código fuente (se desarrollará en hitos siguientes)
    ├── tests/                ← si se usan
    └── esquema_db/           ← esquema SQL: migraciones, seeds y consultas de verificación
        ├── 001_esquema_minimo.sql
        ├── 002_ajuste_enum_genero.sql
        ├── 003_seed_catalogos_base.sql
        ├── 004_seed_personas_elencos.sql
        ├── 005_seed_presentaciones.sql
        └── consultas_verificacion.sql
```

> La nomenclatura y el orden de ejecución de `app/esquema_db/` ya están definidos (D-26). `.env` existe solo en local y está ignorado por Git.

---

## 10. Rol de la IA y reglas de convivencia con el proyecto

- El autor es **estudiante**; la IA debe actuar como **profesor/guía**: explicar conceptos, justificar recomendaciones y enseñar mientras ayuda.
- No avanzar en tareas de hitos futuros ni proponer reescrituras prematuras.
- Ante dudas o contradicciones, preguntar antes de asumir.
- Respetar la arquitectura definida por el autor y proponer cambios con argumentos.
- Mantener la documentación actualizada cuando se tomen decisiones.
- Recordar las limitaciones del plan gratuito de Supabase (pausa por inactividad, sin backups automáticos) y ayudar a mitigarlas.

---

## 11. Supuestos, observaciones y preguntas abiertas

1. **Boceto SQL:** el archivo `SQL_codigo_.sql` fue un borrador descartado como fuente de verdad. El esquema realmente ejecutado en el Hito 0 es el de `app/esquema_db/` (`001_esquema_minimo.sql` y `002_ajuste_enum_genero.sql`), documentado en `documentacion/04_modelo_datos_sprint0.md`; los bocetos e imágenes anteriores quedan solo en `documentacion/previos/`.
2. **Escala de calificación en el SQL:** el boceto aún usa checks de 1–7 (con typos); al implementar el Hito 3 deberá reflejar la escala −3 a +3. Las tablas de calificaciones no se tocan en la primera fase.
3. **Horizonte de datos:** "década 2023–2027"; a diciembre de 2026 la edición 2027 no se ha realizado. Se cargará cuando exista.
4. **Tablas de usuarios en el modelo:** el boceto incluye `usuario`, `calificacion_*`, `sugerencia`. No se implementan hasta el Hito 3; el modelo de usuario deberá adaptarse a Supabase Auth (`auth.users` + perfil).
5. **`calificacion_elenco` vs `calificacion_presentacion`:** confirmado que son independientes; conviene documentar cómo se agregan en rankings cuando llegue el Hito 3.
6. **Nomenclatura de archivos y migraciones** dentro de `app/esquema_db/`: definida en D-26 y aplicada en el Sprint 0 (archivos numerados en orden ascendente, cambios futuros desde `006_...`, `consultas_verificacion.sql` de solo lectura).
7. **HTMX:** admitido como mejora progresiva opcional (D-22); no se incluye por defecto en los Hitos 0–1 hasta que exista un caso de uso concreto que lo justifique.

---

*Fin del brief. Toda modificación relevante debe reflejarse en este documento y en la documentación del repositorio.*
