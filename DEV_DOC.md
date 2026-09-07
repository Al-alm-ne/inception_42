# Developer Documentation

## Environment setup

Install the following on a Linux host:

- Docker Engine with the Docker Compose plugin.
- GNU Make, Bash, `curl`, and OpenSSL.
- `sudo` access to update `/etc/hosts` and remove the persistent data directories.

Clone the repository and work from its root. Create the required persistent
directories before the first launch:

```sh
sudo mkdir -p /home/alde-alm/data/db /home/alde-alm/data/wp
```

Create `srcs/.env`. Compose loads this file for all three services. The required
variables are:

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

Use real, unique local values. `srcs/.env` is a secret-bearing configuration file
and must stay untracked.

## Build and launch

The Makefile is the main entry point:

```sh
make                 # Add the host entry, build images, and start the stack
make down            # Stop and remove containers and the network
make status          # Inspect containers, images, volumes, and networks
make test             # Run all repository checks
make clean           # Down and prune unused Docker resources
make fclean          # Clean plus delete /home/alde-alm/data contents
make re              # Full cleanup and rebuild
```

The equivalent Compose command is:

```sh
docker compose -f srcs/docker-compose.yml up --build -d
```

Validate the Compose file without starting services:

```sh
docker compose -f srcs/docker-compose.yml config --quiet
```

The three image tags are `nginx:v1.0`, `wordpress:v1.0`, and `mariadb:v1.0`.
The containers are named `nginx`, `wordpress`, and `mariadb`.

## Container and volume management

Useful Compose commands include:

```sh
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs -f wordpress
docker compose -f srcs/docker-compose.yml restart nginx
docker compose -f srcs/docker-compose.yml exec wordpress wp user list --path=/run/php --allow-root
docker compose -f srcs/docker-compose.yml exec mariadb mariadb -uroot -p
```

List and inspect the persistent volumes:

```sh
docker volume ls
docker volume inspect srcs_wp_db
docker volume inspect srcs_wp_files
```

The Compose file declares `wp_db` and `wp_files`. Compose prefixes their actual
names with the project name, so the default names are `srcs_wp_db` and
`srcs_wp_files` in this repository.

## Data persistence

The volumes map to these host directories:

- `srcs_wp_db` -> `/home/alde-alm/data/db`, containing MariaDB data.
- `srcs_wp_files` -> `/home/alde-alm/data/wp`, containing WordPress files,
  `wp-config.php`, plugins, themes, and uploaded content.

The containers mount the WordPress volume at `/run/php`. NGINX reads the website
files and PHP-FPM socket from that shared path, while MariaDB uses its own data
volume at `/var/lib/mysql`. Removing containers with `make down` does not remove
these directories, so data survives rebuilds and restarts.

For a clean local reset, stop the stack and run:

```sh
make fclean
```

This removes the contents of both host data directories. Back up these directories
before using that target in an environment where data matters.

## Source layout

```text
Makefile
srcs/docker-compose.yml
srcs/requirements/nginx/       TLS reverse proxy configuration and Dockerfile
srcs/requirements/wordpress/   WordPress/PHP-FPM image and setup script
srcs/requirements/mariadb/     MariaDB image and initialization script
```

The WordPress setup script waits for MariaDB, creates `wp-config.php`, installs the
site, and creates the required regular user on first initialization. The MariaDB
script initializes the database and grants the configured users their privileges.