# Docker, Docker Swarm, Kubernetes, and Terraform

Hands-on notes and container examples for Docker, with learning material for
the surrounding Docker Swarm, Kubernetes, and Terraform ecosystem.

## Repository layout

| Path | Purpose |
| --- | --- |
| [`Docker.txt`](./Docker.txt) | Command log for Docker images, containers, volumes, networks, Apache, PHP-FPM, MySQL, and WordPress |
| [`network.md`](./network.md) | Docker network inspection notes and topology snapshots |
| [`mycode/`](./mycode) | First Compose example: Apache, PHP-FPM, MySQL, and WordPress files |
| [`mycode1/`](./mycode1) | Second Compose example: Apache, PHP-FPM, MySQL, and a small PHP site |
| [`mycode/myimage/`](./mycode/myimage) | Dockerfile and web-image examples |
| [`myimage.tar`](./myimage.tar) | Saved Docker image for `docker save`/`docker load` exercises |
| [`data/`](./data) | Sample bind-mount content |
| [`.devcontainer/`](./.devcontainer) | VS Code development-container configuration |

This repository is primarily a learning workspace. It does not currently contain
Docker Swarm stack files, Kubernetes manifests or Helm charts, or Terraform
configuration.

## Compose examples

### Example 1: Apache, PHP-FPM, and MySQL

[`mycode/docker-compose.yaml`](./mycode/docker-compose.yaml) starts:

- MySQL 8.0.33 on host port `3306`
- PHP-FPM 7.3 on host port `9000`
- Apache on host ports `9999` (HTTP) and `443` (HTTPS)

The Compose file uses an external network named `www-net`. Create it with the
same subnet and gateway used by the Apache and WordPress configuration before
starting the stack:

```sh
docker network create --driver bridge --subnet 172.20.0.0/16 --gateway 172.20.0.1 www-net
docker compose -f mycode/docker-compose.yaml up -d --build
```

Open `http://localhost:9999/`. Stop and remove the containers with:

```sh
docker compose -f mycode/docker-compose.yaml down
```

The WordPress database configuration is in
[`mycode/wp-config.php`](./mycode/wp-config.php). The setup includes demo
database credentials; replace them before using this example outside local
development.

### Example 2: PHP site on Apache and MySQL

[`mycode1/docker-compose.yaml`](./mycode1/docker-compose.yaml) creates its own
`my-network` bridge network and starts:

- PHP-FPM with the site files mounted at `/home/sites`
- Apache with the same site volume
- MySQL 8.0.33 on host port `3307`

```sh
docker compose -f mycode1/docker-compose.yaml up -d --build
```

Open `http://localhost:9999/`. Database details and the PHP test files are
available in [`mycode1/`](./mycode1).

```sh
docker compose -f mycode1/docker-compose.yaml down
```

## Docker command reference

[`Docker.txt`](./Docker.txt) includes exercises for:

- Pulling, listing, tagging, saving, loading, and removing images
- Starting, stopping, restarting, inspecting, and removing containers
- Running commands inside containers and reading container logs
- Host and container bind mounts, named volumes, and `--volumes-from`
- Bridge networks, container discovery, port publishing, and gateway routing
- PHP-FPM, Apache, MySQL, and WordPress configuration
- Committing containers and building custom Docker images
- Docker Compose `up`, `down`, and rebuild workflows

Useful operational commands include:

```sh
docker ps -a
docker images
docker inspect c-php
docker logs --tail 20 c-httpd
docker logs -f c-php
docker stats
docker compose -f mycode/docker-compose.yaml up -d --build
docker compose -f mycode/docker-compose.yaml down
docker compose -f mycode/docker-compose.yaml down && \
  docker compose -f mycode/docker-compose.yaml up -d --build
```

[`Docker.txt`](./Docker.txt) is a chronological command reference rather than a
script. Several commands refer to existing containers, image IDs, local paths,
or forwarded ports. Review and adapt commands such as `docker run`,
`docker exec`, volume mounts, and network creation to your environment.

[`network.md`](./network.md) documents Docker networking and includes both a
current topology and an earlier inspection snapshot. Network names, IDs,
subnets, and container addresses are environment-specific and may differ after
containers or networks are recreated.

## Docker image examples

The [`mycode/myimage/`](./mycode/myimage) directory contains several image
examples:

| Dockerfile | Base and purpose |
| --- | --- |
| [`Dockerfile`](./mycode/myimage/Dockerfile) | Ubuntu 22.04 with Apache and common administration tools |
| [`Dockerfile.centos`](./mycode/myimage/Dockerfile.centos) | Rocky Linux 9 with Apache, vim, htop, and network utilities |
| [`Dockerfile.prod`](./mycode/myimage/Dockerfile.prod) | Rocky Linux 9 minimal production-style Apache image on port 8080 |
| [`Dockerfile.prod.Rocky`](./mycode/myimage/Dockerfile.prod.Rocky) | Rocky Linux 9 production example with SSL support |

Build and run the Ubuntu image:

```sh
docker build -t myubuntuimage:v3 -f mycode/myimage/Dockerfile mycode/myimage
docker run --rm -p 8080:80 myubuntuimage:v3
```

Build and run the production-style Rocky Linux image:

```sh
docker build -t myweb-prod:v1 -f mycode/myimage/Dockerfile.prod mycode/myimage
docker run -d --name webserver-prod --restart unless-stopped -p 80:8080 myweb-prod:v1
```

## Development container

Open the repository in its configured VS Code development container if you want
a consistent Docker CLI environment. The container setup is in
[`.devcontainer/`](./.devcontainer).

## Local configuration and secrets

The `.gitignore` excludes local Docker data, Kubernetes kubeconfig and
credential files, Terraform state and variable files, environment files, and
common secret key formats.

The Compose files contain example-only credentials. Do not reuse them in
production or commit real passwords, tokens, kubeconfigs, `.tfvars`, or
Terraform state.
