#!/bin/bash

# Monitor watermark removal processing progress

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "🔍 Monitoring watermark removal process..."
echo ""

# Check for running containers
RUNNING=$(docker ps --filter "ancestor=watermark-remover:latest" --format "{{.ID}}" | head -1)

if [ -z "$RUNNING" ]; then
    echo "No watermark-remover containers currently running."
    echo ""
    echo "Recent containers:"
    docker ps -a --filter "ancestor=watermark-remover:latest" --format "table {{.ID}}\t{{.Status}}\t{{.Command}}" | head -5
    exit 0
fi

echo "Container ID: $RUNNING"
echo ""

# Monitor resource usage
echo "Resource Usage:"
docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}" "$RUNNING"

echo ""
echo "To view logs in real-time, run:"
echo "  docker logs -f $RUNNING"
echo ""
echo "To check output directory:"
echo "  ls -lh $PROJECT_DIR/output/"

