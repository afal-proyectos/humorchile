"""Iniciador de la aplicación web Humor Chile.

Uso local desde la raíz del repositorio:
    python app/main.py

También se puede iniciar con recarga automática:
    uvicorn app.main:app --reload
"""

import sys
from pathlib import Path

import uvicorn

# Permite importar el paquete `src` tanto si se ejecuta este archivo como
# script (`python app/main.py`) como si se importa `app.main:app` con Uvicorn.
APP_DIR = Path(__file__).resolve().parent
if str(APP_DIR) not in sys.path:
    sys.path.insert(0, str(APP_DIR))

from src.web import app  # noqa: E402


if __name__ == "__main__":
    uvicorn.run(app, host="127.0.0.1", port=8000)
