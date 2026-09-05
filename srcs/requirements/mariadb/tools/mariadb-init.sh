#!/bin/bash

# Aguarda MariaDB inicializar
until mariadb -u root -p"$MYSQL_ROOT_PASSWORD" -e "SELECT 1;" &> /dev/null
do
    sleep 1
done

# Cria banco
mariadb -u root -p"$MYSQL_ROOT_PASSWORD" -e "CREATE DATABASE IF NOT EXISTS $MYSQL_DATABASE;"

# Cria usuário do WordPress
mariadb -u root -p"$MYSQL_ROOT_PASSWORD" -e "\
    CREATE USER IF NOT EXISTS '$MYSQL_USER'@'%' IDENTIFIED BY '$MYSQL_PASSWORD'; \
    GRANT ALL PRIVILEGES ON $MYSQL_DATABASE.* TO '$MYSQL_USER'@'%'; \
    FLUSH PRIVILEGES;"

# Cria administrador (sem admin/administrator no nome)
mariadb -u root -p"$MYSQL_ROOT_PASSWORD" -e "\
    CREATE USER IF NOT EXISTS '$WP_ADMIN_DBUSER'@'%' IDENTIFIED BY '$WP_ADMIN_DBPASS'; \
    GRANT ALL PRIVILEGES ON $MYSQL_DATABASE.* TO '$WP_ADMIN_DBUSER'@'%'; \
    FLUSH PRIVILEGES;"

# Cria segundo usuário obrigatório
mariadb -u root -p"$MYSQL_ROOT_PASSWORD" -e "\
    CREATE USER IF NOT EXISTS '$WP_USER_DB'@'%' IDENTIFIED BY '$WP_USER_DBPASS'; \
    GRANT SELECT ON $MYSQL_DATABASE.* TO '$WP_USER_DB'@'%'; \
    FLUSH PRIVILEGES;"
