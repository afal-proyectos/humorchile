-- =============================================================================
-- Humor Chile — Sprint 0 / HU0.8
-- consultas_verificacion.sql
--
-- Consultas de solo lectura para verificar la carga de FVM2026 y FVM2025.
-- No modifican datos y no forman parte de las migraciones.
--
-- Ejecutar cada consulta por separado en el SQL Editor de Supabase y registrar
-- los resultados en documentacion/03_verificacion_sprint0.md.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Q1. Resumen por edición: presentaciones cargadas por cada edición.
-- Resultado esperado: FVM2026 con 6 y FVM2025 con 6.
-- -----------------------------------------------------------------------------
SELECT
    ef.id_edicion_festival,
    f.nombre_festival,
    ef.num_edicion_festival,
    ef.dia_inicio,
    ef.dia_termino,
    COUNT(pr.id_presentacion) AS presentaciones
FROM edicion_festival ef
JOIN festival f
  ON f.id_festival = ef.id_festival
LEFT JOIN presentacion pr
  ON pr.id_edicion_festival = ef.id_edicion_festival
GROUP BY
    ef.id_edicion_festival,
    f.nombre_festival,
    ef.num_edicion_festival,
    ef.dia_inicio,
    ef.dia_termino
ORDER BY ef.id_edicion_festival DESC;

-- -----------------------------------------------------------------------------
-- Q2. Detalle completo por presentación: festival/edición, fecha, elenco de
-- humor e integrantes, animadores e integrantes, premios y enlace de YouTube.
-- Usa LEFT JOIN para los premios porque George Harris no tiene ninguno.
-- Resultado esperado: 12 filas (6 por edición), una por presentación.
-- -----------------------------------------------------------------------------
SELECT
    pr.id_presentacion,
    ef.id_edicion_festival,
    f.nombre_festival,
    pr.fecha_presentacion,
    eh.nombre_elenco_humor,
    eh.tipo_elenco_humor,
    string_agg(
        DISTINCT COALESCE(p.nombre_artistico, p.nombre_real || ' ' || p.apellido_real),
        ', '
    ) AS integrantes_humor,
    string_agg(
        DISTINCT COALESCE(pa.nombre_artistico, pa.nombre_real || ' ' || pa.apellido_real),
        ', '
    ) AS animadores,
    COALESCE(
        string_agg(
            DISTINCT g.nombre_galardon || ' x' || pg.cantidad_galardon,
            ', '
        ),
        'Sin premios'
    ) AS premios,
    pr.completada,
    pr.duracion,
    pr.videoregistro,
    pr.url_youtube
FROM presentacion pr
JOIN edicion_festival ef
  ON ef.id_edicion_festival = pr.id_edicion_festival
JOIN festival f
  ON f.id_festival = ef.id_festival
JOIN elenco_humor eh
  ON eh.id_elenco_humor = pr.id_elenco_humor
JOIN integrante_elenco_humor ieh
  ON ieh.id_elenco_humor = eh.id_elenco_humor
JOIN persona p
  ON p.id_persona = ieh.id_persona
JOIN elenco_animador ea
  ON ea.id_elenco_animador = pr.id_elenco_animador
JOIN integrante_elenco_animador iea
  ON iea.id_elenco_animador = ea.id_elenco_animador
JOIN persona pa
  ON pa.id_persona = iea.id_persona
LEFT JOIN presentacion_galardon pg
  ON pg.id_presentacion = pr.id_presentacion
LEFT JOIN galardon g
  ON g.id_galardon = pg.id_galardon
GROUP BY
    pr.id_presentacion,
    ef.id_edicion_festival,
    f.nombre_festival,
    pr.fecha_presentacion,
    eh.nombre_elenco_humor,
    eh.tipo_elenco_humor,
    pr.completada,
    pr.duracion,
    pr.videoregistro,
    pr.url_youtube
ORDER BY pr.fecha_presentacion;

-- -----------------------------------------------------------------------------
-- Q3. Premios por presentación (detalle fila a fila).
-- El LEFT JOIN debe mostrar a George Harris con 'Sin premio' y cantidad 0.
-- Resultado esperado: 21 filas con premio + 1 fila sin premio = 22 filas.
-- -----------------------------------------------------------------------------
SELECT
    ef.id_edicion_festival,
    pr.fecha_presentacion,
    eh.nombre_elenco_humor,
    COALESCE(g.nombre_galardon, 'Sin premio') AS galardon,
    COALESCE(pg.cantidad_galardon, 0) AS cantidad
FROM presentacion pr
JOIN edicion_festival ef
  ON ef.id_edicion_festival = pr.id_edicion_festival
JOIN elenco_humor eh
  ON eh.id_elenco_humor = pr.id_elenco_humor
LEFT JOIN presentacion_galardon pg
  ON pg.id_presentacion = pr.id_presentacion
LEFT JOIN galardon g
  ON g.id_galardon = pg.id_galardon
ORDER BY pr.fecha_presentacion, g.nombre_galardon;

-- -----------------------------------------------------------------------------
-- Q4. Totales de control.
-- Resultado esperado: 12 presentaciones, 21 premios, 1 presentación sin premio,
-- 2 presentaciones no completadas, 12 integrantes de elencos de humor y
-- 2 integrantes del elenco de animadores.
-- -----------------------------------------------------------------------------
SELECT
    (SELECT COUNT(*) FROM presentacion) AS presentaciones,
    (SELECT COUNT(*) FROM presentacion_galardon) AS premios,
    (
        SELECT COUNT(*)
        FROM presentacion pr
        LEFT JOIN presentacion_galardon pg
          ON pg.id_presentacion = pr.id_presentacion
        WHERE pg.id_presentacion IS NULL
    ) AS presentaciones_sin_premio,
    (SELECT COUNT(*) FROM presentacion WHERE completada = FALSE) AS presentaciones_no_completadas,
    (SELECT COUNT(*) FROM integrante_elenco_humor) AS integrantes_humor,
    (SELECT COUNT(*) FROM integrante_elenco_animador) AS integrantes_animadores;
