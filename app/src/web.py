"""Aplicación web Humor Chile: instancia FastAPI, configuración y rutas."""

from pathlib import Path

from dotenv import load_dotenv
from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates

from src.db import listar_ediciones
from src.formato import anio_edicion, formatear_fecha, formatear_rango_fechas

# Carga las variables de .env (si existe) en el entorno del proceso.
load_dotenv()

BASE_DIR = Path(__file__).resolve().parent
TEMPLATES_DIR = BASE_DIR / "templates"
STATIC_DIR = BASE_DIR / "static"

app = FastAPI(title="Humor Chile")
app.mount("/static", StaticFiles(directory=STATIC_DIR), name="static")
templates = Jinja2Templates(directory=TEMPLATES_DIR)
templates.env.globals["formatear_fecha"] = formatear_fecha
templates.env.globals["formatear_rango_fechas"] = formatear_rango_fechas
templates.env.globals["anio_edicion"] = anio_edicion


@app.get("/", response_class=HTMLResponse)
def portada(request: Request) -> HTMLResponse:
    """Portada: listado de ediciones cargadas, de la más reciente a la más antigua."""
    ediciones = listar_ediciones()
    return templates.TemplateResponse(
        request,
        "inicio.html",
        {"titulo": "Inicio", "ediciones": ediciones},
    )
