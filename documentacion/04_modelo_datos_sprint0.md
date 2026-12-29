# 04 — Modelo de datos del Sprint 0 (esquema ejecutado)

> **Estado:** esquema aplicado en Supabase el 23-12-2026 (migración `001`) y ajustado el 28-12-2026 (`002`); seeds cargados hasta el 29-12-2026.
> **Fuente de verdad del esquema:** `app/esquema_db/`. Este documento lo describe; si hay diferencias, manda el SQL ejecutado.
> **Referencia histórica:** `documentacion/previos/` contiene el boceto y el diagrama antiguos; no se ejecutan ni representan el esquema actual.

## 1. Alcance del esquema

El Hito 0 usa un subconjunto mínimo de **13 tablas** y **4 tipos ENUM** para cargar y consultar presentaciones de humor de Viña del Mar.

- **Incluidas en el Sprint 0 (creadas en Supabase):** `festival`, `edicion_festival`, `pais`, `persona`, `nacionalidad`, `elenco_humor`, `integrante_elenco_humor`, `elenco_animador`, `integrante_elenco_animador`, `galardon`, `presentacion`, `presentacion_galardon`, `colaboracion`.
- **Diferidas (no creadas):** `usuario`, `calificacion_presentacion`, `calificacion_elenco`, `sugerencia`, `separacion`, `frase_amada`, `calificacion_frase_amada`, `recurso_multimedia`, `recurso_multimedia_sistema` y los enums `tipo_sugerencia_enum`, `estado_sugerencia_enum`.

## 2. Diagrama entidad-relación

```mermaid
erDiagram
    festival {
        int id_festival PK
        varchar nombre_festival
        date dia_inicio
    }
    edicion_festival {
        varchar id_edicion_festival PK
        int id_festival FK
        int num_edicion_festival
        date dia_inicio
        date dia_termino
        varchar observacion_e_f
    }
    pais {
        varchar id_pais PK
        varchar nombre_pais
    }
    persona {
        int id_persona PK
        varchar nombre_artistico
        varchar nombre_real
        varchar apellido_real
        genero_enum genero
        varchar lugar_origen
        date fecha_nacimiento_p
        date fecha_muerte_p
    }
    nacionalidad {
        int id_persona PK,FK
        varchar id_pais PK,FK
        int nacionalidad_orden
    }
    elenco_humor {
        int id_elenco_humor PK
        varchar nombre_elenco_humor
        tipo_elenco_enum tipo_elenco_humor
    }
    integrante_elenco_humor {
        int id_elenco_humor PK,FK
        int id_persona PK,FK
        date fecha_inicio
        date fecha_fin
    }
    elenco_animador {
        int id_elenco_animador PK
        varchar comentario
    }
    integrante_elenco_animador {
        int id_elenco_animador PK,FK
        int id_persona PK,FK
    }
    galardon {
        int id_galardon PK
        varchar nombre_galardon
        int id_festival FK
        date dia_primera_entrega
        date dia_ultima_entrega
        varchar tipo_entrega
        varchar comentario
    }
    presentacion {
        int id_presentacion PK
        varchar id_edicion_festival FK
        int id_elenco_animador FK
        int id_elenco_humor FK
        date fecha_presentacion
        boolean completada
        interval duracion
        varchar observacion
        boolean participacion_animador
        videoregistro_enum videoregistro
        text url_youtube
    }
    presentacion_galardon {
        int id_presentacion PK,FK
        int id_galardon PK,FK
        int cantidad_galardon
    }
    colaboracion {
        int id_persona PK,FK
        int id_presentacion PK,FK
        colaboracion_enum tipo
        varchar comentario
    }

    festival ||--o{ edicion_festival : "tiene ediciones"
    festival ||--o{ galardon : "otorga galardones"
    edicion_festival ||--o{ presentacion : "incluye presentaciones"
    pais ||--o{ nacionalidad : "clasifica"
    persona ||--o{ nacionalidad : "tiene nacionalidades"
    persona ||--o{ integrante_elenco_humor : "integra elencos"
    elenco_humor ||--o{ integrante_elenco_humor : "se compone de"
    persona ||--o{ integrante_elenco_animador : "integra animaciones"
    elenco_animador ||--o{ integrante_elenco_animador : "se compone de"
    elenco_animador ||--o{ presentacion : "anima"
    elenco_humor ||--o{ presentacion : "protagoniza"
    presentacion ||--o{ presentacion_galardon : "obtiene"
    galardon ||--o{ presentacion_galardon : "se entrega en"
    persona ||--o{ colaboracion : "colabora"
    presentacion ||--o{ colaboracion : "recibe colaboración"
```

