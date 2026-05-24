from sqlalchemy import Column, Integer, String, Text, ForeignKey
from sqlalchemy.orm import relationship
from app.database import Base

class TemplateReponse(Base):
    __tablename__ = "template_reponses"
    
    id = Column(Integer, primary_key=True, index=True)
    demarche_id = Column(Integer, ForeignKey("demarches.id", ondelete="CASCADE"), nullable=False)
    contexte = Column(String(50), nullable=False)  # 'renouvellement', 'perte', 'premiere_demande'
    texte_darija = Column(Text, nullable=False)   # Template avec placeholders {documents} {etapes}
    
    # Relation
    demarche = relationship("Demarche")