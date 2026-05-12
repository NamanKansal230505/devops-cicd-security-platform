# OPA Validation Report
_Generated: Tue May 12 06:42:51 UTC 2026_

## deployments/app-deployment.yaml
- Result: **PASS** (0 violations)

## deployments/insecure-example.yaml
- Result: **FAIL** (6 violations)
```
- Container 'bad' must define resource limits
- Container 'bad' must not allow privilege escalation
- Container 'bad' must not run as root (UID 0)
- Container 'bad' must not run in privileged mode
- Container 'bad' uses banned image tag 'latest'
- Deployment 'bad-app' must not use the 'default' namespace
```

