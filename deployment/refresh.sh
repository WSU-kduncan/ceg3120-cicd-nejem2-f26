
#!/bin/bash

# Stop the currently running container
docker stop tech-hub 2>/dev/null || true

# Remove the old container
docker rm tech-hub 2>/dev/null || true

# Pull the latest image from Docker Hub
docker pull jojonij/tech-hub:latest

# Start a new container with the updated image
docker run -d \
    --name tech-hub \
    -p 80:80 \
    --restart unless-stopped \
    jojonij/tech-hub:latest
