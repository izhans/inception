FROM debian:bookworm

# Install mariadb
RUN apt-get update && apt-get install -y mariadb-server mariadb-client

# Create mysqld dir & give permissions to user mysql
RUN mkdir -p /run/mysqld && chown -R mysql:mysql /run/mysqld

# Copy mariadb conf
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

# Exec mariadb server
CMD [ "mariadbd", "--user=mysql" ]
