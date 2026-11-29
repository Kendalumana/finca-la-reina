import uuid
from sqlalchemy import Column, String, Float, Numeric, DateTime, Text
from sqlalchemy.dialects.postgresql import UUID
from database import Base
from datetime import datetime

class Ganado(Base):
    __tablename__ = "ganado"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    numero_arete = Column(String, unique=True, nullable=False)
    numero_animal = Column(String, nullable=True)     # Núm. de animal/lote en subasta (ej: 352, 470)
    vendedor = Column(String, nullable=True)          # Código o nombre de vendedor (ej: 1817)
    cedula_vendedor = Column(String, nullable=True)   # Cédula o contacto vendedor
    numero_factura = Column(String, nullable=True)    # Factura o subasta (ej: 146170 / UPZA)
    nombre = Column(String, nullable=True)
    tipo_raza = Column(String, nullable=False)        # Tipo: TERNERA, TERNERO, REPASTO, etc.
    color = Column(String, nullable=False)            # Color: ROJO, NEGRO, BAYO, PINTO, etc.
    peso_kg = Column(Float, nullable=False)
    precio_kilo = Column(Numeric(10, 2), nullable=False)
    valor_total = Column(Numeric(10, 2), nullable=False)
    fecha_registro = Column(DateTime, default=datetime.utcnow)
    observaciones = Column(Text, nullable=True)       # Arete oficial largo, trazabilidad, notas
    foto = Column(Text, nullable=True)

    def calcular_valor(self):
        self.valor_total = round(self.peso_kg * float(self.precio_kilo), 2)
