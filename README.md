# Humor Chile

Proyecto web personal y de portafolio sobre las **rutinas de humor** y los **artistas/elencos** del Festival Internacional de la Canción de Viña del Mar (y, más adelante, del Festival del Huaso de Olmué).

La primera versión será un catálogo público de **solo lectura** (presentaciones, elencos, personas, animadores, premios, ediciones y enlaces a YouTube), sin registro de usuarios ni calificaciones. El desarrollo sigue los hitos y decisiones registrados en [`BRIEF.md`](BRIEF.md).

- **Inicio del desarrollo:** 22-12-2026
- **Estado:** Sprint 1 en desarrollo (HU01–HU09 implementadas; pendientes prueba de humo en Linux Mint y cierre). El esquema mínimo (13 tablas y 4 enums) y los datos de `FVM2026` y `FVM2025` están cargados en Supabase.

## 1. Alcance actual (Sprint 1)

- App web de **solo lectura** con FastAPI + Jinja2 + CSS (sin JavaScript ni build step), en construcción según el backlog de `documentacion/07_bl_sprint1.md`.
- Estructura inicial de la app: `app/main.py` como iniciador; código, plantillas y estáticos en `app/src/`.
- PostgreSQL en **Supabase (plan Free)** con el esquema SQL versionado en `app/esquema_db/` (4 enums, 13 tablas).
- Datos reales cargados de dos ediciones: `FVM2026` (65.ª edición) y `FVM2025` (64.ª edición): 12 presentaciones, 14 personas, 12 elencos individuales, 1 elenco de animadores y 21 premios.
- Consultas de verificación con `JOIN` documentadas.
- Documentación de modelo, fuentes, curaduría y configuración en `documentacion/`.

Quedan fuera del Sprint 1 (y se implementarán en hitos posteriores) el registro de usuarios, las calificaciones, los comentarios, los rankings, las sugerencias, las frases célebres, el Festival del Huaso de Olmué y la edición de datos desde la web.

## 2. Requisitos

| Herramienta | Uso en el proyecto |
|---|---|
| **Git + GitHub** | Control de versiones. |
| **Python 3.13** (probado con 3.13.13) | App web (FastAPI/Jinja2) y scripts de apoyo. |
| **Cuenta y proyecto en Supabase (plan Free)** | Base de datos PostgreSQL y ejecución de SQL. |
| **Navegador** | Acceso al panel y al **SQL Editor** de Supabase. |
| **PostgreSQL estándar (opcional)** | Solo para la prueba de reconstrucción desde cero (HU0.10): puede ser un proyecto en Neon o una instalación local de PostgreSQL. |

Para ejecutar el SQL en el proyecto principal **no** se necesita instalar `psql` ni la CLI de Supabase: se usa el SQL Editor del panel.

Dependencias Python declaradas en el repositorio:

- `requirements.txt` (ejecución de la app): `fastapi`, `uvicorn`, `jinja2`, `psycopg[binary]` (cliente PostgreSQL) y `python-dotenv`.
- `requirements-dev.txt` (desarrollo y pruebas): `openpyxl`, `pytest` y `httpx`.

La app se renderiza en el servidor con Jinja2 y CSS propio: **no** requiere Node.js ni ningún build step (D-22).

## 3. Estructura del repositorio

```text
Humor_Chile/
├── .env.example                 ← plantilla de variables de entorno (sin credenciales)
├── .gitignore                   ← ignora .env, entornos virtuales y temporales
├── BRIEF.md                     ← alcance, hitos y decisiones de diseño
├── README.md                    ← este archivo
├── pytest.ini                   ← configuración de pytest (pruebas en app/tests)
├── render.yaml                  ← Blueprint de despliegue en Render (plan Free)
├── requirements.txt
├── requirements-dev.txt
├── documentacion/
│   ├── 01_bl_sprint0.md         ← backlog, decisiones y criterios del Sprint 0
│   ├── 02_configuracion_supabase.md
│   ├── 03_verificacion_sprint0.md
│   ├── 04_modelo_datos_sprint0.md
│   ├── 05_fuentes_y_curaduria.md
│   ├── 06_prueba_reconstruccion.md
│   ├── 07_bl_sprint1.md         ← backlog, decisiones y criterios del Sprint 1
│   ├── datos/
│   │   ├── datos_fuente_humor_chile.xlsx
│   │   └── datos_por_confirmar.xlsx
│   └── previos/                 ← referencia histórica; NO se ejecuta
└── app/
    ├── main.py                  ← iniciador de la app web
    ├── src/                     ← código fuente de la app
    │   ├── web.py               ← instancia FastAPI, configuración y rutas
    │   ├── db.py                ← consultas de solo lectura a PostgreSQL
    │   ├── templates/           ← plantillas Jinja2 (base, inicio, edicion, presentacion, 404, error)
    │   └── static/
    │       └── css/estilos.css  ← hoja de estilos
    ├── tests/                   ← pruebas pytest (unitarias e integración de solo lectura)
    │   ├── conftest.py          ← cliente de pruebas y datos inyectados
    │   ├── test_portada.py
    │   ├── test_edicion.py
    │   ├── test_presentacion.py
    │   ├── test_errores.py
    │   └── test_integracion.py  ← opcionales; requieren DATABASE_URL local
    └── esquema_db/              ← archivos SQL del proyecto
        ├── 001_esquema_minimo.sql
        ├── 002_ajuste_enum_genero.sql
        ├── 003_seed_catalogos_base.sql
        ├── 004_seed_personas_elencos.sql
        ├── 005_seed_presentaciones.sql
        └── consultas_verificacion.sql
```

