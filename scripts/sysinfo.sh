#!/bin/sh
set -eu

echo "===== SYSTEM INFORMATION ====="

echo "Current User: $(whoami)"
echo "Effective UID: $(id -u)"
echo "Hostname: $(hostname)"
echo "Kernel: $(uname -r)"
echo "Date: $(date -Iseconds)"

echo
echo "===== DISK USAGE ====="
df -h /

echo
echo "===== MEMORY USAGE ====="
free -h

echo
echo "===== DOCKER STATUS ====="

if docker info >/dev/null 2>&1; then
    echo "Docker daemon: Running"
else
    echo "Docker daemon: Not running"
fi
