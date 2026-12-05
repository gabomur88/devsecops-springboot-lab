#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

docker run \
  --name falco-runtime \
  --privileged \
  --pid=host \
  -v /sys/kernel/tracing:/sys/kernel/tracing:ro \
  -v /var/run/docker.sock:/host/var/run/docker.sock:ro \
  -v /proc:/host/proc:ro \
  -v /etc:/host/etc:ro \
  -v "${ROOT_DIR}/rules:/rules:ro" \
  falcosecurity/falco:0.45.2 \
  falco \
  -o engine.kind=modern_ebpf \
  -o stdout_output.enabled=true \
  -o priority=notice \
  -r /rules/springboot-runtime.yaml
