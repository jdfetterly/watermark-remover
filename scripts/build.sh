#!/bin/bash

# Build script for watermark remover Docker image

set -e  # Exit on error

echo "🔨 Building watermark-remover Docker image..."
echo "This may take 15-30 minutes on first build."
echo ""

cd "$(dirname "$0")/.."

# Build the image
docker build -t watermark-remover:latest .

echo ""
echo "✅ Build complete!"
echo "Image size:"
docker images watermark-remover:latest --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}"

