#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

docker run --rm -it --name falco-lab \
  --cap-drop ALL \
  --cap-add SYS_ADMIN \
  --cap-add SYS_RESOURCE \
  --cap-add SYS_PTRACE \
  -v /proc:/host/proc:ro \
  -v /etc:/host/etc:ro \
  -v "$PWD/rules/springboot-runtime.yaml:/etc/falco/rules.d/springboot-runtime.yaml:ro" \
  falcosecurity/falco:0.45.2 \
  falco -o engine.kind=modern_ebpf
