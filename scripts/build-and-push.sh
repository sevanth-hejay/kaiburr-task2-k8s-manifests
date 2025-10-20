#!/bin/bash
set -e

# Local image name
IMAGE_NAME="kaiburr-task1:latest"

echo "Building Docker image..."
docker build -t $IMAGE_NAME .

echo "Docker image built successfully:"
docker images | grep kaiburr-task1
