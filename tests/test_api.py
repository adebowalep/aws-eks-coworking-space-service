import re


def test_health_check(live_app):
    r = live_app.app.test_client().get("/health_check")
    assert r.status_code == 200 and r.get_data(as_text=True) == "ok"


def test_readiness_check_queries_database(live_app):
    r = live_app.app.test_client().get("/readiness_check")
    assert r.status_code == 200


def test_daily_usage_structure(live_app):
    r = live_app.app.test_client().get("/api/reports/daily_usage")
    assert r.status_code == 200
    data = r.get_json()
    assert data, "seeded data should produce at least one day"
    for day, visits in data.items():
        assert re.fullmatch(r"\d{4}-\d{2}-\d{2}", day)
        assert isinstance(visits, int) and visits > 0


def test_user_visits_structure(live_app):
    r = live_app.app.test_client().get("/api/reports/user_visits")
    assert r.status_code == 200
    data = r.get_json()
    assert len(data) > 100
    sample = next(iter(data.values()))
    assert set(sample) == {"visits", "joined_at"}


def test_seed_counts_and_foreign_keys(live_app):
    from sqlalchemy import text

    with live_app.app.app_context():
        s = live_app.db.session
        assert s.execute(text("SELECT COUNT(*) FROM users")).scalar() == 1000
        assert s.execute(text("SELECT COUNT(*) FROM tokens")).scalar() == 2500
        orphans = s.execute(text(
            "SELECT COUNT(*) FROM tokens t LEFT JOIN users u ON u.id=t.user_id WHERE u.id IS NULL"
        )).scalar()
        assert orphans == 0


def test_scheduled_job_registered(live_app):
    assert live_app.job.trigger.interval.total_seconds() == 30
