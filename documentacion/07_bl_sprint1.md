# 07 — Sprint 1: Catálogo de solo lectura (MVP)

| Campo | Valor |
|---|---|
| **Proyecto** | Humor Chile |
| **Hito asociado** | Hito 1 — Catálogo de solo lectura (MVP) |
| **Sprint** | Sprint 1 |
| **Rama de trabajo** | `primer entregable` |
| **Estado** | En progreso |
| **Fecha de inicio** | 31-12-2026 |
| **Fecha de cierre** | — |
| **Documento base** | `BRIEF.md` |

---

## 1. Sprint Goal

**Objetivo del sprint:** construir y publicar la primera versión pública de **solo lectura** de Humor Chile con FastAPI + Jinja2 + HTML/CSS, que permita navegar desde el listado de ediciones hasta el detalle de cada presentación, usando los datos reales de `FVM2026` y `FVM2025` cargados en Supabase.

**Descripción del hito (según `BRIEF.md`):** primera versión pública y desplegada del sitio: navegación de solo lectura desde una edición hasta el detalle de cada presentación, sin registro de usuarios ni calificaciones.

**Fuera de alcance del Sprint 1:**

- Registro, inicio de sesión, perfiles, Supabase Auth y RLS.
- Calificaciones, comentarios, rankings y sugerencias/aportes.
- Frases célebres y Festival del Huaso de Olmué.
- Panel de administración o edición de datos desde la web (los datos se cargan con SQL/seed).
- Tablas o migraciones nuevas que no sean estrictamente necesarias para corregir un problema real del MVP.
- Multimedia propia, alojamiento de imágenes/videos o integración con API de YouTube (solo enlaces).
- Aplicación móvil nativa, SPA, framework de JavaScript o build step (D-22).
- HTMX: solo se evaluará si aparece un caso de uso concreto que lo justifique (D-22).
- Automatización de backups o tareas de operación no necesarias para publicar el MVP.

### Criterios de aceptación del hito (desde `BRIEF.md`)

- [ ] Un visitante anónimo puede navegar desde la portada/listado de ediciones hasta las presentaciones y al detalle de cada una sin iniciar sesión.
- [ ] El detalle de presentación muestra fecha, elenco, integrantes, animador(es), premios/participaciones destacadas y enlace(s) a YouTube si existen.
- [ ] Se distinguen visualmente personas, elencos y animadores según el modelo.
- [ ] La aplicación está desplegada en una URL pública y funciona con datos reales.
- [ ] La carga inicial muestra un aviso visible o loader amigable sobre el servidor gratuito y su posible demora de ~40 s al despertar (D-23).
- [ ] El diseño es pulcro, informativo y legible, alineado con el estilo definido.
- [ ] El proyecto se puede ejecutar y desplegar siguiendo el README.

---

## 2. Backlog del Sprint 1

> Las historias están ordenadas en secuencia lógica de desarrollo. Cada una debe cumplir todos sus criterios de aceptación para considerarse terminada.
>
> **Convención de códigos:** a partir de este sprint las historias usan numeración global `HU01`, `HU02`, … Los siguientes sprints continuarán la secuencia (por ejemplo `HU12`, `HU13`, …) aunque tengan su propio backlog, de modo que cada historia tenga un código único en el proyecto. Las historias del Sprint 0 conservan su código histórico `HU0.x`.

### HU01 — Definir la arquitectura mínima y el arranque local de la app

**Como** desarrollador en formación, **quiero** dejar la estructura mínima de FastAPI + Jinja2 con arranque local documentado, **para** construir las vistas sobre una base clara y sin sobre-ingeniería.

**Criterios de aceptación:**

- [ok] La app vive en `app/` respetando D-09 (`app/main.py` como iniciador, `app/src/` para código fuente, plantillas y estáticos en la ubicación acordada y documentada); no se agregan capas o abstracciones sin un caso de uso concreto.
- [ok] `requirements.txt` incluye solo las dependencias reales usadas por la app (FastAPI, Uvicorn, Jinja2, cliente PostgreSQL, `python-dotenv` u otras necesarias) y no requiere Node ni build step (D-22).
- [ok] La aplicación arranca localmente con un comando documentado y responde en una ruta inicial sin errores.
- [ok] La configuración se lee de variables de entorno: `.env` local con `DATABASE_URL` y `.env.example` actualizado sin valores reales; `.env` sigue ignorado por Git.
- [ok] El `README.md` explica cómo crear el entorno, instalar dependencias y ejecutar la app localmente.
- [ok] No se agregan usuarios, autenticación ni calificaciones.

