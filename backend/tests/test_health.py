import pytest
from fastapi.testclient import TestClient

from app.db import get_db
from app.main import app

client = TestClient(app)


def test_liveness() -> None:
    response = client.get("/api/v1/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_readiness_checks_database_dependency(monkeypatch: pytest.MonkeyPatch) -> None:
    class FakeSession:
        async def execute(self, _statement: object) -> None:
            return None

    async def override_get_db():
        yield FakeSession()

    monkeypatch.setitem(app.dependency_overrides, get_db, override_get_db)
    try:
        response = client.get("/api/v1/health/ready")
    finally:
        app.dependency_overrides.pop(get_db, None)

    assert response.status_code == 200
    assert response.json() == {"status": "ready", "database": "ok"}
