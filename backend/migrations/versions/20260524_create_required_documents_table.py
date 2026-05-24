from alembic import op
import sqlalchemy as sa


revision = "20260524_create_required_documents_table"
down_revision = "20260518_require_signup_phone_cin"
branch_labels = None
depends_on = None


def upgrade():
    op.create_table(
        "required_documents",
        sa.Column("id", sa.Integer, primary_key=True),
        sa.Column(
            "demarche_id",
            sa.Integer,
            sa.ForeignKey("demarches.id", ondelete="CASCADE")
        ),
        sa.Column("nom", sa.String(150), nullable=False),
        sa.Column("ordre", sa.Integer, nullable=False, server_default="1"),
    )


def downgrade():
    op.drop_table("required_documents")