*This project has been created as part of the 42 curriculum by skteifan.*

# Inception

## Description

**Inception** is a system administration project that introduces Docker by building a complete web infrastructure composed of multiple isolated services.

The infrastructure is orchestrated using **Docker Compose** and consists of three custom-built containers:

* **NGINX** (TLSv1.2/TLSv1.3 only)
* **WordPress** with PHP-FPM
* **MariaDB**

Each service runs in its own container, communicates through a dedicated Docker network, and stores persistent data using Docker volumes backed by host directories.

The objective of the project is to understand how independent services can work together while remaining isolated, reproducible, and easy to deploy.

---

## Project Description

### Docker

Docker allows each service to run inside its own isolated container while sharing the host kernel. Unlike traditional deployments where every component is installed directly on the operating system, each service contains only the software it requires.

This project uses Docker to:

* isolate services from one another;
* simplify deployment;
* make the infrastructure reproducible;
* keep each component independent.

### Project Architecture

The infrastructure contains the following services:

| Service       | Purpose                                                 |
| ------------- | ------------------------------------------------------- |
| **NGINX**     | Reverse proxy, HTTPS termination and client entry point |
| **WordPress** | PHP application executed through PHP-FPM                |
| **MariaDB**   | Database server used by WordPress                       |

Only **NGINX** exposes a port to the host (**443**). Internal communication between services happens exclusively through the Docker network.

---

## Main Design Choices

### Virtual Machines vs Docker

| Aspect                  | Virtual Machines                                   | Docker                                                               |
| ----------------------- | -------------------------------------------------- | -------------------------------------------------------------------- |
| **Operating system**    | Each VM includes a complete guest operating system | Containers share the host kernel                                     |
| **Isolation**           | Strong isolation at hardware/OS level              | Process and filesystem isolation                                     |
| **Resource usage**      | Higher CPU, RAM and disk usage                     | Lightweight and efficient                                            |
| **Startup time**        | Usually slower                                     | Usually starts in seconds                                            |
| **Disk footprint**      | Large because every VM contains a full OS          | Smaller because images share layers and do not contain a full kernel |
| **Typical use**         | Running complete independent operating systems     | Running isolated services and applications                           |
| **Use in this project** | The whole project runs inside one required VM      | Docker separates NGINX, WordPress and MariaDB inside that VM         |

Docker was chosen because each component (NGINX, WordPress and MariaDB) represents an independent service rather than a complete operating system.

---

### Secrets vs Environment Variables

| Aspect                       | Environment Variables                         | Docker Secrets                         |
| ---------------------------- | --------------------------------------------- | -------------------------------------- |
| **Purpose**                  | General configuration                         | Sensitive configuration                |
| **Examples in this project** | Domain name, database name, database username | Database and WordPress passwords       |
| **Access inside container**  | Available through the process environment     | Exposed as files under `/run/secrets/` |
| **Suitable for passwords**   | Not preferred                                 | Yes                                    |
| **Storage in this project**  | `srcs/.env`                                   | Files inside `secrets/`                |
| **Git handling**             | `.env` is ignored by Git                      | Secret files are ignored by Git        |

Environment variables are suitable for non-sensitive configuration such as the domain name, database name and database username.

Sensitive information such as passwords should not be stored directly inside the Compose file, Dockerfiles or Git repository.

This project stores passwords inside files under the `secrets/` directory and exposes them to containers through Docker Compose secrets, allowing initialization scripts to read them securely from `/run/secrets`.

---

### Docker Network vs Host Network

| Aspect                  | Docker Network                                                           | Host Network                                |
| ----------------------- | ------------------------------------------------------------------------ | ------------------------------------------- |
| **Isolation**           | Containers have an isolated network namespace                            | Containers share the host networking stack  |
| **Service discovery**   | Containers can resolve each other by service name                        | Services depend directly on host networking |
| **Port exposure**       | Only selected ports need to be published                                 | Services use host ports directly            |
| **Security**            | Internal services can remain inaccessible from the host                  | Reduced network isolation                   |
| **Use in this project** | NGINX, WordPress and MariaDB communicate through the `inception` network | Forbidden by the project requirements       |

Using Docker's bridge network provides service isolation, automatic DNS resolution using service names and prevents direct exposure of internal services.

Using the host network would remove this isolation and expose services directly on the host.

For this reason, the project uses a dedicated Docker bridge network where services communicate using their Compose service names.

---

### Docker Volumes vs Bind Mounts

| Aspect                       | Docker Volumes                                                                 | Bind Mounts                                               |
| ---------------------------- | ------------------------------------------------------------------------------ | --------------------------------------------------------- |
| **Management**               | Managed as Docker storage objects                                              | Direct mapping between a host path and container path     |
| **Container lifetime**       | Data survives container recreation                                             | Data also survives because it exists directly on the host |
| **Portability**              | Less dependent on application-side host paths                                  | Strongly tied to a specific host path                     |
| **Typical Compose syntax**   | `wordpress:/var/www/html`                                                      | `/host/path:/var/www/html`                                |
| **Use in this project**      | Required for MariaDB and WordPress persistent storage                          | Direct bind mounts for these storages are forbidden       |
| **Host storage requirement** | Backed by directories under `/home/<login>/data` using the local volume driver | Not used directly in service volume definitions           |

Docker volumes persist data independently from container lifecycles.

