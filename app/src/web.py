"""Aplicación web Humor Chile: instancia FastAPI, configuración y rutas."""

import logging
from pathlib import Path

from dotenv import load_dotenv
from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates
from starlette.exceptions import HTTPException as StarletteHTTPException

from src.db import (
    ErrorBaseDatos,
    listar_ediciones,
    listar_presentaciones_por_edicion,
    obtener_edicion,
    obtener_presentacion,
)
from src.formato import (
    anio_edicion,
    etiqueta_edicion,
    formatear_duracion,
    formatear_fecha,
    formatear_rango_fechas,
    nombre_persona,
)

# Carga las variables de .env (si existe) en el entorno del proceso.
load_dotenv()

logger = logging.getLogger(__name__)

BASE_DIR = Path(__file__).resolve().parent
TEMPLATES_DIR = BASE_DIR / "templates"
STATIC_DIR = BASE_DIR / "static"

app = FastAPI(title="Humor Chile")
app.mount("/static", StaticFiles(directory=STATIC_DIR), name="static")
templates = Jinja2Templates(directory=TEMPLATES_DIR)
templates.env.globals["formatear_fecha"] = formatear_fecha
templates.env.globals["formatear_rango_fechas"] = formatear_rango_fechas
templates.env.globals["formatear_duracion"] = formatear_duracion
templates.env.globals["anio_edicion"] = anio_edicion
templates.env.globals["etiqueta_edicion"] = etiqueta_edicion
templates.env.globals["nombre_persona"] = nombre_persona


def _pagina_404(request: Request, titulo: str, mensaje: str) -> HTMLResponse:
    return templates.TemplateResponse(
        request,
        "404.html",
        {"titulo": titulo, "mensaje": mensaje},
        status_code=404,
    )


def _pagina_error(
    request: Request,
    codigo: int | str,
    titulo: str,
    encabezado: str,
    mensaje: str,
    status_code: int,
) -> HTMLResponse:
    return templates.TemplateResponse(
        request,
        "error.html",
        {
            "titulo": titulo,
            "codigo": codigo,
            "encabezado": encabezado,
            "mensaje": mensaje,
        },
        status_code=status_code,
    )


@app.exception_handler(StarletteHTTPException)
async def manejar_error_http(request: Request, exc: StarletteHTTPException) -> HTMLResponse:
    """Convierte errores HTTP (rutas inexistentes, métodos no permitidos) en páginas amigables."""
    if exc.status_code == 404:
        return _pagina_404(
            request,
            "Página no encontrada",
            "La página solicitada no existe o no está disponible.",
        )
    if exc.status_code == 405:
        return _pagina_error(
            request,
            405,
            "Método no permitido",
            "Método no permitido",
            "La dirección existe, pero no admite este tipo de solicitud.",
            405,
        )
    logger.warning("Error HTTP %s en %s", exc.status_code, request.url.path)
    return _pagina_error(
        request,
        exc.status_code,
        "No se pudo completar la solicitud",
        "No se pudo completar la solicitud",
        "La solicitud no pudo procesarse. Vuelve a intentarlo desde la portada.",
        exc.status_code,
    )


@app.exception_handler(ErrorBaseDatos)
async def manejar_error_base_datos(request: Request, exc: ErrorBaseDatos) -> HTMLResponse:
    """Muestra un aviso temporal si la base de datos no responde, sin exponer detalles."""
    logger.error(
        "Fallo de base de datos en %s (%s).",
        request.url.path,
        type(exc).__name__,
    )
    return _pagina_error(
        request,
        "No disponible",
        "Catálogo no disponible temporalmente",
        "Catálogo no disponible temporalmente",
        "No pudimos consultar el catálogo en este momento. Intenta nuevamente en unos instantes.",
        503,
    )


@app.exception_handler(Exception)
async def manejar_error_inesperado(request: Request, exc: Exception) -> HTMLResponse:
    """Evita mostrar trazas o detalles internos ante errores no controlados."""
    logger.error(
        "Error interno no controlado en %s (%s).",
        request.url.path,
        type(exc).__name__,
    )
    return _pagina_error(
        request,
        500,
        "Error interno",
        "Algo salió mal",
        "Ocurrió un problema inesperado al cargar la página. Vuelve a intentarlo desde la portada.",
        500,
    )


@app.get("/", response_class=HTMLResponse)
def portada(request: Request) -> HTMLResponse:
    """Portada: listado de ediciones cargadas, de la más reciente a la más antigua."""
    ediciones = listar_ediciones()
    return templates.TemplateResponse(
        request,
        "inicio.html",
        {"titulo": "Inicio", "ediciones": ediciones},
    )


@app.get("/ediciones/{id_edicion_festival}", response_class=HTMLResponse)
def listado_edicion(request: Request, id_edicion_festival: str) -> HTMLResponse:
    """Listado de presentaciones de una edición, ordenadas por fecha."""
    edicion = obtener_edicion(id_edicion_festival)
    if edicion is None:
        return _pagina_404(
            request,
            "Edición no encontrada",
            "La edición solicitada no existe o no está disponible.",
        )

    presentaciones = listar_presentaciones_por_edicion(id_edicion_festival)
    return templates.TemplateResponse(
        request,
        "edicion.html",
        {
            "titulo": etiqueta_edicion(edicion),
            "edicion": edicion,
            "presentaciones": presentaciones,
        },
    )


@app.get("/presentaciones/{id_presentacion}", response_class=HTMLResponse)
def detalle_presentacion(request: Request, id_presentacion: str) -> HTMLResponse:
    """Ficha completa de una presentación."""
    if not (
        id_presentacion.isascii()
        and id_presentacion.isdigit()
        and len(id_presentacion) <= 10
    ):
        return _pagina_404(
            request,
            "Presentación no encontrada",
            "La presentación solicitada no existe o no está disponible.",
        )

    id_numero = int(id_presentacion)
    if id_numero < 1 or id_numero > 2_147_483_647:
        return _pagina_404(
            request,
            "Presentación no encontrada",
            "La presentación solicitada no existe o no está disponible.",
        )

    presentacion = obtener_presentacion(id_numero)
    if presentacion is None:
        return _pagina_404(
            request,
            "Presentación no encontrada",
            "La presentación solicitada no existe o no está disponible.",
        )

    titulo = presentacion["nombre_elenco_humor"] or "Presentación"
    return templates.TemplateResponse(
        request,
        "presentacion.html",
        {"titulo": titulo, "presentacion": presentacion},
    )
