from sqlalchemy import Column, Integer, String, Text
from sqlalchemy.orm import relationship  # ← AJOUTE relationship
from app.database import Base

class Service(Base):
    __tablename__ = "services"
    
    id = Column(Integer, primary_key=True, index=True)
    nom = Column(String(100), nullable=False)
    adresse = Column(Text, nullable=True)
    ville = Column(String(100), nullable=True)
    

    admins = relationship("User", back_populates="service")


    demarches = relationship("Demarche", back_populates="service", cascade="all, delete-orphan")

    
    rendez_vous = relationship("RendezVous", back_populates="service", cascade="all, delete-orphan")