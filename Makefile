NAME = inception

all: up

up: hosts
	docker compose -f srcs/docker-compose.yml up --build -d

hosts:
	@if ! grep -qE '(^|[[:space:]])alde-alm\.42\.fr([[:space:]]|$$)' /etc/hosts; then \
		echo '127.0.0.1 alde-alm.42.fr' | sudo tee -a /etc/hosts >/dev/null; \
		echo 'Added alde-alm.42.fr to /etc/hosts'; \
	else \
		echo 'alde-alm.42.fr already exists in /etc/hosts'; \
	fi

down:
	docker compose -f srcs/docker-compose.yml down

status:
	@\
	echo "$(YELLOW)    Containers:$(RESET)" ; \
	docker ps -a ; \
	echo "$(YELLOW)    Images:$(RESET)" ; \
	docker image ls ; \
	echo "$(YELLOW)    Volumes:$(RESET)" ; \
	docker volume ls ; \
	echo "$(YELLOW)    Networks:$(RESET)" ; \
	docker network ls

# Executa a infraestrutura e todos os testes de avaliacao.
test: up test-config test-images test-runtime test-storage test-security test-app
	@echo "All Inception checks passed."

# Verifica o Compose, a sintaxe dos scripts e a rede do projeto.
test-config:
	@set -eu; \
	docker compose -f srcs/docker-compose.yml config --quiet; \
	bash -n srcs/requirements/mariadb/tools/mariadb-init.sh; \
	bash -n srcs/requirements/wordpress/tools/setup.sh; \
	grep -q 'inception_network:' srcs/docker-compose.yml; \
	echo "PASS config"

# Verifica nomes, tags e existencia das imagens construidas localmente.
test-images:
	@set -eu; \
	for service in nginx wordpress mariadb; do \
		test "$$(docker compose -f srcs/docker-compose.yml images -q $$service)"; \
		test "$$(docker inspect --format '{{.Config.Image}}' $$service)" != "$$service:latest"; \
		test "$$(docker inspect --format '{{.Config.Image}}' $$service)" = "$$service:v1.0"; \
		docker inspect --format '{{.Config.Image}}' $$service; \
	done; \
	! docker image ls --format '{{.Repository}}:{{.Tag}}' | grep -Eq '^(nginx|wordpress|mariadb):latest$$'; \
	echo "PASS images"

# Verifica se os containers estao ativos, reiniciam e usam a rede dedicada.
test-runtime:
	@set -eu; \
	for service in nginx wordpress mariadb; do \
		test "$$(docker inspect --format '{{.State.Status}}' $$service)" = running; \
		test "$$(docker inspect --format '{{.HostConfig.RestartPolicy.Name}}' $$service)" = always; \
	done; \
	test "$$(docker inspect --format '{{json .NetworkSettings.Networks}}' nginx)" != '{}'; \
	test "$$(docker inspect --format '{{json .NetworkSettings.Networks}}' wordpress)" != '{}'; \
	test "$$(docker inspect --format '{{json .NetworkSettings.Networks}}' mariadb)" != '{}'; \
	echo "PASS runtime"

# Verifica os volumes nomeados e os diretorios persistentes no host.
test-storage:
	@set -eu; \
	for volume in srcs_wp_db srcs_wp_files; do \
		test "$$(docker volume inspect -f '{{.Driver}}' $$volume)" = local; \
	done; \
	test "$$(docker volume inspect -f '{{index .Options "device"}}' srcs_wp_db)" = /home/alde-alm/data/db; \
	test "$$(docker volume inspect -f '{{index .Options "device"}}' srcs_wp_files)" = /home/alde-alm/data/wp; \
	test -d /home/alde-alm/data/db; \
	test -d /home/alde-alm/data/wp; \
	echo "PASS storage"

# Verifica portas publicadas, acesso exclusivo pelo NGINX e protocolos TLS.
test-security:
	@set -eu; \
	test "$$(docker port nginx 443/tcp | grep -c '443')" -ge 1; \
	test -z "$$(docker port wordpress 9000/tcp 2>/dev/null || true)"; \
	test -z "$$(docker port mariadb 3306/tcp 2>/dev/null || true)"; \
	openssl s_client -connect 127.0.0.1:443 -servername alde-alm.42.fr -tls1_2 </dev/null 2>/dev/null | grep -q 'BEGIN CERTIFICATE'; \
	! openssl s_client -connect 127.0.0.1:443 -servername alde-alm.42.fr -tls1 </dev/null >/dev/null 2>&1; \
	echo "PASS security"

# Verifica banco, instalacao do WordPress, usuarios obrigatorios e dominio HTTPS.
test-app:
	@set -eu; \
	docker exec wordpress wp db check --path=/run/php --allow-root >/dev/null; \
	docker exec wordpress wp core is-installed --path=/run/php --allow-root; \
	docker exec wordpress wp user list --field=user_login --path=/run/php --allow-root | grep -qx owner; \
	docker exec wordpress wp user list --field=user_login --path=/run/php --allow-root | grep -qx user42; \
	getent hosts alde-alm.42.fr >/dev/null; \
	curl -kfsS --connect-timeout 5 --resolve alde-alm.42.fr:443:127.0.0.1 https://alde-alm.42.fr/ >/dev/null; \
	echo "PASS application"

clean: down
	docker system prune -f

fclean: clean
	sudo rm -rf /home/alde-alm/data/wp/*
	sudo rm -rf /home/alde-alm/data/db/*

re: fclean up

#########COLORS########
RESET	:= \033[0m
PURPLE	:= \033[1;35m
GRAY	:= \033[1;90m
YELLOW	:= \033[1;93m
BLUE	:= \033[1;96m

.PHONY: all up hosts down status test test-config test-images test-runtime test-storage test-security test-app clean fclean re