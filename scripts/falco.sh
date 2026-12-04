#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
docker run --rm -it --name falco-lab --privileged \
  -v /sys/kernel/tracing:/sys/kernel/tracing:ro \
  -v /var/run/docker.sock:/host/var/run/docker.sock \
  -v /proc:/host/proc:ro -v /etc:/host/etc:ro \
  -v "$PWD/rules/springboot-runtime.yaml:/etc/falco/rules.d/springboot-runtime.yaml:ro" \
  falcosecurity/falco:0.45.2
