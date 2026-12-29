-- =============================================================================
-- Humor Chile — Sprint 0 / HU0.6
-- 004_seed_personas_elencos.sql
--
-- Carga personas, nacionalidades, elencos de humor, integrantes y elenco de
-- animadores para las ediciones FVM2026 y FVM2025.
--
-- Requiere: 001_esquema_minimo.sql, 002_ajuste_enum_genero.sql y
--           003_seed_catalogos_base.sql.
-- Fuente: documentacion/datos/datos_fuente_humor_chile.xlsx
--   - Hojas Personas y Presentacion; URLs completas en la hoja Fuente.
--
-- Criterios de curaduría:
--   - 12 elencos de humor individuales (6 por edición), con un integrante cada
--     uno.
--   - integrante_elenco_humor.fecha_inicio = fecha de la presentación del
--     elenco en el Excel; fecha_fin = NULL (sin evidencia de término).
--   - Un único elenco_animador ('Araneda y Doggenweiler') con Karen
--     Doggenweiler y Rafael Araneda, compartido por ambas ediciones.
--   - Pam Pam: fecha_nacimiento_p = NULL; el Excel solo indica que posiblemente
--     nació en 1985, sin una fecha exacta respaldada.
--   - George Harris: nombre_artistico = NULL porque la celda está vacía en el
--     Excel; se conserva el apellido_real tal como figura ('Gonzalés').
--   - nacionalidad_orden: 1 = nacionalidad principal; 2 = segunda nacionalidad.
--   - No se inventan colaboraciones ni fechas de fallecimiento.
-- =============================================================================

BEGIN;

-- -----------------------------------------------------------------------------
-- Personas (14: 12 humoristas y 2 animadores)
-- -----------------------------------------------------------------------------

INSERT INTO persona (
    nombre_artistico,
    nombre_real,
    apellido_real,
    genero,
    lugar_origen,
    fecha_nacimiento_p
)
VALUES
    ('Stefan Kramer', 'Stefan', 'Kramer', 'Masculino', 'Santiago', DATE '1982-02-19'),
    ('Rodrigo Villegas', 'Rodrigo', 'Villegas', 'Masculino', 'Antofagasta', DATE '1976-03-12'),
    ('Esteban Düch', 'Esteban', 'Urdaneta', 'Masculino', 'Maracaibo', DATE '1992-12-12'),
    ('Asskha Sumathra', 'Óscar', 'Guzmán', 'Divergencias', 'Santiago', DATE '1979-11-10'),
    ('Piare con P', 'Pauline', 'Echeverría', 'Femenino', 'Santiago', DATE '1983-06-01'),
    ('Pastor Rocha', 'Santiago', 'Endara', 'Masculino', 'Ecuador', DATE '1990-05-19'),
    (NULL, 'Karen', 'Doggenweiler', 'Femenino', 'Santiago', DATE '1969-08-27'),
    (NULL, 'Rafael', 'Araneda', 'Masculino', 'Santiago', DATE '1969-09-18'),
    ('George Harris', 'Jorge', 'Gonzalés', 'Masculino', 'Caracas', DATE '1976-09-14'),
    ('Chiqui Aguayo', 'Daniela', 'Aguayo', 'Femenino', 'Santiago', DATE '1980-06-11'),
    ('Edo Caroe', 'Eduardo', 'Carrasco', 'Masculino', 'Temuco', DATE '1986-07-19'),
    ('Juan Pablo López', 'Juan', 'López', 'Masculino', 'Santiago', DATE '1975-01-06'),
    ('Pam Pam', 'Pamela', 'Cisternas', 'Femenino', 'Santiago', Null),
    ('Pedro Ruminot', 'Pedro', 'Ruminot', 'Masculino', 'Santiago', DATE '1985-02-04');

-- -----------------------------------------------------------------------------
-- Nacionalidades (15 filas: 14 principales + segunda nacionalidad de Pastor)
-- -----------------------------------------------------------------------------

