#!/bin/bash
set -e

cd "$(dirname "$0")"

echo "=== Building PSP project ==="
echo "Step 1: Pulling Debian image..."
docker pull debian:bookworm 2>&1 | tail -3

echo "Step 2: Installing build tools in container..."
docker run --rm -v $(pwd):/app -w /app debian:bookworm bash -c "
  apt update && apt install -y \
    git wget make cmake ninja-build gcc g++ build-essential binutils \
    flex bison libnewlib-dev \
    > /tmp/install.log 2>&1
  echo 'Tools installed'
"

echo "Step 3: Compiling PSP project..."
docker run --rm -v $(pwd):/app -w /app debian:bookworm make clean all 2>&1 | tee /tmp/build.log | tail -30

echo "=== Build complete ==="
