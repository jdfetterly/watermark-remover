#!/bin/bash

# Clean up Docker resources

echo "🧹 Cleaning up Docker resources..."

# Stop any running containers
docker stop watermark-remover 2>/dev/null || true

# Remove old images
echo "Removing old watermark-remover images..."
docker images watermark-remover --format "{{.ID}}" | xargs -r docker rmi -f 2>/dev/null || true

# Clean up Docker system
echo "Cleaning Docker system..."
docker system prune -f

echo "✅ Cleanup complete!"

