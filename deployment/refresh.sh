
#!/bin/bash

# Stop the script if a command fails
set -e

# Pull the latest image from Docker Hub
docker pull jojonij/tech-hub:latest

# Stop and remove the old container if it exists
docker rm -f tech-hub 2>/dev/null || true

# Start the updated container
docker run -d \
    --name tech-hub \
    -p 80:80 \
    --restart unless-stopped \
    jojonij/tech-hub:latest

echo "Deployment completed successfully!"