INSERT INTO nacionalidad (id_persona, id_pais, nacionalidad_orden)
SELECT p.id_persona, pa.id_pais, v.nacionalidad_orden
FROM (
    VALUES
        ('Stefan', 'Kramer', 'CL', 1),
        ('Rodrigo', 'Villegas', 'CL', 1),
        ('Esteban', 'Urdaneta', 'VE', 1),
        ('Óscar', 'Guzmán', 'CL', 1),
        ('Pauline', 'Echeverría', 'CL', 1),
        ('Santiago', 'Endara', 'CL', 1),
        ('Santiago', 'Endara', 'EC', 2),
        ('Karen', 'Doggenweiler', 'CL', 1),
        ('Rafael', 'Araneda', 'CL', 1),
        ('Jorge', 'Gonzalés', 'VE', 1),
        ('Daniela', 'Aguayo', 'CL', 1),
        ('Eduardo', 'Carrasco', 'CL', 1),
        ('Juan', 'López', 'CL', 1),
        ('Pamela', 'Cisternas', 'CL', 1),
        ('Pedro', 'Ruminot', 'CL', 1)
) AS v(nombre_real, apellido_real, id_pais, nacionalidad_orden)
JOIN persona p
  ON p.nombre_real = v.nombre_real
 AND p.apellido_real = v.apellido_real
JOIN pais pa
  ON pa.id_pais = v.id_pais;

-- -----------------------------------------------------------------------------
-- Elencos de humor (12 individuales: 6 de FVM2026 y 6 de FVM2025)
-- -----------------------------------------------------------------------------

INSERT INTO elenco_humor (nombre_elenco_humor, tipo_elenco_humor)
VALUES
    ('Stefan Kramer', 'Individual'),
    ('Rodrigo Villegas', 'Individual'),
    ('Esteban Düch', 'Individual'),
    ('Asskha Sumathra', 'Individual'),
    ('Piare con P', 'Individual'),
    ('Pastor Rocha', 'Individual'),
    ('George Harris', 'Individual'),
    ('Chiqui Aguayo', 'Individual'),
    ('Edo Caroe', 'Individual'),
    ('Juan Pablo López', 'Individual'),
    ('Pam Pam', 'Individual'),
    ('Pedro Ruminot', 'Individual');

-- -----------------------------------------------------------------------------
-- Integrantes de los elencos de humor
-- -----------------------------------------------------------------------------

INSERT INTO integrante_elenco_humor (id_elenco_humor, id_persona, fecha_inicio)
SELECT eh.id_elenco_humor, p.id_persona, v.fecha_inicio
FROM (
    VALUES
        ('Stefan Kramer', 'Stefan', 'Kramer', DATE '2026-02-22'),
        ('Rodrigo Villegas', 'Rodrigo', 'Villegas', DATE '2026-02-23'),
        ('Esteban Düch', 'Esteban', 'Urdaneta', DATE '2026-02-24'),
        ('Asskha Sumathra', 'Óscar', 'Guzmán', DATE '2026-02-25'),
        ('Piare con P', 'Pauline', 'Echeverría', DATE '2026-02-26'),
        ('Pastor Rocha', 'Santiago', 'Endara', DATE '2026-02-27'),
        ('George Harris', 'Jorge', 'Gonzalés', DATE '2025-02-23'),
        ('Chiqui Aguayo', 'Daniela', 'Aguayo', DATE '2025-02-24'),
        ('Edo Caroe', 'Eduardo', 'Carrasco', DATE '2025-02-26'),
        ('Juan Pablo López', 'Juan', 'López', DATE '2025-02-27'),
        ('Pam Pam', 'Pamela', 'Cisternas', DATE '2025-02-28'),
        ('Pedro Ruminot', 'Pedro', 'Ruminot', DATE '2025-03-01')
) AS v(nombre_elenco, nombre_real, apellido_real, fecha_inicio)
JOIN elenco_humor eh
  ON eh.nombre_elenco_humor = v.nombre_elenco
JOIN persona p
  ON p.nombre_real = v.nombre_real
 AND p.apellido_real = v.apellido_real;

-- -----------------------------------------------------------------------------
-- Elenco de animadores y sus integrantes
-- -----------------------------------------------------------------------------

INSERT INTO elenco_animador (comentario)
VALUES ('Araneda y Doggenweiler');

INSERT INTO integrante_elenco_animador (id_elenco_animador, id_persona)
SELECT ea.id_elenco_animador, p.id_persona
FROM (
    VALUES
        ('Karen', 'Doggenweiler'),
        ('Rafael', 'Araneda')
) AS v(nombre_real, apellido_real)
JOIN persona p
  ON p.nombre_real = v.nombre_real
 AND p.apellido_real = v.apellido_real
JOIN elenco_animador ea
  ON ea.comentario = 'Araneda y Doggenweiler';

COMMIT;
