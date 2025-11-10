# Sweeta Watermark Remover - Detailed Implementation Tasks

## System Specifications
- **MacBook:** M4 Pro (Apple Silicon)
- **RAM:** 48GB
- **Docker Desktop:** Already installed ✅
- **Target Timeline:** ~1 month to web deployment

**Status:** Your specs are excellent! M4 Pro's GPU and Neural Engine will provide fast processing.

---

## Phase 1: Project Setup & Repository Clone

### Task 1.1: Verify Docker Desktop
**Estimated Time:** 5 minutes

```bash
# Check Docker is running
docker --version
docker ps

# Check resource allocation in Docker Desktop
# Open Docker Desktop → Settings → Resources
# Recommended settings for your M4 Pro:
# - CPUs: 8 (out of your available cores)
# - Memory: 16GB (plenty of headroom from your 48GB)
# - Swap: 2GB
# - Disk: 100GB
```

**Success Criteria:**
- [x] Docker version displays (should be 4.x+) ✅
- [x] `docker ps` runs without error ✅
- [x] Resource settings reviewed and appropriate ✅

---

### Task 1.2: Clone Sweeta Repository
**Estimated Time:** 5 minutes

```bash
cd /Users/jdfetterly/Documents/projects-folder/watermark-remover

# Clone the repository
git clone https://github.com/Kuberwastaken/sweeta.git

# This will create a 'sweeta' subdirectory
cd sweeta

# Verify files are present
ls -la
```

**Expected Files:**
- remwm.py (CLI script)
- remwmgui.py (GUI script)
- utils.py (utilities)
- requirements.txt (Python dependencies)
- environment.yml (Conda environment)
- unix/ (Linux/Mac setup scripts)
- windows/ (Windows setup scripts)

**Success Criteria:**
- [x] Repository cloned successfully ✅
- [x] All expected files present ✅
- [x] No git errors ✅

---

### Task 1.3: Review Codebase Structure
**Estimated Time:** 10 minutes

**Action:** Examine the key files to understand the architecture

**Files to Review:**
1. **remwm.py** - Command-line interface, main processing logic
2. **utils.py** - Helper functions (detection, inpainting)
3. **requirements.txt** - Python package dependencies
4. **README.md** - Official documentation

**Key Questions to Answer:**
- How does the watermark detection work?
- What configuration options are available?
- What are the input/output formats supported?

**Success Criteria:**
- [x] Understand basic program flow
- [x] Identified key dependencies
- [x] Know available CLI options

---

## Phase 2: Docker Configuration Files

### Task 2.1: Create Dockerfile for Apple Silicon
**Estimated Time:** 30 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/Dockerfile`

```dockerfile
# Use Python 3.12 slim as base (ARM64 compatible)
FROM python:3.12-slim

# Set environment variables
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1

