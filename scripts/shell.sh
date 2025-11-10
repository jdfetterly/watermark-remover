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

