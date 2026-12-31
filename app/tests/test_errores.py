"""Pruebas de errores, aviso de arranque en frío, accesibilidad base y logs seguros."""

import logging
import re

import psycopg
import pytest

from src import db
from src.db import ErrorBaseDatos

AVISO_D23 = (
    "Esta demo está en un servidor gratuito. Puede tardar unos 40 segundos en "
    "despertar si no ha recibido visitas recientes. ¡Gracias por la paciencia!"
)


def _texto(html: str) -> str:
    return re.sub(r"\s+", " ", html)


def test_ruta_inexistente_devuelve_404_html_amigable(cliente, datos):
    respuesta = cliente.get("/no-existe")
    assert respuesta.status_code == 404
    assert "text/html" in respuesta.headers["content-type"]
    html = respuesta.content.decode("utf-8")
    assert "No encontramos lo que buscabas" in html
    assert "La página solicitada no existe o no está disponible." in html
    assert '<a href="/">Volver a la portada</a>' in html
    assert "Traceback" not in html


def test_metodo_no_permitido_devuelve_405_amigable(cliente, datos):
    respuesta = cliente.post("/")
    assert respuesta.status_code == 405
    html = respuesta.content.decode("utf-8")
    assert "Método no permitido" in html
    assert "Traceback" not in html


@pytest.mark.parametrize(
    "ruta",
    ["/", "/ediciones/FVM2026", "/presentaciones/12", "/presentaciones/999999", "/no-existe"],
)
def test_aviso_arranque_en_frio_en_todas_las_paginas(cliente, datos, ruta):
    respuesta = cliente.get(ruta)
    html = respuesta.content.decode("utf-8")
    texto = _texto(html)
    assert AVISO_D23 in texto
    assert 'class="aviso-arranque-frio"' in html
    assert 'role="note"' in html
    assert "<script" not in html.lower()


@pytest.mark.parametrize(
    "ruta",
    ["/", "/ediciones/FVM2026", "/presentaciones/12", "/presentaciones/999999"],
)
def test_estructura_base_comun_accesible(cliente, datos, ruta):
    html = cliente.get(ruta).content.decode("utf-8")
    assert '<html lang="es">' in html
    assert 'class="salto-contenido" href="#contenido"' in html
    assert '<header class="cabecera">' in html
    assert '<main id="contenido"' in html
    assert '<footer class="pie">' in html
    assert "/static/css/estilos.css" in html
    assert html.count("<h1") == 1
    assert "<img" not in html.lower()
    assert "<video" not in html.lower()
    assert "<script" not in html.lower()


def test_error_base_datos_devuelve_503_sin_detalles(cliente_sin_raise, monkeypatch):
    def fallo():
        raise ErrorBaseDatos("No fue posible conectar. postgresql://usuario:SecretoFalso@host/db")

    monkeypatch.setattr("src.web.listar_ediciones", fallo)
    respuesta = cliente_sin_raise.get("/")
    assert respuesta.status_code == 503
    html = respuesta.content.decode("utf-8")
    assert "Catálogo no disponible temporalmente" in html
    assert "No pudimos consultar el catálogo en este momento." in html
    assert "SecretoFalso" not in html
    assert "postgresql://" not in html
    assert "Traceback" not in html
    assert "aviso-arranque-frio" in html


def test_error_inesperado_devuelve_500_sin_detalles(cliente_sin_raise, monkeypatch):
    def fallo():
        raise RuntimeError("postgresql://usuario:SecretoFalso@host/db")

    monkeypatch.setattr("src.web.listar_ediciones", fallo)
    respuesta = cliente_sin_raise.get("/")
    assert respuesta.status_code == 500
    html = respuesta.content.decode("utf-8")
    assert "Algo salió mal" in html
    assert "Ocurrió un problema inesperado al cargar la página." in html
    assert "SecretoFalso" not in html
    assert "postgresql://" not in html
    assert "RuntimeError" not in html
    assert "Traceback" not in html


def test_logs_de_errores_no_exponen_credenciales(cliente_sin_raise, monkeypatch, caplog):
    def fallo_bd():
        raise ErrorBaseDatos("postgresql://usuario:SecretoFalso@host/db")

    def fallo_inesperado():
        raise RuntimeError("postgresql://usuario:SecretoFalso@host/db")

    with caplog.at_level(logging.ERROR):
        monkeypatch.setattr("src.web.listar_ediciones", fallo_bd)
        assert cliente_sin_raise.get("/").status_code == 503
        monkeypatch.setattr("src.web.listar_ediciones", fallo_inesperado)
        assert cliente_sin_raise.get("/").status_code == 500

    assert "ErrorBaseDatos" in caplog.text
    assert "RuntimeError" in caplog.text
    assert "SecretoFalso" not in caplog.text
    assert "postgresql://" not in caplog.text


def test_capa_db_no_expone_url_en_errores_ni_logs(monkeypatch, caplog):
    monkeypatch.setenv("DATABASE_URL", "postgresql://usuario:SecretoFalso@host/db")

    def fallo_conexion(*args, **kwargs):
        raise psycopg.OperationalError("conexión fallida postgresql://usuario:SecretoFalso@host/db")

    monkeypatch.setattr(db.psycopg, "connect", fallo_conexion)
    with caplog.at_level(logging.ERROR):
        with pytest.raises(ErrorBaseDatos) as excinfo:
            db.listar_ediciones()

    assert "SecretoFalso" not in str(excinfo.value)
    assert "postgresql://" not in str(excinfo.value)
    assert "OperationalError" in caplog.text
    assert "SecretoFalso" not in caplog.text
    assert "postgresql://" not in caplog.text
