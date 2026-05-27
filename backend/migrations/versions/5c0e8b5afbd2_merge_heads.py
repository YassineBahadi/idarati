"""merge_heads

Revision ID: 5c0e8b5afbd2
Revises: 20260525_complete_schema, 94273c1c0833
Create Date: 2026-05-27 15:55:10.887065

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = '5c0e8b5afbd2'
down_revision: Union[str, Sequence[str], None] = ('20260525_complete_schema', '94273c1c0833')
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""
    pass


def downgrade() -> None:
    """Downgrade schema."""
    pass
