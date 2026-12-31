"""Pruebas de integración de solo lectura contra la base real de Supabase.

Se omiten automáticamente si no hay `DATABASE_URL` en el entorno local
(o en `.env`). Nunca escriben en la base: usan únicamente las funciones de
consulta de `src.db` y las rutas GET de la app.
"""

import os
import re

import pytest
from fastapi.testclient import TestClient

from src import db, web

pytestmark = [
    pytest.mark.integracion,
    pytest.mark.skipif(
        not os.getenv("DATABASE_URL"),
        reason="Requiere DATABASE_URL local para verificar contra la base real (solo lectura)",
    ),
]


def test_ediciones_reales_cargadas():
    ediciones = db.listar_ediciones()
    assert [e["id_edicion_festival"] for e in ediciones] == ["FVM2026", "FVM2025"]
    assert [e["num_edicion_festival"] for e in ediciones] == [65, 64]
    assert all(e["total_presentaciones"] == 6 for e in ediciones)
    assert db.obtener_edicion("FVM2026")["num_edicion_festival"] == 65
    assert db.obtener_edicion("FVM2025")["num_edicion_festival"] == 64
    assert db.obtener_edicion("NOEXISTE") is None


def test_doce_presentaciones_reales_con_detalle_completo():
    total = 0
    ids = []
    for id_edicion in ("FVM2026", "FVM2025"):
        presentaciones = db.listar_presentaciones_por_edicion(id_edicion)
        assert len(presentaciones) == 6
        assert [p["fecha_presentacion"] for p in presentaciones] == sorted(
            p["fecha_presentacion"] for p in presentaciones
        )
        total += len(presentaciones)
        ids.extend(p["id_presentacion"] for p in presentaciones)

    assert total == 12
    assert len(set(ids)) == 12
    assert db.listar_presentaciones_por_edicion("NOEXISTE") == []

    for id_presentacion in ids:
        detalle = db.obtener_presentacion(id_presentacion)
        assert detalle is not None
        assert detalle["nombre_elenco_humor"]
        assert detalle["integrantes_humor"]
        assert detalle["animadores"]
        assert detalle["url_youtube"]
        assert isinstance(detalle["premios"], list)
    assert db.obtener_presentacion(999999) is None


def test_george_harris_y_pam_pam_en_base_real():
    presentaciones = db.listar_presentaciones_por_edicion("FVM2025")
    por_nombre = {p["nombre_elenco_humor"]: p for p in presentaciones}

    george = db.obtener_presentacion(por_nombre["George Harris"]["id_presentacion"])
    assert george is not None
    assert george["premios"] == []
    assert george["completada"] is False
    assert george["observacion"] is None

    pam = db.obtener_presentacion(por_nombre["Pam Pam"]["id_presentacion"])
    assert pam is not None
    assert pam["premios"] == [{"nombre_galardon": "Gaviota de Plata", "cantidad_galardon": 1}]


def test_recorrido_completo_web_con_datos_reales():
    cliente = TestClient(web.app)

    portada = cliente.get("/")
    assert portada.status_code == 200
    html_portada = portada.content.decode("utf-8")
    assert "65.ª edición · 2026" in html_portada
    assert "64.ª edición · 2025" in html_portada

    ids_detalles = []
    for id_edicion in ("FVM2026", "FVM2025"):
        respuesta = cliente.get(f"/ediciones/{id_edicion}")
        assert respuesta.status_code == 200
        html = respuesta.content.decode("utf-8")
        assert html.count('class="tarjeta-presentacion"') == 6
        ids_detalles.extend(
            int(m) for m in sorted(set(re.findall(r'href="/presentaciones/(\d+)"', html)))
        )

    assert len(set(ids_detalles)) == 12
    for id_presentacion in ids_detalles:
        respuesta = cliente.get(f"/presentaciones/{id_presentacion}")
        assert respuesta.status_code == 200
        html = respuesta.content.decode("utf-8")
        assert "Elenco de humor" in html
        assert "Premios" in html
        assert "None" not in html and "NULL" not in html
        assert "Traceback" not in html

    id_george = next(
        p["id_presentacion"]
        for p in db.listar_presentaciones_por_edicion("FVM2025")
        if p["nombre_elenco_humor"] == "George Harris"
    )
    html_george = cliente.get(f"/presentaciones/{id_george}").content.decode("utf-8")
    assert "Sin premios" in html_george
    assert "No completada" in html_george

    id_pam = next(
        p["id_presentacion"]
        for p in db.listar_presentaciones_por_edicion("FVM2025")
        if p["nombre_elenco_humor"] == "Pam Pam"
    )
    html_pam = cliente.get(f"/presentaciones/{id_pam}").content.decode("utf-8")
    assert "Gaviota de Plata" in html_pam
    assert "Gaviota de Oro" not in html_pam

    assert cliente.get("/ediciones/NOEXISTE").status_code == 404
    assert cliente.get("/presentaciones/999999").status_code == 404
    assert cliente.get("/ruta-inexistente").status_code == 404
