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
    libgl1 \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgomp1 \
    git \
    build-essential \
    python3-dev \
    libjpeg-dev \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

# Create app directory
WORKDIR /app

# Copy requirements first (for layer caching)
COPY sweeta/requirements.txt .

# Install Python dependencies
# Note: There are version conflicts between iopaint/diffusers and transformers
# Install compatible versions in order: huggingface_hub first, then others
RUN sed 's/pydantic<2.0.0.*/# pydantic installed via iopaint/' requirements.txt > requirements_docker.txt && \
    pip install --no-cache-dir "huggingface-hub==0.19.4" && \
    pip install --no-cache-dir -r requirements_docker.txt --no-deps && \
    pip install --no-cache-dir "pydantic>=2.5.2" "huggingface-hub==0.19.4" && \
    pip install --no-cache-dir iopaint transformers opencv-python-headless pillow numpy click tqdm loguru pyyaml psutil PyQt6

# Install PyTorch for CPU (works on both Intel and ARM64)
# Using CPU version for Docker compatibility (no GPU in Docker on Mac)
RUN pip install --no-cache-dir torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu

# Note: LaMA model will be downloaded automatically on first use
# This avoids version compatibility issues during build

# Copy application code
COPY sweeta/remwm.py .
COPY sweeta/utils.py .

# Create directories for input/output
RUN mkdir -p /app/input /app/output

# Set entrypoint
ENTRYPOINT ["python", "remwm.py"]
CMD ["--help"]

