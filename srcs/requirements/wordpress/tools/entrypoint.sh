#!/bin/bash

# If a cmd fails, the script ends
set -e

# Config php-fpm port
sed -i "s|^listen = .*|listen = ${PHP_FPM_PORT}|" /etc/php/8.2/fpm/pool.d/www.conf

# Download WordPress if missing
if [ ! -f "$WP_PATH/wp-settings.php" ]; then
    echo "Downloading WordPress..."
	mkdir -p "$WP_PATH"
    wp core download --path="$WP_PATH" --allow-root
fi

# Generate wp-config.php if missing
if [ ! -f "$WP_PATH/wp-config.php" ]; then
    echo "Creating wp-config.php..."

    wp config create \
        --path="$WP_PATH" \
        --dbname="$WP_DB_NAME" \
        --dbuser="$WP_DB_USER" \
        --dbpass="$WP_DB_PASSWORD" \
        --dbhost="mariadb:$DB_PORT" \
        --allow-root
fi

# Wait for mariadb to be avaliable
echo "Waiting for MariaDB..."

until wp db check --path="$WP_PATH" --allow-root >/dev/null 2>&1; do
	sleep 1
done

# Check if wordpress is instaled
if wp core is-installed --path="$WP_PATH" --allow-root 2>/dev/null; then
	echo "WordPress is already instaled"
else
	echo "Installing WordPress..."

	# Create tables in mariadb + config url & title + create admin user
	wp core install \
		--path="$WP_PATH" \
		--url="$DOMAIN_NAME" \
		--title="$WP_TITLE" \
		--admin_user="$WP_ADMIN_USER" \
		--admin_password="$WP_ADMIN_PASSWORD" \
		--admin_email="$WP_ADMIN_EMAIL" --skip-email \
		--allow-root
	
	# Create wp user without admin rights
	wp user create "$WP_USER" "$WP_USER_EMAIL" \
		--user_pass="$WP_USER_PASSWORD" \
		--role=subscriber \
		--path="$WP_PATH" \
		--allow-root

	# Change ownership of wp files
	chown -R www-data:www-data "$WP_PATH"

	echo "WordPress has been installed"
fi

# Start php-fpm as main process (-F = foreground)
exec php-fpm8.2 -F
