"""require signup phone and cin

Revision ID: 20260518_require_signup_phone_cin
Revises: 20260518_classique_karim
Create Date: 2026-05-18
"""

from alembic import op


revision = "20260518_require_signup_phone_cin"
down_revision = "20260518_classique_karim"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        "UPDATE users SET telephone = CONCAT('UNKNOWN-', id) "
        "WHERE telephone IS NULL OR BTRIM(telephone) = ''"
    )
    op.execute("ALTER TABLE users ALTER COLUMN telephone SET NOT NULL")


def downgrade() -> None:
    op.execute("ALTER TABLE users ALTER COLUMN telephone DROP NOT NULL")
