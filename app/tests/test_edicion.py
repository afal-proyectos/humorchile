"""Pruebas del listado de presentaciones por edición."""

import re

import pytest


def _texto(html: str) -> str:
    return re.sub(r"\s+", " ", html)


@pytest.mark.parametrize(
    ("id_edicion", "titulo", "fechas", "nombres"),
    [
        (
            "FVM2026",
            "65.ª edición · 2026",
            "Del 22 de febrero de 2026 al 27 de febrero de 2026",
            [
                "Stefan Kramer",
                "Rodrigo Villegas",
                "Esteban Düch",
                "Asskha Sumathra",
                "Piare con P",
                "Pastor Rocha",
            ],
        ),
        (
            "FVM2025",
            "64.ª edición · 2025",
            "Del 23 de febrero de 2025 al 1 de marzo de 2025",
            [
                "George Harris",
                "Chiqui Aguayo",
                "Edo Caroe",
                "Juan Pablo López",
                "Pam Pam",
                "Pedro Ruminot",
            ],
        ),
    ],
)
def test_listado_edicion_ordenado_con_enlaces(cliente, datos, id_edicion, titulo, fechas, nombres):
    respuesta = cliente.get(f"/ediciones/{id_edicion}")
    assert respuesta.status_code == 200
    html = respuesta.content.decode("utf-8")
    texto = _texto(html)

    assert titulo in texto
    assert "Festival Internacional de la Canción de Viña del Mar" in texto
    assert fechas in texto
    assert texto.count('class="tarjeta-presentacion"') == 6
    posiciones = [html.index(nombre) for nombre in nombres]
    assert posiciones == sorted(posiciones)
    assert len(set(re.findall(r'href="/presentaciones/(\d+)"', html))) == 6
    assert "None" not in texto and "NULL" not in texto


def test_edicion_2026_muestra_estado_no_completada(cliente, datos):
    html = cliente.get("/ediciones/FVM2026").content.decode("utf-8")
    assert _texto(html).count("No completada") == 1


def test_edicion_2025_muestra_sin_premios_y_no_completada(cliente, datos):
    texto = _texto(cliente.get("/ediciones/FVM2025").content.decode("utf-8"))
    assert texto.count("No completada") == 1
    assert texto.count("Sin premios") == 1


def test_edicion_inexistente_devuelve_404_amigable(cliente, datos):
    respuesta = cliente.get("/ediciones/NOEXISTE")
    assert respuesta.status_code == 404
    html = respuesta.content.decode("utf-8")
    assert "No encontramos lo que buscabas" in html
    assert "La edición solicitada no existe o no está disponible." in html
    assert '<a href="/">Volver a la portada</a>' in html
    assert "Traceback" not in html


def test_edicion_inexistente_no_refleja_html_inseguro(cliente, datos):
    respuesta = cliente.get("/ediciones/%3Cscript%3Ealert(1)%3C/script%3E")
    assert respuesta.status_code == 404
    assert "<script>alert(1)</script>" not in respuesta.text


def test_edicion_sin_presentaciones_muestra_estado_vacio(cliente, monkeypatch):
    edicion_vacia = {
        "id_edicion_festival": "FVM2099",
        "nombre_festival": "Festival de prueba",
        "num_edicion_festival": 99,
        "dia_inicio": None,
        "dia_termino": None,
        "observacion_e_f": None,
        "total_presentaciones": 0,
    }
    monkeypatch.setattr(
        "src.web.obtener_edicion",
        lambda id_edicion: edicion_vacia if id_edicion == "FVM2099" else None,
    )
    monkeypatch.setattr("src.web.listar_presentaciones_por_edicion", lambda id_edicion: [])

    respuesta = cliente.get("/ediciones/FVM2099")
    assert respuesta.status_code == 200
    html = respuesta.content.decode("utf-8")
    texto = _texto(html)
    assert "Esta edición todavía no tiene presentaciones registradas." in texto
    assert "Fechas no disponibles" in texto
    assert 'class="tarjeta-presentacion"' not in html
    assert "None" not in texto
