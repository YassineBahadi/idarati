"""complete classique schema

Revision ID: 20260525_complete_schema
Revises: 20260519_req_doc_type
Create Date: 2026-05-25
"""

from alembic import op

revision = "20260525_complete_schema"
down_revision = "20260519_request_document_required_type"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("ALTER TABLE users ADD COLUMN IF NOT EXISTS adresse TEXT")
    op.execute("ALTER TABLE users ADD COLUMN IF NOT EXISTS ville VARCHAR(100)")
    op.execute("ALTER TABLE demarches ADD COLUMN IF NOT EXISTS frais VARCHAR(100)")
    op.execute("ALTER TABLE demarches ADD COLUMN IF NOT EXISTS administration VARCHAR(150)")
    op.execute("ALTER TABLE demandes ADD COLUMN IF NOT EXISTS numero_dossier VARCHAR(30)")
    op.execute("ALTER TABLE demandes ADD COLUMN IF NOT EXISTS centre_id INTEGER")
    op.execute("CREATE UNIQUE INDEX IF NOT EXISTS ix_demandes_numero_dossier ON demandes (numero_dossier)")
    op.execute("ALTER TABLE rendez_vous ADD COLUMN IF NOT EXISTS demande_id INTEGER")
    op.execute("ALTER TABLE rendez_vous ADD COLUMN IF NOT EXISTS demarche_id INTEGER")
    op.execute("ALTER TABLE rendez_vous ADD COLUMN IF NOT EXISTS centre_id INTEGER")
    op.execute("ALTER TABLE notifications ADD COLUMN IF NOT EXISTS lu BOOLEAN DEFAULT FALSE NOT NULL")

    op.execute(
        """
        CREATE TABLE IF NOT EXISTS administrative_centers (
            id SERIAL PRIMARY KEY,
            nom VARCHAR(150) NOT NULL,
            ville VARCHAR(100) NOT NULL,
            type_demarche VARCHAR(100),
            adresse TEXT NOT NULL,
            latitude FLOAT,
            longitude FLOAT,
            distance_km FLOAT
        )
        """
    )
    op.execute("CREATE INDEX IF NOT EXISTS ix_administrative_centers_id ON administrative_centers (id)")

    op.execute(
        """
        CREATE TABLE IF NOT EXISTS required_documents (
            id SERIAL PRIMARY KEY,
            demarche_id INTEGER REFERENCES demarches(id) ON DELETE CASCADE,
            nom VARCHAR(150) NOT NULL,
            ordre INTEGER NOT NULL
        )
        """
    )
    op.execute("CREATE INDEX IF NOT EXISTS ix_required_documents_id ON required_documents (id)")

    op.execute(
        """
        CREATE TABLE IF NOT EXISTS request_status_history (
            id SERIAL PRIMARY KEY,
            demande_id INTEGER REFERENCES demandes(id) ON DELETE CASCADE,
            statut VARCHAR(50) NOT NULL,
            label VARCHAR(200) NOT NULL,
            date_creation TIMESTAMP WITHOUT TIME ZONE DEFAULT now()
        )
        """
    )
    op.execute("CREATE INDEX IF NOT EXISTS ix_request_status_history_id ON request_status_history (id)")

    op.execute(
        """
        CREATE TABLE IF NOT EXISTS checklist_items (
            id SERIAL PRIMARY KEY,
            demande_id INTEGER REFERENCES demandes(id) ON DELETE CASCADE,
            nom VARCHAR(150) NOT NULL,
            checked BOOLEAN NOT NULL DEFAULT FALSE
        )
        """
    )
    op.execute("CREATE INDEX IF NOT EXISTS ix_checklist_items_id ON checklist_items (id)")

    _add_fk_if_missing("fk_demandes_centre_id_administrative_centers", "demandes", "centre_id", "administrative_centers", "id", "SET NULL")
    _add_fk_if_missing("fk_rendez_vous_demande_id_demandes", "rendez_vous", "demande_id", "demandes", "id", "CASCADE")
    _add_fk_if_missing("fk_rendez_vous_demarche_id_demarches", "rendez_vous", "demarche_id", "demarches", "id", "CASCADE")
    _add_fk_if_missing("fk_rendez_vous_centre_id_administrative_centers", "rendez_vous", "centre_id", "administrative_centers", "id", "SET NULL")


def downgrade() -> None:
    op.execute("ALTER TABLE rendez_vous DROP CONSTRAINT IF EXISTS fk_rendez_vous_centre_id_administrative_centers")
    op.execute("ALTER TABLE rendez_vous DROP CONSTRAINT IF EXISTS fk_rendez_vous_demarche_id_demarches")
    op.execute("ALTER TABLE rendez_vous DROP CONSTRAINT IF EXISTS fk_rendez_vous_demande_id_demandes")
    op.execute("ALTER TABLE demandes DROP CONSTRAINT IF EXISTS fk_demandes_centre_id_administrative_centers")
    op.execute("DROP INDEX IF EXISTS ix_checklist_items_id")
    op.execute("DROP TABLE IF EXISTS checklist_items")
    op.execute("DROP INDEX IF EXISTS ix_request_status_history_id")
    op.execute("DROP TABLE IF EXISTS request_status_history")
    op.execute("DROP INDEX IF EXISTS ix_required_documents_id")
    op.execute("DROP TABLE IF EXISTS required_documents")
    op.execute("DROP INDEX IF EXISTS ix_administrative_centers_id")
    op.execute("DROP TABLE IF EXISTS administrative_centers")
    op.execute("ALTER TABLE notifications DROP COLUMN IF EXISTS lu")
    op.execute("ALTER TABLE rendez_vous DROP COLUMN IF EXISTS centre_id")
    op.execute("ALTER TABLE rendez_vous DROP COLUMN IF EXISTS demarche_id")
    op.execute("ALTER TABLE rendez_vous DROP COLUMN IF EXISTS demande_id")
    op.execute("DROP INDEX IF EXISTS ix_demandes_numero_dossier")
    op.execute("ALTER TABLE demandes DROP COLUMN IF EXISTS centre_id")
    op.execute("ALTER TABLE demandes DROP COLUMN IF EXISTS numero_dossier")
    op.execute("ALTER TABLE demarches DROP COLUMN IF EXISTS administration")
    op.execute("ALTER TABLE demarches DROP COLUMN IF EXISTS frais")
    op.execute("ALTER TABLE users DROP COLUMN IF EXISTS ville")
    op.execute("ALTER TABLE users DROP COLUMN IF EXISTS adresse")


def _add_fk_if_missing(
    constraint_name: str,
    table_name: str,
    column_name: str,
    target_table: str,
    target_column: str,
    on_delete: str,
) -> None:
    op.execute(
        f"""
        DO $$
        BEGIN
            IF NOT EXISTS (
                SELECT 1 FROM pg_constraint
                WHERE conname = '{constraint_name}'
            ) THEN
                ALTER TABLE {table_name}
                ADD CONSTRAINT {constraint_name}
                FOREIGN KEY ({column_name})
                REFERENCES {target_table}({target_column}) ON DELETE {on_delete};
            END IF;
        END $$;
        """
    )
