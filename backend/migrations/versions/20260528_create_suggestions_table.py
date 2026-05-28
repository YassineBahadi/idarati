"""create suggestions table

Revision ID: 20260528_create_suggestions
Revises: 5c0e8b5afbd2
Create Date: 2026-05-28
"""

from alembic import op


revision = "20260528_create_suggestions"
down_revision = "5c0e8b5afbd2"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        """
        CREATE TABLE IF NOT EXISTS suggestions (
            id SERIAL PRIMARY KEY,
            user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
            demarche_id INTEGER REFERENCES demarches(id) ON DELETE SET NULL,
            title VARCHAR(255) NOT NULL,
            description TEXT,
            reason TEXT,
            priority INTEGER NOT NULL DEFAULT 0,
            type VARCHAR(50) NOT NULL DEFAULT 'procedure',
            is_read BOOLEAN NOT NULL DEFAULT FALSE,
            created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT now(),
            updated_at TIMESTAMP WITHOUT TIME ZONE DEFAULT now()
        )
        """
    )
    op.execute("CREATE INDEX IF NOT EXISTS ix_suggestions_id ON suggestions (id)")
    op.execute("CREATE INDEX IF NOT EXISTS ix_suggestions_user_id ON suggestions (user_id)")
    op.execute("CREATE INDEX IF NOT EXISTS ix_suggestions_demarche_id ON suggestions (demarche_id)")


def downgrade() -> None:
    op.execute("DROP INDEX IF EXISTS ix_suggestions_demarche_id")
    op.execute("DROP INDEX IF EXISTS ix_suggestions_user_id")
    op.execute("DROP INDEX IF EXISTS ix_suggestions_id")
    op.execute("DROP TABLE IF EXISTS suggestions")
