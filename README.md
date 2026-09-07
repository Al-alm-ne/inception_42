*This project has been created as part of the 42 curriculum by alde-alm.*

# Inception

## Description

Inception is a Docker infrastructure project that runs a small WordPress website
through three containers:

- **NGINX**: the only public entry point, serving HTTPS on port `443` and forwarding
	PHP requests to PHP-FPM.
- **WordPress**: the application container, including WordPress 6.8.2, PHP 8.2,
	PHP-FPM, and WP-CLI.
- **MariaDB**: the database server used by WordPress.

The goal is to build the complete stack from Dockerfiles and run each service in its
own container. The services communicate through the dedicated `inception_network`
bridge network. Only NGINX publishes a host port; WordPress and MariaDB remain
reachable only inside the Docker network.

The project sources include the root `Makefile`, the Docker Compose definition in
`srcs/docker-compose.yml`, Dockerfiles for each service, the NGINX configuration,
and initialization scripts for MariaDB and WordPress. The main design choices are:

- Debian Bookworm is used as the base image for all services.
- NGINX terminates TLS and connects to PHP-FPM through a shared Unix socket.
- WordPress waits for MariaDB before creating its configuration and installing the
	site.
- Named Docker volumes use bind-backed storage under `/home/alde-alm/data` so the
	database and WordPress files survive container recreation.
- Runtime secrets are supplied through `srcs/.env`, which is not committed to Git.

### Architecture comparisons

#### Virtual machines vs Docker

Virtual machines emulate complete computers, including a guest kernel, so they offer
stronger isolation but use more CPU, memory, and startup time. Docker containers share
the host kernel and isolate processes, making this stack lighter and faster to build,
start, and reproduce. Docker is appropriate here because the project separates a
web server, application runtime, and database without needing three complete guest
operating systems.

#### Secrets vs environment variables

Environment variables are convenient for configuration and are used by this project
through `srcs/.env`. They can be visible through container inspection and process
metadata, so they are not a complete secret-management solution. Docker secrets are
designed to expose sensitive values as files with tighter access control and are a
better choice for production deployments. For this educational, local Compose stack,
the `.env` file keeps setup simple and must be kept out of version control.

#### Docker network vs host network

The dedicated bridge network gives containers private DNS-based service-to-service
communication and limits exposure to explicitly published ports. Host networking
would remove most of that network isolation and make containers share the host's
network namespace. This project uses a bridge network so only NGINX is exposed.

#### Docker volumes vs bind mounts

Docker-managed volumes are portable and managed by Docker. Bind mounts map an exact
host path and are useful when administrators need to inspect or back up files
directly. This project declares named volumes but configures them as local bind-backed
volumes at `/home/alde-alm/data/db` and `/home/alde-alm/data/wp`, combining Compose
volume semantics with predictable host storage.

## Instructions

### Prerequisites

- Linux with Docker Engine and the Docker Compose plugin.
- `make`, `sudo`, `curl`, `openssl`, and `bash`.
- Permission to run Docker commands and to edit `/etc/hosts`.

Create `srcs/.env` before starting the stack. It must define the database, WordPress,
and site values consumed by the Compose file and initialization scripts:

```dotenv
MYSQL_DATABASE=wordpress
MYSQL_USER=wordpress
MYSQL_PASSWORD=change-this-password
MYSQL_ROOT_PASSWORD=change-this-root-password
MYSQL_HOST=mariadb
WP_URL=https://alde-alm.42.fr
WP_TITLE=Inception
WP_ADMIN_USER=owner
WP_ADMIN_PASSWORD=change-this-admin-password
WP_ADMIN_EMAIL=owner@example.com
WP_USER=user42
WP_USER_EMAIL=user42@example.com
WP_USER_PASSWORD=change-this-user-password
WP_ADMIN_DBUSER=wp_admin
WP_ADMIN_DBPASS=change-this-db-admin-password
WP_USER_DB=wp_reader
WP_USER_DBPASS=change-this-db-reader-password
```

Use unique local passwords and never commit this file.

### Start and access the project

From the repository root:

```sh
make
```

The `hosts` target adds `127.0.0.1 alde-alm.42.fr` to `/etc/hosts` when needed.
After the containers are healthy, open `https://alde-alm.42.fr/`. The browser may
warn about the locally generated certificate. The WordPress administration panel is
available at `https://alde-alm.42.fr/wp-admin/`.

Useful commands:

```sh
make status       # Show containers, images, volumes, and networks
make down         # Stop and remove the Compose containers and network
make test         # Run the project checks
make clean        # Stop the stack and prune unused Docker resources
make fclean       # Also remove the persistent project data
make re           # Full cleanup followed by a rebuild
```

See [USER_DOC.md](USER_DOC.md) for operational instructions and
[DEV_DOC.md](DEV_DOC.md) for development and storage details.

## Resources

- [Docker documentation](https://docs.docker.com/)
- [Docker Compose file reference](https://docs.docker.com/reference/compose-file/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [MariaDB documentation](https://mariadb.com/docs/)
- [WordPress documentation](https://wordpress.org/documentation/)
- [WP-CLI documentation](https://developer.wordpress.org/cli/commands/)
- [PHP-FPM documentation](https://www.php.net/manual/en/install.fpm.php)
- [OpenSSL documentation](https://docs.openssl.org/)
- [A Docker Visual Guide](https://learn-how-docker-works.vercel.app)

### Use of AI

1. Help draft and organize this documentation, explain Docker concepts, and check that the documented commands and service descriptions match the repository files. 
2. Identify, explain and propose solutions for some errors encountered during the project.
3. Analyze and criticize the last written code. AI reviewed the project and pointed out some minor improvemets that could be made.
