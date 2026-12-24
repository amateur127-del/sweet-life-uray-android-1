"""Initial Sweet Life domain schema.

Revision ID: 0001_initial
Revises:
"""

from alembic import op

from app.models.base import Base
from app.models import *  # noqa: F403

revision = "0001_initial"
down_revision = None
branch_labels = None
depends_on = None

_INITIAL_TABLES = (
    "resources",
    "clients",
    "bookings",
    "resource_closures",
    "price_rules",
    "booking_adjustments",
    "admin_users",
    "audit_logs",
)


def upgrade() -> None:
    op.execute("CREATE EXTENSION IF NOT EXISTS btree_gist")
    Base.metadata.create_all(
        bind=op.get_bind(),
        tables=[Base.metadata.tables[name] for name in _INITIAL_TABLES],
    )


def downgrade() -> None:
    Base.metadata.drop_all(
        bind=op.get_bind(),
        tables=[Base.metadata.tables[name] for name in _INITIAL_TABLES],
    )
