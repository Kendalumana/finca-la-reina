from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime
import uuid

class GanadoBase(BaseModel):
    numero_arete: str = Field(..., example="A12345")
    numero_animal: Optional[str] = Field(None, example="352")
    vendedor: Optional[str] = Field(None, example="1817")
    cedula_vendedor: Optional[str] = Field(None, example="3-0225-0668")
    numero_factura: Optional[str] = Field(None, example="146170")
    nombre: Optional[str] = Field(None, example="Morocha")
    tipo_raza: str = Field(..., example="TERNERA")
    color: str = Field(..., example="ROJO")
    peso_kg: float = Field(..., example=150.0)
    precio_kilo: float = Field(..., example=700.0)
    observaciones: Optional[str] = Field(None, example="Arete 188001805723 EH0248766")
    foto: Optional[str] = None

class GanadoCreate(GanadoBase):
    pass

class GanadoUpdate(BaseModel):
    numero_arete: Optional[str] = None
    numero_animal: Optional[str] = None
    vendedor: Optional[str] = None
    cedula_vendedor: Optional[str] = None
    numero_factura: Optional[str] = None
    nombre: Optional[str] = None
    tipo_raza: Optional[str] = None
    color: Optional[str] = None
    peso_kg: Optional[float] = None
    precio_kilo: Optional[float] = None
    observaciones: Optional[str] = None
    foto: Optional[str] = None

class GanadoRead(GanadoBase):
    id: uuid.UUID
    valor_total: float
    fecha_registro: datetime

    class Config:
        from_attributes = True
