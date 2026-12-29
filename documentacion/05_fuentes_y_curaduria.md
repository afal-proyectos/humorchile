# 05 — Fuentes y criterios de curaduría (Sprint 0)

> Este documento registra de dónde salen los datos cargados en el Sprint 0 y cómo se transformaron antes de convertirlos en SQL.
> **Fuente editable:** `documentacion/datos/datos_fuente_humor_chile.xlsx`.
> **Pendientes de investigación:** `documentacion/datos/datos_por_confirmar.xlsx`.

## 1. Estructura del Excel fuente

El archivo `documentacion/datos/datos_fuente_humor_chile.xlsx` tiene seis hojas:

| Hoja | Uso |
|---|---|
| `edicion` | Festival, número de edición, año, fechas de inicio y término. |
| `Pais` | Países y códigos usados en las nacionalidades. |
| `Galardon` | Nombre, tipo de entrega y primera/última entrega de cada galardón. |
| `Personas` | Humoristas, animadores, nombres, género, lugar de origen, nacimiento, nacionalidades y referencia a fuentes. |
| `Presentacion` | Elenco de humor, fecha, tipo de elenco, completada, duración, observación, participación de animador, URL de YouTube, premios y videoregistro. |
| `Fuente` | Lista numerada de URLs de referencia. |

Las filas 15–18 de `Presentacion` (bloque `fuentes` con números sueltos) y la columna auxiliar M de `Personas` contienen notas de trabajo; los seeds toman únicamente las filas de datos identificadas (`Presentacion` filas 2–13 y `Personas` filas 2–15).

## 2. Fuentes registradas en la hoja `Fuente`

El autor aclaró que estas URLs son **fuentes globales** del proyecto y no necesariamente una fuente exclusiva por fila.

| # | URL | Uso principal |
|---:|---|---|
| 1 | https://festivalvinadelmar.com/es/ediciones/edicion-2026 | Información general de la edición 2026. |
| 2 | https://es.wikipedia.org/wiki/Asskha_Sumathra | Datos de Asskha Sumathra. |
| 3 | https://es.wikipedia.org/wiki/Esteban_D%C3%BCch | Datos de Esteban Düch. |
| 4 | https://colorfans.cl/perfil/esteban-duch/ | Datos complementarios de Esteban Düch. |
| 5 | https://es.wikipedia.org/wiki/Stefan_Kramer | Datos de Stefan Kramer. |
| 6 | https://es.wikipedia.org/wiki/LXV_Festival_Internacional_de_la_Canci%C3%B3n_de_Vi%C3%B1a_del_Mar | Información de la edición 2026 (LXV). |
| 7 | https://www.mega.cl/festival-de-vina/humoristas/211703-quien-es-piare-con-pe-humorista-festival-vina-2026.html | Datos de Piare con P. |
| 8 | https://www.13.cl/ar13/noticias/se-presentara-en-vina-2026-cual-es-el-verdadero-nombre-y-la-nacionalidad-del-pastor | Datos de Pastor Rocha y su nacionalidad. |
| 9 | https://www.concierto.cl/2026/02/quien-es-piare-con-p-la-comediante-encargada-de-hacer-reir-en-la-quinta-jornada-de-vina-2026/ | Datos complementarios de Piare con P. |
| 10 | https://es.wikipedia.org/wiki/Karen_Doggenweiler | Datos de Karen Doggenweiler. |
| 11 | https://es.wikipedia.org/wiki/Rafael_Araneda | Datos de Rafael Araneda. |
| 12 | https://www.youtube.com/@festivaldevinachile | Canal oficial usado para los enlaces de las rutinas. |
| 13 | https://es.wikipedia.org/wiki/Chiqui_Aguayo | Datos de Chiqui Aguayo. |
| 14 | https://es.wikipedia.org/wiki/Edo_Caroe | Datos de Edo Caroe. |
| 15 | https://es.famousbirthdays.com/people/juan-pablo-lo--pez.html | Datos de Juan Pablo López. |
| 16 | https://www.mega.cl/festival-de-vina/noticias/189673-quien-es-george-harris-nombre-real-vina-2025.html | Datos de George Harris. |
| 17 | https://www.cnnchile.com/cultura/quien-es-pam-pam-la-comediante-encargada-del-humor-de-la-noche-urbana-de-vina-2025/ | Datos de Pam Pam. |
| 18 | https://es.wikipedia.org/wiki/Pedro_Ruminot | Datos de Pedro Ruminot. |
| 19 | https://festivalvinadelmar.com/es/ediciones/edicion-2025 | Información general de la edición 2025. |

