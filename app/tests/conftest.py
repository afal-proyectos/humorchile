"""Configuración de pytest y datos de prueba inyectados (sin base de datos).

Las pruebas unitarias no se conectan a PostgreSQL: reemplazan las funciones de
consulta de `src.web` por datos controlados. Las pruebas de integración
(`test_integracion.py`) usan la base real en modo solo lectura y se omiten si
no hay `DATABASE_URL` configurada.
"""

import sys
from copy import deepcopy
from datetime import date, timedelta
from pathlib import Path
from types import SimpleNamespace

import pytest
from dotenv import load_dotenv
from fastapi.testclient import TestClient

APP_DIR = Path(__file__).resolve().parents[1]
if str(APP_DIR) not in sys.path:
    sys.path.insert(0, str(APP_DIR))

# Lee el .env local (si existe) para las pruebas de integración.
load_dotenv()

from src import web  # noqa: E402

NOMBRE_FESTIVAL = "Festival Internacional de la Canción de Viña del Mar"
ANIMADORES = ["Karen Doggenweiler", "Rafael Araneda"]
ELENCO_ANIMADOR = "Araneda y Doggenweiler"


def _presentacion(
    id_presentacion: int,
    fecha: date,
    nombre: str,
    *,
    completada: bool = True,
    observacion: str | None = None,
    premios: list[dict] | None = None,
) -> dict:
    return {
        "id_presentacion": id_presentacion,
        "fecha_presentacion": fecha,
        "completada": completada,
        "observacion": observacion,
        "nombre_elenco_humor": nombre,
        "tipo_elenco_humor": "Individual",
        "premios": premios or [],
    }


def _detalle(
    presentacion: dict,
    id_edicion: str,
    num_edicion: int,
    *,
    duracion: timedelta | None = None,
    videoregistro: str | None = "Completo",
    participacion_animador: bool | None = True,
    url_youtube: str | None = "https://youtu.be/ejemplo",
    integrantes: list[dict] | None = None,
    premios: list[dict] | None = None,
    colaboraciones: list[dict] | None = None,
) -> dict:
    nombre = presentacion["nombre_elenco_humor"]
    return {
        "id_presentacion": presentacion["id_presentacion"],
        "id_edicion_festival": id_edicion,
        "num_edicion_festival": num_edicion,
        "nombre_festival": NOMBRE_FESTIVAL,
        "fecha_presentacion": presentacion["fecha_presentacion"],
        "id_elenco_humor": 1,
        "nombre_elenco_humor": nombre,
        "tipo_elenco_humor": presentacion["tipo_elenco_humor"],
        "id_elenco_animador": 1,
        "nombre_elenco_animador": ELENCO_ANIMADOR,
        "completada": presentacion["completada"],
        "duracion": duracion,
        "observacion": presentacion["observacion"],
        "participacion_animador": participacion_animador,
        "videoregistro": videoregistro,
        "url_youtube": url_youtube,
        "integrantes_humor": integrantes
        if integrantes is not None
        else [
            {
                "id_persona": 1,
                "nombre_artistico": nombre,
                "nombre_real": None,
                "apellido_real": None,
            }
        ],
        "animadores": [
            {"id_persona": 2, "nombre_artistico": "Karen Doggenweiler", "nombre_real": None, "apellido_real": None},
            {"id_persona": 3, "nombre_artistico": "Rafael Araneda", "nombre_real": None, "apellido_real": None},
        ],
        "premios": premios if premios is not None else presentacion["premios"],
        "colaboraciones": colaboraciones or [],
    }


