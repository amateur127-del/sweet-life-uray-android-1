from app.models import (
    AdminUser,
    AuditLog,
    Booking,
    BookingAdjustment,
    Client,
    PriceRule,
    Resource,
    ResourceClosure,
)
from app.models.base import Base


def test_domain_models_are_registered() -> None:
    expected = {
        "resources",
        "clients",
        "bookings",
        "resource_closures",
        "price_rules",
        "booking_adjustments",
        "admin_users",
        "audit_logs",
    }
    assert expected.issubset(Base.metadata.tables)
    assert all(
        model is not None
        for model in (
            AdminUser,
            AuditLog,
            Booking,
            BookingAdjustment,
            Client,
            PriceRule,
            Resource,
            ResourceClosure,
        )
    )


def test_booking_schema_has_overlap_exclusion_constraint() -> None:
    constraints = Base.metadata.tables["bookings"].constraints
    assert any(
        getattr(constraint, "name", None) == "ex_bookings_resource_time_active"
        for constraint in constraints
    )
