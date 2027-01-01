#!/bin/bash

# If a cmd fails, the script ends
set -e

DATADIR="${DB_DATADIR}"
SOCKET="${DB_SOCKET}"
SERVER_CONF_FILE=/etc/mysql/mariadb.conf.d/50-server.cnf

# Expand infile variables
envsubst '${DB_DATADIR} ${DB_SOCKET} ${DB_PORT}' < "$SERVER_CONF_FILE" > "$SERVER_CONF_FILE".tmp
mv "$SERVER_CONF_FILE".tmp "$SERVER_CONF_FILE"

# Check if mariadb is initialized
if [ -d "$DATADIR/mysql" ]; then
	echo "MariaDB is already initialized"
else
	echo "Initializing MariaDB..."

	# Init mariadb with linux script
	mariadb-install-db --user=mysql  --datadir="$DATADIR"

	# Start temp mariadb server (for config)
	mariadbd --user=mysql --skip-networking &

	# Wait until server is ready
	until mariadb-admin ping --socket="$SOCKET" --silent; do
		sleep 1
	done

	# Create wordpress db and user
	mariadb --user=root --socket="$SOCKET" << EOF
		CREATE DATABASE IF NOT EXISTS \`${WP_DB_NAME}\`;
		
		CREATE USER IF NOT EXISTS '${WP_DB_USER}'@'%' IDENTIFIED BY '${WP_DB_PASSWORD}';
		GRANT ALL PRIVILEGES ON \`${WP_DB_NAME}\`.* TO '${WP_DB_USER}'@'%';

EOF
	
	# Stop temp mariadb server
	mariadb-admin --socket="$SOCKET" --user=root shutdown

	echo "MariaDB has been initialized"
fi

# Start mariadb server (as the main container process)
exec mariadbd --user=mysql