# Install system dependencies
RUN apt-get update && apt-get install -y \
    ffmpeg \
    libgl1-mesa-glx \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgomp1 \
    git \
    && rm -rf /var/lib/apt/lists/*

# Create app directory
WORKDIR /app

# Copy requirements first (for layer caching)
COPY sweeta/requirements.txt .

# Install Python dependencies with specific versions
RUN pip install --no-cache-dir -r requirements.txt && \
    pip install --no-cache-dir "pydantic<2.0.0" "huggingface-hub<0.20"

# Install PyTorch for Apple Silicon (CPU version for Docker)
RUN pip install --no-cache-dir torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu

# Download LaMA model
RUN python -c "from iopaint.download import cli_download_model; cli_download_model('lama')"

# Copy application code
COPY sweeta/remwm.py .
COPY sweeta/utils.py .
COPY sweeta/download_lama.py .

# Create directories for input/output
RUN mkdir -p /app/input /app/output

# Set entrypoint
ENTRYPOINT ["python", "remwm.py"]
CMD ["--help"]
```

**Success Criteria:**
- [x] Dockerfile created ✅
- [x] Syntax is valid ✅
- [x] All necessary dependencies included ✅
- [x] Optimized (removed duplicate PyTorch installation) ✅

---

### Task 2.2: Create docker-compose.yml
**Estimated Time:** 15 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/docker-compose.yml`

```yaml
version: '3.8'

services:
  watermark-remover:
    build:
      context: .
      dockerfile: Dockerfile
    image: watermark-remover:latest
    container_name: watermark-remover
    
    # Resource limits (adjust based on your needs)
    mem_limit: 8g
    cpus: 6
    shm_size: 2g
    
    # Volume mounts
    volumes:
      - ./input:/app/input
      - ./output:/app/output
      - ./models:/root/.cache/huggingface  # Model cache
    
    # Environment variables
    environment:
      - PYTHONUNBUFFERED=1
    
    # Keep container running for interactive use
    stdin_open: true
    tty: true
```

**Success Criteria:**
- [x] docker-compose.yml created
- [x] Resource limits appropriate for 48GB RAM
- [x] Volume mounts configured

---

### Task 2.3: Create Directory Structure
**Estimated Time:** 5 minutes

```bash
cd /Users/jdfetterly/Documents/projects-folder/watermark-remover

# Create necessary directories
mkdir -p input output models scripts

# Create .dockerignore for efficiency
cat > .dockerignore << EOF
.git
.gitignore
*.md
__pycache__
*.pyc
.DS_Store
input/*
output/*
models/*
.env
EOF
```

**Success Criteria:**
- [x] Directories created: input/, output/, models/, scripts/
- [x] .dockerignore file created
- [x] Project structure organized

---

## Phase 3: Build Docker Image

### Task 3.1: Initial Docker Build
**Estimated Time:** 15-30 minutes (first build takes longer)

```bash
cd /Users/jdfetterly/Documents/projects-folder/watermark-remover

# Build the Docker image
docker build -t watermark-remover:latest .

# Monitor the build process
# This will:
# 1. Download Python 3.12 base image (~100MB)
# 2. Install system dependencies
# 3. Download Python packages (~2GB)
# 4. Download LaMA model (~500MB)
# 5. Copy application code
```

**Expected Build Time:**
- Download base image: ~2 minutes
- Install system deps: ~3 minutes
- Install Python packages: ~8-15 minutes
- Download LaMA model: ~2-5 minutes (depends on internet)
- **Total: 15-30 minutes**

**Success Criteria:**
- [x] Build completes without errors
- [x] Image size reasonable (3-5GB expected)
- [x] Can see image with `docker images`

**Troubleshooting:**
If build fails, check:
- Internet connection stable (large downloads)
- Docker Desktop has enough disk space allocated
- No firewall blocking downloads

---

### Task 3.2: Verify Image Build
**Estimated Time:** 5 minutes

```bash
# List Docker images
docker images | grep watermark-remover

# Should show something like:
# watermark-remover  latest  abc123def456  5 minutes ago  3.5GB

# Test the image runs
docker run --rm watermark-remover:latest --help

# Should display help text for remwm.py
```

**Success Criteria:**
- [x] Image appears in `docker images` ✅ (3.99GB)
- [x] Help text displays correctly ✅
- [x] No error messages ✅

---

## Phase 4: Testing with Sample Files

### Task 4.1: Prepare Test Files
**Estimated Time:** 10 minutes

```bash
cd /Users/jdfetterly/Documents/projects-folder/watermark-remover

# Option A: Create a simple test image with text watermark
# (We'll use Python to create a test image with a watermark overlay)

# Option B: Download a sample SORA video (if you have one)
# Place it in: ./input/test_video.mp4

# For now, let's create a test image with text
cat > create_test_image.py << 'EOF'
from PIL import Image, ImageDraw, ImageFont
import numpy as np

# Create a 1920x1080 test image
img = Image.new('RGB', (1920, 1080), color=(73, 109, 137))
d = ImageDraw.Draw(img)

# Add a watermark text
d.text((1600, 950), "TEST WATERMARK", fill=(255, 255, 255))
d.text((100, 100), "Sample Content", fill=(255, 255, 255))

img.save('./input/test_image.png')
print("Test image created: ./input/test_image.png")
EOF

# Run it
python3 create_test_image.py
```

**Success Criteria:**
- [ ] Test file(s) ready in ./input/ directory
- [ ] Files are valid images/videos
- [ ] Watermark visible in test files

---

### Task 4.2: Test Single Image Processing
**Estimated Time:** 10 minutes

```bash
# Process test image through Docker container
docker run --rm \
  -v $(pwd)/input:/app/input \
  -v $(pwd)/output:/app/output \
  watermark-remover:latest \
  /app/input/test_image.png \
  /app/output/test_image_processed.png \
  --max-bbox-percent 10

# Check output
ls -lh ./output/
# Should show: test_image_processed.png

# Open and inspect the image
open ./output/test_image_processed.png
```

**Success Criteria:**
- [ ] Command runs without errors
- [ ] Output file created
- [ ] Watermark removed or reduced
- [ ] Image quality acceptable

**Metrics to Note:**
- Processing time: ______ seconds
- File size comparison: Input __MB → Output __MB
- Quality assessment: ___/10

---

### Task 4.3: Test Video Processing (if available)
**Estimated Time:** 15-30 minutes (depends on video length)

```bash
# If you have a test video with watermark
docker run --rm \
  -v $(pwd)/input:/app/input \
  -v $(pwd)/output:/app/output \
  watermark-remover:latest \
  /app/input/test_video.mp4 \
  /app/output/test_video_processed.mp4 \
  --max-bbox-percent 10 \
  --force-format MP4

# Monitor processing (open another terminal)
docker stats watermark-remover

# Check output
ls -lh ./output/
open ./output/test_video_processed.mp4
```

**Success Criteria:**
- [ ] Video processes completely
- [ ] Audio preserved (if present)
- [ ] Watermark removed
- [ ] No corruption or artifacts
- [ ] Playable in standard players

**Metrics to Note:**
- Processing time: ______ minutes
- Processing speed: ______ fps
- Memory usage peak: ______ GB
- CPU usage: ______ %

---

## Phase 5: Convenience Scripts

### Task 5.1: Create Build Script
**Estimated Time:** 5 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/scripts/build.sh`

```bash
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
```

```bash
# Make executable
chmod +x scripts/build.sh
```

**Success Criteria:**
- [ ] Script created
- [ ] Executable permission set
- [ ] Script runs successfully

---

### Task 5.2: Create Run Script
**Estimated Time:** 10 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/scripts/run.sh`

```bash
#!/bin/bash

# Convenience script to run watermark remover

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Usage information
usage() {
    echo "Usage: ./scripts/run.sh <input_file> <output_file> [options]"
    echo ""
    echo "Examples:"
    echo "  ./scripts/run.sh input/video.mp4 output/video.mp4"
    echo "  ./scripts/run.sh input/image.png output/image.png --max-bbox-percent 15"
    echo ""
    echo "Options:"
    echo "  --max-bbox-percent N   Detection sensitivity (default: 10)"
    echo "  --force-format FORMAT  Output format (PNG, WEBP, JPG, MP4, AVI)"
    echo "  --transparent          Make watermark areas transparent"
    echo "  --overwrite            Overwrite existing files"
    exit 1
}

# Check arguments
if [ $# -lt 2 ]; then
    usage
fi

INPUT_FILE="$1"
OUTPUT_FILE="$2"
shift 2
OPTIONS="$@"

# Convert relative paths to absolute
INPUT_ABS="$PROJECT_DIR/$INPUT_FILE"
OUTPUT_ABS="$PROJECT_DIR/$OUTPUT_FILE"

# Check input exists
if [ ! -f "$INPUT_ABS" ]; then
    echo -e "${RED}❌ Input file not found: $INPUT_FILE${NC}"
    exit 1
fi

echo -e "${GREEN}🎬 Processing watermark removal...${NC}"
echo "Input:  $INPUT_FILE"
echo "Output: $OUTPUT_FILE"
echo ""

# Run the container
docker run --rm \
  -v "$PROJECT_DIR/input:/app/input" \
  -v "$PROJECT_DIR/output:/app/output" \
  -v "$PROJECT_DIR/models:/root/.cache/huggingface" \
  watermark-remover:latest \
  "/app/$INPUT_FILE" \
  "/app/$OUTPUT_FILE" \
  $OPTIONS

echo ""
echo -e "${GREEN}✅ Processing complete!${NC}"
echo "Output saved to: $OUTPUT_FILE"
```

```bash
chmod +x scripts/run.sh
```

**Success Criteria:**
- [ ] Script created
- [ ] Executable permission set
- [ ] Help text displays correctly

---

### Task 5.3: Create Shell Access Script
**Estimated Time:** 5 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/scripts/shell.sh`

```bash
#!/bin/bash

# Open a bash shell inside the container for debugging

echo "🐚 Opening shell in watermark-remover container..."
echo "Type 'exit' to close the shell."
echo ""

cd "$(dirname "$0")/.."

docker run --rm -it \
  -v "$(pwd)/input:/app/input" \
  -v "$(pwd)/output:/app/output" \
  -v "$(pwd)/models:/root/.cache/huggingface" \
  --entrypoint /bin/bash \
  watermark-remover:latest
```

```bash
chmod +x scripts/shell.sh
```

**Success Criteria:**
- [ ] Script created and executable
- [ ] Opens shell inside container
- [ ] Can run Python commands inside

---

### Task 5.4: Create Cleanup Script
**Estimated Time:** 5 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/scripts/clean.sh`

```bash
#!/bin/bash

# Clean up Docker resources

echo "🧹 Cleaning up Docker resources..."

# Stop any running containers
docker stop watermark-remover 2>/dev/null || true

# Remove old images
echo "Removing old watermark-remover images..."
docker images watermark-remover --format "{{.ID}}" | xargs -r docker rmi -f

# Clean up Docker system
echo "Cleaning Docker system..."
docker system prune -f

echo "✅ Cleanup complete!"
```

```bash
chmod +x scripts/clean.sh
```

**Success Criteria:**
- [ ] Script created and executable
- [ ] Successfully removes old images
- [ ] Frees up disk space

---

## Phase 6: Documentation & Configuration

### Task 6.1: Create Project README
**Estimated Time:** 20 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/README.md`

Include:
- Quick start guide
- System requirements
- Installation steps
- Usage examples
- Troubleshooting tips
- Performance benchmarks (from your tests)

**Success Criteria:**
- [ ] README created
- [ ] All essential information included
- [ ] Examples tested and working

---

### Task 6.2: Create Configuration File
**Estimated Time:** 10 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/.env.example`

```bash
# Default configuration for watermark remover

# Detection sensitivity (1-100)
MAX_BBOX_PERCENT=10

# Output format (PNG, WEBP, JPG, MP4, AVI, or 'original')
OUTPUT_FORMAT=original

# Overwrite existing files (true/false)
OVERWRITE=false

# Make watermarks transparent (true/false, PNG only)
TRANSPARENT=false

# Docker resource limits
DOCKER_MEMORY_LIMIT=8g
DOCKER_CPU_LIMIT=6
```

**Success Criteria:**
- [ ] Configuration file created
- [ ] All options documented
- [ ] Can be copied to .env for custom settings

---

### Task 6.3: Document Performance Benchmarks
**Estimated Time:** 15 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/BENCHMARKS.md`

Document your actual performance with the M4 Pro:
- Image processing times (various sizes)
- Video processing times (various lengths/resolutions)
- Memory usage patterns
- CPU utilization
- Optimal settings discovered

**Success Criteria:**
- [ ] Real performance data documented
- [ ] Helps set expectations
- [ ] Identifies optimal settings

---

## Phase 7: Web-Ready Preparation

### Task 7.1: Create API Design Document
**Estimated Time:** 30 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/API_DESIGN.md`

Design the REST API for web deployment:

```markdown
# API Endpoints

## POST /api/upload
Upload a video/image for processing

## GET /api/status/{job_id}
Check processing status

## GET /api/download/{job_id}
Download processed file

## DELETE /api/job/{job_id}
Cancel/delete a job
```

Include:
- Authentication strategy
- Rate limiting plans
- Storage management
- Job queue design

**Success Criteria:**
- [ ] API endpoints defined
- [ ] Authentication considered
- [ ] Storage strategy planned
- [ ] Clear path to implementation

---

### Task 7.2: Choose Hosting Platform
**Estimated Time:** 20 minutes

Research and document hosting options:

**Options to Consider:**
1. **Google Cloud Run** (Recommended)
   - Easy Docker deployment
   - Auto-scaling
   - Pay-per-use
   - Free tier available

2. **AWS ECS/Fargate**
   - More complex setup
   - Good for integration with other AWS services
   - Predictable pricing

3. **Render**
   - Simplest deployment
   - Good free tier
   - Docker support built-in

4. **DigitalOcean App Platform**
   - Middle ground complexity
   - Predictable pricing
   - Good documentation

**Decision Factors:**
- Ease of deployment
- Cost estimates
- Scaling needs
- Your existing infrastructure

**Success Criteria:**
- [ ] Hosting options researched
- [ ] Platform selected (or shortlist of 2-3)
- [ ] Cost estimates documented
- [ ] Deployment path understood

---

### Task 7.3: Create FastAPI Wrapper (Web API)
**Estimated Time:** 1.5 hours

**Goal:** Create a REST API around the watermark removal functionality

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/api/main.py`

```python
from fastapi import FastAPI, UploadFile, File, HTTPException
from fastapi.responses import FileResponse
import os
import uuid
from pathlib import Path
import subprocess
import asyncio

app = FastAPI(
    title="Sweeta Watermark Remover API",
    description="Remove watermarks from videos and images using AI inpainting",
    version="1.0.0"
)

# Configuration
UPLOAD_DIR = Path("/app/uploads")
OUTPUT_DIR = Path("/app/outputs")
UPLOAD_DIR.mkdir(exist_ok=True)
OUTPUT_DIR.mkdir(exist_ok=True)

# Store job status in memory (for production, use Redis/database)
jobs = {}

@app.get("/health")
async def health_check():
    """Health check endpoint for monitoring"""
    return {
        "status": "healthy",
        "service": "watermark-remover",
        "version": "1.0.0"
    }

@app.post("/api/process")
async def process_watermark(
    file: UploadFile = File(...),
    max_bbox_percent: int = 10,
    transparent: bool = False
):
    """
    Upload a file and start watermark removal processing
    
    Args:
        file: Video or image file
        max_bbox_percent: Detection sensitivity (1-100)
        transparent: Make watermarks transparent (PNG only)
    
    Returns:
        job_id: Unique identifier to check status
    """
    try:
        # Generate unique job ID
        job_id = str(uuid.uuid4())
        
        # Save uploaded file
        file_path = UPLOAD_DIR / f"{job_id}_{file.filename}"
        with open(file_path, "wb") as f:
            content = await file.read()
            f.write(content)
        
        # Get output filename
        output_filename = f"{Path(file.filename).stem}_processed{Path(file.filename).suffix}"
        output_path = OUTPUT_DIR / f"{job_id}_{output_filename}"
        
        # Store job info
        jobs[job_id] = {
            "status": "processing",
            "input_file": file.filename,
            "output_file": output_filename,
            "input_path": str(file_path),
            "output_path": str(output_path),
            "progress": 0
        }
        
        # Start processing in background
        asyncio.create_task(
            process_file(
                job_id,
                str(file_path),
                str(output_path),
                max_bbox_percent,
                transparent
            )
        )
        
        return {
            "job_id": job_id,
            "status": "queued",
            "message": "Processing started"
        }
    
    except Exception as e:
        return HTTPException(status_code=500, detail=str(e))

@app.get("/api/status/{job_id}")
async def get_status(job_id: str):
    """Check processing status of a job"""
    if job_id not in jobs:
        raise HTTPException(status_code=404, detail="Job not found")
    
    return jobs[job_id]

@app.get("/api/download/{job_id}")
async def download_file(job_id: str):
    """Download processed file"""
    if job_id not in jobs:
        raise HTTPException(status_code=404, detail="Job not found")
    
    job = jobs[job_id]
    
    if job["status"] != "completed":
        raise HTTPException(status_code=400, detail="Job not completed yet")
    
    output_path = Path(job["output_path"])
    if not output_path.exists():
        raise HTTPException(status_code=404, detail="Output file not found")
    
    return FileResponse(
        output_path,
        filename=job["output_file"],
        media_type="application/octet-stream"
    )

async def process_file(job_id, input_path, output_path, max_bbox_percent, transparent):
    """Background processing function"""
    try:
        # Build command
        cmd = [
            "python", "/app/remwm.py",
            input_path,
            output_path,
            "--max-bbox-percent", str(max_bbox_percent)
        ]
        
        if transparent:
            cmd.append("--transparent")
        
        # Run processing
        process = await asyncio.create_subprocess_exec(
            *cmd,
            stdout=asyncio.subprocess.PIPE,
            stderr=asyncio.subprocess.PIPE
        )
        
        stdout, stderr = await process.communicate()
        
        if process.returncode == 0:
            jobs[job_id]["status"] = "completed"
            jobs[job_id]["progress"] = 100
        else:
            jobs[job_id]["status"] = "failed"
            jobs[job_id]["error"] = stderr.decode()
    
    except Exception as e:
        jobs[job_id]["status"] = "failed"
        jobs[job_id]["error"] = str(e)

@app.get("/")
async def root():
    """API documentation"""
    return {
        "name": "Sweeta Watermark Remover API",
        "version": "1.0.0",
        "endpoints": {
            "health": "GET /health",
            "process": "POST /api/process",
            "status": "GET /api/status/{job_id}",
            "download": "GET /api/download/{job_id}"
        },
        "docs": "/docs"
    }
```

**Success Criteria:**
- [ ] FastAPI app created
- [ ] All endpoints defined
- [ ] Can process files
- [ ] Status tracking works
- [ ] Download endpoint works

---

### Task 7.4: Create Dockerfile for Cloud Deployment
**Estimated Time:** 15 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/Dockerfile.cloud`

```dockerfile
# Multi-stage build for optimization
FROM python:3.12-slim as base

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1

# Install system dependencies
RUN apt-get update && apt-get install -y \
    ffmpeg \
    libgl1-mesa-glx \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgomp1 \
    git \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install Python dependencies
COPY sweeta/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt && \
    pip install --no-cache-dir "pydantic<2.0.0" "huggingface-hub<0.20" && \
    pip install --no-cache-dir torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu && \
    pip install --no-cache-dir fastapi uvicorn python-multipart

# Download LaMA model during build
RUN python -c "from iopaint.download import cli_download_model; cli_download_model('lama')"

# Copy application code
COPY sweeta/remwm.py .
COPY sweeta/utils.py .
COPY api/main.py .

# Create necessary directories
RUN mkdir -p /app/uploads /app/outputs /app/models

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

# Expose port (Cloud Run uses 8080)
EXPOSE 8080

# Set entrypoint to FastAPI
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]
```

**Success Criteria:**
- [ ] Cloud Dockerfile created
- [ ] Optimized for production
- [ ] Health check configured
- [ ] Proper port exposed (8080)

---

### Task 7.5: Update docker-compose for Web Development
**Estimated Time:** 10 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/docker-compose.api.yml`

```yaml
version: '3.8'

services:
  api:
    build:
      context: .
      dockerfile: Dockerfile.cloud
    image: watermark-remover-api:latest
    container_name: watermark-remover-api
    
    ports:
      - "8080:8080"
    
    mem_limit: 8g
    cpus: 6
    shm_size: 2g
    
    volumes:
      - ./uploads:/app/uploads
      - ./outputs:/app/outputs
      - ./models:/root/.cache/huggingface
    
    environment:
      - PYTHONUNBUFFERED=1
      - PORT=8080
    
    stdin_open: true
    tty: true
```

**Usage:**
```bash
# Build and run API locally
docker-compose -f docker-compose.api.yml up

# Visit http://localhost:8080/docs for interactive API documentation
```

**Success Criteria:**
- [ ] Compose file created
- [ ] API runs on port 8080
- [ ] Can access /docs endpoint

---

### Task 7.6: Document API Endpoints
**Estimated Time:** 15 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/API_DOCUMENTATION.md`

```markdown
# Sweeta API Documentation

## Base URL
```
https://watermark-remover.your-domain.com
```

## Endpoints

### 1. Health Check
```
GET /health
```

**Response:**
```json
{
  "status": "healthy",
  "service": "watermark-remover",
  "version": "1.0.0"
}
```

---

### 2. Process File (Start Watermark Removal)
```
POST /api/process
Content-Type: multipart/form-data
```

**Parameters:**
- `file` (required): Video or image file
- `max_bbox_percent` (optional): Detection sensitivity, 1-100 (default: 10)
- `transparent` (optional): Make watermarks transparent (default: false)

**Example (cURL):**
```bash
curl -X POST "http://localhost:8080/api/process" \
  -F "file=@input_video.mp4" \
  -F "max_bbox_percent=15" \
  -F "transparent=false"
```

**Response:**
```json
{
  "job_id": "a1b2c3d4-e5f6-4g7h-8i9j-0k1l2m3n4o5p",
  "status": "queued",
  "message": "Processing started"
}
```

---

### 3. Check Job Status
```
GET /api/status/{job_id}
```

**Example:**
```bash
curl "http://localhost:8080/api/status/a1b2c3d4-e5f6-4g7h-8i9j-0k1l2m3n4o5p"
```

**Response:**
```json
{
  "status": "processing",
  "input_file": "video.mp4",
  "output_file": "video_processed.mp4",
  "progress": 45
}
```

**Possible statuses:**
- `queued` - Waiting to process
- `processing` - Currently removing watermark
- `completed` - Done! Ready to download
- `failed` - Error occurred

---

### 4. Download Processed File
```
GET /api/download/{job_id}
```

**Example:**
```bash
curl "http://localhost:8080/api/download/a1b2c3d4-e5f6-4g7h-8i9j-0k1l2m3n4o5p" \
  -o output_video.mp4
```

Returns: Binary file download

---

## Testing the API Locally

### Start API Server
```bash
docker-compose -f docker-compose.api.yml up
```

### Interactive Documentation
Visit: `http://localhost:8080/docs`

### Example Workflow
```bash
# 1. Upload and start processing
JOB_ID=$(curl -X POST "http://localhost:8080/api/process" \
  -F "file=@test_image.png" | jq -r '.job_id')

echo "Job ID: $JOB_ID"

# 2. Check status (repeat until completed)
curl "http://localhost:8080/api/status/$JOB_ID"

# 3. Download result
curl "http://localhost:8080/api/download/$JOB_ID" -o result.png
```

---

## Deployment Configuration

For GCP Cloud Run, the following environment variables can be set:

- `PORT` (default: 8080) - Server port
- `MAX_WORKERS` (default: 4) - Concurrent processing jobs
- `UPLOAD_TIMEOUT` (default: 300) - Upload timeout in seconds
- `PROCESSING_TIMEOUT` (default: 1800) - Processing timeout in seconds
```

**Success Criteria:**
- [ ] API documentation complete
- [ ] Example requests included
- [ ] All endpoints documented



---

## Phase 8: Final Testing & Optimization

### Task 8.1: Comprehensive Testing
**Estimated Time:** 1 hour

Test various scenarios:

**Image Tests:**
- [ ] Small image (640x480)
- [ ] HD image (1920x1080)
- [ ] 4K image (3840x2160)
- [ ] PNG, JPG, WEBP formats
- [ ] Transparent watermark mode

**Video Tests:**
- [ ] Short video (<10 seconds)
- [ ] Medium video (30-60 seconds)
- [ ] Long video (2-5 minutes)
- [ ] Various resolutions
- [ ] Various formats

**Edge Cases:**
- [ ] File with no watermark
- [ ] Multiple watermarks
- [ ] Very small watermark
- [ ] Very large watermark
- [ ] Corrupted file handling

**Success Criteria:**
- [ ] All tests pass or issues documented
- [ ] Processing times logged
- [ ] Quality assessments recorded

---

### Task 8.2: Optimize Docker Image
**Estimated Time:** 30 minutes

```bash
# Use multi-stage builds to reduce size
# Remove unnecessary packages
# Clean up cache files

# Rebuild optimized image
docker build -t watermark-remover:optimized .

# Compare sizes
docker images | grep watermark-remover
```

**Optimization Techniques:**
- Multi-stage builds
- Remove build dependencies
- Minimize layers
- Use .dockerignore effectively

**Success Criteria:**
- [ ] Image size reduced (aim for <3GB)
- [ ] Build time improved
- [ ] Functionality unchanged

---

### Task 8.3: Performance Tuning
**Estimated Time:** 30 minutes

Experiment with:
- Different CPU/memory allocations
- Batch processing parameters
- Detection sensitivity thresholds
- Output quality settings

Document optimal settings for:
- Speed priority
- Quality priority
- Balanced mode

**Success Criteria:**
- [ ] Optimal settings identified
- [ ] Performance characteristics understood
- [ ] Trade-offs documented

---

## Quick Reference Commands

### Daily Use
```bash
# Build the image
./scripts/build.sh

# Process a file
./scripts/run.sh input/video.mp4 output/video.mp4

# Debug inside container
./scripts/shell.sh

# Clean up
./scripts/clean.sh
```

### Docker Commands
```bash
# List images
docker images

# List running containers
docker ps

# View logs
docker logs watermark-remover

# Monitor resources
docker stats

# Remove all stopped containers
docker container prune
```

---

## Troubleshooting Guide

### Issue: Build fails at package installation
**Solution:** Check internet connection, try again, or use `--no-cache` flag

### Issue: "Cannot connect to Docker daemon"
**Solution:** Start Docker Desktop application

### Issue: Processed video has no audio
**Solution:** Check ffmpeg installation in Dockerfile, verify input has audio

### Issue: Processing very slow
**Solution:** 
- Check Docker Desktop resource allocation
- Verify Apple Silicon optimization
- Try smaller batch sizes

### Issue: Container runs out of memory
**Solution:** Increase `mem_limit` in docker-compose.yml

---

## Success Checklist

### Local Setup Complete ✅
- [ ] Docker image builds successfully
- [ ] Can process images
- [ ] Can process videos
- [ ] Convenience scripts work
- [ ] Performance is acceptable
- [ ] Documentation complete

### Web-Ready Foundation ✅
- [ ] Code structure supports API integration
- [ ] Hosting platform selected
- [ ] API design documented
- [ ] Clear path to deployment

---

## Phase 9: GCP Cloud Run Deployment

### Task 9.1: Set Up GCP Project
**Estimated Time:** 20 minutes

**Prerequisites:**
- [ ] Google Cloud account (create at https://cloud.google.com if needed)
- [ ] gcloud CLI installed (https://cloud.google.com/sdk/docs/install)

**Steps:**

```bash
# 1. Create new GCP project
gcloud projects create watermark-remover-app --name="Sweeta Watermark Remover"

# 2. Get your project ID
gcloud projects list

# 3. Set project ID
export PROJECT_ID="watermark-remover-app"
export GCP_REGION="us-central1"  # Choose closer to your users

# 4. Set as default project
gcloud config set project $PROJECT_ID

# 5. Enable required APIs
gcloud services enable \
  run.googleapis.com \
  cloudbuild.googleapis.com \
  artifactregistry.googleapis.com \
  compute.googleapis.com

# 6. Create service account for Cloud Run
gcloud iam service-accounts create watermark-remover-service \
  --display-name="Sweeta Service Account"

# 7. Grant necessary permissions
gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:watermark-remover-service@$PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/run.admin"
```

**Success Criteria:**
- [ ] GCP project created
- [ ] Project ID noted: _______________
- [ ] APIs enabled
- [ ] Service account created
- [ ] Permissions granted

---

### Task 9.2: Configure Docker Authentication
**Estimated Time:** 10 minutes

**Goal:** Allow Docker to push images to Google Container Registry

```bash
# Configure Docker to use gcloud credentials
gcloud auth configure-docker gcr.io

# Verify authentication
docker ps  # Should work without errors

# Set environment variables for easy reference
export PROJECT_ID=$(gcloud config get-value project)
export GCP_REGION="us-central1"
export IMAGE_NAME="gcr.io/$PROJECT_ID/watermark-remover"
export IMAGE_TAG="latest"

# Print for reference
echo "PROJECT_ID: $PROJECT_ID"
echo "IMAGE_NAME: $IMAGE_NAME"
```

**Success Criteria:**
- [ ] Docker authenticated with gcloud
- [ ] Environment variables set
- [ ] Ready to push images

---

### Task 9.3: Build and Push Docker Image to GCP
**Estimated Time:** 20-30 minutes

```bash
# Navigate to project directory
cd /Users/jdfetterly/Documents/projects-folder/watermark-remover

# Build image with GCP naming convention
docker build -t $IMAGE_NAME:$IMAGE_TAG \
  -f Dockerfile.cloud .

# Verify build succeeded
docker images | grep watermark-remover

# Push to Google Container Registry
docker push $IMAGE_NAME:$IMAGE_TAG

# Verify push
gcloud container images list --repository=gcr.io/$PROJECT_ID
```

**Note:** First push may take 10-20 minutes depending on image size and internet speed.

**Success Criteria:**
- [ ] Image builds successfully
- [ ] Image pushes to GCP
- [ ] Image appears in GCP console

---

### Task 9.4: Deploy to Cloud Run
**Estimated Time:** 15 minutes

```bash
# Set environment variables
export PROJECT_ID=$(gcloud config get-value project)
export GCP_REGION="us-central1"
export IMAGE_NAME="gcr.io/$PROJECT_ID/watermark-remover"
export SERVICE_NAME="watermark-remover"

# Deploy to Cloud Run
gcloud run deploy $SERVICE_NAME \
  --image=$IMAGE_NAME:latest \
  --platform=managed \
  --region=$GCP_REGION \
  --memory=2Gi \
  --cpu=2 \
  --timeout=1800 \
  --allow-unauthenticated \
  --set-env-vars="PYTHONUNBUFFERED=1"

# The command will output your service URL
# Save this URL: ___________________________________
```

**Configuration Explanation:**
- `--memory=2Gi` - 2GB RAM per instance (sufficient for processing)
- `--cpu=2` - 2 vCPUs per instance
- `--timeout=1800` - 30 minute timeout (for long videos)
- `--allow-unauthenticated` - Public API access
- `--region=us-central1` - Location (can change)

**Success Criteria:**
- [ ] Deployment succeeds
- [ ] Service URL obtained
- [ ] No errors in deployment logs

---

### Task 9.5: Test Cloud Run Deployment
**Estimated Time:** 10 minutes

```bash
# Get service URL
export SERVICE_URL=$(gcloud run services describe watermark-remover \
  --region=us-central1 \
  --format='value(status.url)')

echo "Service URL: $SERVICE_URL"

# Test health check
curl "$SERVICE_URL/health"

# Should return:
# {"status":"healthy","service":"watermark-remover","version":"1.0.0"}

# View interactive API docs
echo "Open this in browser: $SERVICE_URL/docs"

# View logs
gcloud run services logs read watermark-remover --region=us-central1 --limit=50
```

**Success Criteria:**
- [ ] Health check returns 200
- [ ] API docs page loads
- [ ] No errors in logs

---

### Task 9.6: Configure Auto-Scaling
**Estimated Time:** 10 minutes

```bash
# Update service with auto-scaling configuration
gcloud run services update watermark-remover \
  --region=us-central1 \
  --min-instances=0 \
  --max-instances=10 \
  --concurrency=1

# Explanation:
# --min-instances=0: Scale to zero when no traffic (saves money!)
# --max-instances=10: Max 10 concurrent instances
# --concurrency=1: One request per instance (ensures no timeout)
```

**Auto-Scaling Strategy:**

- **Idle:** 0 instances (costs $0)
- **Light traffic:** 1-2 instances
- **Heavy traffic:** Up to 10 instances automatically
- **Cost:** You only pay for active instances

**Success Criteria:**
- [ ] Auto-scaling configured
- [ ] Service updated successfully

---

### Task 9.7: Set Up Custom Domain (Optional)
**Estimated Time:** 30 minutes

```bash
# Prerequisites:
# - Domain registered (GoDaddy, Namecheap, etc.)
# - Domain management access

# Map custom domain to Cloud Run service
gcloud run domain-mappings create \
  --service=watermark-remover \
  --domain=your-domain.com \
  --region=us-central1

# Get the DNS CNAME value
gcloud run domain-mappings describe your-domain.com

# In your domain registrar, add CNAME record:
# CNAME: grun.app

# Wait 5-10 minutes for DNS to propagate
# Test:
curl https://your-domain.com/health
```

**Success Criteria:**
- [ ] Domain mapped to Cloud Run
- [ ] DNS records configured
- [ ] Domain accessible

---

### Task 9.8: Set Up Monitoring and Alerts
**Estimated Time:** 20 minutes

**In GCP Console:**

```bash
# Create budget alert
gcloud billing budgets create \
  --billing-account=YOUR_BILLING_ID \
  --display-name="Watermark Remover Monthly" \
  --budget-amount=50 \
  --threshold-rule=percent=50 \
  --threshold-rule=percent=100
```

**Monitor via Dashboard:**

1. Go to GCP Console
2. Navigate to Cloud Run → watermark-remover
3. View metrics:
   - Requests/sec
   - Error rate
   - Latency
   - Memory usage

**Set Up Alerts:**

1. Go to Monitoring → Alerting Policies
2. Create alert:
   - Condition: Error rate > 5%
   - Condition: Response time > 30s
   - Notification: Email

**Success Criteria:**
- [ ] Budget alert created
- [ ] Monitoring dashboard accessible
- [ ] Alerts configured

---

### Task 9.9: Create Cloud Storage for Long-Term File Storage
**Estimated Time:** 15 minutes

```bash
# Create GCS bucket
gsutil mb gs://$PROJECT_ID-watermark-files/

# Set lifecycle policy (auto-delete old files after 7 days)
cat > lifecycle.json << 'EOF'
{
  "lifecycle": {
    "rule": [
      {
        "action": {"type": "Delete"},
        "condition": {"age": 7}
      }
    ]
  }
}
EOF

gsutil lifecycle set lifecycle.json gs://$PROJECT_ID-watermark-files/

# Update Cloud Run service to use GCS
# (For future: when files need to persist beyond request timeout)
```

**Success Criteria:**
- [ ] GCS bucket created
- [ ] Lifecycle policy configured
- [ ] Bucket accessible from Cloud Run

---

### Task 9.10: Document Deployment Details
**Estimated Time:** 10 minutes

Create: `/Users/jdfetterly/Documents/projects-folder/watermark-remover/GCP_DEPLOYMENT_INFO.md`

```markdown
# GCP Cloud Run Deployment Information

## Project Details
- **Project ID:** [YOUR_PROJECT_ID]
- **Project Name:** Sweeta Watermark Remover
- **Region:** us-central1
- **Service Name:** watermark-remover

## URLs
- **Service URL:** [YOUR_SERVICE_URL]
- **API Docs:** [YOUR_SERVICE_URL]/docs
- **Health Check:** [YOUR_SERVICE_URL]/health

## Costs
- **Monthly Estimate:** $0-50 (depending on usage)
- **Free Tier:** $48/month credit
- **Billing Alert:** Set at $50

## Useful Commands

### Check Service Status
\`\`\`bash
gcloud run services describe watermark-remover --region=us-central1
\`\`\`

### View Recent Logs
\`\`\`bash
gcloud run services logs read watermark-remover --limit=50
\`\`\`

### Update Service
\`\`\`bash
gcloud run deploy watermark-remover \
  --image=gcr.io/$PROJECT_ID/watermark-remover:latest \
  --region=us-central1
\`\`\`

### Scale Manually
\`\`\`bash
gcloud run services update watermark-remover \
  --region=us-central1 \
  --min-instances=1 \
  --max-instances=20
\`\`\`

## Performance Notes
- Average processing time (30s video): 5-10 minutes
- Cold start time: 5-10 seconds (first request after idle)
- Memory usage: 2-4GB per instance
- Cost per 1000 videos (30s): ~$2-5

## Maintenance

### Updating Code
1. Make changes locally
2. Build new Docker image: `docker build -t $IMAGE_NAME:latest -f Dockerfile.cloud .`
3. Push to GCP: `docker push $IMAGE_NAME:latest`
4. Redeploy: `gcloud run deploy watermark-remover --image=$IMAGE_NAME:latest`

### Monitoring Links
- [Cloud Console](https://console.cloud.google.com)
- [Cloud Run Services](https://console.cloud.google.com/run)
- [Logs Viewer](https://console.cloud.google.com/logs)
- [Monitoring Dashboard](https://console.cloud.google.com/monitoring)
```

**Success Criteria:**
- [ ] Deployment info documented
- [ ] All URLs recorded
- [ ] Commands documented for future reference

---

## Estimated Total Time (Updated with GCP)

| Phase | Time |
|-------|------|
| Setup & Clone | 20 mins |
| Docker Configuration | 1 hour |
| Build & Test | 1-2 hours |
| Scripts & Documentation | 1 hour |
| API Creation | 1.5 hours |
| GCP Setup & Deployment | 2 hours |
| Testing & Optimization | 1.5 hours |
| **Total** | **8-9.5 hours** |

---

## Updated Implementation Timeline

### Week 1: Local Development
- ✅ Days 1-2: Docker setup locally
- ✅ Days 2-3: Build and test Docker image
- ✅ Days 3-4: Create FastAPI wrapper
- ✅ Days 4-5: Test API locally

### Week 2: Cloud Deployment
- ✅ Days 6-7: GCP project setup
- ✅ Days 7-8: Deploy to Cloud Run
- ✅ Days 8-9: Configure monitoring
- ✅ Days 9-10: Set up custom domain (optional)

### Week 3: Polish & Launch
- ✅ Days 11-14: Performance testing
- ✅ Days 14-15: Documentation
- ✅ Days 15+: Go live! 🚀

---

## Next Immediate Steps

1. ✅ Verify Docker Desktop is running
2. ✅ Clone the Sweeta repository
3. ✅ Create Dockerfile
4. ✅ Build the Docker image locally
5. ✅ Test with sample files
6. ✅ Create FastAPI API wrapper
7. ✅ Create GCP account (if needed)
8. ✅ Deploy to Cloud Run
9. ✅ Set up custom domain

**Ready to start Phase 1?** We'll begin with Task 1.1!

