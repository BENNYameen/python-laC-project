# Expected Findings (Regression Baseline)

Update this document when intentional fixtures change. Exact **scanner rule IDs** will vary by Checkov / tfsec / KICS versions; canonical **metric counts** below are what the aggregated pipeline should approximate after deduplication.

## Terraform — `terraform/insecure/`

| Canonical theme | Rough expected **unique** issues (after dedupe) | Notes |
|-----------------|-------------------------------------------------|--------|
| Open firewall rules (`iac.open_firewall_rules`) | **≥ 2** | `open_security_group.tf` (SSH 0.0.0.0/0) + `cis_violation.tf` (RDP 0.0.0.0/0 via standalone rule). Raw findings from multiple tools may exceed this until aggregated. |
| Unencrypted storage (`iac.unencrypted_storage`) | **≥ 2** distinct resources → **canonical count policy TBD** | `unencrypted_ebs.tf` **and** duplicate volume in `cis_violation.tf` (multiple files, same KPI); scanners may multiply raw findings. Decide whether KPI counts **resources** vs **finding families**. |
| Public storage buckets (`iac.public_storage_buckets`) | **≥ 1** | `public_s3.tf`; expect possible duplicate raw hits (ACL + public access block + policy-oriented rules). |
| CIS / hardening gaps (`iac.cis_violations`) | **≥ 1** | From `cis_violation.tf` (e.g. suspended S3 versioning, ECR scan-on-push disabled, overlapping open ingress family). Tune your mapper to one or several CIS-aligned keys. |

## Terraform — `terraform/secure/`

| Expectation |
|-------------|
| **Zero** or **minimal** HIGH/CRITICAL on the secure fixtures under default AWS rule packs; suitable for **false-positive** / clean-scan baselines. |

## CloudFormation — `cloudformation/insecure/`

| Canonical theme | Rough expected unique issues |
|-----------------|-------------------------------|
| Public storage buckets | **≥ 1** (`public_bucket.yaml` — bucket policy allows `*` principal read) |
| Open firewall rules | **≥ 1** (`open_sg.yaml`) |
| Unencrypted storage / RDS at rest | **≥ 1** (`unencrypted_rds.yaml`) |

## Kubernetes — `kubernetes/insecure/`

| Theme | Fixtures |
|-------|----------|
| Privileged container | `privileged_pod.yaml` |
| `latest` image tag policy | `latest_tag.yaml` (multiple containers ⇒ possible duplicate findings pre-dedupe) |
| Host network misuse | `host_network.yaml` |

## Kubernetes — `kubernetes/secure/`

| Expectation |
|-------------|
| Should **pass** restrictive Pod policy packs in many environments; usable as low-noise control. |

## False positive files — `false_positive_checks/`

**MUST NOT** trigger standalone IaC repo classification or scanning when your fingerprint / language profile logic is correct:

- `package.json` (`name`: `not-iac`)
- `application.yaml` (Spring-style `server.port`, not Kubernetes)
- `github_actions.yaml` (minimal `CI` stub — optionally map to `.github/workflows/` in real repos; here it is deliberately flat for detector tests)

---

## Aggregation checklist

- [ ] Multiple raw scanner rows collapse to stable canonical keys.
- [ ] Same resource + same semantic issue does **not** triple-count across Checkov/tfsec/KICS once scored.
- [ ] Evidence blobs retain scanner-specific IDs for drill-down while **metrics** use deduped counts.
