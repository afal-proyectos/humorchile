-- =============================================================================
-- Humor Chile — Sprint 0 / HU0.4
-- 001_esquema_minimo.sql
--
-- Esquema mínimo del Hito 0 (solo lectura): 13 tablas y 4 enums.
-- Referencias:
--   - Decisiones: documentacion/01_bl_sprint0.md (DS-01 a DS-09)
--   - Guía base: documentacion/previos/04_guia_supabase.sql
--
-- Criterios aplicados:
--   - Edición con PK manual varchar(7) (p. ej. FVM2026).
--   - Enlace de video en presentacion.url_youtube (text, nullable).
--   - Solo presentacion.completada (false = rutina interrumpida).
--   - Nulabilidad flexible (Hitos 0–2): NOT NULL solo en PK, columnas de
--     PK compuestas y FK de relación estructural.
--   - Sin tablas de usuarios, calificaciones, sugerencias, separacion,
--     frases ni multimedia compleja.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Tipos ENUM
-- -----------------------------------------------------------------------------

CREATE TYPE genero_enum AS ENUM (
    'Masculino',
    'Femenino',
    'Ninguno de los anteriores'
);

CREATE TYPE tipo_elenco_enum AS ENUM (
    'Individual',
    'Pareja',
    'Trío',
    'Cuarteto',
    'Gran Elenco'
);

CREATE TYPE videoregistro_enum AS ENUM (
    'Completo',
    'Parcial',
    'Perdido'
);

CREATE TYPE colaboracion_enum AS ENUM (
    'Bandejero',
    'Humorista Invitado',
    'Artista Invitado'
);

-- -----------------------------------------------------------------------------
-- Festival y ediciones
-- -----------------------------------------------------------------------------

CREATE TABLE festival (
    id_festival int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_festival varchar(120),
    dia_inicio date
);

CREATE TABLE edicion_festival (
    id_edicion_festival varchar(7) PRIMARY KEY,  -- Código manual, p. ej. FVM2026
    id_festival int NOT NULL,
    num_edicion_festival int,
    dia_inicio date,
    dia_termino date,
    observacion_e_f varchar(200),

    CONSTRAINT fk_edicion_festival_festival FOREIGN KEY (id_festival)
        REFERENCES festival(id_festival),
    CONSTRAINT uq_festival_edicion_y_numero UNIQUE (id_festival, num_edicion_festival),
    CONSTRAINT chk_fechas_edicion CHECK (dia_inicio <= dia_termino)
);

-- -----------------------------------------------------------------------------
-- Personas y países
-- -----------------------------------------------------------------------------

CREATE TABLE pais (
    id_pais varchar(5) PRIMARY KEY,
    nombre_pais varchar(100) UNIQUE
);

CREATE TABLE persona (
    id_persona int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_artistico varchar(50),
    nombre_real varchar(50),
    nombre_real2 varchar(50),
    apellido_real varchar(50),
    apellido_real2 varchar(50),
    genero genero_enum,
    lugar_origen varchar(100),
    fecha_nacimiento_p date,
    fecha_muerte_p date,

    CONSTRAINT chk_fecha_muerte_p CHECK (fecha_muerte_p IS NULL OR fecha_muerte_p > fecha_nacimiento_p),
    CONSTRAINT chk_fecha_nacimiento_p CHECK (fecha_nacimiento_p <= CURRENT_DATE)
);

CREATE TABLE nacionalidad (
    id_persona int NOT NULL,
    id_pais varchar(5) NOT NULL,
    nacionalidad_orden int,

    CONSTRAINT pk_nacionalidad PRIMARY KEY (id_persona, id_pais),
    CONSTRAINT fk_nacionalidad_persona FOREIGN KEY (id_persona)
        REFERENCES persona(id_persona),
    CONSTRAINT fk_nacionalidad_pais FOREIGN KEY (id_pais)
        REFERENCES pais(id_pais)
);

-- -----------------------------------------------------------------------------
-- Elencos de humor y animadores
-- -----------------------------------------------------------------------------

CREATE TABLE elenco_humor (
    id_elenco_humor int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_elenco_humor varchar(100),
    tipo_elenco_humor tipo_elenco_enum
);

