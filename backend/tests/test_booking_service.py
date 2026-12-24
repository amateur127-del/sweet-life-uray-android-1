import pytest

from app.services.booking_service import BookingValidationError, normalize_phone


def test_normalize_phone_removes_formatting() -> None:
    assert normalize_phone(" +7 (912) 345-67-89 ") == "+79123456789"


@pytest.mark.parametrize("phone", ["", "123", "1234567890123456", "abc"])
def test_normalize_phone_rejects_invalid_length(phone: str) -> None:
    with pytest.raises(BookingValidationError):
        normalize_phone(phone)
