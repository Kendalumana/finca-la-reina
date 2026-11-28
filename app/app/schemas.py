from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime
import uuid

class GanadoBase(BaseModel):
    numero_arete: str = Field(..., example="A12345")
    nombre: Optional[str] = Field(None, example="Toro Bravo")
    tipo_raza: str = Field(..., example="Brahman")
    color: str = Field(..., example="Marrón")
    peso_kg: float = Field(..., example=350.5)
    precio_kilo: float = Field(..., example=2.5)
    observaciones: Optional[str] = None

class GanadoCreate(GanadoBase):
    pass

class GanadoRead(GanadoBase):
    id: uuid.UUID
    valor_total: float
    fecha_registro: datetime

    class Config:
        orm_mode = True
