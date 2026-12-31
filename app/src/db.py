"""Consultas de solo lectura a PostgreSQL (Supabase) para el catálogo."""

import logging
import os
from collections.abc import Iterator
from contextlib import contextmanager
from typing import Any

import psycopg
from dotenv import load_dotenv
from psycopg.rows import dict_row

load_dotenv()

logger = logging.getLogger(__name__)


class ErrorBaseDatos(RuntimeError):
    """Fallo de conexión o consulta con un mensaje seguro para el visitante."""


def _obtener_database_url() -> str:
    database_url = os.getenv("DATABASE_URL")
    if not database_url:
        logger.error("DATABASE_URL no está definida en el entorno.")
        raise ErrorBaseDatos("La conexión a la base de datos no está configurada.")
    return database_url


@contextmanager
def _conexion_lectura() -> Iterator[psycopg.Connection]:
    """Abre una conexión en modo solo lectura y la cierra siempre al salir."""
    try:
        conn = psycopg.connect(_obtener_database_url(), connect_timeout=10)
    except psycopg.Error as exc:
        # No se registra el mensaje original: podría incluir datos de conexión.
        logger.error("No fue posible conectar con la base de datos (%s).", type(exc).__name__)
        raise ErrorBaseDatos("No fue posible conectar con la base de datos.") from None

    try:
        conn.read_only = True
        yield conn
    except psycopg.Error as exc:
        logger.error(
            "Error en consulta de solo lectura (%s, sqlstate=%s).",
            type(exc).__name__,
            exc.sqlstate,
        )
        raise ErrorBaseDatos("No fue posible consultar la base de datos.") from None
    finally:
        conn.close()


def _consultar(
    conn: psycopg.Connection,
    sql: str,
    parametros: tuple[Any, ...] = (),
) -> list[dict[str, Any]]:
    with conn.cursor(row_factory=dict_row) as cur:
        cur.execute(sql, parametros)
        return cur.fetchall()


_SQL_LISTAR_EDICIONES = """
SELECT
    ef.id_edicion_festival,
    f.nombre_festival,
    ef.num_edicion_festival,
    ef.dia_inicio,
    ef.dia_termino,
    ef.observacion_e_f,
    COUNT(pr.id_presentacion) AS total_presentaciones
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
    ef.dia_termino,
    ef.observacion_e_f
ORDER BY
    ef.num_edicion_festival DESC NULLS LAST,
    ef.id_edicion_festival DESC
"""

_SQL_OBTENER_EDICION = """
SELECT
    ef.id_edicion_festival,
    f.nombre_festival,
    ef.num_edicion_festival,
    ef.dia_inicio,
    ef.dia_termino,
    ef.observacion_e_f,
    COUNT(pr.id_presentacion) AS total_presentaciones
FROM edicion_festival ef
JOIN festival f
  ON f.id_festival = ef.id_festival
LEFT JOIN presentacion pr
  ON pr.id_edicion_festival = ef.id_edicion_festival
WHERE ef.id_edicion_festival = %s
GROUP BY
    ef.id_edicion_festival,
    f.nombre_festival,
    ef.num_edicion_festival,
    ef.dia_inicio,
    ef.dia_termino,
    ef.observacion_e_f
"""

_SQL_LISTAR_PRESENTACIONES_POR_EDICION = """
SELECT
    pr.id_presentacion,
    pr.fecha_presentacion,
    pr.completada,
    pr.observacion,
    eh.nombre_elenco_humor,
    eh.tipo_elenco_humor,
    COALESCE(
        json_agg(
            json_build_object(
                'nombre_galardon', g.nombre_galardon,
                'cantidad_galardon', pg.cantidad_galardon
            )
            ORDER BY g.id_galardon
        ) FILTER (WHERE g.id_galardon IS NOT NULL),
        '[]'::json
    ) AS premios
FROM presentacion pr
JOIN elenco_humor eh
  ON eh.id_elenco_humor = pr.id_elenco_humor
LEFT JOIN presentacion_galardon pg
  ON pg.id_presentacion = pr.id_presentacion
LEFT JOIN galardon g
  ON g.id_galardon = pg.id_galardon
WHERE pr.id_edicion_festival = %s
GROUP BY
    pr.id_presentacion,
    pr.fecha_presentacion,
    pr.completada,
    pr.observacion,
    eh.nombre_elenco_humor,
    eh.tipo_elenco_humor
ORDER BY
    pr.fecha_presentacion ASC NULLS LAST,
    pr.id_presentacion
"""