### HU02 — Implementar la capa de consulta de solo lectura a PostgreSQL

**Como** desarrollador, **quiero** consultar la base PostgreSQL de Supabase en modo solo lectura, **para** alimentar las vistas con las ediciones, presentaciones y detalles reales.

**Criterios de aceptación:**

- [ok] Se elige e implementa un cliente PostgreSQL para Python (por ejemplo `psycopg`) y la conexión usa `DATABASE_URL` desde variables de entorno; las credenciales no aparecen en código, plantillas ni logs.
- [ok] Existen consultas de lectura para obtener: (a) ediciones con sus datos básicos; (b) presentaciones de una edición con fecha, elenco y premios; (c) detalle de una presentación con festival/edición, fecha, elenco de humor e integrantes, animador(es) e integrantes, premios y URL de YouTube.
- [ok] Todas las operaciones de la app son `SELECT` (solo lectura); la aplicación no crea ni modifica tablas, datos ni el esquema.
- [ok] Las consultas se verifican contra la base cargada y devuelven lo esperado para `FVM2026` y `FVM2025` (6 presentaciones por edición, 12 en total).
- [ok] Los valores nulos o ausentes se manejan sin inventar datos (por ejemplo: George Harris sin premios, Pam Pam solo con Gaviota de Plata, observación o URL nullable).
- [ok] Las conexiones se cierran correctamente y los errores de conexión/consulta no exponen credenciales ni trazas internas al visitante.

### HU03 — Implementar la portada con listado de ediciones

**Como** visitante anónimo, **quiero** ver en la portada las ediciones disponibles con sus datos básicos, **para** elegir cuál explorar.

**Criterios de aceptación:**

- [ok] La ruta `/` responde 200 sin iniciar sesión y lista las ediciones cargadas desde la base, ordenadas de la más reciente a la más antigua.
- [ok] Cada edición muestra número/año y fechas de inicio y término disponibles, y enlaza al listado de presentaciones de esa edición.
- [ok] Si no hay ediciones, se muestra un estado vacío claro y comprensible, sin error.
- [ok] La portada usa la plantilla base y el estilo definido, con encabezado del proyecto y navegación mínima.
- [ok] Los datos de las ediciones no están hardcodeados en las plantillas: provienen de la consulta a la base.

### HU04 — Implementar el listado de presentaciones por edición

**Como** visitante anónimo, **quiero** ver las presentaciones de humor de una edición, **para** explorar el catálogo de esa edición.

**Criterios de aceptación:**

- [ok] La ruta `/ediciones/<id_edicion_festival>` (por ejemplo `/ediciones/FVM2026`) muestra la información de la edición y sus presentaciones ordenadas por fecha.
- [ok] Para `FVM2026` y `FVM2025` se muestran las 6 presentaciones correspondientes a cada edición.
- [ok] Cada presentación muestra al menos fecha y elenco de humor, un resumen de premios si existe y un enlace a su detalle.
- [ok] Un identificador de edición inexistente devuelve 404 con una página amigable; una edición sin presentaciones muestra un estado vacío.
- [ok] Hay enlaces para volver a la portada y la navegación es consistente.

### HU05 — Implementar el detalle de la presentación

**Como** visitante anónimo, **quiero** ver la ficha completa de una presentación, **para** conocer su elenco, animadores, premios y enlace al video.

**Criterios de aceptación:**

- [ok] La ruta `/presentaciones/<id_presentacion>` muestra festival/edición, fecha, elenco de humor, integrantes, animador(es) e integrantes, premios obtenidos (o `Sin premios`), observación/estado cuando corresponda y enlace de YouTube si existe.
- [ok] Las 12 presentaciones cargadas son accesibles y muestran sus datos reales; George Harris se muestra sin premios; Pam Pam solo con Gaviota de Plata; Asskha Sumathra y George Harris reflejan `completada = false` y la observación disponible.
- [ok] Si existe participación de animadores o colaboradores registrados, se muestra en el detalle; si no existen, no se inventan datos.
- [ok] Los datos opcionales ausentes se muestran con un texto de reemplazo claro (`Sin premios`, `Enlace no disponible`, etc.), sin `None` ni `NULL` visibles.
- [ok] Los enlaces externos se abren de forma segura (`rel="noopener noreferrer"`) y el enlace de YouTube solo se renderiza si `url_youtube` tiene valor.
- [ok] Un ID inexistente devuelve 404 amigable y hay enlaces para volver a la edición y a la portada.

