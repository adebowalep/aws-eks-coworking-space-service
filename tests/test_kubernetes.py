import glob
from pathlib import Path

import pytest
import yaml

ROOT = Path(__file__).resolve().parent.parent
DIRS = ["deployment", "deployment-local"]


def load(path):
    return [d for d in yaml.safe_load_all(Path(path).read_text()) if d]


def by_kind(d, kind):
    return [doc for f in glob.glob(str(ROOT / d / "*.yaml")) for doc in load(f) if doc["kind"] == kind]


@pytest.mark.parametrize("d", DIRS)
def test_all_yaml_parses(d):
    files = glob.glob(str(ROOT / d / "*.yaml"))
    assert files
    for f in files:
        assert load(f)


@pytest.mark.parametrize("d", DIRS)
def test_no_unfilled_placeholders(d):
    for f in glob.glob(str(ROOT / d / "*.yaml")):
        text = Path(f).read_text()
        for marker in ("<NAME", "<ENTER", "<THE KEY", "<DOCKER", "<OUTPUT"):
            assert marker not in text, f"{f}: placeholder {marker}"


@pytest.mark.parametrize("d", DIRS)
def test_coworking_deployment_wiring(d):
    dep = next(x for x in by_kind(d, "Deployment") if x["metadata"]["name"] == "coworking")
    svc = next(x for x in by_kind(d, "Service") if x["metadata"]["name"] == "coworking")
    labels = dep["spec"]["template"]["metadata"]["labels"]
    assert dep["spec"]["selector"]["matchLabels"].items() <= labels.items()
    assert svc["spec"]["selector"].items() <= labels.items()
    c = dep["spec"]["template"]["spec"]["containers"][0]
    assert c["livenessProbe"]["httpGet"] == {"path": "/health_check", "port": 5153}
    assert c["readinessProbe"]["httpGet"] == {"path": "/readiness_check", "port": 5153}
    assert {"requests", "limits"} <= set(c["resources"]) and {"cpu", "memory"} <= set(c["resources"]["requests"])
    assert svc["spec"]["ports"][0]["port"] == 5153 and svc["spec"]["ports"][0]["targetPort"] == 5153
    assert not c["image"].endswith(":latest") and ":" in c["image"]


@pytest.mark.parametrize("d", DIRS)
def test_config_and_secret_references_exist(d):
    cms = {x["metadata"]["name"]: x for x in by_kind(d, "ConfigMap")}
    secrets = {x["metadata"]["name"]: x for x in by_kind(d, "Secret")}
    dep = next(x for x in by_kind(d, "Deployment") if x["metadata"]["name"] == "coworking")
    c = dep["spec"]["template"]["spec"]["containers"][0]
    cm = cms[c["envFrom"][0]["configMapRef"]["name"]]
    assert {"DB_HOST", "DB_PORT", "DB_USERNAME", "DB_NAME"} <= set(cm["data"])
    assert "DB_USER" not in cm["data"], "app reads DB_USERNAME"
    ref = next(e for e in c["env"] if e["name"] == "DB_PASSWORD")["valueFrom"]["secretKeyRef"]
    assert ref["name"] in secrets and ref["key"] in secrets[ref["name"]]["stringData"]
    assert secrets[ref["name"]]["stringData"][ref["key"]] in ("REPLACE_ME",), "no real password in git"


@pytest.mark.parametrize("d", DIRS)
def test_database_service_is_internal_and_matches_host(d):
    svc = next(x for x in by_kind(d, "Service") if x["metadata"]["name"] == "postgresql-service")
    assert svc["spec"]["type"] == "ClusterIP" and svc["spec"]["ports"][0]["port"] == 5432
    cm = by_kind(d, "ConfigMap")[0]
    assert cm["data"]["DB_HOST"] == svc["metadata"]["name"] and cm["data"]["DB_PORT"] == "5432"
    pg = next(x for x in by_kind(d, "Deployment") if x["metadata"]["name"] == "postgresql")
    assert svc["spec"]["selector"].items() <= pg["spec"]["template"]["metadata"]["labels"].items()
    claim = pg["spec"]["template"]["spec"]["volumes"][0]["persistentVolumeClaim"]["claimName"]
    assert claim == by_kind(d, "PersistentVolumeClaim")[0]["metadata"]["name"]


def test_service_types():
    assert next(x for x in by_kind("deployment", "Service") if x["metadata"]["name"] == "coworking")["spec"]["type"] == "LoadBalancer"
    assert next(x for x in by_kind("deployment-local", "Service") if x["metadata"]["name"] == "coworking")["spec"]["type"] == "NodePort"
