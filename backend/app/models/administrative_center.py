from sqlalchemy import Column, Float, Integer, String, Text

from app.database import Base


class AdministrativeCenter(Base):
    __tablename__ = "administrative_centers"

    id = Column(Integer, primary_key=True, index=True)
    nom = Column(String(150), nullable=False)
    ville = Column(String(100), nullable=False)
    type_demarche = Column(String(100), nullable=True)
    adresse = Column(Text, nullable=False)
    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)
    distance_km = Column(Float, nullable=True)
    horaires = Column(Text, nullable=True)
    demarches_supportees = Column(Text, nullable=True)
    telephone = Column(String(50), nullable=True)
