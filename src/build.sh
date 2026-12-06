#!/bin/bash

# Build and run John's CV website with hardened nginx
# Usage: ./build.sh

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Building John's CV Website with Hardened Nginx${NC}"

# Check if required files exist
required_files=("index.html" "favicon.svg" "john.png" "dockerfile" "nginx.conf" "security-headers.conf" "default.conf")
for file in "${required_files[@]}"; do
    if [ ! -f "$file" ]; then
        echo -e "${RED}Error: Required file $file not found${NC}"
        exit 1
    fi
done

echo -e "${YELLOW}All required files found${NC}"

# Build the Docker image
echo -e "${YELLOW}Building Docker image...${NC}"
# Personal details live in ../.env (not in the repo) and are passed as build args
if [ ! -f ../.env ]; then
    echo -e "${RED}Error: ../.env not found (copy .env.example to .env and fill it in)${NC}"
    exit 1
fi
build_args=()
for var in CONTACT_PHONE CONTACT_EMAIL CONTACT_LOCATION CONTACT_BORN COMPANY_ORG_NR COMPANY_ADDRESS COMPANY_BANKGIRO; do
    value=$(sed -n "s/^${var}=//p" ../.env | tail -n 1)
    value=${value#[\"\']}; value=${value%[\"\']}
    build_args+=(--build-arg "${var}=${value}")
done
docker build -f dockerfile "${build_args[@]}" -t john-cv-website:latest .

# Stop and remove existing container if running
if [ "$(docker ps -q -f name=john-cv-website)" ]; then
    echo -e "${YELLOW}Stopping existing container...${NC}"
    docker stop john-cv-website
fi

if [ "$(docker ps -aq -f name=john-cv-website)" ]; then
    echo -e "${YELLOW}Removing existing container...${NC}"
    docker rm john-cv-website
fi

# Run the container
echo -e "${YELLOW}Starting container...${NC}"
docker run -d \
    --name john-cv-website \
    --restart unless-stopped \
    -p 8080:8080 \
    --read-only \
    --cap-drop ALL \
    --security-opt no-new-privileges:true \
    --tmpfs /tmp \
    --tmpfs /var/run/nginx \
    --tmpfs /var/cache/nginx \
    --tmpfs /var/log/nginx \
    --memory=128m \
    --cpus=0.5 \
    john-cv-website:latest

# Wait for container to start
echo -e "${YELLOW}Waiting for container to start...${NC}"
sleep 5

# Test the website
echo -e "${YELLOW}Testing website...${NC}"
if curl -f http://localhost:8080/health > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Website is running successfully!${NC}"
    echo -e "${GREEN}🌐 Access your CV at: http://localhost:8080${NC}"
    echo -e "${GREEN}💚 Health check: http://localhost:8080/health${NC}"
else
    echo -e "${RED}❌ Website failed to start properly${NC}"
    docker logs john-cv-website
    exit 1
fi

# Show container status
echo -e "${YELLOW}Container status:${NC}"
docker ps -f name=john-cv-website

echo -e "${GREEN}Build and deployment complete!${NC}"
echo -e "${YELLOW}Useful commands:${NC}"
echo -e "  View logs: docker logs john-cv-website"
echo -e "  Stop container: docker stop john-cv-website"
echo -e "  Remove container: docker rm john-cv-website"
echo -e "  Rebuild: docker build -f dockerfile -t john-cv-website:latest ."