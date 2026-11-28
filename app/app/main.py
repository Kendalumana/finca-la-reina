from fastapi import FastAPI
from .crud import router as ganado_router
from .database import Base, engine

app = FastAPI(title="Registro de Ganado", version="0.1.0")

# Crear tablas al iniciar
@app.on_event("startup")
def startup():
    Base.metadata.create_all(bind=engine)

app.include_router(ganado_router)
