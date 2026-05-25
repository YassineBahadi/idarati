from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base

# Connexion à PostgreSQL (mot de passe = postgres)
DATABASE_URL = "postgresql://postgres:postgres@localhost:5432/idarati"

engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()