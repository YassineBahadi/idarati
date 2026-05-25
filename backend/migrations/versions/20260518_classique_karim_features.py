"""classique karim features

Revision ID: 20260518_classique_karim
Revises: e52f277bed22
Create Date: 2026-05-18
"""

from alembic import op


revision = "20260518_classique_karim"
down_revision = "e52f277bed22"
branch_labels = None
depends_on = None


def upgrade() -> None:
    for status in ["CREEE", "DOCUMENTS_EN_ATTENTE", "RDV_CONFIRME", "EN_TRAITEMENT", "PRETE", "TERMINEE"]:
        op.execute(f"ALTER TYPE statutdemande ADD VALUE IF NOT EXISTS '{status}'")
    op.execute("ALTER TABLE coffre_fort_documents ADD COLUMN IF NOT EXISTS taille INTEGER")
    op.execute("ALTER TABLE coffre_fort_documents ADD COLUMN IF NOT EXISTS categorie VARCHAR(80)")
    op.execute("ALTER TABLE demandes ADD COLUMN IF NOT EXISTS retrait_mode VARCHAR(30)")
    op.execute("ALTER TABLE demandes ADD COLUMN IF NOT EXISTS adresse_livraison TEXT")
    op.execute("ALTER TABLE demandes ADD COLUMN IF NOT EXISTS statut_livraison VARCHAR(50)")
    op.execute("ALTER TABLE notifications ADD COLUMN IF NOT EXISTS sms_sent BOOLEAN DEFAULT FALSE NOT NULL")
    op.execute("ALTER TABLE notifications ADD COLUMN IF NOT EXISTS email_sent BOOLEAN DEFAULT FALSE NOT NULL")
    op.execute(
        """
        CREATE TABLE IF NOT EXISTS request_documents (
            id SERIAL PRIMARY KEY,
            demande_id INTEGER REFERENCES demandes(id) ON DELETE CASCADE,
            document_id INTEGER REFERENCES coffre_fort_documents(id) ON DELETE CASCADE,
            date_association TIMESTAMP WITHOUT TIME ZONE DEFAULT now()
        )
        """
    )
    op.execute("CREATE INDEX IF NOT EXISTS ix_request_documents_id ON request_documents (id)")


def downgrade() -> None:
    op.drop_index(op.f("ix_request_documents_id"), table_name="request_documents")
    op.drop_table("request_documents")
    op.execute("ALTER TABLE demandes DROP COLUMN IF EXISTS statut_livraison")
    op.execute("ALTER TABLE demandes DROP COLUMN IF EXISTS adresse_livraison")
    op.execute("ALTER TABLE demandes DROP COLUMN IF EXISTS retrait_mode")
    op.execute("ALTER TABLE notifications DROP COLUMN IF EXISTS email_sent")
    op.execute("ALTER TABLE notifications DROP COLUMN IF EXISTS sms_sent")
    op.execute("ALTER TABLE coffre_fort_documents DROP COLUMN IF EXISTS categorie")
    op.execute("ALTER TABLE coffre_fort_documents DROP COLUMN IF EXISTS taille")
