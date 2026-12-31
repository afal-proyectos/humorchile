"""Formateo de fechas y textos en español sin depender del locale del sistema."""

from datetime import date
from typing import Any

MESES = (
    "enero",
    "febrero",
    "marzo",
    "abril",
    "mayo",
    "junio",
    "julio",
    "agosto",
    "septiembre",
    "octubre",
    "noviembre",
    "diciembre",
)


def formatear_fecha(fecha: date | None) -> str:
    """Devuelve una fecha en formato largo en español (p. ej. 22 de febrero de 2026)."""
    if fecha is None:
        return ""
    return f"{fecha.day} de {MESES[fecha.month - 1]} de {fecha.year}"


def formatear_rango_fechas(inicio: date | None, fin: date | None) -> str:
    """Describe un rango de fechas disponibles sin inventar datos faltantes."""
    if inicio and fin:
        if inicio == fin:
            return f"El {formatear_fecha(inicio)}"
        return f"Del {formatear_fecha(inicio)} al {formatear_fecha(fin)}"
    if inicio:
        return f"Desde el {formatear_fecha(inicio)}"
    if fin:
        return f"Hasta el {formatear_fecha(fin)}"
    return "Fechas no disponibles"


def anio_edicion(edicion: dict[str, Any]) -> str:
    """Obtiene el año de una edición desde sus fechas o, si faltan, desde su código."""
    for campo in ("dia_inicio", "dia_termino"):
        fecha = edicion.get(campo)
        if fecha is not None:
            return str(fecha.year)
    id_edicion = str(edicion.get("id_edicion_festival") or "")
    digitos = "".join(caracter for caracter in id_edicion if caracter.isdigit())
    if len(digitos) >= 4:
        return digitos[-4:]
    return ""