## 3. Diccionario de datos

> La nulabilidad flexible corresponde a la decisión DS-06: solo son `NOT NULL` las PK (incluidas las de PK compuestas) y las FK estructurales; el resto de atributos descriptivos es nullable.

### 3.1 `festival`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_festival` | `int` | No | PK, `GENERATED ALWAYS AS IDENTITY` | Identificador del festival. |
| `nombre_festival` | `varchar(120)` | Sí | — | Nombre oficial del festival. |
| `dia_inicio` | `date` | Sí | — | Fecha de inicio histórica del festival; actualmente `NULL` (pendiente en `datos_por_confirmar.xlsx`). |

### 3.2 `edicion_festival`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_edicion_festival` | `varchar(7)` | No | PK | Código manual de edición, p. ej. `FVM2026`, `FVM2025`. |
| `id_festival` | `int` | No | FK → `festival(id_festival)` | Festival al que pertenece la edición. |
| `num_edicion_festival` | `int` | Sí | `UNIQUE (id_festival, num_edicion_festival)` | Número de edición (65 para 2026, 64 para 2025). |
| `dia_inicio` | `date` | Sí | `CHECK (dia_inicio <= dia_termino)` | Fecha de inicio de la edición. |
| `dia_termino` | `date` | Sí | `CHECK (dia_inicio <= dia_termino)` | Fecha de término de la edición. |
| `observacion_e_f` | `varchar(200)` | Sí | — | Observación de la edición; actualmente `NULL`. |

### 3.3 `pais`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_pais` | `varchar(5)` | No | PK | Código del país (`CL`, `EC`, `VE`). |
| `nombre_pais` | `varchar(100)` | Sí | `UNIQUE` | Nombre del país. |

### 3.4 `persona`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_persona` | `int` | No | PK, `GENERATED ALWAYS AS IDENTITY` | Identificador de la persona. |
| `nombre_artistico` | `varchar(50)` | Sí | — | Nombre artístico, si existe. |
| `nombre_real` | `varchar(50)` | Sí | — | Primer nombre real. |
| `nombre_real2` | `varchar(50)` | Sí | — | Segundo nombre real, si existe. |
| `apellido_real` | `varchar(50)` | Sí | — | Primer apellido real. |
| `apellido_real2` | `varchar(50)` | Sí | — | Segundo apellido real, si existe. |
| `genero` | `genero_enum` | Sí | Valores finales: `Masculino`, `Femenino`, `Divergencias` | Género registrado en la fuente. |
| `lugar_origen` | `varchar(100)` | Sí | — | Lugar de origen o ciudad registrada. |
| `fecha_nacimiento_p` | `date` | Sí | `CHECK (fecha_nacimiento_p <= CURRENT_DATE)` | Fecha de nacimiento. |
| `fecha_muerte_p` | `date` | Sí | `CHECK (fecha_muerte_p IS NULL OR fecha_muerte_p > fecha_nacimiento_p)` | Fecha de fallecimiento, si corresponde. |

### 3.5 `nacionalidad`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_persona` | `int` | No | PK compuesta, FK → `persona(id_persona)` | Persona. |
| `id_pais` | `varchar(5)` | No | PK compuesta, FK → `pais(id_pais)` | País de nacionalidad. |
| `nacionalidad_orden` | `int` | Sí | — | Orden de la nacionalidad: `1` principal, `2` segunda. |

