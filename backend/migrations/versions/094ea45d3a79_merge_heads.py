"""merge heads

Revision ID: 094ea45d3a79
Revises: 20260519_request_document_required_type, 20260524_create_required_documents_table
Create Date: 2026-05-24 23:45:58.682206

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = '094ea45d3a79'
down_revision: Union[str, Sequence[str], None] = ('20260519_request_document_required_type', '20260524_create_required_documents_table')
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""
    pass


def downgrade() -> None:
    """Downgrade schema."""
    pass