## 4. Configuración del entorno local

1. Crear y activar el entorno virtual:

   En Windows PowerShell:

   ```powershell
   python -m venv venv
   .\venv\Scripts\Activate.ps1
   ```

   En Linux o macOS:

   ```bash
   python3 -m venv venv
   source venv/bin/activate
   ```

2. Instalar dependencias:

   ```powershell
   pip install -r requirements.txt
   pip install -r requirements-dev.txt
   ```

3. Crear el archivo local `.env` a partir de la plantilla.

   En Windows PowerShell:

   ```powershell
   Copy-Item .env.example .env
   ```

   En Linux o macOS:

   ```bash
   cp .env.example .env
   ```

4. Obtener la cadena de conexión en Supabase:
   **Project Settings → Database → Connection string → URI**.
   Si la red no tiene IPv6, usar la variante **Session pooler** (puerto `5432`).
   Reemplazar `<project-ref>`, `<password>` y `<region>` por los valores reales del proyecto.

   En `.env` (solo local):

   ```env
   DATABASE_URL=postgresql://postgres.<project-ref>:<password>@aws-0-<region>.pooler.supabase.com:5432/postgres
   ```

5. Verificar que `.env` está ignorado por Git:

   ```powershell
   git check-ignore .env
   ```

   Debe imprimir `.env`. El archivo `.env.example` sí se versiona y **nunca** debe contener valores reales.

> **Seguridad:** no subir `.env` a Git ni pegar contraseñas o cadenas de conexión reales en issues, commits, documentación o chats.
> En el Sprint 0 el SQL se ejecuta desde el SQL Editor de Supabase. Desde el Sprint 1 la app web consume la base de datos en modo solo lectura usando `DATABASE_URL`.

## 5. Ejecutar la app web localmente

Con el entorno virtual activado y las dependencias instaladas desde `requirements.txt`, ubicarse en la raíz del repositorio.

Opción recomendada (con recarga automática al guardar cambios):

```powershell
uvicorn app.main:app --reload
```

Alternativa usando `app/main.py` como iniciador (sin recarga automática):

```powershell
python app/main.py
```

La aplicación queda disponible en <http://127.0.0.1:8000>. La ruta inicial `/` responde con la página de inicio y el CSS se sirve desde `/static/css/estilos.css`.

La configuración se lee de variables de entorno: en local, `python-dotenv` carga el archivo `.env` (creado a partir de `.env.example`). La app no requiere Node.js ni ningún build step.

### 5.1 Ejecutar las pruebas automáticas

Con el entorno virtual activado y las dependencias de `requirements-dev.txt` instaladas, desde la raíz del repositorio:

```powershell
pytest
```

El comando ejecuta todas las pruebas de `app/tests/` (configuradas en `pytest.ini`):

- **Pruebas unitarias:** usan `TestClient` con datos inyectados (sin conectarse a PostgreSQL) y tardan menos de un segundo. Cubren portada, listado por edición, detalle de presentación, 404/405, datos nulos relevantes (George Harris sin premios, Pam Pam solo con Gaviota de Plata), estados vacíos, aviso de arranque en frío, errores 500/503, autoescape y logs sin credenciales.
- **Pruebas de integración (marcador `integracion`):** verifican en modo **solo lectura** la base real (`FVM2026` y `FVM2025`, 12 presentaciones) y el recorrido web completo. Se ejecutan solo si hay `DATABASE_URL` en el entorno o en `.env`; si no existe, se omiten automáticamente. Contra Supabase remoto pueden tardar alrededor de dos minutos por la latencia de las conexiones.