### 3.6 `elenco_humor`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_elenco_humor` | `int` | No | PK, `GENERATED ALWAYS AS IDENTITY` | Identificador del elenco de humor. |
| `nombre_elenco_humor` | `varchar(100)` | Sí | — | Nombre del elenco. |
| `tipo_elenco_humor` | `tipo_elenco_enum` | Sí | `Individual`, `Pareja`, `Trío`, `Cuarteto`, `Gran Elenco` | Tipo de elenco. |

### 3.7 `integrante_elenco_humor`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_elenco_humor` | `int` | No | PK compuesta, FK → `elenco_humor(id_elenco_humor)` | Elenco de humor. |
| `id_persona` | `int` | No | PK compuesta, FK → `persona(id_persona)` | Persona integrante. |
| `fecha_inicio` | `date` | Sí | `CHECK (fecha_fin IS NULL OR fecha_inicio < fecha_fin)` | Inicio de vigencia; en la carga inicial se usó la fecha de presentación. |
| `fecha_fin` | `date` | Sí | `CHECK (fecha_fin IS NULL OR fecha_inicio < fecha_fin)` | Fin de vigencia, si corresponde. |

### 3.8 `elenco_animador`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_elenco_animador` | `int` | No | PK, `GENERATED ALWAYS AS IDENTITY` | Identificador del elenco de animadores. |
| `comentario` | `varchar(200)` | Sí | — | Comentario descriptivo; para la carga inicial: `Araneda y Doggenweiler`. |

### 3.9 `integrante_elenco_animador`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_elenco_animador` | `int` | No | PK compuesta, FK → `elenco_animador(id_elenco_animador)` | Elenco de animadores. |
| `id_persona` | `int` | No | PK compuesta, FK → `persona(id_persona)` | Persona animadora. |

### 3.10 `galardon`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_galardon` | `int` | No | PK, `GENERATED ALWAYS AS IDENTITY` | Identificador del galardón. |
| `nombre_galardon` | `varchar(100)` | Sí | `UNIQUE` | Nombre del galardón. |
| `id_festival` | `int` | No | FK → `festival(id_festival)` | Festival que entrega el galardón. |
| `dia_primera_entrega` | `date` | Sí | `chk_dia_ultima_entrega`: `dia_primera_entrega <= dia_ultima_entrega` | Primera entrega del galardón a un show de humor. |
| `dia_ultima_entrega` | `date` | Sí | `chk_dia_ultima_entrega`: `dia_primera_entrega <= dia_ultima_entrega` | Última entrega registrada a un show de humor. |
| `tipo_entrega` | `varchar(20)` | Sí | `CHECK (tipo_entrega IN ('Publico', 'Especial'))` | Tipo de entrega. |
| `comentario` | `varchar(200)` | Sí | — | Aclaración sobre las fechas o el galardón. |

### 3.11 `presentacion`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_presentacion` | `int` | No | PK, `GENERATED ALWAYS AS IDENTITY` | Identificador de la presentación. |
| `id_edicion_festival` | `varchar(7)` | No | FK → `edicion_festival(id_edicion_festival)` | Edición en la que ocurre. |
| `id_elenco_animador` | `int` | No | FK → `elenco_animador(id_elenco_animador)` | Elenco de animadores de la presentación. |
| `id_elenco_humor` | `int` | No | FK → `elenco_humor(id_elenco_humor)` | Elenco de humor que se presenta. |
| `fecha_presentacion` | `date` | Sí | — | Fecha de la presentación. |
| `completada` | `boolean` | Sí | `DEFAULT TRUE` | `false` = rutina no completada o interrumpida por cualquier causa. |
| `duracion` | `interval` | Sí | — | Duración del registro oficial de YouTube. |
| `observacion` | `varchar(200)` | Sí | — | Detalle de la presentación o de su interrupción. |
| `participacion_animador` | `boolean` | Sí | `DEFAULT FALSE` | Si los animadores participaron en la rutina. |
| `videoregistro` | `videoregistro_enum` | Sí | `Completo`, `Parcial`, `Perdido` | Estado del videoregistro. |
| `url_youtube` | `text` | Sí | — | Enlace principal al video en YouTube. |

