"""notifications channels and device tokens

Revision ID: 20260528_notifications_channels
Revises: 20260528_create_suggestions
Create Date: 2026-05-28
"""

from alembic import op


revision = "20260528_notifications_channels"
down_revision = "20260528_create_suggestions"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("ALTER TABLE users ADD COLUMN IF NOT EXISTS fcm_token TEXT")
    op.execute("ALTER TABLE users ADD COLUMN IF NOT EXISTS push_platform VARCHAR(30)")
    op.execute("ALTER TABLE notifications ADD COLUMN IF NOT EXISTS request_id INTEGER")
    op.execute("ALTER TABLE notifications ADD COLUMN IF NOT EXISTS appointment_id INTEGER")
    op.execute("ALTER TABLE notifications ADD COLUMN IF NOT EXISTS titre VARCHAR(255)")
    op.execute("ALTER TABLE notifications ADD COLUMN IF NOT EXISTS canal VARCHAR(50) DEFAULT 'in_app' NOT NULL")
    op.execute("ALTER TABLE notifications ADD COLUMN IF NOT EXISTS push_sent BOOLEAN DEFAULT FALSE NOT NULL")
    op.execute("ALTER TABLE notifications ADD COLUMN IF NOT EXISTS delivery_status VARCHAR(50)")
    op.execute("ALTER TABLE notifications ADD COLUMN IF NOT EXISTS scheduled_for TIMESTAMP WITHOUT TIME ZONE")
    _add_fk_if_missing("fk_notifications_request_id_demandes", "notifications", "request_id", "demandes", "id", "SET NULL")
    _add_fk_if_missing("fk_notifications_appointment_id_rendez_vous", "notifications", "appointment_id", "rendez_vous", "id", "SET NULL")
    op.execute("CREATE INDEX IF NOT EXISTS ix_notifications_user_id ON notifications (user_id)")
    op.execute("CREATE INDEX IF NOT EXISTS ix_notifications_scheduled_for ON notifications (scheduled_for)")


def downgrade() -> None:
    op.execute("DROP INDEX IF EXISTS ix_notifications_scheduled_for")
    op.execute("DROP INDEX IF EXISTS ix_notifications_user_id")
    op.execute("ALTER TABLE notifications DROP CONSTRAINT IF EXISTS fk_notifications_appointment_id_rendez_vous")
    op.execute("ALTER TABLE notifications DROP CONSTRAINT IF EXISTS fk_notifications_request_id_demandes")
    op.execute("ALTER TABLE notifications DROP COLUMN IF EXISTS scheduled_for")
    op.execute("ALTER TABLE notifications DROP COLUMN IF EXISTS delivery_status")
    op.execute("ALTER TABLE notifications DROP COLUMN IF EXISTS push_sent")
    op.execute("ALTER TABLE notifications DROP COLUMN IF EXISTS canal")
    op.execute("ALTER TABLE notifications DROP COLUMN IF EXISTS titre")
    op.execute("ALTER TABLE notifications DROP COLUMN IF EXISTS appointment_id")
    op.execute("ALTER TABLE notifications DROP COLUMN IF EXISTS request_id")
    op.execute("ALTER TABLE users DROP COLUMN IF EXISTS push_platform")
    op.execute("ALTER TABLE users DROP COLUMN IF EXISTS fcm_token")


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
