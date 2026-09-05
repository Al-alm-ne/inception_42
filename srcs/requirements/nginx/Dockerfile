FROM debian:bookworm

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y \
    nginx \
    openssl \
    && rm -rf /var/lib/apt/lists/*

# Diretório para certificados TLS
RUN mkdir -p /etc/nginx/ssl

# Gerar certificado TLS self-signed
RUN openssl req -x509 -nodes -days 365 \
    -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/key.pem \
    -out /etc/nginx/ssl/cert.pem \
    -subj "/C=PT/ST=Porto/L=Porto/O=42Porto/OU=Inception/CN=alde-alm.42.fr"

# Diretório do WordPress (volume)
RUN mkdir -p /run/php

# Copiar configuração do NGINX
COPY conf/default.conf /etc/nginx/conf.d/default.conf

# NGINX deve rodar em foreground (PID 1)
CMD ["nginx", "-g", "daemon off;"]
