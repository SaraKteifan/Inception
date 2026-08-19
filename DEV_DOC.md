# Developer Documentation

## Environment Setup

The project requires:

* Linux
* Docker Engine
* Docker Compose
* GNU Make
* Git

Clone the repository and enter it:

```bash
git clone <repository-url>
cd Inception
```

---

## Configuration

### Environment Variables

Create:

```text
srcs/.env
```

It contains non-sensitive configuration such as:

```env
DOMAIN_NAME=<login>.42.fr

MYSQL_DATABASE=<database_name>
MYSQL_USER=<database_user>
MYSQL_PORT=3306

WORDPRESS_DB_HOST=mariadb

WP_URL=https://<login>.42.fr
WP_TITLE=<website_title>

WP_ADMIN_USER=<admin_username>
WP_ADMIN_EMAIL=<admin_email>

WP_USER=<wordpress_user>
WP_USER_EMAIL=<wordpress_user_email>
```

### Secrets

Create the required files under:

```text
secrets/
```

The required password files are:

```text
db_password.txt
db_root_password.txt
wp_admin_password.txt
wp_user_password.txt
```

Secret files and `.env` must remain local and must not be committed to Git.

### Domain

Add the project domain to `/etc/hosts`:

```text
127.0.0.1    skteifan.42.fr
```

The persistent storage paths must also use the appropriate learner login under:

```text
/home/<login>/data
```

---

## Building and Launching

From the project root:

```bash
make
```

The Makefile creates the required host data directories, builds the Docker images and starts the complete Compose stack.

The equivalent infrastructure is defined in:

```text
srcs/docker-compose.yml
```

Check the running services with:

```bash
make status
```

Follow their logs with:

```bash
make logs
```

---

## Managing the Infrastructure

Common Makefile commands:

| Command        | Purpose                                                                        |
| -------------- | ------------------------------------------------------------------------------ |
| `make`         | Build and start the project                                                    |
| `make build`   | Build the Docker images                                                        |
| `make up`      | Build if needed and start the services                                         |
| `make stop`    | Stop existing containers                                                       |
| `make start`   | Start stopped containers                                                       |
| `make restart` | Restart containers                                                             |
| `make down`    | Remove containers and the Compose network                                      |
| `make logs`    | Follow service logs                                                            |
| `make status`  | Display service status                                                         |
| `make clean`   | Remove containers, network and locally built images while preserving host data |
| `make fclean`  | Remove the complete infrastructure and persistent data                         |
| `make re`      | Completely clean and rebuild the project                                       |

Docker can also be inspected directly:

```bash
docker ps
docker images
docker network ls
docker volume ls
```

The resolved Compose configuration can be checked with:

```bash
docker compose -f srcs/docker-compose.yml config
```

---

## Containers and Network

The project runs three containers:

```text
nginx
wordpress
mariadb
```

They communicate through the dedicated `inception` Docker network.

NGINX is the only externally accessible service and publishes HTTPS on port `443`.

WordPress communicates with MariaDB internally, while NGINX forwards PHP requests to PHP-FPM in the WordPress container.

---

## Persistent Data

The project uses two Docker named volumes.

WordPress files are mounted inside its container at:

```text
/var/www/html
```

MariaDB data is mounted at:

```text
/var/lib/mysql
```

The volumes use the Docker local driver with host-backed storage under:

```text
/home/<login>/data/wordpress
/home/<login>/data/mariadb
```

Because this data exists independently from the containers, running:

```bash
make down
make
```

recreates the containers without losing the WordPress website or database.

A destructive cleanup with:

```bash
make fclean
```

removes this persistent data.

---

## Rebuilding After Changes

After changing a Dockerfile, configuration file or initialization script, rebuild the infrastructure with:

```bash
make re
```

For normal container lifecycle operations where a complete reset is unnecessary, use the corresponding `build`, `up`, `down`, `restart`, or Docker Compose commands instead.
