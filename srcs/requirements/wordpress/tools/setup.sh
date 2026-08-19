#!/bin/bash

set -e

WP_PATH="/var/www/html"
DB_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password)
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password)

if [ ! -f "${WP_PATH}/index.php" ]; then
    echo "Downloading WordPress..."

    mkdir -p "${WP_PATH}"
    curl -L https://wordpress.org/latest.tar.gz \
        -o /tmp/wordpress.tar.gz
    tar -xzf /tmp/wordpress.tar.gz -C /tmp
    cp -a /tmp/wordpress/. "${WP_PATH}/"
    rm -rf /tmp/wordpress /tmp/wordpress.tar.gz

    echo "WordPress files downloaded."
fi

if [ ! -f "${WP_PATH}/wp-config.php" ]; then
    echo "Creating wp-config.php..."

    cat > "${WP_PATH}/wp-config.php" <<'PHP'
<?php

define('DB_NAME', getenv('MYSQL_DATABASE'));
define('DB_USER', getenv('MYSQL_USER'));
define(
    'DB_PASSWORD',
    trim(file_get_contents('/run/secrets/db_password'))
);
define(
    'DB_HOST',
    getenv('WORDPRESS_DB_HOST') . ':' . getenv('MYSQL_PORT')
);

define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');

$table_prefix = 'wp_';

define('WP_DEBUG', false);

if (!defined('ABSPATH')) {
    define('ABSPATH', __DIR__ . '/');
}

require_once ABSPATH . 'wp-settings.php';
PHP

    echo "WordPress configuration created."
fi

chown -R www-data:www-data "${WP_PATH}"

echo "Waiting for MariaDB..."

until mariadb \
    --host="${WORDPRESS_DB_HOST}" \
    --port="${MYSQL_PORT}" \
    --user="${MYSQL_USER}" \
    --password="${DB_PASSWORD}" \
    "${MYSQL_DATABASE}" \
    --execute="SELECT 1;" > /dev/null 2>&1
do
    echo "MariaDB is not ready yet..."
    sleep 2
done

echo "MariaDB is ready."

if ! wp core is-installed \
    --path="${WP_PATH}" \
    --allow-root
then
    echo "Installing WordPress..."

    wp core install \
        --path="${WP_PATH}" \
        --url="${WP_URL}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --skip-email \
        --allow-root

    echo "WordPress installed."
else
    echo "WordPress is already installed."
fi

if ! wp user get "${WP_USER}" \
    --path="${WP_PATH}" \
    --allow-root > /dev/null 2>&1
then
    echo "Creating the second WordPress user..."

    wp user create \
        "${WP_USER}" \
        "${WP_USER_EMAIL}" \
        --path="${WP_PATH}" \
        --user_pass="${WP_USER_PASSWORD}" \
        --role=author \
        --allow-root

    echo "Second WordPress user created."
else
    echo "Second WordPress user already exists."
fi

echo "Starting PHP-FPM..."

exec php-fpm8.2 -F