### HU06 — Aplicar estilos CSS y distinción visual de roles

**Como** visitante, **quiero** una interfaz pulcra, informativa y legible que distinga personas, elencos y animadores, **para** entender rápido la información de cada presentación.

**Criterios de aceptación:**

- [ok] Existe una hoja de estilos CSS estática versionada (sin build step ni framework de JavaScript) con tipografía legible, espaciado, jerarquía visual, enlaces claros y diseño adaptable a pantallas pequeñas.
- [ok] La plantilla base define encabezado, navegación, contenido y pie; todas las páginas la reutilizan.
- [ok] Se distinguen visualmente el **elenco de humor** (y su tipo), las **personas/integrantes**, el **elenco animador** y los **premios** mediante etiquetas, secciones o estilos consistentes.
- [ok] El HTML es semántico y accesible de forma básica: `lang="es"`, títulos jerárquicos, contraste legible y foco visible en enlaces/controles.
- [ok] No se usan imágenes ni videos propios; el estilo es sobrio y coincide con `BRIEF.md`.
- [ok] JavaScript se mantiene al mínimo o no se usa si no es necesario.

### HU07 — Manejar errores, estados vacíos y aviso de arranque en frío

**Como** visitante, **quiero** mensajes claros cuando una página no existe, falta información o el servidor gratuito está despertando, **para** no confundirme durante la navegación.

**Criterios de aceptación:**

- [ok] Existe una página 404 amigable dentro del diseño del sitio para rutas o IDs inexistentes; los errores inesperados no muestran trazas ni detalles internos al visitante.
- [ok] Todas las vistas muestran mensajes o fallbacks para datos opcionales ausentes (sin premios, sin URL, sin observación, sin presentaciones).
- [ok] Todas las páginas incluyen un aviso visible sobre el hosting gratuito y su posible demora de ~40 s al despertar (D-23), sin bloquear el contenido.
- [ok] Las plantillas usan el autoescape de Jinja2 y no insertan HTML o JavaScript sin escapar desde datos de la base.
- [ok] Los logs del servidor no imprimen credenciales ni cadenas de conexión.

### HU08 — Escribir pruebas mínimas y verificar la app con datos reales

**Como** desarrollador, **quiero** pruebas automáticas y una verificación manual de las rutas, **para** asegurar que el MVP funciona antes de desplegarlo.

**Criterios de aceptación:**

- [ok] Existen pruebas versionadas (por ejemplo con `pytest`) para portada, listado por edición y detalle de presentación, incluyendo casos 404 y datos nulos relevantes (George Harris sin premios, Pam Pam solo con Gaviota de Plata).
- [ok] Las pruebas se ejecutan con un comando documentado en el `README.md` y pasan sin errores.
- [ok] Se verifica manualmente el recorrido completo: portada → listado de edición → detalle de cada una de las 12 presentaciones con datos reales de `FVM2026` y `FVM2025`.
- [ok] Las pruebas no dependen de credenciales versionadas ni modifican datos de la base.
- [ok] El README documenta cómo ejecutar las pruebas en local.

### HU09 — Desplegar la aplicación en un hosting gratuito y documentar ejecución y despliegue

**Como** autor del proyecto, **quiero** publicar la app en una URL pública y documentar el proceso, **para** que el catálogo sea accesible y reproducible.

**Criterios de aceptación:**

- [ ] La app se despliega en Render Free (o una alternativa gratuita evaluada y documentada) y queda accesible por URL pública HTTPS.
- [ ] Las variables de entorno necesarias (como `DATABASE_URL`) se configuran como secretos en el panel del hosting y no se versionan.
- [ ] La app desplegada usa la base real de Supabase y funciona el recorrido completo: portada, listado por edición y detalle de presentación.
- [ ] El aviso de arranque en frío es visible en el sitio desplegado (D-23).
- [ ] El repositorio incluye la configuración mínima de despliegue necesaria (por ejemplo `render.yaml`, `Procfile` o comando de inicio) y el `README.md` documenta requisitos, ejecución local, configuración de entorno y despliegue.
- [ ] Se comprueba que no se exponen credenciales, cadenas de conexión ni detalles internos en el despliegue.

