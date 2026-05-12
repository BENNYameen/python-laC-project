# whitebox-iac-python-test

Deliberately vulnerable **and** deliberately **safe** Infrastructure-as-Code (IaC) fixtures plus a minimal **Python** service for end-to-end validation of detection, planning, scanner execution, parser normalization, canonical aggregation, scoring, deduplication, and evidence persistence.

**Do not apply these templates to production accounts or clusters.** They exist only for static analysis and pipeline regression tests.

## Layout

| Path | Role |
|------|------|
| `app/` | FastAPI app (`main.py`, `config.py`, `requirements.txt`). |
| `terraform/insecure/` | Core KPI-style misconfigurations (open firewall, unencrypted EBS, public S3, CIS-style gaps). |
| `terraform/secure/` | Baseline “good” resources to exercise false-positive suppression and clean scans. |
| `cloudformation/insecure/` | CFN equivalents for fingerprinting and multi-format coverage. |
| `cloudformation/secure/` | Hardened baseline stack. |
| `kubernetes/insecure/` | Misconfigured Pods (privileged, `latest` tags, host network). |
| `kubernetes/secure/` | Restricted Pod baseline. |
| `false_positive_checks/` | Non-IaC YAML/JSON (`package.json`, app config, simplified CI YAML) — **must not** drive IaC scanning alone. |
| `tests/` | `pytest` for the Python app. |

## Python app

```bash
cd /path/to/whitebox-iac-python-test
python -m venv .venv && source .venv/bin/activate
pip install -r app/requirements.txt
pytest tests/
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

Docker:

```bash
docker build -t whitebox-iac-python-test .
docker run --rm -p 8000:8000 whitebox-iac-python-test
```

## Multi-scanner overlap

Several insecure resources are chosen so **Checkov**, **tfsec**, and **KICS** commonly report overlapping rule families on the **same semantic issue**. Your pipeline should:

1. Persist raw normalized evidence per scanner.
2. Canonicalize / aggregate to stable metric keys (e.g. `iac.open_firewall_rules`).
3. Deduplicate so KPI counts do not multiply by scanner cardinality.

See `expected_results.md` for a human-maintained regression baseline.

## Recommended validation phases

1. **Detection** — `language_profile` (or equivalent) includes IaC markers only for true IaC paths; excludes `false_positive_checks/` unless you explicitly widen scope.
2. **Planning** — `execution_plans` include planned runs for Checkov, tfsec, KICS (and any wrappers you use).
3. **Worker execution** — Tasks succeed; reports and artifacts are produced.
4. **Evidence** — `normalized_evidence` contains `iac.violation`-style records with canonical metrics.
5. **Scoring** — `run_metric_scores` aligns with aggregated keys (`iac.open_firewall_rules`, `iac.unencrypted_storage`, `iac.public_storage_buckets`, `iac.cis_violations`, etc.).

## CI

Pin scanner versions and re-run against this fixture on upgrades — rule IDs, severity mapping, and JSON schemas drift frequently.
