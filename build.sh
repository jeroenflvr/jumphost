#!/bin/bash

# Configuration
REGISTRY="192.168.0.66:5000" # Change this to your registry
IMAGE_NAME="ubuntu-jumphost"
TAG="latest"

FULL_IMAGE="${REGISTRY}/${IMAGE_NAME}:${TAG}"

echo "Building Docker image..."
docker build -t ${IMAGE_NAME}:${TAG} .

if [ $? -ne 0 ]; then
  echo "Build failed!"
  exit 1
fi

echo "Build successful!"
echo ""
echo "To push to your registry:"
echo "  1. Update REGISTRY in this script to your registry URL"
echo "  2. Tag the image:"
echo "     docker tag ${IMAGE_NAME}:${TAG} ${FULL_IMAGE}"
echo "  3. Push to registry:"
echo "     docker push ${FULL_IMAGE}"
echo "  4. Update docker-compose.yml to use: ${FULL_IMAGE}"
echo ""
echo "Or run this script with 'push' argument to do it automatically:"
echo "  ./build.sh push"

if [ "$1" = "push" ]; then
  echo ""
  echo "Tagging image..."
  docker tag ${IMAGE_NAME}:${TAG} ${FULL_IMAGE}

  echo "Pushing to registry..."
  docker push ${FULL_IMAGE}

  echo ""
  echo "Done! Update docker-compose.yml to use: ${FULL_IMAGE}"
fi