CREATE TABLE integrante_elenco_humor (
    id_elenco_humor int NOT NULL,
    id_persona int NOT NULL,
    fecha_inicio date,
    fecha_fin date,

    CONSTRAINT pk_integrante_elenco_humor PRIMARY KEY (id_elenco_humor, id_persona),
    CONSTRAINT fk_integrante_elenco_humor_elenco FOREIGN KEY (id_elenco_humor)
        REFERENCES elenco_humor(id_elenco_humor),
    CONSTRAINT fk_integrante_elenco_humor_persona FOREIGN KEY (id_persona)
        REFERENCES persona(id_persona),
    CONSTRAINT chk_fechas_integrante CHECK (fecha_fin IS NULL OR fecha_inicio < fecha_fin)
);

CREATE TABLE elenco_animador (
    id_elenco_animador int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    comentario varchar(200)
);

CREATE TABLE integrante_elenco_animador (
    id_elenco_animador int NOT NULL,
    id_persona int NOT NULL,

    CONSTRAINT pk_integrante_elenco_animador PRIMARY KEY (id_elenco_animador, id_persona),
    CONSTRAINT fk_integrante_elenco_animador_elenco FOREIGN KEY (id_elenco_animador)
        REFERENCES elenco_animador(id_elenco_animador),
    CONSTRAINT fk_integrante_elenco_animador_persona FOREIGN KEY (id_persona)
        REFERENCES persona(id_persona)
);

-- -----------------------------------------------------------------------------
-- Premios
-- -----------------------------------------------------------------------------

CREATE TABLE galardon (
    id_galardon int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_galardon varchar(100) UNIQUE,
    id_festival int NOT NULL,
    dia_primera_entrega date,
    dia_ultima_entrega date,
    tipo_entrega varchar(20),
    comentario varchar(200),

    CONSTRAINT fk_galardon_festival FOREIGN KEY (id_festival)
        REFERENCES festival(id_festival),
    CONSTRAINT chk_dia_ultima_entrega CHECK (dia_primera_entrega <= dia_ultima_entrega),
    CONSTRAINT chk_tipo_entrega CHECK (tipo_entrega IN ('Publico', 'Especial'))
);

-- -----------------------------------------------------------------------------
-- Tabla estrella: presentaciones
-- -----------------------------------------------------------------------------

CREATE TABLE presentacion (
    id_presentacion int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_edicion_festival varchar(7) NOT NULL,
    id_elenco_animador int NOT NULL,
    id_elenco_humor int NOT NULL,
    fecha_presentacion date,
    completada boolean DEFAULT TRUE,
    duracion interval,
    observacion varchar(200),
    participacion_animador boolean DEFAULT FALSE,
    videoregistro videoregistro_enum,
    url_youtube text,

    CONSTRAINT fk_presentacion_edicion_festival FOREIGN KEY (id_edicion_festival)
        REFERENCES edicion_festival(id_edicion_festival),
    CONSTRAINT fk_presentacion_elenco_animador FOREIGN KEY (id_elenco_animador)
        REFERENCES elenco_animador(id_elenco_animador),
    CONSTRAINT fk_presentacion_elenco_humor FOREIGN KEY (id_elenco_humor)
        REFERENCES elenco_humor(id_elenco_humor)
);

CREATE TABLE presentacion_galardon (
    id_presentacion int NOT NULL,
    id_galardon int NOT NULL,
    cantidad_galardon int DEFAULT 1,

    CONSTRAINT pk_presentacion_galardon PRIMARY KEY (id_presentacion, id_galardon),
    CONSTRAINT fk_presentacion_galardon_presentacion FOREIGN KEY (id_presentacion)
        REFERENCES presentacion(id_presentacion),
    CONSTRAINT fk_presentacion_galardon_galardon FOREIGN KEY (id_galardon)
        REFERENCES galardon(id_galardon),
    CONSTRAINT chk_cantidad_galardon CHECK (cantidad_galardon > 0)
);

-- -----------------------------------------------------------------------------
-- Colaboradores de una presentación
-- -----------------------------------------------------------------------------

CREATE TABLE colaboracion (
    id_persona int NOT NULL,
    id_presentacion int NOT NULL,
    tipo colaboracion_enum,
    comentario varchar(200),

    CONSTRAINT pk_colaboracion PRIMARY KEY (id_presentacion, id_persona),
    CONSTRAINT fk_colaboracion_persona FOREIGN KEY (id_persona)
        REFERENCES persona(id_persona),
    CONSTRAINT fk_colaboracion_presentacion FOREIGN KEY (id_presentacion)
        REFERENCES presentacion(id_presentacion)
);
