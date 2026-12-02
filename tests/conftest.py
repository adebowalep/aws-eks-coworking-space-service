import os
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analytics"))

REQUIRED_DB_ENV = ("DB_USERNAME", "DB_PASSWORD")


@pytest.fixture(scope="session")
def live_app():
    """The real Flask app from analytics/app.py against a real PostgreSQL.

    Skips (never fakes a pass) when DB_* variables are not set or the DB is unreachable.
    """
    if not all(os.environ.get(k) for k in REQUIRED_DB_ENV):
        pytest.skip("DB_USERNAME/DB_PASSWORD not set; start PostgreSQL and source your env")
    import app as analytics_app  # noqa: imports config, connects lazily
    from sqlalchemy import text

    try:
        with analytics_app.app.app_context():
            analytics_app.db.session.execute(text("SELECT 1"))
    except Exception as exc:  # pragma: no cover
        pytest.skip(f"database unreachable: {type(exc).__name__}")
    analytics_app.scheduler.shutdown(wait=False)
    return analytics_app
