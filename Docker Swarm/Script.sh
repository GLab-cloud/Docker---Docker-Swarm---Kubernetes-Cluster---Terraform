#!/bin/bash
echo 'GITHUB_TOKEN="ghp__"' > .env
# Automatically load GITHUB_TOKEN from .env if the file exists
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
    git remote set-url origin "https://GLab-cloud:${GITHUB_TOKEN}@https://github.com"
    echo "-> Get Token from .env successfully!"
fi

echo "=== 1. CONFIGURE GIT & UPDATE REPOSITORY ==="
git config --global user.name "GLab-cloud"
git config --global user.email "trung280584@gmail.com"
git config --global credential.helper store

REPO_DIR="$HOME/Docker---Docker-Swarm---Kubernetes-Cluster---Terraform"
REPO_URL="https://github.com/GLab-cloud/Docker---Docker-Swarm---Kubernetes-Cluster---Terraform.git"

# Clone the repository if it does not exist, otherwise pull the latest changes
if [ ! -d "$REPO_DIR" ]; then
    git clone "$REPO_URL" "$REPO_DIR"
else
    cd "$REPO_DIR" && git pull origin master
fi

echo "=== 2. CLEAN UP & INITIALIZE 3 VIRTUAL NODES (VPS1, VPS2, VPS3) ==="
# Remove existing containers and network if any
docker rm -f vps1 vps2 vps3 2>/dev/null
docker network rm vps-net 2>/dev/null

# Create bridge network and start 3 Docker-in-Docker nodes
docker network create vps-net
docker run -d --privileged --name vps1 --hostname vps1 --network vps-net -p 8080:80 docker:27-dind
docker run -d --privileged --name vps2 --hostname vps2 --network vps-net docker:27-dind
docker run -d --privileged --name vps3 --hostname vps3 --network vps-net docker:27-dind

echo "=== 3. WAIT FOR DOCKER DAEMON INSIDE EACH VPS TO START ==="
for node in vps1 vps2 vps3; do
    until docker exec $node docker info >/dev/null 2>&1; do
        sleep 1
    done
    echo "-> $node is ready!"
done

echo "=== 4. INITIALIZE DOCKER SWARM CLUSTER ==="
# Initialize Swarm on manager node (vps1) and retrieve worker join token + IP
docker exec vps1 docker swarm init
TOKEN=$(docker exec vps1 docker swarm join-token worker -q)
VPS1_IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' vps1)

# Join worker nodes (vps2 and vps3) to the Swarm cluster
docker exec vps2 docker swarm join --token "$TOKEN" "$VPS1_IP":2377
docker exec vps3 docker swarm join --token "$TOKEN" "$VPS1_IP":2377

echo "=== 5. VERIFY SWARM CLUSTER STATUS ==="
docker exec vps1 docker node ls
echo "DONE! Run 'docker exec -it vps1 sh' to start your lab."
