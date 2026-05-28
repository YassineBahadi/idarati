from alembic import op


revision = "20260524_create_required_documents_table"
down_revision = "20260518_require_signup_phone_cin"
branch_labels = None
depends_on = None


def upgrade():
    op.execute(
        """
        CREATE TABLE IF NOT EXISTS required_documents (
            id SERIAL PRIMARY KEY,
            demarche_id INTEGER REFERENCES demarches(id) ON DELETE CASCADE,
            nom VARCHAR(150) NOT NULL,
            ordre INTEGER NOT NULL DEFAULT 1
        )
        """
    )
    op.execute("CREATE INDEX IF NOT EXISTS ix_required_documents_id ON required_documents (id)")


def downgrade():
    op.execute("DROP INDEX IF EXISTS ix_required_documents_id")
    op.execute("DROP TABLE IF EXISTS required_documents")
