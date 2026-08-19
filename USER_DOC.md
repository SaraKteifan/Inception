# User Documentation

## Overview

Inception provides a WordPress website using three Docker services:

| Service                 | Purpose                                                                           |
| ----------------------- | --------------------------------------------------------------------------------- |
| **NGINX**               | Provides the HTTPS entry point on port 443 and forwards PHP requests to WordPress |
| **WordPress + PHP-FPM** | Runs the WordPress website and processes PHP                                      |
| **MariaDB**             | Stores WordPress database data                                                    |

Only NGINX is exposed to the host. WordPress and MariaDB communicate internally through the Docker network.

---

## Starting the Project

From the root of the repository, run:

```bash
make
```

This builds the required Docker images and starts the complete infrastructure.

To start existing containers that were previously stopped:

```bash
make start
```

---

## Stopping the Project

To stop the containers without removing them:

```bash
make stop
```

Start them again with:

```bash
make start
```

To stop and remove the containers and Docker network:

```bash
make down
```

Persistent WordPress and database data is preserved.

---

## Accessing WordPress

The website is available at:

```text
https://skteifan.42.fr
```

The administration panel is available at:

```text
https://skteifan.42.fr/wp-admin
```

The domain must point to the local machine through `/etc/hosts`:

```text
127.0.0.1    skteifan.42.fr
```

A browser warning may appear because the project uses a self-signed TLS certificate.

---

## Credentials

Non-sensitive configuration is stored in:

```text
srcs/.env
```

Passwords are stored locally in files under:

```text
secrets/
```

The project uses separate secret files for:

```text
db_password.txt
db_root_password.txt
wp_admin_password.txt
wp_user_password.txt
```

These files must remain local and must never be committed to Git.

To change a credential, update the appropriate local configuration or secret file. Depending on the credential being changed, the corresponding application or database configuration may also need to be updated because existing persistent data is not automatically reinitialized.

---

## Checking the Services

Check the current status with:

```bash
make status
```

The expected services are:

```text
nginx
wordpress
mariadb
```

All three should be running.

To follow service logs:

```bash
make logs
```

Press `Ctrl+C` to stop following the logs.

You can also check the containers directly:

```bash
docker ps
```

Only the NGINX container should publish a host port, using port `443`.

---

## Resetting the Project

To completely remove the infrastructure and its persistent application data:

```bash
make fclean
```

To remove everything and immediately rebuild it:

```bash
make re
```

> **Warning:** these operations delete the persistent WordPress and MariaDB data.
