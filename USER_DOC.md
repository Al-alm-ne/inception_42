# User Documentation

## Services provided

The stack provides a WordPress website backed by three services:

- **NGINX** accepts HTTPS traffic on port `443`, serves the site, and passes PHP
  requests to PHP-FPM.
- **WordPress** runs the application and PHP-FPM runtime.
- **MariaDB** stores WordPress content and configuration data.

Only NGINX is exposed on the host. The other services communicate through the private
Docker network.

## Start the project

1. Install Docker Engine, the Docker Compose plugin, and `make`.
2. Create `srcs/.env` using the variable list in [DEV_DOC.md](DEV_DOC.md).
3. From the repository root, run:

   ```sh
   make
   ```

The Makefile creates the host entry `alde-alm.42.fr` when necessary, builds the
images, and starts the containers in detached mode.

## Stop the project

To stop and remove the containers and project network while keeping persistent data:

```sh
make down
```

To start it again, run `make`. To remove unused Docker resources, use `make clean`.
`make fclean` also deletes the WordPress and MariaDB data under
`/home/alde-alm/data`; use it only when a fresh installation is intended.

## Access the website

The site is available at:

- Website: `https://alde-alm.42.fr/`
- Administration panel: `https://alde-alm.42.fr/wp-admin/`

The certificate is locally generated, so a browser may display a certificate warning.
The hostname must resolve to `127.0.0.1`; the Makefile normally adds this entry to
`/etc/hosts`.

## Credentials

All initial credentials are stored in the local file `srcs/.env`. The file supplies:

- MariaDB root and application database credentials.
- The WordPress administrator account (`WP_ADMIN_USER` and
  `WP_ADMIN_PASSWORD`).
- The regular WordPress account (`WP_USER` and `WP_USER_PASSWORD`).
- Additional database users used by the initialization script.

Keep `srcs/.env` private and do not commit it. Change passwords by editing the file
before the first initialization. Existing database and WordPress data are persistent;
changing values in `.env` does not automatically change accounts that already exist.
For a complete reinitialization, stop the stack and remove the persistent data with
`make fclean`, then start it again.

## Check the stack

Display the current containers, images, volumes, and networks:

```sh
make status
```

Run the project checks:

```sh
make test
```

The checks validate Compose syntax, image tags, container restart policies, storage,
TLS exposure, database and WordPress installation, required users, and HTTPS access.
For a quick manual check, inspect the running containers and request the site:

```sh
docker compose -f srcs/docker-compose.yml ps
curl -kI --resolve alde-alm.42.fr:443:127.0.0.1 https://alde-alm.42.fr/
```

View service logs with:

```sh
docker compose -f srcs/docker-compose.yml logs -f nginx wordpress mariadb
```