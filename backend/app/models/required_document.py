from sqlalchemy import Column, ForeignKey, Integer, String
from sqlalchemy.orm import relationship

from app.database import Base


class RequiredDocument(Base):
    __tablename__ = "required_documents"

    id = Column(Integer, primary_key=True, index=True)
    demarche_id = Column(Integer, ForeignKey("demarches.id", ondelete="CASCADE"))
    nom = Column(String(150), nullable=False)
    ordre = Column(Integer, nullable=False, default=1)

    demarche = relationship("Demarche")
