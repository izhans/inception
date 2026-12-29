FROM debian:bookworm

# Install mariadb
RUN apt-get update && apt-get install -y mariadb-server mariadb-client

# Install envsubst (for expanding $ variables in files)
RUN apt-get update && apt-get install gettext-base

# Remove the db initialized by default during package installation
RUN rm -rf /var/lib/mysql/*

# Create mysqld dir & give permissions to user mysql
RUN mkdir -p /run/mysqld && chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Copy mariadb conf
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

# Copy initialization script
COPY tools/entrypoint.sh ./entrypoint.sh
RUN chmod +x ./entrypoint.sh

ENTRYPOINT [ "./entrypoint.sh" ]
