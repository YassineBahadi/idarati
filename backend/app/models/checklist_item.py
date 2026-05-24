from sqlalchemy import Boolean, Column, ForeignKey, Integer, String
from sqlalchemy.orm import relationship

from app.database import Base


class ChecklistItem(Base):
    __tablename__ = "checklist_items"
    id = Column(Integer, primary_key=True, index=True)
    demande_id = Column(Integer, ForeignKey("demandes.id", ondelete="CASCADE"))
    nom = Column(String(150), nullable=False)
    checked = Column(Boolean, nullable=False, default=False)
    demande = relationship("Demande")


    
