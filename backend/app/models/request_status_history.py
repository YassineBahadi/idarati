from sqlalchemy import Column, DateTime, ForeignKey, Integer, String
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func

from app.database import Base


class RequestStatusHistory(Base):
    __tablename__ = "request_status_history"

    id = Column(Integer, primary_key=True, index=True)
    demande_id = Column(Integer, ForeignKey("demandes.id", ondelete="CASCADE"))
    statut = Column(String(50), nullable=False)
    label = Column(String(200), nullable=False)
    date_creation = Column(DateTime, server_default=func.now())

    demande = relationship("Demande")
