package main

# Policy: Container validation
# Enforce image tagging and prevent privileged containers.

banned_tags := {"latest", "dev", "test"}

deny[msg] {
  input.kind == "Deployment"
  container := input.spec.template.spec.containers[_]
  container.securityContext.privileged == true
  msg := sprintf("Container '%s' must not run in privileged mode", [container.name])
}

deny[msg] {
  input.kind == "Deployment"
  container := input.spec.template.spec.containers[_]
  not contains(container.image, ":")
  msg := sprintf("Container '%s' image '%s' must include an explicit version tag", [container.name, container.image])
}

deny[msg] {
  input.kind == "Deployment"
  container := input.spec.template.spec.containers[_]
  parts := split(container.image, ":")
  tag := parts[count(parts) - 1]
  banned_tags[tag]
  msg := sprintf("Container '%s' uses banned image tag '%s'", [container.name, tag])
}
