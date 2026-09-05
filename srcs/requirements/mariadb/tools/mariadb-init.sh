#!/bin/bash
set -e
unset MYSQL_HOST

if [ ! -d /var/lib/mysql/mysql ]; then
	mariadb-install-db --user=mysql --datadir=/var/lib/mysql
fi

mariadbd --user=mysql \
	--datadir=/var/lib/mysql \
	--socket=/run/mysqld/mysqld.sock \
	--skip-networking &

until mariadb-admin --protocol=socket --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
	sleep 1
done

root_password_args=()
if mariadb --protocol=socket --socket=/run/mysqld/mysqld.sock -uroot -p"${MYSQL_ROOT_PASSWORD}" -e "SELECT 1" >/dev/null 2>&1; then
	root_password_args=("-p${MYSQL_ROOT_PASSWORD}")
fi

mariadb --protocol=socket --socket=/run/mysqld/mysqld.sock -uroot "${root_password_args[@]}" <<EOF
CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
CREATE USER IF NOT EXISTS '${WP_ADMIN_DBUSER}'@'%' IDENTIFIED BY '${WP_ADMIN_DBPASS}';
GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${WP_ADMIN_DBUSER}'@'%';
CREATE USER IF NOT EXISTS '${WP_USER_DB}'@'%' IDENTIFIED BY '${WP_USER_DBPASS}';
GRANT SELECT ON ${MYSQL_DATABASE}.* TO '${WP_USER_DB}'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF

mariadb-admin --protocol=socket --socket=/run/mysqld/mysqld.sock -uroot "${root_password_args[@]}" shutdown

exec mariadbd --user=mysql --datadir=/var/lib/mysql --bind-address=0.0.0.0