Para ejecutar solo las pruebas unitarias, sin tocar la base de datos:

```powershell
pytest -m "not integracion"
```

Las pruebas no contienen credenciales versionadas ni realizan operaciones de escritura sobre la base.

## 6. Crear la base de datos desde cero

El esquema y los datos del Sprint 0 se reconstruyen ejecutando **solo** los archivos de `app/esquema_db/`, en orden ascendente. El esquema usa **PostgreSQL estándar** (enums, `GENERATED ALWAYS AS IDENTITY`, `interval`, `CHECK`, `JOIN`, `string_agg`), sin funciones exclusivas de Supabase, por lo que la reconstrucción puede probarse en cualquier PostgreSQL limpio:

- un proyecto Supabase **nuevo y limpio** (si el plan lo permite);
- un proyecto **Neon** (PostgreSQL en la nube, plan gratuito);
- una instalación **local** de PostgreSQL.

Se recomienda PostgreSQL 15 o superior y, si es posible, la misma versión mayor que el proyecto principal de Supabase. La versión se puede consultar con `SELECT version();`.

### 6.1 Pasos comunes (Supabase, Neon o pgAdmin local)

1. Disponer de un PostgreSQL limpio (proyecto Supabase nuevo, proyecto Neon o base local recién creada) y esperar a que esté activo.
2. Completar `.env` local con la cadena de conexión del proyecto correspondiente (solo si se va a conectar la app; para ejecutar el SQL desde un editor no es obligatorio). Para una prueba no es necesario cambiar el `.env` del proyecto principal.
3. Abrir el editor SQL (en Supabase o Neon) o la Query Tool de pgAdmin (en local) y ejecutar, **uno por uno**, el contenido completo de estos archivos en este orden exacto:

   | Orden | Archivo | Tipo | Contenido |
   |---:|---|---|---|
   | 1 | `app/esquema_db/001_esquema_minimo.sql` | Migración (DDL) | Crea 4 enums, 13 tablas, PK, FK, UNIQUE y CHECK. |
   | 2 | `app/esquema_db/002_ajuste_enum_genero.sql` | Migración (DDL) | Recrea `genero_enum` con `Masculino`, `Femenino` y `Divergencias`. |
   | 3 | `app/esquema_db/003_seed_catalogos_base.sql` | Seed (DML) | Carga festival, ediciones `FVM2026`/`FVM2025`, países y galardones. |
   | 4 | `app/esquema_db/004_seed_personas_elencos.sql` | Seed (DML) | Carga personas, nacionalidades, elencos, integrantes, animadores. |
   | 5 | `app/esquema_db/005_seed_presentaciones.sql` | Seed (DML) | Carga presentaciones, premios y enlaces de YouTube. |

4. Antes de pasar al archivo siguiente, comprobar que la ejecución terminó **sin errores**.
5. Al terminar, ejecutar las consultas de verificación de la sección 6.4.

### 6.2 Alternativa local (PostgreSQL instalado)

#### Con pgAdmin 4

1. En pgAdmin 4, conectarse al servidor PostgreSQL local.
2. Crear una base de prueba limpia en UTF-8. Desde la **Query Tool** de la base `postgres` (o desde *Databases → Create → Database…*, eligiendo *Encoding* `UTF8` y *Template* `template0`):

   ```sql
   CREATE DATABASE humor_chile_prueba WITH ENCODING 'UTF8' TEMPLATE template0;
   ```

3. Comprobar la versión y la codificación en la nueva base (Query Tool conectada a `humor_chile_prueba`):

   ```sql
   SELECT version();
   SHOW server_encoding;   -- debe ser UTF8
   ```

4. Seleccionar la base `humor_chile_prueba` en la Query Tool y ejecutar los archivos `001` a `005` **en orden**, uno por uno:
   - abrir cada archivo con el botón de carpeta (*Open File*) o copiar su contenido completo;
   - pulsar **Execute/Refresh (F5)**;
   - verificar en la pestaña *Messages* que terminó sin errores antes de pasar al siguiente.
5. No volver a ejecutar los seeds sobre la base ya cargada. Si un archivo falla, eliminar y recrear `humor_chile_prueba` (o crear otra base limpia) y repetir desde el inicio.
6. Para la verificación, abrir `app/esquema_db/consultas_verificacion.sql` y ejecutar **Q1, Q2, Q3 y Q4 por separado** (seleccionar cada consulta y pulsar F5, o copiarla a una consulta nueva).

#### Con `psql`

