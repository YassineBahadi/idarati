from sqlalchemy import Column, Integer, ForeignKey, DateTime, Enum, String, Text
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.database import Base
import enum

class StatutDemande(enum.Enum):
    CREEE = "CREEE"
    DOCUMENTS_EN_ATTENTE = "DOCUMENTS_EN_ATTENTE"
    RDV_CONFIRME = "RDV_CONFIRME"
    EN_TRAITEMENT = "EN_TRAITEMENT"
    PRETE = "PRETE"
    TERMINEE = "TERMINEE"
    EN_COURS = "EN_COURS"
    ACCEPTEE = "ACCEPTEE"
    REFUSEE = "REFUSEE"
    EN_ATTENTE = "EN_ATTENTE"

class Demande(Base):
    __tablename__ = "demandes"
    
    id = Column(Integer, primary_key=True, index=True)
    numero_dossier = Column(String(30), unique=True, nullable=True)
    citoyen_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"))
    demarche_id = Column(Integer, ForeignKey("demarches.id", ondelete="CASCADE"))
    centre_id = Column(Integer, ForeignKey("administrative_centers.id", ondelete="SET NULL"), nullable=True)
    date_creation = Column(DateTime, server_default=func.now()) 
    statut = Column(Enum(StatutDemande), nullable=False, default=StatutDemande.EN_ATTENTE)
    retrait_mode = Column(String(30), nullable=True)
    adresse_livraison = Column(Text, nullable=True)
    statut_livraison = Column(String(50), nullable=True)
    
    
    citoyen = relationship("User", back_populates="demandes")

    demarche = relationship("Demarche", back_populates="demandes")

    documents = relationship("Document", back_populates="demande", cascade="all, delete-orphan")
