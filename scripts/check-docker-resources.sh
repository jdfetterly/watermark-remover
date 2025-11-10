#!/bin/bash

# Check Docker Desktop resource allocation

echo "🐳 Docker Desktop Resource Check"
echo "================================"
echo ""

# Check Docker info
echo "Docker System Info:"
docker system info 2>/dev/null | grep -E "(Total Memory|CPUs|Operating System)" || echo "Could not retrieve Docker info"
echo ""

# Check current memory usage
echo "Current Docker Memory Usage:"
docker stats --no-stream --format "table {{.Container}}\t{{.MemUsage}}\t{{.MemPerc}}" 2>/dev/null | head -5
echo ""

# Check available disk space
echo "Docker Disk Usage:"
docker system df
echo ""

echo "⚠️  IMPORTANT: Check Docker Desktop Settings"
echo ""
echo "Please verify Docker Desktop has enough resources allocated:"
echo "1. Open Docker Desktop"
echo "2. Go to Settings → Resources"
echo "3. Ensure Memory is set to at least 20GB (you have 48GB total)"
echo "4. Ensure CPUs are set to at least 8"
echo "5. Click 'Apply & Restart' if you made changes"
echo ""
echo "For processing longer videos, Docker Desktop should have:"
echo "  - Memory: 20-24GB (out of your 48GB)"
echo "  - CPUs: 8-10 cores"
echo "  - Disk: 100GB+ available"

