# Company DevOps Platform

[![CI - Development](https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/workflows/ci-development.yml/badge.svg?branch=development)](https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/workflows/ci-development.yml)
[![CD - Production](https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/workflows/cd-production.yml/badge.svg?branch=production)](https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/workflows/cd-production.yml)

End-to-end DevOps reference implementation covering Linux administration,
Git/GitHub workflow, GitHub Actions CI/CD, SonarQube static analysis and
Open Policy Agent policy enforcement.

## Repository layout
```
company-devops-platform/
  .github/workflows/      # GitHub Actions pipelines (CI dev, CD prod)
  artifacts/              # Build/deployment artifacts (gitignored)
  configs/                # deployment.yaml, pipeline.yaml, security.conf
  deployments/            # Kubernetes-style manifests (input to OPA)
  policies/               # OPA Rego policies
    deployment/
    security/
    container/
  reports/                # OPA + SonarQube reports
  scripts/                # Linux admin + Git/OPA helper scripts
  src/                    # Sample Python application + tests
  docker-compose.sonarqube.yml
  sonar-project.properties
  README.md
```

## Branching strategy
| Branch        | Purpose                                          | Trigger                              |
|---------------|--------------------------------------------------|--------------------------------------|
| `development` | Daily development, feature integration           | `ci-development.yml` on push         |
| `staging`     | Pre-production validation, QA sign-off           | Manual promotion from `development`  |
| `production`  | Live release branch                              | `cd-production.yml` on push          |

Flow: feature -> `development` -> `staging` -> `production`. Merges into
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
- **Stages:** Source Checkout -> Build -> Test -> Security Validation
  (SonarQube + OPA) -> Deployment.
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
- `policies/deployment/` - replicas, namespace, resource limits.
- `policies/security/` - no root user, no privilege escalation.
- `policies/container/` - no `:latest`, no privileged mode, explicit tags.

Validate locally:
```bash
bash scripts/03_run_opa_validation.sh
cat reports/opa-validation-report.md
```

## Author
**Naman Kansal** - DevOps coursework, Make Up exam.
