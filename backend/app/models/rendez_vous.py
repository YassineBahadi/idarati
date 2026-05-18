from sqlalchemy import Column, Integer, ForeignKey, Date, Time, String, Text, Enum
from sqlalchemy.orm import relationship
from app.database import Base
import enum

class StatutRDV(enum.Enum):
    PLANIFIE = "PLANIFIE"
    ANNULE = "ANNULE"
    TERMINE = "TERMINE"

class RendezVous(Base):
    __tablename__ = "rendez_vous"
    
    id = Column(Integer, primary_key=True, index=True)
    citoyen_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"))
    service_id = Column(Integer, ForeignKey("services.id", ondelete="CASCADE"))
    demande_id = Column(Integer, ForeignKey("demandes.id", ondelete="CASCADE"), nullable=True)
    demarche_id = Column(Integer, ForeignKey("demarches.id", ondelete="CASCADE"), nullable=True)
    centre_id = Column(Integer, ForeignKey("administrative_centers.id", ondelete="SET NULL"), nullable=True)
    date = Column(Date, nullable=False)
    heure = Column(Time, nullable=False)
    statut = Column(Enum(StatutRDV), nullable=False, default=StatutRDV.PLANIFIE)
    localisation = Column(Text, nullable=True) 
    

    citoyen = relationship("User", back_populates="rendez_vous")
    
    service = relationship("Service", back_populates="rendez_vous")
