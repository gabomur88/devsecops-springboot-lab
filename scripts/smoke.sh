#!/usr/bin/env bash
set -euo pipefail
for port in 7070 7071; do
  curl --retry 30 --retry-all-errors --retry-delay 2 --fail --silent --show-error "http://localhost:$port/actuator/health" | jq -e '.status == "UP"'
done
curl -fsS http://localhost:7070/api/productos
curl -fsS http://localhost:7071/api/pedidos
