# Configuración de Supabase — Sprint 0

> Guía operativa para HU0.3: crear el proyecto Supabase, guardar credenciales de forma segura y preparar la ejecución de SQL del Sprint 0.
> Referencias: `BRIEF.md`, `documentacion/01_bl_sprint0.md` (HU0.3, DS-08).

## 1. Datos del proyecto

Completar cuando el proyecto esté creado (no anotar contraseñas ni secretos aquí):

| Campo | Valor |
|---|---|
| Nombre del proyecto | Humor Chile |
| Project ref (ID) | `xidnrtupcbeypgunwpwo` |
| Región | US West (Oregon) — `us-west-2` |
| Plan | Free |
| Fecha de creación | 23-12-2026 |
| ¿Pausa por inactividad? | Sí, el plan Free pausa el proyecto tras varios días sin actividad; se reactiva desde el panel. |

## 2. Crear el proyecto

1. Ingresar a [supabase.com](https://supabase.com) y crear una organización (si no existe) y un proyecto nuevo.
2. Elegir el plan **Free**.
3. Definir un nombre (sugerencia: `humor-chile`) y una **contraseña de base de datos fuerte**. Guardarla en un gestor de contraseñas; no compartirla por chat ni escribirla en archivos versionados.
4. Elegir la región más cercana (idealmente Sudamérica).
5. Esperar a que el proyecto termine de aprovisionarse.
6. Anotar en la tabla de la sección 1: nombre, *project ref* y región.

## 3. Variables de entorno y seguridad

- El archivo local `.env` (no versionado, ya incluido en `.gitignore`) guardará la cadena de conexión:
  - `DATABASE_URL` — obtenerla en **Project Settings → Database → Connection string → URI**.
  - Si la red no tiene IPv6, usar la variante **Session pooler** (puerto `5432`).
  - Reemplazar en la cadena `<password>` por la contraseña real de la base.
- `.env.example` (versionado) contiene solo marcadores de posición; sirve de plantilla.
- Nadie debe pedir ni pegar la contraseña o la cadena real en el chat, issues o commits.

Verificación local de que `.env` está ignorado por Git:

```powershell
git check-ignore .env
git status --short
```

`git check-ignore .env` debe imprimir `.env` y `git status` no debe listar `.env` ni secretos.

## 4. Mecanismo para ejecutar SQL (Sprint 0)

Para el Sprint 0 se usará el **SQL Editor de Supabase** (sin instalar cliente PostgreSQL adicional):

1. En el panel de Supabase, abrir **SQL Editor** y crear una consulta nueva.
2. Ejecutar los archivos de `app/esquema_db/` **en orden ascendente** (primero las migraciones y después los seeds), copiando el contenido completo de cada archivo en una consulta y revisando que termine sin errores antes de pasar al siguiente.
3. No ejecutar archivos de `documentacion/previos/`: son solo referencia histórica (DS-08).
4. Los cambios posteriores al esquema se aplicarán como archivos nuevos numerados (`006_...` en adelante); los archivos ya aplicados no se editan.

Archivos del Sprint 0 (migraciones y seeds ejecutados en HU0.4–HU0.7; `consultas_verificacion.sql` creado en HU0.8):

- `app/esquema_db/001_esquema_minimo.sql`
- `app/esquema_db/002_ajuste_enum_genero.sql`
- `app/esquema_db/003_seed_catalogos_base.sql`
- `app/esquema_db/004_seed_personas_elencos.sql`
- `app/esquema_db/005_seed_presentaciones.sql`
- `app/esquema_db/consultas_verificacion.sql` (solo lectura, no es migración)

> **Nota:** el SQL Editor se ejecuta con privilegios altos sobre la base. No pegar SQL de fuentes no confiables. Más adelante, si el proceso manual se vuelve tedioso, se puede evaluar automatizar la ejecución con `psycopg` o la CLI de Supabase; por ahora no es necesario.

### 4.1 Registro de ejecución SQL

| Fecha | Archivo | Resultado |
|---|---|---|
| 23-12-2026 | `app/esquema_db/001_esquema_minimo.sql` | OK: creados 4 enums y 13 tablas sin errores. |
| 28-12-2026 | `app/esquema_db/002_ajuste_enum_genero.sql` | OK: `genero_enum` actualizado a `Masculino`, `Femenino` y `Divergencias`. |
| 28-12-2026 | `app/esquema_db/003_seed_catalogos_base.sql` | OK: cargados festival, ediciones `FVM2026` y `FVM2025`, 3 países y 2 galardones sin errores. |
| 28-12-2026 | `app/esquema_db/004_seed_personas_elencos.sql` | OK: cargadas 14 personas, 15 nacionalidades, 12 elencos de humor con sus integrantes, 1 elenco de animadores y sus 2 integrantes, sin errores. |
| 29-12-2026 | `app/esquema_db/005_seed_presentaciones.sql` | OK: cargadas 12 presentaciones, 21 premios y 12 enlaces de YouTube, sin errores. |

### 4.2 Reconstrucción desde cero (HU0.10)

El procedimiento completo, con requisitos, configuración de `.env`, orden de ejecución y resultados esperados, está en el `README.md` (secciones 4 y 5). El registro de la prueba desde un esquema limpio está en `documentacion/06_prueba_reconstruccion.md`.

## 5. Prueba de conexión mínima

En **SQL Editor**, con el proyecto ya activo, ejecutar:

```sql
SELECT 1 AS ok;
```

Resultado esperado: una fila con `ok = 1` y sin errores. Registrar aquí la fecha de la prueba y cualquier observación.

| Prueba | Fecha | Resultado |
|---|---|---|
| `SELECT 1 AS ok;` en SQL Editor | 23-12-2026 | OK; devolvió una fila con `ok = 1` |

## 6. Criterios de aceptación de HU0.3

- [ok ] Proyecto Supabase Free creado; nombre, región y plan anotados en la sección 1.
- [ok ] `DATABASE_URL` real guardada solo en `.env` local (o gestor de secretos), fuera de Git.
- [ok ] `.env.example` con marcadores de posición, sin valores reales.
- [ok ] Mecanismo de ejecución (SQL Editor) documentado y probado con `SELECT 1`.
- [ok ] Sin credenciales ni secretos en archivos versionados.
