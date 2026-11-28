import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from crud import router as ganado_router
from database import Base, engine

app = FastAPI(
    title="Finca La Reina – Registro de Ganado",
    version="1.0.0",
    description="Sistema de registro de ganado para Finca La Reina"
)

# Habilitar CORS amplio para cualquier dispositivo o navegador
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.on_event("startup")
def startup():
    Base.metadata.create_all(bind=engine)

app.include_router(ganado_router)

# Servir panel.html directamente en la raíz de la API
@app.get("/", include_in_schema=False)
def serve_home():
    if os.path.exists("panel.html"):
        return FileResponse("panel.html")
    return {"message": "API Finca La Reina activa"}

@app.get("/LogoApp.jpg", include_in_schema=False)
def serve_logo():
    if os.path.exists("LogoApp.jpg"):
        return FileResponse("LogoApp.jpg")
    return {"error": "Logo no encontrado"}

@app.get("/panel.html", include_in_schema=False)
def serve_panel():
    if os.path.exists("panel.html"):
        return FileResponse("panel.html")
    return {"error": "Panel no encontrado"}
