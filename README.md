# Docker, Docker Swarm, Kubernetes, and Terraform

A hands-on Docker workspace covering images, containers, volumes, networks,
Apache, Joomla 6.2.1, PHP-FPM, MySQL 8.0.33, WordPress, Compose, Docker Swarm,
and custom Dockerfiles. The `Docker.txt` command log also records Docker and
orchestration experiments.

> This is a learning repository. Kubernetes manifests and Terraform
> configuration are not included at present.

## Repository layout

| Path | Purpose |
| --- | --- |
| [`Docker.txt`](./Docker.txt) | Chronological Docker command reference |
| [`network.md`](./network.md) | Docker network notes and topology snapshots |
| [`mycode/`](./mycode) | WordPress stack: Apache, PHP-FPM, MySQL, and WordPress |
| [`mycode/1.yaml`](./mycode/1.yaml) | Sample YAML data |
| [`mycode1/`](./mycode1) | Joomla 6.2.1 stack: Apache, PHP-FPM 8.3, MySQL 8.0.33, and Joomla CMS |
| [`mycode/myimage/`](./mycode/myimage) | Ubuntu and Rocky Linux Dockerfile examples |
| [`Docker Swarm/`](./Docker%20Swarm) | Three-node Docker-in-Docker Swarm lab, stack services, and load-balancing test |
| [`Docker Swarm/SwarmTest/`](./Docker%20Swarm/SwarmTest) | Node.js, PHP, and .NET service examples with Swarm resource limits |
| [`AWS Emulator/Dockerfile`](./AWS%20Emulator/Dockerfile) | Amazon Linux 2023 container image for the AWS Emulator |
| [`HaProxy/haproxy.cfg`](./HaProxy/haproxy.cfg) | HAProxy HTTP host routing and TLS SNI lab configuration |
| [`SQL Server Linux/test.sql`](./SQL%20Server%20Linux/test.sql) | SQL Server database and table CRUD exercises |
| [`SQLServer.md`](./SQLServer.md) | SQL Server 2017 container and SQLCMD notes |
| [`sqlserver/sqlserver.sqlproj`](./sqlserver/sqlserver.sqlproj) | SQL Server Data Tools project definition |
| [`.devcontainer/`](./.devcontainer) | VS Code development-container configuration |

## Prerequisites

- Docker Engine or Docker Desktop
- Docker Compose v2 (`docker compose`)
- A Linux shell or the included VS Code development container
- Free host ports `80`, `443`, `9999`, `9000`, `9297`, `1433`, `3306`, or
  `3307` as required

Check Docker before starting:

```sh
docker version
docker compose version
```

## Quick start: WordPress stack

The [`mycode/docker-compose.yaml`](./mycode/docker-compose.yaml) stack uses an
existing external network named `www-net`.

```sh
docker network create --driver bridge --subnet 172.20.0.0/16 --gateway 172.20.0.1 www-net
docker compose -f mycode/docker-compose.yaml up -d --build
```

The command creates or starts:

- MySQL 8.0.33 on host port `3306`
- PHP-FPM 7.3 on host port `9000`
- Apache on host ports `9999` and `443`
- The WordPress document root at `mycode/www`

Open `http://localhost:9999/`. To stop and remove the containers:

```sh
docker compose -f mycode/docker-compose.yaml down
```

The WordPress database settings are in
[`mycode/wp-config.php`](./mycode/wp-config.php). The example credentials are
for local development only.

## Quick start: Joomla CMS stack

The [`mycode1/docker-compose.yaml`](./mycode1/docker-compose.yaml) stack creates
its own `my-network` network and runs Joomla 6.2.1 with PHP-FPM 8.3 and MySQL
8.0.33 on host port `3307`:

```sh
docker compose -f mycode1/docker-compose.yaml up -d --build
```

Open `http://localhost:9999/` for Joomla or
`http://localhost:9999/administrator/` for the administrator panel. The Joomla
files are under [`mycode1/sites/site1/`](./mycode1/sites/site1). Stop the stack with:

```sh
docker compose -f mycode1/docker-compose.yaml down
```

Do not run both Compose stacks at the same time unless you change the Apache
host port, because both use host port `9999`.

## Compose operations

Run these commands from the repository root:

```sh
# Validate configuration
docker compose -f mycode/docker-compose.yaml config
docker compose -f mycode1/docker-compose.yaml config

# List containers and services
docker compose -f mycode/docker-compose.yaml ps
docker compose -f mycode1/docker-compose.yaml ps

# Follow or inspect logs
docker compose -f mycode/docker-compose.yaml logs -f
docker compose -f mycode1/docker-compose.yaml logs -f

# Rebuild after Dockerfile or dependency changes
docker compose -f mycode/docker-compose.yaml up -d --build --force-recreate
docker compose -f mycode1/docker-compose.yaml up -d --build --force-recreate

# Remove containers and isolated resources
docker compose -f mycode/docker-compose.yaml down
docker compose -f mycode1/docker-compose.yaml down
```

Use `docker ps`, `docker logs`, `docker inspect`, and `docker stats` for
container-level debugging.

## Docker Swarm lab

The [`Docker Swarm/Script.sh`](./Docker%20Swarm/Script.sh) script creates three
privileged Docker-in-Docker containers (`vps1`, `vps2`, and `vps3`), joins them
into a Swarm cluster, creates an overlay network, deploys `testservice`, applies
resource limits, and sends 20 HTTP requests to verify load balancing.