def _construir_datos() -> SimpleNamespace:
    ediciones = [
        {
            "id_edicion_festival": "FVM2026",
            "nombre_festival": NOMBRE_FESTIVAL,
            "num_edicion_festival": 65,
            "dia_inicio": date(2026, 2, 22),
            "dia_termino": date(2026, 2, 27),
            "observacion_e_f": None,
            "total_presentaciones": 6,
        },
        {
            "id_edicion_festival": "FVM2025",
            "nombre_festival": NOMBRE_FESTIVAL,
            "num_edicion_festival": 64,
            "dia_inicio": date(2025, 2, 23),
            "dia_termino": date(2025, 3, 1),
            "observacion_e_f": None,
            "total_presentaciones": 6,
        },
    ]

    premios_dobles = [
        {"nombre_galardon": "Gaviota de Plata", "cantidad_galardon": 1},
        {"nombre_galardon": "Gaviota de Oro", "cantidad_galardon": 1},
    ]

    p2026 = [
        _presentacion(1, date(2026, 2, 22), "Stefan Kramer", premios=premios_dobles),
        _presentacion(2, date(2026, 2, 23), "Rodrigo Villegas", premios=premios_dobles),
        _presentacion(3, date(2026, 2, 24), "Esteban Düch", premios=premios_dobles),
        _presentacion(
            4,
            date(2026, 2, 25),
            "Asskha Sumathra",
            completada=False,
            observacion="Al salir demasiado del guión, la producción decidió cortar su rutina.",
            premios=premios_dobles,
        ),
        _presentacion(5, date(2026, 2, 26), "Piare con P", premios=premios_dobles),
        _presentacion(6, date(2026, 2, 27), "Pastor Rocha", premios=premios_dobles),
    ]
    p2025 = [
        _presentacion(12, date(2025, 2, 23), "George Harris", completada=False, premios=[]),
        _presentacion(13, date(2025, 2, 25), "Chiqui Aguayo", premios=premios_dobles),
        _presentacion(14, date(2025, 2, 26), "Edo Caroe", premios=premios_dobles),
        _presentacion(15, date(2025, 2, 27), "Juan Pablo López", premios=premios_dobles),
        _presentacion(
            16,
            date(2025, 2, 28),
            "Pam Pam",
            premios=[{"nombre_galardon": "Gaviota de Plata", "cantidad_galardon": 1}],
        ),
        _presentacion(
            17,
            date(2025, 3, 1),
            "Pedro Ruminot",
            observacion="Tuvo que adaptarse por un apagón eléctrico en el sector.",
            premios=premios_dobles,
        ),
    ]

    presentaciones = {"FVM2026": p2026, "FVM2025": p2025}
    detalles = {}
    for p in p2026:
        detalles[p["id_presentacion"]] = _detalle(
            p,
            "FVM2026",
            65,
            duracion=timedelta(minutes=50) if p["id_presentacion"] == 4 else timedelta(hours=1, minutes=32),
        )
    for p in p2025:
        if p["id_presentacion"] == 12:
            detalles[12] = _detalle(p, "FVM2025", 64, duracion=timedelta(minutes=49))
        elif p["id_presentacion"] == 16:
            detalles[16] = _detalle(p, "FVM2025", 64, duracion=timedelta(minutes=55))
        elif p["id_presentacion"] == 17:
            detalles[17] = _detalle(p, "FVM2025", 64, duracion=timedelta(hours=1, minutes=35))
        else:
            detalles[p["id_presentacion"]] = _detalle(p, "FVM2025", 64, duracion=timedelta(minutes=45))

    return SimpleNamespace(ediciones=ediciones, presentaciones=presentaciones, detalles=detalles)


DATOS = _construir_datos()


@pytest.fixture
def cliente():
    """Cliente de pruebas de la app FastAPI."""
    return TestClient(web.app)


@pytest.fixture
def cliente_sin_raise():
    """Cliente que devuelve la respuesta 500 en lugar de relanzar la excepción."""
    return TestClient(web.app, raise_server_exceptions=False)


@pytest.fixture
def datos(monkeypatch):
    """Reemplaza las consultas de `src.web` por datos controlados (sin PostgreSQL)."""
    monkeypatch.setattr(web, "listar_ediciones", lambda: deepcopy(DATOS.ediciones))

    def obtener_edicion(id_edicion_festival):
        for edicion in DATOS.ediciones:
            if edicion["id_edicion_festival"] == id_edicion_festival:
                return deepcopy(edicion)
        return None

    monkeypatch.setattr(web, "obtener_edicion", obtener_edicion)
    monkeypatch.setattr(
        web,
        "listar_presentaciones_por_edicion",
        lambda id_edicion_festival: deepcopy(DATOS.presentaciones.get(id_edicion_festival, [])),
    )
    monkeypatch.setattr(
        web,
        "obtener_presentacion",
        lambda id_presentacion: deepcopy(DATOS.detalles.get(id_presentacion)),
    )
    return DATOS
