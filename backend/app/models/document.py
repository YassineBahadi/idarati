from sqlalchemy import Column, Integer, String, Text, Boolean, ForeignKey
from sqlalchemy.orm import relationship
from app.database import Base

class Document(Base):
    __tablename__ = "documents"
    
    id = Column(Integer, primary_key=True, index=True)
    demande_id = Column(Integer, ForeignKey("demandes.id", ondelete="CASCADE"))
    nom = Column(String(150), nullable=False)  # Ex: "Carte d'identité", "Justificatif de domicile"
    type = Column(String(50), nullable=True)   # Ex: "PDF", "JPEG", "PNG"
    url = Column(Text, nullable=True)          # Chemin du fichier stocké
    valide = Column(Boolean, default=False)    # Validé par l'admin ?
    

    demande = relationship("Demande", back_populates="documents")