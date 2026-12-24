"""Transactional creation of public booking holds.

All booking and resource-closure write paths must lock the affected Resource rows
in ascending ID order before checking or changing occupancy. This serializes
booking creation against other compliant writers; PostgreSQL exclusion
constraints remain the final guard against overlapping allocations.
"""
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from decimal import Decimal
from uuid import uuid4

from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.entities import (
    Booking,
    BookingAllocation,
    Client,
    Resource,
    ResourceClosure,
)


class BookingUnavailableError(Exception):
    """The requested resource interval cannot be held."""


class BookingValidationError(ValueError):
    """The booking request violates a business rule."""


@dataclass(frozen=True)
class BookingHold:
    booking_id: int
    public_code: str
    hold_expires_at: datetime
    amount_total: Decimal


def normalize_phone(phone: str) -> str:
    """Normalize a phone number to digits with an optional leading plus."""
    value = phone.strip()
    digits = "".join(character for character in value if character.isdigit())
    if not 10 <= len(digits) <= 15:
        raise BookingValidationError("Укажите корректный номер телефона.")
    return f"+{digits}"


async def create_booking_hold(
    session: AsyncSession,
    *,
    resource_id: int,
    client_name: str,
    client_phone: str,
    starts_at: datetime,
    ends_at: datetime,
    adults: int,
    children: int,
    rental_type: str,
    amount_total: Decimal,
    now: datetime | None = None,
    admin_override_lead_time: bool = False,
) -> BookingHold:
    """Create a 60-minute hold after locking and checking the requested resource.

    amount_total must come from the server-side pricing service, never from a
    client-supplied total. The caller owns the surrounding transaction.
    """
    current_time = now or datetime.now(UTC)
    if current_time.tzinfo is None or starts_at.tzinfo is None or ends_at.tzinfo is None:
        raise BookingValidationError("Дата и время должны содержать часовой пояс.")
    if ends_at <= starts_at:
        raise BookingValidationError("Время окончания должно быть позже начала.")
    if starts_at < current_time + timedelta(hours=24) and not admin_override_lead_time:
        raise BookingValidationError("Заявку необходимо подать минимум за 24 часа.")
    if adults < 1 or children < 0:
        raise BookingValidationError("Проверьте количество взрослых и детей.")
    if amount_total < 0:
        raise BookingValidationError("Стоимость не может быть отрицательной.")

    async with session.begin():
        resource = await session.scalar(
            select(Resource).where(Resource.id == resource_id).with_for_update()
        )
        if resource is None or not resource.is_active:
            raise BookingUnavailableError("Выбранный объект недоступен.")

        # Expire stale holds while holding the same resource lock used by every
        # compliant booking/closure writer. Keep status and allocation state in sync.
        expired_ids = list(
            (
                await session.scalars(
                    select(Booking.id).where(
                        Booking.resource_id == resource_id,
                        Booking.status == "pending",
                        Booking.hold_expires_at.is_not(None),
                        Booking.hold_expires_at <= current_time,
                    )
                )
            ).all()
        )
        if expired_ids:
            await session.execute(
                update(Booking)
                .where(Booking.id.in_(expired_ids))
                .values(status="expired", updated_at=current_time)
            )
            await session.execute(
                update(BookingAllocation)
                .where(BookingAllocation.booking_id.in_(expired_ids))
                .values(is_active=False, updated_at=current_time)
            )

        closure = await session.scalar(
            select(ResourceClosure.id)
            .where(
                ResourceClosure.resource_id == resource_id,
                ResourceClosure.starts_at < ends_at,
                ResourceClosure.ends_at > starts_at,
            )
            .limit(1)
        )
        if closure is not None:
            raise BookingUnavailableError("На выбранное время объект закрыт.")

        occupied = await session.scalar(
            select(BookingAllocation.id)
            .where(
                BookingAllocation.resource_id == resource_id,
                BookingAllocation.is_active.is_(True),
                BookingAllocation.starts_at < ends_at,
                BookingAllocation.ends_at > starts_at,
            )
            .limit(1)
        )
        if occupied is not None:
            raise BookingUnavailableError("Это время уже занято. Выберите другие даты.")

        normalized_phone = normalize_phone(client_phone)
        client = await session.scalar(
            select(Client).where(Client.phone_normalized == normalized_phone)
        )
        if client is None:
            client = Client(
                name=client_name.strip(),
                phone=client_phone.strip(),
                phone_normalized=normalized_phone,
            )
            session.add(client)
            await session.flush()

        hold_expires_at = current_time + timedelta(minutes=60)
        public_code = uuid4().hex[:12].upper()
        booking = Booking(
            public_code=public_code,
            resource_id=resource_id,
            client_id=client.id,
            status="pending",
            source="public_web",
            rental_type=rental_type,
            starts_at=starts_at,
            ends_at=ends_at,
            adults=adults,
            children=children,
            amount_subtotal=amount_total,
            amount_discount=Decimal("0"),
            amount_surcharge=Decimal("0"),
            amount_total=amount_total,
            deposit_amount=Decimal("5000.00"),
            hold_expires_at=hold_expires_at,
        )
        session.add(booking)
        await session.flush()
        session.add(
            BookingAllocation(
                booking_id=booking.id,
                resource_id=resource_id,
                allocation_type="primary",
                starts_at=starts_at,
                ends_at=ends_at,
                is_active=True,
            )
        )
        await session.flush()

        return BookingHold(
            booking_id=booking.id,
            public_code=public_code,
            hold_expires_at=hold_expires_at,
            amount_total=amount_total,
        )
