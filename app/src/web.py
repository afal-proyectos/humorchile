"""Aplicación web Humor Chile: instancia FastAPI, configuración y rutas."""

from pathlib import Path

from dotenv import load_dotenv
from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates

# Carga las variables de .env (si existe) en el entorno del proceso.
load_dotenv()

BASE_DIR = Path(__file__).resolve().parent
TEMPLATES_DIR = BASE_DIR / "templates"
STATIC_DIR = BASE_DIR / "static"

app = FastAPI(title="Humor Chile")
app.mount("/static", StaticFiles(directory=STATIC_DIR), name="static")
templates = Jinja2Templates(directory=TEMPLATES_DIR)


@app.get("/", response_class=HTMLResponse)
def portada(request: Request) -> HTMLResponse:
    """Página inicial provisional; el listado de ediciones llega en HU03."""
    return templates.TemplateResponse(
        request,
        "inicio.html",
        {"titulo": "Inicio"},
    )
