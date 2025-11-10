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

# Convert relative paths to absolute for checking
if [[ "$INPUT_FILE" == /* ]]; then
    INPUT_ABS="$INPUT_FILE"
else
    INPUT_ABS="$PROJECT_DIR/$INPUT_FILE"
fi

if [[ "$OUTPUT_FILE" == /* ]]; then
    OUTPUT_ABS="$OUTPUT_FILE"
else
    OUTPUT_ABS="$PROJECT_DIR/$OUTPUT_FILE"
fi

# Check input exists
if [ ! -f "$INPUT_ABS" ]; then
    echo -e "${RED}❌ Input file not found: $INPUT_FILE${NC}"
    exit 1
fi

# Ensure output directory exists
mkdir -p "$(dirname "$OUTPUT_ABS")"

echo -e "${GREEN}🎬 Processing watermark removal...${NC}"
echo "Input:  $INPUT_FILE"
echo "Output: $OUTPUT_FILE"
echo ""

# Extract filenames for container paths
INPUT_FILENAME=$(basename "$INPUT_FILE")
OUTPUT_FILENAME=$(basename "$OUTPUT_FILE")

# If input is not in the input/ directory, copy it there temporarily
INPUT_DIR=$(dirname "$INPUT_ABS")
if [[ "$INPUT_DIR" != "$PROJECT_DIR/input" ]]; then
    echo "Copying input file to input/ directory..."
    cp "$INPUT_ABS" "$PROJECT_DIR/input/$INPUT_FILENAME"
    INPUT_TO_USE="$INPUT_FILENAME"
else
    INPUT_TO_USE="$INPUT_FILENAME"
fi

# Run the container with optimized settings for longer videos
# Using increased memory (16GB) and shared memory (4GB) for video processing
docker run --rm \
  --memory=16g \
  --cpus=8 \
  --shm-size=4g \
  -v "$PROJECT_DIR/input:/app/input" \
  -v "$PROJECT_DIR/output:/app/output" \
  -v "$PROJECT_DIR/models:/root/.cache" \
  watermark-remover:latest \
  "/app/input/$INPUT_TO_USE" \
  "/app/output/$OUTPUT_FILENAME" \
  $OPTIONS

# Copy output to final location if needed
if [[ "$OUTPUT_ABS" != "$PROJECT_DIR/output/$OUTPUT_FILENAME" ]]; then
    mkdir -p "$(dirname "$OUTPUT_ABS")"
    cp "$PROJECT_DIR/output/$OUTPUT_FILENAME" "$OUTPUT_ABS"
fi

# Clean up temporary input file if we copied it
if [[ "$INPUT_DIR" != "$PROJECT_DIR/input" ]]; then
    rm -f "$PROJECT_DIR/input/$INPUT_FILENAME"
fi

echo ""
echo -e "${GREEN}✅ Processing complete!${NC}"
echo "Output saved to: $OUTPUT_FILE"

