-- =============================================================================
-- Humor Chile — Sprint 0 / HU0.7
-- 005_seed_presentaciones.sql
--
-- Carga las 12 presentaciones de humor (6 de FVM2026 y 6 de FVM2025), sus
-- premios obtenidos y los enlaces a YouTube.
--
-- Requiere: 001_esquema_minimo.sql, 002_ajuste_enum_genero.sql,
--           003_seed_catalogos_base.sql y 004_seed_personas_elencos.sql.
-- Fuente: documentacion/datos/datos_fuente_humor_chile.xlsx
--   - Hojas Presentacion, Galardon y Fuente.
--
-- Criterios de curaduría:
--   - duracion = duración del registro oficial de YouTube, convertida a interval.
--   - completada y observacion se toman del Excel. Asskha Sumathra (FVM2026) y
--     George Harris (FVM2025) quedan con completada = FALSE; la observación de
--     George Harris está vacía en la fuente (registrada en
--     documentacion/datos/datos_por_confirmar.xlsx).
--   - participacion_animador = FALSE y videoregistro = 'Completo' en las 12.
--   - Premios según el Excel: George Harris sin premios; Pam Pam solo Gaviota
--     de Plata; el resto con 1 Gaviota de Plata y 1 Gaviota de Oro.
--   - No se insertan filas en colaboracion porque la fuente no registra
--     colaboradores (registrado en datos_por_confirmar.xlsx).
-- =============================================================================

BEGIN;

-- -----------------------------------------------------------------------------
-- Presentaciones (12)
-- -----------------------------------------------------------------------------

INSERT INTO presentacion (
    id_edicion_festival,
    id_elenco_animador,
    id_elenco_humor,
    fecha_presentacion,
    completada,
    duracion,
    observacion,
    participacion_animador,
    videoregistro,
    url_youtube
)
SELECT
    v.id_edicion_festival::varchar(7),
    ea.id_elenco_animador,
    eh.id_elenco_humor,
    v.fecha_presentacion,
    v.completada,
    v.duracion,
    v.observacion::varchar(200),
    v.participacion_animador,
    v.videoregistro::videoregistro_enum,
    v.url_youtube::text
FROM (
    VALUES
        (
            'FVM2026', 'Stefan Kramer', DATE '2026-02-22', TRUE,
            INTERVAL '1 hour 32 minutes', NULL, FALSE, 'Completo',
            'https://youtu.be/ZPFoeH_X3YI'
        ),
        (
            'FVM2026', 'Rodrigo Villegas', DATE '2026-02-23', TRUE,
            INTERVAL '1 hour 3 minutes', NULL, FALSE, 'Completo',
            'https://youtu.be/oaft42hRaPQ'
        ),
        (
            'FVM2026', 'Esteban Düch', DATE '2026-02-24', TRUE,
            INTERVAL '1 hour 15 minutes', NULL, FALSE, 'Completo',
            'https://youtu.be/vO3UlzlyCL0'
        ),
        (
            'FVM2026', 'Asskha Sumathra', DATE '2026-02-25', FALSE,
            INTERVAL '50 minutes',
            'Al salir demasiado del guión, la producción decidió cortar su rutina.',
            FALSE, 'Completo', 'https://youtu.be/VE3vKX_QcXU'
        ),
        (
            'FVM2026', 'Piare con P', DATE '2026-02-26', TRUE,
            INTERVAL '1 hour 2 minutes', NULL, FALSE, 'Completo',
            'https://youtu.be/-ed1PAJtFEk'
        ),
        (
            'FVM2026', 'Pastor Rocha', DATE '2026-02-27', TRUE,
            INTERVAL '1 hour 20 minutes', NULL, FALSE, 'Completo',
            'https://youtu.be/QyRf6yAWYNk'
        ),
        (
            'FVM2025', 'George Harris', DATE '2025-02-23', FALSE,
            INTERVAL '49 minutes', NULL, FALSE, 'Completo',
            'https://youtu.be/i_qWq7R5Exs'
        ),
        (
            'FVM2025', 'Chiqui Aguayo', DATE '2025-02-24', TRUE,
            INTERVAL '1 hour 7 minutes', NULL, FALSE, 'Completo',
            'https://youtu.be/wc1GCnLAKjs'
        ),
        (
            'FVM2025', 'Edo Caroe', DATE '2025-02-26', TRUE,
            INTERVAL '1 hour 19 minutes', NULL, FALSE, 'Completo',
            'https://youtu.be/h_n4mC02nNw'
        ),
        (
            'FVM2025', 'Juan Pablo López', DATE '2025-02-27', TRUE,
            INTERVAL '1 hour 7 minutes', NULL, FALSE, 'Completo',
            'https://youtu.be/7SgQn6UHQMw'
        ),
        (
            'FVM2025', 'Pam Pam', DATE '2025-02-28', TRUE,
            INTERVAL '50 minutes', NULL, FALSE, 'Completo',
            'https://youtu.be/R1L1Cj5u7Gg'
        ),
        (
            'FVM2025', 'Pedro Ruminot', DATE '2025-03-01', TRUE,
            INTERVAL '1 hour 35 minutes',
            'Originalmente se debía presentar el 25 de febrero, pero un apagón eléctrico a nivel nacional obligó a postergar toda la noche al 1 de marzo.',
            FALSE, 'Completo', 'https://youtu.be/55da6L425cs'
        )
) AS v(
    id_edicion_festival,
    nombre_elenco,
    fecha_presentacion,
    completada,
    duracion,
    observacion,
    participacion_animador,
    videoregistro,
    url_youtube
)
JOIN edicion_festival ef
  ON ef.id_edicion_festival = v.id_edicion_festival