### HU10 — Prueba de humo en Linux Mint

**Como** autor del proyecto, **quiero** ejecutar una prueba de humo en Linux Mint al finalizar cada sprint, **para** comprobar que el proyecto funciona en un entorno más cercano al servidor antes de cerrar el trabajo.

> **Práctica fija del proyecto:** esta historia se repetirá al cierre de cada sprint (adaptando el recorrido funcional al alcance del sprint correspondiente), antes de la historia de cierre. En los sprints siguientes conservará la numeración global que le corresponda.

**Criterios de aceptación:**

- [ ] La prueba se realiza en Linux Mint sobre una copia limpia del repositorio, clonada desde GitHub o desde el commit candidato al cierre, sin reutilizar `venv`, `.env` ni archivos ignorados copiados desde Windows.
- [ ] Se registra el commit exacto probado (`git rev-parse --short HEAD`) y las versiones relevantes del entorno Linux (Python, PostgreSQL si aplica y versión de Linux Mint).
- [ ] Se crea un entorno virtual nuevo con Python 3 del sistema y se instalan las dependencias desde cero usando `requirements.txt` y `requirements-dev.txt`, sin errores.
- [ ] Se configura el `.env` local en Linux con las variables necesarias (para el Sprint 1, al menos `DATABASE_URL`), sin versionar credenciales, y se verifica que `.env` sigue ignorado por Git.
- [ ] Se ejecutan las pruebas automáticas con el comando documentado en el `README.md` y pasan sin errores.
- [ ] La aplicación arranca con el comando documentado en el `README.md` y responde correctamente en el puerto local.
- [ ] Se recorre el flujo funcional principal del sprint usando datos reales. En el Sprint 1: portada → listado de una edición → detalle de una presentación con premios, una sin premios (George Harris) y una con datos opcionales/observación (por ejemplo Asskha Sumathra o Pedro Ruminot), verificando también el enlace de YouTube.
- [ ] Se comprueba que no aparezcan fallos específicos de Linux por mayúsculas/minúsculas en rutas, permisos, finales de línea CRLF/LF, codificación UTF-8, variables de entorno o dependencias del sistema.
- [ ] Los pasos del `README.md` funcionan tal cual en Linux, sin pasos manuales ocultos ni ajustes no documentados; si falta alguno, se actualiza el README.
- [ ] El resultado se registra en `documentacion/` (por ejemplo, `08_pruebas_linux.md`) con fecha, commit, comandos ejecutados, resultado, incidencias y correcciones aplicadas.
- [ ] Si la prueba falla, se corrige el problema, se repite la prueba sobre el nuevo commit y se deja constancia antes de cerrar el sprint.
- [ ] No se modifican datos de producción ni se realizan operaciones destructivas sobre la base principal de Supabase; las pruebas contra la base son de solo lectura o usan una base local de prueba.

### HU11 — Cerrar el Sprint 1 y verificar el Hito 1

**Como** autor del proyecto, **quiero** revisar todos los criterios, la documentación y el estado del repositorio al cierre, **para** dejar el MVP listo para avanzar al siguiente hito.

**Criterios de aceptación:**

- [ ] Todos los criterios de aceptación de las historias HU01–HU10 están marcados.
- [ ] Todos los criterios de aceptación del Hito 1 (sección 1) están verificados.
- [ ] La prueba de humo en Linux Mint (HU10) se realizó sobre el commit candidato al cierre, quedó registrada y no tiene fallos abiertos.
- [ ] Las decisiones del sprint están volcadas en `BRIEF.md` y las **Notas del sprint** contienen pendientes e ideas para los siguientes sprints.
- [ ] El `README.md`, la documentación y los diagramas quedan coherentes con la implementación real.
- [ ] La cabecera de este documento queda con estado **Cerrado** y fecha de cierre.
- [ ] El árbol de trabajo queda limpio, sin secretos ni archivos temporales, y la rama está lista para el commit/push del autor.

---

## 3. Decisiones de Sprint

> Las decisiones tomadas durante este sprint se registrarán como **DS-19** en adelante, continuando la numeración global del Sprint 0. Al cerrar el sprint, las decisiones relevantes se integrarán en la sección 8 de `BRIEF.md` (como D-32 en adelante).

### 3.1 Registro de decisiones

