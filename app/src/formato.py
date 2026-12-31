"""Formateo de fechas y textos en español sin depender del locale del sistema."""

from datetime import date, timedelta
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


def etiqueta_edicion(edicion: dict[str, Any]) -> str:
    """Devuelve un título corto de la edición, p. ej. '65.ª edición · 2026'."""
    anio = anio_edicion(edicion)
    numero = edicion.get("num_edicion_festival")
    if numero:
        return f"{numero}.ª edición · {anio}" if anio else f"{numero}.ª edición"
    id_edicion = edicion.get("id_edicion_festival") or ""
    if anio:
        return f"Edición {anio}"
    return f"Edición {id_edicion}".strip()


def nombre_persona(persona: dict[str, Any]) -> str:
    """Devuelve el nombre artístico o, si falta, el nombre real de una persona."""
    artistico = str(persona.get("nombre_artistico") or "").strip()
    if artistico:
        return artistico
    partes = [
        str(persona.get(campo) or "").strip()
        for campo in ("nombre_real", "apellido_real")
    ]
    nombre = " ".join(parte for parte in partes if parte)
    return nombre or "Nombre no disponible"


def formatear_duracion(duracion: timedelta | None) -> str:
    """Formatea una duración como '1 h 32 min' o '50 min'."""
    if duracion is None:
        return "Duración no disponible"
    total_minutos = int(duracion.total_seconds() // 60)
    horas, minutos = divmod(total_minutos, 60)
    if horas and minutos:
        return f"{horas} h {minutos} min"
    if horas:
        return f"{horas} h"
    return f"{minutos} min"
