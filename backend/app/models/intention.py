from sqlalchemy import Column, Integer, String, ForeignKey
from sqlalchemy.orm import relationship
from app.database import Base

class Intention(Base):
    __tablename__ = "intentions"
    
    id = Column(Integer, primary_key=True, index=True)
    mot_darija = Column(String(50), nullable=False, index=True)  # Ex: "njedded", "bghit", "tkhlet"
    type_mot = Column(String(20), nullable=False)  # 'action', 'objet', 'etat'
    demarche_id = Column(Integer, ForeignKey("demarches.id", ondelete="SET NULL"), nullable=True)
    contexte = Column(String(50), nullable=True)  # 'renouvellement', 'perte', 'premiere_demande'
    
    # Relation
    demarche = relationship("Demarche")