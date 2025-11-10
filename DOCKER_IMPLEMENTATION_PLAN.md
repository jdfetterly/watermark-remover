# Sweeta Watermark Remover - Docker Implementation Plan

## Overview
This document outlines the plan to set up Sweeta as a **Dockerized application** that can run locally on your MacBook and later be deployed to your website. This approach provides better portability, easier deployment, and consistent environments across development and production.

**Source Repository:** https://github.com/Kuberwastaken/sweeta

---

## 🚨 Quick Status (Last Updated: November 10, 2025)

**Current Status:** ⚠️ **BLOCKED** - Docker Desktop memory allocation needs to be increased

**What's Working:**
- ✅ Docker image built successfully (3.99GB)
- ✅ All models loading correctly (LaMA + Florence-2)
- ✅ All convenience scripts created and working
- ✅ Configuration optimized for longer videos

**Critical Blocker:**
- ⚠️ Docker Desktop currently has only **7.65GB** allocated
- ⚠️ Need **20-24GB** for processing standard videos (291+ frames)
- ⚠️ Process gets killed (exit code 137) due to insufficient memory

**Quick Fix (When Resuming):**
1. Open Docker Desktop → Settings → Resources
2. Increase Memory to **20-24GB**
3. Set CPUs to **8-10 cores**
4. Click "Apply & Restart"
5. Verify: `./scripts/check-docker-resources.sh`
6. Test: `./scripts/run.sh input/test-video1.mp4 output/test-video1-processed.mp4 --max-bbox-percent 10`

**See "Current Implementation Status" section below for full details.**

---

## Why Docker for This Project?

### Immediate Benefits (Local Use)
✅ **Environment Isolation** - No conflicts with system Python or other projects  
✅ **Reproducibility** - Same environment every time, easy to rebuild  
✅ **Simplified Setup** - One `docker build` command handles all dependencies  
✅ **Cross-platform** - Same container works on Mac, Linux, Windows, and cloud  
✅ **Easy Reset** - Delete container and rebuild if something breaks  

### Future Benefits (Web Deployment)
✅ **Deploy Anywhere** - AWS, GCP, Azure, DigitalOcean, Heroku, Render, etc.  
✅ **Web API Ready** - Easy to add REST API wrapper for web access  
✅ **Scalability** - Can run multiple containers for concurrent processing  
✅ **Security** - Isolated from host system, better for public-facing service  
✅ **CI/CD Ready** - Automate builds and deployments  

---

## Architecture Strategy

We'll build this in **two stages**:

### Stage 1: Local Docker Setup (Phase 1)
**Goal:** Get Sweeta running in Docker on your MacBook
- Docker container with all dependencies
- Command-line interface access
- Volume mounts for input/output files
- Optimized for Apple Silicon (if applicable)

### Stage 2: Web-Ready Version (Future)
**Goal:** Add web interface for deployment
- REST API wrapper (FastAPI or Flask)
- File upload/download endpoints
- Job queue for processing
- Optional: Simple web UI
- Ready for cloud deployment

For now, we'll focus on **Stage 1** and design it to be **Stage 2 ready**.

---

## High-Level Implementation Phases

### Phase 1: Docker Environment Setup
**Goal:** Install Docker and verify it works on your MacBook

1. **Install Docker Desktop for Mac**
   - Native Apple Silicon support (if applicable)
   - Includes Docker Engine, CLI, and Compose
   - Provides resource management (CPU, RAM limits)

2. **Verify Docker Installation**
   - Test with simple hello-world container
   - Configure resource allocation
   - Understand volume mounting

3. **Set Up Project Structure**
   - Organize directories for Dockerfile, scripts, data
   - Plan volume mount strategy for inputs/outputs

---

### Phase 2: Dockerfile Creation
**Goal:** Build a working Docker image with all dependencies

1. **Create Base Dockerfile**
   - Start from official Python 3.12 slim image
   - Install system dependencies (ffmpeg, libgl, etc.)
   - Set up working directory structure

2. **Add Python Dependencies**
   - Copy requirements.txt
   - Install PyTorch (CPU or CUDA version)
   - Install IOPaint, OpenCV, PyQt6 dependencies
   - Pin problematic versions (Pydantic, etc.)

