from sqlalchemy import Boolean, Column, Integer, Text, DateTime, String, ForeignKey
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.database import Base

class Notification(Base):
    __tablename__ = "notifications"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"))
    request_id = Column(Integer, ForeignKey("demandes.id", ondelete="SET NULL"), nullable=True)
    appointment_id = Column(Integer, ForeignKey("rendez_vous.id", ondelete="SET NULL"), nullable=True)
    titre = Column(String(255), nullable=True)
    message = Column(Text, nullable=False)
    date_envoi = Column(DateTime, server_default=func.now())
    type = Column(String(50), nullable=True)
    canal = Column(String(50), nullable=False, default="in_app")
    lu = Column(Boolean, nullable=False, default=False)
    sms_sent = Column(Boolean, nullable=False, default=False)
    email_sent = Column(Boolean, nullable=False, default=False)
    push_sent = Column(Boolean, nullable=False, default=False)
    delivery_status = Column(String(50), nullable=True)
    scheduled_for = Column(DateTime, nullable=True)
    


    user = relationship("User", back_populates="notifications")
