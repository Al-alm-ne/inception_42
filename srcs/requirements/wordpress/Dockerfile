FROM debian:bookworm

ARG WORDPRESS_VERSION=6.8.2

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y \
    php8.2-fpm \
    php8.2-mysql \
    php8.2-cli \
    php8.2-curl \
    php8.2-gd \
    php8.2-mbstring \
    php8.2-xml \
    php8.2-zip \
    php8.2-opcache \
    curl wget tar \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

# Diretório único para WordPress + socket
RUN mkdir -p /run/php \
    && chown -R www-data:www-data /run/php

# Baixar e instalar WordPress dentro de /run/php
RUN curl -fL -o wordpress.tar.gz "https://wordpress.org/wordpress-${WORDPRESS_VERSION}.tar.gz" \
    && tar -xzf wordpress.tar.gz \
    && rm wordpress.tar.gz \
    && cp -r wordpress/* /run/php \
    && rm -rf wordpress

# Instalar WP-CLI usado pelo script de configuracao
RUN curl -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x /usr/local/bin/wp

# Permissões
RUN chown -R www-data:www-data /run/php

# Configuração do PHP-FPM
COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf

# Script de setup
COPY tools/setup.sh /usr/local/bin/setup.sh
RUN chmod +x /usr/local/bin/setup.sh

EXPOSE 9000

# EXPOSE 9001

CMD ["/usr/local/bin/setup.sh"]