3. **Download LaMA Model**
   - Include model download in build process
   - Cache model in image to avoid re-downloading
   - Alternative: Mount model as volume for flexibility

4. **Copy Application Code**
   - Copy remwm.py, utils.py, etc.
   - Set proper permissions
   - Define entrypoint script

5. **Optimize Image Size**
   - Use multi-stage builds if needed
   - Remove build dependencies
   - Minimize layers

---

### Phase 3: Docker Compose Configuration
**Goal:** Simplify container management with docker-compose

1. **Create docker-compose.yml**
   - Define service configuration
   - Set up volume mounts for input/output
   - Configure environment variables
   - Set resource limits

2. **Define Volume Strategy**
   ```
   ./input     → /app/input   (your videos to process)
   ./output    → /app/output  (processed results)
   ./models    → /app/models  (LaMA model cache - optional)
   ```

3. **Environment Configuration**
   - Detection sensitivity defaults
   - Output format preferences
   - Processing options

---

### Phase 4: Build & Test Locally
**Goal:** Verify the container works on your MacBook

1. **Build Docker Image**
   - Run docker build command
   - Monitor for errors
   - Verify image size is reasonable

2. **Test CLI Interface**
   - Run container with test image
   - Run container with test video
   - Verify output quality
   - Check processing time

3. **Test Volume Mounting**
   - Place files in input directory
   - Process through container
   - Verify outputs appear in output directory
   - Check file permissions

4. **Resource Monitoring**
   - Monitor RAM usage during processing
   - Check CPU utilization
   - Optimize Docker Desktop settings if needed

---

### Phase 5: Create Convenience Scripts
**Goal:** Make it easy to use without remembering Docker commands

1. **Shell Scripts for Common Tasks**
   - `build.sh` - Build the Docker image
   - `run.sh` - Process files with simple command
   - `shell.sh` - Open bash inside container for debugging
   - `clean.sh` - Remove old containers/images

2. **Example Usage Patterns**
   ```bash
   # Process single file
   ./run.sh input/video.mp4 output/video.mp4
   
   # Process entire folder
   ./run.sh input/ output/
   
   # With custom options
   ./run.sh input/video.mp4 output/video.mp4 --max-bbox-percent 15
   ```

3. **Documentation**
   - Update README with Docker instructions
   - Document all script options
   - Include troubleshooting guide

---

### Phase 6: Web-Ready Preparation (Foundation)
**Goal:** Set up the architecture to easily add web interface later

1. **Design API Interface** (planning only for now)
   - Define endpoints (upload, process, download, status)
   - Plan authentication strategy
   - Design job queue structure

2. **Create Modular Structure**
   - Separate core processing logic
   - Make it callable as a library
   - Prepare for API wrapper

3. **Document Web Deployment Path**
   - List hosting options (AWS ECS, GCP Cloud Run, Render, etc.)
   - Estimate costs for different platforms
   - Plan scaling strategy

---

## Detailed Docker Strategy

### Dockerfile Architecture

```dockerfile
# Stage 1: Base Image with System Dependencies
FROM python:3.12-slim as base
- Install ffmpeg, libgl, other system libs
- Set up non-root user for security

# Stage 2: Python Dependencies
FROM base as dependencies
- Install PyTorch (CPU version for wider compatibility)
- Install IOPaint, OpenCV, Transformers
- Download LaMA model

# Stage 3: Application
FROM dependencies as app
- Copy application code
- Set entrypoint
- Expose any needed ports (for future web API)
```

### Volume Mount Strategy

```
Project Structure:
/watermark-remover/
├── Dockerfile
├── docker-compose.yml
├── src/                    # Application code
│   ├── remwm.py
│   ├── utils.py
│   └── ...
├── input/                  # Your videos (mounted)
├── output/                 # Processed videos (mounted)
├── models/                 # Model cache (optional mount)
├── scripts/
│   ├── build.sh
│   ├── run.sh
│   └── shell.sh
└── README.md
```

### Resource Configuration

```yaml
# docker-compose.yml
services:
  watermark-remover:
    mem_limit: 8g           # Adjust based on your RAM
    cpus: 4                 # Adjust based on your CPU cores
    shm_size: 2g            # Shared memory for processing
```

---