**Observaciones:**

- La fila de **Rodrigo Villegas** no tiene número de fuente en la hoja `Personas`; quedó registrada como pendiente en `datos_por_confirmar.xlsx`.
- Los 12 enlaces de YouTube usados en `presentacion.url_youtube` están en la hoja `Presentacion` y en `005_seed_presentaciones.sql`; se eligió un enlace principal por presentación.
- `documentacion/previos/` contiene material histórico de referencia y no se usa como fuente de carga.

## 3. Ediciones y volumen cargado

| Edición | Número | Inicio | Término | Presentaciones |
|---|---:|---|---|---:|
| `FVM2026` | 65 | 2026-02-22 | 2026-02-27 | 6 |
| `FVM2025` | 64 | 2025-02-23 | 2025-03-01 | 6 |

Totales cargados: **14 personas**, **15 nacionalidades**, **12 elencos de humor**, **1 elenco de animadores**, **12 presentaciones**, **21 premios** y **12 enlaces de YouTube**. La verificación ejecutada está en `documentacion/03_verificacion_sprint0.md`.

## 4. Transformaciones aplicadas al Excel

Antes de generar los seeds se normalizó el Excel fuente:

- Se eliminaron espacios al inicio y al final de celdas de texto (por ejemplo, nombres como `Óscar`, `Karen`, `Rafael`, el encabezado `año` y la observación de Asskha Sumathra).
- Se corrigieron valores para que calzaran con el esquema:
  - `Maculino` → `Masculino`.
  - `Divergencia` → `Divergencias`.
  - `publico` → `Publico`.
- Se corrigieron typos menores de texto (`nacimiento`, `debía`, `eléctrico`).
- La correspondencia entre el Excel y las tablas se documenta en la sección 6.

## 5. Criterios de curaduría aplicados

### 5.1 Reglas generales

- **Sin inventar información:** si un dato no estaba en el Excel, se dejó en `NULL` o no se creó el registro, y se anotó en `datos_por_confirmar.xlsx`.
- **Nulabilidad flexible (DS-06):** los atributos descriptivos pueden ser `NULL` durante los Hitos 0–2.
- **Nombres y textos:** se usan los valores del Excel ya normalizados; se conservan los nombres reales y artísticos tal como fueron cargados.
- **Género:** se usa el enum `genero_enum` con valores finales `Masculino`, `Femenino` y `Divergencias` (DS-11).
- **Nacionalidades:** se carga una fila por persona y país; `nacionalidad_orden = 1` para la principal y `2` para la segunda (caso Pastor Rocha: Chile y Ecuador).
- **Fechas:** se cargan como `date`; las fechas faltantes quedan `NULL`.

### 5.2 Edición y catálogos

- `festival.dia_inicio` queda `NULL` porque la hoja `edicion` no registra la fecha de inicio histórica del festival.
- Las fechas de `edicion_festival` se toman de la hoja `edicion`: `FVM2026` (22 al 27 de febrero de 2026) y `FVM2025` (23 de febrero al 1 de marzo de 2025).
- El valor `publico` de la hoja `Galardon` se normaliza a `Publico` para cumplir el `CHECK` de `tipo_entrega`.
- Las fechas de primera y última entrega de Gaviota de Plata y Gaviota de Oro corresponden a la **primera y última entrega de cada galardón a un show de humor**, según aclaración del autor; se dejó una nota en `galardon.comentario`.

### 5.3 Personas, elencos y animadores

