import logging
import os

from flask import Flask
from flask_sqlalchemy import SQLAlchemy
from sqlalchemy.engine import URL

db_username = os.environ["DB_USERNAME"]
db_password = os.environ["DB_PASSWORD"]
db_host = os.environ.get("DB_HOST", "127.0.0.1")
db_port = int(os.environ.get("DB_PORT", "5432"))
db_name = os.environ.get("DB_NAME", "postgres")

app = Flask(__name__)
# URL.create() escapes special characters in the password (e.g. @ : / #),
# which a hand-built f-string connection URL would not.
app.config["SQLALCHEMY_DATABASE_URI"] = URL.create(
    "postgresql",
    username=db_username,
    password=db_password,
    host=db_host,
    port=db_port,
    database=db_name,
)
# Drop stale pooled connections instead of failing a request after a DB restart.
app.config["SQLALCHEMY_ENGINE_OPTIONS"] = {"pool_pre_ping": True}

db = SQLAlchemy(app)

app.logger.setLevel(logging.DEBUG)
