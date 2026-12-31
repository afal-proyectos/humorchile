"""Pruebas del detalle de presentación (`/presentaciones/<id>`)."""

import re

import pytest


def _texto(html: str) -> str:
    return re.sub(r"\s+", " ", html)


def test_los_doce_detalles_responden_con_datos(cliente, datos):
    for id_presentacion, detalle in datos.detalles.items():
        respuesta = cliente.get(f"/presentaciones/{id_presentacion}")
        assert respuesta.status_code == 200, id_presentacion
        html = respuesta.content.decode("utf-8")
        texto = _texto(html)
        assert detalle["nombre_elenco_humor"] in texto
        assert "Elenco de humor" in texto
        assert "Animador(es)" in texto
        assert "Premios" in texto
        assert "Karen Doggenweiler" in texto and "Rafael Araneda" in texto
        assert f'/ediciones/{detalle["id_edicion_festival"]}' in html
        assert 'href="/"' in html
        assert "None" not in texto and "NULL" not in texto
        assert "Traceback" not in texto


def test_george_harris_sin_premios_y_no_completada(cliente, datos):
    respuesta = cliente.get("/presentaciones/12")
    assert respuesta.status_code == 200
    texto = _texto(respuesta.content.decode("utf-8"))
    assert "George Harris" in texto
    assert "Sin premios" in texto
    assert "Gaviota de" not in texto
    assert "No completada" in texto
    assert "Sin observación registrada" in texto
    assert "49 min" in texto
    assert "Colaboradores" not in texto


def test_pam_pam_solo_gaviota_de_plata(cliente, datos):
    respuesta = cliente.get("/presentaciones/16")
    assert respuesta.status_code == 200
    texto = _texto(respuesta.content.decode("utf-8"))
    assert "Pam Pam" in texto
    assert "Gaviota de Plata" in texto
    assert "Gaviota de Oro" not in texto
    assert "Completada" in texto
    assert "No completada" not in texto


def test_asskha_sumathra_no_completada_con_observacion(cliente, datos):
    respuesta = cliente.get("/presentaciones/4")
    assert respuesta.status_code == 200
    texto = _texto(respuesta.content.decode("utf-8"))
    assert "Asskha Sumathra" in texto
    assert "No completada" in texto
    assert "Al salir demasiado del guión, la producción decidió cortar su rutina." in texto
    assert "50 min" in texto


def test_enlace_youtube_seguro(cliente, datos):
    html = cliente.get("/presentaciones/12").content.decode("utf-8")
    assert 'target="_blank" rel="noopener noreferrer"' in html
    assert re.search(r'<a [^>]*href="https://youtu\.be/[^"]+"[^>]*target="_blank" rel="noopener noreferrer"', html)


def test_detalle_con_datos_ausentes_y_autoescape(cliente, monkeypatch):
    malicioso = '<script>alert("x")</script>'
    falsa = {
        "id_presentacion": 999,
        "id_edicion_festival": "FVM2099",
        "num_edicion_festival": 99,
        "nombre_festival": None,
        "fecha_presentacion": None,
        "id_elenco_humor": 1,
        "nombre_elenco_humor": malicioso,
        "tipo_elenco_humor": malicioso,
        "id_elenco_animador": 1,
        "nombre_elenco_animador": malicioso,
        "completada": False,
        "duracion": None,
        "observacion": None,
        "participacion_animador": None,
        "videoregistro": None,
        "url_youtube": None,
        "integrantes_humor": [],
        "animadores": [],
        "premios": [],
        "colaboraciones": [],
    }
    monkeypatch.setattr(
        "src.web.obtener_presentacion",
        lambda id_presentacion: falsa if id_presentacion == 999 else None,
    )
    respuesta = cliente.get("/presentaciones/999")
    assert respuesta.status_code == 200
    html = respuesta.content.decode("utf-8")
    texto = _texto(html)
    assert "&lt;script&gt;alert" in html
    assert "<script>alert" not in html
    for fragmento in (
        "Festival no disponible",
        "Fecha no disponible",
        "Duración no disponible",
        "Sin dato",
        "Sin observación registrada",
        "Sin premios",
        "Enlace no disponible",
        "Sin integrantes registrados.",
        "Sin animadores registrados.",
        "No completada",
    ):
        assert fragmento in texto, fragmento
    assert "youtu" not in html
    assert "Colaboradores" not in texto
    assert "None" not in texto and "NULL" not in texto


def test_detalle_colaboradores_y_premios_multiples(cliente, monkeypatch):
    falsa = {
        "id_presentacion": 998,
        "id_edicion_festival": "FVM2099",
        "num_edicion_festival": 99,
        "nombre_festival": "Festival de prueba",
        "fecha_presentacion": None,
        "id_elenco_humor": 1,
        "nombre_elenco_humor": "Elenco Prueba",
        "tipo_elenco_humor": "Pareja",
        "id_elenco_animador": 1,
        "nombre_elenco_animador": "Animadores Prueba",
        "completada": True,
        "duracion": None,
        "observacion": None,
        "participacion_animador": True,
        "videoregistro": "Parcial",
        "url_youtube": "https://youtu.be/ejemplo",
        "integrantes_humor": [
            {"id_persona": 1, "nombre_artistico": "Artista Uno", "nombre_real": "Nombre", "apellido_real": "Uno"},
            {"id_persona": 2, "nombre_artistico": None, "nombre_real": "Nombre", "apellido_real": "Dos"},
        ],
        "animadores": [
            {"id_persona": 3, "nombre_artistico": None, "nombre_real": "Ana", "apellido_real": "Pérez"}
        ],
        "premios": [{"nombre_galardon": "Gaviota de Oro", "cantidad_galardon": 2}],
        "colaboraciones": [
            {
                "id_persona": 4,
                "nombre_artistico": "Colaborador X",
                "nombre_real": None,
                "apellido_real": None,
                "tipo": "Humorista Invitado",
                "comentario": "Participó en un sketch",
            }
        ],
    }
    monkeypatch.setattr(
        "src.web.obtener_presentacion",
        lambda id_presentacion: falsa if id_presentacion == 998 else None,
    )
    respuesta = cliente.get("/presentaciones/998")
    assert respuesta.status_code == 200
    texto = _texto(respuesta.content.decode("utf-8"))
    assert "Artista Uno" in texto and "Nombre Dos" in texto
    assert "Ana Pérez" in texto
    assert "Colaboradores" in texto and "Colaborador X" in texto
    assert "Humorista Invitado" in texto and "Participó en un sketch" in texto
    assert "Gaviota de Oro ×2" in texto
    assert "Completada" in texto


@pytest.mark.parametrize(
    "id_invalido",
    ["999999", "abc", "-1", "0", "1.5", "9999999999", "1e3", "%3Cscript%3E"],
)
def test_ids_invalidos_o_inexistentes_devuelven_404(cliente, datos, id_invalido):
    respuesta = cliente.get(f"/presentaciones/{id_invalido}")
    assert respuesta.status_code == 404
    html = respuesta.content.decode("utf-8")
    assert "No encontramos lo que buscabas" in html
    assert "La presentación solicitada no existe o no está disponible." in html
    assert "Traceback" not in html
    assert "<script>" not in html
