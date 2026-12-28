#!/bin/bash

# If a cmd fails, the script ends
set -e

DATADIR="/var/lib/mysql"
SOCKET="/run/mysqld/mysqld.sock"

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
		CREATE DATABASE IF NOT EXISTS wordpress;
		
		CREATE USER IF NOT EXISTS 'wp_user'@'%' IDENTIFIED BY 'TODO password123';
		GRANT ALL PRIVILEGES ON wordpress.* TO 'wp_user'@'%';

EOF
	
	# Stop temp mariadb server
	mariadb-admin --socket="$SOCKET" --user=root shutdown

	echo "MariaDB has been initialized"
fi

# Start mariadb server (as the main container process)
exec mariadbd --user=mysql
