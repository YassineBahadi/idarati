from sqlalchemy import Column, Integer, String, Enum, Date, ForeignKey, Text
from sqlalchemy.orm import relationship
from app.database import Base
import enum

class UserRole(enum.Enum):
    CITOYEN = "CITOYEN"
    ADMIN_METIER = "ADMIN_METIER"
    ADMIN_GLOBAL = "ADMIN_GLOBAL"

class User(Base):
    __tablename__ = "users"
    
    # ===== CHAMPS COMMUNS À TOUS =====
    id = Column(Integer, primary_key=True, index=True)
    nom = Column(String(100), nullable=False)
    prenom = Column(String(100), nullable=False)
    cin = Column(String(20), unique=True, nullable=False)      # Carte d'identité nationale
    telephone = Column(String(20), nullable=False)
    email = Column(String(150), unique=True, nullable=False)
    adresse = Column(Text, nullable=True)
    ville = Column(String(100), nullable=True)
    mot_de_passe = Column(Text, nullable=False)                # Text pour les hash longs
    role = Column(Enum(UserRole), nullable=False)
    
    # ===== CHAMPS SPÉCIFIQUES AUX CITOYENS =====
    date_naissance = Column(Date, nullable=True)               # NULL pour les admins
    niveau_alphabetisation = Column(String(50), nullable=True) # NULL pour les admins
    mode_interface = Column(String(20), nullable=True)         # 'vocal' ou 'ecrit' (NULL pour admins)
    
    # ===== RELATION AVEC SERVICE (uniquement pour les admins métier) =====
    service_id = Column(Integer, ForeignKey("services.id", ondelete="SET NULL"), nullable=True)
    
    # ===== RELATIONS =====
    service = relationship("Service", back_populates="admins")
    demandes = relationship("Demande", back_populates="citoyen", cascade="all, delete-orphan")
    rendez_vous = relationship("RendezVous", back_populates="citoyen", cascade="all, delete-orphan")
    notifications = relationship("Notification", back_populates="user", cascade="all, delete-orphan")
    coffre_fort = relationship("CoffreFort", back_populates="citoyen", uselist=False, cascade="all, delete-orphan")
    conversations_ia = relationship("SessionIA", back_populates="citoyen", cascade="all, delete-orphan")