- Los 12 elencos de humor cargados son **individuales** (`tipo_elenco_humor = 'Individual'`) y tienen un integrante cada uno.
- `integrante_elenco_humor.fecha_inicio` usa la **fecha de la presentación del elenco** como valor provisional; `fecha_fin` queda `NULL`. El autor indicó que la fecha real de inicio es difícil de obtener y se revisará más adelante.
- Se creó **un solo `elenco_animador`** con `comentario = 'Araneda y Doggenweiler'` y dos integrantes: Karen Doggenweiler y Rafael Araneda. Se usa en las dos ediciones.
- **Pam Pam** queda con `fecha_nacimiento_p = NULL`: el Excel solo señala que posiblemente nació en 1985, sin fecha exacta respaldada.
- **George Harris** queda con `nombre_artistico = NULL` porque la celda está vacía en el Excel; su `apellido_real` se conserva como `Gonzalés` tal cual la fuente. Ambos casos están en `datos_por_confirmar.xlsx`.
- No se insertaron filas en `colaboracion` porque la fuente no registra colaboradores; quedó como pendiente de verificación.

### 5.4 Presentaciones y premios

- Se cargaron **12 presentaciones**, 6 por edición, con `fecha_presentacion`, `completada`, `duracion`, `observacion`, `participacion_animador`, `videoregistro` y `url_youtube` tomados del Excel.
- **Duración:** corresponde a la duración del registro oficial de YouTube, convertida a `interval` de PostgreSQL (por ejemplo, `1:32` → `INTERVAL '1 hour 32 minutes'`, `0:50` → `INTERVAL '50 minutes'`).
- **Completada:** `completada = FALSE` significa que la rutina no se completó o fue interrumpida por cualquier causa (DS-05).
  - Asskha Sumathra (`FVM2026`): `FALSE` con observación sobre el corte de producción.
  - George Harris (`FVM2025`): `FALSE` sin observación en el Excel; se anotó como pendiente.
  - Pedro Ruminot (`FVM2025`): `TRUE`, con observación sobre el apagón que postergó su presentación al 1 de marzo.
- **Participación de animadores:** `FALSE` en las 12 presentaciones.
- **Videoregistro:** `Completo` en las 12 presentaciones.
- **Premios:**
  - `FVM2026`: las 6 presentaciones tienen 1 Gaviota de Plata y 1 Gaviota de Oro.
  - `FVM2025`: George Harris no tiene premios; Pam Pam solo tiene Gaviota de Plata; Chiqui Aguayo, Edo Caroe, Juan Pablo López y Pedro Ruminot tienen 1 Gaviota de Plata y 1 Gaviota de Oro.
  - Las presentaciones sin premio simplemente no tienen filas en `presentacion_galardon`; no se crean filas con cantidad 0.

## 6. Correspondencia entre el Excel y los seeds

| Hoja / bloque del Excel | Tabla(s) de destino | Seed |
|---|---|---|
| `edicion`, `Pais`, `Galardon` | `festival`, `edicion_festival`, `pais`, `galardon` | `003_seed_catalogos_base.sql` |
| `Personas` (datos personales y nacionalidades) | `persona`, `nacionalidad` | `004_seed_personas_elencos.sql` |
| `Personas` (`elenco_humor`) y `Presentacion` (`tipo_elenco_humor`) | `elenco_humor`, `integrante_elenco_humor` | `004_seed_personas_elencos.sql` |
| `Personas` (`elenco_animador`) | `elenco_animador`, `integrante_elenco_animador` | `004_seed_personas_elencos.sql` |
| `Presentacion` (sin columnas de premios) | `presentacion` | `005_seed_presentaciones.sql` |
| `Presentacion` (`Gaviota de Plata`, `Gaviota de Oro`) | `presentacion_galardon` | `005_seed_presentaciones.sql` |

## 7. Datos pendientes de confirmación

El archivo `documentacion/datos/datos_por_confirmar.xlsx` (hoja `Por_confirmar`) centraliza los datos faltantes o provisionales para buscarlos en otras fuentes. Incluye, entre otros:

- `festival.dia_inicio`.
- `persona.fecha_nacimiento_p` de Pam Pam.
- Fuente faltante de Rodrigo Villegas.
- Las 12 fechas de `integrante_elenco_humor.fecha_inicio`.
- Observación faltante de George Harris.
- Posibles colaboraciones en las presentaciones.
