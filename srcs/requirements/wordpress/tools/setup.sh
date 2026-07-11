#!/bin/bash

set -e

WP_PATH="/var/www/html"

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
define('DB_HOST', getenv('MYSQL_HOST'));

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

exec php-fpm8.2 -F
