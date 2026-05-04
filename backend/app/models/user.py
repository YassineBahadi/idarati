from sqlalchemy import Column, Integer, String, Enum, ForeignKey  # ← AJOUTE ForeignKey
from sqlalchemy.orm import relationship  # ← AJOUTE relationship
from app.database import Base
import enum

class UserRole(enum.Enum):
    CITOYEN = "CITOYEN"
    ADMIN_METIER = "ADMIN_METIER"
    ADMIN_GLOBAL = "ADMIN_GLOBAL"

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    nom = Column(String)
    prenom = Column(String)
    email = Column(String, unique=True)
    mot_de_passe = Column(String)
    role = Column(Enum(UserRole))
    service_id = Column(Integer, ForeignKey("services.id", ondelete="SET NULL"), nullable=True)
    

    service = relationship("Service", back_populates="admins")

    demandes = relationship("Demande", back_populates="citoyen", cascade="all, delete-orphan")

    rendez_vous = relationship("RendezVous", back_populates="citoyen", cascade="all, delete-orphan")

    notifications = relationship("Notification", back_populates="user", cascade="all, delete-orphan", order_by="Notification.date_envoi.desc()")

    coffre_fort = relationship("CoffreFort", back_populates="citoyen", uselist=False, cascade="all, delete-orphan")

    conversations_ia = relationship("SessionIA", back_populates="citoyen", cascade="all, delete-orphan")