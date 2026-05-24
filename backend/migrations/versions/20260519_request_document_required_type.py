"""link request documents to required document type

Revision ID: 20260519_request_document_required_type
Revises: 20260518_require_signup_phone_cin
Create Date: 2026-05-19
"""

from alembic import op


revision = "20260519_request_document_required_type"
down_revision = "20260518_require_signup_phone_cin"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        "ALTER TABLE request_documents "
        "ADD COLUMN IF NOT EXISTS required_document_id INTEGER"
    )
    op.execute(
        """
        DO $$
        BEGIN
            IF NOT EXISTS (
                SELECT 1 FROM pg_constraint
                WHERE conname = 'fk_request_documents_required_document'
            ) THEN
                ALTER TABLE request_documents
                ADD CONSTRAINT fk_request_documents_required_document
                FOREIGN KEY (required_document_id)
                REFERENCES required_documents(id) ON DELETE SET NULL;
            END IF;
        END $$;
        """
    )


def downgrade() -> None:
    op.execute(
        "ALTER TABLE request_documents "
        "DROP CONSTRAINT IF EXISTS fk_request_documents_required_document"
    )
    op.execute(
        "ALTER TABLE request_documents "
        "DROP COLUMN IF EXISTS required_document_id"
    )
