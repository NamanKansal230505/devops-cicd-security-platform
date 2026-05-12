package main

# Policy: Security validation
# Restrict root user execution and require non-root containers.

deny[msg] {
  input.kind == "Deployment"
  container := input.spec.template.spec.containers[_]
  container.securityContext.runAsUser == 0
  msg := sprintf("Container '%s' must not run as root (UID 0)", [container.name])
}

deny[msg] {
  input.kind == "Deployment"
  pod := input.spec.template.spec
  not pod.containers[_].securityContext.runAsNonRoot
  container := pod.containers[_]
  not container.securityContext.runAsUser
  msg := sprintf("Container '%s' must set runAsNonRoot=true or runAsUser>0", [container.name])
}

deny[msg] {
  input.kind == "Deployment"
  container := input.spec.template.spec.containers[_]
  container.securityContext.allowPrivilegeEscalation == true
  msg := sprintf("Container '%s' must not allow privilege escalation", [container.name])
}