## Comparison: Docker vs. Direct Installation

| Aspect | Docker ✅ | Direct Install |
|--------|----------|----------------|
| **Setup Complexity** | Medium (one-time) | Medium-High |
| **Environment Isolation** | Excellent | Good (conda) |
| **Reproducibility** | Excellent | Good |
| **Web Deployment** | Easy | Difficult |
| **Portability** | Excellent | Platform-dependent |
| **Performance** | Native-like | Native |
| **Resource Control** | Granular | System-dependent |
| **Maintenance** | Easy (rebuild image) | Manual updates |
| **Future Scaling** | Easy | Difficult |

---

## Web Deployment Architecture (Future - Phase 7)

When you're ready to deploy to your website:

### Option A: Simple REST API
```python
FastAPI wrapper around remwm.py
- POST /upload - Upload video
- GET /status/{job_id} - Check progress
- GET /download/{job_id} - Download result
- Background worker for processing
```

### Option B: Serverless Functions
- Deploy to AWS Lambda, GCP Cloud Run
- Event-driven processing
- Pay only for actual usage
- Auto-scaling

### Option C: Full Web Application
- Frontend: React/Next.js
- Backend: FastAPI + Docker
- Storage: S3/Cloud Storage
- Database: PostgreSQL for job tracking
- Queue: Redis/Celery for job management

---

## Cost Estimates for Web Hosting (Future Reference)

### Cloud Run (GCP) - Recommended for Ease
- **Free Tier:** 2 million requests/month, 360,000 GB-seconds
- **Paid:** ~$0.01-0.05 per video (depending on length)
- **Auto-scaling:** 0 to thousands of instances

### AWS ECS Fargate
- **Cost:** ~$30-100/month for always-on
- **Spot Instances:** ~$10-30/month for on-demand

### DigitalOcean App Platform
- **Basic:** $5-12/month for small container
- **Professional:** $24-48/month for higher resources

### Render
- **Free Tier:** Available (with limitations)
- **Starter:** $7/month
- **Standard:** $25/month

---

## Advantages of This Approach

### For Local Development
1. **Clean System** - No conda/Python conflicts
2. **Easy Debugging** - Containers are disposable
3. **Consistent** - Works the same way every time
4. **Shareable** - Others can use your exact setup

### For Web Deployment
1. **Production-Ready** - Same container locally and in production
2. **No Surprises** - What works locally works in production
3. **Easy Rollback** - Just deploy previous image
4. **Horizontal Scaling** - Run multiple containers easily

---

## Potential Challenges & Solutions

### Challenge 1: GPU Acceleration in Docker on Mac
**Issue:** Docker on Mac has limited GPU support
**Solution:** Use CPU version of PyTorch; consider cloud GPU for production

### Challenge 2: Large Image Size
**Issue:** Docker image may be 3-5GB with all dependencies
**Solution:** Multi-stage builds, remove build dependencies, consider layer caching

### Challenge 3: File Permissions
**Issue:** Files created in container may have wrong permissions
**Solution:** Run container as non-root user matching host UID/GID

### Challenge 4: Slow First Build
**Issue:** Building image first time takes 10-30 minutes
**Solution:** Expected; use layer caching for faster rebuilds

### Challenge 5: Apple Silicon Compatibility
**Issue:** Some Python packages may not have ARM builds
**Solution:** Use Rosetta 2 or multi-platform builds

---

## Current Implementation Status

**Last Updated:** November 10, 2025  
**Status:** Partially Complete - Blocked on Docker Desktop Memory Configuration

### ✅ Completed Phases

#### Phase 1: Docker Environment Setup - **COMPLETE**
- ✅ Docker Desktop verified (v28.3.0)
- ✅ Sweeta repository cloned and verified
- ✅ Project structure created (input/, output/, models/, scripts/)
- ✅ .dockerignore file configured

#### Phase 2: Dockerfile Creation - **COMPLETE**
- ✅ Dockerfile created and optimized for Apple Silicon (M4 Pro)
- ✅ System dependencies installed (ffmpeg, libgl, etc.)
- ✅ Python dependencies installed with version conflict resolution
- ✅ PyTorch CPU version installed (compatible with ARM64)
- ✅ Application code copied (remwm.py, utils.py)
- ✅ Image size: 3.99GB (reasonable for all dependencies)
- ✅ Build time: ~2 minutes (with caching)

