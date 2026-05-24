from sqlalchemy import Column, DateTime, ForeignKey, Integer
from sqlalchemy.sql import func

from app.database import Base


class RequestDocument(Base):
    __tablename__ = "request_documents"

    id = Column(Integer, primary_key=True, index=True)
    demande_id = Column(Integer, ForeignKey("demandes.id", ondelete="CASCADE"))
    document_id = Column(
        Integer,
        ForeignKey("coffre_fort_documents.id", ondelete="CASCADE"),
    )
    required_document_id = Column(
        Integer,
        ForeignKey("required_documents.id", ondelete="SET NULL"),
        nullable=True,
    )
    date_association = Column(DateTime, server_default=func.now())