Run it from a Docker host that has the required privileges:

```sh
bash "Docker Swarm/Script.sh"
```

The script maps host port `8085` to the service and also exposes the Docker
daemon ports used for the three local nodes. Access the load-balanced service:

```sh
curl http://localhost:8085
```

Inspect and manage the cluster from the manager:

```sh
docker exec vps1 docker node ls
docker exec vps1 docker service ls
docker exec vps1 docker service ps testservice
docker exec vps1 docker service scale testservice=20
docker exec vps1 docker service update --limit-cpu 0.5 --limit-memory 100MB testservice
```

### Swarm service examples

The [`Docker Swarm/SwarmTest/docker-compose.yml`](./Docker%20Swarm/SwarmTest/docker-compose.yml)
defines three independent services on an overlay network:

| Service | Image | Host port | Replicas |
| --- | --- | --- | --- |
| `dotnet-service` | `trung280584/swarm-node:dotnet_v1` | `8081` | 3 |
| `php-service` | `trung280584/swarm-node:php_v1` | `8082` | 3 |
| `node-service` | `trung280584/swarm-node:node_v1` | `8083` | 3 |

The example applications listen on port `8085` and return their container
hostname, making replica distribution easy to observe. Deploy the stack to an
initialized Swarm:

```sh
docker stack deploy -c "Docker Swarm/SwarmTest/docker-compose.yml" swarm-test
docker stack services swarm-test
docker stack ps swarm-test
```

## Docker image examples

The [`mycode/myimage/`](./mycode/myimage) directory contains:

| Dockerfile | Purpose |
| --- | --- |
| [`Dockerfile`](./mycode/myimage/Dockerfile) | Ubuntu 22.04 with Apache and admin tools |
| [`Dockerfile.centos`](./mycode/myimage/Dockerfile.centos) | Rocky Linux 9 with Apache and network/admin tools |
| [`Dockerfile.prod`](./mycode/myimage/Dockerfile.prod) | Rocky Linux 9 production-style Apache image on port 8080 |
| [`Dockerfile.prod.Rocky`](./mycode/myimage/Dockerfile.prod.Rocky) | Rocky Linux 9 production example with SSL support |

Build and run the Ubuntu image:

```sh
docker build -t myubuntuimage:v3 -f mycode/myimage/Dockerfile mycode/myimage
docker run --rm -p 8080:80 myubuntuimage:v3
```

Build and run the production-style image:

```sh
docker build -t myweb-prod:v1 -f mycode/myimage/Dockerfile.prod mycode/myimage
docker run -d --name webserver-prod --restart unless-stopped -p 80:8080 myweb-prod:v1
```

## Additional infrastructure and database labs

### AWS Emulator container

The [`AWS Emulator/Dockerfile`](./AWS%20Emulator/Dockerfile) builds an
Amazon Linux 2023 image, downloads the emulator RPM during the build, and
exposes port `9297`. The architecture defaults to `x86_64` and can be
overridden with `EMULATOR_ARCH`:

```sh
docker build --build-arg EMULATOR_ARCH=x86_64 \
  -t aws-emulator -f "AWS Emulator/Dockerfile" .
docker run --rm -p 127.0.0.1:9297:9297 aws-emulator
```

Check the vendor's documentation for package access and runtime requirements.

### HAProxy routing example

[`HaProxy/haproxy.cfg`](./HaProxy/haproxy.cfg) demonstrates HTTP host-based
routing on port `80`, TLS SNI routing on port `443`, and a stats endpoint.
Review the sample hostnames, backend targets, and stats authentication before
using the configuration; replace demo credentials and do not expose it as-is.

### SQL Server lab

[`SQLServer.md`](./SQLServer.md) contains SQL Server 2017 container and
SQLCMD notes. The
[`SQL Server Linux/test.sql`](./SQL%20Server%20Linux/test.sql) script walks
through creating a database and table, inserting sample rows, and running
select, update, and delete statements. The `sqlserver/` directory contains a
SQL Server Data Tools project definition.

## Troubleshooting

- **Port is already allocated:** stop the conflicting container or change the
  host port in the selected Compose file.
- **External network `www-net` is missing:** create it with the `docker network
  create` command shown in the WordPress quick start.
- **Apache returns a 403 or 404:** verify the bind-mounted files and Apache
  configuration for the selected Compose example.
- **PHP cannot connect to MySQL:** confirm both services are running and review
  the database host, database name, user, and password.
- **Container changes disappear:** use Compose build/recreate workflows or
  Dockerfiles for persistent image changes. Bind-mounted source files remain on
  the host.
- **Compose starts stale code:** rebuild with `--no-cache` and recreate the
  containers:

  ```sh
  docker compose -f mycode1/docker-compose.yaml build --no-cache
  docker compose -f mycode1/docker-compose.yaml up -d --force-recreate
  ```

## Security and local configuration

The Compose files and SQL Server notes contain demo credentials. The HAProxy
configuration also has sample stats authentication. Replace these before any
deployment outside local development and never commit real passwords or
tokens.

The `.gitignore` excludes database directories, environment files, private keys,
Kubernetes credentials, Terraform state, and Terraform variable files. The
[`Docker.txt`](./Docker.txt) command log is instructional and contains
environment-specific container IDs and host paths; review commands before
running them.
