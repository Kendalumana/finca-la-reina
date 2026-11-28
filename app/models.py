import uuid
from sqlalchemy import Column, String, Float, Numeric, DateTime, Text
from sqlalchemy.dialects.postgresql import UUID
from database import Base
from datetime import datetime

class Ganado(Base):
    __tablename__ = "ganado"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    numero_arete = Column(String, unique=True, nullable=False)
    nombre = Column(String, nullable=True)
    tipo_raza = Column(String, nullable=False)
    color = Column(String, nullable=False)
    peso_kg = Column(Float, nullable=False)
    precio_kilo = Column(Numeric(10, 2), nullable=False)
    valor_total = Column(Numeric(10, 2), nullable=False)
    fecha_registro = Column(DateTime, default=datetime.utcnow)
    observaciones = Column(Text, nullable=True)
    foto = Column(Text, nullable=True)

    def calcular_valor(self):
        self.valor_total = round(self.peso_kg * float(self.precio_kilo), 2)