También se puede usar `psql` desde la raíz del repositorio en PowerShell. Crear la base limpia y ejecutar los archivos en orden, deteniéndose ante el primer error:

```powershell
# Crear una base de prueba vacía en UTF-8 (pedirá la contraseña del usuario postgres)
psql -U postgres -c "CREATE DATABASE humor_chile_prueba WITH ENCODING 'UTF8' TEMPLATE template0;"

# Evitar problemas con tildes y eñes en la consola de Windows
$env:PGCLIENTENCODING = 'UTF8'

# Ejecutar migraciones y seeds en orden, deteniéndose ante el primer error
psql -U postgres -d humor_chile_prueba -v ON_ERROR_STOP=1 -f app/esquema_db/001_esquema_minimo.sql
psql -U postgres -d humor_chile_prueba -v ON_ERROR_STOP=1 -f app/esquema_db/002_ajuste_enum_genero.sql
psql -U postgres -d humor_chile_prueba -v ON_ERROR_STOP=1 -f app/esquema_db/003_seed_catalogos_base.sql
psql -U postgres -d humor_chile_prueba -v ON_ERROR_STOP=1 -f app/esquema_db/004_seed_personas_elencos.sql
psql -U postgres -d humor_chile_prueba -v ON_ERROR_STOP=1 -f app/esquema_db/005_seed_presentaciones.sql
```

Para repetir la prueba desde cero, eliminar la base y crearla de nuevo (conectado a otra base, por ejemplo `postgres`):

```powershell
psql -U postgres -c "DROP DATABASE IF EXISTS humor_chile_prueba;"
psql -U postgres -c "CREATE DATABASE humor_chile_prueba WITH ENCODING 'UTF8' TEMPLATE template0;"
```

La contraseña se pide interactivamente: no guardarla en archivos del repositorio.

### 6.3 Reglas importantes

- Los archivos numerados se ejecutan en orden ascendente; los cambios futuros al esquema se crean como archivos nuevos (`006_...` en adelante). Los archivos ya aplicados no se editan.
- Los seeds `003`–`005` **no son idempotentes**: están pensados para ejecutarse una sola vez sobre una base limpia. No volver a ejecutarlos sobre una base ya cargada.
- Los seeds incluyen `BEGIN; ... COMMIT;`. Si un seed falla a mitad de camino, no continuar: revisar el error y reiniciar la prueba sobre una base limpia.
- `documentacion/previos/` es referencia histórica y **no** se ejecuta.
- `app/esquema_db/consultas_verificacion.sql` no es una migración: solo contiene consultas de lectura.

### 6.4 Verificación después de reconstruir

Abrir `app/esquema_db/consultas_verificacion.sql` y ejecutar en el editor SQL **cada consulta por separado** (`Q1`, `Q2`, `Q3` y `Q4`; en pgAdmin 4, seleccionar cada una y pulsar F5). Resultados esperados:

- **Q1 — Resumen por edición:** 2 filas.

  | id_edicion_festival | num_edicion_festival | dia_inicio | dia_termino | presentaciones |
  |---|---:|---|---|---:|
  | `FVM2026` | 65 | 2026-02-22 | 2026-02-27 | 6 |
  | `FVM2025` | 64 | 2025-02-23 | 2025-03-01 | 6 |

- **Q2 — Detalle completo por presentación:** 12 filas (6 por edición), con elenco, integrantes, animadores, premios y URL de YouTube. George Harris aparece con `Sin premios`.
- **Q3 — Premios por presentación:** 22 filas (21 con premio + 1 fila de George Harris con `Sin premio` y cantidad `0`).
- **Q4 — Totales de control:** 1 fila.

  | presentaciones | premios | presentaciones_sin_premio | presentaciones_no_completadas | integrantes_humor | integrantes_animadores |
  |---:|---:|---:|---:|---:|---:|
  | 12 | 21 | 1 | 2 | 12 | 2 |

El resultado detallado de la verificación sobre la base principal está en `documentacion/03_verificacion_sprint0.md`. El registro de la prueba de reconstrucción desde cero se lleva en `documentacion/06_prueba_reconstruccion.md`.

## 7. Desplegar en Render (plan Free)

El repositorio incluye `render.yaml`, un **Blueprint** de Render que crea un servicio web Python gratuito conectado a la rama `main` de GitHub. Las credenciales no se versionan: `DATABASE_URL` se define únicamente en el panel de Render.

### 7.1 Requisitos previos