| Fecha | Código | Decisión | Motivo / impacto | Historia relacionada |
|---|---|---|---|---|
| 31-12-2026 | DS-19 | Estructura mínima de la app (HU01): `app/main.py` es el iniciador; `app/src/web.py` define la instancia FastAPI, la configuración y las rutas; plantillas Jinja2 en `app/src/templates/` y estáticos en `app/src/static/`; pruebas en `app/tests/`. Arranque local con `uvicorn app.main:app --reload` (recomendado) o `python app/main.py` (alternativa). Dependencias separadas en `requirements.txt` (ejecución) y `requirements-dev.txt` (desarrollo y pruebas). | Ubicación acordada para plantillas y estáticos, arranque local reproducible y dependencias reales separadas; sin capas ni abstracciones adicionales. | HU01 |
| 31-12-2026 | DS-20 | Capa de consulta de solo lectura (HU02): `psycopg` v3 sin ORM en `app/src/db.py`; conexión con `DATABASE_URL` desde `.env`, `connect_timeout=10`, transacciones en modo solo lectura (`read_only = True`) y cierre garantizado de la conexión; consultas parametrizadas; funciones `listar_ediciones()`, `obtener_edicion()`, `listar_presentaciones_por_edicion()` y `obtener_presentacion()`; los errores se convierten en `ErrorBaseDatos` con mensaje seguro y los logs solo registran tipo y `sqlstate`, nunca la cadena de conexión ni el error original. | Cliente más simple posible, lectura garantizada por sesión y sin exposición de credenciales o trazas al visitante. | HU02 |
| 31-12-2026 | DS-21 | Portada de ediciones (HU03): `/` obtiene las ediciones con `listar_ediciones()` (ordenadas por número de edición descendente), muestra número/año, código, rango de fechas y total de presentaciones, con enlace a `/ediciones/<id_edicion_festival>`; incluye estado vacío cuando no hay ediciones. Las fechas se formatean en español en `app/src/formato.py` sin depender del locale del sistema. | Portada alimentada desde la base, sin datos hardcodeados y con formato de fechas portable entre Windows y Linux. | HU03 |
| 31-12-2026 | DS-22 | Listado de presentaciones por edición (HU04): ruta `/ediciones/<id_edicion_festival>` con `obtener_edicion()` y `listar_presentaciones_por_edicion()`; muestra datos de la edición, presentaciones ordenadas por fecha con enlace a `/presentaciones/<id_presentacion>`, tipo de elenco, resumen de premios (`Sin premios` si no hay) y aviso `No completada`; edición inexistente devuelve 404 con plantilla amigable `404.html`; edición sin presentaciones muestra estado vacío. `etiqueta_edicion()` unifica el título de edición entre portada y listado. | Navegación completa portada → edición, con trazabilidad de datos reales y manejo explícito de ausencias. | HU04 |
| 31-12-2026 | DS-23 | Detalle de presentación (HU05): ruta `/presentaciones/<id_presentacion>` con ID recibido como texto, validado como entero positivo de 32 bits y resuelto con `obtener_presentacion()`; ID inválido o inexistente devuelve 404 con `404.html`. La ficha muestra festival/edición, fecha, duración, tipo de registro, participación de animador, estado, observación, elenco de humor e integrantes, animador(es) e integrantes, premios (`Sin premios` si no hay), colaboradores solo si existen y enlace de YouTube solo si hay URL (con `rel="noopener noreferrer"`); los datos opcionales ausentes usan textos de reemplazo claros. `nombre_persona()` y `formatear_duracion()` se agregan a `app/src/formato.py`. | Ficha completa con datos reales, manejo explícito de nulos y retorno seguro a edición y portada. | HU05 |
| 31-12-2026 | DS-24 | Estilos y roles visuales (HU06): hoja única `app/src/static/css/estilos.css` sin build step ni JS; paleta sobria con variables CSS y roles diferenciados por color y etiqueta: elenco de humor y su tipo en tono vino (`etiqueta-elenco`, `bloque-elenco-humor`), animador(es) en azul pizarra (`etiqueta-animador`, `bloque-animadores`), premios en dorado (`etiqueta-premio`, `bloque-premios`), integrantes/personas con marcador propio (`persona`), estados completada/no completada en verde/rojo. `base.html` incluye enlace `Saltar al contenido`, `main` enfocable, `aria-current` en la navegación y pie reutilizado por todas las páginas; foco visible y diseño adaptable a pantallas pequeñas (una columna bajo 640 px). Sin imágenes, videos ni JavaScript. | Cumplir criterios de IU y accesibilidad del Hito 1 con estilos consistentes y bajo costo de mantenimiento. | HU06 |
| 31-12-2026 | DS-25 | Errores, estados vacíos y aviso de arranque en frío (HU07): manejadores globales en `app/src/web.py` para `StarletteHTTPException` (404 y 405 con plantillas amigables; rutas inexistentes ya no devuelven JSON), `ErrorBaseDatos` (503 «Catálogo no disponible temporalmente») y `Exception` (500 «Algo salió mal» con plantilla `error.html`), sin exponer trazas ni detalles internos. Los logs solo registran ruta y tipo de excepción. `base.html` muestra un aviso visible sobre el servidor gratuito y su demora de ~40 s (D-23) en el HTML, sin JavaScript y sin bloquear el contenido. Se mantiene el autoescape de Jinja2 y los textos de reemplazo para datos opcionales ausentes. | Evitar páginas de error crudas o filtraciones y dejar visible la condición del hosting gratuito desde el primer render. | HU07 |
| 31-12-2026 | DS-26 | Pruebas mínimas y verificación con datos reales (HU08): `pytest.ini` con `testpaths = app/tests` y marcador `integracion`; pruebas unitarias con `TestClient` y datos inyectados por `monkeypatch` en `app/tests/` (sin PostgreSQL) para portada, edición, detalle, 404/405, nulos relevantes, autoescape, estados vacíos, aviso de arranque en frío, errores 500/503 y logs sin credenciales; pruebas de integración de solo lectura en `test_integracion.py`, omitidas si no hay `DATABASE_URL`. Comandos documentados en el README: `pytest` (todo) y `pytest -m \"not integracion\"` (solo unitarias). | Red de seguridad reproducible sin credenciales versionadas ni escrituras en la base. | HU08 |
| 31-12-2026 | DS-27 | Despliegue en Render Free (HU09): `render.yaml` versionado como Blueprint crea el servicio web Python `humor-chile` en plan `free`, con `buildCommand: pip install -r requirements.txt` y `startCommand: uvicorn app.main:app --host 0.0.0.0 --port $PORT`; `PYTHON_VERSION` fijado a `3.13.13` y `DATABASE_URL` con `sync: false` para definirse como secreto en el panel de Render. Se despliega desde la rama `main`; los pasos manuales, la verificación en la URL pública y la solución de problemas quedan documentados en la sección 7 del README. | Publicar el MVP con configuración reproducible y sin credenciales en Git. | HU09 |

