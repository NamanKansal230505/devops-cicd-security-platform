# Problem 1 — DevOps CI/CD Security & Version Control Management System (Make Up Exam)
**Submitted by:** Naman Kansal
**GitHub:** [NamanKansal230505](https://github.com/NamanKansal230505)
**Repository:** https://github.com/NamanKansal230505/devops-cicd-security-platform
**Date:** 2026-05-12

---

## Deliverable 1 — GitHub Repository
- **URL:** https://github.com/NamanKansal230505/devops-cicd-security-platform
- **Visibility:** Public
- **Branches:** `main`, `development`, `staging`, `production`
- **Sole contributor:** `NamanKansal230505` (17 commits, single author `Naman Kansal <kansalnaman23@gmail.com>`)

```
$ gh api repos/NamanKansal230505/devops-cicd-security-platform/contributors
[{"login":"NamanKansal230505","contributions":17}]

$ gh api repos/NamanKansal230505/devops-cicd-security-platform/branches --jq ".[].name"
development
main
production
staging
```

---

## Deliverable 2 — Linux Configuration Structure

**Script:** [`scripts/01_linux_admin.sh`](scripts/01_linux_admin.sh) — executed in WSL Ubuntu 22.04
**Log:** [`reports/linux-admin.log`](reports/linux-admin.log)

### Users created
```
$ getent passwd developer tester devopsadmin
developer:x:1009:1009::/home/developer:/bin/bash
tester:x:1010:1009::/home/tester:/bin/bash
devopsadmin:x:1011:1011::/home/devopsadmin:/bin/bash
```

### Groups + memberships
```
$ getent group developers operations
developers:x:1009:developer,tester
operations:x:1011:devopsadmin
```

### Permissions
- `configs/`, `deployments/` → group `developers`, mode `770` (read/write)
- `policies/`, `reports/` → owner `devopsadmin:operations`, mode `750`
- `devopsadmin` → passwordless sudo (full admin) via `/etc/sudoers.d/devopsadmin`

### Project structure
```
company-devops-platform/
├── .github/workflows/
│   ├── ci-development.yml
│   └── cd-production.yml
├── artifacts/
├── backup-configs/                # timestamped copies (Task 8-9)
│   ├── deployment.20260512-120802.yaml
│   ├── pipeline.20260512-120802.yaml
│   └── security.20260512-120802.conf
├── configs/
│   ├── deployment.yaml
│   ├── pipeline.yaml
│   └── security.conf
├── deployments/
│   └── app-deployment.yaml
├── examples/
│   └── insecure-deployment.yaml   # demo input that fails OPA gate
├── policies/
│   ├── container/container.rego
│   ├── deployment/deployment.rego
│   └── security/security.rego
├── reports/
│   ├── deployment-log.md
│   ├── linux-admin.log
│   ├── opa-validation-report.md
│   └── sonarqube/README.md
├── scripts/
│   ├── 01_linux_admin.sh
│   ├── 02_git_workflow_demo.sh
│   └── 03_run_opa_validation.sh
├── src/
│   ├── app.py
│   └── test_app.py
├── docker-compose.sonarqube.yml
├── sonar-project.properties
├── README.md
└── SUBMISSION.md
```

### Background process demo (Task 11)
```
Started background sleep PID=125
UID  PID  PPID  C STIME TTY      TIME CMD
root 125    14  0 12:08 pts/1 00:00:00 sleep 120
Killed PID=125; status: Process 125 is gone (as expected).
```

### Process parent/child tree (Task 12)
```
$ ps -ef --forest
root  1  0 /init
root  8  1 /init
root  9  8  \_ /init
kansa 10 9     \_ bash -c ... 01_linux_admin.sh
root  11 10        \_ sudo bash 01_linux_admin.sh
root  13 11            \_ sudo bash 01_linux_admin.sh
root  14 13                \_ bash 01_linux_admin.sh
```

### Compressed archive (Task 13)
```
$ ls -lh ../company-devops-platform-20260512-120802.tar.gz
-rwxrwxrwx 1 kansa kansa 11K May 12 12:08 ../company-devops-platform-20260512-120802.tar.gz
```

---

## Deliverable 3 — Git & GitHub Workflow

### Commit history (graph)
```
*   973eab3 (HEAD -> main, origin/*) chore(opa): move insecure demo out of deployments
*   7bbdcce chore(sonar): wire SonarCloud org + project key
*   9ba3363 fix(opa): migrate policies to Rego v1 syntax
*   e9f70c0 demo: cleanup recovered file
*   0009fe9 demo: file to delete and recover     <-- file recovery
*   0a05410 feat: rebase demo A                  <-- rebase
*   bfa2036 chore: main moves forward
*   49d956b Revert "hotfix: add hotfix marker"   <-- revert
*   8bad78c hotfix: add hotfix marker            <-- cherry-pick
*   c94af28 docs: restore README encoding after merge
*   aeacaa8 chore: resolve merge conflict on README author line   <-- merge conflict resolved
|\
| * 4672dd8 feat: feature-branch edit on README author line
* | 2c02ad5 feat: main-branch edit on README author line
|/
* 1f9fca8 docs: README with branching strategy, badges, quickstart
* 961d20d feat(opa): deployment, security, container Rego policies
* 990c9e6 feat(sonar): SonarQube scanner config + docker-compose
* efdc8a3 feat(cicd): GitHub Actions pipelines for development and production
* b3689fd feat(git): branching strategy demo + recovery script
* f986f0f feat(linux): project structure, users, groups, permissions, backups
```

| Required area              | Commit                                             |
|----------------------------|----------------------------------------------------|
| Linux setup                | `f986f0f`                                          |
| Git workflow               | `b3689fd`                                          |
| CI/CD configuration        | `efdc8a3`                                          |
| SonarQube integration      | `990c9e6` + `7bbdcce`                              |
| OPA policies               | `961d20d` + `9ba3363` + `973eab3`                  |
| Merge conflict + resolve   | `2c02ad5` ↔ `4672dd8` → resolved in `aeacaa8`      |
| Cherry-pick                | `8bad78c`                                          |
| Revert                     | `49d956b`                                          |
| Rebase                     | `0a05410`                                          |
| File deletion + recovery   | `0009fe9` → `e9f70c0`                              |
| Stash                      | Demonstrated live (see `scripts/02_git_workflow_demo.sh`) |

### Branching strategy (also in [README.md](README.md))
| Branch        | Purpose                              | Trigger                              |
|---------------|--------------------------------------|--------------------------------------|
| `development` | Daily integration, feature work      | `ci-development.yml` on push         |
| `staging`     | Pre-production validation, QA        | Manual promotion from `development`  |
| `production`  | Live release branch                  | `cd-production.yml` on push          |

---

## Deliverable 4 — CI/CD Pipeline Configuration

**Tool:** GitHub Actions
**Files:**
- [`.github/workflows/ci-development.yml`](.github/workflows/ci-development.yml) — triggers on push/PR to `development`
- [`.github/workflows/cd-production.yml`](.github/workflows/cd-production.yml) — triggers on push to `production`

### Stages (CI)
1. Source Checkout (`actions/checkout@v4`)
2. Build (`pip install`)
3. Test (`pytest --cov`)
4. Security Validation (SonarQube scan + OPA policy check)
5. Deployment (artifact packaged + uploaded)

### Production deployment workflow
- Validates secrets exist before deploying
- Runs OPA gate (must pass)
- Has explicit `Rollback on failure` step (`kubectl rollout undo` placeholder)
- Uploads deployment report to artifact store

### Secrets configured
```
$ gh secret list --repo NamanKansal230505/devops-cicd-security-platform
PROD_DEPLOY_TOKEN  2026-05-12T07:00:00Z
SONAR_HOST_URL     2026-05-12T06:59:59Z
SONAR_TOKEN        2026-05-12T06:59:58Z
```

### Latest run status (both green)
```
completed  success  CD - Production    production   25718907177  19s  2026-05-12T07:01:49Z
completed  success  CI - Development   development  25718906993  30s  2026-05-12T07:01:49Z
```

### Status badges (live in README)
[![CI - Development](https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/workflows/ci-development.yml/badge.svg?branch=development)](https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/workflows/ci-development.yml)
[![CD - Production](https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/workflows/cd-production.yml/badge.svg?branch=production)](https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/workflows/cd-production.yml)

### Artifacts
- Stored in `artifacts/` and uploaded via `actions/upload-artifact@v4` (14-day retention)
- Production artifact name pattern: `prod-deployment-<sha>`

### Rollback mechanism
```yaml
- name: Rollback on failure
  if: failure() && steps.deploy.conclusion == 'failure'
  run: |
    echo "Deployment failed — rolling back to previous release"
    # kubectl rollout undo deployment/company-devops-app -n production
```

---

## Deliverable 5 — SonarQube Reports

**Service used:** SonarCloud (free tier, public repo)
**Project URL:** https://sonarcloud.io/project/overview?id=NamanKansal230505_devops-cicd-security-platform

### Configuration ([`sonar-project.properties`](sonar-project.properties))
```properties
sonar.projectKey=NamanKansal230505_devops-cicd-security-platform
sonar.organization=namankansal230505
sonar.host.url=https://sonarcloud.io
sonar.sources=src,configs,scripts,deployments
sonar.tests=src
sonar.python.coverage.reportPaths=coverage.xml
sonar.qualitygate.wait=true
```

### Scanned content
- Application source code (`src/*.py`)
- YAML files (`configs/`, `deployments/`)
- Shell scripts (`scripts/*.sh`)

### Quality gate
- `sonar.qualitygate.wait=true` — pipeline fails if gate fails
- Local SonarQube fallback available via `docker-compose.sonarqube.yml`

### Reports captured
- Bugs, Vulnerabilities, Code smells, Duplications, Coverage, Quality gate status — visible on SonarCloud dashboard
- See [`reports/sonarqube/README.md`](reports/sonarqube/README.md) for sample metrics

---

## Deliverable 6 — OPA Policies

**Engine:** Open Policy Agent (Rego v1)
**Location:** [`policies/`](policies/)

| File                                          | Enforces                                                              |
|-----------------------------------------------|-----------------------------------------------------------------------|
| `policies/deployment/deployment.rego`         | replicas defined, namespace not `default`, resource limits required   |
| `policies/security/security.rego`             | no root user (UID 0), no privilege escalation, runAsNonRoot           |
| `policies/container/container.rego`           | no privileged containers, image must be tagged, no `:latest`/`:dev`/`:test` |

### Validation script
[`scripts/03_run_opa_validation.sh`](scripts/03_run_opa_validation.sh) — validates every file in `deployments/` against every policy and writes [`reports/opa-validation-report.md`](reports/opa-validation-report.md).

---

## Deliverable 7 — Validation Report ([`reports/opa-validation-report.md`](reports/opa-validation-report.md))

```markdown
# OPA Validation Report
_Generated: Tue May 12 06:42:51 UTC 2026_

## deployments/app-deployment.yaml
- Result: **PASS** (0 violations)

## examples/insecure-deployment.yaml   (demo input)
- Result: **FAIL** (6 violations)
  - Container 'bad' must define resource limits
  - Container 'bad' must not allow privilege escalation
  - Container 'bad' must not run as root (UID 0)
  - Container 'bad' must not run in privileged mode
  - Container 'bad' uses banned image tag 'latest'
  - Deployment 'bad-app' must not use the 'default' namespace
```

The `OPA gate (must pass)` step in `cd-production.yml` exits non-zero on any violation, blocking the production deployment.

---

## Deliverable 8 — Deployment Logs

- File: [`reports/deployment-log.md`](reports/deployment-log.md) — log template the workflow appends to
- Live logs: each run on https://github.com/NamanKansal230505/devops-cicd-security-platform/actions
- Latest production run: https://github.com/NamanKansal230505/devops-cicd-security-platform/actions/runs/25718907177

---

## Deliverable 9 — README Documentation

[`README.md`](README.md) covers:
- Project description
- Repository layout
- Branching strategy table
- Quick-start instructions
- CI/CD pipeline overview
- SonarQube + OPA usage
- Live status badges (both passing)

---

## Verification commands (for the grader)

```bash
# Clone
git clone https://github.com/NamanKansal230505/devops-cicd-security-platform.git
cd devops-cicd-security-platform

# View commit history
git log --oneline --graph --decorate --all

# View branches
git branch -a

# Run OPA validation locally
bash scripts/03_run_opa_validation.sh
cat reports/opa-validation-report.md

# Run Linux admin (WSL/Linux only — requires sudo)
sudo bash scripts/01_linux_admin.sh
```
