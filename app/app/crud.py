from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from ..database import get_db
from .. import models, schemas

router = APIRouter(prefix="/ganado", tags=["Ganado"])

@router.post("/", response_model=schemas.GanadoRead, status_code=status.HTTP_201_CREATED)
def create_ganado(item: schemas.GanadoCreate, db: Session = Depends(get_db)):
    # verificar duplicado
    existing = db.query(models.Ganado).filter(models.Ganado.numero_arete == item.numero_arete).first()
    if existing:
        raise HTTPException(status_code=400, detail="Número de arete ya existe")
    ganado = models.Ganado(**item.dict())
    ganado.calcular_valor()
    db.add(ganado)
    db.commit()
    db.refresh(ganado)
    return ganado

@router.get("/", response_model=list[schemas.GanadoRead])
def list_ganado(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    return db.query(models.Ganado).offset(skip).limit(limit).all()

@router.get("/{ganado_id}", response_model=schemas.GanadoRead)
def get_ganado(ganado_id: str, db: Session = Depends(get_db)):
    ganado = db.query(models.Ganado).filter(models.Ganado.id == ganado_id).first()
    if not ganado:
        raise HTTPException(status_code=404, detail="Registro no encontrado")
    return ganado

@router.put("/{ganado_id}", response_model=schemas.GanadoRead)
def update_ganado(ganado_id: str, item: schemas.GanadoCreate, db: Session = Depends(get_db)):
    ganado = db.query(models.Ganado).filter(models.Ganado.id == ganado_id).first()
    if not ganado:
        raise HTTPException(status_code=404, detail="Registro no encontrado")
    for field, value in item.dict().items():
        setattr(ganado, field, value)
    ganado.calcular_valor()
    db.commit()
    db.refresh(ganado)
    return ganado

@router.delete("/{ganado_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_ganado(ganado_id: str, db: Session = Depends(get_db)):
    ganado = db.query(models.Ganado).filter(models.Ganado.id == ganado_id).first()
    if not ganado:
        raise HTTPException(status_code=404, detail="Registro no encontrado")
    db.delete(ganado)
    db.commit()
    return None
