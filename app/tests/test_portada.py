"""Pruebas de la portada (`/`)."""

import re


def _texto(html: str) -> str:
    return re.sub(r"\s+", " ", html)


def test_portada_lista_ediciones_ordenadas(cliente, datos):
    respuesta = cliente.get("/")
    assert respuesta.status_code == 200
    html = respuesta.content.decode("utf-8")
    texto = _texto(html)

    assert "65.ª edición · 2026" in texto
    assert "64.ª edición · 2025" in texto
    assert "Del 22 de febrero de 2026 al 27 de febrero de 2026" in texto
    assert "Del 23 de febrero de 2025 al 1 de marzo de 2025" in texto
    assert texto.count("6 presentaciones") == 2
    assert 'href="/ediciones/FVM2026"' in html
    assert 'href="/ediciones/FVM2025"' in html
    assert html.index("FVM2026") < html.index("FVM2025")
    assert "None" not in html
    assert "NULL" not in html


def test_portada_estado_vacio(cliente, monkeypatch):
    monkeypatch.setattr("src.web.listar_ediciones", lambda: [])
    respuesta = cliente.get("/")
    assert respuesta.status_code == 200
    html = respuesta.content.decode("utf-8")
    assert "Todavía no hay ediciones cargadas en el catálogo." in html
    assert 'href="/ediciones/' not in html
