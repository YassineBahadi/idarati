from sqlalchemy import Column, Integer, String, Text, Boolean, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.database import Base

class CoffreFort(Base):
    __tablename__ = "coffre_fort"
    
    id = Column(Integer, primary_key=True, index=True)
    citoyen_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), unique=True)
    
    citoyen = relationship("User", back_populates="coffre_fort")
    
    documents = relationship("CoffreFortDocument", back_populates="coffre_fort", cascade="all, delete-orphan")


class CoffreFortDocument(Base):
    __tablename__ = "coffre_fort_documents"
    
    id = Column(Integer, primary_key=True, index=True)
    coffre_fort_id = Column(Integer, ForeignKey("coffre_fort.id", ondelete="CASCADE"))
    nom = Column(String(150), nullable=False)     
    type = Column(String(50), nullable=True)       
    url = Column(Text, nullable=True)              
    taille = Column(Integer, nullable=True)
    categorie = Column(String(80), nullable=True)
    date_upload = Column(DateTime, server_default=func.now())
    valide = Column(Boolean, default=False)        
    
    coffre_fort = relationship("CoffreFort", back_populates="documents")