### 3.12 `presentacion_galardon`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_presentacion` | `int` | No | PK compuesta, FK → `presentacion(id_presentacion)` | Presentación premiada. |
| `id_galardon` | `int` | No | PK compuesta, FK → `galardon(id_galardon)` | Galardón obtenido. |
| `cantidad_galardon` | `int` | Sí | `DEFAULT 1`, `CHECK (cantidad_galardon > 0)` | Cantidad de galardones obtenidos. |

### 3.13 `colaboracion`

| Columna | Tipo | Null | Restricciones / default | Descripción |
|---|---|---|---|---|
| `id_persona` | `int` | No | PK compuesta `(id_presentacion, id_persona)`, FK → `persona(id_persona)` | Persona que colabora. |
| `id_presentacion` | `int` | No | PK compuesta `(id_presentacion, id_persona)`, FK → `presentacion(id_presentacion)` | Presentación en la que colabora. |
| `tipo` | `colaboracion_enum` | Sí | `Bandejero`, `Humorista Invitado`, `Artista Invitado` | Tipo de colaboración. |
| `comentario` | `varchar(200)` | Sí | — | Detalle de la colaboración. |

## 4. Tipos ENUM ejecutados

| ENUM | Valores finales | Observación |
|---|---|---|
| `genero_enum` | `Masculino`, `Femenino`, `Divergencias` | `001` creó el tipo con `Ninguno de los anteriores`; `002_ajuste_enum_genero.sql` lo recreó para reemplazarlo por `Divergencias`. |
| `tipo_elenco_enum` | `Individual`, `Pareja`, `Trío`, `Cuarteto`, `Gran Elenco` | — |
| `videoregistro_enum` | `Completo`, `Parcial`, `Perdido` | — |
| `colaboracion_enum` | `Bandejero`, `Humorista Invitado`, `Artista Invitado` | — |

## 5. Tablas y tipos diferidos

No fueron creados en el esquema del Sprint 0:

| Objeto diferido | Motivo | Retoma aproximada |
|---|---|---|
| `usuario` y perfil | Requiere Supabase Auth y funcionalidad de cuentas. | Hito 3 |
| `calificacion_presentacion`, `calificacion_elenco` | Funcionalidad de calificaciones de usuarios. | Hito 3 |
| `sugerencia` y enums asociados | Aportes y moderación. | Hito 4 |
| `separacion` | No es necesaria para consultar una edición; requiere revisar su PK/FK antes de crearla. | Al mostrar historia de elencos |
| `frase_amada`, `calificacion_frase_amada` | Frases célebres y votaciones. | Hito 4 |
| `recurso_multimedia`, `recurso_multimedia_sistema` | En el Sprint 0 el video se resuelve con `presentacion.url_youtube`. | Cuando se necesite multimedia compleja |

## 6. Correspondencia con los archivos SQL

| Archivo | Tipo | Qué hace |
|---|---|---|
| `app/esquema_db/001_esquema_minimo.sql` | Migración | Crea los 4 enums y las 13 tablas con PK, FK, UNIQUE y CHECK. |
| `app/esquema_db/002_ajuste_enum_genero.sql` | Migración | Recrea `genero_enum` con `Masculino`, `Femenino` y `Divergencias`. |
| `app/esquema_db/003_seed_catalogos_base.sql` | Seed | Carga festival, ediciones `FVM2026` y `FVM2025`, países y galardones. |
| `app/esquema_db/004_seed_personas_elencos.sql` | Seed | Carga personas, nacionalidades, elencos de humor, integrantes, animadores y sus integrantes. |
| `app/esquema_db/005_seed_presentaciones.sql` | Seed | Carga presentaciones, premios y enlaces de YouTube. |
| `app/esquema_db/consultas_verificacion.sql` | Consultas | Verificación de solo lectura con JOINs; no modifica la base. |

Los resultados de la verificación están registrados en `documentacion/03_verificacion_sprint0.md`.
