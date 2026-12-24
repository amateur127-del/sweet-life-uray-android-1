"""Add multi-resource booking allocations.

Revision ID: 0002_booking_allocations
Revises: 0001_initial
"""
from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects.postgresql import ExcludeConstraint

revision = "0002_booking_allocations"
down_revision = "0001_initial"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "booking_allocations",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column(
            "booking_id",
            sa.Integer(),
            sa.ForeignKey("bookings.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("resource_id", sa.Integer(), sa.ForeignKey("resources.id"), nullable=False),
        sa.Column("allocation_type", sa.String(length=16), nullable=False),
        sa.Column("starts_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("ends_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("is_active", sa.Boolean(), server_default=sa.text("true"), nullable=False),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.Column(
            "updated_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.CheckConstraint("ends_at > starts_at", name="ck_booking_allocations_valid_time_range"),
        sa.CheckConstraint(
            "allocation_type IN ('primary', 'gazebo', 'bath')",
            name="ck_booking_allocations_valid_allocation_type",
        ),
        ExcludeConstraint(
            ("resource_id", "="),
            (sa.text("tstzrange(starts_at, ends_at, '[)')"), "&&"),
            where=sa.text("is_active IS TRUE"),
            using="gist",
            name="ex_booking_allocations_resource_time_active",
        ),
    )
    op.create_index(
        "ix_booking_allocations_booking",
        "booking_allocations",
        ["booking_id"],
    )
    op.execute(
        """
        INSERT INTO booking_allocations (
            booking_id, resource_id, allocation_type, starts_at, ends_at, is_active
        )
        SELECT
            id,
            resource_id,
            'primary',
            starts_at,
            ends_at,
            status IN ('pending', 'confirmed', 'in_progress')
        FROM bookings
        """
    )


def downgrade() -> None:
    op.drop_index("ix_booking_allocations_booking", table_name="booking_allocations")
    op.drop_table("booking_allocations")
