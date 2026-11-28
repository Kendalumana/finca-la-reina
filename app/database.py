import os
from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker

DEFAULT_SUPABASE_URL = "postgresql://postgres.ndbbautsokunsfwfezbo:FincaLaReina12345@aws-1-us-west-2.pooler.supabase.com:5432/postgres?sslmode=require"

DATABASE_URL = os.getenv("DATABASE_URL", DEFAULT_SUPABASE_URL)

engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
