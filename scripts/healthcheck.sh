#!/bin/sh
set -eu

URL="${1:-http://localhost:8080}"

echo "Checking application: $URL"

HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$URL" || true)

if [ "$HTTP_STATUS" = "200" ]; then
    echo "Health check PASSED: HTTP $HTTP_STATUS"
    exit 0
else
    echo "Health check FAILED: HTTP ${HTTP_STATUS:-000}"
    exit 1
fi