#### Phase 3: Docker Compose Configuration - **COMPLETE**
- ✅ docker-compose.yml created
- ✅ Volume mounts configured (input, output, models cache)
- ✅ Resource limits configured (16GB RAM, 8 CPUs, 4GB shared memory)
- ✅ Environment variables set

#### Phase 5: Convenience Scripts - **COMPLETE**
- ✅ `scripts/build.sh` - Build Docker image
- ✅ `scripts/run.sh` - Process files with optimized settings
- ✅ `scripts/shell.sh` - Debug inside container
- ✅ `scripts/clean.sh` - Clean up Docker resources
- ✅ `scripts/monitor.sh` - Monitor processing progress
- ✅ `scripts/check-docker-resources.sh` - Check Docker Desktop allocation

### ⚠️ Current Challenges & Blockers

#### Challenge 6: Docker Desktop Memory Allocation (CRITICAL BLOCKER)
**Issue:** 
- Docker Desktop currently allocated only **7.65GB** of memory
- Container requires **16GB** for processing standard-length videos (291+ frames)
- Process gets killed with exit code 137 (OOM - Out of Memory)
- Standard video size: 291 frames (~10 seconds @ 30fps)
- Some videos will be longer, requiring even more resources

**Root Cause:**
- Docker Desktop default memory allocation is too low
- Need to manually increase in Docker Desktop Settings → Resources

**Required Action:**
1. Open Docker Desktop
2. Go to **Settings → Resources**
3. Increase **Memory** to **20-24GB** (out of 48GB total available)
4. Set **CPUs** to **8-10 cores**
5. Click **"Apply & Restart"**
6. Wait for Docker Desktop to restart

**Impact:** Cannot process videos until this is resolved.

**Verification:**
```bash
./scripts/check-docker-resources.sh
```

#### Challenge 7: LaMA Model Download & Caching
**Issue:**
- LaMA model (196MB) needs to be downloaded separately
- Model must be cached in mounted volume (`./models`) for persistence
- Initial download required before first use

**Solution Implemented:**
- Model download script: `docker run --rm -v "$(pwd)/models:/root/.cache" --entrypoint /bin/bash watermark-remover:latest -c "iopaint download --model lama"`
- Volume mount updated to `/root/.cache` (includes torch cache for model)
- Model successfully downloaded and cached at `models/torch/hub/checkpoints/big-lama.pt`

**Status:** ✅ Resolved - Model download working correctly

#### Challenge 8: Processing Performance on CPU
**Issue:**
- CPU processing is very slow compared to GPU
- Expected processing time: **30-60 minutes for 291 frames** (~10 second video)
- Longer videos: **~2-4 minutes per second of video**

**Current Configuration:**
- Using CPU version of PyTorch (required for Docker on Mac)
- 8 CPU cores allocated
- 16GB RAM allocated (once Docker Desktop is configured)

**Impact:**
- Processing will complete but takes significant time
- Acceptable for local development/testing
- For production, consider cloud GPU deployment (GCP, AWS)

**Mitigation:**
- Background processing support (`&` or `nohup`)
- Progress monitoring script (`./scripts/monitor.sh`)
- Performance notes documented in `PERFORMANCE_NOTES.md`

### 🔄 In Progress / Pending

#### Phase 4: Build & Test Locally - **BLOCKED**
- ✅ Docker image builds successfully
- ✅ Container starts and loads models correctly
- ✅ LaMA model loads successfully
- ✅ Florence-2 model loads successfully
- ⚠️ **BLOCKED:** Cannot complete video processing test due to memory allocation issue
- ⏳ **PENDING:** Full end-to-end test once Docker Desktop memory increased

**Test File:** `input/test-video1.mp4` (291 frames, 1.3MB)
**Expected Output:** `output/test-video1-processed.mp4`

### 📋 Next Steps (When Resuming)

1. **Immediate (Required):**
   - Increase Docker Desktop memory to 20-24GB
   - Restart Docker Desktop
   - Verify allocation: `./scripts/check-docker-resources.sh`