### 3.2 Base técnica y decisiones heredadas de `BRIEF.md`

Estas decisiones ya están tomadas y no requieren nueva discusión salvo que aparezca un problema concreto:

- **Estructura:** todo el código de la app vive en `app/`; el iniciador es `app/main.py` y el código fuente va en `app/src/` (D-09).
- **Frontend v1:** FastAPI sirviendo HTML con Jinja2 y CSS, JavaScript mínimo; HTMX opcional solo si un caso de uso lo justifica (D-22).
- **Hosting:** Render Free o alternativa gratuita similar; aviso visible de arranque en frío de ~40 s (D-23).
- **Base de datos:** PostgreSQL en Supabase con el esquema de 13 tablas y 4 enums del Sprint 0 (D-25); los cambios futuros de esquema se crean desde `006_...` y no se editan los archivos aplicados (D-26).
- **Solo lectura:** la primera versión no tiene usuarios, autenticación, calificaciones ni escritura desde la app (D-25, D-04).
- **Datos:** `FVM2026` y `FVM2025` con 12 presentaciones reales; los datos no respaldados quedan documentados en `documentacion/datos/datos_por_confirmar.xlsx` y no se inventan (D-29, D-30).
- **Prueba de reconstrucción:** validada en PostgreSQL local 18.4 con pgAdmin 4; las alternativas con `psql` y Neon están documentadas en el README (D-31).
- **Seguridad:** `.env` no se versiona; `.env.example` no contiene valores reales; no se pegan credenciales en el chat, issues ni commits.
- **Backups:** `pg_dump` periódico a Google Drive queda definido en D-24; su automatización no es parte de este sprint.

### 3.3 Convenciones de trabajo del Sprint 1