JOIN elenco_humor eh
  ON eh.nombre_elenco_humor = v.nombre_elenco
JOIN elenco_animador ea
  ON ea.comentario = 'Araneda y Doggenweiler';

-- -----------------------------------------------------------------------------
-- Premios obtenidos (21 filas: 12 de FVM2026 y 9 de FVM2025)
-- -----------------------------------------------------------------------------

INSERT INTO presentacion_galardon (id_presentacion, id_galardon, cantidad_galardon)
SELECT pr.id_presentacion, g.id_galardon, v.cantidad_galardon
FROM (
    VALUES
        (DATE '2026-02-22', 'Stefan Kramer', 'Gaviota de Plata', 1),
        (DATE '2026-02-22', 'Stefan Kramer', 'Gaviota de Oro', 1),
        (DATE '2026-02-23', 'Rodrigo Villegas', 'Gaviota de Plata', 1),
        (DATE '2026-02-23', 'Rodrigo Villegas', 'Gaviota de Oro', 1),
        (DATE '2026-02-24', 'Esteban Düch', 'Gaviota de Plata', 1),
        (DATE '2026-02-24', 'Esteban Düch', 'Gaviota de Oro', 1),
        (DATE '2026-02-25', 'Asskha Sumathra', 'Gaviota de Plata', 1),
        (DATE '2026-02-25', 'Asskha Sumathra', 'Gaviota de Oro', 1),
        (DATE '2026-02-26', 'Piare con P', 'Gaviota de Plata', 1),
        (DATE '2026-02-26', 'Piare con P', 'Gaviota de Oro', 1),
        (DATE '2026-02-27', 'Pastor Rocha', 'Gaviota de Plata', 1),
        (DATE '2026-02-27', 'Pastor Rocha', 'Gaviota de Oro', 1),
        (DATE '2025-02-24', 'Chiqui Aguayo', 'Gaviota de Plata', 1),
        (DATE '2025-02-24', 'Chiqui Aguayo', 'Gaviota de Oro', 1),
        (DATE '2025-02-26', 'Edo Caroe', 'Gaviota de Plata', 1),
        (DATE '2025-02-26', 'Edo Caroe', 'Gaviota de Oro', 1),
        (DATE '2025-02-27', 'Juan Pablo López', 'Gaviota de Plata', 1),
        (DATE '2025-02-27', 'Juan Pablo López', 'Gaviota de Oro', 1),
        (DATE '2025-02-28', 'Pam Pam', 'Gaviota de Plata', 1),
        (DATE '2025-03-01', 'Pedro Ruminot', 'Gaviota de Plata', 1),
        (DATE '2025-03-01', 'Pedro Ruminot', 'Gaviota de Oro', 1)
) AS v(fecha_presentacion, nombre_elenco, nombre_galardon, cantidad_galardon)
JOIN elenco_humor eh
  ON eh.nombre_elenco_humor = v.nombre_elenco
JOIN presentacion pr
  ON pr.id_elenco_humor = eh.id_elenco_humor
 AND pr.fecha_presentacion = v.fecha_presentacion
JOIN galardon g
  ON g.nombre_galardon = v.nombre_galardon;

COMMIT;