_SQL_OBTENER_PRESENTACION = """
SELECT
    pr.id_presentacion,
    pr.id_edicion_festival,
    ef.num_edicion_festival,
    f.nombre_festival,
    pr.fecha_presentacion,
    pr.id_elenco_humor,
    eh.nombre_elenco_humor,
    eh.tipo_elenco_humor,
    pr.id_elenco_animador,
    ea.comentario AS nombre_elenco_animador,
    pr.completada,
    pr.duracion,
    pr.observacion,
    pr.participacion_animador,
    pr.videoregistro,
    pr.url_youtube
FROM presentacion pr
JOIN edicion_festival ef
  ON ef.id_edicion_festival = pr.id_edicion_festival
JOIN festival f
  ON f.id_festival = ef.id_festival
JOIN elenco_humor eh
  ON eh.id_elenco_humor = pr.id_elenco_humor
JOIN elenco_animador ea
  ON ea.id_elenco_animador = pr.id_elenco_animador
WHERE pr.id_presentacion = %s
"""

_SQL_INTEGRANTES_HUMOR = """
SELECT
    p.id_persona,
    p.nombre_artistico,
    p.nombre_real,
    p.apellido_real
FROM integrante_elenco_humor ieh
JOIN persona p
  ON p.id_persona = ieh.id_persona
WHERE ieh.id_elenco_humor = %s
ORDER BY p.id_persona
"""

_SQL_INTEGRANTES_ANIMADOR = """
SELECT
    p.id_persona,
    p.nombre_artistico,
    p.nombre_real,
    p.apellido_real
FROM integrante_elenco_animador iea
JOIN persona p
  ON p.id_persona = iea.id_persona
WHERE iea.id_elenco_animador = %s
ORDER BY p.id_persona
"""

_SQL_PREMIOS_PRESENTACION = """
SELECT
    g.nombre_galardon,
    pg.cantidad_galardon
FROM presentacion_galardon pg
JOIN galardon g
  ON g.id_galardon = pg.id_galardon
WHERE pg.id_presentacion = %s
ORDER BY g.id_galardon
"""

_SQL_COLABORACIONES_PRESENTACION = """
SELECT
    p.id_persona,
    p.nombre_artistico,
    p.nombre_real,
    p.apellido_real,
    c.tipo,
    c.comentario
FROM colaboracion c
JOIN persona p
  ON p.id_persona = c.id_persona
WHERE c.id_presentacion = %s
ORDER BY p.id_persona
"""


def listar_ediciones() -> list[dict[str, Any]]:
    """Devuelve las ediciones cargadas, de la más reciente a la más antigua."""
    with _conexion_lectura() as conn:
        return _consultar(conn, _SQL_LISTAR_EDICIONES)


def obtener_edicion(id_edicion_festival: str) -> dict[str, Any] | None:
    """Devuelve una edición por su código (p. ej. FVM2026) o None si no existe."""
    with _conexion_lectura() as conn:
        filas = _consultar(conn, _SQL_OBTENER_EDICION, (id_edicion_festival,))
    return filas[0] if filas else None


def listar_presentaciones_por_edicion(id_edicion_festival: str) -> list[dict[str, Any]]:
    """Devuelve las presentaciones de una edición ordenadas por fecha."""
    with _conexion_lectura() as conn:
        return _consultar(
            conn,
            _SQL_LISTAR_PRESENTACIONES_POR_EDICION,
            (id_edicion_festival,),
        )


def obtener_presentacion(id_presentacion: int) -> dict[str, Any] | None:
    """Devuelve el detalle completo de una presentación o None si no existe."""
    with _conexion_lectura() as conn:
        filas = _consultar(conn, _SQL_OBTENER_PRESENTACION, (id_presentacion,))
        if not filas:
            return None

        presentacion = filas[0]
        presentacion["integrantes_humor"] = _consultar(
            conn,
            _SQL_INTEGRANTES_HUMOR,
            (presentacion["id_elenco_humor"],),
        )
        presentacion["animadores"] = _consultar(
            conn,
            _SQL_INTEGRANTES_ANIMADOR,
            (presentacion["id_elenco_animador"],),
        )
        presentacion["premios"] = _consultar(
            conn,
            _SQL_PREMIOS_PRESENTACION,
            (id_presentacion,),
        )
        presentacion["colaboraciones"] = _consultar(
            conn,
            _SQL_COLABORACIONES_PRESENTACION,
            (id_presentacion,),
        )
        return presentacion