1. Repositorio en GitHub con la rama `main` actualizada (debe incluir `render.yaml`).
2. Cuenta en Render (<https://render.com>) creada e idealmente vinculada a GitHub.
3. Tener a mano la cadena `DATABASE_URL` de Supabase (**Project Settings → Database → Connection string → URI**, variante **Session pooler**, puerto `5432`), con la contraseña real. No pegarla en archivos del repositorio, issues ni chats.

### 7.2 Crear el servicio con Blueprint (pasos manuales)

1. En el panel de Render, pulsar **New +** → **Blueprint**.
2. Conectar la cuenta de GitHub y seleccionar el repositorio `Humor_Chile`.
3. Elegir la rama `main`. Render detecta `render.yaml` y muestra el servicio `humor-chile` con plan **Free**.
4. En las variables de entorno solicitadas, completar `DATABASE_URL` con la cadena de Supabase. Si el panel lo permite, marcarla como secreto. Dejar `PYTHON_VERSION` con el valor del archivo.
5. Pulsar **Apply** / **Create Blueprint** y esperar a que el despliegue termine en estado **Live**. Render ejecuta:
   - Build: `pip install -r requirements.txt`
   - Inicio: `uvicorn app.main:app --host 0.0.0.0 --port $PORT`
6. Copiar la URL pública HTTPS asignada (por ejemplo `https://humor-chile.onrender.com`).

> Si el nombre `humor-chile` ya está tomado globalmente en Render, el panel o el Blueprint pedirán cambiarlo; la URL cambiará en consecuencia. Si `PYTHON_VERSION` no está disponible en Render, ajustar a la última versión `3.13.x` soportada que muestre el panel o su documentación.

### 7.3 Verificación en la URL pública

1. Abrir la URL y comprobar que aparece la portada con `FVM2026` y `FVM2025`, el aviso de arranque en frío (D-23) y el CSS aplicado.
2. Recorrer `/ediciones/FVM2026` y `/ediciones/FVM2025` (6 presentaciones cada una).
3. Abrir el detalle de **Stefan Kramer** (con premios y enlace a YouTube), **George Harris** (sin premios, no completada, sin observación) y **Pam Pam** (solo Gaviota de Plata).
4. Probar `/presentaciones/999999` y una ruta inexistente: deben mostrar la página 404 del sitio, sin trazas ni detalles internos.
5. Revisar **Logs** en Render: no deben aparecer cadenas de conexión ni contraseñas.

### 7.4 Arranque en frío, actualizaciones y solución de problemas

- **Arranque en frío:** el plan Free de Render suspende el servicio tras un periodo de inactividad. La primera visita puede tardar ~40 s; por eso el sitio muestra el aviso de D-23 en todas las páginas. Las visitas siguientes responden con normalidad.
- **Actualizaciones:** al hacer push o fusionar cambios en `main`, Render redespliega automáticamente (se puede desactivar o lanzar un deploy manual desde el panel).
- **Cambiar variables:** editar `DATABASE_URL` en **Environment** del servicio y guardar; Render reinicia la app. Nunca subir el valor al repositorio.
- **Error de autenticación con Supabase:** revisar la contraseña y codificar caracteres reservados en la URI (`[` → `%5B`, `]` → `%5D`, `@` → `%40`, `#` → `%23`, `%` → `%25`) o resetear la contraseña en Supabase.
- **Error de conexión/SSL:** agregar `?sslmode=require` al final de `DATABASE_URL` (si la cadena ya tiene `?`, usar `&sslmode=require`).
- **Respuesta 503 «Catálogo no disponible temporalmente»:** indica que la app no pudo consultar la base; revisar `DATABASE_URL` en Environment, que el proyecto de Supabase esté activo y los logs del servicio.
- **Rollback:** desde **Deploys** se puede volver a un despliegue anterior si una versión nueva falla.

## 8. Datos y documentación

- **Fuente editable de datos:** `documentacion/datos/datos_fuente_humor_chile.xlsx`.
- **Datos pendientes de confirmar:** `documentacion/datos/datos_por_confirmar.xlsx`.
- **Modelo, diagrama y diccionario:** `documentacion/04_modelo_datos_sprint0.md`.
- **Fuentes y criterios de curaduría:** `documentacion/05_fuentes_y_curaduria.md`.
- **Configuración de Supabase:** `documentacion/02_configuracion_supabase.md`.
- **Backlog y decisiones del Sprint 0:** `documentacion/01_bl_sprint0.md`.
- **Decisiones de diseño del proyecto:** `BRIEF.md` (sección 8).

## 9. Próximos pasos

- Continuar el Sprint 1 según `documentacion/07_bl_sprint1.md`: prueba de humo en Linux Mint y cierre del sprint.
