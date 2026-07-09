#!/bin/bash

set -e

WP_PATH="/var/www/html"

if [ ! -f "${WP_PATH}/wp-config.php" ]; then
	echo "Downloading WordPress..."

	mkdir -p "${WP_PATH}"
	curl -L https://wordpress.org/latest.tar.gz -o /tmp/wordpress.tar.gz
	tar -xzf /tmp/wordpress.tar.gz -C /tmp
	cp -a /tmp/wordpress/. "${WP_PATH}/"
	rm -rf /tmp/wordpress /tmp/wordpress.tar.gz

	chown -R www-data:www-data "${WP_PATH}"

	echo "WordPress files downloaded."
else
	echo "WordPress already exists. Skipping download."
fi

exec php-fpm8.2 -F