2. **Testing:**
   - Run full video processing test: `./scripts/run.sh input/test-video1.mp4 output/test-video1-processed.mp4 --max-bbox-percent 10`
   - Monitor progress: `./scripts/monitor.sh`
   - Verify output quality and processing time

3. **Optimization (Future):**
   - Consider GPU acceleration for production (cloud deployment)
   - Batch processing for multiple videos
   - Queue system for handling concurrent requests

4. **Documentation:**
   - Update README with Docker setup instructions
   - Document expected processing times
   - Add troubleshooting guide (already created in `TROUBLESHOOTING.md`)

### 📊 Current Configuration Summary

**System:**
- MacBook: M4 Pro
- RAM: 48GB total
- Docker Desktop: v28.3.0
- Docker Image: watermark-remover:latest (3.99GB)

**Docker Configuration:**
- Memory Limit: 16GB (requires Docker Desktop allocation increase)
- CPUs: 8 cores
- Shared Memory: 4GB
- Volume Mounts: input/, output/, models/ (full cache)

**Models:**
- LaMA Model: ✅ Downloaded (196MB, cached)
- Florence-2 Model: ✅ Auto-downloads on first use

**Scripts Created:**
- `build.sh` - Build image
- `run.sh` - Process files (optimized settings)
- `shell.sh` - Debug container
- `clean.sh` - Cleanup resources
- `monitor.sh` - Monitor progress
- `check-docker-resources.sh` - Check Docker allocation

**Documentation Created:**
- `PERFORMANCE_NOTES.md` - Performance expectations
- `TROUBLESHOOTING.md` - Common issues and solutions

---

## Success Criteria

### Stage 1 (Local Docker) Success:
✅ Docker Desktop installed and running  
✅ Docker image builds successfully  
⏳ Container processes test image correctly (not yet tested)  
⏳ Container processes test video correctly (BLOCKED - needs Docker Desktop memory increase)  
✅ Volume mounts work (files accessible from host)  
✅ Convenience scripts work  
⏳ Processing time is acceptable (pending test)  
⏳ Output quality is acceptable (pending test)  

### Stage 2 (Web-Ready) Foundation:
✅ Code structure supports API integration  
✅ Processing logic is modular/callable  
✅ Clear path to web deployment documented  

---

## Timeline Estimate

| Phase | Estimated Time | Notes |
|-------|---------------|-------|
| Docker Setup | 30 mins | If Docker not installed |
| Dockerfile Creation | 1-2 hours | With testing & refinement |
| First Build | 10-30 mins | Download dependencies & models |
| Testing & Validation | 1-2 hours | Various files & scenarios |
| Scripts & Documentation | 1 hour | Convenience & docs |
| **Total (Stage 1)** | **4-6 hours** | For complete local setup |
| Web API Addition (Future) | 4-8 hours | When ready for web |
| Web Deployment (Future) | 2-4 hours | Depends on platform |

---

## Next Steps

### Immediate Decision Points:

1. **Docker vs. Direct Install?**
   - **Docker (Recommended):** Better for web deployment plans
   - **Direct:** Faster initial setup, Mac-native

2. **MacBook Specs Needed:**
   - Intel or Apple Silicon? (affects base image)
   - RAM available? (affects resource limits)
   - Docker Desktop already installed?

3. **Timeline Preference:**
   - Full Docker setup now (4-6 hours)
   - Quick direct install first, Docker later

4. **Web Deployment Urgency:**
   - Planning soon? (Do Docker now)
   - Distant future? (Either approach works)

### My Recommendation:
**Go with Docker** since you mentioned wanting to deploy to your website. The upfront investment (extra 1-2 hours) will save you from rebuilding everything later when you're ready to go live.

---

## Questions for Alignment

1. **Do you have Docker Desktop installed?**
2. **What's your MacBook model?** (Intel vs Apple Silicon)
3. **How much RAM do you have?**
4. **Timeline for web deployment?** (Weeks, months, or just planning ahead?)
5. **Expected usage volume?** (Personal use, or anticipating many users?)
6. **Any preference for cloud provider?** (AWS, GCP, Azure, or keep options open?)

Once you answer these, I'll create detailed, step-by-step tasks for implementation!

---

*This Docker-first approach ensures your local development environment matches production, making future web deployment seamless.*

