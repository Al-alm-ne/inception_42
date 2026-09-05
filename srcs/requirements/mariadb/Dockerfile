FROM debian:bookworm

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y mariadb-server \
    && rm -rf /var/lib/apt/lists/*

# Diretório de dados
RUN mkdir -p /var/lib/mysql \
    && chown -R mysql:mysql /var/lib/mysql

# Diretório do socket
RUN mkdir -p /run/mysqld \
    && chown -R mysql:mysql /run/mysqld

# Copia script de inicialização
COPY tools/mariadb-init.sh .
RUN chmod +x ./mariadb-init.sh

ENTRYPOINT ["./mariadb-init.sh"]
