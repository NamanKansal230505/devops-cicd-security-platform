# Company DevOps Platform

[![CI - Development](https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/workflows/ci-development.yml/badge.svg?branch=development)](https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/workflows/ci-development.yml)
[![CD - Production](https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/workflows/cd-production.yml/badge.svg?branch=production)](https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/workflows/cd-production.yml)

End-to-end DevOps reference implementation covering Linux administration,
Git/GitHub workflow, GitHub Actions CI/CD, SonarQube static analysis and
Open Policy Agent policy enforcement.

## Repository layout
```
company-devops-platform/
â”œâ”€â”€ .github/workflows/      # GitHub Actions pipelines (CI dev, CD prod)
â”œâ”€â”€ artifacts/              # Build/deployment artifacts (gitignored)
â”œâ”€â”€ configs/                # deployment.yaml, pipeline.yaml, security.conf
â”œâ”€â”€ deployments/            # Kubernetes-style manifests (input to OPA)
â”œâ”€â”€ policies/               # OPA Rego policies
â”‚   â”œâ”€â”€ deployment/
â”‚   â”œâ”€â”€ security/
â”‚   â””â”€â”€ container/
â”œâ”€â”€ reports/                # OPA + SonarQube reports
â”œâ”€â”€ scripts/                # Linux admin + Git/OPA helper scripts
â”œâ”€â”€ src/                    # Sample Python application + tests
â”œâ”€â”€ docker-compose.sonarqube.yml
â”œâ”€â”€ sonar-project.properties
â””â”€â”€ README.md
```

## Branching strategy
| Branch       | Purpose                                          | Trigger                        |
|--------------|--------------------------------------------------|--------------------------------|
| `development`| Daily development, feature integration           | `ci-development.yml` on push   |
| `staging`    | Pre-production validation, QA sign-off           | Manual promotion from `development` |
| `production` | Live release branch                              | `cd-production.yml` on push    |

Flow: feature â†’ `development` â†’ `staging` â†’ `production`. Merges into
`production` require a green pipeline on `staging` and a passing OPA gate.

## Quick start
```bash
# 1. Linux admin bootstrap (WSL / Linux)
sudo bash scripts/01_linux_admin.sh

# 2. Local SonarQube (optional)
docker compose -f docker-compose.sonarqube.yml up -d

# 3. OPA validation
bash scripts/03_run_opa_validation.sh
```

## CI/CD pipeline
- **Trigger:** push or PR to `development`, push to `production`.
- **Stages:** Source Checkout â†’ Build â†’ Test â†’ Security Validation
  (SonarQube + OPA) â†’ Deployment.
- **Artifacts:** uploaded to `artifacts/` and to the GitHub Actions artifact
  store (retained 14 days).
- **Rollback:** `cd-production.yml` runs `kubectl rollout undo` on failure.
- **Secrets:** `SONAR_TOKEN`, `SONAR_HOST_URL`, `PROD_DEPLOY_TOKEN` configured
  via GitHub Environments (`production` environment).

## SonarQube
`sonar-project.properties` defines sources (`src,configs,scripts,deployments`),
quality gate wait, and coverage report path. Reports go to
`reports/sonarqube/` and to the SonarQube server.

## Open Policy Agent
- `policies/deployment/` â€” replicas, namespace, resource limits.
- `policies/security/` â€” no root user, no privilege escalation.
- `policies/container/` â€” no `:latest`, no privileged mode, explicit tags.

Validate locally:
```bash
bash scripts/03_run_opa_validation.sh
cat reports/opa-validation-report.md
```

## Author
**Naman Kansal** — DevOps coursework, MSE 2 (merged main + feature edits).

