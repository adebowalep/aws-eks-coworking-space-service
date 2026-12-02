import re
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
spec = yaml.safe_load((ROOT / "buildspec.yaml").read_text())
cmds = {p: "\n".join(spec["phases"][p]["commands"]) for p in spec["phases"]}


def test_phases_and_ecr_login():
    assert spec["version"] == 0.2
    assert "aws ecr get-login-password" in cmds["pre_build"]
    assert "docker build" in cmds["build"] and "docker push" in cmds["post_build"]


def test_semver_tag_uses_build_number():
    assert "CODEBUILD_BUILD_NUMBER" in cmds["pre_build"]
    assert re.fullmatch(r"\d+\.\d+", (ROOT / "VERSION").read_text().strip())
    assert "latest" not in "\n".join(cmds.values())


def test_no_hardcoded_account_or_secret():
    text = (ROOT / "buildspec.yaml").read_text()
    assert not re.search(r"\b\d{12}\b", text)
    assert "AKIA" not in text and "ASIA" not in text


def test_dockerfile_basics():
    df = (ROOT / "analytics/Dockerfile").read_text()
    assert re.search(r"^FROM python:3\.12-slim", df, re.M)
    assert "EXPOSE 5153" in df and "USER " in df and "--workers\", \"1\"" in df