This project uses Docker **local volumes backed by host directories** (`driver: local` with `driver_opts`) in order to satisfy the project requirements while keeping persistent data inside:

```text
/home/skteifan/data/mariadb
/home/skteifan/data/wordpress
```

As a result, recreating containers does not delete either the database or the WordPress installation.

---

## Project Structure

```text
.
├── Makefile
├── secrets/
├── srcs/
│   ├── docker-compose.yml
│   ├── .env
│   └── requirements/
│       ├── mariadb/
│       ├── nginx/
│       └── wordpress/
├── README.md
├── USER_DOC.md
└── DEV_DOC.md
```

---

## Instructions

### Requirements

Before running the project, the machine must have:

* Docker Engine;
* Docker Compose;
* GNU Make;
* Git;
* a Linux environment or the required project virtual machine.

---

### 1. Clone the Repository

```bash
git clone <repository-url>
cd Inception
```

---

### 2. Create the Environment File

Create:

```text
srcs/.env
```

It must contain the required non-sensitive configuration, for example:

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

The `.env` file is local and must not be committed to Git.

---

### 3. Create the Secret Files

Create the following files inside `secrets/`:

```text
secrets/db_password.txt
secrets/db_root_password.txt
secrets/wp_admin_password.txt
secrets/wp_user_password.txt
```

Each file must contain only the corresponding password.

For example:

```bash
printf '%s\n' 'database-password' > secrets/db_password.txt
printf '%s\n' 'database-root-password' > secrets/db_root_password.txt
printf '%s\n' 'wordpress-admin-password' > secrets/wp_admin_password.txt
printf '%s\n' 'wordpress-user-password' > secrets/wp_user_password.txt
```

It is recommended to restrict their permissions:

```bash
chmod 600 secrets/*.txt
```

These files must remain local and ignored by Git.

---

### 4. Configure the Local Domain

The project domain must resolve to the local machine.

Edit:

```text
/etc/hosts
```

and add:

```text
127.0.0.1    skteifan.42.fr
```

On the final 42 environment, replace the domain and host configuration as required by the machine setup.

Verify it with:

```bash
getent hosts skteifan.42.fr
```

---

### 5. Prepare the Persistent Data Path

The project stores persistent data under:

```text
/home/<login>/data
```

Replace <login> with your 42 login. For example:

```text
/home/skteifan/data
```

The Makefile creates the MariaDB and WordPress data directories automatically when the project starts.

---

### 6. Build and Start the Infrastructure

From the project root:

```bash
make
```

This command:

* creates the required data directories;
* builds the custom Docker images;
* creates the Docker network;
* creates the named volumes;
* starts the MariaDB container;
* starts the WordPress/PHP-FPM container;
* starts the NGINX container;
* exposes the application through HTTPS on port 443.

Check the running containers with:

```bash
make status
```

The expected services are:

```text
nginx
wordpress
mariadb
```

Only NGINX should expose a host port.

---

### 7. Access the Website

Open:

```text
https://skteifan.42.fr
```

Because the project uses a self-signed TLS certificate, the browser may display a security warning. Accept the certificate warning to continue.

The WordPress administration interface is available at:

```text
https://skteifan.42.fr/wp-admin
```

---

### 8. Verify the Infrastructure

Check the containers:

```bash
docker ps
```

Check the Docker network:

```bash
docker network ls
```

Check the named volumes:

```bash
docker volume ls
```

Check the complete Compose configuration:

```bash
docker compose -f srcs/docker-compose.yml config
```

Only NGINX should publish port `443`; WordPress/PHP-FPM and MariaDB remain accessible only through the internal Docker network.

---

### 9. Test Persistence

Stop and remove the containers:

```bash
make down
```

Then recreate them:

```bash
make
```

The WordPress website, users, comments and database content should remain unchanged because they are stored in persistent volumes.

---

### Available Make Commands

| Command        | Description                                                                               |
| -------------- | ----------------------------------------------------------------------------------------- |
| `make`         | Build and start the infrastructure                                                        |
| `make build`   | Build all Docker images                                                                   |
| `make up`      | Build if needed and start all services in detached mode                                   |
| `make down`    | Stop and remove containers and the Compose network                                        |
| `make stop`    | Stop existing containers without removing them                                            |
| `make start`   | Start previously stopped containers                                                       |
| `make restart` | Restart existing containers                                                               |
| `make logs`    | Follow logs from all services                                                             |
| `make status`  | Display the current Compose service status                                                |
| `make clean`   | Remove containers, network and locally built images while preserving persistent host data |
| `make fclean`  | Remove containers, images, named volumes and persistent application data                  |
| `make re`      | Perform a complete cleanup and rebuild the project from scratch                           |

> `make fclean` and `make re` delete persistent WordPress and MariaDB data.

---

## Resources

### Documentation

* Docker Documentation — https://docs.docker.com/
* Docker Compose Documentation — https://docs.docker.com/compose/
* NGINX Documentation — https://nginx.org/en/docs/
* MariaDB Documentation — https://mariadb.com/kb/en/
* WordPress Developer Documentation — https://developer.wordpress.org/

### AI Usage

ChatGPT (OpenAI) was used as a learning assistant throughout the project. It was used to:

* explain Docker concepts;
* discuss infrastructure design decisions;
* review compliance with the project subject;
* clarify Linux, networking and Docker Compose behavior;
* proofread project documentation.

All Dockerfiles, scripts, configuration files, debugging, testing and final implementation decisions were completed by the project author.