- **Códigos de historias:** `HU01`, `HU02`, … (numeración global que continúa en los sprints siguientes).
- **Una tarea a la vez:** no se avanza a la siguiente historia sin cerrar la actual, salvo decisión expresa del autor.
- **Solo lo necesario:** sin ORM, capas o abstracciones que no resuelvan una necesidad concreta del MVP.
- **Rutas propuestas:** las rutas de los criterios (`/`, `/ediciones/<id>`, `/presentaciones/<id>`) son una propuesta inicial; si se cambian, se registra la decisión y se actualizan los criterios afectados.
- **Datos reales:** la app consume la base cargada en Supabase; no se duplican datos en archivos estáticos.
- **Seguridad:** todas las consultas son de lectura; las plantillas escapan el contenido por defecto; los errores internos no se muestran al visitante.
- **Prueba de humo en Linux Mint:** al finalizar cada sprint, antes del cierre, se ejecuta la historia de prueba de humo en Linux Mint (en el Sprint 1 es HU10) sobre el commit candidato; si falla, se corrige y se repite antes de cerrar.
- **Documentación continua:** cada decisión relevante y cada cambio de alcance se registra en el sprint y luego en `BRIEF.md`.

### 3.4 Riesgos y supuestos técnicos a revisar durante el sprint

- **Conexión desde Render a Supabase:** verificar si se usa la cadena directa o el Session pooler y si es necesario `sslmode=require`; documentar la configuración resultante sin exponer secretos.
- **Cliente PostgreSQL:** elegir el más simple posible (por ejemplo `psycopg`); registrar la decisión antes de implementar.
- **Versión de Python en Render:** confirmar que la versión local soportada por el hosting coincide con la declarada en el proyecto.
- **Arranque en frío:** el aviso de D-23 debe verse en el HTML sin depender de JavaScript; si el servidor duerme, la primera visita puede tardar ~40 s.
- **Rutas y archivos en Linux:** el despliegue corre en Linux; cuidar mayúsculas/minúsculas en rutas de plantillas y estáticos desde el desarrollo local.
- **Sin cambios de esquema:** si aparece la necesidad de cambiar el esquema o los datos, crear un archivo nuevo de migración/seed (desde `006_...`) y documentarlo; no editar los archivos ya aplicados.

---

## 4. Notas del sprint

> Aquí se registran ideas buenas que escapen del sprint (o del alcance actual) y pendientes que deban integrarse en sprints futuros.

**Pendientes heredados del brief (fuera del Sprint 1):**

- [ ] Usuarios, perfiles y autenticación con Supabase Auth + RLS (Hito 3).
- [ ] Calificaciones de presentaciones y elencos, comentarios y rankings (Hito 3; escala −3 a +3 con 0 neutro).
- [ ] Frases célebres y sus votaciones (Hito 4).
- [ ] Festival del Huaso de Olmué (Hito 4).
- [ ] Sugerencias/aportes y moderación (Hito 4).
- [ ] HTMX: mejora progresiva opcional (D-22), solo con caso de uso concreto.
- [ ] Calificación de animadores y rol en `integrante_elenco_humor` (D-15, D-16).

**Pendientes heredados del Sprint 0:**

- [ ] Investigar y confirmar los datos de `documentacion/datos/datos_por_confirmar.xlsx`: `festival.dia_inicio`, nacimiento de Pam Pam, nombre artístico y apellido de George Harris, fuente de Rodrigo Villegas, fechas provisionales de `integrante_elenco_humor.fecha_inicio`, observación faltante de George Harris y posibles colaboraciones.
- [ ] Endurecer `NOT NULL` después del Hito 2 (D-25 / DS-06).
- [ ] Revisar longitudes de `varchar` con datos reales y evaluar si se requiere migración (por ejemplo nombres de 50 caracteres, observaciones de 200).
- [ ] Evaluar si `presentacion.url_youtube` debe migrar a una tabla de enlaces si se necesitan varios videos por presentación.
- [ ] `separacion` sigue diferida; al retomarla, corregir su PK/FK y revisar `num_separacion`.
- [ ] Implementar y documentar un procedimiento de backup con `pg_dump` a Google Drive (D-24).

**Ideas o pendientes surgidos durante el sprint:**

- [ ] Evaluar si conviene usar un archivo de configuración de despliegue versionado (`render.yaml`) o configuración manual documentada.
- [ ] Si el MVP crece, evaluar una capa de servicios/dominio simple; no agregar capas antes de necesitarlas.
- [ ] Revisar accesibilidad y rendimiento con herramientas básicas del navegador cuando el sitio esté desplegado.
