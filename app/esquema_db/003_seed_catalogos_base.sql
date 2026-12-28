-- =============================================================================
-- Humor Chile — Sprint 0 / HU0.5
-- 003_seed_catalogos_base.sql
--
-- Carga los catálogos base y las ediciones iniciales FVM2026 y FVM2025.
-- Fuente: documentacion/datos/datos_fuente_humor_chile.xlsx
--   - Hoja edicion: FVM2026 (número 65, 2026-02-22 a 2026-02-27) y
--     FVM2025 (número 64, 2025-02-23 a 2025-03-01).
--   - Hoja Pais: Chile (CL), Ecuador (EC), Venezuela (VE).
--   - Hoja Galardon: Gaviota de Plata y Gaviota de Oro.
--
-- Criterios de curaduría:
--   - festival.dia_inicio queda NULL porque no está registrado en la fuente.
--   - El valor 'publico' de la hoja Galardon se normaliza a 'Publico' para
--     cumplir el CHECK de galardon.tipo_entrega.
--   - Las fechas de los galardones corresponden a la primera y última entrega
--     de cada galardón a un show de humor (aclaración registrada en la fuente).
-- =============================================================================

BEGIN;

INSERT INTO festival (nombre_festival, dia_inicio)
VALUES ('Festival Internacional de la Canción de Viña del Mar', NULL);

INSERT INTO edicion_festival (
    id_edicion_festival,
    id_festival,
    num_edicion_festival,
    dia_inicio,
    dia_termino,
    observacion_e_f
)
VALUES
    (
        'FVM2026',
        (SELECT id_festival
           FROM festival
          WHERE nombre_festival = 'Festival Internacional de la Canción de Viña del Mar'),
        65,
        DATE '2026-02-22',
        DATE '2026-02-27',
        NULL
    ),
    (
        'FVM2025',
        (SELECT id_festival
           FROM festival
          WHERE nombre_festival = 'Festival Internacional de la Canción de Viña del Mar'),
        64,
        DATE '2025-02-23',
        DATE '2025-03-01',
        NULL
    );

INSERT INTO pais (id_pais, nombre_pais)
VALUES
    ('CL', 'Chile'),
    ('EC', 'Ecuador'),
    ('VE', 'Venezuela');

INSERT INTO galardon (
    nombre_galardon,
    id_festival,
    dia_primera_entrega,
    dia_ultima_entrega,
    tipo_entrega,
    comentario
)
VALUES
    (
        'Gaviota de Plata',
        (SELECT id_festival
           FROM festival
          WHERE nombre_festival = 'Festival Internacional de la Canción de Viña del Mar'),
        DATE '1971-02-17',
        DATE '2026-02-27',
        'Publico',
        'Fechas corresponden a la primera y última entrega del galardón a un show de humor.'
    ),
    (
        'Gaviota de Oro',
        (SELECT id_festival
           FROM festival
          WHERE nombre_festival = 'Festival Internacional de la Canción de Viña del Mar'),
        DATE '2001-02-24',
        DATE '2026-02-27',
        'Publico',
        'Fechas corresponden a la primera y última entrega del galardón a un show de humor.'
    );

COMMIT;
