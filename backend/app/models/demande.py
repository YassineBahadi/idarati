from sqlalchemy import Column, Integer, ForeignKey, DateTime, Enum
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.database import Base
import enum

class StatutDemande(enum.Enum):
    EN_COURS = "EN_COURS"
    ACCEPTEE = "ACCEPTEE"
    REFUSEE = "REFUSEE"
    EN_ATTENTE = "EN_ATTENTE"

class Demande(Base):
    __tablename__ = "demandes"
    
    id = Column(Integer, primary_key=True, index=True)
    citoyen_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"))
    demarche_id = Column(Integer, ForeignKey("demarches.id", ondelete="CASCADE"))
    date_creation = Column(DateTime, server_default=func.now()) 
    statut = Column(Enum(StatutDemande), nullable=False, default=StatutDemande.EN_ATTENTE)
    
    
    citoyen = relationship("User", back_populates="demandes")

    demarche = relationship("Demarche", back_populates="demandes")

    documents = relationship("Document", back_populates="demande", cascade="all, delete-orphan")
