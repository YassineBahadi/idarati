"""center geolocation fields

Revision ID: 20260528_center_geolocation
Revises: 20260528_notifications_channels
Create Date: 2026-05-28
"""

from alembic import op


revision = "20260528_center_geolocation"
down_revision = "20260528_notifications_channels"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("ALTER TABLE administrative_centers ADD COLUMN IF NOT EXISTS horaires TEXT")
    op.execute("ALTER TABLE administrative_centers ADD COLUMN IF NOT EXISTS demarches_supportees TEXT")
    op.execute("ALTER TABLE administrative_centers ADD COLUMN IF NOT EXISTS telephone VARCHAR(50)")
    op.execute("CREATE INDEX IF NOT EXISTS ix_administrative_centers_ville ON administrative_centers (ville)")
    op.execute("CREATE INDEX IF NOT EXISTS ix_administrative_centers_type_demarche ON administrative_centers (type_demarche)")


def downgrade() -> None:
    op.execute("DROP INDEX IF EXISTS ix_administrative_centers_type_demarche")
    op.execute("DROP INDEX IF EXISTS ix_administrative_centers_ville")
    op.execute("ALTER TABLE administrative_centers DROP COLUMN IF EXISTS telephone")
    op.execute("ALTER TABLE administrative_centers DROP COLUMN IF EXISTS demarches_supportees")
    op.execute("ALTER TABLE administrative_centers DROP COLUMN IF EXISTS horaires")
