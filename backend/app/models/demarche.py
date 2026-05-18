from sqlalchemy import Column, Integer, String, Text, ForeignKey
from sqlalchemy.orm import relationship
from app.database import Base

class Demarche(Base):
    __tablename__ = "demarches"
    
    id = Column(Integer, primary_key=True, index=True)
    nom = Column(String(150), nullable=False)
    description = Column(Text, nullable=True)
    type = Column(String(100), nullable=True) 
    frais = Column(String(100), nullable=True)
    administration = Column(String(150), nullable=True)
    delai_traitement = Column(Integer, nullable=True)
    service_id = Column(Integer, ForeignKey("services.id", ondelete="CASCADE"))
    

    service = relationship("Service", back_populates="demarches")

    etapes = relationship("Etape", back_populates="demarche", order_by="Etape.ordre", cascade="all, delete-orphan")

    demandes = relationship("Demande", back_populates="demarche", cascade="all, delete-orphan")
