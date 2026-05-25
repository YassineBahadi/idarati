from sqlalchemy import Column, Integer, Text, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.database import Base

class SessionIA(Base):
    __tablename__ = "session_ia"
    
    id = Column(Integer, primary_key=True, index=True)
    citoyen_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    question = Column(Text, nullable=False)
    reponse = Column(Text, nullable=False)
    date = Column(DateTime, server_default=func.now())
    

    citoyen = relationship("User", back_populates="conversations_ia")