#!/bin/bash

# Aguarda MariaDB ficar pronto
until mariadb -h"$MYSQL_HOST" -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DATABASE" &> /dev/null
do
    sleep 1
done

cd /run/php

# Se já existir wp-config.php, não reinstala
if [ -f wp-config.php ]; then
    echo "WordPress já configurado."
    exec php-fpm8.2 -F
fi

# Cria wp-config.php
wp config create \
    --dbname="$MYSQL_DATABASE" \
    --dbuser="$MYSQL_USER" \
    --dbpass="$MYSQL_PASSWORD" \
    --dbhost="$MYSQL_HOST" \
    --path=/run/php \
    --allow-root

# Instala WordPress
wp core install \
    --url="$WP_URL" \
    --title="$WP_TITLE" \
    --admin_user="$WP_ADMIN_USER" \
    --admin_password="$WP_ADMIN_PASSWORD" \
    --admin_email="$WP_ADMIN_EMAIL" \
    --path=/run/php \
    --allow-root

# Cria usuário normal exigido pelo subject
wp user create "$WP_USER" "$WP_USER_EMAIL" \
    --user_pass="$WP_USER_PASSWORD" \
    --role=author \
    --allow-root

echo "WordPress instalado com sucesso!"

# Inicia PHP-FPM como PID 1
exec php-fpm8.2 -F
