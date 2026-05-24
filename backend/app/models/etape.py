from sqlalchemy import Column, Integer, String, Text, ForeignKey
from sqlalchemy.orm import relationship
from app.database import Base
                
class Etape(Base):
    __tablename__ = "etapes"
    
    id = Column(Integer, primary_key=True, index=True)
    demarche_id = Column(Integer, ForeignKey("demarches.id", ondelete="CASCADE"))
    ordre = Column(Integer, nullable=False) 
    titre = Column(String(150), nullable=False)
    description = Column(Text, nullable=True)

    demarche = relationship("Demarche", back_populates="etapes")