-- =============================================================================
-- Humor Chile — Sprint 0 / HU0.6 (preparación del catálogo de género)
-- 002_ajuste_enum_genero.sql
--
-- Reemplaza el valor 'Ninguno de los anteriores' por 'Divergencias' en
-- genero_enum. PostgreSQL no permite eliminar valores de un ENUM directamente,
-- por lo que se recrea el tipo.
--
-- Requisito: ejecutar esta migración antes de cargar personas (seed 004).
-- Al momento de aplicarla, la tabla persona debe estar vacía.
-- =============================================================================

BEGIN;

ALTER TYPE genero_enum RENAME TO genero_enum_anterior;

CREATE TYPE genero_enum AS ENUM (
    'Masculino',
    'Femenino',
    'Divergencias'
);

ALTER TABLE persona
    ALTER COLUMN genero TYPE genero_enum
    USING genero::text::genero_enum;

DROP TYPE genero_enum_anterior;

COMMIT;
