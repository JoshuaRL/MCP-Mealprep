#!/bin/sh
# Re-permission secret copies into writable tmpfs when secret files are mounted.
# If BASEROW_TOKEN/BASEROW_URL/MCP_AUTH_TOKEN env vars are provided, file secrets
# are optional (Cosmos/env-var method).
set -eu
mkdir -p /tmp/secrets
if [ -f /run/secrets/baserow.json ] && [ -f /run/secrets/mcp.json ]; then
  install -m 0600 /run/secrets/baserow.json /tmp/secrets/baserow.json
  install -m 0600 /run/secrets/mcp.json /tmp/secrets/mcp.json
  export BASEROW_FILE=/tmp/secrets/baserow.json
  export MCP_FILE=/tmp/secrets/mcp.json
elif [ -n "${BASEROW_TOKEN:-}" ] && [ -n "${BASEROW_URL:-}" ] && [ -n "${MCP_AUTH_TOKEN:-}${MCP_TOKEN:-}" ]; then
  : # env-var mode; server.mjs reads BASEROW_TOKEN/BASEROW_URL/MCP_AUTH_TOKEN
else
  # Fall back to original behavior for clear errors.
  install -m 0600 /run/secrets/baserow.json /tmp/secrets/baserow.json
  install -m 0600 /run/secrets/mcp.json /tmp/secrets/mcp.json
  export BASEROW_FILE=/tmp/secrets/baserow.json
  export MCP_FILE=/tmp/secrets/mcp.json
fi
exec node /app/wrapper/server.mjs
