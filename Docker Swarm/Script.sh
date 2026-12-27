#!/bin/bash

REPO_DIR="$HOME/Docker---Docker-Swarm---Kubernetes-Cluster---Terraform"
REPO_URL="https://github.com"

echo "=== 1. CONFIGURE GIT & UPDATE REPOSITORY ==="
git config --global user.name "GLab-cloud"
git config --global user.email "trung280584@gmail.com"
git config --global credential.helper store

# Clone the repository if it does not exist, otherwise pull the latest changes
if [ ! -d "$REPO_DIR" ]; then
    git clone "$REPO_URL" "$REPO_DIR"
fi

cd "$REPO_DIR" || exit 1

# Automatically load GITHUB_TOKEN from .env if the file exists
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
    if [ -n "$GITHUB_TOKEN" ] && [ "$GITHUB_TOKEN" != "ghp__" ]; then
        git remote set-url origin "https://GLab-cloud:${GITHUB_TOKEN}@https://github.com"
        echo "-> Get Token from .env successfully!"
    fi
fi

git pull origin master

echo "=== 2. CLEAN UP & INITIALIZE 3 VIRTUAL NODES (VPS1, VPS2, VPS3) ==="
# Remove existing containers and network if any
docker rm -f vps1 vps2 vps3 2>/dev/null
docker network rm vps-net 2>/dev/null

# Create bridge network and start 3 Docker-in-Docker nodes (mapped ports 8080-8085)
docker network create vps-net
docker run -d --privileged --name vps1 --hostname vps1 --network vps-net -p 8080:80 -p 8081:8081 -p 8082:8082 -p 8083:8083 -p 8085:8085 docker:27-dind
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

echo "=== 5. CREATE OVERLAY NETWORK & DEPLOY TESTSERVICE ==="
docker exec vps1 docker network create --driver overlay swarm-overlay
docker exec vps1 docker service create --replicas 5 -p 8085:8085 --network swarm-overlay --name testservice trung280584/swarm-node:node_v1

echo "=== 6. SCALE, UPDATE IMAGE & RESOURCE LIMITS FOR TESTSERVICE ==="
# Scale up replicas (10 -> 20)
docker exec vps1 docker service scale testservice=10
docker exec vps1 docker service scale testservice=20

# Rolling update image to dotnet_v1
docker exec vps1 docker service update --image trung280584/swarm-node:dotnet_v1 testservice

# Set CPU and Memory limits
docker exec vps1 docker service update --limit-cpu 0.5 --limit-memory 100MB testservice

echo "=== 7. VERIFY CLUSTER & SERVICE STATUS ==="
docker exec vps1 docker node ls
docker exec vps1 docker service ps testservice

echo "=== 8. CHECK CONTAINER STATS ON VPS1, VPS2, VPS3 ==="
echo "--- STATS ON VPS1 ---"
docker exec vps1 docker stats --no-stream
echo "--- STATS ON VPS2 ---"
docker exec vps2 docker stats --no-stream
echo "--- STATS ON VPS3 ---"
docker exec vps3 docker stats --no-stream

echo "=== 9. TEST LOAD BALANCING (20 REQUESTS ON PORT 8085) ==="
sleep 3
for i in $(seq 1 20); do
    echo -n "Req $i: "
    curl -s http://localhost:8085
    echo ""
done

echo "DONE! Access port 8085 or run 'docker exec -it vps1 sh' to continue."
