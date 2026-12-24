import asyncio
import os
from datetime import UTC, datetime, timedelta
from uuid import uuid4

import asyncpg
import pytest


@pytest.mark.skipif(
    not os.getenv("TEST_DATABASE_URL"),
    reason="TEST_DATABASE_URL is required for PostgreSQL integration tests",
)
def test_postgres_prevents_overlapping_active_bookings() -> None:
    asyncio.run(_assert_booking_constraints())


async def _assert_booking_constraints() -> None:
    connection = await asyncpg.connect(os.environ["TEST_DATABASE_URL"])
    suffix = uuid4().hex[:8]
    resource_ids: list[int] = []
    client_id: int | None = None

    try:
        async with connection.transaction():
            for name in (f"Integration resource A {suffix}", f"Integration resource B {suffix}"):
                resource_id = await connection.fetchval(
                    """
                    INSERT INTO resources (name, kind, is_active, settings)
                    VALUES ($1, 'test', TRUE, '{}'::json)
                    RETURNING id
                    """,
                    name,
                )
                resource_ids.append(resource_id)

            client_id = await connection.fetchval(
                """
                INSERT INTO clients (name, phone, phone_normalized)
                VALUES ($1, '+70000000000', $2)
                RETURNING id
                """,
                f"Integration client {suffix}",
                f"+70000000000-{suffix}",
            )

            starts_at = datetime.now(UTC) + timedelta(days=30)
            ends_at = starts_at + timedelta(hours=2)

            async def insert_booking(
                resource_id: int,
                start: datetime,
                end: datetime,
                public_code: str,
            ) -> int:
                return await connection.fetchval(
                    """
                    INSERT INTO bookings (
                        public_code, resource_id, client_id, status, source,
                        rental_type, starts_at, ends_at, adults, children,
                        amount_subtotal, amount_discount, amount_surcharge,
                        amount_total, deposit_amount
                    )
                    VALUES (
                        $1, $2, $3, 'confirmed', 'integration_test',
                        'test', $4, $5, 1, 0, 100, 0, 0, 100, 0
                    )
                    RETURNING id
                    """,
                    public_code,
                    resource_id,
                    client_id,
                    start,
                    end,
                )

            first_booking_id = await insert_booking(
                resource_ids[0], starts_at, ends_at, f"first-{suffix}"
            )

            with pytest.raises(asyncpg.ExclusionViolationError):
                async with connection.transaction():
                    await insert_booking(
                        resource_ids[0],
                        starts_at + timedelta(minutes=30),
                        ends_at + timedelta(minutes=30),
                        f"overlap-{suffix}",
                    )

            # Adjacent intervals are valid because booking ranges are [start, end).
            await insert_booking(
                resource_ids[0],
                ends_at,
                ends_at + timedelta(hours=1),
                f"adjacent-{suffix}",
            )

            other_booking_id = await insert_booking(
                resource_ids[1],
                starts_at,
                ends_at,
                f"other-resource-{suffix}",
            )

            async def insert_allocation(
                booking_id: int,
                resource_id: int,
                start: datetime,
                end: datetime,
            ) -> None:
                await connection.execute(
                    """
                    INSERT INTO booking_allocations (
                        booking_id, resource_id, allocation_type, starts_at, ends_at, is_active
                    )
                    VALUES ($1, $2, 'primary', $3, $4, TRUE)
                    """,
                    booking_id,
                    resource_id,
                    start,
                    end,
                )

            await insert_allocation(first_booking_id, resource_ids[0], starts_at, ends_at)

            # A different booking cannot allocate an already occupied resource interval.
            with pytest.raises(asyncpg.ExclusionViolationError):
                async with connection.transaction():
                    await insert_allocation(
                        other_booking_id,
                        resource_ids[0],
                        starts_at + timedelta(minutes=15),
                        ends_at + timedelta(minutes=15),
                    )

            # Adjacent resource allocations remain valid.
            await insert_allocation(
                other_booking_id,
                resource_ids[0],
                ends_at,
                ends_at + timedelta(hours=1),
            )
    finally:
        if client_id is not None:
            async with connection.transaction():
                await connection.execute("DELETE FROM bookings WHERE client_id = $1", client_id)
                await connection.execute("DELETE FROM clients WHERE id = $1", client_id)
                await connection.execute(
                    "DELETE FROM resources WHERE id = ANY($1::int[])", resource_ids
                )
        await connection.close()
