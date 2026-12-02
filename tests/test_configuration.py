import importlib
import sys

import pytest


def _reload_config(monkeypatch, **env):
    for k in ("DB_USERNAME", "DB_PASSWORD", "DB_HOST", "DB_PORT", "DB_NAME"):
        monkeypatch.delenv(k, raising=False)
    for k, v in env.items():
        monkeypatch.setenv(k, v)
    sys.modules.pop("config", None)
    return importlib.import_module("config")


def test_password_with_special_characters_is_escaped(monkeypatch):
    cfg = _reload_config(monkeypatch, DB_USERNAME="u", DB_PASSWORD="p@ss:/#word", DB_HOST="h", DB_PORT="5432", DB_NAME="d")
    url = cfg.app.config["SQLALCHEMY_DATABASE_URI"]
    assert url.password == "p@ss:/#word"
    assert url.host == "h" and url.port == 5432 and url.database == "d"
    assert "p@ss:/#word" not in url.render_as_string(hide_password=False).split("@", 1)[0].replace("p%40ss%3A%2F%23word", "")


def test_defaults(monkeypatch):
    cfg = _reload_config(monkeypatch, DB_USERNAME="u", DB_PASSWORD="x")
    url = cfg.app.config["SQLALCHEMY_DATABASE_URI"]
    assert (url.host, url.port, url.database) == ("127.0.0.1", 5432, "postgres")


def test_missing_username_fails_fast(monkeypatch):
    with pytest.raises(KeyError):
        _reload_config(monkeypatch, DB_PASSWORD="x")
